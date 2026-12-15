-- Panel 3D profesional (PC + HP): tab, tombol, saklar, drag, minimize, close
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Library = {}

function Library.new(opsi)
opsi = opsi or {}
local JUDUL, SUBJUDUL = opsi.judul or "Control Panel", opsi.subjudul or "versi 2.0"
local NAMA = "Panel3D"
-- Arimo (mirip Arial) dipakai kalau file Tahoma tidak ada
local FONT_JUDUL = Enum.Font.ArimoBold
local FONT_ISI = Enum.Font.Arimo
local resetSkala -- diisi di bagian pegangan ukuran
local L, T, TH = 260, 476, 52
local lebar, tinggi = L, T -- ukuran saat ini

local C = {
	latar = Color3.fromRGB(24, 26, 32),
	kartu = Color3.fromRGB(34, 37, 45),
	tepi = Color3.fromRGB(12, 13, 17),
	garis = Color3.fromRGB(55, 60, 72),
	aksen = Color3.fromRGB(76, 141, 255),
	teks = Color3.fromRGB(236, 238, 243),
	redup = Color3.fromRGB(140, 147, 162),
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
local function tween(o, props)
	TweenService:Create(o, TweenInfo.new(0.18, Enum.EasingStyle.Quad), props):Play()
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

-- Pembersih: semua yang didaftarkan di sini dijalankan sekali saat panel ditutup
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
buat("UIScale", {Scale = math.min(1, (layar.Y - 70) / (T + 8))}, root)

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
label(header, JUDUL, UDim2.new(1, -110, 0, 18), UDim2.fromOffset(24, 9), C.teks, 17, FONT_JUDUL)
label(header, SUBJUDUL, UDim2.new(1, -110, 0, 14), UDim2.fromOffset(24, 29), C.redup, 11)

local function tombolHeader(teks, x, warnaHover)
	local b = buat("TextButton", {
		Text = teks, Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, x, 0, 12),
		BackgroundColor3 = C.kartu, TextColor3 = C.teks, TextSize = 16,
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

-- Tab
local halaman = {}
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
		BackgroundColor3 = C.kartu, TextColor3 = C.redup, TextSize = 14,
		Font = FONT_JUDUL, AutoButtonColor = false,
	}, barTab)
	sudut(tab, 7)
	-- teks selalu muat di dalam tab
	tab.TextScaled, tab.TextTruncate = true, Enum.TextTruncate.AtEnd
	buat("UITextSizeConstraint", {MaxTextSize = 13, MinTextSize = 8}, tab)
	buat("UIPadding", {PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}, tab)
	local hal = buat("ScrollingFrame", {
		Size = UDim2.new(1, -20, 1, -138), Position = UDim2.fromOffset(12, 50),
		BackgroundTransparency = 1, Visible = false, ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.aksen, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, badan)
	buat("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, hal)
	table.insert(halaman, {tab = tab, hal = hal, bobot = math.max(utf8.len(nama), 8)})
	-- lebar tiap tab sebanding dengan panjang namanya
	local n, total = #halaman, 0
	for _, h in ipairs(halaman) do total += h.bobot end
	for _, h in ipairs(halaman) do
		local porsi = h.bobot / total
		h.tab.Size = UDim2.new(porsi, -8 * (n - 1) * porsi, 1, 0)
	end
	local function pilih()
		for _, h in ipairs(halaman) do
			local aktif = h.tab == tab
			h.hal.Visible = aktif
			if aktif then
				h.hal.Position = UDim2.fromOffset(40, 50)
				tween(h.hal, {Position = UDim2.fromOffset(12, 50)})
			end
			h.tab.BackgroundColor3 = aktif and C.aksen or C.kartu
			h.tab.TextColor3 = aktif and C.teks or C.redup
		end
	end
	tab.Activated:Connect(pilih)
	return hal, pilih
end

-- Notifikasi melayang
local notifAktif, toastAktif = true, nil
local function notif(teks)
	if not notifAktif then return end
	if toastAktif then toastAktif:Destroy() end
	local t = buat("Frame", {
		Size = UDim2.fromOffset(220, 40), Position = UDim2.new(1, 20, 1, -60),
		BackgroundColor3 = C.kartu,
	}, gui)
	toastAktif = t
	sudut(t, 8)
	buat("UIStroke", {Color = C.aksen}, t)
	label(t, teks, UDim2.new(1, -20, 1, 0), UDim2.fromOffset(12, 0), C.teks, 13)
	tween(t, {Position = UDim2.new(1, -234, 1, -60)})
	task.delay(2, function()
		if not t.Parent then return end
		tween(t, {Position = UDim2.new(1, 20, 1, -60)})
		task.wait(0.25)
		t:Destroy()
	end)
end

-- Baris kartu timbul
local urutan = 0
local function baris(hal, teks)
	urutan += 1
	local wadah = buat("Frame", {
		Size = UDim2.new(1, -8, 0, 43), BackgroundTransparency = 1, LayoutOrder = urutan,
	}, hal)
	sudut(buat("Frame", {
		Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 3),
		BackgroundColor3 = C.tepi,
	}, wadah), 8)
	local b = buat("TextButton", {
		Text = "", Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = C.kartu, AutoButtonColor = false,
	}, wadah)
	sudut(b, 8)
	b.ClipsDescendants = true
	b.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local skala = root:FindFirstChildOfClass("UIScale").Scale
		local x = (i.Position.X - b.AbsolutePosition.X) / skala
		local r = buat("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, 20),
			Size = UDim2.fromOffset(0, 0), BackgroundColor3 = C.aksen, BackgroundTransparency = 0.5,
		}, b)
		sudut(r, 200)
		TweenService:Create(r, TweenInfo.new(0.5), {Size = UDim2.fromOffset(460, 460), BackgroundTransparency = 1}):Play()
		task.delay(0.5, function() r:Destroy() end)
	end)
	label(b, teks, UDim2.new(1, -60, 1, 0), UDim2.fromOffset(12, 0), C.teks, 13)
	b.MouseButton1Down:Connect(function() b.Position = UDim2.fromOffset(0, 2) end)
	b.MouseButton1Up:Connect(function() b.Position = UDim2.new() end)
	b.MouseEnter:Connect(function() tween(b, {BackgroundColor3 = C.garis}) end)
	b.MouseLeave:Connect(function()
		b.Position = UDim2.new()
		tween(b, {BackgroundColor3 = C.kartu})
	end)
	return b
