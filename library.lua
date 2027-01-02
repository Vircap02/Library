-- Hub Library v3
-- Yang tampil hanya header (judul, pengaturan, minimize, close). Isinya dibuat dari scriptmu:
--   local Window = Library.new({judul = "Hub Saya"})
--   local Tab = Window:Tab("Utama")
--   Tab:Tombol("Aksi", function() end)
local Library = {}

-- ===== DAFTAR DESAIN =====
local DESAIN = {
	{id = "hp", nama = "HP", tema = "Polos", daftarTema = {"Polos", "Aurora", "Lautan"}, lebar = 260, tinggi = 450, minLebar = 200, sudut = 30, tepi = 8, sudutTepi = 38, status = 22, tombolSamping = true, pulau = true, garisHome = true},
	{id = "modern", nama = "Modern", tema = "Grafit", daftarTema = {"Grafit", "Biru Malam", "Zamrud"}, lebar = 300, tinggi = 390, minLebar = 240, sudut = 14, tepi = 0, status = 0, tabAtas = true, bayang = true},
	{id = "kaca", nama = "Kaca", tema = "Kaca Ungu", daftarTema = {"Kaca Ungu", "Kaca Laut", "Kaca Persik"}, lebar = 300, tinggi = 400, minLebar = 240, sudut = 26, tepi = 0, status = 0, kaca = true, bayang = true},
	{id = "neon", nama = "Neon", tema = "Cyber", daftarTema = {"Cyber", "Magma Neon", "Toxic"}, lebar = 300, tinggi = 390, minLebar = 240, sudut = 6, tepi = 0, status = 0, tabAtas = true, glow = true},
	{id = "hub", nama = "Hub PC", tema = "Slate", daftarTema = {"Slate", "Royal", "Crimson"}, lebar = 480, tinggi = 320, minLebar = 360, sudut = 12, tepi = 0, status = 0, sisi = 128, bayang = true},
}
table.insert(DESAIN, {id = "holo", nama = "Hologram", tema = "Holo Biru", daftarTema = {"Holo Biru", "Holo Ungu", "Holo Oranye"}, lebar = 300, tinggi = 400, minLebar = 240, sudut = 3, tepi = 0, status = 0, tabAtas = true, glow = true, holo = true})
local function cariDesain(id)
	for _, d in ipairs(DESAIN) do
		if d.id == tostring(id):lower() then return d end
	end
end

-- Layar pilih desain. Menunggu sampai salah satu kartu ditekan, lalu mengembalikan desainnya
local function layarPilih(gui, C, bisaBatal)
	local function buat(kelas, props, induk, r)
		local o = Instance.new(kelas)
		if o:IsA("GuiObject") then o.BorderSizePixel = 0 end -- UIScale dll. tidak punya properti ini
		for k, v in pairs(props) do o[k] = v end
		if o:IsA("GuiObject") then o:SetAttribute("Pratinjau", true) end -- tidak ikut gaya tema
		if r then
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, r)
			c.Parent = o
		end
		o.Parent = induk
		return o
	end
	local function teks(induk, isi, ukuran, posisi, besar, font)
		return buat("TextLabel", {
			Text = isi, Size = ukuran, Position = posisi, TextSize = besar, Font = font,
			TextColor3 = C.teks, BackgroundTransparency = 1,
		}, induk)
	end

	local latar = buat("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Active = true,
	}, gui)
	local kotak = buat("Frame", {
		Size = UDim2.fromOffset(300, 300), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = C.latar,
	}, latar, 16)
	local layar = workspace.CurrentCamera.ViewportSize
	buat("UIScale", {Scale = math.min(1.2, (layar.X - 30) / 300, (layar.Y - 90) / 300)}, kotak)
	teks(kotak, "Pilih desain", UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 12), 16, Enum.Font.GothamBold)

	local daftar = buat("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, -50), Position = UDim2.fromOffset(0, 44), BackgroundTransparency = 1,
		ScrollBarThickness = 4, CanvasSize = UDim2.fromOffset(0, math.ceil(#DESAIN / 2) * 126),
	}, kotak)

	local hasil
	if bisaBatal then
		local batal = buat("TextButton", {
			Text = "×", Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -36, 0, 9),
			BackgroundColor3 = C.kartu, TextColor3 = C.teks, TextSize = 18, Font = Enum.Font.GothamBold,
		}, kotak, 14)
		batal.Activated:Connect(function() hasil = false end)
	end
	for i, d in ipairs(DESAIN) do
		local kartu = buat("TextButton", {
			Text = "", Size = UDim2.fromOffset(132, 118), BackgroundColor3 = C.kartu,
			Position = UDim2.fromOffset(12 + ((i - 1) % 2) * 144, math.floor((i - 1) / 2) * 126),
		}, daftar, 10)
		-- gambar kecil bentuk desainnya, lengkap dengan ornamennya
		local kr, kn, at, bw = d.kiri or d.tepi, d.kanan or d.tepi, d.atas or d.tepi, d.bawah or d.tepi
		local k = math.min(108 / (d.lebar + kr + kn), 82 / (d.tinggi + at + bw))
		local w, h = d.lebar * k, d.tinggi * k
		local dasar = buat("Frame", {
			Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1,
			Position = UDim2.fromOffset(66 - w / 2 + (kr - kn) * k / 2, 50 - h / 2 + (at - bw) * k / 2),
		}, kartu)
		local te = math.max(d.tepi * k, 2)
		local ta, tb = math.max((d.tepiAtas or d.tepi) * k, 2), math.max((d.tepiBawah or d.tepi) * k, 2)
		buat("Frame", {
			Size = UDim2.new(1, te * 2, 1, ta + tb), Position = UDim2.fromOffset(-te, -ta),
			BackgroundColor3 = d.warnaTepi and Color3.fromRGB(unpack(d.warnaTepi)) or (d.glow and C.aksen or Color3.fromRGB(92, 96, 108)),
		}, dasar, math.floor(d.sudut / 4) + 3)
		local muka = buat("Frame", {
			Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.latar, ClipsDescendants = true,
		}, dasar, math.floor(d.sudut / 4))
		buat("Frame", {Size = UDim2.new(0.5, 0, 0, 4), Position = UDim2.fromOffset(6, 10), BackgroundColor3 = C.aksen}, muka, 2)
		local kiri = d.sisi and 22 or 6
		for b = 0, 2 do
			buat("Frame", {Size = UDim2.new(1, -kiri - 6, 0, 7), Position = UDim2.fromOffset(kiri, 20 + b * 11), BackgroundColor3 = C.garis}, muka, 2)
		end
		if d.sisi then
			buat("Frame", {Size = UDim2.new(0, 12, 1, -26), Position = UDim2.fromOffset(5, 20), BackgroundColor3 = C.kartu}, muka, 3)
		end
		if d.pulau then
			buat("Frame", {Size = UDim2.fromOffset(16, 4), Position = UDim2.new(0.5, -8, 0, 2), BackgroundColor3 = Color3.new(0, 0, 0)}, muka, 2)
		end
		teks(kartu, d.nama, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 1, -20), 12, Enum.Font.GothamMedium)
		kartu.Activated:Connect(function() hasil = hasil or d end)
	end

	while hasil == nil and gui.Parent do task.wait() end
	latar:Destroy()
	return hasil
end

function Library.new(opsi)
opsi = opsi or {}
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local JUDUL, SUBJUDUL = opsi.judul or "Hub", opsi.subjudul or ""
local namaFile = (opsi.config or JUDUL):gsub("[^%w_%-]", "_")
if opsi.perGame then namaFile = namaFile .. "_" .. game.PlaceId end
local NAMA = "Hub_" .. namaFile

-- Gotham: tajam di ukuran kecil. Alternatif: BuilderSansBold/BuilderSansMedium atau Nunito
local FONT_JUDUL = Enum.Font.GothamBold
local FONT_ISI = Enum.Font.GothamMedium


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
local function tween(o, props, detik)
	TweenService:Create(o, TweenInfo.new(detik or 0.18, Enum.EasingStyle.Quad), props):Play()
end
local function label(induk, teks, ukuran, posisi, warna, besar, font)
	return buat("TextLabel", {
		Text = teks, Size = ukuran, Position = posisi, TextColor3 = warna,
		TextTruncate = Enum.TextTruncate.AtEnd, TextSize = besar, Font = font or FONT_ISI,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
	}, induk)
end

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn = NAMA, false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent = parent end)
if not gui.Parent then gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end

-- Pembersih: semua yang didaftarkan dijalankan sekali saat panel ditutup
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

-- ===== SIMPAN OTOMATIS (file JSON di folder workspace executor) =====
local FOLDER = "PanelConfig"
local pathFile = FOLDER .. "/" .. namaFile .. ".json"
local bisaSimpan = writefile ~= nil and readfile ~= nil and isfile ~= nil
local simpanan, menunggu = {}, false
if bisaSimpan then
	pcall(function()
		if makefolder and isfolder and not isfolder(FOLDER) then makefolder(FOLDER) end
		if isfile(pathFile) then
			local data = HttpService:JSONDecode(readfile(pathFile))
			if type(data) == "table" then simpanan = data end
		end
	end)
end
local function tulisConfig()
	if not bisaSimpan then return end
	pcall(function() writefile(pathFile, HttpService:JSONEncode(simpanan)) end)
end
local function simpan(kunci, nilai)
	simpanan[kunci] = nilai
	if menunggu then return end
	menunggu = true
	task.delay(1, function() -- ditunda agar slider tidak menulis file terus-menerus
		menunggu = false
		tulisConfig()
	end)
end
local function ambil(kunci, bawaan)
	local v = simpanan[kunci]
	if v == nil then return bawaan end
	return v
end
saatTutup(function()
	if menunggu then
		menunggu = false
		tulisConfig()
	end
end)

-- ===== PILIH DESAIN (hanya muncul kalau belum ada pilihan tersimpan) =====
local D = cariDesain(opsi.desain) or cariDesain(simpanan["_sys/desain"])
if not D then
	D = layarPilih(gui, C)
	if not D then coroutine.yield() end -- script di-execute ulang saat masih memilih: yang lama berhenti di sini
	simpanan["_sys/desain"] = D.id
	simpanan["_sys/ukuran"] = nil -- ukuran lama milik desain lain
	simpanan["_sys/tema"] = D.tema
	tulisConfig() -- langsung ditulis, tidak ditunda
end

local ST = D.status -- tinggi status bar
local L, T, TH = D.lebar, D.tinggi, 52 + ST -- lebar, tinggi awal, tinggi header
local LEBAR_MIN, LEBAR_MAKS, TINGGI_MIN, TINGGI_MAKS = D.minLebar, 620, 180, 640
local lebar, tinggi = L, T

-- ===== JENDELA =====
local ukSimpan = ambil("_sys/ukuran", nil)
if type(ukSimpan) == "table" then
	lebar = math.clamp(tonumber(ukSimpan.w) or L, LEBAR_MIN, LEBAR_MAKS)
	tinggi = math.clamp(tonumber(ukSimpan.h) or T, TINGGI_MIN, TINGGI_MAKS)
end
local awalX, awalY = math.max(30, (D.kiri or 0) + 8), math.max(30, (D.atas or 0) + 8)
local posPanel = UDim2.fromOffset(awalX, awalY)
local posSimpan = ambil("_sys/pos", nil)
if type(posSimpan) == "table" then
	local v = workspace.CurrentCamera.ViewportSize
	posPanel = UDim2.fromOffset(
		math.clamp(tonumber(posSimpan[1]) or 30, 0, math.max(0, v.X - 80)),
		math.clamp(tonumber(posSimpan[2]) or 30, 0, math.max(0, v.Y - 80)))
end

local root = buat("Frame", {
	Size = UDim2.fromOffset(lebar, tinggi), Position = posPanel, BackgroundTransparency = 1,
}, gui)
local layar = workspace.CurrentCamera.ViewportSize
local skala = buat("UIScale", {Scale = math.min(1, (layar.Y - 70) / (T + math.max(20, (D.atas or 0) + (D.bawah or 0))),
	(layar.X - 40) / (L + math.max(20, (D.kiri or 0) + (D.kanan or 0))))}, root)
local skalaAsli = skala.Scale
local ukuran = skalaAsli * ((type(ukSimpan) == "table" and math.clamp(tonumber(ukSimpan.f) or 1, 0.85, 1.4)) or 1)

-- ===== BODI: tombol samping + bezel (Tetap = tidak ikut transparansi) =====
if D.tombolSamping then
	for _, t in ipairs({{0, -11, 0.16, 0.06}, {0, -11, 0.25, 0.1}, {0, -11, 0.37, 0.1}, {1, 7, 0.27, 0.14}}) do
		local tb = buat("Frame", {
			Size = UDim2.new(0, 4, t[4], 0), Position = UDim2.new(t[1], t[2], t[3], 0),
			BackgroundColor3 = Color3.fromRGB(70, 74, 84), ZIndex = 0,
		}, root)
		tb:SetAttribute("Tetap", true)
		sudut(tb, 2)
	end
end
if D.tepi > 0 then
	local bezel = buat("Frame", {
		Size = UDim2.new(1, D.tepi * 2, 1, (D.tepiAtas or D.tepi) + (D.tepiBawah or D.tepi)),
		Position = UDim2.fromOffset(-D.tepi, -(D.tepiAtas or D.tepi)),
		BackgroundColor3 = D.warnaTepi and Color3.fromRGB(unpack(D.warnaTepi)) or Color3.fromRGB(6, 6, 8), ZIndex = 0,
	}, root)
	bezel:SetAttribute("Tetap", true)
	bezel:SetAttribute("Layar", true)
	sudut(bezel, D.sudutTepi)
	buat("UIStroke", {Color = Color3.fromRGB(92, 96, 108), Thickness = D.tepi > 2 and 2 or 1}, bezel)
	if D.kamera then
		local kam = buat("Frame", {
			Size = UDim2.fromOffset(6, 6), Position = UDim2.new(0.5, -3, 0, 4),
			BackgroundColor3 = Color3.fromRGB(40, 56, 96),
		}, bezel)
		kam:SetAttribute("Tetap", true)
		sudut(kam, 3)
	end
