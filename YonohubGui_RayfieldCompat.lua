-- ============================================================
-- YonohubGui Rayfield Compat
-- Ganti:  loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
-- Jadi:   loadstring(game:HttpGet('URL_RAW_FILE_INI'))()
-- Script Rayfield lama tidak perlu diubah.
--
-- Atur lokasi YonohubGui.lua (pilih salah satu):
--   1) getgenv().YonohubGuiSource = "URL_RAW_YonohubGui.lua"  (sebelum memanggil file ini)
--   2) edit SOURCE_URL di bawah
--   3) taruh YonohubGui.lua di folder workspace executor
-- ============================================================
local env = (type(getgenv) == "function" and getgenv()) or _G
local UIS = game:GetService("UserInputService")

local SOURCE_URL = env.YonohubGuiSource or "https://raw.githubusercontent.com/Vircap02/Library/refs/heads/main/yonohub.lua"
local LOCAL_FILE = "YonohubGui.lua"

local function fetchSource()
	if type(isfile) == "function" and type(readfile) == "function" then
		local okExists, exists = pcall(isfile, LOCAL_FILE)
		if okExists and exists then
			local okRead, data = pcall(readfile, LOCAL_FILE)
			if okRead and type(data) == "string" and #data > 0 then
				return data
			end
		end
	end
	local okGet, data = pcall(function()
		return game:HttpGet(SOURCE_URL)
	end)
	if okGet and type(data) == "string" and #data > 0 then
		return data
	end
	return nil
end

local YonohubGui = env.YonohubGuiModule
if type(YonohubGui) ~= "table" then
	local source = fetchSource()
	assert(source, "[RayfieldCompat] Gagal mengambil YonohubGui.lua (cek SOURCE_URL / file lokal)")
	local chunk, err = loadstring(source)
	assert(chunk, "[RayfieldCompat] Gagal compile: " .. tostring(err))
	YonohubGui = chunk()
	env.YonohubGuiModule = YonohubGui
end

-- ============================================================
-- Helper
-- ============================================================
local ThemeMap = {
	Default = "Default",
	Ocean = "Lautan",
	DarkBlue = "Lautan",
	AmberGlow = "Senja",
	Amethyst = "Neon",
	Bloom = "Neon",
	Green = "Aurora",
	Serenity = "Aurora",
	Light = "Default",
	Sakura = "Sakura",
	Kemarau = "Kemarau",
	Drought = "Kemarau",
	Salju = "Salju",
	Snow = "Salju",
	Halloween = "Halloween",
	Hujan = "Hujan",
	Rain = "Hujan",
	Cerah = "Cerah",
	Sunny = "Cerah",
	Sunset = "Sunset",
	Bintang = "Bintang",
	Starry = "Bintang",
	Night = "Bintang",
}

local warned = {}
local function warnOnce(key)
	if not warned[key] then
		warned[key] = true
		warn("[RayfieldCompat] Belum didukung (diabaikan): " .. tostring(key))
	end
end

local function noopFallback(label)
	return function(_, k)
		return function()
			warnOnce(label .. "." .. tostring(k))
		end
	end
end

local function toKeyCode(v, fallback)
	if typeof(v) == "EnumItem" then
		return v
	end
	if type(v) == "string" then
		local ok, k = pcall(function()
			return Enum.KeyCode[v]
		end)
		if ok and typeof(k) == "EnumItem" then
			return k
		end
	end
	return fallback
end

local function asList(v)
	if type(v) == "table" then
		return v
	end
	if v == nil then
		return {}
	end
	return { v }
end

local function findTextBox(inst)
	for _, ch in ipairs(inst:GetChildren()) do
		if ch:IsA("TextBox") then
			return ch
		end
		local r = findTextBox(ch)
		if r then
			return r
		end
	end
	return nil
end

-- ============================================================
-- Rayfield object
-- ============================================================
local Rayfield = { Flags = {} }
local state = { ui = nil, counter = 0, persist = false, mainRenamed = false }

local function nextId(kind)
	state.counter += 1
	return "RF_" .. kind .. "_" .. state.counter
end