end

local function tambahTombol(hal, teks, aksi)
	local b = baris(hal, teks)
	label(b, "›", UDim2.fromOffset(14, 38), UDim2.new(1, -24, 0, 0), C.redup, 22)
	b.Activated:Connect(function()
		if sudahBersih then return end
		b.Position = UDim2.new()
		notif(teks .. " dijalankan")
		aksi()
	end)
end

local function tambahSaklar(hal, teks, aksi, awal)
	local b = baris(hal, teks)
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
	if nyala then
		rel.BackgroundColor3 = C.aksen
		knop.Position = UDim2.fromOffset(19, 3)
		task.spawn(aksi, true)
	end
	saatTutup(function()
		if nyala then
			nyala = false
			aksi(false) -- matikan fitur yang masih aktif
		end
	end)
	b.Activated:Connect(function()
		if sudahBersih then return end
		b.Position = UDim2.new()
		nyala = not nyala
		tween(rel, {BackgroundColor3 = nyala and C.aksen or C.garis})
		tween(knop, {Position = UDim2.fromOffset(nyala and 19 or 3, 3)})
		aksi(nyala)
		notif(teks .. (nyala and " aktif" or " nonaktif"))
	end)
end

local status = label(badan, "RightShift: sembunyikan panel", UDim2.new(1, -24, 0, 24),
	UDim2.new(0, 12, 1, -84), C.redup, 11)

-- Footer profil pemain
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

-- Drag, keybind, minimize, close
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
		root.Position = UDim2.new(posAwal.X.Scale, posAwal.X.Offset + d.X,
			posAwal.Y.Scale, posAwal.Y.Offset + d.Y)
	end
end)
local k2 = UIS.InputBegan:Connect(function(i, diproses)
	if not diproses and i.KeyCode == Enum.KeyCode.RightShift then
		root.Visible = not root.Visible
	end
end)
saatTutup(function()
	k1:Disconnect()
	k2:Disconnect()
end)
local kecil = false
btnMin.Activated:Connect(function()
	kecil = not kecil
	btnMin.Text = kecil and "+" or "—"
	tween(root, {Size = UDim2.fromOffset(lebar, kecil and TH or tinggi)})
end)
btnTutup.Activated:Connect(function()
	bersihkan() -- reset dulu, baru animasi tutup
	local sk = root:FindFirstChildOfClass("UIScale")
	local t = TweenService:Create(sk, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0})
	t.Completed:Connect(function() gui:Destroy() end)
	t:Play()
end)

-- Tab bawaan (selalu paling kanan)
local setelan, bukaSetelan = buatTab("Pengaturan", 100)
bukaSetelan()
tambahSaklar(setelan, "Notifikasi", function(on) notifAktif = on end, true)
tambahTombol(setelan, "Reset posisi & ukuran", function()
	lebar, tinggi = L, T
	resetSkala()
	root.Position = UDim2.fromOffset(30, 30)
	tween(root, {Size = UDim2.fromOffset(L, T)})
end)