end
local muka = buat("Frame", {
	Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.latar, ClipsDescendants = true,
}, root)
muka:SetAttribute("Layar", true)
sudut(muka, D.sudut)
local tepi = buat("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 1.2}, muka)
local kilau = buat("UIGradient", {Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C.aksen),
	ColorSequenceKeypoint.new(0.5, C.garis),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 100, 255)),
})}, tepi)
TweenService:Create(kilau, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
	{Rotation = 360}):Play()

-- Gaya tepi per desain (hanya HP yang memakai bingkai pelangi berputar)
if D.id ~= "hp" then
	kilau.Enabled = false
	tepi.Color = D.glow and C.aksen or Color3.new(1, 1, 1)
	tepi.Thickness = D.glow and 1.5 or 1
	tepi.Transparency = D.glow and 0 or (D.kaca and 0.65 or 0.9)
end
if D.kaca then muka.BackgroundTransparency = 0.2 end
-- bayangan lembut (hitam) atau pendar neon (warna aksen): beberapa garis makin tipis ke luar
if D.bayang or D.glow then
	for i = 1, 3 do
		local lapis = buat("Frame", {
			Size = UDim2.new(1, i * 4, 1, i * 4), Position = UDim2.fromOffset(-i * 2, -i * 2),
			BackgroundTransparency = 1, ZIndex = 0,
		}, root)
		lapis:SetAttribute("Tetap", true)
		lapis:SetAttribute("Layar", true)
		sudut(lapis, D.sudut + i * 2)
		buat("UIStroke", {
			Color = D.glow and C.aksen or Color3.new(0, 0, 0), Thickness = 2,
			Transparency = (D.glow and 0.45 or 0.6) + i * 0.13,
		}, lapis)
	end
end

-- ===== EFEK HOLOGRAM: tembus pandang, siku sudut, garis pindai =====
if D.holo then
	muka.BackgroundTransparency = 0.35
	local function efek(induk, ukur, pos, tembus, z)
		local f = buat("Frame", {Size = ukur, Position = pos, BackgroundColor3 = C.aksen, BackgroundTransparency = tembus, ZIndex = z}, induk)
		f:SetAttribute("Tetap", true)
		return f
	end
	for _, x in ipairs({0, 1}) do -- empat siku di luar panel
		for _, y in ipairs({0, 1}) do
			local px, py = x == 0 and -7 or 7, y == 0 and -7 or 7
			efek(root, UDim2.fromOffset(28, 3), UDim2.new(x, px - x * 28, y, py - y * 3), 0, 3)
			efek(root, UDim2.fromOffset(3, 28), UDim2.new(x, px - x * 3, y, py - y * 28), 0, 3)
		end
	end
	for i = 0, 105 do -- garis-garis tipis khas proyeksi
		efek(muka, UDim2.new(1, 0, 0, 1), UDim2.fromOffset(0, i * 6), 0.92, 0)
	end
	local pindai = efek(muka, UDim2.new(1, 0, 0, 2), UDim2.new(0, 0, 0, 0), 0.35, 8)
	TweenService:Create(pindai, TweenInfo.new(2.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
		{Position = UDim2.new(0, 0, 1, -2), BackgroundTransparency = 0.8}):Play()
	TweenService:Create(tepi, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{Transparency = 0.6}):Play()
end

-- Lapisan latar tema (gradasi / gambar), di bawah semua isi
-- CanvasGroup: bentuk wallpaper ikut terpotong mengikuti sudut bulat layar
local latarTema = buat("CanvasGroup", {
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0, Visible = false,
}, muka)
latarTema:SetAttribute("Tetap", true)
sudut(latarTema, D.sudut)
local latarGambar = buat("ImageLabel", {
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0,
	ScaleType = Enum.ScaleType.Crop, ImageColor3 = Color3.fromRGB(170, 170, 170), Visible = false,
}, muka)
latarGambar:SetAttribute("Layar", true)
sudut(latarGambar, D.sudut)

-- ===== HEADER: judul, pengaturan, minimize, close =====
local header = buat("Frame", {
	Size = UDim2.new(1, 0, 0, TH), BackgroundTransparency = 1, Active = true,
}, muka)
local batang = buat("Frame", {
	Size = UDim2.fromOffset(4, 26), Position = UDim2.fromOffset(12, 13 + ST), BackgroundColor3 = C.aksen,
}, header)
sudut(batang, 2)
batang:SetAttribute("Tetap", true)
batang.Visible = not D.kaca
local judulLb = label(header, JUDUL, UDim2.new(1, -130, 0, 18), UDim2.fromOffset(24, 9 + ST), C.teks, 17, FONT_JUDUL)
local subLb = label(header, SUBJUDUL, UDim2.new(1, -130, 0, 14), UDim2.fromOffset(24, 29 + ST), C.redup, 11)

local function tombolHeader(teks, x, warnaHover)
	local b = buat("TextButton", {
		Text = teks, Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, x, 0, 12 + ST),
		BackgroundColor3 = C.kartu, TextColor3 = C.teks, TextSize = 16,
		Font = FONT_JUDUL, AutoButtonColor = false,
	}, header)
	sudut(b, 14)
	b.MouseEnter:Connect(function() tween(b, {BackgroundColor3 = warnaHover}) end)
	b.MouseLeave:Connect(function() tween(b, {BackgroundColor3 = b:GetAttribute("Aktif") and C.aksen or C.kartu}) end)
	return b
end
local btnGear = tombolHeader("", -102, C.garis)
local btnMin = tombolHeader("—", -70, C.garis)
local btnTutup = tombolHeader("×", -38, C.merah)

-- Ikon pengaturan digambar sendiri (tiga slider) agar tidak bergantung pada font
for i, knop in ipairs({0.65, 0.3, 0.8}) do
	local y = 5 + (i - 1) * 7
	local gr = buat("Frame", {
		Size = UDim2.fromOffset(16, 2), Position = UDim2.fromOffset(6, y + 3), BackgroundColor3 = C.teks,
	}, btnGear)
	gr:SetAttribute("Tetap", true)
	local kn = buat("Frame", {
		Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(3 + 16 * knop, y + 1), BackgroundColor3 = C.teks,
	}, btnGear)
	kn:SetAttribute("Tetap", true)
	sudut(kn, 3)
end

-- ===== STATUS BAR: jam, dynamic island, sinyal, baterai =====
local function hias(induk, ukur, pos, warna, r)
	local f = buat("Frame", {Size = ukur, Position = pos, BackgroundColor3 = warna}, induk)
	f:SetAttribute("Tetap", true)
	sudut(f, r)
	return f
end
if ST > 0 then
	local jam = label(header, os.date("%H:%M"), UDim2.fromOffset(40, 16), UDim2.fromOffset(20, 5), C.teks, 11, FONT_JUDUL)
	if D.pulau then
		local pulau = hias(header, UDim2.fromOffset(68, 17), UDim2.new(0.5, -34, 0, 5), Color3.new(0, 0, 0), 9)
		hias(pulau, UDim2.fromOffset(7, 7), UDim2.new(1, -15, 0.5, -3), Color3.fromRGB(22, 32, 58), 4)
	end
	for i = 1, 4 do -- sinyal
		hias(header, UDim2.fromOffset(3, 2 + i * 2), UDim2.new(1, -65 + i * 5, 0, 16 - i * 2), C.teks, 1)
	end
	local baterai = hias(header, UDim2.fromOffset(19, 10), UDim2.new(1, -38, 0, 8), C.redup, 3)
	hias(baterai, UDim2.fromOffset(13, 6), UDim2.fromOffset(2, 2), C.teks, 1)
	hias(header, UDim2.fromOffset(2, 4), UDim2.new(1, -18, 0, 11), C.redup, 1)
	task.spawn(function()
		while not sudahBersih do
			jam.Text = os.date("%H:%M")
			task.wait(5)
		end
	end)
end

if D.garisHome then
	local garisHome = hias(muka, UDim2.fromOffset(90, 4), UDim2.new(0.5, -45, 1, -8), C.teks, 2)
	garisHome.ZIndex = 5
end

