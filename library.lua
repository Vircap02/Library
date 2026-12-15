-- Panel 3D profesional (PC + HP): tab, search, tombol, saklar, slider, input, dropdown, keybind, config, autosave, drag, minimize, close
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Library = {}

local function pilihFont(namaEnum, fallback)
	local ok, val = pcall(function() return Enum.Font[namaEnum] end)
	return (ok and val) or fallback
end

function Library.new(opsi)
	opsi = opsi or {}
	local JUDUL, SUBJUDUL = opsi.judul or "Control Panel", opsi.subjudul or "versi 2.4"
	local NAMA = "Panel3D"
	local FONT_JUDUL = pilihFont("BuilderSansBold", Enum.Font.GothamBold)
	local FONT_ISI = pilihFont("BuilderSansMedium", Enum.Font.GothamMedium)
	local resetSkala
	local L, T, TH = 264, 476, 52
	local lebar, tinggi = L, T

	local C = {
		latar = Color3.fromRGB(24, 26, 32),
		kartu = Color3.fromRGB(34, 37, 45),
		tepi = Color3.fromRGB(12, 13, 17),
		garis = Color3.fromRGB(55, 60, 72),
		aksen = Color3.fromRGB(76, 141, 255),
		teks = Color3.fromRGB(236, 238, 243),
		redup = Color3.fromRGB(145, 152, 168),
		merah = Color3.fromRGB(224, 82, 92),
	}

	local parent
	if gethui then
		parent = gethui()
	else
		local ok, core = pcall(function()
			local c = game:GetService("CoreGui")
			c:GetChildren()
			return c
		end)
		parent = ok and core or Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	local lama = parent:FindFirstChild(NAMA)
	if lama then lama:Destroy() end

	local function buat(kelas, props, induk)
		local o = Instance.new(kelas)
		if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
		for k, v in pairs(props) do o[k] = v end
		o.Parent = induk
		return o
	end
	local function sudut(o, r)
		buat("UICorner", {CornerRadius = UDim.new(0, r)}, o)
	end
	local function tween(o, props, waktu, gaya)
		TweenService:Create(o, TweenInfo.new(waktu or 0.18, gaya or Enum.EasingStyle.Quad), props):Play()
	end
	local function label(induk, teks, ukuran, posisi, warna, besar, font)
		return buat("TextLabel", {
			Text = teks, Size = ukuran, Position = posisi, TextColor3 = warna,
			TextSize = besar, Font = font or FONT_ISI,
			BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
		}, induk)
	end

	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn = NAMA, false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	pcall(function() gui.Parent = parent end)
	if not gui.Parent then gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end

	-- Pembersih saat panel ditutup
	local daftarBersih, sudahBersih = {}, false
	local function saatTutup(fn)
		table.insert(daftarBersih, fn)
	end
	local function bersihkan()
		if sudahBersih then return end
		sudahBersih = true
		for _, fn in ipairs(daftarBersih) do
			local ok, err = pcall(fn)
			if not ok then warn("Gagal reset:", err) end
		end
		table.clear(daftarBersih)
	end
	gui.Destroying:Connect(bersihkan)

	local root = buat("Frame", {
		Size = UDim2.fromOffset(L, T), Position = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 1,
	}, gui)
	local layar = workspace.CurrentCamera.ViewportSize
	local skala = buat("UIScale", {Scale = math.min(1, (layar.Y - 70) / (T + 8))}, root)
	local ukuran = skala.Scale

	-- Ketebalan 3D
	for i = 6, 1, -1 do
		sudut(buat("Frame", {
			Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(i, i),
			BackgroundColor3 = C.tepi, BackgroundTransparency = (i - 1) * 0.12,
		}, root), 12)
	end

	local muka = buat("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.latar, ClipsDescendants = true,
	}, root)
	sudut(muka, 12)
	buat("UIStroke", {Color = C.garis}, muka)

	-- Header
	local header = buat("Frame", {
		Size = UDim2.new(1, 0, 0, TH), BackgroundTransparency = 1, Active = true,
	}, muka)
	sudut(buat("Frame", {
		Size = UDim2.fromOffset(4, 26), Position = UDim2.fromOffset(12, 13),
		BackgroundColor3 = C.aksen,
	}, header), 2)
	label(header, JUDUL, UDim2.new(1, -110, 0, 18), UDim2.fromOffset(24, 9), C.teks, 16, FONT_JUDUL)
	label(header, SUBJUDUL, UDim2.new(1, -110, 0, 14), UDim2.fromOffset(24, 29), C.redup, 11)

	local function tombolHeader(teks, x, warnaHover)
		local b = buat("TextButton", {
			Text = teks, Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, x, 0, 12),
			BackgroundColor3 = C.kartu, TextColor3 = C.teks, TextSize = 15,
			Font = FONT_JUDUL, AutoButtonColor = false,
		}, header)
		sudut(b, 7)
		b.MouseEnter:Connect(function() tween(b, {BackgroundColor3 = warnaHover}) end)
		b.MouseLeave:Connect(function() tween(b, {BackgroundColor3 = C.kartu}) end)
		return b
	end
	local btnMin = tombolHeader("—", -70, C.garis)
	local btnTutup = tombolHeader("×", -38, C.merah)

	local badan = buat("Frame", {
		Size = UDim2.new(1, 0, 1, -TH), Position = UDim2.fromOffset(0, TH),
		BackgroundTransparency = 1, ClipsDescendants = true,
	}, muka)
	buat("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.garis}, badan)

	-- Antrean notifikasi melayang
	local notifAktif, sedangToast = true, false
	local antreanNotif = {}
	local toastAktif

	local function tampilkanToast(teks)
		sedangToast = true
		if toastAktif then toastAktif:Destroy() end
		local t = buat("Frame", {
			Size = UDim2.fromOffset(224, 40), Position = UDim2.new(1, 20, 1, -60),
			BackgroundColor3 = C.kartu, ZIndex = 20,
		}, gui)
		toastAktif = t
		sudut(t, 8)
		buat("UIStroke", {Color = C.aksen}, t)
		local lbl = label(t, teks, UDim2.new(1, -20, 1, 0), UDim2.fromOffset(12, 0), C.teks, 13)
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		tween(t, {Position = UDim2.new(1, -238, 1, -60)})
		task.delay(1.8, function()
			if t and t.Parent then
				tween(t, {Position = UDim2.new(1, 20, 1, -60)})
				task.wait(0.22)
				if t and t.Parent then t:Destroy() end
			end
			if #antreanNotif > 0 and not sudahBersih then
				tampilkanToast(table.remove(antreanNotif, 1))
			else
				sedangToast = false
			end
		end)
	end

	local function notif(teks)
		if not notifAktif or sudahBersih then return end
		if sedangToast then
			if #antreanNotif < 5 then table.insert(antreanNotif, teks) end
		else
			tampilkanToast(teks)
		end
	end

	-- Sistem simpan, muat & auto save konfigurasi
	local configHandlers = {}
	local memoriConfig = {}
	local namaFileConfig = "Panel3D_" .. (JUDUL:gsub("[^%w_]", "_")) .. ".json"
	local terapkanTampilan
	local autoSaveAktif = opsi.autosave ~= false
	local sedangMuatConfig = false
	local tokenAutoSave = 0

	local function kumpulkanConfig()
		local data = {
			posisi = {root.Position.X.Scale, root.Position.X.Offset, root.Position.Y.Scale, root.Position.Y.Offset},
			ukuran = {lebar, tinggi},
			notif = notifAktif,
			autosave = autoSaveAktif,
		}
		for kunci, handler in pairs(configHandlers) do
			if handler.get then
				data[kunci] = handler.get()
			end
		end
		return data
	end

	local function simpanConfig()
		local okEncode, encoded = pcall(function()
			return HttpService:JSONEncode(kumpulkanConfig())
		end)
		if not okEncode then return false end
		memoriConfig[namaFileConfig] = encoded
		if writefile then
			pcall(writefile, namaFileConfig, encoded)
		end
		return true
	end

	local function jadwalkanAutoSave()
		if not autoSaveAktif or sedangMuatConfig or sudahBersih then return end
		tokenAutoSave += 1
		local tokenSaatIni = tokenAutoSave
		task.delay(0.35, function()
			if sudahBersih or not autoSaveAktif or tokenAutoSave ~= tokenSaatIni then return end
			simpanConfig()
		end)
	end

	local function terapkanConfig(data)
		if type(data) ~= "table" then return false end
		sedangMuatConfig = true
		local ok, err = pcall(function()
			if type(data.posisi) == "table" and #data.posisi == 4 then
				root.Position = UDim2.new(data.posisi[1], data.posisi[2], data.posisi[3], data.posisi[4])
			end
			if type(data.ukuran) == "table" and #data.ukuran == 2 then
				lebar = math.clamp(tonumber(data.ukuran[1]) or L, 200, 520)
				tinggi = math.clamp(tonumber(data.ukuran[2]) or T, 240, 640)
				root.Size = UDim2.fromOffset(lebar, tinggi)
			end
			if type(data.notif) == "boolean" then
				notifAktif = data.notif
			end
			if type(data.autosave) == "boolean" then
				autoSaveAktif = data.autosave
			end
			for kunci, nilai in pairs(data) do
				local handler = configHandlers[kunci]
				if handler and handler.set then
					pcall(handler.set, nilai)
				end
			end
			if terapkanTampilan then terapkanTampilan() end
		end)
		sedangMuatConfig = false
		return ok and not err
	end

	local function muatConfig()
		local raw
		if isfile and readfile then
			local okFile, isi = pcall(function()
				if isfile(namaFileConfig) then return readfile(namaFileConfig) end
			end)
			if okFile and type(isi) == "string" and #isi > 0 then
				raw = isi
			end
		end
		if not raw then
			raw = memoriConfig[namaFileConfig]
		end
		if not raw then return false end
		local okDecode, decoded = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if not okDecode then return false end
		return terapkanConfig(decoded)
	end

	-- Tab & Search
	local halaman = {}
	local adaTabUser = false
	local barTab = buat("Frame", {
		Size = UDim2.new(1, -24, 0, 30), Position = UDim2.fromOffset(12, 10),
		BackgroundTransparency = 1,
	}, badan)
	buat("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, barTab)

	local function buatTab(nama, urut)
		local tab = buat("TextButton", {
			Text = nama, LayoutOrder = urut,
			BackgroundColor3 = C.kartu, TextColor3 = C.redup, TextSize = 13,
			Font = FONT_JUDUL, AutoButtonColor = false,
		}, barTab)
		sudut(tab, 7)
		tab.TextTruncate = Enum.TextTruncate.AtEnd
		buat("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, tab)

		local wadahHal = buat("Frame", {
			Size = UDim2.new(1, -24, 1, -138), Position = UDim2.fromOffset(12, 48),
			BackgroundTransparency = 1, Visible = false, ClipsDescendants = true,
		}, badan)

		local barCari = buat("Frame", {
			Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 0),
			BackgroundColor3 = C.kartu, Visible = false,
		}, wadahHal)
		sudut(barCari, 7)
		buat("UIStroke", {Color = C.garis}, barCari)
		local kotakCari = buat("TextBox", {
			Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0),
			BackgroundTransparency = 1, Text = "", PlaceholderText = "Cari fitur...",
			PlaceholderColor3 = C.redup, TextColor3 = C.teks, TextSize = 13,
			Font = FONT_ISI, ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, barCari)

		local hal = buat("ScrollingFrame", {
			Size = UDim2.new(1, 4, 1, 0), Position = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1, ScrollBarThickness = 3,
			ScrollBarImageColor3 = C.aksen, CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, wadahHal)
		local layoutHal = buat("UIListLayout", {
			Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
		}, hal)

		local itemTerdaftar = {}
		local function saringItem()
			local q = kotakCari.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
			for _, entri in ipairs(itemTerdaftar) do
				if q == "" or entri.kunci == "" then
					entri.objek.Visible = true
				else
					entri.objek.Visible = entri.kunci:lower():find(q, 1, true) ~= nil
				end
			end
		end

		kotakCari:GetPropertyChangedSignal("Text"):Connect(saringItem)

		local function aturModeCari(aktif)
			barCari.Visible = aktif
			if aktif then
				hal.Position = UDim2.fromOffset(0, 36)
				hal.Size = UDim2.new(1, 4, 1, -36)
			else
				kotakCari.Text = ""
				hal.Position = UDim2.fromOffset(0, 0)
				hal.Size = UDim2.new(1, 4, 1, 0)
			end
		end

		table.insert(halaman, {
			tab = tab, wadah = wadahHal, hal = hal, layout = layoutHal,
			bobot = math.max(utf8.len(nama), 8),
		})
		local n, total = #halaman, 0
		for _, h in ipairs(halaman) do total += h.bobot end
		for _, h in ipairs(halaman) do
			local porsi = h.bobot / total
			h.tab.Size = UDim2.new(porsi, -8 * (n - 1) * porsi, 1, 0)
		end

		local function pilih()
			for _, h in ipairs(halaman) do
				local aktif = h.tab == tab
				h.wadah.Visible = aktif
				if aktif then
					h.wadah.Position = UDim2.fromOffset(40, 48)
					tween(h.wadah, {Position = UDim2.fromOffset(12, 48)})
				end
				h.tab.BackgroundColor3 = aktif and C.aksen or C.kartu
				h.tab.TextColor3 = aktif and C.teks or C.redup
			end
		end
		tab.Activated:Connect(pilih)
		return hal, pilih, aturModeCari, itemTerdaftar
	end

	-- Baris kartu timbul
	local urutan = 0
	local function buatWadah(hal, tinggiBaris, kataKunci, daftarItem)
		urutan += 1
		local wadah = buat("Frame", {
			Size = UDim2.new(1, -8, 0, tinggiBaris + 3), BackgroundTransparency = 1, LayoutOrder = urutan,
		}, hal)
		sudut(buat("Frame", {
			Size = UDim2.new(1, 0, 0, tinggiBaris), Position = UDim2.fromOffset(0, 3),
			BackgroundColor3 = C.tepi,
		}, wadah), 8)
		local b = buat("TextButton", {
			Text = "", Size = UDim2.new(1, 0, 0, tinggiBaris),
			BackgroundColor3 = C.kartu, AutoButtonColor = false,
		}, wadah)
		sudut(b, 8)
		b.ClipsDescendants = true
		b.InputBegan:Connect(function(i)
			if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
			local s = root:FindFirstChildOfClass("UIScale").Scale
			local x = (i.Position.X - b.AbsolutePosition.X) / s
			local r = buat("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, tinggiBaris / 2),
				Size = UDim2.fromOffset(0, 0), BackgroundColor3 = C.aksen, BackgroundTransparency = 0.5,
			}, b)
			sudut(r, 200)
			TweenService:Create(r, TweenInfo.new(0.5), {Size = UDim2.fromOffset(460, 460), BackgroundTransparency = 1}):Play()
			task.delay(0.5, function() if r and r.Parent then r:Destroy() end end)
		end)
		b.MouseButton1Down:Connect(function() b.Position = UDim2.fromOffset(0, 2) end)
		b.MouseButton1Up:Connect(function() b.Position = UDim2.new() end)
		b.MouseEnter:Connect(function() tween(b, {BackgroundColor3 = C.garis}) end)
		b.MouseLeave:Connect(function()
			b.Position = UDim2.new()
			tween(b, {BackgroundColor3 = C.kartu})
		end)
		if daftarItem then
			table.insert(daftarItem, {objek = wadah, kunci = kataKunci or ""})
		end
		return wadah, b
	end

	local function baris(hal, teks, daftarItem)
		local _, b = buatWadah(hal, 40, teks, daftarItem)
		if teks and teks ~= "" then
			local lbl = label(b, teks, UDim2.new(1, -56, 1, 0), UDim2.fromOffset(12, 0), C.teks, 13)
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
		end
		return b
	end

	local function tambahTombol(hal, teks, aksi, daftarItem)
		local b = baris(hal, teks, daftarItem)
		label(b, "›", UDim2.fromOffset(14, 38), UDim2.new(1, -24, 0, 0), C.redup, 20)
		b.Activated:Connect(function()
			if sudahBersih then return end
			b.Position = UDim2.new()
			notif(teks .. " dijalankan")
			if aksi then aksi() end
		end)
	end

	local function tambahSaklar(hal, teks, aksi, awal, daftarItem, idConfig, skipAutoSave)
		local b = baris(hal, teks, daftarItem)
		local rel = buat("Frame", {
			Size = UDim2.fromOffset(36, 20), Position = UDim2.new(1, -46, 0, 10),
			BackgroundColor3 = C.garis,
		}, b)
		rel:SetAttribute("Tetap", true)
		sudut(rel, 10)
		local knop = buat("Frame", {
			Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(3, 3),
			BackgroundColor3 = C.teks,
		}, rel)
		sudut(knop, 7)
		knop:SetAttribute("Tetap", true)

		local nyala = awal == true
		local function setState(nilaiBaru, senyap)
			nyala = not not nilaiBaru
			rel.BackgroundColor3 = nyala and C.aksen or C.garis
			knop.Position = UDim2.fromOffset(nyala and 19 or 3, 3)
			if aksi then aksi(nyala) end
			if not senyap then
				notif(teks .. (nyala and " aktif" or " nonaktif"))
				if not skipAutoSave then jadwalkanAutoSave() end
			end
		end

		if nyala then
			rel.BackgroundColor3 = C.aksen
			knop.Position = UDim2.fromOffset(19, 3)
			if aksi then task.spawn(aksi, true) end
		end

		saatTutup(function()
			if nyala then
				nyala = false
				if aksi then aksi(false) end
			end
		end)

		b.Activated:Connect(function()
			if sudahBersih then return end
			b.Position = UDim2.new()
			setState(not nyala, false)
		end)

		if idConfig then
			configHandlers[idConfig] = {
				get = function() return nyala end,
				set = function(v) setState(v, true) end,
			}
		end
	end

	local function tambahSlider(hal, teks, min, maks, awal, aksi, satuan, daftarItem, idConfig)
		satuan = satuan or ""
		local rentang = math.max(maks - min, 1)
		local b = baris(hal, "", daftarItem)
		b.Parent.Size = UDim2.new(1, -8, 0, 45)
		local judul = label(b, teks .. ": " .. awal .. satuan, UDim2.new(1, -24, 0, 18),
			UDim2.fromOffset(12, 5), C.teks, 13)
		judul.TextTruncate = Enum.TextTruncate.AtEnd

		local jalur = buat("Frame", {
			Size = UDim2.new(1, -24, 0, 6), Position = UDim2.fromOffset(12, 28),
			BackgroundColor3 = C.garis,
		}, b)
		sudut(jalur, 3)
		jalur:SetAttribute("Tetap", true)
		local rasioAwal = math.clamp((awal - min) / rentang, 0, 1)
		local isiJalur = buat("Frame", {
			Size = UDim2.fromScale(rasioAwal, 1), BackgroundColor3 = C.aksen,
		}, jalur)
		sudut(isiJalur, 3)
		isiJalur:SetAttribute("Tetap", true)

		local terakhir = awal
		local function setNilai(nilaiBaru, jalankanAksi)
			local clamped = math.clamp(math.floor(tonumber(nilaiBaru) or awal), min, maks)
			local r = math.clamp((clamped - min) / rentang, 0, 1)
			isiJalur.Size = UDim2.fromScale(r, 1)
			judul.Text = teks .. ": " .. clamped .. satuan
			terakhir = clamped
			if jalankanAksi and aksi then aksi(clamped) end
		end

		local aktif
		local function atur(x)
			local r = math.clamp((x - jalur.AbsolutePosition.X) / math.max(jalur.AbsoluteSize.X, 1), 0, 1)
			local nilai = math.floor(min + (maks - min) * r + 0.5)
			isiJalur.Size = UDim2.fromScale(r, 1)
			judul.Text = teks .. ": " .. nilai .. satuan
			return nilai
		end

		b.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				aktif, hal.ScrollingEnabled = i, false
				terakhir = atur(i.Position.X)
				if aksi then aksi(terakhir) end
			end
		end)
		local a = UIS.InputChanged:Connect(function(i)
			if aktif and (i == aktif or i.UserInputType == Enum.UserInputType.MouseMovement) then
				terakhir = atur(i.Position.X)
				if aksi then aksi(terakhir) end
			end
		end)
		local z = UIS.InputEnded:Connect(function(i)
			if aktif and (i == aktif or i.UserInputType == Enum.UserInputType.MouseButton1) then
				aktif, hal.ScrollingEnabled = nil, true
				if aksi then aksi(terakhir) end
				jadwalkanAutoSave()
			end
		end)
		saatTutup(function()
			a:Disconnect()
			z:Disconnect()
			if terakhir ~= awal and aksi then aksi(awal) end
		end)

		if idConfig then
			configHandlers[idConfig] = {
				get = function() return terakhir end,
				set = function(v) setNilai(v, true) end,
			}
		end
	end

	local function tambahLabel(hal, teks, daftarItem)
		urutan += 1
		local wadah = buat("Frame", {
			Size = UDim2.new(1, -8, 0, 28), BackgroundColor3 = C.kartu, LayoutOrder = urutan,
		}, hal)
		sudut(wadah, 7)
		buat("UIStroke", {Color = C.garis}, wadah)
		local lbl = label(wadah, teks, UDim2.new(1, -16, 1, 0), UDim2.fromOffset(8, 0), C.redup, 12)
		lbl.TextWrapped = true
		if daftarItem then
			table.insert(daftarItem, {objek = wadah, kunci = teks})
		end
		return {
			Set = function(_, teksBaru)
				lbl.Text = tostring(teksBaru)
			end,
			Label = lbl,
		}
	end

	local function tambahGaris(hal, judulTeks, daftarItem)
		urutan += 1
		local wadah = buat("Frame", {
			Size = UDim2.new(1, -8, 0, 20), BackgroundTransparency = 1, LayoutOrder = urutan,
		}, hal)
		if judulTeks and judulTeks ~= "" then
			local lbl = label(wadah, judulTeks:upper(), UDim2.new(1, -8, 1, 0), UDim2.fromOffset(4, 0), C.aksen, 11, FONT_JUDUL)
			buat("Frame", {
				Size = UDim2.new(1, -8, 0, 1), Position = UDim2.new(0, 4, 1, -2),
				BackgroundColor3 = C.garis,
			}, wadah)
			if daftarItem then
				table.insert(daftarItem, {objek = wadah, kunci = judulTeks})
			end
			return lbl
		else
			buat("Frame", {
				Size = UDim2.new(1, -8, 0, 1), Position = UDim2.new(0, 4, 0.5, 0),
				BackgroundColor3 = C.garis,
			}, wadah)
		end
	end

	local function tambahInput(hal, teks, placeholder, aksi, resetSaatFocusLost, daftarItem, idConfig)
		local wadah, b = buatWadah(hal, 56, teks .. " " .. (placeholder or ""), daftarItem)
		wadah.Size = UDim2.new(1, -8, 0, 59)
		label(b, teks, UDim2.new(1, -24, 0, 18), UDim2.fromOffset(12, 4), C.teks, 12, FONT_JUDUL)

		local kotakBg = buat("Frame", {
			Size = UDim2.new(1, -24, 0, 26), Position = UDim2.fromOffset(12, 24),
			BackgroundColor3 = C.latar,
		}, b)
		kotakBg:SetAttribute("Tetap", true)
		sudut(kotakBg, 6)
		buat("UIStroke", {Color = C.garis}, kotakBg)

		local kotak = buat("TextBox", {
			Size = UDim2.new(1, -12, 1, 0), Position = UDim2.fromOffset(6, 0),
			BackgroundTransparency = 1, Text = "",
			PlaceholderText = placeholder or "Ketik di sini...",
			PlaceholderColor3 = C.redup, TextColor3 = C.teks, TextSize = 12,
			Font = FONT_ISI, ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, kotakBg)

		kotak.FocusLost:Connect(function(enterDitekan)
			if sudahBersih then return end
			local nilai = kotak.Text
			if aksi then aksi(nilai, enterDitekan) end
			if not resetSaatFocusLost then
				jadwalkanAutoSave()
			else
				kotak.Text = ""
			end
		end)

		if idConfig then
			configHandlers[idConfig] = {
				get = function() return kotak.Text end,
				set = function(v)
					kotak.Text = tostring(v or "")
					if aksi then aksi(kotak.Text, false) end
				end,
			}
		end
		return kotak
	end

	local function tambahDropdown(hal, teks, daftarOpsi, awal, aksi, daftarItem, idConfig)
		daftarOpsi = daftarOpsi or {}
		local terpilih = awal or daftarOpsi[1] or "-"
		local terbuka = false

		urutan += 1
		local wadah = buat("Frame", {
			Size = UDim2.new(1, -8, 0, 43), BackgroundTransparency = 1, LayoutOrder = urutan,
		}, hal)

		local b = buat("TextButton", {
			Text = "", Size = UDim2.new(1, 0, 0, 40),
			BackgroundColor3 = C.kartu, AutoButtonColor = false, ZIndex = 2,
		}, wadah)
		sudut(b, 8)
		buat("UIStroke", {Color = C.garis}, b)

		label(b, teks, UDim2.new(0.52, -12, 1, 0), UDim2.fromOffset(12, 0), C.teks, 13, FONT_JUDUL)
		local lblNilai = label(b, tostring(terpilih), UDim2.new(0.44, -18, 1, 0), UDim2.new(0.52, 0, 0, 0), C.aksen, 12)
		lblNilai.TextXAlignment = Enum.TextXAlignment.Right
		lblNilai.TextTruncate = Enum.TextTruncate.AtEnd
		local panah = label(b, "▾", UDim2.fromOffset(16, 40), UDim2.new(1, -22, 0, 0), C.redup, 14)

		local daftarMenu = buat("Frame", {
			Size = UDim2.new(1, 0, 0, 0), Position = UDim2.fromOffset(0, 44),
			BackgroundColor3 = C.latar, Visible = false, ClipsDescendants = true, ZIndex = 5,
		}, wadah)
		sudut(daftarMenu, 8)
		buat("UIStroke", {Color = C.aksen}, daftarMenu)

		buat("UIListLayout", {
			Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
		}, daftarMenu)
		buat("UIPadding", {
			PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6),
		}, daftarMenu)

		local function pilihOpsi(opsiBaru, senyap)
			terpilih = opsiBaru
			lblNilai.Text = tostring(terpilih)
			terbuka = false
			panah.Text = "▾"
			daftarMenu.Visible = false
			wadah.Size = UDim2.new(1, -8, 0, 43)
			if aksi and not senyap then
				aksi(terpilih)
			end
		end

		local function bangunOpsi()
			for _, child in ipairs(daftarMenu:GetChildren()) do
				if child:IsA("TextButton") then child:Destroy() end
			end
			for idx, opsiItem in ipairs(daftarOpsi) do
				local itemBtn = buat("TextButton", {
					Text = tostring(opsiItem), Size = UDim2.new(1, 0, 0, 28),
					LayoutOrder = idx, BackgroundColor3 = C.kartu,
					TextColor3 = opsiItem == terpilih and C.aksen or C.teks,
					TextSize = 12, Font = FONT_ISI, AutoButtonColor = false, ZIndex = 6,
				}, daftarMenu)
				sudut(itemBtn, 6)
				itemBtn.Activated:Connect(function()
					pilihOpsi(opsiItem, false)
					notif(teks .. ": " .. tostring(opsiItem))
					jadwalkanAutoSave()
				end)
			end
		end

		bangunOpsi()

		b.Activated:Connect(function()
			if sudahBersih then return end
			terbuka = not terbuka
			panah.Text = terbuka and "▴" or "▾"
			if terbuka then
				bangunOpsi()
				daftarMenu.Visible = true
				local tinggiMenu = math.min(#daftarOpsi * 32 + 12, 160)
				daftarMenu.Size = UDim2.new(1, 0, 0, tinggiMenu)
				wadah.Size = UDim2.new(1, -8, 0, 44 + tinggiMenu + 4)
			else
				daftarMenu.Visible = false
				wadah.Size = UDim2.new(1, -8, 0, 43)
			end
		end)

		if daftarItem then
			table.insert(daftarItem, {objek = wadah, kunci = teks .. " " .. tostring(terpilih)})
		end

		if idConfig then
			configHandlers[idConfig] = {
				get = function() return terpilih end,
				set = function(v)
					if v ~= nil then pilihOpsi(v, true) end
				end,
			}
		end

		return {
			SetOpsi = function(_, opsiBaru, awalBaru)
				daftarOpsi = opsiBaru or {}
				if awalBaru ~= nil then
					terpilih = awalBaru
					lblNilai.Text = tostring(terpilih)
				end
				bangunOpsi()
			end,
			Ambil = function() return terpilih end,
		}
	end

	local function tambahKeybind(hal, teks, defaultKey, aksi, daftarItem, idConfig)
		local b = baris(hal, teks, daftarItem)
		local kunciAktif = typeof(defaultKey) == "EnumItem" and defaultKey or nil
		local menungguInput = false

		local chip = buat("TextButton", {
			Text = kunciAktif and kunciAktif.Name or "None",
			Size = UDim2.fromOffset(66, 24), Position = UDim2.new(1, -76, 0, 8),
			BackgroundColor3 = C.latar, TextColor3 = C.aksen, TextSize = 11,
			Font = FONT_JUDUL, AutoButtonColor = false,
		}, b)
		sudut(chip, 6)
		buat("UIStroke", {Color = C.garis}, chip)

		local function setKunci(keyCodeBaru)
			kunciAktif = keyCodeBaru
			menungguInput = false
			chip.Text = kunciAktif and kunciAktif.Name or "None"
			chip.TextColor3 = C.aksen
		end

		chip.Activated:Connect(function()
			if sudahBersih then return end
			menungguInput = true
			chip.Text = "..."
			chip.TextColor3 = C.teks
		end)

		b.Activated:Connect(function()
			if sudahBersih or menungguInput then return end
			b.Position = UDim2.new()
			if aksi then aksi(kunciAktif) end
		end)

		local connKey = UIS.InputBegan:Connect(function(input, diproses)
			if sudahBersih then return end
			if menungguInput then
				if input.UserInputType == Enum.UserInputType.Keyboard then
					if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
						setKunci(nil)
						jadwalkanAutoSave()
					else
						setKunci(input.KeyCode)
						notif(teks .. " -> " .. input.KeyCode.Name)
						jadwalkanAutoSave()
					end
				end
				return
			end
			if not diproses and kunciAktif and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == kunciAktif then
				if aksi then aksi(kunciAktif) end
			end
		end)

		saatTutup(function()
			connKey:Disconnect()
		end)

		if idConfig then
			configHandlers[idConfig] = {
				get = function() return kunciAktif and kunciAktif.Name or nil end,
				set = function(namaKey)
					if type(namaKey) == "string" and Enum.KeyCode[namaKey] then
						setKunci(Enum.KeyCode[namaKey])
					elseif namaKey == nil then
						setKunci(nil)
					end
				end,
			}
		end
	end

	-- Footer status & profil pemain
	local status = label(badan, "RightShift: sembunyikan panel", UDim2.new(1, -24, 0, 24),
		UDim2.new(0, 12, 1, -84), C.redup, 11)

	local pemain = Players.LocalPlayer
	local profil = buat("Frame", {
		Size = UDim2.new(1, -24, 0, 48), Position = UDim2.new(0, 12, 1, -58),
		BackgroundColor3 = C.kartu,
	}, badan)
	sudut(profil, 10)
	buat("UIStroke", {Color = C.garis}, profil)
	local foto = buat("ImageLabel", {
		Size = UDim2.fromOffset(36, 36), Position = UDim2.fromOffset(6, 6),
		BackgroundColor3 = C.latar,
		Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(pemain.UserId),
	}, profil)
	sudut(foto, 18)
	buat("UIStroke", {Color = C.aksen, Thickness = 1.5}, foto)
	local titik = buat("Frame", {
		Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(32, 32),
		BackgroundColor3 = Color3.fromRGB(70, 210, 120), ZIndex = 2,
	}, profil)
	sudut(titik, 5)
	local nama = label(profil, pemain.DisplayName, UDim2.new(1, -60, 0, 18),
		UDim2.fromOffset(52, 7), C.teks, 13, FONT_JUDUL)
	local akun = label(profil, "@" .. pemain.Name, UDim2.new(1, -60, 0, 14),
		UDim2.fromOffset(52, 26), C.redup, 11)
	nama.TextTruncate = Enum.TextTruncate.AtEnd
	akun.TextTruncate = Enum.TextTruncate.AtEnd

	-- Fungsi pembatas posisi agar tidak keluar layar
	local function clampPosisi(posBaru, lebarObj, tinggiObj, skalaObj)
		local vp = workspace.CurrentCamera.ViewportSize
		local s = skalaObj or 1
		local wScaled = lebarObj * s
		local hScaled = tinggiObj * s
		local xAbs = posBaru.X.Scale * vp.X + posBaru.X.Offset
		local yAbs = posBaru.Y.Scale * vp.Y + posBaru.Y.Offset
		local minX = -wScaled * 0.75
		local maxX = vp.X - wScaled * 0.25
		local minY = 0
		local maxY = vp.Y - hScaled * 0.25
		local clampedX = math.clamp(xAbs, math.min(minX, maxX), math.max(minX, maxX))
		local clampedY = math.clamp(yAbs, math.min(minY, maxY), math.max(minY, maxY))
		return UDim2.fromOffset(math.floor(clampedX + 0.5), math.floor(clampedY + 0.5))
	end

	-- Drag, keybind RightShift, minimize, close
	local geser, mulai, posAwal
	header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			geser, mulai, posAwal = i, i.Position, root.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then geser = nil end
			end)
		end
	end)
	local k1 = UIS.InputChanged:Connect(function(i)
		if geser and (i == geser or (geser.UserInputType == Enum.UserInputType.MouseButton1
			and i.UserInputType == Enum.UserInputType.MouseMovement)) then
			local d = i.Position - mulai
			local target = UDim2.new(posAwal.X.Scale, posAwal.X.Offset + d.X,
				posAwal.Y.Scale, posAwal.Y.Offset + d.Y)
			root.Position = clampPosisi(target, lebar, kecil and TH or tinggi, skala.Scale)
		end
	end)
	local k1End = UIS.InputEnded:Connect(function(i)
		if geser and (i == geser or i.UserInputType == Enum.UserInputType.MouseButton1) then
			geser = nil
			jadwalkanAutoSave()
		end
	end)
	local k2 = UIS.InputBegan:Connect(function(i, diproses)
		if not diproses and i.KeyCode == Enum.KeyCode.RightShift then
			root.Visible = not root.Visible
		end
	end)
	saatTutup(function()
		k1:Disconnect()
		k1End:Disconnect()
		k2:Disconnect()
	end)

	local kecil = false
	btnMin.Activated:Connect(function()
		kecil = not kecil
		btnMin.Text = kecil and "+" or "—"
		tween(root, {Size = UDim2.fromOffset(lebar, kecil and TH or tinggi)})
	end)
	btnTutup.Activated:Connect(function()
		bersihkan()
		local sk = root:FindFirstChildOfClass("UIScale")
		local t = TweenService:Create(sk, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0})
		t.Completed:Connect(function() gui:Destroy() end)
		t:Play()
	end)

	-- ===== TEMA & TRANSPARANSI =====
	local rgb = Color3.fromRGB
	local TEMA = {
		{nama = "Aurora", rgb(16, 185, 129), rgb(37, 99, 235), rgb(124, 58, 237)},
		{nama = "Senja", rgb(249, 115, 22), rgb(219, 39, 119), rgb(91, 33, 182)},
		{nama = "Lautan", rgb(34, 211, 238), rgb(29, 78, 216), rgb(15, 23, 72)},
		{nama = "Neon", rgb(236, 72, 153), rgb(139, 92, 246), rgb(6, 182, 212)},
		{nama = "Lava", rgb(250, 176, 20), rgb(220, 38, 38), rgb(60, 7, 10)},
		{nama = "Galaksi", rgb(12, 10, 40), rgb(109, 40, 217), rgb(219, 39, 119)},
	}

	local latarGambar = buat("ImageLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0,
		ScaleType = Enum.ScaleType.Crop, ImageColor3 = Color3.fromRGB(170, 170, 170),
		Visible = false,
	}, muka)
	sudut(latarGambar, 12)

	local latarGradasi = buat("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 0, Visible = false,
	}, muka)
	sudut(latarGradasi, 12)
	local warnaLatar = buat("UIGradient", {Rotation = 90}, latarGradasi)

	local nilaiAsli = setmetatable({}, {__mode = "k"})
	local adalahKartu = setmetatable({}, {__mode = "k"})
	local pudar = 0
	local nomorTema = 0

	terapkanTampilan = function()
		latarGambar.ImageTransparency = pudar
		local pakaiGambar = latarGambar.Visible
		for _, o in ipairs(root:GetDescendants()) do
			if o:IsA("GuiObject") and not o:GetAttribute("Tetap") then
				if nilaiAsli[o] == nil then
					nilaiAsli[o] = o.BackgroundTransparency
					adalahKartu[o] = o.BackgroundColor3 == C.kartu
				end
				local asli = nilaiAsli[o]
				if (pakaiGambar or latarGradasi.Visible) and adalahKartu[o] then asli = math.max(asli, 0.35) end
				local k = (o.BackgroundColor3 == C.tepi) and math.min(1, pudar * 3) or pudar
				o.BackgroundTransparency = asli + (1 - asli) * k
				if o:IsA("TextLabel") or o:IsA("TextButton") then
					o.TextStrokeTransparency = (pakaiGambar or pudar > 0.25) and 0.65 or 1
				end
			end
		end
	end

	local function gambarDariId(id)
		local alamat = ("rbxassetid://%.0f"):format(id)
		local ok, objek = pcall(function() return game:GetObjects(alamat) end)
		if ok and objek[1] and objek[1]:IsA("Decal") then
			alamat = objek[1].Texture
		end
		local berhasil = false
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync({alamat}, function(_, status)
				berhasil = status == Enum.AssetFetchStatus.Success
			end)
		end)
		return berhasil and alamat or nil
	end

	local function pasangGambar(sumber)
		local hasil
		if type(sumber) == "number" then
			hasil = gambarDariId(sumber)
			if not hasil then
				notif("ID ini tidak bisa dimuat")
				return false
			end
		elseif type(sumber) == "string" then
			local ambil = getcustomasset or getsynasset
			local ok, aset = pcall(function()
				assert(ambil and isfile and isfile(sumber))
				return ambil(sumber)
			end)
			if not ok then
				notif("File " .. sumber .. " tidak bisa dimuat")
				return false
			end
			hasil = aset
		end
		latarGradasi.Visible = false
		latarGambar.Image = hasil or ""
		latarGambar.Visible = hasil ~= nil
		terapkanTampilan()
		return true
	end

	local function pasangGradasi(tema)
		if tema then
			warnaLatar.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, tema[1]),
				ColorSequenceKeypoint.new(0.5, tema[2]),
				ColorSequenceKeypoint.new(1, tema[3]),
			})
		else
			warnaLatar.Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.new(1, 1, 1))
		end
		latarGambar.Visible = false
		latarGradasi.Visible = true
		terapkanTampilan()
	end

	-- Tab bawaan Pengaturan
	local setelan, _, _, itemSetelan = buatTab("Pengaturan", 100)

	tambahSaklar(setelan, "Notifikasi", function(on) notifAktif = on end, true, itemSetelan)
	tambahSaklar(setelan, "Auto Save", function(on)
		autoSaveAktif = on
		if on then simpanConfig() end
	end, autoSaveAktif, itemSetelan, nil, true)

	tambahTombol(setelan, "Ganti tema warna", function()
		nomorTema = nomorTema % #TEMA + 1
		pasangGradasi(TEMA[nomorTema])
		notif("Tema: " .. TEMA[nomorTema].nama)
		jadwalkanAutoSave()
	end, itemSetelan)

	configHandlers["_tema"] = {
		get = function() return nomorTema end,
		set = function(idx)
			local n = tonumber(idx)
			if n and TEMA[n] then
				nomorTema = n
				pasangGradasi(TEMA[nomorTema])
			end
		end,
	}

	local barisId = baris(setelan, "", itemSetelan)
	local kotak = buat("TextBox", {
		Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1, Text = "", PlaceholderText = "Tempel ID gambar di sini",
		PlaceholderColor3 = C.redup, TextColor3 = C.teks, TextSize = 13,
		Font = FONT_ISI, ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, barisId)
	kotak.FocusLost:Connect(function()
		if kotak.Text:match("^%s*$") then
			pasangGradasi(nomorTema > 0 and TEMA[nomorTema] or nil)
			jadwalkanAutoSave()
			return
		end
		local id = tonumber(kotak.Text:match("%d+"))
		if id and pasangGambar(id) then
			jadwalkanAutoSave()
		end
	end)

	configHandlers["_gambar_id"] = {
		get = function() return kotak.Text end,
		set = function(v)
			kotak.Text = tostring(v or "")
			if kotak.Text:match("^%s*$") then
				pasangGradasi(nomorTema > 0 and TEMA[nomorTema] or nil)
			else
				local id = tonumber(kotak.Text:match("%d+"))
				if id then pasangGambar(id) end
			end
		end,
	}

	tambahSlider(setelan, "Transparansi", 0, 100, 0, function(v)
		pudar = v / 100
		terapkanTampilan()
	end, "%", itemSetelan, "_transparansi")

	tambahTombol(setelan, "Simpan config", function()
		if simpanConfig() then
			notif("Config tersimpan")
		else
			notif("Gagal menyimpan config")
		end
	end, itemSetelan)

	tambahTombol(setelan, "Muat config", function()
		if muatConfig() then
			notif("Config dimuat")
		else
			notif("Config belum tersedia")
		end
	end, itemSetelan)

	tambahTombol(setelan, "Reset posisi & ukuran", function()
		lebar, tinggi = L, T
		if resetSkala then resetSkala() end
		root.Position = UDim2.fromOffset(30, 30)
		tween(root, {Size = UDim2.fromOffset(L, T)})
		jadwalkanAutoSave()
	end, itemSetelan)

	-- ===== ANIMASI & FPS =====
	local tepi = muka:FindFirstChildOfClass("UIStroke")
	tepi.Color, tepi.Thickness = Color3.new(1, 1, 1), 1.8
	local kilau = buat("UIGradient", {Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.aksen),
		ColorSequenceKeypoint.new(0.5, C.garis),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 100, 255)),
	})}, tepi)
	TweenService:Create(kilau, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
		{Rotation = 360}):Play()

	skala.Scale = ukuran * 0.6
	TweenService:Create(skala, TweenInfo.new(0.45, Enum.EasingStyle.Back), {Scale = ukuran}):Play()

	local frame, waktu = 0, os.clock()
	local k3 = RunService.RenderStepped:Connect(function()
		if not root.Visible or kecil then return end
		frame += 1
		local lewat = os.clock() - waktu
		if lewat >= 1 then
			status.Text = ("FPS %d  |  RightShift: sembunyikan"):format(frame / lewat)
			frame, waktu = 0, os.clock()
		end
	end)
	saatTutup(function() k3:Disconnect() end)

	notif("Panel siap digunakan")

	-- ===== TOMBOL MELAYANG (bisa di-drag & di-clamp) =====
	local bulat = buat("TextButton", {
		Text = "≡", Size = UDim2.fromOffset(44, 44), Position = UDim2.new(1, -58, 0.4, 0),
		BackgroundColor3 = C.latar, TextColor3 = C.teks, TextSize = 22,
		Font = FONT_JUDUL, AutoButtonColor = false,
	}, gui)
	sudut(bulat, 22)
	local cincin = buat("UIStroke", {
		Color = C.aksen, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, bulat)
	TweenService:Create(cincin, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{Transparency = 0.7}):Play()

	local geserBulat, mulaiBulat, posBulatAwal, bergerakBulat = nil, nil, nil, false
	bulat.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			geserBulat, mulaiBulat, posBulatAwal, bergerakBulat = i, i.Position, bulat.Position, false
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then geserBulat = nil end
			end)
		end
	end)
	local kb1 = UIS.InputChanged:Connect(function(i)
		if geserBulat and (i == geserBulat or (geserBulat.UserInputType == Enum.UserInputType.MouseButton1
			and i.UserInputType == Enum.UserInputType.MouseMovement)) then
			local d = i.Position - mulaiBulat
			if d.Magnitude > 6 then bergerakBulat = true end
			local target = UDim2.new(posBulatAwal.X.Scale, posBulatAwal.X.Offset + d.X,
				posBulatAwal.Y.Scale, posBulatAwal.Y.Offset + d.Y)
			bulat.Position = clampPosisi(target, 44, 44, 1)
		end
	end)
	saatTutup(function() kb1:Disconnect() end)

	bulat.Activated:Connect(function()
		if bergerakBulat then
			bergerakBulat = false
			return
		end
		root.Visible = not root.Visible
		if root.Visible then
			skala.Scale = ukuran * 0.6
			TweenService:Create(skala, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Scale = ukuran}):Play()
		end
	end)

	-- ===== PEGANGAN UKURAN =====
	local pegang = buat("TextButton", {
		Text = "◢", Size = UDim2.fromOffset(34, 34), Position = UDim2.new(1, -34, 1, -34),
		BackgroundTransparency = 1, TextColor3 = C.aksen, TextSize = 16,
		Font = FONT_JUDUL, TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Bottom, ZIndex = 10, AutoButtonColor = false,
	}, muka)
	buat("UIPadding", {PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 3)}, pegang)

	local skalaDasar = ukuran
	resetSkala = function()
		ukuran = skalaDasar
		tween(skala, {Scale = ukuran})
	end

	local tarik, titikAwal, lebarAwal, tinggiAwal
	pegang.InputBegan:Connect(function(i)
		if kecil then return end
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			local f = skala.Scale / skalaDasar
			tarik, titikAwal, lebarAwal, tinggiAwal = i, i.Position, lebar * f, tinggi * f
		end
	end)
	local r1 = UIS.InputChanged:Connect(function(i)
		if tarik and (i == tarik or (tarik.UserInputType == Enum.UserInputType.MouseButton1
			and i.UserInputType == Enum.UserInputType.MouseMovement)) then
			local d = (i.Position - titikAwal) / skalaDasar
			local w, h = lebarAwal + d.X, tinggiAwal + d.Y
			local f = math.clamp(math.min(w / L, math.max(h / T, 1)), 0.85, 1.4)
			ukuran = skalaDasar * f
			skala.Scale = ukuran
			lebar = math.clamp(w / f, 200, 520)
			tinggi = math.clamp(h / f, 240, 640)
			root.Size = UDim2.fromOffset(lebar, tinggi)
		end
	end)
	local r2 = UIS.InputEnded:Connect(function(i)
		if not (tarik and (i == tarik or i.UserInputType == Enum.UserInputType.MouseButton1)) then return end
		tarik = nil
		for _, h in ipairs(halaman) do
			if h.wadah.Visible then
				local isi = h.layout.AbsoluteContentSize.Y / skala.Scale
				local pas = math.clamp(math.ceil(isi) + 192, 240, 640)
				if math.abs(tinggi - pas) < 30 then
					tinggi = pas
					tween(root, {Size = UDim2.fromOffset(lebar, tinggi)})
				end
			end
		end
		jadwalkanAutoSave()
	end)
	btnMin.Activated:Connect(function()
		task.defer(function() pegang.Visible = not kecil end)
	end)
	saatTutup(function()
		r1:Disconnect()
		r2:Disconnect()
	end)

	pasangGradasi()

	-- ===== FONT TAHOMA OPSIONAL =====
	if opsi.fontTahoma then
		local ambilAset = getcustomasset or getsynasset
		local ok, keluarga = pcall(function()
			assert(ambilAset and isfile and writefile and isfile("tahoma.ttf"))
			local biasa = ambilAset("tahoma.ttf")
			local tebal = isfile("tahomabd.ttf") and ambilAset("tahomabd.ttf") or biasa
			writefile("tahoma_font.json", HttpService:JSONEncode({
				name = "Tahoma",
				faces = {
					{name = "Regular", weight = 400, style = "normal", assetId = biasa},
					{name = "Bold", weight = 700, style = "normal", assetId = tebal},
				},
			}))
			return ambilAset("tahoma_font.json")
		end)

		if ok then
			local function pakaiTahoma(o)
				if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
					pcall(function()
						o.FontFace = Font.new(keluarga, o.FontFace.Weight)
					end)
				end
			end
			for _, o in ipairs(gui:GetDescendants()) do pakaiTahoma(o) end
			gui.DescendantAdded:Connect(pakaiTahoma)
		end
	end

	-- ===== API LIBRARY =====
	local Window, jumlahTab, semuaTabObj = {}, 0, {}

	function Window:Tab(nama, opsiTab)
		opsiTab = opsiTab or {}
		jumlahTab += 1
		local hal, pilih, aturModeCari, daftarItem = buatTab(nama, jumlahTab)
		if not adaTabUser then
			adaTabUser = true
			pilih()
		end
		if opsiTab.cari then
			aturModeCari(true)
		end

		local Tab = {}
		function Tab:AktifkanCari(aktif)
			aturModeCari(aktif ~= false)
		end
		function Tab:Label(teks)
			return tambahLabel(hal, teks, daftarItem)
		end
		function Tab:Garis(judulTeks)
			return tambahGaris(hal, judulTeks, daftarItem)
		end
		function Tab:Tombol(teks, aksi)
			tambahTombol(hal, teks, aksi, daftarItem)
		end
		function Tab:Saklar(teks, aksi, awal, idConfig)
			tambahSaklar(hal, teks, aksi, awal, daftarItem, idConfig)
		end
		function Tab:Slider(teks, min, maks, awal, aksi, satuan, idConfig)
			tambahSlider(hal, teks, min, maks, awal, aksi, satuan, daftarItem, idConfig)
		end
		function Tab:Input(teks, placeholder, aksi, resetSaatFocusLost, idConfig)
			return tambahInput(hal, teks, placeholder, aksi, resetSaatFocusLost, daftarItem, idConfig)
		end
		function Tab:Dropdown(teks, daftarOpsi, awal, aksi, idConfig)
			return tambahDropdown(hal, teks, daftarOpsi, awal, aksi, daftarItem, idConfig)
		end
		function Tab:Keybind(teks, defaultKey, aksi, idConfig)
			tambahKeybind(hal, teks, defaultKey, aksi, daftarItem, idConfig)
		end

		table.insert(semuaTabObj, Tab)
		return Tab
	end

	function Window:CariSemua(aktif)
		for _, t in ipairs(semuaTabObj) do
			t:AktifkanCari(aktif ~= false)
		end
	end

	function Window:SimpanConfig()
		return simpanConfig()
	end

	function Window:MuatConfig()
		return muatConfig()
	end

	function Window:Notif(teks)
		notif(teks)
	end

	function Window:SaatTutup(fn)
		saatTutup(fn)
	end

	if opsi.autoLoadConfig then
		task.defer(muatConfig)
	end

	return Window
end

return Library
