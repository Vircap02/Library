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

local ThemeOrder = {
	"Default", "Aurora", "Senja", "Lautan", "Neon",
	"Sakura", "Kemarau", "Salju", "Halloween", "Hujan", "Cerah", "Sunset", "Bintang",
}

do
	local C = Color3.fromRGB
	ColorThemes.Sakura = {
		Accent = C(244, 143, 177), PanelBg = C(30, 20, 28), HeaderBg = C(40, 27, 37),
		RowBg = C(48, 32, 43), Stroke = C(150, 92, 118), Effect = "Sakura",
	}
	ColorThemes.Kemarau = {
		Accent = C(222, 150, 52), PanelBg = C(34, 26, 18), HeaderBg = C(44, 33, 22),
		RowBg = C(53, 40, 27), Stroke = C(140, 106, 64), Effect = "Kemarau",
	}
	ColorThemes.Salju = {
		Accent = C(125, 211, 252), PanelBg = C(18, 26, 38), HeaderBg = C(24, 35, 50),
		RowBg = C(30, 43, 61), Stroke = C(96, 128, 164), Effect = "Salju",
	}
	ColorThemes.Halloween = {
		Accent = C(255, 125, 20), PanelBg = C(20, 12, 26), HeaderBg = C(28, 17, 36),
		RowBg = C(35, 21, 45), Stroke = C(120, 66, 140), Effect = "Halloween",
	}
	ColorThemes.Hujan = {
		Accent = C(100, 160, 210), PanelBg = C(16, 22, 30), HeaderBg = C(22, 30, 41),
		RowBg = C(28, 38, 52), Stroke = C(72, 96, 124), Effect = "Hujan",
	}
	ColorThemes.Cerah = {
		Accent = C(250, 204, 21), PanelBg = C(20, 50, 88), HeaderBg = C(26, 62, 106),
		RowBg = C(32, 73, 124), Stroke = C(88, 150, 210), Effect = "Cerah",
	}
	ColorThemes.Sunset = {
		Accent = C(251, 113, 133), PanelBg = C(38, 18, 34), HeaderBg = C(50, 24, 44),
		RowBg = C(60, 30, 52), Stroke = C(170, 84, 108), Effect = "Sunset",
	}
	ColorThemes.Bintang = {
		Accent = C(167, 139, 250), PanelBg = C(9, 11, 28), HeaderBg = C(14, 17, 40),
		RowBg = C(19, 23, 52), Stroke = C(62, 70, 130), Effect = "Bintang",
	}
end

do
	local F = Enum.Font
	local function ff(regular, bold) return { Regular = regular, Bold = bold or regular } end
	ColorThemes.Aurora.Font = ff(F.Roboto)
	ColorThemes.Senja.Font = ff(F.Kalam)
	ColorThemes.Lautan.Font = ff(F.Ubuntu)
	ColorThemes.Neon.Font = ff(F.Code)
	ColorThemes.Sakura.Font = ff(F.Nunito)
	ColorThemes.Kemarau.Font = ff(F.SpecialElite)
	ColorThemes.Salju.Font = ff(F.Jura)
	ColorThemes.Halloween.Font = ff(F.Fondamento, F.Creepster)
	ColorThemes.Hujan.Font = ff(F.Oswald)
	ColorThemes.Cerah.Font = ff(F.TitilliumWeb)
	ColorThemes.Sunset.Font = ff(F.JosefinSans)
	ColorThemes.Bintang.Font = ff(F.Sarpanch)
end

local PalettePresets = {
	Color3.fromRGB(88, 138, 255),
	Color3.fromRGB(16, 185, 129),
	Color3.fromRGB(249, 115, 22),
	Color3.fromRGB(239, 68, 68),
	Color3.fromRGB(234, 179, 8),
	Color3.fromRGB(170, 100, 255),
	Color3.fromRGB(34, 211, 238),
	Color3.fromRGB(236, 72, 153),
}

local ToastColors = {
	success = Color3.fromRGB(16, 185, 129),
	warn = Color3.fromRGB(234, 179, 8),
	error = Color3.fromRGB(239, 68, 68),
}

local CONFIG_DIR = "YonohubGui_Configs"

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
	return { r = c.R, g = c.G, b = c.B }
end

local function tableToColor(t)
	if type(t) == "table" and type(t.r) == "number" and type(t.g) == "number" and type(t.b) == "number" then
		return Color3.new(math.clamp(t.r, 0, 1), math.clamp(t.g, 0, 1), math.clamp(t.b, 0, 1))
	end
	return nil
end

local function keyToName(k)
	if typeof(k) == "EnumItem" then
		return k.Name
	end
	return nil
end

local function nameToKey(n)
	if typeof(n) == "EnumItem" then
		return n
	end
	if type(n) ~= "string" then
		return nil
	end
	local ok, k = pcall(function()
		return Enum.KeyCode[n]
	end)
	if ok and typeof(k) == "EnumItem" then
		return k
	end
	return nil
end

local function sanitizeConfigName(name)
	local s = tostring(name or "")
	s = string.gsub(s, "[^%w_%-]", "_")
	return s
end

local function ensureConfigDir()
	if type(isfolder) == "function" and type(makefolder) == "function" then
		local ok, exists = pcall(isfolder, CONFIG_DIR)
		if ok and not exists then
			pcall(makefolder, CONFIG_DIR)
		end
	end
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

	local ok2, p2 = pcall(function()
		return Players.LocalPlayer:GetNetworkPing() * 1000
	end)
	if ok2 and type(p2) == "number" and p2 > 0 then
		return math.floor(p2 + 0.5)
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

-- === ANTI KEPENCET SAAT SCROLL ===
local ScrollGuard = { SLOP = 8, lastMove = setmetatable({}, { __mode = "k" }) }

function ScrollGuard.isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

-- catat posisi semua ScrollingFrame induk saat mulai disentuh
function ScrollGuard.snapshot(inst)
	local snap = { clock = os.clock(), frames = {} }
	local p = inst
	while p do
		if p:IsA("ScrollingFrame") then
			local sf = p
			if ScrollGuard.lastMove[sf] == nil then
				ScrollGuard.lastMove[sf] = 0
				sf:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
					ScrollGuard.lastMove[sf] = os.clock()
				end)
			end
			snap.frames[sf] = sf.CanvasPosition
		end
		p = p.Parent
	end
	return snap
end

function ScrollGuard.scrolled(snap)
	for sf, pos in pairs(snap.frames) do
		if (sf.CanvasPosition - pos).Magnitude > 2 or ScrollGuard.lastMove[sf] >= snap.clock - 0.08 then
			return true
		end
	end
	return false
end

-- tap hanya dihitung kalau jari tidak bergeser dan halaman tidak scroll
function ScrollGuard.tap(target, onTap, extra)
	local lastClock = 0
	local press, start, snap, moved
	local function bind(obj)
		obj.InputBegan:Connect(function(input)
			if ScrollGuard.isPress(input) and press ~= input then
				press, start, moved = input, input.Position, false
				snap = ScrollGuard.snapshot(obj)
			end
		end)
		obj.InputChanged:Connect(function(input)
			if press == input and (input.Position - start).Magnitude > ScrollGuard.SLOP then
				moved = true
			end
		end)
		obj.InputEnded:Connect(function(input)
			if press ~= input then return end
			press = nil
			if moved or input.UserInputState == Enum.UserInputState.Cancel then return end
			if (input.Position - start).Magnitude > ScrollGuard.SLOP or ScrollGuard.scrolled(snap) then return end
			local now = os.clock()
			if now - lastClock < 0.14 then return end
			lastClock = now
			onTap(input.Position.X)
		end)
	end
	bind(target)
	if extra then bind(extra) end
end