local badan = buat("Frame", {
	Size = UDim2.new(1, 0, 1, -TH), Position = UDim2.fromOffset(0, TH),
	BackgroundTransparency = 1, ClipsDescendants = true,
}, muka)
buat("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.garis}, badan)

-- ===== NOTIFIKASI =====
local notifAktif, toastAktif = true, nil
local JENIS = {
	sukses = Color3.fromRGB(70, 210, 120), bahaya = C.merah, peringatan = Color3.fromRGB(250, 176, 20),
}
local function notif(teks, detik, jenis)
	if not notifAktif then return end
	if toastAktif then toastAktif:Destroy() end
	local t = buat("Frame", {
		Size = UDim2.fromOffset(220, 40), Position = UDim2.new(1, 20, 1, -60), BackgroundColor3 = C.kartu,
	}, gui)
	toastAktif = t
	sudut(t, 8)
	buat("UIStroke", {Color = JENIS[jenis] or C.aksen}, t)
	label(t, teks, UDim2.new(1, -20, 1, 0), UDim2.fromOffset(12, 0), C.teks, 13)
	tween(t, {Position = UDim2.new(1, -234, 1, -60)})
	task.delay(detik or 2, function()
		if not t.Parent then return end
		tween(t, {Position = UDim2.new(1, 20, 1, -60)})
		task.wait(0.25)
		t:Destroy()
	end)
end

-- Semua callback milikmu lewat sini: kalau scriptmu error, panel tetap jalan
local function panggil(fn, ...)
	if not fn then return end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[" .. JUDUL .. "] " .. tostring(err))
		notif("Error di script (lihat console)", 3, "bahaya")
	end
end

-- ===== FOOTER OPSIONAL (opsi.profil / opsi.fps) =====
local yBawah, status = 24, nil
if opsi.profil then
	local pemain = Players.LocalPlayer
	local kartuProfil = buat("Frame", {
		Size = UDim2.new(1, -24, 0, 48), Position = UDim2.new(0, 12, 1, -(yBawah + 48)), BackgroundColor3 = C.kartu,
	}, badan)
	sudut(kartuProfil, 10)
	buat("UIStroke", {Color = C.garis}, kartuProfil)
	local foto = buat("ImageLabel", {
		Size = UDim2.fromOffset(36, 36), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.latar,
		Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(pemain.UserId),
	}, kartuProfil)
	sudut(foto, 18)
	buat("UIStroke", {Color = C.aksen, Thickness = 1.5}, foto)
	local titik = buat("Frame", {
		Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(32, 32),
		BackgroundColor3 = Color3.fromRGB(70, 210, 120), ZIndex = 2,
	}, kartuProfil)
	titik:SetAttribute("Tetap", true)
	sudut(titik, 5)
	label(kartuProfil, pemain.DisplayName, UDim2.new(1, -60, 0, 18), UDim2.fromOffset(52, 7), C.teks, 13, FONT_JUDUL)
	label(kartuProfil, "@" .. pemain.Name, UDim2.new(1, -60, 0, 14), UDim2.fromOffset(52, 26), C.redup, 11)
	yBawah = yBawah + 58
end
if opsi.fps then
	status = label(badan, "FPS", UDim2.new(1, -24, 0, 20), UDim2.new(0, 12, 1, -(yBawah + 20)),
		Color3.fromRGB(205, 210, 222), 11)
	status.BackgroundTransparency, status.BackgroundColor3 = 0.35, C.latar
	sudut(status, 6)
	buat("UIPadding", {PaddingLeft = UDim.new(0, 8)}, status)
	yBawah = yBawah + 26
end
local ruangBawah = yBawah

-- ===== HALAMAN DAN TAB =====
local tabs, aktifTab, setelanTerbuka, atasHal = {}, nil, false, 10
local ruangTab = 0
local SISI = D.sisi or 0 -- > 0: tab disusun tegak di kiri
local geserSisi = 0
local barTab = buat("Frame", {
	Size = SISI > 0 and UDim2.new(0, SISI, 1, -(ruangBawah + 10)) or UDim2.new(1, -24, 0, 42),
	Position = SISI > 0 and UDim2.fromOffset(12, 10) or (D.tabAtas and UDim2.fromOffset(12, 10) or UDim2.new(0, 12, 1, -(ruangBawah + 42))),
	BackgroundColor3 = C.kartu, Visible = false,
}, badan)
sudut(barTab, SISI > 0 and 8 or 21)
buat("UIPadding", {
	PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
	PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
}, barTab)
buat("UIListLayout", {
	FillDirection = SISI > 0 and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
}, barTab)

local function buatHal(nama)
	local hal = buat("ScrollingFrame", {
		Name = nama, BackgroundTransparency = 1, Visible = false, ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.aksen, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, badan)
	buat("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, hal)
	return hal
end
local halSet = buatHal("Pengaturan")

local function ukurHal(hal)
	hal.Size = UDim2.new(1, -24 - geserSisi, 1, -(atasHal + ruangBawah + ruangTab))
	hal.Position = UDim2.fromOffset(12 + geserSisi, atasHal + (D.tabAtas and ruangTab or 0))
end
local function tata() -- bar tab hanya muncul kalau ada 2 tab atau lebih
	local tampilBar = #tabs >= 2 and not setelanTerbuka
	barTab.Visible = tampilBar
	ruangTab = (tampilBar and SISI == 0) and 50 or 0
	geserSisi = (tampilBar and SISI > 0) and SISI + 8 or 0
	for _, t in ipairs(tabs) do ukurHal(t.hal) end
	ukurHal(halSet)
end
local function tampilkan(animasi)
	for _, t in ipairs(tabs) do
		local aktif = t == aktifTab
		t.hal.Visible = aktif and not setelanTerbuka
		t.tombol.BackgroundColor3 = aktif and C.aksen or C.kartu
		t.tombol.TextColor3 = aktif and C.teks or C.redup
	end
	halSet.Visible = setelanTerbuka
	btnGear:SetAttribute("Aktif", setelanTerbuka)
	btnGear.BackgroundColor3 = setelanTerbuka and C.aksen or C.kartu
	tata()
	local hal = setelanTerbuka and halSet or (aktifTab and aktifTab.hal)
	if animasi and hal then
		local y = atasHal + (D.tabAtas and ruangTab or 0)
		hal.Position = UDim2.fromOffset(40 + geserSisi, y)
		tween(hal, {Position = UDim2.fromOffset(12 + geserSisi, y)})
	end
end
btnGear.Activated:Connect(function()
	setelanTerbuka = not setelanTerbuka
	tampilkan(true)
end)

local function buatTab(nama)
	local tombol = buat("TextButton", {
		Text = nama, BackgroundColor3 = C.kartu, TextColor3 = C.redup, TextSize = 13, Font = FONT_JUDUL,
		AutoButtonColor = false, LayoutOrder = #tabs + 1, TextScaled = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, barTab)
	sudut(tombol, SISI > 0 and 6 or 17)
	buat("UITextSizeConstraint", {MaxTextSize = 13, MinTextSize = 8}, tombol)
	local jarak = buat("UIPadding", {PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}, tombol)
	if SISI > 0 then
		jarak.PaddingLeft = UDim.new(0, 32)
		tombol.TextXAlignment = Enum.TextXAlignment.Left
		local ikon = buat("TextLabel", {
			Text = nama:sub(1, utf8.offset(nama, 2) and utf8.offset(nama, 2) - 1 or -1):upper(),
			Size = UDim2.fromOffset(20, 20), Position = UDim2.new(0, -26, 0.5, -10),
			BackgroundColor3 = C.latar, TextColor3 = C.teks, TextSize = 11, Font = FONT_JUDUL,
		}, tombol)
		sudut(ikon, 6)
	end
	local t = {nama = nama, tombol = tombol, hal = buatHal(nama), bobot = math.max(utf8.len(nama) or 8, 8)}
	table.insert(tabs, t)
	local n, total = #tabs, 0 -- lebar tiap tab sebanding dengan panjang namanya
	for _, x in ipairs(tabs) do total = total + x.bobot end
	for _, x in ipairs(tabs) do
		local porsi = x.bobot / total
		x.tombol.Size = SISI > 0 and UDim2.new(1, 0, 0, 30) or UDim2.new(porsi, -4 * (n - 1) * porsi, 1, 0)
	end
	tombol.Activated:Connect(function()
		setelanTerbuka, aktifTab = false, t
		tampilkan(true)
	end)
	if not aktifTab then aktifTab = t end
	tampilkan(false)
	return t.hal, t
end

-- ===== BARIS DASAR (kartu timbul dengan efek tekan dan riak) =====
local urutan = 0
local function baris(hal, teks)
	urutan = urutan + 1
	local wadah = buat("Frame", {Size = UDim2.new(1, -8, 0, 43), BackgroundTransparency = 1, LayoutOrder = urutan}, hal)
	local b = buat("TextButton", {
		Text = "", Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.kartu,
		AutoButtonColor = false, ClipsDescendants = true,
	}, wadah)
	sudut(b, 12)
	buat("UIStroke", {Color = Color3.new(1, 1, 1), Transparency = 0.9, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, b):SetAttribute("Baris", true)
	b.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local x = (i.Position.X - b.AbsolutePosition.X) / skala.Scale
		local r = buat("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, 20),
			Size = UDim2.fromOffset(0, 0), BackgroundColor3 = C.aksen, BackgroundTransparency = 0.5,
		}, b)
		r:SetAttribute("Tetap", true)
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
local function isiBaris(b, ukuranLabel)
	local lb = b:FindFirstChildWhichIsA("TextLabel")
	lb.Size = ukuranLabel
	return lb
end

-- ===== ELEMEN =====
local E = {}

-- Semua elemen punya :Hapus(), :Tampil(true/false), :Teks("judul baru")
local function hiasi(obj, wadah, lb, sebelum)
	function obj:Hapus()
		if sebelum then sebelum() end
		if wadah.Parent then wadah:Destroy() end
	end
	function obj:Tampil(ya) wadah.Visible = ya ~= false end
	function obj:Teks(t)
		if lb then lb.Text = t end
	end
	return obj
end

-- Tombol sekali tekan. jeda (detik, opsional) = waktu tunggu antar tekan
function E.Tombol(hal, teks, aksi, jeda)
	local b = baris(hal, teks)
	label(b, "›", UDim2.fromOffset(14, 38), UDim2.new(1, -24, 0, 0), C.redup, 22)
	local terakhir = -1e9
	b.Activated:Connect(function()
		if sudahBersih then return end
		b.Position = UDim2.new()
		if jeda and os.clock() - terakhir < jeda then
			notif("Tunggu sebentar", 1, "peringatan")
			return
		end
		terakhir = os.clock()
		notif(teks .. " dijalankan")
		panggil(aksi)
	end)
	return hiasi({}, b.Parent, b:FindFirstChildWhichIsA("TextLabel"))
end

-- Saklar on/off. Obj:Set(true/false) mengubah dari script
function E.Saklar(hal, teks, aksi, awal)
	local kunci = hal.Name .. "/" .. teks
	local nyala = ambil(kunci, awal == true) == true
	local b = baris(hal, teks)
	local rel = buat("Frame", {
		Size = UDim2.fromOffset(36, 20), Position = UDim2.new(1, -46, 0, 10),
		BackgroundColor3 = nyala and C.aksen or C.garis,
	}, b)
	rel:SetAttribute("Tetap", true)
	rel:SetAttribute("Ikut", true)
	sudut(rel, 10)
	local knop = buat("Frame", {
		Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(nyala and 19 or 3, 3), BackgroundColor3 = C.teks,
	}, rel)
	knop:SetAttribute("Tetap", true)
	knop:SetAttribute("Ikut", true)
	sudut(knop, 7)
	local function visual()
		tween(rel, {BackgroundColor3 = nyala and C.aksen or C.garis})
		tween(knop, {Position = UDim2.fromOffset(nyala and 19 or 3, 3)})
	end
	if nyala then
		task.spawn(panggil, aksi, true)
	elseif awal == true then
		task.spawn(panggil, aksi, false) -- bawaan aktif, tapi tersimpan nonaktif
	end
	saatTutup(function()
		if nyala then
			nyala = false
			panggil(aksi, false) -- matikan fitur yang masih aktif
		end
	end)
	b.Activated:Connect(function()
		if sudahBersih then return end
		b.Position = UDim2.new()
		nyala = not nyala
		simpan(kunci, nyala)
		visual()
		panggil(aksi, nyala)
		notif(teks .. (nyala and " aktif" or " nonaktif"))
	end)
	local obj = hiasi({}, b.Parent, b:FindFirstChildWhichIsA("TextLabel"), function()
		if nyala then
			nyala = false
			panggil(aksi, false)
		end
	end)
	function obj:Set(v)
		nyala = v == true
		simpan(kunci, nyala)
		visual()
		panggil(aksi, nyala)
	end
	function obj:Ambil() return nyala end
	return obj
end

-- Slider angka. langkah = kelipatan nilai (bawaan 1)
function E.Slider(hal, teks, min, maks, awal, aksi, satuan, langkah)
	satuan, langkah = satuan or "", langkah or 1
	local kunci = hal.Name .. "/" .. teks
	local function rapi(n)
		n = math.clamp(math.floor(n / langkah + 0.5) * langkah, min, maks)
		return math.floor(n * 1000 + 0.5) / 1000
	end
	local bawaan = rapi(awal)
	local nilai = rapi(tonumber(ambil(kunci, awal)) or awal)
	local b = baris(hal, "")
	local judul = label(b, "", UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 2), C.teks, 13)
	local jalur = buat("Frame", {
		Size = UDim2.new(1, -24, 0, 6), Position = UDim2.fromOffset(12, 28), BackgroundColor3 = C.garis,
	}, b)
	jalur:SetAttribute("Tetap", true)
	jalur:SetAttribute("Ikut", true)
	sudut(jalur, 3)
	local isi = buat("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.aksen}, jalur)
	isi:SetAttribute("Tetap", true)
	isi:SetAttribute("Ikut", true)
	sudut(isi, 3)
	local function tampil()
		judul.Text = teks .. ": " .. tostring(nilai) .. satuan
		isi.Size = UDim2.fromScale((nilai - min) / (maks - min), 1)
	end
	tampil()
	if nilai ~= bawaan then task.spawn(panggil, aksi, nilai) end

	local aktif
	local function dari(x)
		local r = math.clamp((x - jalur.AbsolutePosition.X) / jalur.AbsoluteSize.X, 0, 1)
		nilai = rapi(min + (maks - min) * r)
		tampil()
		panggil(aksi, nilai)
	end
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			aktif, hal.ScrollingEnabled = i, false
			dari(i.Position.X)
		end
	end)
	local k1 = UIS.InputChanged:Connect(function(i)
		if aktif and (i == aktif or i.UserInputType == Enum.UserInputType.MouseMovement) then
			dari(i.Position.X)
		end
	end)
	local k2 = UIS.InputEnded:Connect(function(i)
		if aktif and (i == aktif or i.UserInputType == Enum.UserInputType.MouseButton1) then
			aktif, hal.ScrollingEnabled = nil, true
			simpan(kunci, nilai)
		end
	end)
	saatTutup(function()
		k1:Disconnect()
		k2:Disconnect()
		if nilai ~= bawaan then panggil(aksi, bawaan) end
	end)
	local obj = hiasi({}, b.Parent)
	function obj:Set(v)
		nilai = rapi(v)
		tampil()
		simpan(kunci, nilai)
		panggil(aksi, nilai)
	end
	function obj:Ambil() return nilai end
	return obj
end

-- Kolom teks
function E.Kotak(hal, teks, aksi, awal, petunjuk)
	local kunci = hal.Name .. "/" .. teks
	local nilai = tostring(ambil(kunci, awal or ""))
	local b = baris(hal, teks)
	isiBaris(b, UDim2.new(0.4, 0, 1, 0))
	local tb = buat("TextBox", {
		Size = UDim2.new(0.55, -10, 0, 26), Position = UDim2.new(0.45, 0, 0, 7),
		BackgroundColor3 = C.latar, Text = nilai, PlaceholderText = petunjuk or "ketik...",
		PlaceholderColor3 = C.redup, TextColor3 = C.teks, TextSize = 12, Font = FONT_ISI,
		ClearTextOnFocus = false, ClipsDescendants = true, TextXAlignment = Enum.TextXAlignment.Left,
	}, b)
	sudut(tb, 6)
	buat("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, tb)
	tb.FocusLost:Connect(function()
		simpan(kunci, tb.Text)
		panggil(aksi, tb.Text)
	end)
	if nilai ~= "" then task.spawn(panggil, aksi, nilai) end
	local obj = hiasi({}, b.Parent, b:FindFirstChildWhichIsA("TextLabel"))
	function obj:Set(t)
		tb.Text = tostring(t)
		simpan(kunci, tb.Text)
	end
	function obj:Ambil() return tb.Text end
	-- fn(teks) dipanggil setiap kali isi kotak berubah
	function obj:SaatKetik(fn)
		tb:GetPropertyChangedSignal("Text"):Connect(function()
			panggil(fn, tb.Text)
		end)
	end
	return obj
end

-- Dropdown. awal berupa teks = pilihan tunggal, berupa tabel = pilihan ganda
-- Obj:Isi(daftarBaru) mengganti isi daftar (mis. daftar pemain)
function E.Dropdown(hal, teks, daftar, aksi, awal)
	local multi = type(awal) == "table"
	local kunci = hal.Name .. "/" .. teks
	local pilihan = ambil(kunci, awal)
	if multi then
		local set = {}
		if type(pilihan) == "table" then
			for _, v in ipairs(pilihan) do set[v] = true end
		end
		pilihan = set
	elseif type(pilihan) ~= "string" then
		pilihan = awal or daftar[1]
	end

	local b = baris(hal, teks)
	local wadah = b.Parent
	isiBaris(b, UDim2.new(0.45, 0, 1, 0))
	local nilaiLb = label(b, "", UDim2.new(0.55, -34, 1, 0), UDim2.new(0.45, 0, 0, 0), C.aksen, 12)
	nilaiLb.TextXAlignment = Enum.TextXAlignment.Right
	local panah = label(b, "▾", UDim2.fromOffset(14, 38), UDim2.new(1, -24, 0, 0), C.redup, 16)

	local function hasil()
		if not multi then return pilihan end
		local n = {}
		for _, d in ipairs(daftar) do
			if pilihan[d] then table.insert(n, d) end
		end
		return n
	end
	local daftarFrame = buat("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 46), BackgroundTransparency = 1, Visible = false,
		ScrollBarThickness = 3, ScrollBarImageColor3 = C.aksen, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, wadah)
	buat("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, daftarFrame)

	local tombolOpsi, terbuka, tinggiOpsi = {}, false, 0
	local function segarkan()
		nilaiLb.Text = multi and (#hasil() == 0 and "-" or table.concat(hasil(), ", ")) or tostring(pilihan)
		for nama, o in pairs(tombolOpsi) do
			local aktif = multi and pilihan[nama] or (not multi and pilihan == nama)
			o.BackgroundColor3 = aktif and C.aksen or C.kartu
			o.Text = (multi and (aktif and "✓  " or "     ") or "") .. nama
		end
	end
	local function atur(buka)
		terbuka = buka
		daftarFrame.Visible = buka
		panah.Text = buka and "▴" or "▾"
		tween(wadah, {Size = UDim2.new(1, -8, 0, buka and (43 + tinggiOpsi + 4) or 43)})
	end
	local function bangun()
		for _, o in pairs(tombolOpsi) do o:Destroy() end
		tombolOpsi = {}
		tinggiOpsi = math.min(#daftar, 5) * 32 + 6
		daftarFrame.Size = UDim2.new(1, 0, 0, tinggiOpsi)
		for idx, nama in ipairs(daftar) do
			local o = buat("TextButton", {
				Size = UDim2.new(1, -6, 0, 28), LayoutOrder = idx, Text = nama, TextSize = 13,
				TextColor3 = C.teks, Font = FONT_ISI, AutoButtonColor = false,
				BackgroundColor3 = C.kartu, TextXAlignment = Enum.TextXAlignment.Left,
			}, daftarFrame)
			sudut(o, 6)
			buat("UIPadding", {PaddingLeft = UDim.new(0, 10)}, o)
			tombolOpsi[nama] = o
			o.Activated:Connect(function()
				if multi then
					pilihan[nama] = not pilihan[nama] or nil
				else
					pilihan = nama
					atur(false)
				end
				simpan(kunci, hasil())
				segarkan()
				panggil(aksi, hasil())
			end)
		end
		segarkan()
		if terbuka then atur(true) end
	end
	b.Activated:Connect(function() atur(not terbuka) end)
	bangun()
	if simpanan[kunci] ~= nil then task.spawn(panggil, aksi, hasil()) end

	local obj = hiasi({}, wadah, b:FindFirstChildWhichIsA("TextLabel"))
	function obj:Isi(daftarBaru)
		daftar = daftarBaru
		if multi then
			for k in pairs(pilihan) do
				if not table.find(daftar, k) then pilihan[k] = nil end
			end
		elseif not table.find(daftar, pilihan) then
			pilihan = daftar[1] or ""
		end
		bangun()
	end
	function obj:Set(v)
		if multi then
			pilihan = {}
			for _, x in ipairs(v) do pilihan[x] = true end
		else
			pilihan = v
		end
		simpan(kunci, hasil())
		segarkan()
		panggil(aksi, hasil())
	end
	function obj:Ambil() return hasil() end
	return obj
end

-- Tombol pintas yang bisa diganti pemain (Backspace = kosongkan)
-- mode "tahan": panggil(aksi, true) saat ditekan dan panggil(aksi, false) saat dilepas
function E.Keybind(hal, teks, aksi, awal, mode)
	local kunci = hal.Name .. "/" .. teks
	local nama = ambil(kunci, awal and awal.Name or "None")
	local b = baris(hal, teks)
	isiBaris(b, UDim2.new(1, -100, 1, 0))
	local chip = label(b, nama, UDim2.fromOffset(72, 24), UDim2.new(1, -84, 0, 8), C.teks, 12, FONT_JUDUL)
	chip.BackgroundTransparency, chip.BackgroundColor3 = 0, C.latar
	chip.TextXAlignment, chip.TextScaled = Enum.TextXAlignment.Center, true
	buat("UITextSizeConstraint", {MaxTextSize = 12, MinTextSize = 7}, chip)
	sudut(chip, 6)
	local tahan = mode == "tahan"
	local dengar, ditekan = false, false
	b.Activated:Connect(function()
		dengar = true
		chip.Text = "..."
	end)
	local k1 = UIS.InputBegan:Connect(function(i, diproses)
		if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if dengar then
			dengar = false
			nama = (i.KeyCode == Enum.KeyCode.Backspace) and "None" or i.KeyCode.Name
			chip.Text = nama
			simpan(kunci, nama)
		elseif not diproses and nama ~= "None" and i.KeyCode.Name == nama then
			ditekan = true
			if tahan then panggil(aksi, true) else panggil(aksi) end
		end
	end)
	local k2 = UIS.InputEnded:Connect(function(i)
		if tahan and ditekan and i.KeyCode.Name == nama then
			ditekan = false
			panggil(aksi, false)
		end
	end)
	saatTutup(function()
		k1:Disconnect()
		k2:Disconnect()
		if tahan and ditekan then
			ditekan = false
			panggil(aksi, false)
		end
	end)
	local obj = hiasi({}, b.Parent, b:FindFirstChildWhichIsA("TextLabel"))
	function obj:Set(kc)
		nama = kc and kc.Name or "None"
		chip.Text = nama
		simpan(kunci, nama)
	end
	function obj:Ambil() return nama end
	return obj
end

-- Pemilih warna (hue, saturasi, kecerahan)
function E.Warna(hal, teks, aksi, awal)
	local kunci = hal.Name .. "/" .. teks
	local h, s, v = (awal or Color3.new(1, 1, 1)):ToHSV()
	local tersimpan = ambil(kunci, nil)
	if type(tersimpan) == "table" then
		h, s, v = tonumber(tersimpan[1]) or h, tonumber(tersimpan[2]) or s, tonumber(tersimpan[3]) or v
	end
	local b = baris(hal, teks)
	local wadah = b.Parent
	isiBaris(b, UDim2.new(1, -70, 1, 0))
	local swatch = buat("Frame", {
		Size = UDim2.fromOffset(40, 22), Position = UDim2.new(1, -52, 0, 9), BackgroundColor3 = Color3.fromHSV(h, s, v),
	}, b)
	swatch:SetAttribute("Tetap", true)
	swatch:SetAttribute("Ikut", true)
	sudut(swatch, 6)
	local panel = buat("Frame", {
		Size = UDim2.new(1, 0, 0, 96), Position = UDim2.fromOffset(0, 48), BackgroundTransparency = 1, Visible = false,
	}, wadah)
	local gS, gV
	local function perbarui()
		swatch.BackgroundColor3 = Color3.fromHSV(h, s, v)
		gS.Color = ColorSequence.new(Color3.fromHSV(h, 0, v), Color3.fromHSV(h, 1, v))
		gV.Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.fromHSV(h, s, 1))
	end
	local function bar(y, nilai, ubah)
		local f = buat("TextButton", {
			Size = UDim2.new(1, -6, 0, 18), Position = UDim2.fromOffset(0, y), Text = "",
			AutoButtonColor = false, BackgroundColor3 = Color3.new(1, 1, 1),
		}, panel)
		f:SetAttribute("Tetap", true)
		sudut(f, 9)
		local g = buat("UIGradient", {}, f)
		local gagang = buat("Frame", {
			Size = UDim2.fromOffset(6, 24), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(nilai, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1),
		}, f)
		gagang:SetAttribute("Tetap", true)
		sudut(gagang, 3)
		buat("UIStroke", {Color = Color3.new(0, 0, 0), Thickness = 1}, gagang)
		local aktif
		local function geser(x)
			local r = math.clamp((x - f.AbsolutePosition.X) / f.AbsoluteSize.X, 0, 1)
			gagang.Position = UDim2.new(r, 0, 0.5, 0)
			ubah(r)
		end
		f.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				aktif, hal.ScrollingEnabled = i, false
				geser(i.Position.X)
			end
		end)
		local k1 = UIS.InputChanged:Connect(function(i)
			if aktif and (i == aktif or i.UserInputType == Enum.UserInputType.MouseMovement) then geser(i.Position.X) end
		end)
		local k2 = UIS.InputEnded:Connect(function(i)
			if aktif and (i == aktif or i.UserInputType == Enum.UserInputType.MouseButton1) then
				aktif, hal.ScrollingEnabled = nil, true
				simpan(kunci, {h, s, v})
			end
		end)
		saatTutup(function()
			k1:Disconnect()
			k2:Disconnect()
		end)
		return g, gagang
	end
	local pelangi = {}
	for i = 0, 6 do
		table.insert(pelangi, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
	end
	local gH, gagH, gagS, gagV
	gH, gagH = bar(6, h, function(r) h = r; perbarui(); panggil(aksi, Color3.fromHSV(h, s, v)) end)
	gH.Color = ColorSequence.new(pelangi)
	gS, gagS = bar(38, s, function(r) s = r; perbarui(); panggil(aksi, Color3.fromHSV(h, s, v)) end)
	gV, gagV = bar(70, v, function(r) v = r; perbarui(); panggil(aksi, Color3.fromHSV(h, s, v)) end)
	perbarui()
	local terbuka = false
	b.Activated:Connect(function()
		terbuka = not terbuka
		panel.Visible = terbuka
		tween(wadah, {Size = UDim2.new(1, -8, 0, terbuka and 148 or 43)})
	end)
	if simpanan[kunci] ~= nil then task.spawn(panggil, aksi, Color3.fromHSV(h, s, v)) end
	local obj = hiasi({}, wadah, b:FindFirstChildWhichIsA("TextLabel"))
	function obj:Set(c)
		h, s, v = c:ToHSV()
		gagH.Position, gagS.Position, gagV.Position =
			UDim2.new(h, 0, 0.5, 0), UDim2.new(s, 0, 0.5, 0), UDim2.new(v, 0, 0.5, 0)
		perbarui()
		simpan(kunci, {h, s, v})
		panggil(aksi, c)
	end
	function obj:Ambil() return Color3.fromHSV(h, s, v) end
	return obj
end

-- Teks keterangan dan judul pemisah (diberi latar agar terbaca di atas tema apa pun)
function E.Label(hal, teks)
	urutan = urutan + 1
	local l = buat("TextLabel", {
		Size = UDim2.new(1, -8, 0, 26), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.latar, BackgroundTransparency = 0.35, Text = teks,
		TextColor3 = Color3.fromRGB(205, 210, 222), TextSize = 12, Font = FONT_ISI, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = urutan,
	}, hal)
	sudut(l, 8)
	buat("UIPadding", {
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
		PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
	}, l)
	local obj = hiasi({}, l, l)
	function obj:Set(t) l.Text = t end
	return obj
end

function E.Bagian(hal, teks)
	urutan = urutan + 1
	local f = buat("Frame", {Size = UDim2.new(1, -8, 0, 26), BackgroundTransparency = 1, LayoutOrder = urutan}, hal)
	buat("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = C.garis}, f)
	local t = label(f, string.upper(teks), UDim2.new(0, 0, 0, 20), UDim2.fromOffset(0, 3),
		Color3.fromRGB(150, 190, 255), 11, FONT_JUDUL)
	t.AutomaticSize, t.TextTruncate = Enum.AutomaticSize.X, Enum.TextTruncate.None
	t.BackgroundTransparency, t.BackgroundColor3 = 0.2, C.latar
	sudut(t, 6)
	buat("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, t)
	return hiasi({}, f, t)
end

-- Kartu detail: judul + daftar "nama  nilai". Obj:Set({{"Nama","Part"},{"Jarak","12"}}) atau teks biasa
function E.Detail(hal, judul, data)
	urutan = urutan + 1
	local f = buat("Frame", {
		Size = UDim2.new(1, -8, 0, 40), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.latar, BackgroundTransparency = 0.35, LayoutOrder = urutan,
	}, hal)
	sudut(f, 8)
	buat("UIStroke", {Color = C.garis}, f)
	buat("UIPadding", {
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
		PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
	}, f)
	buat("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, f)
	local jd = label(f, judul, UDim2.new(1, 0, 0, 16), UDim2.new(), Color3.fromRGB(150, 190, 255), 12, FONT_JUDUL)
	jd.LayoutOrder = 0
	local isi = buat("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
		RichText = true, TextWrapped = true, TextSize = 12, Font = FONT_ISI, TextColor3 = C.teks,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 1,
	}, f)
	local function esc(x)
		x = tostring(x)
		x = x:gsub("&", "&amp;")
		x = x:gsub("<", "&lt;")
		x = x:gsub(">", "&gt;")
		return x
	end
	local obj = hiasi({Frame = f}, f, jd)
	function obj:Set(d)
		if type(d) ~= "table" then
			isi.Text = esc(d)
			return
		end
		local pasang = {}
		if #d > 0 then
			for _, p in ipairs(d) do table.insert(pasang, {p[1], p[2]}) end
		else
			for k, val in pairs(d) do table.insert(pasang, {k, val}) end
			table.sort(pasang, function(a, c) return tostring(a[1]) < tostring(c[1]) end)
		end
		local baris2 = {}
		for _, p in ipairs(pasang) do
			table.insert(baris2, '<font color="#8C93A2">' .. esc(p[1]) .. '</font>  ' .. esc(p[2]))
		end
		isi.Text = table.concat(baris2, "\n")
	end
	obj:Set(data or "-")
	return obj
end

-- Inspektur raycast: aktifkan lalu arahkan kursor (HP: tengah layar) ke objek di dunia game.
-- Detail objek tampil di kartu; panggil(aksi, hasil) dipanggil tiap pembaruan (hasil = nil jika kosong).
function E.Raycast(hal, teks, aksi, jarakMaks)
	jarakMaks = jarakMaks or 500
	local detail = E.Detail(hal, teks, {{"Status", "Mati"}})
	local koneksi, hasilTerakhir
	local function bulat1(n) return math.floor(n * 10 + 0.5) / 10 end
	local function mulai()
		if koneksi then return end
		local waktu = 0
		koneksi = RunService.RenderStepped:Connect(function(dt)
			waktu = waktu + dt
			if waktu < 0.1 then return end
			waktu = 0
			local kamera = workspace.CurrentCamera
			local titik = UIS:GetMouseLocation()
			if UIS.TouchEnabled and not UIS.MouseEnabled then titik = kamera.ViewportSize / 2 end
			local sinar = kamera:ViewportPointToRay(titik.X, titik.Y)
			local param = RaycastParams.new()
			param.FilterType = Enum.RaycastFilterType.Exclude
			local karakter = Players.LocalPlayer.Character
			param.FilterDescendantsInstances = karakter and {karakter} or {}
			local r = workspace:Raycast(sinar.Origin, sinar.Direction * jarakMaks, param)
			hasilTerakhir = r
			if r then
				local p = r.Position
				detail:Set({
					{"Nama", r.Instance.Name}, {"Kelas", r.Instance.ClassName},
					{"Jarak", tostring(bulat1((p - sinar.Origin).Magnitude)) .. " stud"},
					{"Posisi", tostring(bulat1(p.X)) .. ", " .. tostring(bulat1(p.Y)) .. ", " .. tostring(bulat1(p.Z))},
					{"Material", r.Material.Name}, {"Jalur", r.Instance:GetFullName()},
				})
			else
				detail:Set({{"Status", "Tidak ada objek"}})
			end
			if aksi then
				local ok, err = pcall(aksi, r)
				if not ok then warn("Raycast:", err) end
			end
		end)
	end
	local function henti()
		if koneksi then
			koneksi:Disconnect()
			koneksi = nil
		end
		hasilTerakhir = nil
		detail:Set({{"Status", "Mati"}})
	end
	local sak = E.Saklar(hal, teks, function(on)
		if on then mulai() else henti() end
	end, false)
	urutan = urutan + 1
	detail.Frame.LayoutOrder = urutan -- kartu detail tampil di bawah saklar
	saatTutup(henti)
	local obj = {}
	function obj:Ambil() return hasilTerakhir end
	function obj:Set(v) sak:Set(v) end
	function obj:Tampil(ya)
		sak:Tampil(ya)
		detail:Tampil(ya)
	end
	function obj:Hapus()
		sak:Hapus()
		henti()
		detail:Hapus()
	end
	return obj
end

-- Kotak status: satu kartu berisi beberapa baris "nama ... nilai" (nilai rata kanan).
-- judul boleh nil. Obj:Set({{"Wins", 537}}) mengganti semua baris, Obj:Update("Wins", 538) mengubah satu baris
function E.Status(hal, judul, data)
	urutan = urutan + 1
	local f = buat("Frame", {
		Size = UDim2.new(1, -8, 0, 30), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.latar, BackgroundTransparency = 0.35, LayoutOrder = urutan,
	}, hal)
	sudut(f, 8)
	buat("UIStroke", {Color = C.garis}, f)
	buat("UIPadding", {
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
		PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
	}, f)
	buat("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, f)
	local jd
	if judul then
		jd = label(f, string.upper(judul), UDim2.new(1, 0, 0, 16), UDim2.new(), Color3.fromRGB(150, 190, 255), 11, FONT_JUDUL)
		jd.LayoutOrder = 0
	end
	local pasangan, deretan = {}, {}
	local function gambar()
		for i, p in ipairs(pasangan) do
			local r = deretan[i]
			if not r then
				local fr = buat("Frame", {Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = i}, f)
				local k = label(fr, "", UDim2.new(0.5, 0, 1, 0), UDim2.new(), C.redup, 12)
				local v = label(fr, "", UDim2.new(0.5, 0, 1, 0), UDim2.new(0.5, 0, 0, 0), C.teks, 12, FONT_JUDUL)
				v.TextXAlignment = Enum.TextXAlignment.Right
				r = {fr = fr, k = k, v = v}
				deretan[i] = r
			end
			r.k.Text, r.v.Text = tostring(p[1]), tostring(p[2])
		end
		for i = #pasangan + 1, #deretan do -- buang baris berlebih
			deretan[i].fr:Destroy()
			deretan[i] = nil
		end
	end
	local function ubahData(d)
		pasangan = {}
		if type(d) ~= "table" then return end
		if #d > 0 then
			for _, p in ipairs(d) do table.insert(pasangan, {p[1], p[2]}) end
		else
			for k, v in pairs(d) do table.insert(pasangan, {k, v}) end
			table.sort(pasangan, function(a, b) return tostring(a[1]) < tostring(b[1]) end)
		end
	end
	local obj = hiasi({}, f, jd)
	function obj:Set(d)
		ubahData(d)
		gambar()
	end
	function obj:Update(nama, nilai) -- ubah satu baris, atau tambah baris kalau belum ada
		for _, p in ipairs(pasangan) do
			if p[1] == nama then
				p[2] = nilai
				gambar()
				return
			end
		end
		table.insert(pasangan, {nama, nilai})
		gambar()
	end
	function obj:Ambil()
		local salin = {}
		for _, p in ipairs(pasangan) do salin[p[1]] = p[2] end
		return salin
	end
	obj:Set(data)
	return obj
end

-- Bar progres. Obj:Set(0..1, "teks baru")
function E.Progress(hal, teks, nilai)
	urutan = urutan + 1
	local f = buat("Frame", {
		Size = UDim2.new(1, -8, 0, 46), BackgroundColor3 = C.latar, BackgroundTransparency = 0.35, LayoutOrder = urutan,
	}, hal)
	sudut(f, 8)
	local jd = label(f, teks, UDim2.new(1, -70, 0, 18), UDim2.fromOffset(10, 5), C.teks, 12)
	local persen = label(f, "", UDim2.fromOffset(56, 18), UDim2.new(1, -66, 0, 5), C.aksen, 12, FONT_JUDUL)
	persen.TextXAlignment = Enum.TextXAlignment.Right
	local jalur = buat("Frame", {
		Size = UDim2.new(1, -20, 0, 8), Position = UDim2.fromOffset(10, 29), BackgroundColor3 = C.garis,
	}, f)
	jalur:SetAttribute("Tetap", true)
	jalur:SetAttribute("Ikut", true)
	sudut(jalur, 4)
	local isi = buat("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.aksen}, jalur)
	isi:SetAttribute("Tetap", true)
	isi:SetAttribute("Ikut", true)
	sudut(isi, 4)
	local v = 0
	local obj = hiasi({}, f, jd)
	function obj:Set(x, teksBaru)
		v = math.clamp(tonumber(x) or 0, 0, 1)
		tween(isi, {Size = UDim2.fromScale(v, 1)}, 0.15)
		persen.Text = tostring(math.floor(v * 100 + 0.5)) .. "%"
		if teksBaru then jd.Text = teksBaru end
	end
	function obj:Ambil() return v end
	obj:Set(nilai or 0)
	return obj
end

-- Tombol tahan: panggil(aksi, true) saat ditekan, panggil(aksi, false) saat dilepas
function E.TombolTahan(hal, teks, aksi)
	local b = baris(hal, teks)
	label(b, "TAHAN", UDim2.fromOffset(50, 38), UDim2.new(1, -60, 0, 0), C.redup, 10, FONT_JUDUL)
	local ditahan = false
	local function lepas()
		if ditahan then
			ditahan = false
			panggil(aksi, false)
		end
	end
	b.MouseButton1Down:Connect(function()
		if sudahBersih then return end
		ditahan = true
		panggil(aksi, true)
	end)
	b.MouseButton1Up:Connect(lepas)
	b.MouseLeave:Connect(lepas)
	saatTutup(lepas)
	return hiasi({}, b.Parent, b:FindFirstChildWhichIsA("TextLabel"))
end

-- Input angka: hanya menerima angka, dibatasi min..maks. panggil(aksi, angka)
function E.Angka(hal, teks, aksi, awal, min, maks)
	local ko
	ko = E.Kotak(hal, teks, function(t)
		local n = tonumber(t)
		if not n then
			if ko then ko:Set(tostring(awal or 0)) end
			return
		end
		local jepit = math.clamp(n, min or -math.huge, maks or math.huge)
		if jepit ~= n and ko then ko:Set(tostring(jepit)) end
		panggil(aksi, jepit)
	end, tostring(awal or 0), "angka")
	return ko
end

-- Grid: tombol/saklar berdampingan dalam beberapa kolom
function E.Grid(hal, kolom)
	kolom = math.clamp(math.floor(kolom or 2), 1, 4)
	urutan = urutan + 1
	local wadah = buat("Frame", {
		Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, LayoutOrder = urutan,
	}, hal)
	buat("UIGridLayout", {
		CellSize = UDim2.new(1 / kolom, -8 * (kolom - 1) / kolom, 0, 43),
		CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder,
	}, wadah)
	local ukuranTeks = kolom >= 3 and 11 or 12
	local function petak(teks)
		local b = baris(wadah, teks)
		local lb = isiBaris(b, UDim2.new(1, 0, 1, 0))
		lb.Position = UDim2.new()
		lb.TextXAlignment, lb.TextWrapped, lb.TextSize = Enum.TextXAlignment.Center, true, ukuranTeks
		buat("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, lb)
		return b, lb
	end
	local G = {}
	function G:Tombol(teks, aksi)
		local b = petak(teks)
		b.Activated:Connect(function()
			if sudahBersih then return end
			b.Position = UDim2.new()
			notif(teks .. " dijalankan")
			panggil(aksi)
		end)
		return hiasi({}, b.Parent, b:FindFirstChildWhichIsA("TextLabel"))
	end
	function G:Saklar(teks, aksi, awal)
		local kunci = hal.Name .. "/" .. teks
		local nyala = ambil(kunci, awal == true) == true
		local b, lb = petak(teks)
		lb.Size = UDim2.new(1, 0, 1, -8)
		local penanda = buat("Frame", {
			Size = UDim2.fromOffset(26, 4), Position = UDim2.new(0.5, -13, 1, -9),
			BackgroundColor3 = nyala and C.aksen or C.garis,
		}, b)
		penanda:SetAttribute("Tetap", true)
		penanda:SetAttribute("Ikut", true)
		sudut(penanda, 2)
		if nyala then
			task.spawn(panggil, aksi, true)
		elseif awal == true then
			task.spawn(panggil, aksi, false)
		end
		saatTutup(function()
			if nyala then
				nyala = false
				panggil(aksi, false)
			end
		end)
		b.Activated:Connect(function()
			if sudahBersih then return end
			b.Position = UDim2.new()
			nyala = not nyala
			simpan(kunci, nyala)
			tween(penanda, {BackgroundColor3 = nyala and C.aksen or C.garis})
			panggil(aksi, nyala)
			notif(teks .. (nyala and " aktif" or " nonaktif"))
		end)
		local obj = hiasi({}, b.Parent, lb, function()
			if nyala then
				nyala = false
				panggil(aksi, false)
			end
		end)
		function obj:Set(v)
			nyala = v == true
			simpan(kunci, nyala)
			tween(penanda, {BackgroundColor3 = nyala and C.aksen or C.garis})
			panggil(aksi, nyala)
		end
		function obj:Ambil() return nyala end
		return obj
	end
	return G
end

-- ===== DRAG HEADER =====
local geser, mulai, posAwal
header.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		geser, mulai, posAwal = i, i.Position, root.Position
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then
				geser = nil
				simpan("_sys/pos", {root.Position.X.Offset, root.Position.Y.Offset})
			end
		end)
	end
end)
local kDrag = UIS.InputChanged:Connect(function(i)
	if geser and (i == geser or (geser.UserInputType == Enum.UserInputType.MouseButton1
		and i.UserInputType == Enum.UserInputType.MouseMovement)) then
		local d = i.Position - mulai
		root.Position = UDim2.new(posAwal.X.Scale, posAwal.X.Offset + d.X, posAwal.Y.Scale, posAwal.Y.Offset + d.Y)
	end
end)
saatTutup(function() kDrag:Disconnect() end)

-- ===== MINIMIZE DAN CLOSE =====
local kecil = false
local pegang -- pegangan ukuran, dibuat di bawah
local function aturKecil(ya)
	kecil = ya
	btnMin.Text = kecil and "+" or "—"
	tween(root, {Size = UDim2.fromOffset(lebar, kecil and TH or tinggi)})
	task.defer(function() pegang.Visible = not kecil end)
end
btnMin.Activated:Connect(function() aturKecil(not kecil) end)
local function tutupPanel()
	if sudahBersih then return end
	bersihkan() -- reset semua fitur dulu, baru animasi tutup
	local t = TweenService:Create(skala, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0})
	t.Completed:Connect(function() gui:Destroy() end)
	t:Play()
end
btnTutup.Activated:Connect(tutupPanel)

-- ===== PEGANGAN UKURAN (pojok kanan bawah) =====
-- Lebar dan tinggi bebas. Teks baru ikut membesar kalau panel dilebarkan DAN ditinggikan.
pegang = buat("TextButton", {
	Text = "◢", Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -28, 1, -22),
	BackgroundTransparency = 1, TextColor3 = C.aksen, TextSize = 11, Font = FONT_JUDUL,
	TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Bottom,
	ZIndex = 10, AutoButtonColor = false,
}, muka)
buat("UIPadding", {PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 3)}, pegang)

local tarik, titikAwal, lebarAwal, tinggiAwal
pegang.InputBegan:Connect(function(i)
	if kecil then return end
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		local f = skala.Scale / skalaAsli
		tarik, titikAwal, lebarAwal, tinggiAwal = i, i.Position, lebar * f, tinggi * f
	end
end)
local r1 = UIS.InputChanged:Connect(function(i)
	if tarik and (i == tarik or (tarik.UserInputType == Enum.UserInputType.MouseButton1
		and i.UserInputType == Enum.UserInputType.MouseMovement)) then
		local d = (i.Position - titikAwal) / skalaAsli
		local w, h = lebarAwal + d.X, tinggiAwal + d.Y
		local f = math.clamp(math.min(w / L, math.max(h / T, 1)), 0.85, 1.4)
		ukuran = skalaAsli * f
		skala.Scale = ukuran
		lebar = math.clamp(w / f, LEBAR_MIN, LEBAR_MAKS)
		tinggi = math.clamp(h / f, TINGGI_MIN, TINGGI_MAKS)
		root.Size = UDim2.fromOffset(lebar, tinggi)
	end
end)
local r2 = UIS.InputEnded:Connect(function(i)
	if not (tarik and (i == tarik or i.UserInputType == Enum.UserInputType.MouseButton1)) then return end
	tarik = nil
	-- kalau tingginya sudah dekat dengan isi halaman yang tampil, pas-kan otomatis
	local daftarHal = {halSet}
	for _, t in ipairs(tabs) do table.insert(daftarHal, t.hal) end
	for _, hal in ipairs(daftarHal) do
		if hal.Visible then
			local isi = hal:FindFirstChildOfClass("UIListLayout").AbsoluteContentSize.Y / skala.Scale
			local pas = math.clamp(math.ceil(isi) + TH + atasHal + ruangBawah + ruangTab, TINGGI_MIN, TINGGI_MAKS)
			if math.abs(tinggi - pas) < 30 then
				tinggi = pas
				tween(root, {Size = UDim2.fromOffset(lebar, tinggi)})
			end
		end
	end
	simpan("_sys/ukuran", {w = lebar, h = tinggi, f = ukuran / skalaAsli})
end)
saatTutup(function()
	r1:Disconnect()
	r2:Disconnect()
end)

-- ===== TOMBOL MELAYANG (buka/sembunyikan; bisa digeser, menempel ke sisi layar) =====
local function posisiSisi(sisi, y)
	return sisi == "kiri" and UDim2.new(0, 8, 0, y) or UDim2.new(1, -52, 0, y)
end
local posAwalBulat = UDim2.new(1, -58, 0.4, 0)
local bulatSimpan = ambil("_sys/bulat", nil)
if type(bulatSimpan) == "table" and tonumber(bulatSimpan.y) then
	local v = workspace.CurrentCamera.ViewportSize
	posAwalBulat = posisiSisi(bulatSimpan.s, math.clamp(bulatSimpan.y, 0, math.max(0, v.Y - 80)))
end
local bulat = buat("TextButton", {
	Text = "≡", Size = UDim2.fromOffset(44, 44), Position = posAwalBulat,
	BackgroundColor3 = C.latar, TextColor3 = C.teks, TextSize = 24, Font = FONT_JUDUL, AutoButtonColor = false,
}, gui)
sudut(bulat, 13)
local cincin = buat("UIStroke", {Color = C.aksen, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, bulat)
TweenService:Create(cincin, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{Transparency = 0.7}):Play()

local seretB, mulaiB, posB, bergerak
bulat.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		seretB, mulaiB, bergerak = i, i.Position, false
		posB = bulat.AbsolutePosition - gui.AbsolutePosition
	end
end)
local b1 = UIS.InputChanged:Connect(function(i)
	if seretB and (i == seretB or (seretB.UserInputType == Enum.UserInputType.MouseButton1
		and i.UserInputType == Enum.UserInputType.MouseMovement)) then
		local d = i.Position - mulaiB
		if not bergerak and d.Magnitude < 6 then return end -- di bawah 6px dianggap ketukan
		bergerak = true
		local ukur = gui.AbsoluteSize
		bulat.Position = UDim2.fromOffset(
			math.clamp(posB.X + d.X, 0, ukur.X - 44), math.clamp(posB.Y + d.Y, 0, ukur.Y - 44))
	end
end)
local b2 = UIS.InputEnded:Connect(function(i)
	if not (seretB and (i == seretB or i.UserInputType == Enum.UserInputType.MouseButton1)) then return end
	seretB = nil
	if not bergerak then return end
	local ukur = gui.AbsoluteSize
	local sisi = (bulat.Position.X.Offset + 22) < ukur.X / 2 and "kiri" or "kanan"
	local y = math.clamp(bulat.Position.Y.Offset, 0, ukur.Y - 44)
	tween(bulat, {Position = posisiSisi(sisi, y)})
	simpan("_sys/bulat", {s = sisi, y = y})
end)
saatTutup(function()
	b1:Disconnect()
	b2:Disconnect()
end)
bulat.Activated:Connect(function()
	if bergerak then return end -- baru selesai digeser, bukan ketukan
	root.Visible = not root.Visible
	if root.Visible then
		skala.Scale = ukuran * 0.6
		TweenService:Create(skala, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Scale = ukuran}):Play()
	end
end)

-- ===== TEMA DAN TRANSPARANSI =====
local nilaiAsli = setmetatable({}, {__mode = "k"})
local adalahKartu = setmetatable({}, {__mode = "k"})
local pudar = 0
local function terapkanTampilan()
	latarGambar.ImageTransparency = pudar
	latarTema.GroupTransparency = math.max(pudar, D.holo and 0.4 or (D.kaca and 0.18 or 0))
	local adaLatar = latarGambar.Visible or latarTema.Visible
	for _, o in ipairs(root:GetDescendants()) do
		if o:IsA("GuiObject") and not o:GetAttribute("Tetap") then
			if nilaiAsli[o] == nil then
				nilaiAsli[o] = o.BackgroundTransparency
				adalahKartu[o] = o.BackgroundColor3 == C.kartu
			end
			local asli = nilaiAsli[o]
			if adaLatar and adalahKartu[o] then asli = math.max(asli, (D.kaca or D.holo) and 0.65 or (D.id == "hp" and 0.35 or 0)) end -- kartu tembus pandang di atas tema
			local k = (o.BackgroundColor3 == C.tepi) and math.min(1, pudar * 3) or pudar
			o.BackgroundTransparency = asli + (1 - asli) * k
		end
	end
end
local jadwal = false
local function jadwalTerapkan() -- elemen yang dibuat belakangan ikut menerima tema
	if jadwal then return end
	jadwal = true
	task.defer(function()
		jadwal = false
		terapkanTampilan()
	end)
end

local rgb = Color3.fromRGB
-- Tema bergaya wallpaper HP. Bentuk: {x, y, lebar, tinggi (0 = sama dengan lebar), warna, transparansi, sudut, putar}
local TEMA = {
	{nama = "Polos", font = Enum.Font.GothamMedium, lengkung = 1, kartu = Color3.fromRGB(34, 37, 45), berbingkai = false, aksen = rgb(76, 141, 255)},
	{nama = "Aurora", font = Enum.Font.Nunito, lengkung = 1.5, kartu = Color3.fromRGB(20, 48, 54), berbingkai = false, aksen = rgb(32, 190, 140), warna = {rgb(8, 20, 40), rgb(14, 72, 86), rgb(30, 24, 78)},
		bentuk = {
			{0.3, 0.3, 1.5, 0.11, rgb(52, 230, 165), 0.55, 0.5, -24},
			{0.62, 0.42, 1.5, 0.08, rgb(70, 200, 255), 0.6, 0.5, -24},
			{0.45, 0.54, 1.5, 0.06, rgb(160, 110, 255), 0.6, 0.5, -24},
			{0.14, 0.13, 0.015, 0, rgb(255, 255, 255), 0.2, 0.5, 0},
			{0.8, 0.18, 0.02, 0, rgb(255, 255, 255), 0.3, 0.5, 0},
			{0.55, 0.08, 0.012, 0, rgb(255, 255, 255), 0.3, 0.5, 0},
	}},
	{nama = "Senja", font = Enum.Font.Merriweather, lengkung = 1.3, kartu = Color3.fromRGB(66, 32, 62), berbingkai = false, aksen = rgb(244, 114, 66), warna = {rgb(58, 28, 98), rgb(190, 62, 112), rgb(250, 150, 70)},
		bentuk = {
			{0.5, 0.56, 0.52, 0, rgb(255, 214, 130), 0.05, 0.5, 0},
			{0.12, 1.12, 1.5, 0, rgb(96, 34, 86), 0, 0.5, 0},
			{0.82, 1.22, 1.7, 0, rgb(48, 18, 58), 0, 0.5, 0},
	}},
	{nama = "Lautan", font = Enum.Font.BuilderSans, lengkung = 1.7, kartu = Color3.fromRGB(16, 50, 82), berbingkai = false, aksen = rgb(30, 160, 220), warna = {rgb(10, 28, 64), rgb(16, 88, 150), rgb(22, 150, 180)},
		bentuk = {
			{0.5, 1, 1.9, 0.36, rgb(40, 170, 200), 0.35, 0.5, -7},
			{0.4, 1.02, 1.9, 0.28, rgb(20, 110, 170), 0.15, 0.5, 6},
			{0.6, 1.06, 1.9, 0.24, rgb(8, 50, 104), 0, 0.5, -4},
			{0.86, 0.11, 0.15, 0, rgb(220, 240, 255), 0.15, 0.5, 0},
	}},
	{nama = "Gunung", font = Enum.Font.TitilliumWeb, lengkung = 0.7, kartu = Color3.fromRGB(36, 48, 78), berbingkai = false, aksen = rgb(90, 140, 235), warna = {rgb(24, 36, 70), rgb(76, 104, 160), rgb(190, 150, 170)},
		bentuk = {
			{0.86, 0.12, 0.13, 0, rgb(255, 236, 210), 0.05, 0.5, 0},
			{0.18, 0.86, 0.78, 0, rgb(72, 88, 132), 0, 0.06, 45},
			{0.8, 0.92, 0.95, 0, rgb(46, 58, 98), 0, 0.06, 45},
			{0.42, 1.04, 0.9, 0, rgb(24, 32, 62), 0, 0.06, 45},
	}},
	{nama = "Sakura", font = Enum.Font.FredokaOne, lengkung = 1.8, kartu = Color3.fromRGB(92, 44, 76), berbingkai = true, aksen = rgb(232, 96, 150), warna = {rgb(74, 34, 70), rgb(160, 72, 118), rgb(236, 150, 170)},
		bentuk = {
			{0.86, 0.14, 0.55, 0, rgb(255, 190, 210), 0.65, 0.5, 0},
			{0.1, 0.34, 0.2, 0, rgb(255, 205, 220), 0.45, 0.5, 0},
			{0.74, 0.52, 0.11, 0.06, rgb(255, 215, 228), 0.15, 0.5, 35},
			{0.28, 0.68, 0.09, 0.05, rgb(255, 215, 228), 0.2, 0.5, -30},
			{0.62, 0.8, 0.13, 0.07, rgb(255, 215, 228), 0.25, 0.5, 60},
			{0.1, 0.95, 0.7, 0, rgb(255, 170, 196), 0.55, 0.5, 0},
	}},
	{nama = "Neon", font = Enum.Font.Jura, lengkung = 0.5, kartu = Color3.fromRGB(28, 16, 54), berbingkai = true, aksen = rgb(208, 70, 214), warna = {rgb(14, 8, 34), rgb(34, 12, 66), rgb(10, 30, 64)},
		bentuk = {
			{0.12, 0.3, 0.8, 0, rgb(236, 72, 153), 0.7, 0.5, 0},
			{0.9, 0.62, 0.95, 0, rgb(6, 182, 212), 0.72, 0.5, 0},
			{0.4, 0.92, 0.75, 0, rgb(139, 92, 246), 0.62, 0.5, 0},
	}},
	{nama = "Lava", font = Enum.Font.Oswald, lengkung = 0.35, kartu = Color3.fromRGB(58, 18, 16), berbingkai = true, aksen = rgb(232, 92, 36), warna = {rgb(26, 6, 10), rgb(100, 14, 16), rgb(190, 58, 14)},
		bentuk = {
			{0.22, 0.72, 0.34, 0.46, rgb(255, 140, 30), 0.5, 0.5, 20},
			{0.8, 0.46, 0.24, 0.32, rgb(255, 100, 20), 0.6, 0.5, -25},
			{0.62, 0.94, 0.6, 0.38, rgb(255, 184, 40), 0.4, 0.5, 8},
			{0.4, 0.2, 0.16, 0.2, rgb(230, 50, 30), 0.55, 0.5, 0},
	}},
	{nama = "Galaksi", font = Enum.Font.Sarpanch, lengkung = 1.2, kartu = Color3.fromRGB(38, 24, 70), berbingkai = false, aksen = rgb(139, 92, 246), warna = {rgb(6, 6, 24), rgb(34, 18, 74), rgb(96, 30, 100)},
		bentuk = {
			{0.7, 0.4, 0.34, 0, rgb(170, 110, 240), 0.1, 0.5, 0},
			{0.7, 0.4, 0.62, 0.035, rgb(240, 180, 255), 0.25, 0.5, -22},
			{0.16, 0.18, 0.015, 0, rgb(255, 255, 255), 0, 0.5, 0},
			{0.4, 0.1, 0.01, 0, rgb(255, 255, 255), 0.2, 0.5, 0},
			{0.86, 0.16, 0.018, 0, rgb(255, 255, 255), 0.1, 0.5, 0},
			{0.2, 0.56, 0.012, 0, rgb(255, 255, 255), 0.2, 0.5, 0},
			{0.34, 0.8, 0.018, 0, rgb(255, 255, 255), 0.15, 0.5, 0},
			{0.88, 0.74, 0.01, 0, rgb(255, 255, 255), 0.2, 0.5, 0},
			{0.55, 0.66, 0.008, 0, rgb(255, 255, 255), 0.2, 0.5, 0},
	}},
	{nama = "Hitam Putih", font = Enum.Font.Roboto, lengkung = 0.15, kartu = Color3.fromRGB(30, 30, 34), berbingkai = true, aksen = rgb(120, 122, 132), warna = {rgb(8, 8, 10), rgb(48, 48, 54), rgb(130, 130, 138)},
		bentuk = {
			{0.92, 0.2, 0.9, 0, rgb(255, 255, 255), 0.9, 0.5, 0},
			{0.08, 0.72, 1.1, 0, rgb(255, 255, 255), 0.92, 0.5, 0},
			{0.62, 0.9, 0.55, 0, rgb(0, 0, 0), 0.55, 0.5, 0},
	}},

}

-- Tema per gaya: {nama, aksen, warna atas, tengah, bawah, kartu, font, berbingkai, cahaya}
for _, v in ipairs({
	{"Grafit", "4f7cff", "17181c", "17181c", "121316", "23252b", Enum.Font.BuilderSans},
	{"Biru Malam", "3b82f6", "0f172a", "0f172a", "0b1120", "1e293b", Enum.Font.BuilderSans},
	{"Zamrud", "10a372", "0f1a17", "0f1a17", "0a1210", "192a24", Enum.Font.BuilderSans},
	{"Kaca Ungu", "8b6cf0", "3b2a6e", "6a3f8f", "1f2a5c", "7d6aae", Enum.Font.GothamMedium, false, true},
	{"Kaca Laut", "1f9fd0", "0e3a5c", "14707f", "102a50", "3f7f99", Enum.Font.GothamMedium, false, true},
	{"Kaca Persik", "e8735a", "7a3450", "b4605a", "46285a", "9c6a68", Enum.Font.GothamMedium, false, true},
	{"Cyber", "00b8d9", "05070f", "08101c", "05070f", "0b1624", Enum.Font.Michroma, true},
	{"Magma Neon", "ff3d6e", "0c0508", "170810", "0c0508", "1c0b14", Enum.Font.Michroma, true},
	{"Toxic", "3fbf1f", "050a04", "0a1408", "050a04", "0e1c0c", Enum.Font.Michroma, true},
	{"Slate", "6366f1", "111318", "111318", "111318", "1b1e27", Enum.Font.GothamMedium},
	{"Royal", "7c5cff", "120f1f", "120f1f", "120f1f", "1e1933", Enum.Font.GothamMedium},
	{"Crimson", "e0445a", "150e10", "150e10", "150e10", "241619", Enum.Font.GothamMedium},
	{"Holo Biru", "18a8d8", "062a40", "0a4664", "041c2e", "0e4a66", Enum.Font.Michroma, true},
	{"Holo Ungu", "9a6cf0", "1c0e40", "30186a", "120828", "38246e", Enum.Font.Michroma, true},
	{"Holo Oranye", "e8901c", "33200a", "523410", "241606", "5c3c14", Enum.Font.Michroma, true},
}) do
	local aksen = Color3.fromHex(v[2])
	table.insert(TEMA, {nama = v[1], aksen = aksen, kartu = Color3.fromHex(v[6]), font = v[7], berbingkai = v[8] == true,
		lengkung = v[8] and 0.4 or (v[9] and 1.5 or 1),
		warna = {Color3.fromHex(v[3]), Color3.fromHex(v[4]), Color3.fromHex(v[5])},
		bentuk = v[9] and { -- bola cahaya lembut di belakang kaca
			{0.9, 0.12, 0.8, 0, aksen, 0.6, 0.5, 0},
			{0.05, 0.55, 0.65, 0, Color3.new(1, 1, 1), 0.85, 0.5, 0},
			{0.75, 0.92, 0.9, 0, aksen, 0.7, 0.5, 0},
		} or nil})
end

-- Tema tambahan pakai gambar sendiri:
-- Library.new({temaTambahan = {{nama = "Fotoku", gambar = 123456, aksen = Color3.fromRGB(255, 120, 0)}}})
for _, t in ipairs(opsi.temaTambahan or {}) do
	table.insert(TEMA, {nama = t.nama or "Kustom", font = t.font or FONT_ISI, lengkung = t.lengkung or 1, kartu = t.kartu or C.kartu, aksen = t.aksen or C.aksen, gambar = tonumber(t.gambar), semuaDesain = true})
end

local function cariTema(nama)
	for i, t in ipairs(TEMA) do
		if t.nama:lower() == tostring(nama):lower() then return i end
	end
end
local function temaCocok(t) -- tema ini milik desain yang sedang dipakai?
	return t.semuaDesain or table.find(D.daftarTema, t.nama) ~= nil
end
local temaIdx = cariTema(ambil("_sys/tema", D.tema))
if not temaIdx or not temaCocok(TEMA[temaIdx]) then temaIdx = cariTema(D.tema) end
local gambarAktif = false
local penandaTema = {} -- bingkai pilihan di galeri tema

local gambarDariId -- diisi di bawah

-- Menggambar wallpaper satu tema ke dalam induk (dipakai layar utama dan pratinjau)
local function lukis(induk, tema)
	local function tetap(o)
		o:SetAttribute("Tetap", true)
		return o
	end
	if tema.warna then
		local dasar = tetap(buat("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1)}, induk))
		buat("UIGradient", {Rotation = 90, Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tema.warna[1]),
			ColorSequenceKeypoint.new(0.5, tema.warna[2]),
			ColorSequenceKeypoint.new(1, tema.warna[3]),
		})}, dasar)
	end
	for i, p in ipairs(tema.bentuk or {}) do
		local bulatan = p[4] == 0
		local f = tetap(buat("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(p[1], p[2]),
			Size = UDim2.fromScale(p[3], bulatan and p[3] or p[4]),
			SizeConstraint = bulatan and Enum.SizeConstraint.RelativeXX or Enum.SizeConstraint.RelativeXY,
			BackgroundColor3 = p[5], BackgroundTransparency = p[6], Rotation = p[8], ZIndex = 1 + i,
		}, induk))
		buat("UICorner", {CornerRadius = UDim.new(p[7], 0)}, f)
	end
	if tema.gambar then
		local img = tetap(buat("ImageLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.latar, ScaleType = Enum.ScaleType.Crop,
		}, induk))
		task.spawn(function()
			local alamat = gambarDariId(tema.gambar)
			if alamat then img.Image = alamat end
		end)
	end
end

-- Ganti warna aksen pada semua elemen yang sudah terlanjur dibuat
local function gantiWarna(kunci, baru)
	local lamaAksen = C[kunci]
	if lamaAksen == baru then return end
	C[kunci] = baru
	for _, o in ipairs(gui:GetDescendants()) do
		if not o:GetAttribute("Pratinjau") then
			if o:IsA("GuiObject") then
				if o.BackgroundColor3 == lamaAksen then o.BackgroundColor3 = baru end
				if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.TextColor3 == lamaAksen then o.TextColor3 = baru end
				if o:IsA("ScrollingFrame") and o.ScrollBarImageColor3 == lamaAksen then o.ScrollBarImageColor3 = baru end
			elseif o:IsA("UIStroke") and o.Color == lamaAksen then
				o.Color = baru
			end
		end
	end
	kilau.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.aksen),
		ColorSequenceKeypoint.new(0.5, C.garis),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 100, 255)),
	})