-- ===== ANIMASI =====
-- Garis tepi bercahaya yang berputar
local tepi = muka:FindFirstChildOfClass("UIStroke")
tepi.Color, tepi.Thickness = Color3.new(1, 1, 1), 1.8
local kilau = buat("UIGradient", {Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C.aksen),
	ColorSequenceKeypoint.new(0.5, C.garis),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 100, 255)),
})}, tepi)
TweenService:Create(kilau, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
	{Rotation = 360}):Play()

-- Muncul membesar saat dibuka
local skala = root:FindFirstChildOfClass("UIScale")
local ukuran = skala.Scale
skala.Scale = ukuran * 0.6
TweenService:Create(skala, TweenInfo.new(0.45, Enum.EasingStyle.Back), {Scale = ukuran}):Play()

-- FPS langsung
local frame, waktu = 0, os.clock()
local k3 = game:GetService("RunService").RenderStepped:Connect(function()
	frame += 1
	local lewat = os.clock() - waktu
	if lewat >= 1 then
		status.Text = ("FPS %d  |  RightShift: sembunyikan"):format(frame / lewat)
		frame, waktu = 0, os.clock()
	end
end)
saatTutup(function() k3:Disconnect() end)

notif("Panel siap digunakan")

-- ===== TOMBOL MELAYANG (buka/sembunyikan, cocok untuk HP) =====
local bulat = buat("TextButton", {
	Text = "≡", Size = UDim2.fromOffset(44, 44), Position = UDim2.new(1, -58, 0.4, 0),
	BackgroundColor3 = C.latar, TextColor3 = C.teks, TextSize = 24,
	Font = FONT_JUDUL, AutoButtonColor = false,
}, gui)
sudut(bulat, 22)
local cincin = buat("UIStroke", {
	Color = C.aksen, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, bulat)
TweenService:Create(cincin, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{Transparency = 0.7}):Play()
bulat.Activated:Connect(function()
	root.Visible = not root.Visible
	if root.Visible then
		skala.Scale = ukuran * 0.6
		TweenService:Create(skala, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Scale = ukuran}):Play()
	end
end)

-- ===== SLIDER =====
local function tambahSlider(hal, teks, min, maks, awal, aksi, satuan)
	satuan = satuan or ""
	local b = baris(hal, "")
	b.Parent.Size = UDim2.new(1, -8, 0, 43)
	local judul = label(b, teks .. ": " .. awal .. satuan, UDim2.new(1, -24, 0, 22),
		UDim2.fromOffset(12, 2), C.teks, 13)
	local jalur = buat("Frame", {
		Size = UDim2.new(1, -24, 0, 6), Position = UDim2.fromOffset(12, 28),
		BackgroundColor3 = C.garis,
	}, b)
	sudut(jalur, 3)
	jalur:SetAttribute("Tetap", true)
	local isiJalur = buat("Frame", {
		Size = UDim2.fromScale((awal - min) / (maks - min), 1), BackgroundColor3 = C.aksen,
	}, jalur)
	sudut(isiJalur, 3)
	isiJalur:SetAttribute("Tetap", true)

	local aktif
	local function atur(x)
		local r = math.clamp((x - jalur.AbsolutePosition.X) / jalur.AbsoluteSize.X, 0, 1)
		local nilai = math.floor(min + (maks - min) * r + 0.5)
		isiJalur.Size = UDim2.fromScale(r, 1)
		judul.Text = teks .. ": " .. nilai .. satuan
		return nilai
	end
	local terakhir = awal
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			aktif, hal.ScrollingEnabled = i, false
			terakhir = atur(i.Position.X)
			aksi(terakhir)
		end
	end)
	local a = UIS.InputChanged:Connect(function(i)
		if aktif and (i == aktif or i.UserInputType == Enum.UserInputType.MouseMovement) then
			terakhir = atur(i.Position.X)
			aksi(terakhir)
		end
	end)
	local z = UIS.InputEnded:Connect(function(i)
		if aktif and (i == aktif or i.UserInputType == Enum.UserInputType.MouseButton1) then
			aktif, hal.ScrollingEnabled = nil, true
			aksi(terakhir)
		end
	end)
	saatTutup(function()
		a:Disconnect()
		z:Disconnect()
		if terakhir ~= awal then aksi(awal) end -- kembali ke nilai awal
	end)
end

-- ===== TRANSPARANSI SELURUH PANEL =====
-- ===== TEMA GAMBAR =====
-- Tiap tema punya 3 warna: atas, tengah, bawah (bebas ditambah)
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

-- Latar gradasi hitam ke putih, dipakai saat kotak ID kosong
local latarGradasi = buat("Frame", {
	Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
	ZIndex = 0, Visible = false,
}, muka)
sudut(latarGradasi, 12)
local warnaLatar = buat("UIGradient", {Rotation = 90}, latarGradasi)

local nilaiAsli = setmetatable({}, {__mode = "k"})
local adalahKartu = setmetatable({}, {__mode = "k"})
local pudar = 0