function Rayfield:CreateWindow(settings)
	settings = settings or {}
	if state.ui then
		pcall(function()
			state.ui:Destroy()
		end)
	end
	table.clear(Rayfield.Flags)
	state.counter = 0
	state.mainRenamed = false

	local cfg = settings.ConfigurationSaving
	state.persist = env.YonohubGuiAutoSave ~= false -- auto save semua elemen
	local saveKey = tostring((type(cfg) == "table" and cfg.FileName) or settings.Name or "RayfieldCompat")

	local ui = YonohubGui.new({
		Title = tostring(settings.Name or "Rayfield"),
		FooterText = tostring(settings.LoadingSubtitle or settings.LoadingTitle or "Yonohub"),
		SaveKey = saveKey,
		ToggleKey = toKeyCode(settings.ToggleUIKeybind, Enum.KeyCode.RightShift),
		ShowIntro = settings.DisableRayfieldPrompts ~= true and env.YonohubGuiShowIntro ~= false,
		LoadingTitle = settings.LoadingTitle or settings.Name,
		LoadingSubtitle = settings.LoadingSubtitle,
	})
	state.ui = ui

	if type(settings.Theme) == "string" and ThemeMap[settings.Theme] then
		ui:SetTheme(ThemeMap[settings.Theme], false)
	end

	local Window = { Name = settings.Name }

	function Window:ModifyTheme(theme)
		if type(theme) == "string" and ThemeMap[theme] then
			ui:SetTheme(ThemeMap[theme], false)
		elseif type(theme) == "table" then
			warnOnce("Window.ModifyTheme(table)")
		end
	end

	function Window:Destroy()
		Rayfield:Destroy()
	end

	function Window:CreateTab(name, _icon)
		name = tostring(name or "Tab")
		local tabName
		if not state.mainRenamed then
			state.mainRenamed = true
			if name == "Main" then
				tabName = "Main"
			elseif ui:RenameTab("Main", name) then
				tabName = name
			else
				tabName = ui:AddTab(name)
			end
		else
			tabName = ui:AddTab(name)
		end

		local Tab = {}

		local function persistOpt(flag)
			return state.persist
		end
		-- Id harus sama di setiap execute agar nilai bisa dimuat lagi
		local function makeId(flag, kind, name)
			return flag and tostring(flag) or ("RF_" .. tabName .. "_" .. kind .. "_" .. tostring(name or kind))
		end
		local function register(flag, obj)
			if flag then
				Rayfield.Flags[flag] = obj
			end
		end
		local function call(cb, ...)
			if type(cb) == "function" then
				cb(...)
			end
		end

		function Tab:CreateSection(secName)
			local frame = ui:AddSection({ Title = tostring(secName or "Section"), Tab = tabName })
			local obj = {}
			function obj:Set(newName)
				for _, ch in ipairs(frame:GetChildren()) do
					if ch:IsA("TextLabel") then
						ch.Text = string.upper(tostring(newName))
					end
				end
			end
			return obj
		end

		function Tab:CreateDivider()
			local id = nextId("divider")
			ui:AddDivider({ Id = id, Tab = tabName })
			local obj = {}
			function obj:Set(visible)
				ui:SetVisibleItem(id, visible ~= false)
			end
			return obj
		end

		function Tab:CreateLabel(text, _icon, _color, _ignoreTheme)
			local handle = ui:AddLabel({ Text = tostring(text or ""), Tab = tabName })
			local obj = {}
			function obj:Set(newText)
				handle:SetText(newText)
			end
			return obj
		end

		function Tab:CreateParagraph(s)
			s = s or {}
			local content = tostring(s.Content or "")
			local height = 22 + math.max(1, math.ceil(#content / 40)) * 12 + 6
			local handle = ui:AddParagraph({
				Title = tostring(s.Title or "Note"),
				Text = content,
				Height = height,
				Tab = tabName,
			})
			local obj = {}
			function obj:Set(newS)
				newS = newS or {}
				handle:SetText(tostring(newS.Content or ""), newS.Title)
			end
			return obj
		end

		function Tab:CreateButton(s)
			s = s or {}
			local id = ui:AddButton({
				Id = nextId("button"),
				Label = tostring(s.Name or "Button"),
				ButtonText = "Run",
				Tab = tabName,
				OnClick = function()
					call(s.Callback)
				end,
			})
			local obj = {}
			function obj:Set(newName)
				ui:SetLabel(id, newName)
			end
			return obj
		end

		function Tab:CreateToggle(s)
			s = s or {}
			local obj = { CurrentValue = s.CurrentValue == true, Type = "Toggle", Flag = s.Flag }
			local id = ui:AddToggle({
				Id = makeId(s.Flag, "toggle", s.Name),
				Label = tostring(s.Name or "Toggle"),
				Default = obj.CurrentValue,
				Tab = tabName,
				Persist = persistOpt(s.Flag),
				OnChange = function(v)
					obj.CurrentValue = v
					call(s.Callback, v)
				end,
			})
			obj.CurrentValue = ui:GetValue(id) == true
			function obj:Set(v)
				ui:SetValue(id, v == true, true)
			end
			register(s.Flag, obj)
			return obj
		end

		function Tab:CreateSlider(s)
			s = s or {}
			local range = type(s.Range) == "table" and s.Range or { 0, 100 }
			local obj = { CurrentValue = s.CurrentValue or range[1], Type = "Slider", Flag = s.Flag }
			local id = ui:AddSlider({
				Id = makeId(s.Flag, "slider", s.Name),
				Label = tostring(s.Name or "Slider"),
				Min = range[1],
				Max = range[2],
				Increment = s.Increment or 1,
				Suffix = s.Suffix and (" " .. tostring(s.Suffix)) or "",
				Default = obj.CurrentValue,
				Tab = tabName,
				Persist = persistOpt(s.Flag),
				OnChange = function(v)
					obj.CurrentValue = v
					call(s.Callback, v)
				end,
			})
			obj.CurrentValue = ui:GetValue(id)
			function obj:Set(v)
				ui:SetValue(id, v, true)
			end
			register(s.Flag, obj)
			return obj
		end

		function Tab:CreateInput(s)
			s = s or {}
			local obj = { CurrentValue = tostring(s.CurrentValue or ""), Type = "Input", Flag = s.Flag }
			local id = ui:AddInput({
				Id = makeId(s.Flag, "input", s.Name),
				Label = tostring(s.Name or "Input"),
				Default = obj.CurrentValue,
				Placeholder = tostring(s.PlaceholderText or "Ketik..."),
				Tab = tabName,
				Persist = persistOpt(s.Flag),
				OnChange = function(t)
					obj.CurrentValue = t
				end,
			})
			local default = obj.CurrentValue
			obj.CurrentValue = tostring(ui:GetValue(id) or "")
			if obj.CurrentValue ~= default then
				task.defer(call, s.Callback, obj.CurrentValue)
			end

			local row = ui:GetItem(id)
			local box = row and findTextBox(row)
			if box then
				box.FocusLost:Connect(function()
					call(s.Callback, obj.CurrentValue)
					if s.RemoveTextAfterFocusLost then
						ui:SetValue(id, "", false)
					end
				end)
			end
			function obj:Set(t)
				obj.CurrentValue = tostring(t)
				ui:SetValue(id, obj.CurrentValue, false)
				call(s.Callback, obj.CurrentValue)
			end
			register(s.Flag, obj)
			return obj
		end

		function Tab:CreateDropdown(s)
			s = s or {}
			local options = asList(s.Options)
			local current = asList(s.CurrentOption)
			local multi = s.MultipleOptions == true
			local obj = { CurrentOption = current, Type = "Dropdown", Flag = s.Flag }
			local id

			if multi then
				id = ui:AddMultiDropdown({
					Id = makeId(s.Flag, "dropdown", s.Name),
					Label = tostring(s.Name or "Dropdown"),
					Options = options,
					Default = current,
					Tab = tabName,
					Persist = persistOpt(s.Flag),
					OnChange = function(list)
						obj.CurrentOption = list
						call(s.Callback, list)
					end,
				})
				obj.CurrentOption = ui:GetValue(id) or {}
			else
				id = ui:AddDropdown({
					Id = makeId(s.Flag, "dropdown", s.Name),
					Label = tostring(s.Name or "Dropdown"),
					Options = options,
					Default = current[1],
					Tab = tabName,
					Persist = persistOpt(s.Flag),
					OnChange = function(v)
						obj.CurrentOption = { v }
						call(s.Callback, { v })
					end,
				})
				local value = ui:GetValue(id)
				obj.CurrentOption = { value }
				local default = current[1] or options[1]
				if value ~= nil and value ~= default then
					task.defer(call, s.Callback, { value })
				end
			end

			function obj:Set(newOptions)
				local list = asList(newOptions)
				if multi then
					ui:SetValue(id, list, true)
				else
					ui:SetValue(id, list[1], true)
				end
			end
			function obj:Refresh(newOptions)
				local list = asList(newOptions)
				if multi then
					ui:SetMultiDropdownOptions(id, list, obj.CurrentOption, false)
					obj.CurrentOption = ui:GetValue(id) or {}
				else
					ui:SetDropdownOptions(id, list, obj.CurrentOption[1], false)
					obj.CurrentOption = { ui:GetValue(id) }
				end
			end
			register(s.Flag, obj)
			return obj
		end

		function Tab:CreateKeybind(s)
			s = s or {}
			local defaultKey = toKeyCode(s.CurrentKeybind, Enum.KeyCode.Unknown)
			local obj = { CurrentKeybind = defaultKey.Name, Type = "Keybind", Flag = s.Flag }
			local hold = s.HoldToInteract == true
			local id = ui:AddKeybind({
				Id = makeId(s.Flag, "keybind", s.Name),
				Label = tostring(s.Name or "Keybind"),
				Default = defaultKey,
				Tab = tabName,
				Persist = persistOpt(s.Flag),
				OnChange = function(key)
					obj.CurrentKeybind = key.Name
				end,
				OnPress = function()
					if not hold then
						call(s.Callback, obj.CurrentKeybind)
					end
				end,
			})
			local currentKey = ui:GetValue(id)
			if typeof(currentKey) == "EnumItem" then
				obj.CurrentKeybind = currentKey.Name
			end

			if hold then
				UIS.InputBegan:Connect(function(input, processed)
					if processed or UIS:GetFocusedTextBox() then return end
					local k = ui:GetValue(id)
					if k and k ~= Enum.KeyCode.Unknown and input.KeyCode == k then
						call(s.Callback, true)
					end
				end)
				UIS.InputEnded:Connect(function(input)
					local k = ui:GetValue(id)
					if k and k ~= Enum.KeyCode.Unknown and input.KeyCode == k then
						call(s.Callback, false)
					end
				end)
			end

			function obj:Set(keyString)
				local key = toKeyCode(keyString, Enum.KeyCode.Unknown)
				ui:SetValue(id, key, false)
				obj.CurrentKeybind = key.Name
			end
			register(s.Flag, obj)
			return obj
		end

		function Tab:CreateColorPicker(s)
			s = s or {}
			local startColor = typeof(s.Color) == "Color3" and s.Color or Color3.fromRGB(255, 255, 255)
			local obj = { Color = startColor, Type = "ColorPicker", Flag = s.Flag }
			local id = ui:AddColorPicker({
				Id = makeId(s.Flag, "color", s.Name),
				Label = tostring(s.Name or "Color"),
				Default = startColor,
				Tab = tabName,
				Persist = persistOpt(s.Flag),
				OnChange = function(c)
					obj.Color = c
					call(s.Callback, c)
				end,
			})
			obj.Color = ui:GetValue(id) or startColor
			function obj:Set(c)
				ui:SetValue(id, c, true)
			end
			register(s.Flag, obj)
			return obj
		end

		return setmetatable(Tab, { __index = noopFallback("Tab") })
	end

	return setmetatable(Window, { __index = noopFallback("Window") })
end

function Rayfield:Notify(s)
	s = s or {}
	local ui = state.ui
	if not ui then
		print("[RayfieldCompat] Notify:", s.Title, s.Content)
		return
	end
	local title = s.Title and tostring(s.Title) or ""
	local content = s.Content and tostring(s.Content) or ""
	local text = (title ~= "" and content ~= "") and (title .. ": " .. content) or (title .. content)
	ui:Notify(text, nil, math.min(tonumber(s.Duration) or 4, 8))
end

function Rayfield:SetTheme(name)
	if state.ui and type(name) == "string" and ThemeMap[name] then
		state.ui:SetTheme(ThemeMap[name], true)
	end
end

function Rayfield:SetThemeEffects(enabled)
	if state.ui then
		state.ui:SetThemeEffects(enabled == true, true)
	end
end

function Rayfield:SetThemeFont(enabled)
	if state.ui then
		state.ui:SetThemeFont(enabled == true, true)
	end
end

function Rayfield:SetVisibility(visible)
	if state.ui then
		state.ui:SetVisible(visible == true)
	end
end

function Rayfield:IsVisible()
	return state.ui ~= nil and state.ui:IsVisible()
end

function Rayfield:LoadConfiguration()
	-- Nilai flag sudah dimuat otomatis saat elemen dibuat (Persist).
	if state.ui and state.persist then
		state.ui:Notify("Configuration loaded", "success")
	end
end

function Rayfield:Destroy()
	if state.ui then
		pcall(function()
			state.ui:Destroy()
		end)
		state.ui = nil
	end
end

return setmetatable(Rayfield, { __index = noopFallback("Rayfield") })