end

-- ===== GAYA TEMA: font, bentuk tombol, garis tepi =====
local keluargaTahoma -- diisi kalau tahoma.ttf tersedia (dipakai di tema Polos)
local beratAsli = setmetatable({}, {__mode = "k"})
local sudutAsli = setmetatable({}, {__mode = "k"})

local function gayakan(o)
	local tema = TEMA[temaIdx]
	if o:GetAttribute("Pratinjau") then return end
	if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
		pcall(function()
			beratAsli[o] = beratAsli[o] or o.FontFace.Weight
			local keluarga = (temaIdx == 1 and keluargaTahoma) or Font.fromEnum(tema.font).Family
			o.FontFace = Font.new(keluarga, beratAsli[o])
		end)
	elseif o:IsA("UICorner") then
		local induk = o.Parent
		if not induk or induk:GetAttribute("Pratinjau") or induk:GetAttribute("Layar") or induk:IsA("ImageLabel") then return end
		local ikut = induk:GetAttribute("Ikut")
		if induk:GetAttribute("Tetap") and not ikut then return end
		sudutAsli[o] = sudutAsli[o] or o.CornerRadius.Offset
		local r = sudutAsli[o]
		if r < 2 or r > 21 then return end -- bingkai HP dan layar tidak ikut berubah
		local k = ikut and math.min(tema.lengkung, 1) or tema.lengkung
		o.CornerRadius = UDim.new(0, math.floor(r * k + 0.5))
	elseif o:IsA("UIStroke") and o:GetAttribute("Baris") then
		o.Color = tema.berbingkai and C.aksen or Color3.new(1, 1, 1)
		o.Transparency = tema.berbingkai and 0.35 or 0.9
	end