-- slider: di HP baru berubah kalau digeser ke samping atau di-tap
function ScrollGuard.drag(frame, track, onBegin, onMove)
	local active, start, snap, sliding
	frame.InputBegan:Connect(function(input)
		if frame:FindFirstChild("DisabledOverlay") or not ScrollGuard.isPress(input) then return end
		active, start = input, input.Position
		snap = ScrollGuard.snapshot(frame)
		sliding = input.UserInputType == Enum.UserInputType.MouseButton1
		if sliding then onBegin(input.Position.X) end
	end)
	track(UIS.InputChanged:Connect(function(input)
		if not active then return end
		local mouse = active.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
		if input ~= active and not mouse then return end
		if not sliding then
			local d = input.Position - start
			if d.Magnitude <= ScrollGuard.SLOP then return end
			if math.abs(d.Y) >= math.abs(d.X) or ScrollGuard.scrolled(snap) then
				active = nil -- ini scroll, bukan geser slider
				return
			end
			sliding = true
			onBegin(start.X)
		end
		onMove(input.Position.X)
	end))
	track(UIS.InputEnded:Connect(function(input)
		if active ~= input then return end
		active = nil
		if not sliding and input.UserInputState ~= Enum.UserInputState.Cancel
			and (input.Position - start).Magnitude <= ScrollGuard.SLOP and not ScrollGuard.scrolled(snap) then
			onBegin(input.Position.X)
		end
	end))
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
	options.FX = { Enabled = options.ThemeEffects ~= false, FontEnabled = options.ThemeFont ~= false }
	local footerText = options.FooterText or "Yonohub"
	local showFooter = options.ShowFooter ~= false
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local showIntro = options.ShowIntro ~= false
	local introHoldTime = tonumber(options.IntroDuration) or 3.2
	local introTitleText = options.LoadingTitle or titleText
	local introSubtitleText = options.LoadingSubtitle or "Menyiapkan antarmuka..."
	local saveThemeEnabled = options.SaveTheme ~= false
	local savePositionEnabled = options.SavePosition ~= false
	local saveKey = options.SaveKey or tostring(game.PlaceId)
	local autoFitHeight = options.AutoFitHeight == true
	local sideLightsEnabled = options.SideLights ~= false
	local centerOnStart = options.CenterOnStart ~= false
	local antiDuplicateMode = options.AntiDuplicate or "replace"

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
		if type(savedData.ThemeEffects) == "boolean" then
			options.FX.Enabled = savedData.ThemeEffects
		end
		if type(savedData.ThemeFont) == "boolean" then
			options.FX.FontEnabled = savedData.ThemeFont
		end
	end

	local savedValues = (savedData and type(savedData.Values) == "table") and savedData.Values or {}
	local persistIds = {}
	local usedIds = {}

	local function uniqueId(base)
		local id = tostring(base)
		if usedIds[id] then
			warn("[YonohubGui] Id duplikat: '" .. id .. "', otomatis diganti")
			local n = 2
			while usedIds[id .. "_" .. n] do
				n += 1
			end
			id = id .. "_" .. n
		end
		usedIds[id] = true
		return id
	end

	local listeners = { ThemeChanged = {}, VisibleChanged = {}, Minimized = {} }
	local function fireEvent(name, ...)
		local bucket = listeners[name]
		if not bucket then return end
		for _, cb in ipairs(bucket) do
			task.spawn(safeCall, cb, ...)
		end
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "YonohubGui"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	applyGuiProtection(gui)
	gui.Parent = resolveGuiParent(playerGui)

	-- ============================================================
	-- Layar intro (full layar, vignette + teks besar + bracket HUD)
	-- ============================================================
	local introOverlay, introTitleLbl, introSubLbl, introLineTop, introLineBottom
	local introScale, introScrim, introBracketScale, introTicks, introGradient
	if showIntro then
		-- Sesuaikan ukuran intro dengan lebar layar (HP) supaya bracket & garis tidak kepotong
		local introCam = workspace.CurrentCamera
		local introVpX = introCam and introCam.ViewportSize.X or 1280
		local introFit = math.clamp((introVpX * 0.88) / 660, 0.4, 1)
		introOverlay = Instance.new("Frame")
		introOverlay.Name = "IntroOverlay"
		introOverlay.Size = UDim2.fromScale(1, 1)
		introOverlay.BackgroundTransparency = 1
		introOverlay.BorderSizePixel = 0
		introOverlay.Active = false
		introOverlay.ZIndex = 1000
		introOverlay:SetAttribute("Fit", introFit)

		-- ScreenGui terpisah yang mengabaikan inset (notch / topbar) supaya intro benar-benar full layar di HP
		local introGui = Instance.new("ScreenGui")
		introGui.Name = "YonohubGuiIntro"
		introGui.ResetOnSpawn = false
		introGui.IgnoreGuiInset = true
		introGui.DisplayOrder = 1000
		introGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		pcall(function()
			introGui.ScreenInsets = Enum.ScreenInsets.None
		end)
		applyGuiProtection(introGui)
		introGui.Parent = resolveGuiParent(playerGui)
		introOverlay.Parent = introGui

		-- Vignette gelap tipis supaya teks tetap jelas di atas game apa pun
		introScrim = Instance.new("Frame")
		introScrim.Name = "IntroScrim"
		introScrim.Size = UDim2.fromScale(1, 1)
		introScrim.BackgroundColor3 = Color3.fromRGB(4, 5, 10)
		introScrim.BackgroundTransparency = 1
		introScrim.BorderSizePixel = 0
		introScrim.ZIndex = 999
		introScrim.Parent = introOverlay

		local scrimGradient = Instance.new("UIGradient")
		scrimGradient.Rotation = 90
		scrimGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(0.4, 0),
			NumberSequenceKeypoint.new(0.6, 0),
			NumberSequenceKeypoint.new(1, 0.6),
		})
		scrimGradient.Parent = introScrim

		-- Garis atas & bawah yang melebar dari tengah (aksen HUD)
		introLineTop = Instance.new("Frame")
		introLineTop.Name = "IntroLineTop"
		introLineTop.AnchorPoint = Vector2.new(0.5, 0.5)
		introLineTop.Position = UDim2.new(0.5, 0, 0.5, -84)
		introLineTop.Size = UDim2.new(0, 0, 0, 2)
		introLineTop.BackgroundColor3 = DefaultTheme.Accent
		introLineTop.BackgroundTransparency = 1
		introLineTop.BorderSizePixel = 0
		introLineTop.ZIndex = 1001
		introLineTop.Parent = introOverlay

		-- Ujung garis dibuat pudar (fade) kiri-kanan
		local lineFade = Instance.new("UIGradient")
		lineFade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, 0.3),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(0.75, 0.3),
			NumberSequenceKeypoint.new(1, 1),
		})
		lineFade.Parent = introLineTop

		introLineBottom = introLineTop:Clone()
		introLineBottom.Name = "IntroLineBottom"
		introLineBottom.Position = UDim2.new(0.5, 0, 0.5, 84)
		introLineBottom.Parent = introOverlay

		-- Bingkai bracket ala HUD yang menyorot ke tengah
		local bracketFrame = Instance.new("Frame")
		bracketFrame.Name = "IntroBracket"
		bracketFrame.Size = UDim2.fromOffset(620, 170)
		bracketFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		bracketFrame.Position = UDim2.fromScale(0.5, 0.5)
		bracketFrame.BackgroundTransparency = 1
		bracketFrame.ZIndex = 1001
		bracketFrame.Parent = introOverlay

		introBracketScale = Instance.new("UIScale")
		introBracketScale.Scale = 1.35 * introFit
		introBracketScale.Parent = bracketFrame

		introTicks = {}
		local function makeTick(anchor, pos, size)
			local t = Instance.new("Frame")
			t.BackgroundColor3 = DefaultTheme.Accent
			t.BackgroundTransparency = 1
			t.BorderSizePixel = 0
			t.ZIndex = 1001
			t.AnchorPoint = anchor
			t.Position = pos
			t.Size = size
			t.Parent = bracketFrame
			table.insert(introTicks, t)
			return t
		end
		local tickLen, tickThick = 28, 3
		makeTick(Vector2.new(0, 0), UDim2.fromOffset(0, 0), UDim2.fromOffset(tickLen, tickThick))
		makeTick(Vector2.new(0, 0), UDim2.fromOffset(0, 0), UDim2.fromOffset(tickThick, tickLen))
		makeTick(Vector2.new(1, 0), UDim2.new(1, 0, 0, 0), UDim2.fromOffset(tickLen, tickThick))
		makeTick(Vector2.new(1, 0), UDim2.new(1, 0, 0, 0), UDim2.fromOffset(tickThick, tickLen))
		makeTick(Vector2.new(0, 1), UDim2.new(0, 0, 1, 0), UDim2.fromOffset(tickLen, tickThick))
		makeTick(Vector2.new(0, 1), UDim2.new(0, 0, 1, 0), UDim2.fromOffset(tickThick, tickLen))
		makeTick(Vector2.new(1, 1), UDim2.new(1, 0, 1, 0), UDim2.fromOffset(tickLen, tickThick))
		makeTick(Vector2.new(1, 1), UDim2.new(1, 0, 1, 0), UDim2.fromOffset(tickThick, tickLen))

		local introHolder = Instance.new("Frame")
		introHolder.Name = "IntroHolder"
		introHolder.Size = UDim2.fromOffset(640, 120)
		introHolder.AnchorPoint = Vector2.new(0.5, 0.5)
		introHolder.Position = UDim2.fromScale(0.5, 0.5)
		introHolder.BackgroundTransparency = 1
		introHolder.ZIndex = 1002
		introHolder.Parent = introOverlay

		introScale = Instance.new("UIScale")
		introScale.Scale = 0.72 * introFit
		introScale.Parent = introHolder

		introTitleLbl = Instance.new("TextLabel")
		introTitleLbl.Name = "IntroTitle"
		introTitleLbl.BackgroundTransparency = 1
		introTitleLbl.Size = UDim2.new(1, 0, 0, 64)
		introTitleLbl.Position = UDim2.fromOffset(0, 10)
		introTitleLbl.Font = Enum.Font.GothamBlack
		introTitleLbl.TextSize = 56
		introTitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		introTitleLbl.TextStrokeTransparency = 0.4
		introTitleLbl.TextStrokeColor3 = DefaultTheme.Accent
		introTitleLbl.Text = introTitleText
		introTitleLbl.TextTransparency = 1
		introTitleLbl.ZIndex = 1003
		introTitleLbl.Parent = introHolder

		introGradient = Instance.new("UIGradient")
		introGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.45, lightenColor(DefaultTheme.Accent, 0.45)),
			ColorSequenceKeypoint.new(0.55, lightenColor(DefaultTheme.Accent, 0.45)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
		})
		introGradient.Offset = Vector2.new(-1.4, 0)
		introGradient.Parent = introTitleLbl

		introSubLbl = Instance.new("TextLabel")
		introSubLbl.Name = "IntroSubtitle"
		introSubLbl.BackgroundTransparency = 1
		introSubLbl.Size = UDim2.new(1, 0, 0, 20)
		introSubLbl.Position = UDim2.fromOffset(0, 90)
		introSubLbl.Font = Enum.Font.GothamMedium
		introSubLbl.TextSize = 14
		introSubLbl.TextColor3 = Color3.fromRGB(225, 228, 236)
		introSubLbl.TextTransparency = 1
		introSubLbl.Text = introSubtitleText
		introSubLbl.ZIndex = 1003
		introSubLbl.Parent = introHolder

		-- Urutan animasi masuk: vignette -> bracket menyorot -> teks pop -> shine sweep
		tween(introScrim, { BackgroundTransparency = 0.18 }, 0.7)
		tween(introLineTop, { BackgroundTransparency = 0.1, Size = UDim2.new(0, math.floor(520 * introFit), 0, 2) }, 0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		tween(introLineBottom, { BackgroundTransparency = 0.1, Size = UDim2.new(0, math.floor(520 * introFit), 0, 2) }, 0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		tween(introBracketScale, { Scale = introFit }, 0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for _, t in ipairs(introTicks) do
			tween(t, { BackgroundTransparency = 0.3 }, 0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
		tween(introScale, { Scale = introFit }, 0.9, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		tween(introTitleLbl, { TextTransparency = 0 }, 0.7)
		tween(introGradient, { Offset = Vector2.new(1.4, 0) }, math.max(1.6, introHoldTime * 0.9), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		task.delay(0.35, function()
			if introSubLbl and introSubLbl.Parent then
				tween(introSubLbl, { TextTransparency = 0.05 }, 0.6)
			end
		end)
	end

	local connections = {}
	local function track(conn)
		table.insert(connections, conn)
		return conn
	end

	local isDestroyed = false
	local destroyCallbacks = {}
	local startClock = os.clock()
	local minWidth = 220
	local maxWidth = 560
	local minExpandedHeight = options.MinHeight or 150
	local maxExpandedHeight = options.MaxHeight or 660

	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local initialScale = math.clamp(math.min(1, (viewport.Y - 60) / 260), 0.75, 1.05)
	local deviceW, deviceH = computeDevicePanelSize(viewport, initialScale, minWidth, maxWidth, minExpandedHeight, maxExpandedHeight)

	local panelWidth = options.Width and math.clamp(options.Width, minWidth, maxWidth) or deviceW
	local headerHeight = 42
	local liveBarHeight = 20
	local footerHeight = showFooter and 18 or 0
	local contentPadTop = 8
	local contentPadBottom = 8
	local profileHeight = showProfile and 46 or 0
	local baseMinHeight = headerHeight

	local mainContentHeight = 0
	local manualResizeActive = false

	local function getLiveBarSpace()
		return showLiveStats and (liveBarHeight + 5) or 0
	end

	local function getFooterSpace()
		return showFooter and (footerHeight + 4) or 0
	end

	local tabOrder = { "Main" }
	local activeTab = "Main"

	local function getTabSpace()
		return #tabOrder > 1 and 26 or 0
	end

	local function computeFittedHeight()
		local activePageHeight = math.max(mainContentHeight, 24)
		local total = headerHeight
			+ contentPadTop
			+ getLiveBarSpace()
			+ getTabSpace()
			+ activePageHeight
			+ profileHeight
			+ getFooterSpace()
			+ contentPadBottom
		return math.clamp(total, minExpandedHeight, maxExpandedHeight)
	end

	local currentExpandedHeight = options.Height and math.clamp(options.Height, minExpandedHeight, maxExpandedHeight) or deviceH
	local isMinimized = false
	local isSettingOpen = false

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
	root.Visible = not showIntro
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

	-- === HEADER ===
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
	titleLabel.Size = UDim2.new(1, -182, 0, 18)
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
	statusLabel.Size = UDim2.new(1, -182, 0, 12)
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
	liveBadge.Position = UDim2.new(1, -140, 0.5, -9)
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

	-- Tombol Setting di samping tombol Minimize
	local settingBtn = Instance.new("TextButton")
	settingBtn.Name = "SettingButton"
	settingBtn.Size = UDim2.fromOffset(26, 26)
	settingBtn.Position = UDim2.new(1, -92, 0.5, -13)
	settingBtn.BackgroundColor3 = DefaultTheme.RowBg
	settingBtn.Text = "⚙"
	settingBtn.TextColor3 = DefaultTheme.TextMain
	settingBtn.Font = Enum.Font.GothamBold
	settingBtn.TextSize = 14
	settingBtn.AutoButtonColor = false
	settingBtn.ZIndex = 6
	settingBtn.Parent = headerBar
	addCorner(settingBtn, 7)
	local settingBtnStroke = addStroke(settingBtn, lightenColor(DefaultTheme.Stroke, 0.2), 1.3)

	attachButtonBounce(settingBtn, {
		ScaleMultiplier = 0.85,
		DownColor = Color3.fromRGB(42, 46, 62),
		GetReleaseColor = function()
			return settingBtn.BackgroundColor3
		end,
	})

	settingBtn.MouseEnter:Connect(function()
		tween(settingBtnStroke, { Color = accentBar.BackgroundColor3 }, 0.14)
	end)
	settingBtn.MouseLeave:Connect(function()
		tween(settingBtnStroke, { Color = isSettingOpen and accentBar.BackgroundColor3 or lightenColor(DefaultTheme.Stroke, 0.2) }, 0.14)
	end)

	-- Tombol Minimize
	local minimizeBtn = Instance.new("TextButton")
	minimizeBtn.Name = "MinimizeButton"
	minimizeBtn.Size = UDim2.fromOffset(26, 26)
	minimizeBtn.Position = UDim2.new(1, -63, 0.5, -13)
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

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseButton"
	closeBtn.Size = UDim2.fromOffset(26, 26)
	closeBtn.Position = UDim2.new(1, -34, 0.5, -13)
	closeBtn.BackgroundColor3 = DefaultTheme.RowBg
	closeBtn.Text = "×"
	closeBtn.TextColor3 = DefaultTheme.TextMain
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 16
	closeBtn.AutoButtonColor = false
	closeBtn.Visible = options.ShowClose ~= false
	closeBtn.ZIndex = 6
	closeBtn.Parent = headerBar
	addCorner(closeBtn, 7)
	local closeBtnStroke = addStroke(closeBtn, lightenColor(DefaultTheme.Stroke, 0.2), 1.3)

	attachButtonBounce(closeBtn, {
		ScaleMultiplier = 0.85,
		DownColor = Color3.fromRGB(42, 46, 62),
		GetReleaseColor = function()
			return closeBtn.BackgroundColor3
		end,
	})
	closeBtn.MouseEnter:Connect(function()
		tween(closeBtnStroke, { Color = Color3.fromRGB(239, 68, 68) }, 0.14)
	end)
	closeBtn.MouseLeave:Connect(function()
		tween(closeBtnStroke, { Color = lightenColor(panelStroke.Color, 0.2) }, 0.14)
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

	local bodyTopOffset = getLiveBarSpace()
	local bodyBottomReserve = (showProfile and (profileHeight + 4) or 0) + getFooterSpace()
	local bodyOffsetBottom = bodyTopOffset + bodyBottomReserve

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
	mainPage.Size = UDim2.new(1, 0, 1, -bodyOffsetBottom)
	mainPage.Position = UDim2.fromOffset(0, bodyTopOffset)
	mainPage.BackgroundTransparency = 1
	mainPage.BorderSizePixel = 0
	mainPage.ScrollBarThickness = 3
	mainPage.CanvasSize = UDim2.new(0, 0, 0, 0)
	mainPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
	mainPage.ZIndex = 4
	mainPage.Parent = content
	applyPageStrokePadding(mainPage)

	-- === SELURUH ISI SETTING ===
	local settingPage = Instance.new("ScrollingFrame")
	settingPage.Name = "SettingPage"
	settingPage.Size = UDim2.new(1, 0, 1, -bodyOffsetBottom)
	settingPage.Position = UDim2.fromOffset(0, bodyTopOffset)
	settingPage.BackgroundTransparency = 1
	settingPage.BorderSizePixel = 0
	settingPage.ScrollBarThickness = 3
	settingPage.CanvasSize = UDim2.new(0, 0, 0, 0)
	settingPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
	settingPage.Visible = false
	settingPage.ZIndex = 12
	settingPage.Parent = content
	applyPageStrokePadding(settingPage)

	-- FIX: setting page memakai UIListLayout agar komponen custom (Tab = "Setting") tidak menumpuk
	local settingLayout = Instance.new("UIListLayout")
	settingLayout.SortOrder = Enum.SortOrder.LayoutOrder
	settingLayout.Padding = UDim.new(0, 6)
	settingLayout.Parent = settingPage

	local settingOrderCounter = 100
	local scheduleTransp = function() end

	settingPage.ChildAdded:Connect(function(child)
		if child:IsA("GuiObject") and child.LayoutOrder == 0 then
			settingOrderCounter += 1
			child.LayoutOrder = settingOrderCounter
		end
		scheduleTransp()
	end)
	mainPage.ChildAdded:Connect(function()
		scheduleTransp()
	end)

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

		if entry.knob then
			-- Gaya switch ala Rayfield: track + knob bulat yang bergeser
			entry.btn.Text = ""
			tween(entry.btn, { BackgroundColor3 = isOn and onBg or offBg }, 0.18)
			entry.stroke.Color = isOn and onStroke or offStroke
			tween(entry.knob, {
				Position = isOn and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = isOn and Color3.new(1, 1, 1) or DefaultTheme.TextMuted,
			}, 0.18)
		else
			entry.btn.Text = isOn and entry.onText or entry.offText
			entry.btn.TextColor3 = DefaultTheme.TextMain
			entry.btn.BackgroundColor3 = isOn and onBg or offBg
			entry.stroke.Color = isOn and onStroke or offStroke
			entry.lip.BackgroundColor3 = isOn and onLip or offLip
			entry.lip.BackgroundTransparency = isOn and 0.12 or 0.35
		end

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

	local themeCard = Instance.new("Frame")
	themeCard.Name = "ThemeCard"
	themeCard.LayoutOrder = 1
	themeCard.Size = UDim2.new(1, -6, 0, 46 + math.ceil(#ThemeOrder / 3) * 21)
	themeCard.Position = UDim2.fromOffset(0, 0)
	themeCard.BackgroundColor3 = DefaultTheme.RowBg
	themeCard.BorderSizePixel = 0
	themeCard.ZIndex = 13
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
	themeTitle.ZIndex = 14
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
	activeThemeBadge.ZIndex = 14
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
	nextThemeBtn.ZIndex = 14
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
	themeChips.Size = UDim2.new(1, -16, 0, math.ceil(#ThemeOrder / 3) * 21)
	themeChips.Position = UDim2.fromOffset(8, 40)
	themeChips.BackgroundTransparency = 1
	themeChips.ZIndex = 14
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
		cBtn.TextScaled = true
		local cLimit = Instance.new("UITextSizeConstraint")
		cLimit.MaxTextSize = 10
		cLimit.MinTextSize = 7
		cLimit.Parent = cBtn
		cBtn.BorderSizePixel = 0
		cBtn.AutoButtonColor = false
		cBtn.ZIndex = 15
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
	opacityCard.ZIndex = 13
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
	opacityLabel.ZIndex = 14
	opacityLabel.Parent = opacityCard

	local opacityTrack = Instance.new("Frame")
	opacityTrack.Size = UDim2.new(1, -16, 0, 5)
	opacityTrack.Position = UDim2.fromOffset(8, 25)
	opacityTrack.BackgroundColor3 = DefaultTheme.Stroke
	opacityTrack.BorderSizePixel = 0
	opacityTrack.ZIndex = 14
	opacityTrack.Parent = opacityCard
	addCorner(opacityTrack, 3)

	local opacityFill = Instance.new("Frame")
	opacityFill.Size = UDim2.fromScale(0, 1)
	opacityFill.BackgroundColor3 = DefaultTheme.Accent
	opacityFill.BorderSizePixel = 0
	opacityFill.ZIndex = 15
	opacityFill.Parent = opacityTrack
	addCorner(opacityFill, 3)

	local miscCard = Instance.new("Frame")
	miscCard.Name = "MiscCard"
	miscCard.LayoutOrder = 3
	miscCard.Size = UDim2.new(1, -6, 0, 38)
	miscCard.Position = UDim2.fromOffset(0, 132)
	miscCard.BackgroundColor3 = DefaultTheme.RowBg
	miscCard.BorderSizePixel = 0
	miscCard.ZIndex = 13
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
		b.ZIndex = 14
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
	extraSettingCard.ZIndex = 13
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
	statsSettingCard.ZIndex = 13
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
	resetAllCard.Position = UDim2.fromOffset(0, 252)
	resetAllCard.BackgroundColor3 = DefaultTheme.RowBg
	resetAllCard.BorderSizePixel = 0
	resetAllCard.ZIndex = 13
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

	do
		local fxCard = Instance.new("Frame")
		fxCard.Name = "ThemeFxCard"
		fxCard.LayoutOrder = 6
		fxCard.Size = UDim2.new(1, -6, 0, 32)
		fxCard.BackgroundColor3 = DefaultTheme.RowBg
		fxCard.BorderSizePixel = 0
		fxCard.ZIndex = 13
		fxCard.Parent = settingPage
		addCorner(fxCard, 8)
		table.insert(rowStrokesList, addStroke(fxCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))
		local fxBtn, fxStroke = makeSettingActionBtn(
			fxCard,
			"ThemeFxToggleBtn",
			UDim2.new(0.5, -11, 0, 22),
			UDim2.fromOffset(8, 5),
			"Theme FX: " .. (options.FX.Enabled and "ON" or "OFF"),
			DefaultTheme.HeaderBg,
			lightenColor(DefaultTheme.Stroke, 0.25)
		)
		options.FX.Btn = fxBtn
		table.insert(settingUtilityButtons, fxBtn)
		table.insert(settingUtilityStrokes, fxStroke)
		local fontBtn, fontStroke = makeSettingActionBtn(
			fxCard,
			"ThemeFontToggleBtn",
			UDim2.new(0.5, -11, 0, 22),
			UDim2.new(0.5, 3, 0, 5),
			"Theme Font: " .. (options.FX.FontEnabled and "ON" or "OFF"),
			DefaultTheme.HeaderBg,
			lightenColor(DefaultTheme.Stroke, 0.25)
		)
		options.FX.FontBtn = fontBtn
		table.insert(settingUtilityButtons, fontBtn)
		table.insert(settingUtilityStrokes, fontStroke)
	end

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
		rightFooterLabel.Size = UDim2.new(0.5, -22, 1, 0)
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

	local minimizeToken = 0
	local hubActive = initialState
	local customStatus = nil

	-- === TAB STATE ===
	local tabPages = { Main = { page = mainPage } }
	local manualPages = { [mainPage] = true }
	local tabButtons = {}
	local setActiveTab

	local tabBar = Instance.new("Frame")
	tabBar.Name = "TabBar"
	tabBar.Size = UDim2.new(1, 0, 0, 22)
	tabBar.Position = UDim2.fromOffset(0, getLiveBarSpace())
	tabBar.BackgroundTransparency = 1
	tabBar.Visible = false
	tabBar.ZIndex = 5
	tabBar.Parent = content

	local function resolvePage(tabName)
		if tabName == "Setting" then
			return settingPage
		end
		if tabName ~= nil and tabPages[tabName] then
			return tabPages[tabName].page
		end
		if tabName ~= nil then
			warn("[YonohubGui] Tab '" .. tostring(tabName) .. "' tidak ditemukan, memakai Main")
		end
		return mainPage
	end

	local function refreshTabVisual()
		for name, btn in pairs(tabButtons) do
			local sel = name == activeTab
			btn.BackgroundColor3 = sel and currentAccentColor or (currentHeaderBgColor or DefaultTheme.HeaderBg)
			btn.TextColor3 = sel and DefaultTheme.TextMain or DefaultTheme.TextMuted
			local st = btn:FindFirstChildOfClass("UIStroke")
			if st then
				st.Color = sel and lightenColor(currentAccentColor, 0.36) or lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.25)
			end
		end
	end

	local function layoutPages()
		local liveSpace = getLiveBarSpace()
		local topOff = liveSpace + getTabSpace()
		local botOff = topOff + bodyBottomReserve
		tabBar.Position = UDim2.fromOffset(0, liveSpace)
		tabBar.Visible = #tabOrder > 1
		local function place(p)
			p.Position = UDim2.fromOffset(0, topOff)
			p.Size = UDim2.new(1, 0, 1, -botOff)
		end
		place(settingPage)
		for _, data in pairs(tabPages) do
			place(data.page)
		end
	end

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

	local function refreshSettingDrawer()
		settingPage.Visible = isSettingOpen and (not isMinimized)
		for name, data in pairs(tabPages) do
			data.page.Visible = (not isSettingOpen) and name == activeTab
		end
		settingBtn.BackgroundColor3 = isSettingOpen and currentAccentColor or (currentHeaderBgColor or DefaultTheme.RowBg)
		settingBtnStroke.Color = isSettingOpen and lightenColor(currentAccentColor, 0.35) or lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2)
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
			refreshSettingDrawer()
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

		fireEvent("Minimized", isMinimized)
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
		layoutPages()
		if not isMinimized and autoFitHeight and not manualResizeActive then
			syncPanelHeight(true)
		end
	end

	settingBtn.MouseButton1Click:Connect(function()
		if isMinimized then
			isMinimized = false
			isSettingOpen = true
			applyMinimizeState(false)
		else
			isSettingOpen = not isSettingOpen
			refreshSettingDrawer()
		end
	end)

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

	local toasts = {}
	local function layoutToasts()
		for i, t in ipairs(toasts) do
			if t.Parent then
				tween(t, { Position = UDim2.new(1, -234, 1, -56 - (i - 1) * 44) }, 0.18)
			end
		end
	end

	local function removeToast(toast)
		local idx = table.find(toasts, toast)
		if idx then
			table.remove(toasts, idx)
		end
		if toast.Parent then
			local out = tween(toast, { Position = UDim2.new(1, 20, toast.Position.Y.Scale, toast.Position.Y.Offset) }, 0.18)
			out.Completed:Connect(function()
				if toast.Parent then
					toast:Destroy()
				end
			end)
		end
		layoutToasts()
	end

	local function notify(msg, kind, duration)
		if isDestroyed or not showToast or not gui.Parent then return end
		if #toasts >= 4 then
			removeToast(toasts[1])
		end
		local toast = Instance.new("Frame")
		toast.Name = "Toast"
		toast.Size = UDim2.fromOffset(220, 38)
		toast.Position = UDim2.new(1, 20, 1, -56 - #toasts * 44)
		toast.BackgroundColor3 = frame.BackgroundColor3
		toast.BorderSizePixel = 0
		toast.ZIndex = 100
		toast.Parent = gui
		table.insert(toasts, toast)
		addCorner(toast, 8)
		addStroke(toast, ToastColors[kind] or accentBar.BackgroundColor3, 1.3)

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
		tLabel.ZIndex = 101
		tLabel.Parent = toast

		layoutToasts()
		task.delay(tonumber(duration) or 1.8, function()
			if table.find(toasts, toast) then
				removeToast(toast)
			end
		end)
	end

	local mainPageItems = {}
	local itemRegistryById = {}

	local function registerMainItem(inst, baseHeight, id)
		if not inst or not inst.Parent then return end
		local entry = {
			id = id,
			frame = inst,
			baseHeight = baseHeight or 0,
			page = inst.Parent,
		}
		if id then
			itemRegistryById[id] = entry
		end
		if manualPages[inst.Parent] then
			table.insert(mainPageItems, entry)
		end
	end

	local function repositionMainItems()
		local nextY = {}
		local visibleCount = {}
		for _, item in ipairs(mainPageItems) do
			if item.frame and item.frame.Parent and item.frame.Visible then
				local pg = item.page
				local y = nextY[pg] or 0
				local vc = visibleCount[pg] or 0
				if vc > 0 then
					y += 6
				end
				item.frame.Position = UDim2.fromOffset(0, y)
				local currentH = item.frame.Size.Y.Offset
				if currentH <= 0 then
					currentH = item.baseHeight or 0
				end
				y += currentH
				nextY[pg] = y
				visibleCount[pg] = vc + 1
			end
		end
		local activeData = tabPages[activeTab]
		mainContentHeight = (activeData and nextY[activeData.page]) or 0
		if autoFitHeight and not manualResizeActive then
			syncPanelHeight(true)
		end
	end

	local function rebuildTabBar()
		for _, b in pairs(tabButtons) do
			b:Destroy()
		end
		table.clear(tabButtons)
		local n = #tabOrder
		for i, name in ipairs(tabOrder) do
			local b = Instance.new("TextButton")
			b.Name = "Tab_" .. name
			b.Size = UDim2.new(1 / n, -4, 1, 0)
			b.Position = UDim2.new((i - 1) / n, 2, 0, 0)
			b.Text = name
			b.Font = Enum.Font.GothamSemibold
			b.TextSize = 10
			b.TextTruncate = Enum.TextTruncate.AtEnd
			b.BorderSizePixel = 0
			b.AutoButtonColor = false
			b.ZIndex = 6
			b.Parent = tabBar
			addCorner(b, 6)
			addStroke(b, DefaultTheme.Stroke, 1.2)
			tabButtons[name] = b
			b.MouseButton1Click:Connect(function()
				setActiveTab(name)
			end)
		end
		refreshTabVisual()
	end

	setActiveTab = function(name)
		if not tabPages[name] then return false end
		activeTab = name
		isSettingOpen = false
		refreshSettingDrawer()
		refreshTabVisual()
		repositionMainItems()
		return true
	end

	local S = {}
	S.sliderValues = {}
	S.sliderFills = {}
	S.sliderRows = {}
	S.sliderResetters = {}
	S.sliderLabelSetters = {}
	S.extraSliderSetters = {}
	S.extraToggleRows = {}
	S.extraToggleStates = {}
	S.extraToggleSetters = {}
	S.extraToggleResetters = {}
	S.activeGlowStrips = {}
	S.extraActionRows = {}
	S.extraActionButtons = {}
	S.extraActionStrokes = {}
	S.extraOnceResetters = {}
	S.extraLabels = {}
	S.extraLabelSetters = {}
	S.extraSections = {}
	S.extraDividerLines = {}
	S.extraInputBoxes = {}
	S.extraInputValues = {}
	S.extraInputSetters = {}
	S.extraInputResetters = {}
	S.extraDropdowns = {}
	S.extraDropdownValues = {}
	S.extraDropdownBtns = {}
	S.extraDropdownStrokes = {}
	S.extraDropdownOptionSetters = {}
	S.extraDropdownSetters = {}
	S.extraDropdownResetters = {}
	S.extraMultiDropdowns = {}
	S.extraMultiDropdownValues = {}
	S.extraMultiDropdownBtns = {}
	S.extraMultiDropdownStrokes = {}
	S.extraMultiDropdownRefreshers = {}
	S.extraMultiDropdownOptionSetters = {}
	S.extraMultiDropdownSetters = {}
	S.extraMultiDropdownResetters = {}
	S.extraKeybinds = {}
	S.extraKeybindValues = {}
	S.extraKeybindBtns = {}
	S.extraKeybindStrokes = {}
	S.extraKeybindSetters = {}
	S.extraKeybindResetters = {}
	S.extraColorPickers = {}
	S.extraColorValues = {}
	S.extraColorSetters = {}
	S.extraColorResetters = {}
	S.extraProgressBars = {}
	S.extraProgressSetters = {}
	S.extraBadgeRows = {}
	S.extraThemeRefreshers = {}

	local function bindSafeTap(targetFrame, actionBtn, onTap)
		ScrollGuard.tap(targetFrame, function(xPos)
			if targetFrame:FindFirstChild("DisabledOverlay") then return end
			onTap(xPos)
		end, actionBtn)
	end

	local function snapshotSerializable()
		local out = {}
		for k, v in pairs(S.extraToggleStates) do out[k] = v end
		for k, v in pairs(S.sliderValues) do out[k] = v end
		for k, v in pairs(S.extraInputValues) do out[k] = v end
		for k, v in pairs(S.extraDropdownValues) do out[k] = v end
		for k, v in pairs(S.extraMultiDropdownValues) do out[k] = v end
		for k, v in pairs(S.extraKeybindValues) do out[k] = keyToName(v) or "Unknown" end
		for k, v in pairs(S.extraColorValues) do out[k] = colorToTable(v) end
		for k in pairs(out) do
			if type(k) == "string" and string.sub(k, 1, 2) == "__" then
				out[k] = nil
			end
		end
		return out
	end

	local function collectPersisted()
		local out = {}
		for k, v in pairs(savedValues) do
			out[k] = v
		end
		local snap = snapshotSerializable()
		for id in pairs(persistIds) do
			if snap[id] ~= nil then
				out[id] = snap[id]
			end
		end
		return out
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
			ThemeEffects = options.FX.Enabled,
			ThemeFont = options.FX.FontEnabled,
			Values = collectPersisted(),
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

	local saveQueued = false
	local function queueSave()
		if saveQueued then return end
		saveQueued = true
		task.delay(0.6, function()
			saveQueued = false
			if not isDestroyed then
				saveSettingsNow()
			end
		end)
	end

	local function markPersist(id)
		persistIds[id] = true
	end

	local function touch(id)
		if persistIds[id] then
			queueSave()
		end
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
	refreshChipVisual()
	refreshSettingDrawer()
	applySideLightsVisibility()
	applyLiveStatsVisibility()

	local targetScale = uiScale.Scale

	local function revealMainPanel()
		root.Visible = true
		uiScale.Scale = targetScale * 0.85
		tween(uiScale, { Scale = targetScale }, 0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
	end

	if showIntro and introOverlay then
		task.delay(introHoldTime, function()
			if isDestroyed then return end
			local introFit = introOverlay:GetAttribute("Fit") or 1
			tween(introScale, { Scale = 1.18 * introFit }, 0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			tween(introTitleLbl, { TextTransparency = 1 }, 0.5)
			tween(introSubLbl, { TextTransparency = 1 }, 0.45)
			tween(introLineTop, { BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 2) }, 0.5)
			tween(introLineBottom, { BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 2) }, 0.5)
			tween(introBracketScale, { Scale = 1.35 * introFit }, 0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			for _, t in ipairs(introTicks) do
				tween(t, { BackgroundTransparency = 1 }, 0.45)
			end
			tween(introScrim, { BackgroundTransparency = 1 }, 0.55)
			revealMainPanel()
			task.delay(0.6, function()
				if not isDestroyed and introOverlay and introOverlay.Parent then
					local introHost = introOverlay.Parent
					introOverlay:Destroy()
					if introHost and introHost ~= gui then
						introHost:Destroy()
					end
				end
			end)
		end)
	else
		revealMainPanel()
	end

	-- ============================================================
	-- THEME FX: efek animasi per tema (Sakura, Kemarau, Salju, dst.)
	-- ============================================================
	do
		local rng = Random.new()
		local C3 = Color3.fromRGB
		local function rf(a, b) return a + (b - a) * rng:NextNumber() end
		local function pick(tbl) return tbl[rng:NextInteger(1, #tbl)] end
		local ROUND = UDim.new(0.5, 0)

		local fxLayer = Instance.new("Frame")
		fxLayer.Name = "ThemeFX"
		fxLayer.Size = UDim2.fromScale(1, 1)
		fxLayer.BackgroundTransparency = 1
		fxLayer.BorderSizePixel = 0
		fxLayer.Active = false
		fxLayer.ClipsDescendants = true
		fxLayer.ZIndex = 30
		fxLayer.Parent = frame

		local fxStage = nil
		local fxUpdaters = {}
		local fxCurrent = nil
		local fxAccum, fxClock = 0, 0

		local function addU(fn) fxUpdaters[#fxUpdaters + 1] = fn end

		local function fxBox(parent, w, h, color, transp, corner)
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Size = UDim2.fromOffset(w, h)
			f.BackgroundColor3 = color
			f.BackgroundTransparency = transp
			f.BorderSizePixel = 0
			f.Active = false
			f.ZIndex = 31
			f.Parent = parent
			if corner then
				local c = Instance.new("UICorner")
				c.CornerRadius = corner
				c.Parent = f
			end
			return f
		end

		local function fxDot(parent, size, color, transp)
			return fxBox(parent, size, size, color, transp, ROUND)
		end

		local function fxText(parent, text, size, color)
			local l = Instance.new("TextLabel")
			l.AnchorPoint = Vector2.new(0.5, 0.5)
			l.Size = UDim2.fromOffset(size + 8, size + 8)
			l.BackgroundTransparency = 1
			l.Text = text
			l.TextSize = size
			l.Font = Enum.Font.GothamBold
			l.TextColor3 = color or Color3.new(1, 1, 1)
			l.Active = false
			l.ZIndex = 31
			l.Parent = parent
			return l
		end

		local function fxGradient(inst, rotation, colorKeys, transpKeys)
			local g = Instance.new("UIGradient")
			g.Rotation = rotation
			local ck, tk = {}, {}
			for _, k in ipairs(colorKeys) do ck[#ck + 1] = ColorSequenceKeypoint.new(k[1], k[2]) end
			for _, k in ipairs(transpKeys) do tk[#tk + 1] = NumberSequenceKeypoint.new(k[1], k[2]) end
			g.Color = ColorSequence.new(ck)
			g.Transparency = NumberSequence.new(tk)
			g.Parent = inst
			return g
		end

		local function fxTint(parent, rotation, colorKeys, transpKeys)
			local f = Instance.new("Frame")
			f.Name = "Tint"
			f.Size = UDim2.fromScale(1, 1)
			f.BackgroundColor3 = Color3.new(1, 1, 1)
			f.BorderSizePixel = 0
			f.Active = false
			f.ZIndex = 30
			f.Parent = parent
			fxGradient(f, rotation, colorKeys, transpKeys)
			return f
		end

		local function fxFlower(parent, cx, cy, r)
			for k = 0, 4 do
				local a = math.rad(k * 72)
				local p = fxDot(parent, r * 1.15, pick({ C3(255, 183, 209), C3(255, 205, 224), C3(255, 160, 195) }), 0.08)
				p.Position = UDim2.fromOffset(cx + math.cos(a) * r * 0.8, cy + math.sin(a) * r * 0.8)
			end
			local c = fxDot(parent, r * 0.7, C3(255, 226, 120), 0)
			c.Position = UDim2.fromOffset(cx, cy)
		end

		local FX = {}

		-- ===================== SAKURA =====================
		FX.Sakura = function(stage)
			fxTint(stage, 90, { { 0, C3(255, 170, 205) }, { 1, C3(255, 120, 170) } }, { { 0, 0.86 }, { 0.6, 0.96 }, { 1, 0.9 } })

			local tree = Instance.new("Frame")
			tree.AnchorPoint = Vector2.new(1, 0)
			tree.Position = UDim2.new(1, 0, 0, 40)
			tree.Size = UDim2.fromOffset(112, 56)
			tree.BackgroundTransparency = 1
			tree.ZIndex = 31
			tree.Parent = stage
			local main = fxBox(tree, 108, 3, C3(98, 62, 56), 0.05, ROUND)
			main.Position = UDim2.fromOffset(60, 26)
			main.Rotation = -19
			local twig = fxBox(tree, 40, 2, C3(98, 62, 56), 0.1, ROUND)
			twig.Position = UDim2.fromOffset(46, 16)
			twig.Rotation = -52
			for _, f in ipairs({ { 12, 44, 5.5 }, { 36, 37, 5 }, { 64, 27, 6 }, { 92, 15, 5.5 }, { 104, 24, 4 }, { 40, 9, 4.5 } }) do
				fxFlower(tree, f[1], f[2], f[3])
			end
			addU(function(_, t) tree.Rotation = math.sin(t * 0.8) * 1.6 end)

			for _ = 1, 18 do
				local w = rf(5, 9)
				local p = fxBox(stage, w, w * 0.62, pick({ C3(255, 183, 209), C3(255, 150, 190), C3(255, 215, 228) }), rf(0.15, 0.45), ROUND)
				local x0, y = rf(0, 1), rf(-0.1, 1)
				local vy, amp, fq, ph = rf(0.09, 0.2), rf(0.02, 0.06), rf(0.8, 1.8), rf(0, 6.28)
				local drift, rs = rf(0.01, 0.04), rf(-120, 120)
				addU(function(dt, t)
					y += vy * dt
					x0 += drift * dt
					if y > 1.08 then y = -0.08; x0 = rf(-0.1, 1) end
					if x0 > 1.1 then x0 = -0.1 end
					p.Position = UDim2.fromScale(x0 + math.sin(t * fq + ph) * amp, y)
					p.Rotation += rs * dt
					p.Size = UDim2.fromOffset(w, w * 0.62 * (0.55 + 0.45 * math.abs(math.sin(t * fq * 1.7 + ph))))
				end)
			end
		end

		-- ===================== KEMARAU =====================
		FX.Kemarau = function(stage)
			fxTint(stage, 90, { { 0, C3(255, 196, 110) }, { 1, C3(214, 120, 40) } }, { { 0, 0.88 }, { 0.55, 0.95 }, { 1, 0.8 } })

			local sizes, trs, rings = { 150, 105, 72, 44 }, { 0.93, 0.88, 0.8, 0.5 }, {}
			for i = 1, 4 do
				local d = fxDot(stage, sizes[i], C3(255, 214, 120), trs[i])
				d.Position = UDim2.fromScale(0.9, 0.22)
				rings[i] = d
			end
			addU(function(_, t)
				local k = 1 + 0.06 * math.sin(t * 1.4)
				for i, d in ipairs(rings) do d.Size = UDim2.fromOffset(sizes[i] * k, sizes[i] * k) end
			end)

			for i = 1, 4 do
				local ln = fxBox(stage, 10, 2, C3(255, 230, 170), 0.9, ROUND)
				ln.Size = UDim2.new(0.8, 0, 0, 2)
				local by, ph = 0.66 + i * 0.07, rf(0, 6)
				addU(function(_, t)
					ln.Position = UDim2.fromScale(0.5 + math.sin(t * 1.1 + ph) * 0.08, by + math.sin(t * 2 + ph) * 0.006)
					ln.BackgroundTransparency = 0.86 + 0.08 * math.sin(t * 1.7 + ph)
				end)
			end

			for _ = 1, 24 do
				local d = fxDot(stage, rf(1.5, 3.5), pick({ C3(214, 178, 120), C3(236, 204, 150), C3(190, 150, 96) }), rf(0.35, 0.7))
				local x, y, vx, ph = rf(0, 1), rf(0, 1), rf(0.03, 0.1), rf(0, 6)
				addU(function(dt, t)
					x += vx * dt
					if x > 1.05 then x = -0.05; y = rf(0, 1) end
					d.Position = UDim2.fromScale(x, y + math.sin(t * 1.3 + ph) * 0.02)
				end)
			end

			for _ = 1, 5 do
				local l = fxBox(stage, rf(8, 11), 4, pick({ C3(139, 90, 43), C3(165, 110, 50), C3(120, 76, 36) }), 0.15, ROUND)
				local x, y, vx, vy, rs, ph = rf(0, 1), rf(0.1, 0.8), rf(0.05, 0.11), rf(0.01, 0.04), rf(90, 240), rf(0, 6)
				addU(function(dt, t)
					x += vx * dt
					y += vy * dt
					if x > 1.06 or y > 1.05 then x = -0.06; y = rf(0.05, 0.6) end
					l.Position = UDim2.fromScale(x, y + math.sin(t * 2 + ph) * 0.015)
					l.Rotation += rs * dt
				end)
			end
		end

		-- ===================== SALJU =====================
		FX.Salju = function(stage)
			fxTint(stage, 90, { { 0, C3(190, 225, 255) }, { 1, C3(120, 170, 230) } }, { { 0, 0.86 }, { 0.5, 0.96 }, { 1, 0.9 } })

			local mound = fxBox(stage, 10, 16, C3(240, 248, 255), 0)
			mound.Size = UDim2.new(1, 0, 0, 18)
			mound.AnchorPoint = Vector2.new(0, 1)
			mound.Position = UDim2.fromScale(0, 1)
			fxGradient(mound, 90, { { 0, C3(240, 248, 255) }, { 1, C3(255, 255, 255) } }, { { 0, 1 }, { 1, 0.4 } })

			for _ = 1, 36 do
				local s = rf(1.5, 4.5)
				local d = fxDot(stage, s, Color3.new(1, 1, 1), math.clamp(0.6 - s * 0.09, 0.08, 0.6))
				local x, y, vy, amp, fq, ph = rf(0, 1), rf(-0.1, 1), 0.04 + s * 0.025, rf(0.01, 0.04), rf(0.6, 1.6), rf(0, 6.28)
				addU(function(dt, t)
					y += vy * dt
					if y > 1.04 then y = -0.04; x = rf(0, 1) end
					d.Position = UDim2.fromScale(x + math.sin(t * fq + ph) * amp, y)
				end)
			end

			for _ = 1, 4 do
				local f = fxText(stage, "❄", rf(11, 16), C3(220, 240, 255))
				f.TextTransparency = 0.3
				local x, y, vy, rs, ph = rf(0, 1), rf(-0.1, 1), rf(0.04, 0.08), rf(-50, 50), rf(0, 6)
				addU(function(dt, t)
					y += vy * dt
					if y > 1.06 then y = -0.06; x = rf(0, 1) end
					f.Position = UDim2.fromScale(x + math.sin(t * 0.9 + ph) * 0.03, y)
					f.Rotation += rs * dt
				end)
			end
		end

		-- ===================== HALLOWEEN =====================
		FX.Halloween = function(stage)
			fxTint(stage, 90, { { 0, C3(120, 60, 180) }, { 1, C3(255, 120, 20) } }, { { 0, 0.86 }, { 0.5, 0.96 }, { 1, 0.82 } })

			for _ = 1, 7 do
				local col = pick({ C3(255, 140, 30), C3(170, 90, 255), C3(255, 170, 60) })
				local halo = fxDot(stage, 20, col, 0.85)
				local core = fxDot(stage, 6, col, 0.3)
				local bx, by, rx, ry, sp, ph = rf(0.05, 0.95), rf(0.2, 0.9), rf(0.02, 0.06), rf(0.02, 0.05), rf(0.4, 1), rf(0, 6.28)
				addU(function(_, t)
					local px = bx + math.cos(t * sp + ph) * rx
					local py = by + math.sin(t * sp * 1.3 + ph) * ry
					halo.Position = UDim2.fromScale(px, py)
					core.Position = UDim2.fromScale(px, py)
					local pulse = 0.5 + 0.5 * math.sin(t * 2.4 + ph)
					halo.BackgroundTransparency = 0.9 - pulse * 0.12
					core.BackgroundTransparency = 0.5 - pulse * 0.25
				end)
			end

			for _ = 1, 4 do
				local bat = fxText(stage, "🦇", rf(14, 18))
				local off, sp, base, ph = rf(0, 1.3), rf(0.04, 0.08), rf(0.2, 0.75), rf(0, 6)
				addU(function(_, t)
					local x = ((t * sp + off) % 1.3) - 0.15
					bat.Position = UDim2.fromScale(x, base + math.sin(t * 1.3 + ph) * 0.07 + math.sin(t * 9 + ph) * 0.008)
					bat.Rotation = math.sin(t * 7 + ph) * 14
				end)
			end

			local glow = fxDot(stage, 44, C3(255, 140, 20), 0.8)
			glow.Position = UDim2.fromScale(0.07, 0.93)
			local pump = fxText(stage, "🎃", 24)
			pump.Position = UDim2.fromScale(0.07, 0.93)
			addU(function(_, t)
				local bob = math.sin(t * 1.6) * 2
				pump.Position = UDim2.new(0.07, 0, 0.93, bob)
				glow.BackgroundTransparency = 0.78 + 0.08 * math.sin(t * 9) + 0.05 * math.sin(t * 23)
			end)

			local thread = fxBox(stage, 1, 10, C3(200, 200, 210), 0.5)
			thread.AnchorPoint = Vector2.new(0.5, 0)
			local spider = fxText(stage, "🕷", 13)
			addU(function(_, t)
				local len = 0.16 + 0.06 * math.sin(t * 0.7)
				thread.Position = UDim2.fromScale(0.86, 0)
				thread.Size = UDim2.new(0, 1, len, 0)
				spider.Position = UDim2.fromScale(0.86, len)
			end)
		end

		-- ===================== HUJAN =====================
		FX.Hujan = function(stage)
			fxTint(stage, 90, { { 0, C3(80, 100, 130) }, { 1, C3(40, 60, 90) } }, { { 0, 0.78 }, { 0.5, 0.9 }, { 1, 0.8 } })

			for _ = 1, 42 do
				local d = fxBox(stage, 1.2, rf(8, 15), C3(170, 205, 240), rf(0.45, 0.75))
				d.Rotation = 12
				local x, y, vy = rf(-0.1, 1.15), rf(0, 1), rf(0.9, 1.5)
				addU(function(dt)
					y += vy * dt
					x -= vy * dt * 0.1
					if y > 1.05 then y = -0.05; x = rf(0, 1.2) end
					d.Position = UDim2.fromScale(x, y)
				end)
			end

			for _ = 1, 7 do
				local r = fxBox(stage, 4, 2, Color3.new(1, 1, 1), 1, ROUND)
				local st = Instance.new("UIStroke")
				st.Color = C3(190, 220, 250)
				st.Thickness = 1
				st.Transparency = 1
				st.Parent = r
				local life, x, y = rf(0, 1), rf(0.05, 0.95), rf(0.93, 0.995)
				addU(function(dt)
					life += dt * 1.1
					if life > 1 then life = 0; x = rf(0.05, 0.95); y = rf(0.93, 0.995) end
					r.Position = UDim2.fromScale(x, y)
					r.Size = UDim2.fromOffset(4 + life * 20, 2 + life * 7)
					st.Transparency = 0.35 + life * 0.65
				end)
			end

			local flash = fxBox(stage, 10, 10, Color3.new(1, 1, 1), 1)
			flash.Size = UDim2.fromScale(1, 1)
			flash.Position = UDim2.fromScale(0.5, 0.5)
			flash.ZIndex = 32
			local nextF, ft = nil, nil
			addU(function(dt, t)
				if not nextF then nextF = t + rf(4, 9) end
				if not ft and t > nextF then ft = 0 end
				if ft then
					ft += dt
					local a = 0
					if ft < 0.07 then a = 0.22
					elseif ft < 0.13 then a = 0.04
					elseif ft < 0.2 then a = 0.18
					elseif ft < 0.6 then a = 0.18 * (1 - (ft - 0.2) / 0.4)
					else ft = nil; nextF = t + rf(5, 12) end
					flash.BackgroundTransparency = 1 - a
				end
			end)
		end

		-- ===================== CERAH =====================
		FX.Cerah = function(stage)
			fxTint(stage, 90, { { 0, C3(150, 215, 255) }, { 1, C3(255, 245, 190) } }, { { 0, 0.84 }, { 0.6, 0.95 }, { 1, 0.88 } })

			local sx, sy = 0.9, 0.22
			local rays = {}
			for i = 0, 7 do
				local c = Instance.new("Frame")
				c.AnchorPoint = Vector2.new(0.5, 0.5)
				c.Position = UDim2.fromScale(sx, sy)
				c.Size = UDim2.fromOffset(112, 112)
				c.BackgroundTransparency = 1
				c.ZIndex = 31
				c.Parent = stage
				local ray = fxBox(c, 4, 30, C3(255, 236, 150), 0.3, ROUND)
				ray.AnchorPoint = Vector2.new(0.5, 0)
				ray.Position = UDim2.fromScale(0.5, 0)
				fxGradient(ray, 90, { { 0, C3(255, 236, 150) }, { 1, C3(255, 220, 100) } }, { { 0, 1 }, { 1, 0.5 } })
				rays[#rays + 1] = { c = c, base = i * 45 }
			end
			local sizes, trs, discs = { 96, 66, 44, 28 }, { 0.92, 0.82, 0.62, 0.15 }, {}
			for i = 1, 4 do
				local d = fxDot(stage, sizes[i], C3(255, 232, 120), trs[i])
				d.Position = UDim2.fromScale(sx, sy)
				discs[i] = d
			end
			addU(function(_, t)
				local k = 1 + 0.05 * math.sin(t * 1.6)
				for i, d in ipairs(discs) do d.Size = UDim2.fromOffset(sizes[i] * k, sizes[i] * k) end
				for _, r in ipairs(rays) do r.c.Rotation = r.base + t * 12 end
			end)

			for _ = 1, 3 do
				local cl = Instance.new("Frame")
				cl.AnchorPoint = Vector2.new(0.5, 0.5)
				cl.Size = UDim2.fromOffset(64, 24)
				cl.BackgroundTransparency = 1
				cl.ZIndex = 31
				cl.Parent = stage
				fxBox(cl, 40, 12, Color3.new(1, 1, 1), 0.78, ROUND).Position = UDim2.fromOffset(32, 16)
				fxBox(cl, 28, 16, Color3.new(1, 1, 1), 0.78, ROUND).Position = UDim2.fromOffset(24, 10)
				fxBox(cl, 24, 13, Color3.new(1, 1, 1), 0.78, ROUND).Position = UDim2.fromOffset(42, 11)
				local x, y, v = rf(-0.1, 1), rf(0.15, 0.7), rf(0.012, 0.03)
				addU(function(dt)
					x += v * dt
					if x > 1.15 then x = -0.15; y = rf(0.15, 0.7) end
					cl.Position = UDim2.fromScale(x, y)
				end)
			end

			for _ = 1, 12 do
				local sp = fxDot(stage, rf(2, 4), pick({ C3(255, 255, 255), C3(255, 244, 170) }), 0.5)
				sp.Position = UDim2.fromScale(rf(0.03, 0.97), rf(0.1, 0.95))
				local f, ph = rf(1.2, 3), rf(0, 6)
				addU(function(_, t) sp.BackgroundTransparency = 0.2 + 0.75 * math.abs(math.sin(t * f + ph)) end)
			end
		end

		-- ===================== SUNSET =====================
		FX.Sunset = function(stage)
			fxTint(stage, 90, {
				{ 0, C3(130, 70, 170) }, { 0.5, C3(255, 100, 130) }, { 1, C3(255, 150, 60) },
			}, { { 0, 0.85 }, { 0.5, 0.9 }, { 1, 0.74 } })

			local sizes, trs, sun = { 170, 124, 88, 58 }, { 0.9, 0.8, 0.6, 0.28 }, {}
			local cols = { C3(255, 140, 80), C3(255, 130, 70), C3(255, 120, 60), C3(255, 170, 90) }
			for i = 1, 4 do
				local d = fxDot(stage, sizes[i], cols[i], trs[i])
				d.Position = UDim2.fromScale(0.5, 1.02)
				sun[i] = d
			end
			addU(function(_, t)
				local k = 1 + 0.04 * math.sin(t * 1.1)
				for i, d in ipairs(sun) do
					d.Size = UDim2.fromOffset(sizes[i] * k, sizes[i] * k)
					d.Position = UDim2.new(0.5, 0, 1.02, math.sin(t * 0.5) * 3)
				end
			end)

			for i = 1, 3 do
				local s = fxBox(stage, rf(90, 140), rf(5, 8), pick({ C3(255, 150, 170), C3(255, 190, 120) }), 0.78, ROUND)
				local x, y, v = rf(0, 1), 0.14 + i * 0.12, rf(0.01, 0.025)
				addU(function(dt)
					x += v * dt
					if x > 1.2 then x = -0.2 end
					s.Position = UDim2.fromScale(x, y)
				end)
			end

			for i = 1, 3 do
				local b = Instance.new("Frame")
				b.AnchorPoint = Vector2.new(0.5, 0.5)
				b.Size = UDim2.fromOffset(16, 8)
				b.BackgroundTransparency = 1
				b.ZIndex = 31
				b.Parent = stage
				local wl = fxBox(b, 8, 1.6, C3(60, 30, 60), 0.15, ROUND)
				wl.AnchorPoint = Vector2.new(1, 0.5)
				wl.Position = UDim2.fromScale(0.5, 0.5)
				local wr = fxBox(b, 8, 1.6, C3(60, 30, 60), 0.15, ROUND)
				wr.AnchorPoint = Vector2.new(0, 0.5)
				wr.Position = UDim2.fromScale(0.5, 0.5)
				local off, sp, base, ph = rf(0, 1.3), rf(0.03, 0.06), 0.18 + i * 0.1, rf(0, 6)
				addU(function(_, t)
					local fl = math.sin(t * 6 + ph) * 28
					wl.Rotation = -fl
					wr.Rotation = fl
					b.Position = UDim2.fromScale(((t * sp + off) % 1.3) - 0.15, base + math.sin(t * 0.9 + ph) * 0.03)
				end)
			end

			for _ = 1, 12 do
				local e = fxDot(stage, rf(1.5, 3), pick({ C3(255, 190, 90), C3(255, 130, 90) }), 0.4)
				local x, y, vy, ph = rf(0, 1), rf(0, 1), rf(0.03, 0.08), rf(0, 6)
				addU(function(dt, t)
					y -= vy * dt
					if y < -0.05 then y = 1.05; x = rf(0, 1) end
					e.Position = UDim2.fromScale(x + math.sin(t + ph) * 0.02, y)
					e.BackgroundTransparency = 0.3 + 0.6 * (1 - y)
				end)
			end
		end

		-- ===================== BINTANG (malam penuh bintang) =====================
		FX.Bintang = function(stage)
			fxTint(stage, 90, { { 0, C3(40, 30, 110) }, { 1, C3(10, 12, 40) } }, { { 0, 0.82 }, { 1, 0.9 } })

			local aurora = fxBox(stage, 10, 10, Color3.new(1, 1, 1), 0)
			aurora.Size = UDim2.fromScale(1, 0.5)
			aurora.AnchorPoint = Vector2.new(0, 0)
			aurora.Position = UDim2.fromScale(0, 0)
			local ag = fxGradient(aurora, 90, {
				{ 0, C3(60, 220, 180) }, { 0.5, C3(120, 140, 255) }, { 1, C3(180, 100, 255) },
			}, { { 0, 1 }, { 0.35, 0.9 }, { 0.7, 0.94 }, { 1, 1 } })
			addU(function(_, t)
				ag.Offset = Vector2.new(0, math.sin(t * 0.35) * 0.12)
				aurora.Position = UDim2.fromScale(math.sin(t * 0.2) * 0.03, 0)
			end)

			for _ = 1, 38 do
				local s = rf(1, 2.6)
				local d = fxDot(stage, s, pick({ Color3.new(1, 1, 1), C3(190, 210, 255), C3(255, 240, 190) }), 0.4)
				d.Position = UDim2.fromScale(rf(0.02, 0.98), rf(0.02, 0.98))
				local f, ph = rf(0.8, 2.6), rf(0, 6.28)
				addU(function(_, t) d.BackgroundTransparency = 0.15 + 0.8 * (0.5 + 0.5 * math.sin(t * f + ph)) end)
			end

			for _ = 1, 3 do
				local st = fxText(stage, "✦", rf(9, 13), C3(255, 244, 200))
				st.Position = UDim2.fromScale(rf(0.05, 0.8), rf(0.1, 0.9))
				local f, ph = rf(0.6, 1.4), rf(0, 6)
				addU(function(_, t)
					st.TextTransparency = 0.2 + 0.7 * (0.5 + 0.5 * math.sin(t * f + ph))
					st.Rotation = math.sin(t * f + ph) * 12
				end)
			end

			local mx, my = 0.9, 0.22
			local halos = { { 70, 0.93 }, { 48, 0.86 }, { 34, 0.72 } }
			local hd = {}
			for i, h in ipairs(halos) do
				hd[i] = fxDot(stage, h[1], C3(235, 235, 200), h[2])
				hd[i].Position = UDim2.fromScale(mx, my)
			end
			local moon = fxDot(stage, 22, C3(246, 242, 208), 0.05)
			moon.Position = UDim2.fromScale(mx, my)
			for _, c in ipairs({ { -4, -3, 5 }, { 3, 2, 4 }, { -2, 5, 3 } }) do
				local cr = fxDot(moon, c[3], C3(214, 206, 166), 0.35)
				cr.Position = UDim2.new(0.5, c[1], 0.5, c[2])
			end
			addU(function(_, t)
				for i, h in ipairs(halos) do
					local k = 1 + 0.05 * math.sin(t * 0.9 + i)
					hd[i].Size = UDim2.fromOffset(h[1] * k, h[1] * k)
				end
			end)

			local meteor = fxBox(stage, 36, 1.6, Color3.new(1, 1, 1), 0, ROUND)
			meteor.Rotation = 28
			meteor.Visible = false
			fxGradient(meteor, 0, { { 0, Color3.new(1, 1, 1) }, { 1, Color3.new(1, 1, 1) } }, { { 0, 1 }, { 1, 0 } })
			local nextM, mt, sx0, sy0 = nil, nil, 0, 0
			addU(function(dt, t)
				if not nextM then nextM = t + rf(2, 5) end
				if not mt and t > nextM then
					mt = 0
					sx0, sy0 = rf(0.1, 0.65), rf(0.02, 0.3)
					meteor.Visible = true
				end
				if mt then
					mt += dt
					local p = mt / 0.9
					if p >= 1 then
						mt = nil
						meteor.Visible = false
						nextM = t + rf(4, 9)
					else
						meteor.Position = UDim2.fromScale(sx0 + p * 0.35, sy0 + p * 0.3)
						meteor.BackgroundTransparency = math.clamp(p * 1.1 - 0.1, 0, 1)
					end
				end
			end)
		end

		-- ===================== KONTROL =====================
		local function fxStop()
			table.clear(fxUpdaters)
			if fxStage then
				fxStage:Destroy()
				fxStage = nil
			end
		end

		local function fxApply(name)
			fxCurrent = name
			fxStop()
			local builder = name and FX[name]
			if not builder or not options.FX.Enabled then return end
			fxStage = Instance.new("Frame")
			fxStage.Name = "Stage"
			fxStage.Size = UDim2.fromScale(1, 1)
			fxStage.BackgroundTransparency = 1
			fxStage.BorderSizePixel = 0
			fxStage.Active = false
			fxStage.ZIndex = 30
			fxStage.Parent = fxLayer
			local ok, err = pcall(builder, fxStage)
			if not ok then
				warn("[YonohubGui FX] " .. tostring(err))
				fxStop()
			end
		end

		local function fxRunAll(step)
			for i = 1, #fxUpdaters do
				fxUpdaters[i](step, fxClock)
			end
		end

		track(RunService.Heartbeat:Connect(function(dt)
			if isDestroyed or #fxUpdaters == 0 or not root.Visible then return end
			fxAccum += dt
			if fxAccum < 1 / 30 then return end
			local step = math.min(fxAccum, 0.1)
			fxAccum = 0
			fxClock += step
			local ok, err = pcall(fxRunAll, step)
			if not ok then
				warn("[YonohubGui FX] " .. tostring(err))
				fxStop()
			end
		end))

		options.FX.Apply = fxApply
		options.FX.Refresh = function() fxApply(fxCurrent) end
	end

	-- ============================================================
	-- THEME FONT: font mengikuti tema (regular/bold dipetakan dari Gotham)
	-- ============================================================
	do
		local baseFont = setmetatable({}, { __mode = "k" })
		local current = nil
		local GOTHAM = {
			[Enum.Font.Gotham] = false,
			[Enum.Font.GothamMedium] = false,
			[Enum.Font.GothamSemibold] = true,
			[Enum.Font.GothamBold] = true,
			[Enum.Font.GothamBlack] = true,
		}

		local function style(i)
			if not (i:IsA("TextLabel") or i:IsA("TextButton") or i:IsA("TextBox")) then return end
			local b = baseFont[i]
			if b == nil then
				if not current then return end
				if i:FindFirstAncestor("ThemeFX") then baseFont[i] = false return end
				local isBold = GOTHAM[i.Font]
				if isBold == nil then baseFont[i] = false return end
				b = { font = i.Font, bold = isBold }
				baseFont[i] = b
			elseif b == false then
				return
			end
			if current then
				i.Font = b.bold and current.Bold or current.Regular
			else
				i.Font = b.font
			end
		end

		options.FX.ApplyFont = function(themeData)
			current = (options.FX.FontEnabled and themeData and themeData.Font) or nil
			for _, d in ipairs(gui:GetDescendants()) do
				style(d)
			end
		end
		options.FX.RefreshFont = function()
			local t = ColorThemes[currentThemeName]
			options.FX.ApplyFont(t)
		end

		track(gui.DescendantAdded:Connect(function(d)
			if current or baseFont[d] ~= nil then
				task.defer(style, d)
			end
		end))
	end

	local controller = {
		ScreenGui = gui,
		MainPanel = frame,
		RootPanel = root,
		Header = headerBar,
		Content = content,
		MainPage = mainPage,
		SettingPage = settingPage,
		ThemePage = settingPage,
		ProfileCard = profileCard,
		FooterFrame = footerFrame,
		FooterLabel = footerLabel,
		RightFooterLabel = rightFooterLabel,
		Themes = ThemeOrder,
		Palette = PalettePresets,
	}

	-- Transparansi untuk komponen yang ditambahkan setelah SetTransparency
	local transpQueued = false
	scheduleTransp = function()
		if transpQueued or currentTransparencyPercent <= 0 then return end
		transpQueued = true
		task.defer(function()
			transpQueued = false
			if not isDestroyed then
				controller:SetTransparency(currentTransparencyPercent, false)
			end
		end)
	end

	-- === METHOD HUB & STATE ===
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

	function controller:ToggleActiveState(fireCallback)
		self:SetActiveState(not hubActive, fireCallback)
		return hubActive
	end

	function controller:SetStatus(text)
		customStatus = text
		refreshVisual()
	end

	function controller:GetStatus()
		return customStatus or (hubActive and activeSubtitle or idleSubtitle)
	end

	function controller:Notify(text, kind, duration)
		notify(text, kind, duration)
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

	function controller:SetSettingOpen(open)
		isSettingOpen = open == true
		if isSettingOpen and isMinimized then
			isMinimized = false
			applyMinimizeState(false)
			return
		end
		refreshSettingDrawer()
	end

	function controller:IsSettingOpen()
		return isSettingOpen
	end

	function controller:Minimize(minimized, instant)
		if minimized == nil then
			isMinimized = not isMinimized
		else
			isMinimized = minimized == true
		end
		applyMinimizeState(instant == true)
	end

	function controller:IsMinimized()
		return isMinimized
	end

	function controller:IsVisible()
		return not isDestroyed and root.Visible == true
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

	-- === EVENT LISTENER ===
	local function addListener(name, cb)
		if type(cb) ~= "function" then return function() end end
		table.insert(listeners[name], cb)
		return function()
			local idx = table.find(listeners[name], cb)
			if idx then
				table.remove(listeners[name], idx)
			end
		end
	end

	function controller:OnThemeChanged(cb)
		return addListener("ThemeChanged", cb)
	end

	function controller:OnVisibleChanged(cb)
		return addListener("VisibleChanged", cb)
	end

	function controller:OnMinimize(cb)
		return addListener("Minimized", cb)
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
			if avatarStroke then avatarStroke.Color = themeData.Accent end
			if floatBtnRef then
				local fStroke = floatBtnRef:FindFirstChildOfClass("UIStroke")
				if fStroke then fStroke.Color = themeData.Accent end
			end
			for _, fill in ipairs(S.sliderFills) do
				fill.BackgroundColor3 = themeData.Accent
			end
			for idx, aBtn in ipairs(S.extraActionButtons) do
				aBtn.BackgroundColor3 = themeData.Accent
				if S.extraActionStrokes[idx] then
					S.extraActionStrokes[idx].Color = lightenColor(themeData.Accent, 0.35)
				end
			end
			for _, dStroke in ipairs(S.extraDropdownStrokes) do
				dStroke.Color = lightenColor(themeData.Accent, 0.35)
			end
			for _, mdStroke in ipairs(S.extraMultiDropdownStrokes) do
				mdStroke.Color = lightenColor(themeData.Accent, 0.35)
			end
			for _, kStroke in ipairs(S.extraKeybindStrokes) do
				kStroke.Color = lightenColor(themeData.Accent, 0.35)
			end
			for _, pb in ipairs(S.extraProgressBars) do
				if pb.fill then pb.fill.BackgroundColor3 = themeData.Accent end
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
			for _, dBtn in ipairs(S.extraDropdownBtns) do
				dBtn.BackgroundColor3 = themeData.HeaderBg
			end
			for _, mdBtn in ipairs(S.extraMultiDropdownBtns) do
				mdBtn.BackgroundColor3 = themeData.HeaderBg
			end
			for _, iBox in ipairs(S.extraInputBoxes) do
				if iBox:IsA("TextBox") then
					iBox.BackgroundColor3 = themeData.HeaderBg
				end
			end
			for _, kBtn in ipairs(S.extraKeybindBtns) do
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
			closeBtn.BackgroundColor3 = themeData.RowBg
			if not isSettingOpen then
				settingBtn.BackgroundColor3 = themeData.RowBg
			end
			if profileCard then profileCard.BackgroundColor3 = themeData.RowBg end
			for _, sRow in ipairs(S.sliderRows) do
				sRow.BackgroundColor3 = themeData.RowBg
			end
			for _, tRow in ipairs(S.extraToggleRows) do
				tRow.BackgroundColor3 = themeData.RowBg
			end
			for _, aRow in ipairs(S.extraActionRows) do
				aRow.BackgroundColor3 = themeData.RowBg
			end
			for _, lRow in ipairs(S.extraLabels) do
				lRow.BackgroundColor3 = themeData.RowBg
			end
			for _, sec in ipairs(S.extraSections) do
				sec.BackgroundColor3 = themeData.RowBg
			end
			for _, dd in ipairs(S.extraDropdowns) do
				dd.BackgroundColor3 = themeData.RowBg
			end
			for _, mdd in ipairs(S.extraMultiDropdowns) do
				mdd.BackgroundColor3 = themeData.RowBg
			end
			for _, kb in ipairs(S.extraKeybinds) do
				kb.BackgroundColor3 = themeData.RowBg
			end
			for _, cp in ipairs(S.extraColorPickers) do
				cp.BackgroundColor3 = themeData.RowBg
			end
			for _, pb in ipairs(S.extraProgressBars) do
				if pb.row then pb.row.BackgroundColor3 = themeData.RowBg end
			end
			for _, br in ipairs(S.extraBadgeRows) do
				br.BackgroundColor3 = themeData.RowBg
			end
		end
		if themeData.Stroke then
			currentStrokeColor = themeData.Stroke
			panelStroke.Color = themeData.Stroke
			minimizeBtnStroke.Color = lightenColor(themeData.Stroke, 0.25)
			closeBtnStroke.Color = lightenColor(themeData.Stroke, 0.2)
			for _, rStroke in ipairs(rowStrokesList) do
				if rStroke and rStroke.Parent then
					rStroke.Color = lightenColor(themeData.Stroke, 0.2)
				end
			end
			-- FIX: garis divider adalah Frame, bukan UIStroke
			for _, line in ipairs(S.extraDividerLines) do
				if line and line.Parent then
					line.BackgroundColor3 = themeData.Stroke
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
		for _, refreshFn in ipairs(S.extraMultiDropdownRefreshers) do
			refreshFn()
		end
		for _, refreshFn in ipairs(S.extraThemeRefreshers) do
			refreshFn()
		end
		refreshTabVisual()
		refreshSideLightColors()
		refreshAllToggleThemes()
		refreshSettingDrawer()
		refreshVisual()
		refreshChipVisual()
		if options.FX.Apply then options.FX.Apply(themeData.Effect) end
		if options.FX.ApplyFont then options.FX.ApplyFont(themeData) end
		if shouldSave ~= false then
			saveSettingsNow()
		end
		fireEvent("ThemeChanged", currentThemeName, themeData)
		return true
	end

	function controller:SetThemeEffects(enabled, shouldSave)
		options.FX.Enabled = enabled == true
		if options.FX.Refresh then options.FX.Refresh() end
		if options.FX.Btn then
			options.FX.Btn.Text = "Theme FX: " .. (options.FX.Enabled and "ON" or "OFF")
		end
		if shouldSave ~= false then saveSettingsNow() end
		return options.FX.Enabled
	end

	function controller:SetThemeFont(enabled, shouldSave)
		options.FX.FontEnabled = enabled == true
		if options.FX.RefreshFont then options.FX.RefreshFont() end
		if options.FX.FontBtn then
			options.FX.FontBtn.Text = "Theme Font: " .. (options.FX.FontEnabled and "ON" or "OFF")
		end
		if shouldSave ~= false then saveSettingsNow() end
		return options.FX.FontEnabled
	end

	function controller:GetThemeFont()
		return options.FX.FontEnabled
	end

	function controller:GetThemeEffects()
		return options.FX.Enabled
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

	-- FIX: transparansi disimpan relatif ke nilai dasar, sehingga bisa diturunkan kembali
	local baseTransp = setmetatable({}, { __mode = "k" })
	local function applyTransp(inst, p)
		if not inst or not inst.Parent then return end
		if baseTransp[inst] == nil then
			baseTransp[inst] = inst.BackgroundTransparency
		end
		inst.BackgroundTransparency = math.max(p, baseTransp[inst])
	end

	function controller:SetTransparency(percent, shouldSave)
		local pct = math.clamp(tonumber(percent) or 0, 0, 90)
		currentTransparencyPercent = pct
		local p = pct / 100
		opacityFill.Size = UDim2.fromScale(p / 0.9, 1)
		opacityLabel.Text = ("Transparency: %d%%"):format(math.floor(pct + 0.5))

		local singles = {
			frame, headerBar, headerFix, themeCard, opacityCard, miscCard,
			extraSettingCard, statsSettingCard, resetAllCard, liveStatsBar, profileCard,
		}
		for _, inst in ipairs(singles) do
			applyTransp(inst, p)
		end

		local groups = {
			S.extraToggleRows, S.extraActionRows, S.extraLabels, S.extraSections, S.extraDropdowns,
			S.extraMultiDropdowns, S.extraKeybinds, S.extraColorPickers, S.sliderRows, S.extraBadgeRows,
		}
		for _, group in ipairs(groups) do
			for _, inst in ipairs(group) do
				applyTransp(inst, p)
			end
		end
		for _, pb in ipairs(S.extraProgressBars) do
			applyTransp(pb.row, p)
		end

		for idx, sh in ipairs(shadows) do
			sh.BackgroundTransparency = math.clamp(0.3 + (idx - 1) * 0.16 + p * 0.5, 0, 1)
		end
		if shouldSave ~= false then
			saveSettingsNow()
		end
	end

	function controller:GetTransparency()
		return currentTransparencyPercent
	end

	-- === UNIVERSAL GETTER / SETTER / ITEM MANAGEMENT ===
	function controller:GetValue(id)
		if S.extraToggleStates[id] ~= nil then return S.extraToggleStates[id] end
		if S.sliderValues[id] ~= nil then return S.sliderValues[id] end
		if S.extraInputValues[id] ~= nil then return S.extraInputValues[id] end
		if S.extraDropdownValues[id] ~= nil then return S.extraDropdownValues[id] end
		if S.extraMultiDropdownValues[id] ~= nil then return S.extraMultiDropdownValues[id] end
		if S.extraKeybindValues[id] ~= nil then return S.extraKeybindValues[id] end
		if S.extraColorValues[id] ~= nil then return S.extraColorValues[id] end
		return nil
	end

	-- FIX: semua tipe komponen kini memperbarui UI dan (opsional) memanggil callback
	function controller:SetValue(id, value, fireCallback)
		local fire = fireCallback == true
		if S.extraToggleSetters[id] then
			S.extraToggleSetters[id](value == true, fire)
			return true
		end
		if S.extraSliderSetters[id] then
			S.extraSliderSetters[id](value, fire)
			return true
		end
		if S.extraInputSetters[id] then
			S.extraInputSetters[id](value, fire)
			return true
		end
		if S.extraDropdownSetters[id] then
			return S.extraDropdownSetters[id](value, fire)
		end
		if S.extraMultiDropdownSetters[id] then
			return S.extraMultiDropdownSetters[id](value, fire)
		end
		if S.extraKeybindSetters[id] then
			return S.extraKeybindSetters[id](value, fire)
		end
		if S.extraColorSetters[id] then
			return S.extraColorSetters[id](value, fire)
		end
		return false
	end

	function controller:GetValues()
		local snapshot = {}
		for k, v in pairs(S.extraToggleStates) do snapshot[k] = v end
		for k, v in pairs(S.sliderValues) do snapshot[k] = v end
		for k, v in pairs(S.extraInputValues) do snapshot[k] = v end
		for k, v in pairs(S.extraDropdownValues) do snapshot[k] = v end
		for k, v in pairs(S.extraMultiDropdownValues) do snapshot[k] = v end
		for k, v in pairs(S.extraKeybindValues) do snapshot[k] = v end
		for k, v in pairs(S.extraColorValues) do snapshot[k] = v end
		return snapshot
	end

	function controller:SetValues(map, fireCallback)
		if type(map) ~= "table" then return end
		for id, val in pairs(map) do
			self:SetValue(id, val, fireCallback)
		end
	end

	function controller:SetLabelText(idOrHandle, newText)
		if type(idOrHandle) == "table" and type(idOrHandle.SetText) == "function" then
			idOrHandle:SetText(newText)
			return true
		end
		if type(idOrHandle) == "string" and S.extraLabelSetters[idOrHandle] then
			S.extraLabelSetters[idOrHandle](tostring(newText))
			return true
		end
		return false
	end

	-- Generik: ganti teks label komponen apa pun (toggle, button, slider, dropdown, dll)
	function controller:SetLabel(id, newText)
		local txt = tostring(newText)
		if S.sliderLabelSetters[id] then
			S.sliderLabelSetters[id](txt)
			return true
		end
		if S.extraLabelSetters[id] then
			S.extraLabelSetters[id](txt)
			return true
		end
		local reg = itemRegistryById[id]
		if reg and reg.frame then
			for _, child in ipairs(reg.frame:GetChildren()) do
				if child:IsA("TextLabel") then
					child.Text = txt
					return true
				end
			end
		end
		return false
	end

	function controller:GetItem(id)
		local reg = itemRegistryById[id]
		return reg and reg.frame or nil
	end

	function controller:SetEnabled(id, enabled)
		local reg = itemRegistryById[id]
		if not reg or not reg.frame or not reg.frame.Parent then return false end
		local overlay = reg.frame:FindFirstChild("DisabledOverlay")
		if enabled == false then
			if not overlay then
				overlay = Instance.new("TextButton")
				overlay.Name = "DisabledOverlay"
				overlay.Size = UDim2.fromScale(1, 1)
				overlay.BackgroundColor3 = Color3.new(0, 0, 0)
				overlay.BackgroundTransparency = 0.55
				overlay.BorderSizePixel = 0
				overlay.Text = ""
				overlay.AutoButtonColor = false
				overlay.ZIndex = 40
				overlay.Parent = reg.frame
				addCorner(overlay, 9)
			end
		elseif overlay then
			overlay:Destroy()
		end
		return true
	end

	function controller:SetToggleValue(id, newState, fireCallback)
		local setter = S.extraToggleSetters[id]
		if type(setter) == "function" then
			setter(newState == true, fireCallback == true)
			return true
		end
		return false
	end

	function controller:SetSliderValue(id, newVal, fireCallback)
		local setter = S.extraSliderSetters[id]
		if type(setter) == "function" then
			setter(newVal, fireCallback == true)
			return true
		end
		return false
	end

	function controller:SetInputValue(id, newText, fireCallback)
		local setter = S.extraInputSetters[id]
		if type(setter) == "function" then
			setter(newText, fireCallback == true)
			return true
		end
		return false
	end

	function controller:SetDropdownOptions(id, newOptions, newDefault, fireCallback)
		local setter = S.extraDropdownOptionSetters[id]
		if type(setter) == "function" then
			setter(newOptions, newDefault, fireCallback == true)
			return true
		end
		return false
	end

	function controller:SetMultiDropdownOptions(id, newOptions, newDefaultList, fireCallback)
		local setter = S.extraMultiDropdownOptionSetters[id]
		if type(setter) == "function" then
			setter(newOptions, newDefaultList, fireCallback == true)
			return true
		end
		return false
	end

	function controller:SetColorValue(id, newColor, fireCallback)
		local setter = S.extraColorSetters[id]
		if type(setter) == "function" then
			setter(newColor, fireCallback == true)
			return true
		end
		return false
	end

	function controller:SetProgressValue(id, value, maxVal, labelOverride)
		local setter = S.extraProgressSetters[id]
		if type(setter) == "function" then
			setter(value, maxVal, labelOverride)
			return true
		end
		return false
	end

	function controller:SetVisibleItem(id, visible)
		local reg = itemRegistryById[id]
		if reg and reg.frame and reg.frame.Parent then
			reg.frame.Visible = visible == true
			repositionMainItems()
			return true
		end
		return false
	end

	function controller:RemoveItem(id)
		local reg = itemRegistryById[id]
		if not reg then return false end
		for i = #mainPageItems, 1, -1 do
			if mainPageItems[i] == reg then
				table.remove(mainPageItems, i)
			end
		end
		if reg.frame and reg.frame.Parent then
			reg.frame:Destroy()
		end
		itemRegistryById[id] = nil
		usedIds[id] = nil
		repositionMainItems()
		return true
	end

	function controller:ClearItems()
		for _, item in ipairs(mainPageItems) do
			if item.frame and item.frame.Parent then
				item.frame:Destroy()
			end
			if item.id then
				usedIds[item.id] = nil
			end
		end
		table.clear(mainPageItems)
		table.clear(itemRegistryById)
		repositionMainItems()
	end

	function controller:ResetAll(fireCallbacks)
		local shouldFire = fireCallbacks ~= false
		controller:SetActiveState(initialState, shouldFire)

		for _, fn in ipairs(S.extraToggleResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(S.extraInputResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(S.extraDropdownResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(S.extraMultiDropdownResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(S.extraKeybindResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(S.extraColorResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(S.sliderResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(S.extraOnceResetters) do
			fn()
		end

		notify("Semua komponen direset ke default")
	end

	-- === CONFIG SYSTEM ===
	local function getMemConfigs()
		env._YonohubGuiConfigs = env._YonohubGuiConfigs or {}
		env._YonohubGuiConfigs[saveKey] = env._YonohubGuiConfigs[saveKey] or {}
		return env._YonohubGuiConfigs[saveKey]
	end

	local function configFilePath(name)
		return CONFIG_DIR .. "/" .. tostring(saveKey) .. "_" .. name .. ".json"
	end

	function controller:SaveConfig(name)
		local cfgName = sanitizeConfigName(name)
		if cfgName == "" then return false end
		local okEncode, encoded = pcall(function()
			return HttpService:JSONEncode({
				Theme = currentThemeName,
				Transparency = currentTransparencyPercent,
				Values = snapshotSerializable(),
			})
		end)
		if not okEncode then return false end
		ensureConfigDir()
		if type(writefile) == "function" then
			pcall(writefile, configFilePath(cfgName), encoded)
		end
		getMemConfigs()[cfgName] = encoded
		notify("Config disimpan: " .. cfgName, "success")
		return true
	end

	function controller:LoadConfig(name, fireCallback)
		local cfgName = sanitizeConfigName(name)
		if cfgName == "" then return false end
		local raw = nil
		if type(isfile) == "function" and type(readfile) == "function" then
			local okExists, exists = pcall(isfile, configFilePath(cfgName))
			if okExists and exists then
				local okRead, data = pcall(readfile, configFilePath(cfgName))
				if okRead and type(data) == "string" then
					raw = data
				end
			end
		end
		raw = raw or getMemConfigs()[cfgName]
		if type(raw) ~= "string" or raw == "" then
			notify("Config tidak ditemukan: " .. cfgName, "error")
			return false
		end
		local okDecode, decoded = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if not okDecode or type(decoded) ~= "table" then
			notify("Config rusak: " .. cfgName, "error")
			return false
		end

		local shouldFire = fireCallback ~= false
		if type(decoded.Theme) == "string" and ColorThemes[decoded.Theme] then
			self:SetTheme(decoded.Theme, true)
		end
		if type(decoded.Transparency) == "number" then
			self:SetTransparency(decoded.Transparency, true)
		end
		if type(decoded.Values) == "table" then
			for id, v in pairs(decoded.Values) do
				if S.extraKeybindValues[id] ~= nil then
					v = nameToKey(v)
				elseif S.extraColorValues[id] ~= nil then
					v = tableToColor(v)
				end
				if v ~= nil then
					self:SetValue(id, v, shouldFire)
				end
			end
		end
		notify("Config dimuat: " .. cfgName, "success")
		return true
	end

	function controller:ListConfigs()
		local seen = {}
		local names = {}
		local function add(n)
			if n and not seen[n] then
				seen[n] = true
				table.insert(names, n)
			end
		end
		if type(listfiles) == "function" then
			local ok, files = pcall(listfiles, CONFIG_DIR)
			if ok and type(files) == "table" then
				local prefix = tostring(saveKey) .. "_"
				for _, path in ipairs(files) do
					local base = string.match(tostring(path), "([^/\\]+)$")
					if base and string.sub(base, 1, #prefix) == prefix and string.sub(base, -5) == ".json" then
						add(string.sub(base, #prefix + 1, -6))
					end
				end
			end
		end
		for n in pairs(getMemConfigs()) do
			add(n)
		end
		table.sort(names)
		return names
	end

	function controller:DeleteConfig(name)
		local cfgName = sanitizeConfigName(name)
		if cfgName == "" then return false end
		local removed = false
		if type(isfile) == "function" and type(delfile) == "function" then
			local okExists, exists = pcall(isfile, configFilePath(cfgName))
			if okExists and exists then
				removed = pcall(delfile, configFilePath(cfgName)) or removed
			end
		end
		local mem = getMemConfigs()
		if mem[cfgName] ~= nil then
			mem[cfgName] = nil
			removed = true
		end
		if removed then
			notify("Config dihapus: " .. cfgName, "warn")
		end
		return removed
	end

	-- === KOMPONEN UI ===
	function controller:AddSection(secOpts)
		secOpts = secOpts or {}
		local id = uniqueId(secOpts.Id or ("Section_" .. tostring(os.clock())))
		local title = tostring(secOpts.Title or secOpts.Label or "Section")
		local targetParent = resolvePage(secOpts.Tab)
		local rowHeight = 22

		local secFrame = Instance.new("Frame")
		secFrame.Name = "Section_" .. id
		secFrame.Size = UDim2.new(1, -6, 0, rowHeight)
		secFrame.Position = UDim2.fromOffset(0, 0)
		secFrame.BackgroundColor3 = currentRowBgColor
		secFrame.BackgroundTransparency = 0.25
		secFrame.BorderSizePixel = 0
		secFrame.ZIndex = 4
		secFrame.Parent = targetParent
		addCorner(secFrame, 6)
		table.insert(rowStrokesList, addStroke(secFrame, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.15), 1))
		table.insert(S.extraSections, secFrame)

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

		registerMainItem(secFrame, rowHeight, id)
		repositionMainItems()

		return secFrame
	end

	function controller:AddDivider(divOpts)
		divOpts = divOpts or {}
		local id = uniqueId(divOpts.Id or ("Divider_" .. tostring(os.clock())))
		local targetParent = resolvePage(divOpts.Tab)
		local rowHeight = 8

		local dRow = Instance.new("Frame")
		dRow.Name = "Divider_" .. id
		dRow.Size = UDim2.new(1, -6, 0, rowHeight)
		dRow.BackgroundTransparency = 1
		dRow.BorderSizePixel = 0
		dRow.ZIndex = 4
		dRow.Parent = targetParent

		local line = Instance.new("Frame")
		line.Size = UDim2.new(1, -8, 0, 1)
		line.Position = UDim2.fromOffset(4, 3)
		line.BackgroundColor3 = currentStrokeColor or DefaultTheme.Stroke
		line.BackgroundTransparency = 0.45
		line.BorderSizePixel = 0
		line.ZIndex = 5
		line.Parent = dRow
		table.insert(S.extraDividerLines, line)

		registerMainItem(dRow, rowHeight, id)
		repositionMainItems()
		return dRow
	end

	function controller:AddToggle(toggleOpts)
		toggleOpts = toggleOpts or {}
		local id = uniqueId(toggleOpts.Id or ("Toggle_" .. tostring(os.clock())))
		local text = toggleOpts.Label or "Feature"
		local onText = toggleOpts.OnText or "ON"
		local offText = toggleOpts.OffText or "OFF"
		local defaultToggleState = toggleOpts.Default == true
		local currentToggleState = defaultToggleState
		local onChanged = toggleOpts.OnChange
		local targetParent = resolvePage(toggleOpts.Tab)

		local loadedFromSave = false
		if toggleOpts.Persist == true then
			markPersist(id)
			local sv = savedValues[id]
			if type(sv) == "boolean" then
				currentToggleState = sv
				loadedFromSave = sv ~= defaultToggleState
			end
		end

		local rowHeight = 42

		local tRow = Instance.new("Frame")
		tRow.Name = "Toggle_" .. id
		tRow.Size = UDim2.new(1, -6, 0, rowHeight)
		tRow.Position = UDim2.fromOffset(0, 0)
		tRow.BackgroundColor3 = currentRowBgColor
		tRow.BorderSizePixel = 0
		tRow.ClipsDescendants = false
		tRow.ZIndex = 4
		tRow.Parent = targetParent
		addCorner(tRow, 9)
		local tRowStroke = addStroke(tRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2)
		table.insert(rowStrokesList, tRowStroke)
		table.insert(S.extraToggleRows, tRow)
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
		tLabel.Size = UDim2.new(1, -72, 1, 0)
		tLabel.Position = UDim2.fromOffset(13, 0)
		tLabel.BackgroundTransparency = 1
		tLabel.Text = text
		tLabel.TextColor3 = DefaultTheme.TextMain
		tLabel.TextXAlignment = Enum.TextXAlignment.Left
		tLabel.Font = Enum.Font.GothamSemibold
		tLabel.TextSize = 12
		tLabel.ZIndex = 5
		tLabel.Parent = tRow

		-- Switch ala Rayfield (track pil + knob bulat)
		local tBtn = Instance.new("TextButton")
		tBtn.Name = "ToggleSwitch"
		tBtn.Size = UDim2.fromOffset(40, 20)
		tBtn.Position = UDim2.new(1, -52, 0.5, -10)
		tBtn.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.OffBg
		tBtn.Text = ""
		tBtn.BorderSizePixel = 0
		tBtn.AutoButtonColor = false
		tBtn.ZIndex = 7
		tBtn.Parent = tRow
		addCorner(tBtn, 10)
		local tStroke = addStroke(tBtn, lightenColor(currentStrokeColor or DefaultTheme.OffStroke, 0.35), 1.3)

		local tKnob = Instance.new("Frame")
		tKnob.Name = "Knob"
		tKnob.Size = UDim2.fromOffset(14, 14)
		tKnob.AnchorPoint = Vector2.new(0, 0.5)
		tKnob.Position = UDim2.new(0, 3, 0.5, 0)
		tKnob.BackgroundColor3 = DefaultTheme.TextMuted
		tKnob.BorderSizePixel = 0
		tKnob.ZIndex = 8
		tKnob.Parent = tBtn
		addCorner(tKnob, 7)

		local tLip = Instance.new("Frame") -- placeholder (tidak dipakai pada switch)
		tLip.Visible = false
		tLip.Parent = tBtn

		local entry = {
			btn = tBtn,
			knob = tKnob,
			stroke = tStroke,
			lip = tLip,
			rowStroke = tRowStroke,
			glowStrip = tGlow,
			onText = onText,
			offText = offText,
			getActive = function() return currentToggleState end,
		}
		table.insert(toggleStyleEntries, entry)

		local function paintToggle()
			styleToggleState(entry, currentToggleState)
			S.extraToggleStates[id] = currentToggleState
		end

		local function setToggleStateInternal(nextState, shouldNotify, shouldFire)
			currentToggleState = nextState == true
			paintToggle()
			touch(id)
			if shouldNotify then
				notify(text .. (currentToggleState and (" " .. onText) or (" " .. offText)))
			end
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, currentToggleState)
			end
		end

		paintToggle()
		table.insert(S.activeGlowStrips, { strip = tGlow, getActive = function() return currentToggleState end })

		S.extraToggleSetters[id] = function(nextState, shouldFire)
			setToggleStateInternal(nextState, false, shouldFire)
		end

		bindSafeTap(tRow, tBtn, function(xPos)
			spawnRipple(tRippleClip, xPos)
			setToggleStateInternal(not currentToggleState, true, true)
		end)

		table.insert(S.extraToggleResetters, function(shouldFire)
			setToggleStateInternal(defaultToggleState, false, shouldFire)
		end)

		if loadedFromSave and type(onChanged) == "function" then
			task.defer(safeCall, onChanged, currentToggleState)
		end

		registerMainItem(tRow, rowHeight, id)
		repositionMainItems()

		return id
	end

	function controller:GetToggleValue(id)
		return S.extraToggleStates[id]
	end

	function controller:AddButton(btnOpts)
		btnOpts = btnOpts or {}
		local id = uniqueId(btnOpts.Id or ("Button_" .. tostring(os.clock())))
		local text = btnOpts.Label or "Action"
		local btnText = btnOpts.ButtonText or "Run"
		local onClick = btnOpts.OnClick
		local targetParent = resolvePage(btnOpts.Tab)

		local rowHeight = 38

		local aRow = Instance.new("Frame")
		aRow.Name = "Button_" .. id
		aRow.Size = UDim2.new(1, -6, 0, rowHeight)
		aRow.Position = UDim2.fromOffset(0, 0)
		aRow.BackgroundColor3 = currentRowBgColor
		aRow.BorderSizePixel = 0
		aRow.ClipsDescendants = false
		aRow.ZIndex = 4
		aRow.Parent = targetParent
		addCorner(aRow, 9)
		table.insert(rowStrokesList, addStroke(aRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(S.extraActionRows, aRow)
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
		table.insert(S.extraActionButtons, aBtn)
		table.insert(S.extraActionStrokes, aStroke)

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

		registerMainItem(aRow, rowHeight, id)
		repositionMainItems()

		return id
	end

	function controller:AddOnceButton(onceOpts)
		onceOpts = onceOpts or {}
		local id = uniqueId(onceOpts.Id or ("Once_" .. tostring(os.clock())))
		local text = onceOpts.Label or "Run Once"
		local btnText = onceOpts.ButtonText or "Once"
		local doneText = onceOpts.DoneText or "Done"
		local lockAfterClick = onceOpts.LockAfterClick ~= false
		local onClick = onceOpts.OnClick
		local targetParent = resolvePage(onceOpts.Tab)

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
		oRow.Parent = targetParent
		addCorner(oRow, 9)
		table.insert(rowStrokesList, addStroke(oRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(S.extraActionRows, oRow)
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
		table.insert(S.extraActionButtons, oBtn)
		table.insert(S.extraActionStrokes, oStroke)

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

		table.insert(S.extraOnceResetters, resetOnce)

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

		registerMainItem(oRow, rowHeight, id)
		repositionMainItems()

		return {
			Id = id,
			Reset = resetOnce,
		}
	end

	function controller:AddInput(inputOpts)
		inputOpts = inputOpts or {}
		local id = uniqueId(inputOpts.Id or ("Input_" .. tostring(os.clock())))
		local labelStr = inputOpts.Label or "Input"
		local defaultText = tostring(inputOpts.Default or "")
		local placeholder = tostring(inputOpts.Placeholder or "Ketik nilai...")
		local numericOnly = inputOpts.Numeric == true
		local onChanged = inputOpts.OnChange
		local onEnter = inputOpts.OnEnter
		local targetParent = resolvePage(inputOpts.Tab)

		local currentText = defaultText
		local loadedFromSave = false
		if inputOpts.Persist == true then
			markPersist(id)
			local sv = savedValues[id]
			if type(sv) == "string" then
				currentText = sv
				loadedFromSave = sv ~= defaultText
			end
		end
		S.extraInputValues[id] = currentText
		local rowHeight = 38

		local iRow = Instance.new("Frame")
		iRow.Name = "Input_" .. id
		iRow.Size = UDim2.new(1, -6, 0, rowHeight)
		iRow.BackgroundColor3 = currentRowBgColor
		iRow.BorderSizePixel = 0
		iRow.ZIndex = 4
		iRow.Parent = targetParent
		addCorner(iRow, 9)
		table.insert(rowStrokesList, addStroke(iRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(S.extraActionRows, iRow)

		local iLabel = Instance.new("TextLabel")
		iLabel.Size = UDim2.new(0.42, -10, 1, 0)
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
		iBox.Size = UDim2.new(0.55, -6, 0, 24)
		iBox.Position = UDim2.new(0.45, 0, 0.5, -12)
		iBox.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
		iBox.Text = currentText
		iBox.PlaceholderText = placeholder
		iBox.PlaceholderColor3 = DefaultTheme.TextMuted
		iBox.TextColor3 = DefaultTheme.TextMain
		iBox.ClearTextOnFocus = inputOpts.ClearOnFocus == true
		iBox.Font = Enum.Font.GothamSemibold
		iBox.TextSize = 10
		iBox.TextTruncate = Enum.TextTruncate.AtEnd
		iBox.BorderSizePixel = 0
		iBox.ZIndex = 6
		iBox.Parent = iRow
		addCorner(iBox, 6)
		addStroke(iBox, lightenColor(currentAccentColor, 0.35), 1.2)
		table.insert(S.extraInputBoxes, iBox)

		local function setInputInternal(newVal, shouldFire)
			local strVal = tostring(newVal or "")
			if numericOnly then
				strVal = string.gsub(strVal, "[^%d%.%-]", "")
			end
			currentText = strVal
			S.extraInputValues[id] = currentText
			if iBox.Text ~= currentText then
				iBox.Text = currentText
			end
			touch(id)
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, currentText)
			end
		end

		S.extraInputSetters[id] = setInputInternal

		iBox:GetPropertyChangedSignal("Text"):Connect(function()
			setInputInternal(iBox.Text, true)
		end)

		iBox.FocusLost:Connect(function(enterPressed)
			if enterPressed and type(onEnter) == "function" then
				task.spawn(safeCall, onEnter, currentText)
			end
		end)

		table.insert(S.extraInputResetters, function(shouldFire)
			setInputInternal(defaultText, shouldFire)
		end)

		if loadedFromSave and type(onChanged) == "function" then
			task.defer(safeCall, onChanged, currentText)
		end

		registerMainItem(iRow, rowHeight, id)
		repositionMainItems()

		return id
	end

	function controller:GetInputValue(id)
		return S.extraInputValues[id]
	end

	function controller:AddDropdown(dropOpts)
		dropOpts = dropOpts or {}
		local id = uniqueId(dropOpts.Id or ("Dropdown_" .. tostring(os.clock())))
		local labelStr = dropOpts.Label or "Select"
		local initialOptions = type(dropOpts.Options) == "table" and dropOpts.Options or { "Option 1", "Option 2" }
		local optionsList = {}
		for _, v in ipairs(initialOptions) do
			table.insert(optionsList, v)
		end
		local defaultVal = dropOpts.Default or optionsList[1] or "None"
		local startVal = defaultVal
		local searchable = dropOpts.Searchable ~= false
		local onChanged = dropOpts.OnChange
		local targetParent = resolvePage(dropOpts.Tab)

		if dropOpts.Persist == true then
			markPersist(id)
			local sv = savedValues[id]
			if sv ~= nil and table.find(optionsList, sv) then
				startVal = sv
			end
		end

		S.extraDropdownValues[id] = startVal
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
		dContainer.Parent = targetParent
		addCorner(dContainer, 9)
		table.insert(rowStrokesList, addStroke(dContainer, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(S.extraDropdowns, dContainer)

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
		dBtn.Text = tostring(startVal) .. " ▾"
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
		table.insert(S.extraDropdownBtns, dBtn)
		table.insert(S.extraDropdownStrokes, dStroke)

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
			table.insert(S.extraInputBoxes, searchBox)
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
			dBtn.Text = tostring(S.extraDropdownValues[id]) .. (isOpen and " ▴" or " ▾")

			if manualPages[targetParent] then
				repositionMainItems()
			end
		end

		local function selectOption(optVal, shouldNotify, shouldFire)
			S.extraDropdownValues[id] = optVal
			isOpen = false
			filterQuery = ""
			if searchBox then
				searchBox.Text = ""
			end
			applyDropdownOpenState()
			touch(id)
			if shouldNotify ~= false then
				notify(labelStr .. ": " .. tostring(optVal))
			end
			if shouldFire ~= false and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, optVal)
			end
		end

		local function rebuildDropdownOptions(newOpts, preferredVal, shouldFire)
			if type(newOpts) ~= "table" then return end
			-- FIX: salin dulu, karena newOpts bisa sama dengan optionsList (sebelumnya terhapus oleh table.clear)
			local copy = {}
			for _, v in ipairs(newOpts) do
				table.insert(copy, v)
			end

			for _, item in ipairs(optionEntries) do
				if item.button and item.button.Parent then
					item.button:Destroy()
				end
			end
			table.clear(optionEntries)
			table.clear(optionsList)
			for _, v in ipairs(copy) do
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
				table.insert(S.extraDropdownBtns, oItem)
				table.insert(optionEntries, { button = oItem, value = optVal })

				attachButtonBounce(oItem, {
					ScaleMultiplier = 0.85,
					DownColor = Color3.fromRGB(42, 46, 62),
					GetReleaseColor = function()
						return currentHeaderBgColor or DefaultTheme.HeaderBg
					end,
				})

				ScrollGuard.tap(oItem, function()
					selectOption(optVal, true, true)
				end)
			end

			local existsPreferred = table.find(optionsList, preferredVal) ~= nil
			local nextSelected = existsPreferred and preferredVal or (optionsList[1] or "None")
			S.extraDropdownValues[id] = nextSelected
			applyDropdownOpenState()

			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, nextSelected)
			end
		end

		S.extraDropdownOptionSetters[id] = function(newOpts, newDefault, shouldFire)
			rebuildDropdownOptions(newOpts, newDefault, shouldFire)
		end

		-- FIX: setter yang memperbarui UI + callback
		S.extraDropdownSetters[id] = function(val, shouldFire)
			if table.find(optionsList, val) == nil then
				return false
			end
			selectOption(val, false, shouldFire == true)
			return true
		end

		if searchBox then
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				filterQuery = searchBox.Text
				if isOpen then
					applyDropdownOpenState()
				end
			end)
		end

		rebuildDropdownOptions(optionsList, startVal, false)

		ScrollGuard.tap(dBtn, function()
			isOpen = not isOpen
			if not isOpen then
				filterQuery = ""
				if searchBox then searchBox.Text = "" end
			end
			applyDropdownOpenState()
		end)

		table.insert(S.extraDropdownResetters, function(shouldFire)
			rebuildDropdownOptions(initialOptions, defaultVal, false)
			selectOption(defaultVal, false, shouldFire)
		end)

		if startVal ~= defaultVal and type(onChanged) == "function" then
			task.defer(safeCall, onChanged, S.extraDropdownValues[id])
		end

		registerMainItem(dContainer, closedHeight, id)
		repositionMainItems()

		return id
	end

	function controller:GetDropdownValue(id)
		return S.extraDropdownValues[id]
	end

	function controller:SetDropdownValue(id, val, fireCallback)
		local setter = S.extraDropdownSetters[id]
		if type(setter) == "function" then
			return setter(val, fireCallback == true)
		end
		return false
	end

	function controller:AddMultiDropdown(multiOpts)
		multiOpts = multiOpts or {}
		local id = uniqueId(multiOpts.Id or ("MultiDropdown_" .. tostring(os.clock())))
		local labelStr = multiOpts.Label or "Multi Select"
		local initialOptions = type(multiOpts.Options) == "table" and multiOpts.Options or { "Opt A", "Opt B", "Opt C" }
		local optionsList = {}
		for _, v in ipairs(initialOptions) do
			table.insert(optionsList, v)
		end
		local searchable = multiOpts.Searchable ~= false
		local onChanged = multiOpts.OnChange
		local targetParent = resolvePage(multiOpts.Tab)

		local defaultMap = {}
		if type(multiOpts.Default) == "table" then
			for _, item in ipairs(multiOpts.Default) do
				defaultMap[item] = true
			end
		end

		local startList = multiOpts.Default
		local loadedFromSave = false
		if multiOpts.Persist == true then
			markPersist(id)
			if type(savedValues[id]) == "table" then
				startList = savedValues[id]
				loadedFromSave = true
			end
		end

		local selectedMap = {}
		if type(startList) == "table" then
			for _, item in ipairs(startList) do
				selectedMap[item] = true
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

		S.extraMultiDropdownValues[id] = getSelectedArray()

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
		mdContainer.Parent = targetParent
		addCorner(mdContainer, 9)
		table.insert(rowStrokesList, addStroke(mdContainer, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(S.extraMultiDropdowns, mdContainer)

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
		table.insert(S.extraMultiDropdownBtns, mdBtn)
		table.insert(S.extraMultiDropdownStrokes, mdStroke)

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
			table.insert(S.extraInputBoxes, searchBox)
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
			S.extraMultiDropdownValues[id] = arr
			mdBtn.Text = formatSummary(arr) .. (isOpen and " ▴" or " ▾")

			for optVal, oItem in pairs(itemButtons) do
				local active = selectedMap[optVal] == true
				oItem.Text = (active and "✓ " or "") .. tostring(optVal)
				oItem.BackgroundColor3 = active and currentAccentColor or (currentHeaderBgColor or DefaultTheme.HeaderBg)
				oItem.TextColor3 = DefaultTheme.TextMain
			end
		end

		table.insert(S.extraMultiDropdownRefreshers, refreshMultiVisual)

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

			if manualPages[targetParent] then
				repositionMainItems()
			end
		end

		local function rebuildMultiOptions(newOpts, newDefaultList, shouldFire)
			if type(newOpts) ~= "table" then return end
			-- FIX: salin dulu karena newOpts bisa sama dengan optionsList
			local copy = {}
			for _, v in ipairs(newOpts) do
				table.insert(copy, v)
			end

			for _, oItem in pairs(itemButtons) do
				if oItem and oItem.Parent then
					oItem:Destroy()
				end
			end
			table.clear(itemButtons)
			table.clear(optionsList)
			for _, v in ipairs(copy) do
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

				ScrollGuard.tap(oItem, function()
					selectedMap[optVal] = not selectedMap[optVal]
					local arr = getSelectedArray()
					refreshMultiVisual()
					touch(id)
					if type(onChanged) == "function" then
						task.spawn(safeCall, onChanged, arr)
					end
				end)
			end

			applyMultiOpenState()
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, getSelectedArray())
			end
		end

		S.extraMultiDropdownOptionSetters[id] = function(newOpts, newDefaultList, shouldFire)
			rebuildMultiOptions(newOpts, newDefaultList, shouldFire)
		end

		-- FIX: setter yang memperbarui UI + callback
		S.extraMultiDropdownSetters[id] = function(list, shouldFire)
			if type(list) ~= "table" then return false end
			table.clear(selectedMap)
			for _, v in ipairs(list) do
				selectedMap[v] = true
			end
			refreshMultiVisual()
			touch(id)
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, getSelectedArray())
			end
			return true
		end

		if searchBox then
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				filterQuery = searchBox.Text
				if isOpen then
					applyMultiOpenState()
				end
			end)
		end

		rebuildMultiOptions(initialOptions, startList, false)

		ScrollGuard.tap(mdBtn, function()
			isOpen = not isOpen
			if not isOpen then
				filterQuery = ""
				if searchBox then searchBox.Text = "" end
			end
			applyMultiOpenState()
		end)

		table.insert(S.extraMultiDropdownResetters, function(shouldFire)
			local resetDefaults = {}
			for k, v in pairs(defaultMap) do
				if v then
					table.insert(resetDefaults, k)
				end
			end
			isOpen = false
			filterQuery = ""
			if searchBox then searchBox.Text = "" end
			rebuildMultiOptions(initialOptions, resetDefaults, shouldFire)
			touch(id)
		end)

		if loadedFromSave and type(onChanged) == "function" then
			task.defer(safeCall, onChanged, getSelectedArray())
		end

		registerMainItem(mdContainer, closedHeight, id)
		repositionMainItems()

		return id
	end

	function controller:GetMultiDropdownValue(id)
		return S.extraMultiDropdownValues[id]
	end

	function controller:SetMultiDropdownValue(id, listVal, fireCallback)
		local setter = S.extraMultiDropdownSetters[id]
		if type(setter) == "function" then
			return setter(listVal, fireCallback == true)
		end
		return false
	end

	function controller:AddKeybind(kbOpts)
		kbOpts = kbOpts or {}
		local id = uniqueId(kbOpts.Id or ("Keybind_" .. tostring(os.clock())))
		local labelStr = kbOpts.Label or "Keybind"
		local defaultKey = kbOpts.Default or Enum.KeyCode.F
		local currentKey = defaultKey
		local onChanged = kbOpts.OnChange
		local onPress = kbOpts.OnPress
		local targetParent = resolvePage(kbOpts.Tab)

		local loadedFromSave = false
		if kbOpts.Persist == true then
			markPersist(id)
			local sk = nameToKey(savedValues[id])
			if sk then
				currentKey = sk
				loadedFromSave = sk ~= defaultKey
			end
		end

		S.extraKeybindValues[id] = currentKey
		local rowHeight = 38
		local listening = false

		local kbRow = Instance.new("Frame")
		kbRow.Name = "Keybind_" .. id
		kbRow.Size = UDim2.new(1, -6, 0, rowHeight)
		kbRow.Position = UDim2.fromOffset(0, 0)
		kbRow.BackgroundColor3 = currentRowBgColor
		kbRow.BorderSizePixel = 0
		kbRow.ZIndex = 4
		kbRow.Parent = targetParent
		addCorner(kbRow, 9)
		table.insert(rowStrokesList, addStroke(kbRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(S.extraKeybinds, kbRow)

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
				if k == Enum.KeyCode.Unknown then
					return "None"
				end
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
		table.insert(S.extraKeybindBtns, kbBtn)
		table.insert(S.extraKeybindStrokes, kbStroke)

		attachButtonBounce(kbBtn, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return listening and currentAccentColor or (currentHeaderBgColor or DefaultTheme.HeaderBg)
			end,
		})

		ScrollGuard.tap(kbBtn, function()
			listening = true
			kbBtn.Text = "..."
			kbBtn.BackgroundColor3 = currentAccentColor
		end)

		-- FIX: setter yang memperbarui UI + callback
		S.extraKeybindSetters[id] = function(k, shouldFire)
			local key = nameToKey(k)
			if not key then return false end
			listening = false
			currentKey = key
			S.extraKeybindValues[id] = currentKey
			kbBtn.Text = keyToText(currentKey)
			kbBtn.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
			touch(id)
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, currentKey)
			end
			return true
		end

		table.insert(S.extraKeybindResetters, function(shouldFire)
			S.extraKeybindSetters[id](defaultKey, shouldFire)
		end)

		track(UIS.InputBegan:Connect(function(input, processed)
			if isDestroyed then return end
			if listening then
				if input.UserInputType == Enum.UserInputType.Keyboard then
					listening = false
					if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
						S.extraKeybindSetters[id](Enum.KeyCode.Unknown, true)
					elseif input.KeyCode ~= Enum.KeyCode.Unknown then
						S.extraKeybindSetters[id](input.KeyCode, true)
						notify(labelStr .. " -> " .. keyToText(currentKey))
					end
				end
				return
			end

			-- FIX: abaikan saat user sedang mengetik di TextBox
			if processed or UIS:GetFocusedTextBox() then return end
			if input.UserInputType == Enum.UserInputType.Keyboard then
				if typeof(currentKey) == "EnumItem" and currentKey ~= Enum.KeyCode.Unknown and input.KeyCode == currentKey then
					if type(onPress) == "function" then
						task.spawn(safeCall, onPress, currentKey)
					end
				end
			end
		end))

		if loadedFromSave and type(onChanged) == "function" then
			task.defer(safeCall, onChanged, currentKey)
		end

		registerMainItem(kbRow, rowHeight, id)
		repositionMainItems()

		return id
	end

	function controller:GetKeybindValue(id)
		return S.extraKeybindValues[id]
	end

	function controller:SetKeybindValue(id, keyCode, fireCallback)
		local setter = S.extraKeybindSetters[id]
		if type(setter) == "function" then
			return setter(keyCode, fireCallback == true)
		end
		return false
	end

	-- FIX: ColorPicker sungguhan (slider Hue/Saturation/Value + preset palette)
	function controller:AddColorPicker(cpOpts)
		cpOpts = cpOpts or {}
		local id = uniqueId(cpOpts.Id or ("ColorPicker_" .. tostring(os.clock())))
		local labelStr = cpOpts.Label or "Color"
		local palette = (type(cpOpts.Palette) == "table" and #cpOpts.Palette > 0) and cpOpts.Palette or PalettePresets
		local defaultColor = typeof(cpOpts.Default) == "Color3" and cpOpts.Default or (palette[1] or DefaultTheme.Accent)
		local onChanged = cpOpts.OnChange
		local targetParent = resolvePage(cpOpts.Tab)

		local startColor = defaultColor
		local loadedFromSave = false
		if cpOpts.Persist == true then
			markPersist(id)
			local sc = tableToColor(savedValues[id])
			if sc then
				startColor = sc
				loadedFromSave = true
			end
		end

		local currentColor = startColor
		local hue, sat, val = startColor:ToHSV()
		S.extraColorValues[id] = currentColor

		local closedHeight = 40
		local openHeight = 124
		local isOpen = false

		local cpRow = Instance.new("Frame")
		cpRow.Name = "ColorPicker_" .. id
		cpRow.Size = UDim2.new(1, -6, 0, closedHeight)
		cpRow.BackgroundColor3 = currentRowBgColor
		cpRow.BorderSizePixel = 0
		cpRow.ClipsDescendants = true
		cpRow.ZIndex = 4
		cpRow.Parent = targetParent
		addCorner(cpRow, 9)
		table.insert(rowStrokesList, addStroke(cpRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(S.extraColorPickers, cpRow)

		local cpLabel = Instance.new("TextLabel")
		cpLabel.Size = UDim2.new(1, -108, 0, closedHeight)
		cpLabel.Position = UDim2.fromOffset(12, 0)
		cpLabel.BackgroundTransparency = 1
		cpLabel.Text = labelStr
		cpLabel.TextColor3 = DefaultTheme.TextMain
		cpLabel.TextXAlignment = Enum.TextXAlignment.Left
		cpLabel.TextTruncate = Enum.TextTruncate.AtEnd
		cpLabel.Font = Enum.Font.GothamSemibold
		cpLabel.TextSize = 11
		cpLabel.ZIndex = 5
		cpLabel.Parent = cpRow

		local swatchBtn = Instance.new("TextButton")
		swatchBtn.Size = UDim2.fromOffset(82, 24)
		swatchBtn.Position = UDim2.new(1, -92, 0, 8)
		swatchBtn.BackgroundColor3 = currentColor
		swatchBtn.Text = ""
		swatchBtn.TextColor3 = DefaultTheme.TextMain
		swatchBtn.Font = Enum.Font.GothamBold
		swatchBtn.TextSize = 10
		swatchBtn.BorderSizePixel = 0
		swatchBtn.AutoButtonColor = false
		swatchBtn.ZIndex = 6
		swatchBtn.Parent = cpRow
		addCorner(swatchBtn, 6)
		local swatchStroke = addStroke(swatchBtn, lightenColor(currentColor, 0.35), 1.3)

		attachButtonBounce(swatchBtn, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return currentColor
			end,
		})

		local commit

		local function makeBar(y, onRatio)
			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(1, -24, 0, 10)
			bar.Position = UDim2.fromOffset(12, y)
			bar.BackgroundColor3 = Color3.new(1, 1, 1)
			bar.BorderSizePixel = 0
			bar.ZIndex = 6
			bar.Parent = cpRow
			addCorner(bar, 5)

			local grad = Instance.new("UIGradient")
			grad.Parent = bar

			local knob = Instance.new("Frame")
			knob.Size = UDim2.fromOffset(6, 14)
			knob.AnchorPoint = Vector2.new(0.5, 0.5)
			knob.Position = UDim2.fromScale(0, 0.5)
			knob.BackgroundColor3 = Color3.new(1, 1, 1)
			knob.BorderSizePixel = 0
			knob.ZIndex = 8
			knob.Parent = bar
			addCorner(knob, 3)
			addStroke(knob, Color3.new(0, 0, 0), 1)

			local dragging = nil
			local function apply(xPos)
				local r = math.clamp((xPos - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
				onRatio(r)
			end

			ScrollGuard.drag(bar, track, apply, apply)

			return grad, knob
		end

		local hueGrad, hueKnob = makeBar(46, function(r)
			hue = r
			commit(true)
		end)
		local satGrad, satKnob = makeBar(64, function(r)
			sat = r
			commit(true)
		end)
		local valGrad, valKnob = makeBar(82, function(r)
			val = r
			commit(true)
		end)

		local hueKeys = {}
		for i = 0, 6 do
			table.insert(hueKeys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
		end
		hueGrad.Color = ColorSequence.new(hueKeys)

		local presetHolder = Instance.new("Frame")
		presetHolder.Size = UDim2.new(1, -24, 0, 16)
		presetHolder.Position = UDim2.fromOffset(12, 102)
		presetHolder.BackgroundTransparency = 1
		presetHolder.ZIndex = 6
		presetHolder.Parent = cpRow

		local presetCount = #palette
		for idx, c in ipairs(palette) do
			local chip = Instance.new("TextButton")
			chip.Size = UDim2.new(1 / presetCount, -4, 1, 0)
			chip.Position = UDim2.new((idx - 1) / presetCount, 2, 0, 0)
			chip.BackgroundColor3 = c
			chip.Text = ""
			chip.BorderSizePixel = 0
			chip.AutoButtonColor = false
			chip.ZIndex = 7
			chip.Parent = presetHolder
			addCorner(chip, 4)
			ScrollGuard.tap(chip, function()
				if S.extraColorSetters[id] then
					S.extraColorSetters[id](c, true)
				end
			end)
		end

		commit = function(shouldFire, skipSave)
			currentColor = Color3.fromHSV(hue, sat, val)
			S.extraColorValues[id] = currentColor
			swatchBtn.BackgroundColor3 = currentColor
			swatchBtn.Text = "#" .. currentColor:ToHex()
			local lum = 0.299 * currentColor.R + 0.587 * currentColor.G + 0.114 * currentColor.B
			swatchBtn.TextColor3 = lum > 0.6 and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
			swatchStroke.Color = lightenColor(currentColor, 0.35)
			satGrad.Color = ColorSequence.new(Color3.fromHSV(hue, 0, val), Color3.fromHSV(hue, 1, val))
			valGrad.Color = ColorSequence.new(Color3.fromHSV(hue, sat, 0), Color3.fromHSV(hue, sat, 1))
			hueKnob.Position = UDim2.fromScale(hue, 0.5)
			satKnob.Position = UDim2.fromScale(sat, 0.5)
			valKnob.Position = UDim2.fromScale(val, 0.5)
			if not skipSave then
				touch(id)
			end
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, currentColor)
			end
		end

		local function setColorInternal(newColor, shouldFire)
			if typeof(newColor) ~= "Color3" then return false end
			hue, sat, val = newColor:ToHSV()
			commit(shouldFire)
			return true
		end

		S.extraColorSetters[id] = setColorInternal

		ScrollGuard.tap(swatchBtn, function()
			isOpen = not isOpen
			cpRow.Size = UDim2.new(1, -6, 0, isOpen and openHeight or closedHeight)
			if manualPages[targetParent] then
				repositionMainItems()
			end
		end)

		table.insert(S.extraColorResetters, function(shouldFire)
			setColorInternal(defaultColor, shouldFire)
		end)

		commit(false, true)

		if loadedFromSave and type(onChanged) == "function" then
			task.defer(safeCall, onChanged, currentColor)
		end

		registerMainItem(cpRow, closedHeight, id)
		repositionMainItems()
		return id
	end

	function controller:GetColorValue(id)
		return S.extraColorValues[id]
	end

	function controller:AddProgressBar(pbOpts)
		pbOpts = pbOpts or {}
		local id = uniqueId(pbOpts.Id or ("Progress_" .. tostring(os.clock())))
		local labelStr = pbOpts.Label or "Progress"
		local targetParent = resolvePage(pbOpts.Tab)
		local maxVal = tonumber(pbOpts.Max) or 100
		if maxVal <= 0 then maxVal = 100 end
		local initialVal = math.clamp(tonumber(pbOpts.Value) or 0, 0, maxVal)
		local rowHeight = 36

		local pRow = Instance.new("Frame")
		pRow.Name = "Progress_" .. id
		pRow.Size = UDim2.new(1, -6, 0, rowHeight)
		pRow.BackgroundColor3 = currentRowBgColor
		pRow.BorderSizePixel = 0
		pRow.ZIndex = 4
		pRow.Parent = targetParent
		addCorner(pRow, 8)
		table.insert(rowStrokesList, addStroke(pRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))

		local pLabel = Instance.new("TextLabel")
		pLabel.Size = UDim2.new(1, -16, 0, 15)
		pLabel.Position = UDim2.fromOffset(8, 3)
		pLabel.BackgroundTransparency = 1
		pLabel.Text = ("%s: %d%%"):format(labelStr, math.floor((initialVal / maxVal) * 100 + 0.5))
		pLabel.TextColor3 = DefaultTheme.TextMain
		pLabel.TextXAlignment = Enum.TextXAlignment.Left
		pLabel.Font = Enum.Font.GothamSemibold
		pLabel.TextSize = 10
		pLabel.ZIndex = 5
		pLabel.Parent = pRow

		local trackFrame = Instance.new("Frame")
		trackFrame.Size = UDim2.new(1, -16, 0, 6)
		trackFrame.Position = UDim2.fromOffset(8, 24)
		trackFrame.BackgroundColor3 = currentStrokeColor or DefaultTheme.Stroke
		trackFrame.BorderSizePixel = 0
		trackFrame.ZIndex = 5
		trackFrame.Parent = pRow
		addCorner(trackFrame, 3)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.fromScale(initialVal / maxVal, 1)
		fill.BackgroundColor3 = currentAccentColor
		fill.BorderSizePixel = 0
		fill.ZIndex = 6
		fill.Parent = trackFrame
		addCorner(fill, 3)

		table.insert(S.extraProgressBars, { row = pRow, fill = fill })

		S.extraProgressSetters[id] = function(v0, newMax, labelOverride)
			local m = tonumber(newMax) or maxVal
			if m <= 0 then m = 100 end
			maxVal = m
			local v = math.clamp(tonumber(v0) or 0, 0, maxVal)
			local pct = math.floor((v / maxVal) * 100 + 0.5)
			fill.Size = UDim2.fromScale(v / maxVal, 1)
			pLabel.Text = labelOverride and tostring(labelOverride) or ("%s: %d%%"):format(labelStr, pct)
		end

		registerMainItem(pRow, rowHeight, id)
		repositionMainItems()
		return id
	end

	function controller:AddLabel(labelOpts)
		labelOpts = labelOpts or {}
		local id = uniqueId(labelOpts.Id or ("Label_" .. tostring(os.clock())))
		local text = labelOpts.Text or "Info"
		local targetParent = resolvePage(labelOpts.Tab)

		local rowHeight = 28

		local lRow = Instance.new("Frame")
		lRow.Name = "Label_" .. id
		lRow.Size = UDim2.new(1, -6, 0, rowHeight)
		lRow.Position = UDim2.fromOffset(0, 0)
		lRow.BackgroundColor3 = currentRowBgColor
		lRow.BorderSizePixel = 0
		lRow.ZIndex = 4
		lRow.Parent = targetParent
		addCorner(lRow, 8)
		table.insert(rowStrokesList, addStroke(lRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(S.extraLabels, lRow)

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

		S.extraLabelSetters[id] = setLabelTextInternal

		registerMainItem(lRow, rowHeight, id)
		repositionMainItems()

		return {
			Id = id,
			SetText = function(_, newText)
				setLabelTextInternal(newText)
			end,
		}
	end

	function controller:AddParagraph(paraOpts)
		paraOpts = paraOpts or {}
		local id = uniqueId(paraOpts.Id or ("Paragraph_" .. tostring(os.clock())))
		local title = tostring(paraOpts.Title or "Note")
		local body = tostring(paraOpts.Text or "")
		local targetParent = resolvePage(paraOpts.Tab)
		local rowHeight = tonumber(paraOpts.Height) or 48

		local pRow = Instance.new("Frame")
		pRow.Name = "Paragraph_" .. id
		pRow.Size = UDim2.new(1, -6, 0, rowHeight)
		pRow.BackgroundColor3 = currentRowBgColor
		pRow.BorderSizePixel = 0
		pRow.ZIndex = 4
		pRow.Parent = targetParent
		addCorner(pRow, 8)
		table.insert(rowStrokesList, addStroke(pRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(S.extraLabels, pRow)

		local pTitle = Instance.new("TextLabel")
		pTitle.Size = UDim2.new(1, -18, 0, 15)
		pTitle.Position = UDim2.fromOffset(9, 4)
		pTitle.BackgroundTransparency = 1
		pTitle.Text = title
		pTitle.TextColor3 = DefaultTheme.TextMain
		pTitle.TextXAlignment = Enum.TextXAlignment.Left
		pTitle.TextTruncate = Enum.TextTruncate.AtEnd
		pTitle.Font = Enum.Font.GothamBold
		pTitle.TextSize = 11
		pTitle.ZIndex = 5
		pTitle.Parent = pRow

		local pBody = Instance.new("TextLabel")
		pBody.Size = UDim2.new(1, -18, 1, -21)
		pBody.Position = UDim2.fromOffset(9, 19)
		pBody.BackgroundTransparency = 1
		pBody.Text = body
		pBody.TextColor3 = DefaultTheme.TextMuted
		pBody.TextXAlignment = Enum.TextXAlignment.Left
		pBody.TextYAlignment = Enum.TextYAlignment.Top
		pBody.TextWrapped = true
		pBody.Font = Enum.Font.Gotham
		pBody.TextSize = 10
		pBody.ZIndex = 5
		pBody.Parent = pRow

		registerMainItem(pRow, rowHeight, id)
		repositionMainItems()

		return {
			Id = id,
			SetText = function(_, newBody, newTitle)
				pBody.Text = tostring(newBody or "")
				if newTitle then
					pTitle.Text = tostring(newTitle)
				end
			end,
		}
	end

	-- FIX: slider mendukung desimal (Increment), Persist, dan Tab = "Setting"
	function controller:AddSlider(sliderOpts)
		sliderOpts = sliderOpts or {}
		local id = uniqueId(sliderOpts.Id or ("Slider_" .. tostring(os.clock())))
		local text = sliderOpts.Label or "Value"
		local minVal = sliderOpts.Min or 0
		local maxVal = sliderOpts.Max or 100
		local increment = tonumber(sliderOpts.Increment) or 1
		if increment <= 0 then increment = 1 end
		local suffix = sliderOpts.Suffix or ""
		local onChange = sliderOpts.OnChange
		local targetParent = resolvePage(sliderOpts.Tab)

		local function snap(v)
			local n = tonumber(v) or minVal
			local s = math.floor((n - minVal) / increment + 0.5) * increment + minVal
			s = tonumber(string.format("%.6f", s)) or s
			return math.clamp(s, minVal, maxVal)
		end

		local defaultVal = snap(sliderOpts.Default or minVal)
		local currentVal = defaultVal
		local loadedFromSave = false
		if sliderOpts.Persist == true then
			markPersist(id)
			local sv = savedValues[id]
			if type(sv) == "number" then
				currentVal = snap(sv)
				loadedFromSave = currentVal ~= defaultVal
			end
		end

		S.sliderValues[id] = currentVal
		local rowHeight = 36

		local sRow = Instance.new("Frame")
		sRow.Name = "Slider_" .. id
		sRow.Size = UDim2.new(1, -6, 0, rowHeight)
		sRow.Position = UDim2.fromOffset(0, 0)
		sRow.BackgroundColor3 = currentRowBgColor
		sRow.BorderSizePixel = 0
		sRow.ZIndex = 4
		sRow.Parent = targetParent
		addCorner(sRow, 8)
		table.insert(rowStrokesList, addStroke(sRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(S.sliderRows, sRow)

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
		table.insert(S.sliderFills, fillBar)

		local function setSliderVal(v0, shouldFire)
			local clamped = snap(v0)
			local r = (maxVal > minVal) and ((clamped - minVal) / (maxVal - minVal)) or 0
			fillBar.Size = UDim2.fromScale(r, 1)
			sLabel.Text = text .. ": " .. tostring(clamped) .. suffix
			currentVal = clamped
			S.sliderValues[id] = clamped
			touch(id)
			if shouldFire ~= false and type(onChange) == "function" then
				safeCall(onChange, clamped)
			end
		end

		S.extraSliderSetters[id] = function(v0, shouldFire)
			setSliderVal(v0, shouldFire)
		end

		S.sliderLabelSetters[id] = function(newText)
			text = newText
			sLabel.Text = text .. ": " .. tostring(currentVal) .. suffix
		end

		local draggingSlider = nil
		local function applyX(xPos)
			local r = math.clamp((xPos - trackBar.AbsolutePosition.X) / math.max(trackBar.AbsoluteSize.X, 1), 0, 1)
			local v1 = minVal + (maxVal - minVal) * r
			setSliderVal(v1, true)
		end

		table.insert(S.sliderResetters, function(shouldFire)
			setSliderVal(defaultVal, shouldFire)
		end)

		ScrollGuard.drag(sRow, track, applyX, applyX)

		if loadedFromSave and type(onChange) == "function" then
			task.defer(safeCall, onChange, currentVal)
		end

		registerMainItem(sRow, rowHeight, id)
		repositionMainItems()

		return id
	end

	function controller:GetSliderValue(id)
		return S.sliderValues[id]
	end

	-- ============================================================
	-- === FITUR TAMBAHAN: Tab, komponen baru, tooltip, modal ===
	-- ============================================================
	local function makeRow(page, height, name, corner)
		local row = Instance.new("Frame")
		row.Name = name
		row.Size = UDim2.new(1, -6, 0, height)
		row.BackgroundColor3 = currentRowBgColor
		row.BorderSizePixel = 0
		row.ZIndex = 4
		row.Parent = page
		addCorner(row, corner or 9)
		table.insert(rowStrokesList, addStroke(row, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(S.extraLabels, row)
		return row
	end

	local function makeRowLabel(row, text, rightReserve, labelHeight)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, -(rightReserve or 20), 0, labelHeight or 32)
		l.Position = UDim2.fromOffset(12, 0)
		l.BackgroundTransparency = 1
		l.Text = text
		l.TextColor3 = DefaultTheme.TextMain
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.Font = Enum.Font.GothamSemibold
		l.TextSize = 11
		l.ZIndex = 5
		l.Parent = row
		return l
	end

	local function finishRow(page, row, height, id)
		registerMainItem(row, height, id)
		if manualPages[page] then
			repositionMainItems()
		end
	end

	-- === TAB ===
	function controller:AddTab(tabName)
		tabName = tostring(tabName or "Tab")
		if tabPages[tabName] then return tabName end

		local page = Instance.new("ScrollingFrame")
		page.Name = "TabPage_" .. tabName
		page.Size = UDim2.new(1, 0, 1, 0)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 3
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.ZIndex = 4
		page.Parent = content
		applyPageStrokePadding(page)
		page.ChildAdded:Connect(function()
			scheduleTransp()
		end)

		manualPages[page] = true
		tabPages[tabName] = { page = page }
		table.insert(tabOrder, tabName)
		rebuildTabBar()
		layoutPages()
		refreshSettingDrawer()
		return tabName
	end

	function controller:RenameTab(oldName, newName)
		oldName, newName = tostring(oldName), tostring(newName)
		if oldName == newName then return true end
		if not tabPages[oldName] or tabPages[newName] then return false end
		tabPages[newName] = tabPages[oldName]
		tabPages[oldName] = nil
		local idx = table.find(tabOrder, oldName)
		if idx then
			tabOrder[idx] = newName
		end
		if activeTab == oldName then
			activeTab = newName
		end
		rebuildTabBar()
		return true
	end

	function controller:SetActiveTab(tabName)
		return setActiveTab(tostring(tabName))
	end

	function controller:GetActiveTab()
		return activeTab
	end

	function controller:GetTabs()
		return table.clone(tabOrder)
	end

	-- === TOOLTIP ===
	local tooltipLabel = Instance.new("TextLabel")
	tooltipLabel.Name = "Tooltip"
	tooltipLabel.AutomaticSize = Enum.AutomaticSize.XY
	tooltipLabel.Size = UDim2.fromOffset(0, 0)
	tooltipLabel.BackgroundColor3 = DefaultTheme.HeaderBg
	tooltipLabel.TextColor3 = DefaultTheme.TextMain
	tooltipLabel.Font = Enum.Font.Gotham
	tooltipLabel.TextSize = 10
	tooltipLabel.TextWrapped = true
	tooltipLabel.TextXAlignment = Enum.TextXAlignment.Left
	tooltipLabel.BorderSizePixel = 0
	tooltipLabel.Visible = false
	tooltipLabel.ZIndex = 150
	tooltipLabel.Parent = gui
	addCorner(tooltipLabel, 6)
	addStroke(tooltipLabel, DefaultTheme.Stroke, 1)
	local tooltipPad = Instance.new("UIPadding")
	tooltipPad.PaddingTop = UDim.new(0, 4)
	tooltipPad.PaddingBottom = UDim.new(0, 4)
	tooltipPad.PaddingLeft = UDim.new(0, 7)
	tooltipPad.PaddingRight = UDim.new(0, 7)
	tooltipPad.Parent = tooltipLabel
	local tooltipLimit = Instance.new("UISizeConstraint")
	tooltipLimit.MaxSize = Vector2.new(210, 400)
	tooltipLimit.Parent = tooltipLabel

	local tooltipTexts = {}
	local tooltipBound = {}

	local function placeTooltip(x, y)
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		tooltipLabel.Position = UDim2.fromOffset(math.clamp(x + 12, 4, math.max(4, vp.X - 220)), math.clamp(y + 14, 4, math.max(4, vp.Y - 50)))
	end

	function controller:SetTooltip(id, text)
		local reg = itemRegistryById[id]
		if not reg or not reg.frame then return false end
		tooltipTexts[id] = (text ~= nil and text ~= "") and tostring(text) or nil
		if not tooltipBound[id] then
			tooltipBound[id] = true
			local f = reg.frame
			f.MouseEnter:Connect(function(x, y)
				local t = tooltipTexts[id]
				if t then
					tooltipLabel.Text = t
					placeTooltip(x, y)
					tooltipLabel.Visible = true
				end
			end)
			f.MouseMoved:Connect(function(x, y)
				if tooltipLabel.Visible then
					placeTooltip(x, y)
				end
			end)
			f.MouseLeave:Connect(function()
				tooltipLabel.Visible = false
			end)
		end
		return true
	end

	-- === MOVE ITEM ===
	function controller:MoveItem(id, newIndex)
		local reg = itemRegistryById[id]
		if not reg then return false end
		local page = reg.page
		local idx = tonumber(newIndex) or 1

		if manualPages[page] then
			local list = {}
			for _, it in ipairs(mainPageItems) do
				if it.page == page then
					table.insert(list, it)
				end
			end
			local cur = table.find(list, reg)
			if not cur then return false end
			table.remove(list, cur)
			table.insert(list, math.clamp(idx, 1, #list + 1), reg)
			for i = #mainPageItems, 1, -1 do
				if mainPageItems[i].page == page then
					table.remove(mainPageItems, i)
				end
			end
			for _, it in ipairs(list) do
				table.insert(mainPageItems, it)
			end
			repositionMainItems()
			return true
		elseif page == settingPage then
			local list = {}
			for _, e in pairs(itemRegistryById) do
				if e.page == settingPage and e.frame and e.frame.Parent then
					table.insert(list, e)
				end
			end
			table.sort(list, function(a, b)
				return a.frame.LayoutOrder < b.frame.LayoutOrder
			end)
			local cur = table.find(list, reg)
			if not cur then return false end
			table.remove(list, cur)
			table.insert(list, math.clamp(idx, 1, #list + 1), reg)
			for i, e in ipairs(list) do
				e.frame.LayoutOrder = 100 + i
			end
			return true
		end
		return false
	end

	-- === CHECKBOX ===
	function controller:AddCheckbox(cbOpts)
		cbOpts = cbOpts or {}
		local id = uniqueId(cbOpts.Id or ("Checkbox_" .. tostring(os.clock())))
		local text = cbOpts.Label or "Option"
		local defaultState = cbOpts.Default == true
		local state = defaultState
		local onChanged = cbOpts.OnChange
		local page = resolvePage(cbOpts.Tab)

		local loaded = false
		if cbOpts.Persist == true then
			markPersist(id)
			if type(savedValues[id]) == "boolean" then
				state = savedValues[id]
				loaded = state ~= defaultState
			end
		end

		local rowHeight = 32
		local row = makeRow(page, rowHeight, "Checkbox_" .. id, 8)
		makeRowLabel(row, text, 44, rowHeight)

		local box = Instance.new("TextButton")
		box.Size = UDim2.fromOffset(20, 20)
		box.Position = UDim2.new(1, -30, 0.5, -10)
		box.Text = ""
		box.TextColor3 = DefaultTheme.TextMain
		box.Font = Enum.Font.GothamBold
		box.TextSize = 13
		box.BorderSizePixel = 0
		box.AutoButtonColor = false
		box.ZIndex = 6
		box.Parent = row
		addCorner(box, 5)
		local boxStroke = addStroke(box, lightenColor(currentAccentColor, 0.35), 1.3)

		local function paint()
			box.BackgroundColor3 = state and currentAccentColor or (currentHeaderBgColor or DefaultTheme.HeaderBg)
			box.Text = state and "✓" or ""
			boxStroke.Color = state and lightenColor(currentAccentColor, 0.36) or lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.25)
			S.extraToggleStates[id] = state
		end
		paint()
		table.insert(S.extraThemeRefreshers, paint)

		local function setState(nextState, shouldNotify, shouldFire)
			state = nextState == true
			paint()
			touch(id)
			if shouldNotify then
				notify(text .. (state and " ON" or " OFF"))
			end
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, state)
			end
		end

		S.extraToggleSetters[id] = function(nextState, shouldFire)
			setState(nextState, false, shouldFire)
		end
		table.insert(S.extraToggleResetters, function(shouldFire)
			setState(defaultState, false, shouldFire)
		end)

		bindSafeTap(row, box, function()
			setState(not state, true, true)
		end)

		if loaded and type(onChanged) == "function" then
			task.defer(safeCall, onChanged, state)
		end

		finishRow(page, row, rowHeight, id)
		return id
	end

	-- === RADIO ===
	function controller:AddRadio(rdOpts)
		rdOpts = rdOpts or {}
		local id = uniqueId(rdOpts.Id or ("Radio_" .. tostring(os.clock())))
		local labelStr = rdOpts.Label or "Pilih"
		local options = {}
		for _, v in ipairs(type(rdOpts.Options) == "table" and rdOpts.Options or { "A", "B" }) do
			table.insert(options, v)
		end
		local defaultVal = rdOpts.Default
		if table.find(options, defaultVal) == nil then
			defaultVal = options[1]
		end
		local selected = defaultVal
		local onChanged = rdOpts.OnChange
		local page = resolvePage(rdOpts.Tab)

		local loaded = false
		if rdOpts.Persist == true then
			markPersist(id)
			local sv = savedValues[id]
			if sv ~= nil and table.find(options, sv) then
				selected = sv
				loaded = sv ~= defaultVal
			end
		end
		S.extraDropdownValues[id] = selected

		local optH = 22
		local rowHeight = 26 + #options * (optH + 3) + 4
		local row = makeRow(page, rowHeight, "Radio_" .. id, 9)
		makeRowLabel(row, labelStr, 20, 24)

		local holder = Instance.new("Frame")
		holder.Size = UDim2.new(1, -16, 0, #options * (optH + 3))
		holder.Position = UDim2.fromOffset(8, 26)
		holder.BackgroundTransparency = 1
		holder.ZIndex = 5
		holder.Parent = row
		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 3)
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Parent = holder

		local buttons = {}
		local function paint()
			for _, b in ipairs(buttons) do
				local active = b.value == selected
				b.btn.Text = (active and "● " or "○ ") .. tostring(b.value)
				b.btn.BackgroundColor3 = active and currentAccentColor or (currentHeaderBgColor or DefaultTheme.HeaderBg)
			end
			S.extraDropdownValues[id] = selected
		end

		local function setSelected(val, shouldFire)
			if table.find(options, val) == nil then return false end
			selected = val
			paint()
			touch(id)
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, selected)
			end
			return true
		end

		for idx, optVal in ipairs(options) do
			local b = Instance.new("TextButton")
			b.LayoutOrder = idx
			b.Size = UDim2.new(1, 0, 0, optH)
			b.TextColor3 = DefaultTheme.TextMain
			b.Font = Enum.Font.GothamSemibold
			b.TextSize = 10
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.BorderSizePixel = 0
			b.AutoButtonColor = false
			b.ZIndex = 6
			b.Parent = holder
			addCorner(b, 5)
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, 8)
			pad.Parent = b
			table.insert(buttons, { btn = b, value = optVal })
			ScrollGuard.tap(b, function()
				if row:FindFirstChild("DisabledOverlay") then return end
				setSelected(optVal, true)
			end)
		end
		paint()
		table.insert(S.extraThemeRefreshers, paint)

		S.extraDropdownSetters[id] = function(val, shouldFire)
			return setSelected(val, shouldFire)
		end
		table.insert(S.extraDropdownResetters, function(shouldFire)
			setSelected(defaultVal, shouldFire)
		end)

		if loaded and type(onChanged) == "function" then
			task.defer(safeCall, onChanged, selected)
		end

		finishRow(page, row, rowHeight, id)
		return id
	end

	-- === TEXT AREA ===
	function controller:AddTextArea(taOpts)
		taOpts = taOpts or {}
		local id = uniqueId(taOpts.Id or ("TextArea_" .. tostring(os.clock())))
		local labelStr = taOpts.Label or "Teks"
		local boxHeight = tonumber(taOpts.Height) or 56
		local defaultText = tostring(taOpts.Default or "")
		local onChanged = taOpts.OnChange
		local onEnter = taOpts.OnEnter
		local page = resolvePage(taOpts.Tab)

		local currentText = defaultText
		local loaded = false
		if taOpts.Persist == true then
			markPersist(id)
			if type(savedValues[id]) == "string" then
				currentText = savedValues[id]
				loaded = currentText ~= defaultText
			end
		end
		S.extraInputValues[id] = currentText

		local rowHeight = 28 + boxHeight + 6
		local row = makeRow(page, rowHeight, "TextArea_" .. id, 9)
		makeRowLabel(row, labelStr, 20, 24)

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -16, 0, boxHeight)
		box.Position = UDim2.fromOffset(8, 26)
		box.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
		box.Text = currentText
		box.PlaceholderText = tostring(taOpts.Placeholder or "Ketik di sini...")
		box.PlaceholderColor3 = DefaultTheme.TextMuted
		box.TextColor3 = DefaultTheme.TextMain
		box.MultiLine = true
		box.TextWrapped = true
		box.ClearTextOnFocus = false
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.TextYAlignment = Enum.TextYAlignment.Top
		box.Font = Enum.Font.Gotham
		box.TextSize = 10
		box.BorderSizePixel = 0
		box.ZIndex = 6
		box.Parent = row
		addCorner(box, 6)
		addStroke(box, lightenColor(currentAccentColor, 0.35), 1.2)
		local boxPad = Instance.new("UIPadding")
		boxPad.PaddingTop = UDim.new(0, 4)
		boxPad.PaddingLeft = UDim.new(0, 6)
		boxPad.PaddingRight = UDim.new(0, 6)
		boxPad.Parent = box
		table.insert(S.extraInputBoxes, box)

		local function setText(newVal, shouldFire)
			currentText = tostring(newVal or "")
			S.extraInputValues[id] = currentText
			if box.Text ~= currentText then
				box.Text = currentText
			end
			touch(id)
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, currentText)
			end
		end

		S.extraInputSetters[id] = setText
		box:GetPropertyChangedSignal("Text"):Connect(function()
			setText(box.Text, true)
		end)
		box.FocusLost:Connect(function(enterPressed)
			if enterPressed and type(onEnter) == "function" then
				task.spawn(safeCall, onEnter, currentText)
			end
		end)
		table.insert(S.extraInputResetters, function(shouldFire)
			setText(defaultText, shouldFire)
		end)

		if loaded and type(onChanged) == "function" then
			task.defer(safeCall, onChanged, currentText)
		end

		finishRow(page, row, rowHeight, id)
		return id
	end

	-- === BUTTON GROUP ===
	function controller:AddButtonGroup(bgOpts)
		bgOpts = bgOpts or {}
		local id = uniqueId(bgOpts.Id or ("ButtonGroup_" .. tostring(os.clock())))
		local buttons = type(bgOpts.Buttons) == "table" and bgOpts.Buttons or {}
		local page = resolvePage(bgOpts.Tab)
		local rowHeight = 38
		local row = makeRow(page, rowHeight, "ButtonGroup_" .. id, 9)

		local holder = Instance.new("Frame")
		holder.Size = UDim2.new(1, -16, 1, -12)
		holder.Position = UDim2.fromOffset(8, 6)
		holder.BackgroundTransparency = 1
		holder.ZIndex = 5
		holder.Parent = row

		local n = math.max(#buttons, 1)
		for i, def in ipairs(buttons) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1 / n, -4, 1, 0)
			b.Position = UDim2.new((i - 1) / n, 2, 0, 0)
			b.BackgroundColor3 = currentAccentColor
			b.Text = tostring(def.Text or def.Label or ("Btn " .. i))
			b.TextColor3 = DefaultTheme.TextMain
			b.Font = Enum.Font.GothamBold
			b.TextSize = 10
			b.TextTruncate = Enum.TextTruncate.AtEnd
			b.BorderSizePixel = 0
			b.AutoButtonColor = false
			b.ZIndex = 6
			b.Parent = holder
			addCorner(b, 6)
			local st = addStroke(b, lightenColor(currentAccentColor, 0.35), 1.3)
			table.insert(S.extraActionButtons, b)
			table.insert(S.extraActionStrokes, st)
			attachButtonBounce(b, {
				ScaleMultiplier = 0.85,
				DownColor = Color3.fromRGB(42, 46, 62),
				GetReleaseColor = function()
					return currentAccentColor
				end,
			})
			ScrollGuard.tap(b, function()
				if row:FindFirstChild("DisabledOverlay") then return end
				if type(def.OnClick) == "function" then
					task.spawn(safeCall, def.OnClick)
				end
			end)
		end

		finishRow(page, row, rowHeight, id)
		return id
	end

	-- === RANGE SLIDER ===
	function controller:AddRangeSlider(rsOpts)
		rsOpts = rsOpts or {}
		local id = uniqueId(rsOpts.Id or ("RangeSlider_" .. tostring(os.clock())))
		local text = rsOpts.Label or "Range"
		local minVal = rsOpts.Min or 0
		local maxVal = rsOpts.Max or 100
		local increment = tonumber(rsOpts.Increment) or 1
		if increment <= 0 then increment = 1 end
		local suffix = rsOpts.Suffix or ""
		local onChange = rsOpts.OnChange
		local page = resolvePage(rsOpts.Tab)

		local function snap(v)
			local n = tonumber(v) or minVal
			local s = math.floor((n - minVal) / increment + 0.5) * increment + minVal
			s = tonumber(string.format("%.6f", s)) or s
			return math.clamp(s, minVal, maxVal)
		end

		local defLo = snap(rsOpts.DefaultMin or minVal)
		local defHi = snap(rsOpts.DefaultMax or maxVal)
		if defLo > defHi then defLo, defHi = defHi, defLo end
		local lo, hi = defLo, defHi

		local loaded = false
		if rsOpts.Persist == true then
			markPersist(id)
			local sv = savedValues[id]
			if type(sv) == "table" and type(sv.Min) == "number" and type(sv.Max) == "number" then
				lo, hi = snap(sv.Min), snap(sv.Max)
				if lo > hi then lo, hi = hi, lo end
				loaded = lo ~= defLo or hi ~= defHi
			end
		end
		S.sliderValues[id] = { Min = lo, Max = hi }

		local rowHeight = 36
		local row = makeRow(page, rowHeight, "RangeSlider_" .. id, 8)

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -16, 0, 16)
		label.Position = UDim2.fromOffset(8, 2)
		label.BackgroundTransparency = 1
		label.TextColor3 = DefaultTheme.TextMain
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Font = Enum.Font.Gotham
		label.TextSize = 11
		label.ZIndex = 5
		label.Parent = row

		local trackBar = Instance.new("Frame")
		trackBar.Size = UDim2.new(1, -16, 0, 5)
		trackBar.Position = UDim2.fromOffset(8, 23)
		trackBar.BackgroundColor3 = DefaultTheme.Stroke
		trackBar.BorderSizePixel = 0
		trackBar.ZIndex = 5
		trackBar.Parent = row
		addCorner(trackBar, 3)

		local fill = Instance.new("Frame")
		fill.BackgroundColor3 = currentAccentColor
		fill.BorderSizePixel = 0
		fill.ZIndex = 6
		fill.Parent = trackBar
		addCorner(fill, 3)
		table.insert(S.sliderFills, fill)

		local function makeKnob()
			local k = Instance.new("Frame")
			k.Size = UDim2.fromOffset(8, 12)
			k.AnchorPoint = Vector2.new(0.5, 0.5)
			k.BackgroundColor3 = Color3.new(1, 1, 1)
			k.BorderSizePixel = 0
			k.ZIndex = 7
			k.Parent = trackBar
			addCorner(k, 3)
			return k
		end
		local knobLo = makeKnob()
		local knobHi = makeKnob()

		local function render()
			local span = maxVal - minVal
			local rl = span > 0 and (lo - minVal) / span or 0
			local rh = span > 0 and (hi - minVal) / span or 0
			fill.Position = UDim2.fromScale(rl, 0)
			fill.Size = UDim2.fromScale(math.max(rh - rl, 0), 1)
			knobLo.Position = UDim2.fromScale(rl, 0.5)
			knobHi.Position = UDim2.fromScale(rh, 0.5)
			label.Text = text .. ": " .. tostring(lo) .. " - " .. tostring(hi) .. suffix
		end

		local function setRange(a, b, shouldFire)
			a, b = snap(a), snap(b)
			if a > b then a, b = b, a end
			lo, hi = a, b
			S.sliderValues[id] = { Min = lo, Max = hi }
			render()
			touch(id)
			if shouldFire ~= false and type(onChange) == "function" then
				safeCall(onChange, lo, hi)
			end
		end
		render()

		S.extraSliderSetters[id] = function(v, shouldFire)
			if type(v) == "table" then
				setRange(v.Min or v[1] or lo, v.Max or v[2] or hi, shouldFire)
			end
		end
		S.sliderLabelSetters[id] = function(newText)
			text = newText
			render()
		end
		table.insert(S.sliderResetters, function(shouldFire)
			setRange(defLo, defHi, shouldFire)
		end)

		local dragging, activeHandle = nil, "lo"
		local function valueAt(xPos)
			local r = math.clamp((xPos - trackBar.AbsolutePosition.X) / math.max(trackBar.AbsoluteSize.X, 1), 0, 1)
			return minVal + (maxVal - minVal) * r
		end
		local function applyX(xPos)
			local v = valueAt(xPos)
			local nl, nh = lo, hi
			if activeHandle == "lo" then nl = v else nh = v end
			if nl > nh then
				nl, nh = nh, nl
				activeHandle = activeHandle == "lo" and "hi" or "lo"
			end
			setRange(nl, nh, true)
		end

		ScrollGuard.drag(row, track, function(xPos)
			local v = valueAt(xPos)
			activeHandle = (math.abs(v - lo) <= math.abs(v - hi)) and "lo" or "hi"
			applyX(xPos)
		end, applyX)
		if loaded and type(onChange) == "function" then
			task.defer(safeCall, onChange, lo, hi)
		end

		finishRow(page, row, rowHeight, id)
		return id
	end

	-- === IMAGE ===
	function controller:AddImage(imOpts)
		imOpts = imOpts or {}
		local id = uniqueId(imOpts.Id or ("Image_" .. tostring(os.clock())))
		local height = tonumber(imOpts.Height) or 80
		local page = resolvePage(imOpts.Tab)
		local rowHeight = height + 12
		local row = makeRow(page, rowHeight, "Image_" .. id, 9)

		local img = Instance.new("ImageLabel")
		img.Size = UDim2.new(1, -16, 1, -12)
		img.Position = UDim2.fromOffset(8, 6)
		img.BackgroundTransparency = 1
		img.Image = tostring(imOpts.Image or "")
		img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = 5
		img.Parent = row
		addCorner(img, 6)

		finishRow(page, row, rowHeight, id)
		return {
			Id = id,
			SetImage = function(_, newImage)
				img.Image = tostring(newImage or "")
			end,
		}
	end

	-- === TABLE ===
	function controller:AddTable(tbOpts)
		tbOpts = tbOpts or {}
		local id = uniqueId(tbOpts.Id or ("Table_" .. tostring(os.clock())))
		local columns = type(tbOpts.Columns) == "table" and tbOpts.Columns or {}
		local rows = {}
		for _, r in ipairs(type(tbOpts.Rows) == "table" and tbOpts.Rows or {}) do
			table.insert(rows, r)
		end
		local maxRows = math.max(1, tonumber(tbOpts.MaxRows) or 6)
		local rowH = 20
		local page = resolvePage(tbOpts.Tab)

		local function computeHeight()
			return 28 + math.min(math.max(#rows, 1), maxRows) * rowH + 6
		end

		local rowHeight = computeHeight()
		local row = makeRow(page, rowHeight, "Table_" .. id, 9)

		local colCount = math.max(#columns, 1)
		if #columns == 0 then
			for _, r in ipairs(rows) do
				colCount = math.max(colCount, #r)
			end
		end

		local header = Instance.new("Frame")
		header.Size = UDim2.new(1, -16, 0, 20)
		header.Position = UDim2.fromOffset(8, 4)
		header.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
		header.BorderSizePixel = 0
		header.ZIndex = 5
		header.Parent = row
		addCorner(header, 5)
		table.insert(S.extraInputBoxes, header)

		local function makeCell(parent, c, text, bold)
			local l = Instance.new("TextLabel")
			l.Size = UDim2.new(1 / colCount, -4, 1, 0)
			l.Position = UDim2.new((c - 1) / colCount, 4, 0, 0)
			l.BackgroundTransparency = 1
			l.Text = tostring(text)
			l.TextColor3 = bold and lightenColor(currentAccentColor, 0.35) or DefaultTheme.TextMain
			l.TextXAlignment = Enum.TextXAlignment.Left
			l.TextTruncate = Enum.TextTruncate.AtEnd
			l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
			l.TextSize = 10
			l.ZIndex = 6
			l.Parent = parent
		end
		for c = 1, colCount do
			makeCell(header, c, columns[c] or "", true)
		end

		local body = Instance.new("ScrollingFrame")
		body.Size = UDim2.new(1, -16, 1, -32)
		body.Position = UDim2.fromOffset(8, 28)
		body.BackgroundTransparency = 1
		body.BorderSizePixel = 0
		body.ScrollBarThickness = 3
		body.CanvasSize = UDim2.new(0, 0, 0, 0)
		body.AutomaticCanvasSize = Enum.AutomaticSize.Y
		body.ZIndex = 5
		body.Parent = row
		local bodyLayout = Instance.new("UIListLayout")
		bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
		bodyLayout.Parent = body

		local function build()
			for _, ch in ipairs(body:GetChildren()) do
				if ch:IsA("Frame") then
					ch:Destroy()
				end
			end
			for r, data in ipairs(rows) do
				local rf = Instance.new("Frame")
				rf.LayoutOrder = r
				rf.Size = UDim2.new(1, 0, 0, rowH)
				rf.BackgroundTransparency = 1
				rf.ZIndex = 6
				rf.Parent = body
				for c = 1, colCount do
					makeCell(rf, c, data[c] or "", false)
				end
			end
			row.Size = UDim2.new(1, -6, 0, computeHeight())
			if manualPages[page] then
				repositionMainItems()
			end
		end
		build()

		finishRow(page, row, rowHeight, id)
		return {
			Id = id,
			SetRows = function(_, newRows)
				table.clear(rows)
				for _, r in ipairs(type(newRows) == "table" and newRows or {}) do
					table.insert(rows, r)
				end
				build()
			end,
			AddRow = function(_, newRow)
				if type(newRow) == "table" then
					table.insert(rows, newRow)
					build()
				end
			end,
			Clear = function()
				table.clear(rows)
				build()
			end,
		}
	end

	-- === MODAL & CONFIRM DIALOG ===
	function controller:AddModal(mOpts)
		mOpts = mOpts or {}
		local titleText = tostring(mOpts.Title or "Info")
		local bodyText = tostring(mOpts.Text or "")
		local buttons = (type(mOpts.Buttons) == "table" and #mOpts.Buttons > 0) and mOpts.Buttons or { { Text = "OK" } }
		local overlay = nil
		local titleLabel2, bodyLabel2 = nil, nil
		local handle = {}

		function handle:IsOpen()
			return overlay ~= nil and overlay.Parent ~= nil
		end

		function handle:Hide()
			if overlay then
				overlay:Destroy()
				overlay = nil
				if type(mOpts.OnClose) == "function" then
					task.spawn(safeCall, mOpts.OnClose)
				end
			end
		end

		function handle:SetText(newText, newTitle)
			bodyText = tostring(newText or "")
			if newTitle then
				titleText = tostring(newTitle)
			end
			if bodyLabel2 then bodyLabel2.Text = bodyText end
			if titleLabel2 then titleLabel2.Text = titleText end
		end

		function handle:Show(newText, newTitle)
			if isDestroyed then return end
			if newText ~= nil then
				bodyText = tostring(newText)
			end
			if newTitle ~= nil then
				titleText = tostring(newTitle)
			end
			if overlay then
				overlay:Destroy()
				overlay = nil
			end

			local ov = Instance.new("TextButton")
			ov.Name = "ModalOverlay"
			ov.Size = UDim2.fromScale(1, 1)
			ov.BackgroundColor3 = Color3.new(0, 0, 0)
			ov.BackgroundTransparency = 0.45
			ov.BorderSizePixel = 0
			ov.Text = ""
			ov.AutoButtonColor = false
			ov.ZIndex = 200
			ov.Parent = gui
			overlay = ov

			local panel = Instance.new("Frame")
			panel.AnchorPoint = Vector2.new(0.5, 0.5)
			panel.Position = UDim2.fromScale(0.5, 0.5)
			panel.Size = UDim2.fromOffset(260, 0)
			panel.AutomaticSize = Enum.AutomaticSize.Y
			panel.BackgroundColor3 = frame.BackgroundColor3
			panel.BorderSizePixel = 0
			panel.ZIndex = 201
			panel.Parent = ov
			addCorner(panel, 12)
			addStroke(panel, currentAccentColor, 1.4)

			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 12)
			pad.PaddingBottom = UDim.new(0, 12)
			pad.PaddingLeft = UDim.new(0, 12)
			pad.PaddingRight = UDim.new(0, 12)
			pad.Parent = panel
			local lay = Instance.new("UIListLayout")
			lay.Padding = UDim.new(0, 8)
			lay.SortOrder = Enum.SortOrder.LayoutOrder
			lay.Parent = panel

			local function makeText(order, text, font, size, color)
				local l = Instance.new("TextLabel")
				l.LayoutOrder = order
				l.Size = UDim2.new(1, 0, 0, 0)
				l.AutomaticSize = Enum.AutomaticSize.Y
				l.BackgroundTransparency = 1
				l.Text = text
				l.TextColor3 = color
				l.TextXAlignment = Enum.TextXAlignment.Left
				l.TextYAlignment = Enum.TextYAlignment.Top
				l.TextWrapped = true
				l.Font = font
				l.TextSize = size
				l.ZIndex = 202
				l.Parent = panel
				return l
			end
			titleLabel2 = makeText(1, titleText, Enum.Font.GothamBold, 13, DefaultTheme.TextMain)
			bodyLabel2 = makeText(2, bodyText, Enum.Font.Gotham, 11, DefaultTheme.TextMuted)

			local holder = Instance.new("Frame")
			holder.LayoutOrder = 3
			holder.Size = UDim2.new(1, 0, 0, 26)
			holder.BackgroundTransparency = 1
			holder.ZIndex = 202
			holder.Parent = panel

			local n = #buttons
			for i, def in ipairs(buttons) do
				local primary = def.Primary == true or i == n
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1 / n, -4, 1, 0)
				b.Position = UDim2.new((i - 1) / n, 2, 0, 0)
				b.BackgroundColor3 = primary and currentAccentColor or (currentHeaderBgColor or DefaultTheme.HeaderBg)
				b.Text = tostring(def.Text or def.Label or "OK")
				b.TextColor3 = DefaultTheme.TextMain
				b.Font = Enum.Font.GothamBold
				b.TextSize = 10
				b.BorderSizePixel = 0
				b.AutoButtonColor = false
				b.ZIndex = 203
				b.Parent = holder
				addCorner(b, 6)
				addStroke(b, lightenColor(primary and currentAccentColor or (currentStrokeColor or DefaultTheme.Stroke), 0.3), 1.2)
				b.MouseButton1Click:Connect(function()
					if type(def.OnClick) == "function" then
						task.spawn(safeCall, def.OnClick)
					end
					if def.KeepOpen ~= true then
						handle:Hide()
					end
				end)
			end
		end

		handle.Destroy = handle.Hide
		return handle
	end

	function controller:AddConfirmDialog(cOpts)
		cOpts = cOpts or {}
		return self:AddModal({
			Title = cOpts.Title or "Konfirmasi",
			Text = cOpts.Text or "Yakin?",
			Buttons = {
				{ Text = cOpts.CancelText or "Batal", OnClick = cOpts.OnCancel },
				{ Text = cOpts.ConfirmText or "Ya", OnClick = cOpts.OnConfirm, Primary = true },
			},
		})
	end

	function controller:Confirm(cOpts)
		local dlg = self:AddConfirmDialog(cOpts)
		dlg:Show()
		return dlg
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
		fireEvent("VisibleChanged", show)
	end

	function controller:OnDestroy(cb)
		if type(cb) == "function" then
			table.insert(destroyCallbacks, cb)
		end
	end

	function controller:Destroy()
		if isDestroyed then return end
		isDestroyed = true
		for _, cb in ipairs(destroyCallbacks) do
			task.spawn(safeCall, cb)
		end
		if env and env._YonohubGuiInstances and env._YonohubGuiInstances[saveKey] == controller then
			env._YonohubGuiInstances[saveKey] = nil
		end
		for _, conn in ipairs(connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(connections)
		for _, t in ipairs(table.clone(toasts)) do
			if t.Parent then
				t:Destroy()
			end
		end
		table.clear(toasts)
		if introOverlay and introOverlay.Parent and introOverlay.Parent ~= gui then
			introOverlay.Parent:Destroy()
		end
		if gui and gui.Parent then
			gui:Destroy()
		end
	end

	function controller:Unload()
		self:Destroy()
	end

	-- === EVENT SETTING ===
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

	if options.FX.FontBtn then
		options.FX.FontBtn.MouseButton1Click:Connect(function()
			local on = controller:SetThemeFont(not options.FX.FontEnabled, true)
			notify("Theme Font: " .. (on and "ON" or "OFF"))
		end)
	end

	if options.FX.Btn then
		options.FX.Btn.MouseButton1Click:Connect(function()
			local on = controller:SetThemeEffects(not options.FX.Enabled, true)
			notify("Theme FX: " .. (on and "ON" or "OFF"))
		end)
	end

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

	-- FIX: beri jeda singkat agar animasi tekan terlihat sebelum UI dihapus
	unloadUiBtn.MouseButton1Click:Connect(function()
		task.delay(0.15, function()
			controller:Unload()
		end)
	end)

	resetSizeBtn.MouseButton1Click:Connect(function()
		controller:FitToContent()
		notify("Ukuran disesuaikan dengan layar")
	end)

	resetAllBtn.MouseButton1Click:Connect(function()
		controller:ResetAll(true)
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

	-- === DRAG HEADER & FLOATING BUTTON ===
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

	track(UIS.InputEnded:Connect(function(input)
		local shouldSavePos = false
		if dragging == input then
			dragging = nil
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

	-- === CLOSE BUTTON ===
	closeBtn.MouseButton1Click:Connect(function()
		if type(options.OnClose) == "function" then
			task.spawn(safeCall, options.OnClose)
		else
			controller:SetVisible(false)
		end
	end)

	-- === RESIZE HANDLE ===
	local resizeGrip = Instance.new("TextButton")
	resizeGrip.Name = "ResizeGrip"
	resizeGrip.Size = UDim2.fromOffset(18, 18)
	resizeGrip.AnchorPoint = Vector2.new(1, 1)
	resizeGrip.Position = UDim2.new(1, 0, 1, 0)
	resizeGrip.BackgroundTransparency = 1
	resizeGrip.Text = "◢"
	resizeGrip.TextColor3 = DefaultTheme.TextMuted
	resizeGrip.Font = Enum.Font.GothamBold
	resizeGrip.TextSize = 12
	resizeGrip.AutoButtonColor = false
	resizeGrip.Visible = options.Resizable ~= false
	resizeGrip.ZIndex = 30
	resizeGrip.Parent = content

	local resizing, resizeStartPos, resizeStartW, resizeStartH = nil, nil, 0, 0
	resizeGrip.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = input
			resizeStartPos = input.Position
			resizeStartW = panelWidth
			resizeStartH = currentExpandedHeight
			-- ubah anchor ke kiri-atas agar sudut kanan-bawah mengikuti kursor
			if root.AnchorPoint ~= Vector2.new(0, 0) then
				local abs = root.AbsolutePosition
				root.AnchorPoint = Vector2.new(0, 0)
				root.Position = UDim2.fromOffset(abs.X, abs.Y)
			end
		end
	end)
	track(UIS.InputChanged:Connect(function(input)
		if not resizing then return end
		if input == resizing or (resizing.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			local s = uiScale.Scale > 0 and uiScale.Scale or 1
			local delta = (input.Position - resizeStartPos) / s
			controller:SetSize(resizeStartW + delta.X, resizeStartH + delta.Y, true)
		end
	end))
	track(UIS.InputEnded:Connect(function(input)
		if resizing == input then
			resizing = nil
			saveSettingsNow()
		end
	end))

	-- === GAMEPAD ===
	track(UIS.InputBegan:Connect(function(input)
		if isDestroyed then return end
		if input.KeyCode == Enum.KeyCode.ButtonSelect then
			controller:SetVisible(not root.Visible)
			return
		end
		if not root.Visible or isMinimized or #tabOrder < 2 then return end
		if input.KeyCode == Enum.KeyCode.ButtonL1 or input.KeyCode == Enum.KeyCode.ButtonR1 then
			local idx = table.find(tabOrder, activeTab) or 1
			local step = input.KeyCode == Enum.KeyCode.ButtonR1 and 1 or -1
			idx = ((idx - 1 + step) % #tabOrder) + 1
			setActiveTab(tabOrder[idx])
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

		for _, entry in ipairs(S.activeGlowStrips) do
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
		if processed or UIS:GetFocusedTextBox() then return end
		if input.KeyCode == toggleKey then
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

	-- === CONFIG MANAGER (UI bawaan di Setting page) ===
	if options.ConfigManager ~= false then
		local function currentCfgName()
			local n = controller:GetInputValue("__cfg_name")
			if type(n) ~= "string" or n == "" then
				local d = controller:GetDropdownValue("__cfg_list")
				if type(d) == "string" and d ~= "None" then
					n = d
				end
			end
			return (type(n) == "string" and n ~= "") and n or nil
		end
		local function refreshCfgList(selectName)
			controller:SetDropdownOptions("__cfg_list", controller:ListConfigs(), selectName, false)
		end

		controller:AddSection({ Id = "__cfg_section", Title = "Config", Tab = "Setting" })
		controller:AddInput({ Id = "__cfg_name", Label = "Nama", Placeholder = "nama config", Tab = "Setting" })
		controller:AddDropdown({
			Id = "__cfg_list",
			Label = "Tersimpan",
			Options = controller:ListConfigs(),
			Searchable = false,
			Tab = "Setting",
			OnChange = function(v)
				if type(v) == "string" and v ~= "None" then
					controller:SetInputValue("__cfg_name", v, false)
				end
			end,
		})
		controller:AddButtonGroup({
			Id = "__cfg_buttons",
			Tab = "Setting",
			Buttons = {
				{
					Text = "Save",
					OnClick = function()
						local n = currentCfgName()
						if not n then
							notify("Isi nama config dulu", "warn")
							return
						end
						controller:SaveConfig(n)
						refreshCfgList(sanitizeConfigName(n))
					end,
				},
				{
					Text = "Load",
					OnClick = function()
						local n = currentCfgName()
						if not n then
							notify("Pilih atau isi nama config", "warn")
							return
						end
						controller:LoadConfig(n, true)
					end,
				},
				{
					Text = "Delete",
					OnClick = function()
						local n = currentCfgName()
						if not n then
							notify("Pilih atau isi nama config", "warn")
							return
						end
						controller:DeleteConfig(n)
						controller:SetInputValue("__cfg_name", "", false)
						refreshCfgList(nil)
					end,
				},
				{
					Text = "Refresh",
					OnClick = function()
						refreshCfgList(nil)
					end,
				},
			},
		})
	end

	env._YonohubGuiInstances[saveKey] = controller
	return controller
end

return YonohubGui