local function terapkanTampilan()
	latarGambar.ImageTransparency = pudar
	for _, o in ipairs(root:GetDescendants()) do
		if o:IsA("GuiObject") and not o:GetAttribute("Tetap") then
			if nilaiAsli[o] == nil then
				nilaiAsli[o] = o.BackgroundTransparency
				adalahKartu[o] = o.BackgroundColor3 == C.kartu
			end
			local asli = nilaiAsli[o]
			-- saat ada gambar, kartu dibuat tembus pandang
			if (latarGambar.Visible or latarGradasi.Visible) and adalahKartu[o] then asli = math.max(asli, 0.35) end
			local k = (o.BackgroundColor3 == C.tepi) and math.min(1, pudar * 3) or pudar
			o.BackgroundTransparency = asli + (1 - asli) * k
			if o:IsA("TextLabel") or o:IsA("TextButton") then
				o.TextStrokeTransparency = (latarGambar.Visible or latarGradasi.Visible or pudar > 0) and 0.45 or 1
			end
		end
	end
end

-- ID decal dan ID gambar berbeda: kalau decal, ambil tekstur aslinya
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

local nomor = 0
tambahTombol(setelan, "Ganti tema warna", function()
	nomor = nomor % #TEMA + 1
	pasangGradasi(TEMA[nomor])
	notif("Tema: " .. TEMA[nomor].nama)
end)

-- Tempel ID gambar langsung dari panel
local barisId = baris(setelan, "")
local kotak = buat("TextBox", {
	Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(12, 0),
	BackgroundTransparency = 1, Text = "", PlaceholderText = "Tempel ID gambar di sini",
	PlaceholderColor3 = C.redup, TextColor3 = C.teks, TextSize = 13,
	Font = FONT_ISI, ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
}, barisId)
kotak.FocusLost:Connect(function()
	if kotak.Text:match("^%s*$") then
		pasangGradasi()
		return
	end
	local id = tonumber(kotak.Text:match("%d+"))
	if id then pasangGambar(id) end
end)

tambahSlider(setelan, "Transparansi", 0, 100, 0, function(v)
	pudar = v / 100
	terapkanTampilan()
end, "%")

-- ===== PEGANGAN UKURAN (pojok kanan bawah, mouse + sentuh) =====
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

-- Lebar dan tinggi bebas. Teks baru membesar kalau panel dilebarkan DAN ditinggikan.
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
	-- kalau tingginya sudah dekat dengan isi tab, pas-kan otomatis
	for _, hal in ipairs(badan:GetChildren()) do
		if hal:IsA("ScrollingFrame") and hal.Visible then
			local isi = hal:FindFirstChildOfClass("UIListLayout").AbsoluteContentSize.Y / skala.Scale
			local pas = math.clamp(math.ceil(isi) + 192, 240, 640)
			if math.abs(tinggi - pas) < 30 then
				tinggi = pas
				tween(root, {Size = UDim2.fromOffset(lebar, tinggi)})
			end
		end
	end
end)
btnMin.Activated:Connect(function()
	task.defer(function() pegang.Visible = not kecil end) -- tunggu status minimize berubah
end)
saatTutup(function()
	r1:Disconnect()
	r2:Disconnect()
end)

-- Kotak ID masih kosong saat pertama dibuka
pasangGradasi()

-- ===== FONT TAHOMA =====
-- Taruh tahoma.ttf (dan tahomabd.ttf untuk tebal) di folder workspace executor
local ambilAset = getcustomasset or getsynasset
local ok, keluarga = pcall(function()
	assert(ambilAset and isfile and writefile and isfile("tahoma.ttf"))
	local biasa = ambilAset("tahoma.ttf")
	local tebal = isfile("tahomabd.ttf") and ambilAset("tahomabd.ttf") or biasa
	writefile("tahoma_font.json", game:GetService("HttpService"):JSONEncode({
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
	gui.DescendantAdded:Connect(pakaiTahoma) -- untuk notifikasi baru
end

-- ===== API LIBRARY =====
local Window, jumlahTab = {}, 0

function Window:Tab(nama)
	jumlahTab += 1
	local hal, pilih = buatTab(nama, jumlahTab)
	if jumlahTab == 1 then pilih() end
	local Tab = {}
	function Tab:Tombol(teks, aksi)
		tambahTombol(hal, teks, aksi)
	end
	function Tab:Saklar(teks, aksi, awal)
		tambahSaklar(hal, teks, aksi, awal)
	end
	function Tab:Slider(teks, min, maks, awal, aksi)
		tambahSlider(hal, teks, min, maks, awal, aksi)
	end
	return Tab
end

function Window:Notif(teks)
	notif(teks)
end

function Window:SaatTutup(fn)
	saatTutup(fn)
end

return Window
end

return Library