end
-- elemen yang dibuat belakangan (notifikasi, dialog, isi dropdown) ikut bergaya
gui.DescendantAdded:Connect(function(o)
	task.defer(gayakan, o)
end)

local function terapkanLatar()
	local tema = TEMA[temaIdx]
	gantiWarna("aksen", tema.aksen)
	gantiWarna("kartu", tema.kartu)
	for _, o in ipairs(gui:GetDescendants()) do gayakan(o) end
	latarTema:ClearAllChildren()
	sudut(latarTema, D.sudut)
	lukis(latarTema, tema)
	latarGambar.Visible = gambarAktif
	latarTema.Visible = (not gambarAktif) and (tema.warna ~= nil or tema.gambar ~= nil)
	for i, p in pairs(penandaTema) do
		local dipilih = i == temaIdx and not gambarAktif
		p.garis.Color = dipilih and Color3.new(1, 1, 1) or C.garis
		p.garis.Thickness = dipilih and 2.5 or 1
		p.centang.Visible = dipilih
	end
	terapkanTampilan()
end

-- ID decal dan ID gambar berbeda: kalau decal, ambil tekstur aslinya
function gambarDariId(id)
	local alamat = ("rbxassetid://%.0f"):format(id)
	local ok, objek = pcall(function() return game:GetObjects(alamat) end)
	if ok and objek[1] and objek[1]:IsA("Decal") then alamat = objek[1].Texture end
	local berhasil = false
	pcall(function()
		game:GetService("ContentProvider"):PreloadAsync({alamat}, function(_, st)
			berhasil = st == Enum.AssetFetchStatus.Success
		end)
	end)
	return berhasil and alamat or nil
end

-- ===== HALAMAN PENGATURAN (tombol di header) =====
E.Bagian(halSet, "Desain")
local sedangPilih = false
E.Tombol(halSet, "Ganti desain (" .. D.nama .. ")", function()
	if opsi.desain then return notif("Desain dikunci lewat opsi script", 3, "peringatan") end
	if sedangPilih then return end
	sedangPilih = true
	local baru = layarPilih(gui, C, true)
	sedangPilih = false
	if not baru then return end
	simpanan["_sys/desain"], simpanan["_sys/tema"], simpanan["_sys/ukuran"] = baru.id, baru.tema, nil
	menunggu = false
	tulisConfig()
	notif("Desain " .. baru.nama .. " dipakai setelah execute ulang", 4, "sukses")
end)
E.Bagian(halSet, "Tampilan")
-- Galeri tema: tiap pilihan berupa HP mini dengan wallpaper-nya
local kotakGambar
local function pilihTema(i)
	temaIdx = i
	simpan("_sys/tema", TEMA[i].nama)
	gambarAktif = false
	if kotakGambar then kotakGambar:Set("") end -- gambar manual dilepas agar tema terlihat
	terapkanLatar()
end
do
	urutan = urutan + 1
	local galeri = buat("Frame", {
		Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, LayoutOrder = urutan,
	}, halSet)
	buat("UIGridLayout", {
		CellSize = UDim2.new(1 / 3, -6, 0, 126), CellPadding = UDim2.fromOffset(8, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, galeri)
	local function mini(induk, props, r)
		local f = buat("Frame", props, induk)
		f:SetAttribute("Tetap", true)
		f:SetAttribute("Pratinjau", true)
		if r then sudut(f, r) end
		return f
	end
	for i, tema in ipairs(TEMA) do
		if not temaCocok(tema) then continue end
		local sel = buat("TextButton", {Text = "", BackgroundTransparency = 1, LayoutOrder = i}, galeri)
		sel:SetAttribute("Tetap", true)
		local hp = buat("CanvasGroup", {
			Size = UDim2.new(1, -6, 1, -22), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = C.latar,
		}, sel)
		hp:SetAttribute("Tetap", true)
		hp:SetAttribute("Pratinjau", true)
		sudut(hp, 12)
		lukis(hp, tema)
		for _, o in ipairs(hp:GetDescendants()) do
			if o:IsA("GuiObject") then o:SetAttribute("Pratinjau", true) end
		end
		-- dynamic island, jam, widget, dan dock mini
		mini(hp, {Size = UDim2.fromOffset(22, 5), Position = UDim2.new(0.5, -11, 0, 4), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 30}, 3)
		local jamMini = label(hp, os.date("%H:%M"), UDim2.new(1, 0, 0, 18), UDim2.fromOffset(0, 14), C.teks, 15, FONT_JUDUL)
		jamMini.TextXAlignment, jamMini.ZIndex = Enum.TextXAlignment.Center, 30
		jamMini:SetAttribute("Tetap", true)
		jamMini:SetAttribute("Pratinjau", true)
		jamMini.Font = tema.font
		mini(hp, {Size = UDim2.new(1, -16, 0, 14), Position = UDim2.fromOffset(8, 40), BackgroundColor3 = tema.kartu, BackgroundTransparency = 0.15, ZIndex = 30}, math.floor(5 * tema.lengkung + 0.5))
		for k = 0, 3 do
			mini(hp, {Size = UDim2.fromOffset(9, 9), Position = UDim2.new(0.5, -23 + k * 12, 1, -15), BackgroundColor3 = k == 0 and tema.aksen or C.teks, ZIndex = 30}, math.floor(3 * tema.lengkung + 0.5))
		end
		-- bingkai terpisah: stroke di luar CanvasGroup agar tidak terpotong
		local bingkai = mini(sel, {Size = hp.Size, Position = hp.Position, BackgroundTransparency = 1, ZIndex = 2}, 12)
		local garis = buat("UIStroke", {Color = C.garis, Thickness = 1}, bingkai)
		garis:SetAttribute("Pratinjau", true)
		local centang = label(sel, "✓", UDim2.fromOffset(18, 18), UDim2.new(1, -23, 0, 7), Color3.new(0, 0, 0), 12, FONT_JUDUL)
		centang.BackgroundTransparency, centang.BackgroundColor3 = 0, Color3.new(1, 1, 1)
		centang.TextXAlignment, centang.ZIndex, centang.Visible = Enum.TextXAlignment.Center, 3, false
		centang:SetAttribute("Tetap", true)
		centang:SetAttribute("Pratinjau", true)
		sudut(centang, 9)
		local nm = label(sel, tema.nama, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 1, -16), C.teks, 11)
		nm.TextXAlignment = Enum.TextXAlignment.Center
		nm:SetAttribute("Tetap", true)
		penandaTema[i] = {garis = garis, centang = centang}
		sel.Activated:Connect(function()
			if sudahBersih then return end
			pilihTema(i)
			notif("Tema: " .. tema.nama)
		end)
	end
end
kotakGambar = E.Kotak(halSet, "ID gambar", function(teks)
	if teks:match("^%s*$") then
		gambarAktif = false
		terapkanLatar()
		return
	end
	local id = tonumber(teks:match("%d+"))
	if not id then return end
	task.spawn(function()
		local alamat = gambarDariId(id)
		if alamat then
			latarGambar.Image = alamat
			gambarAktif = true
			terapkanLatar()
		else
			notif("ID ini tidak bisa dimuat")
		end
	end)
end, "", "ID gambar tema")
local sliderTransp = E.Slider(halSet, "Transparansi", 0, 100, 0, function(v)
	pudar = v / 100
	terapkanTampilan()
end, "%")
E.Bagian(halSet, "Umum")
E.Saklar(halSet, "Notifikasi", function(on) notifAktif = on end, true)
E.Saklar(halSet, "Tombol melayang", function(on) bulat.Visible = on end, true)
E.Keybind(halSet, "Tombol sembunyikan", function()
	root.Visible = not root.Visible
end, opsi.kunciSembunyi or Enum.KeyCode.RightShift)
E.Tombol(halSet, "Reset posisi & ukuran", function()
	lebar, tinggi, ukuran = L, T, skalaAsli
	tween(skala, {Scale = ukuran})
	root.Position = UDim2.fromOffset(awalX, awalY)
	tween(root, {Size = UDim2.fromOffset(L, T)})
	bulat.Position = UDim2.new(1, -58, 0.4, 0)
	simpan("_sys/pos", {awalX, awalY})
	simpan("_sys/ukuran", {w = L, h = T, f = 1})
	simpan("_sys/bulat", nil)
end)
E.Tombol(halSet, "Hapus config tersimpan", function()
	simpanan, menunggu = {}, false
	tulisConfig()
	notif("Config dihapus. Buka ulang panel")
end)
E.Label(halSet, "Pengaturan tersimpan otomatis di workspace/" .. pathFile)

-- ===== FPS =====
if status then
	local frame, waktu = 0, os.clock()
	local k3 = RunService.RenderStepped:Connect(function()
		frame = frame + 1
		local lewat = os.clock() - waktu
		if lewat >= 1 then
			status.Text = ("FPS %d"):format(math.floor(frame / lewat + 0.5))
			frame, waktu = 0, os.clock()
		end
	end)
	saatTutup(function() k3:Disconnect() end)
end

tampilkan(false)
terapkanLatar()

-- Muncul membesar saat dibuka
skala.Scale = ukuran * 0.6
TweenService:Create(skala, TweenInfo.new(0.45, Enum.EasingStyle.Back), {Scale = ukuran}):Play()
if D.holo then -- muncul dari garis tipis lalu membuka ke bawah
	root.Size = UDim2.fromOffset(lebar, 4)
	tween(root, {Size = UDim2.fromOffset(lebar, tinggi)}, 0.6)
end

-- ===== FONT TAHOMA (opsional): taruh tahoma.ttf + tahomabd.ttf di folder workspace =====
local ambilAset = getcustomasset or getsynasset
local adaTahoma, keluarga = pcall(function()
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
if adaTahoma then
	keluargaTahoma = keluarga
	for _, o in ipairs(gui:GetDescendants()) do gayakan(o) end
end

-- ===== DIALOG KONFIRMASI =====
local dialogAktif
local function dialog(judul, teks, aksiYa, aksiTidak, teksYa, teksTidak)
	if dialogAktif then dialogAktif:Destroy() end
	local dim = buat("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45,
		Text = "", AutoButtonColor = false, ZIndex = 50,
	}, gui)
	dialogAktif = dim
	local kartu = buat("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(280, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.latar,
	}, dim)
	sudut(kartu, 12)
	buat("UIStroke", {Color = C.aksen, Thickness = 1.5}, kartu)
	buat("UIPadding", {
		PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
		PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14),
	}, kartu)
	buat("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, kartu)
	local jd = label(kartu, judul, UDim2.new(1, 0, 0, 20), UDim2.new(), C.teks, 16, FONT_JUDUL)
	jd.LayoutOrder = 1
	buat("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
		Text = teks, TextWrapped = true, TextSize = 13, Font = FONT_ISI, TextColor3 = Color3.fromRGB(205, 210, 222),
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2,
	}, kartu)
	local barisBtn = buat("Frame", {Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, LayoutOrder = 3}, kartu)
	buat("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8)}, barisBtn)
	local function tombolDialog(teksBtn, warna, urut, aksiBtn)
		local btn = buat("TextButton", {
			Text = teksBtn, Size = UDim2.new(0.5, -4, 1, 0), BackgroundColor3 = warna, TextColor3 = C.teks,
			TextSize = 13, Font = FONT_JUDUL, AutoButtonColor = false, LayoutOrder = urut,
		}, barisBtn)
		sudut(btn, 8)
		btn.Activated:Connect(function()
			dim:Destroy()
			if dialogAktif == dim then dialogAktif = nil end
			panggil(aksiBtn)
		end)
	end
	tombolDialog(teksTidak or "Batal", C.kartu, 1, aksiTidak)
	tombolDialog(teksYa or "Ya", C.aksen, 2, aksiYa)
end

-- ===== API =====
local Window = {}

function Window:Tab(nama)
	local hal, tabObj = buatTab(nama)
	local Tab = {}
	local function selesai(hasil)
		jadwalTerapkan()
		if type(hasil) == "table" then -- alias bahasa Inggris untuk objek elemen
			hasil.Get, hasil.Destroy, hasil.SetVisible = hasil.Ambil, hasil.Hapus, hasil.Tampil
			hasil.SetText, hasil.Refresh = hasil.Teks, hasil.Isi
		end
		return hasil
	end
	function Tab:Tombol(teks, aksi, jeda) return selesai(E.Tombol(hal, teks, aksi, jeda)) end
	function Tab:TombolTahan(teks, aksi) return selesai(E.TombolTahan(hal, teks, aksi)) end
	function Tab:Saklar(teks, aksi, awal) return selesai(E.Saklar(hal, teks, aksi, awal)) end
	function Tab:Slider(teks, min, maks, awal, aksi, satuan, langkah)
		return selesai(E.Slider(hal, teks, min, maks, awal, aksi, satuan, langkah))
	end
	function Tab:Kotak(teks, aksi, awal, petunjuk) return selesai(E.Kotak(hal, teks, aksi, awal, petunjuk)) end
	function Tab:Angka(teks, aksi, awal, min, maks) return selesai(E.Angka(hal, teks, aksi, awal, min, maks)) end
	function Tab:Dropdown(teks, daftar, aksi, awal) return selesai(E.Dropdown(hal, teks, daftar, aksi, awal)) end
	function Tab:Keybind(teks, aksi, awal, mode) return selesai(E.Keybind(hal, teks, aksi, awal, mode)) end
	function Tab:Warna(teks, aksi, awal) return selesai(E.Warna(hal, teks, aksi, awal)) end
	function Tab:Label(teks) return selesai(E.Label(hal, teks)) end
	function Tab:Bagian(teks) return selesai(E.Bagian(hal, teks)) end
	function Tab:Detail(judul, data) return selesai(E.Detail(hal, judul, data)) end
	function Tab:Status(judul, data) return selesai(E.Status(hal, judul, data)) end
	function Tab:Progress(teks, nilai) return selesai(E.Progress(hal, teks, nilai)) end
	function Tab:Raycast(teks, aksi, jarak) return selesai(E.Raycast(hal, teks, aksi, jarak)) end
	function Tab:Grid(kolom)
		local G = E.Grid(hal, kolom)
		jadwalTerapkan()
		local W = {}
		function W:Tombol(teks, aksi) return selesai(G:Tombol(teks, aksi)) end
		function W:Saklar(teks, aksi, awal) return selesai(G:Saklar(teks, aksi, awal)) end
		W.Button, W.Toggle = W.Tombol, W.Saklar
		return W
	end
	function Tab:Pilih()
		setelanTerbuka, aktifTab = false, tabObj
		tampilkan(true)
	end
	-- Alias bahasa Inggris
	Tab.Button, Tab.HoldButton, Tab.Toggle = Tab.Tombol, Tab.TombolTahan, Tab.Saklar
	Tab.Textbox, Tab.Number, Tab.ColorPicker = Tab.Kotak, Tab.Angka, Tab.Warna
	Tab.Section, Tab.Select, Tab.Stats = Tab.Bagian, Tab.Pilih, Tab.Status
	return Tab
end

function Window:Pilih(nama) -- pindah ke tab dengan nama tertentu
	for _, t in ipairs(tabs) do
		if t.nama == nama then
			setelanTerbuka, aktifTab = false, t
			tampilkan(true)
			return true
		end
	end
	return false
end
function Window:Pengaturan(ya) -- buka/tutup halaman pengaturan
	setelanTerbuka = ya ~= false
	tampilkan(true)
end
function Window:Minimize(ya) aturKecil(ya ~= false) end
function Window:Sembunyi(ya) root.Visible = ya == false end
function Window:Tampil(ya) root.Visible = ya ~= false end
function Window:Ukuran(l, t)
	lebar = math.clamp(l or lebar, LEBAR_MIN, LEBAR_MAKS)
	tinggi = math.clamp(t or tinggi, TINGGI_MIN, TINGGI_MAKS)
	tween(root, {Size = UDim2.fromOffset(lebar, kecil and TH or tinggi)})
	simpan("_sys/ukuran", {w = lebar, h = tinggi, f = ukuran / skalaAsli})
end
function Window:Tema(nama) -- nama tema: "Polos", "Aurora", "Senja", dst
	local i = cariTema(nama)
	if not i then return false end
	pilihTema(i)
	return true
end
function Window:Transparansi(persen) sliderTransp:Set(persen) end
function Window:Judul(judul, sub)
	judulLb.Text = judul
	if sub then subLb.Text = sub end
end
function Window:Notif(teks, detik, jenis) notif(teks, detik, jenis) end -- jenis: sukses / bahaya / peringatan
function Window:Dialog(judul, teks, aksiYa, aksiTidak, teksYa, teksTidak)
	dialog(judul, teks, aksiYa, aksiTidak, teksYa, teksTidak)
end
function Window:SaatTutup(fn) saatTutup(fn) end
function Window:Simpan(kunci, nilai) simpan("user/" .. kunci, nilai) end -- data bebas milikmu
function Window:Ambil(kunci, bawaan) return ambil("user/" .. kunci, bawaan) end
function Window:SimpanSekarang()
	menunggu = false
	tulisConfig()
end
function Window:HapusConfig()
	simpanan, menunggu = {}, false
	tulisConfig()
end
function Window:Tutup() tutupPanel() end

-- Alias bahasa Inggris
Window.Notify, Window.Select, Window.Settings, Window.Title = Window.Notif, Window.Pilih, Window.Pengaturan, Window.Judul
Window.Close, Window.Show, Window.Hide, Window.Theme = Window.Tutup, Window.Tampil, Window.Sembunyi, Window.Tema
Window.Save, Window.Load, Window.OnClose = Window.Simpan, Window.Ambil, Window.SaatTutup
Window.Transparency, Window.Size, Window.Minimize = Window.Transparansi, Window.Ukuran, Window.Minimize

return Window
end

return Library
