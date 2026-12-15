-- Panel 3D profesional (PC + HP): tab, tombol, saklar, drag, minimize, close
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Library = {}

function Library.new(opsi)
opsi = opsi or {}
local JUDUL, SUBJUDUL = opsi.judul or "Control Panel", opsi.subjudul or "versi 2.0"
local NAMA = "Panel3D"
-- Gotham: tajam di ukuran kecil dan cocok untuk panel modern
-- Alternatif: BuilderSansBold + BuilderSansMedium, atau Nunito (lebih bulat)
local FONT_JUDUL = Enum.Font.GothamBold
local FONT_ISI = Enum.Font.GothamMedium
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
		TextTruncate = Enum.TextTruncate.AtEnd,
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

-- ===== SIMPAN OTOMATIS (file JSON di folder workspace executor) =====
local HttpService = game:GetService("HttpService")
local namaFile = (opsi.config or JUDUL):gsub("[^%w_%-]", "_")
if opsi.perGame then namaFile = namaFile .. "_" .. game.PlaceId end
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
	task.delay(1, function() -- ditunda 1 detik agar slider tidak menulis file terus-menerus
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

-- Posisi dan ukuran terakhir
local ukSimpan = ambil("_sys/ukuran", nil)
if type(ukSimpan) == "table" then
	lebar = math.clamp(tonumber(ukSimpan.w) or L, 200, 520)
	tinggi = math.clamp(tonumber(ukSimpan.h) or T, 240, 640)
end
local posPanel = UDim2.fromOffset(30, 30)
local posSimpan = ambil("_sys/pos", nil)
if type(posSimpan) == "table" then
	local v = workspace.CurrentCamera.ViewportSize
	posPanel = UDim2.fromOffset(
		math.clamp(tonumber(posSimpan[1]) or 30, 0, math.max(0, v.X - 80)),
		math.clamp(tonumber(posSimpan[2]) or 30, 0, math.max(0, v.Y - 80)))
end

local root = buat("Frame", {
	Size = UDim2.fromOffset(lebar, tinggi), Position = posPanel,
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
		Name = nama, Size = UDim2.new(1, -20, 1, -138), Position = UDim2.fromOffset(12, 50),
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
	local kunci = hal.Name .. "/" .. teks
	local nyala = ambil(kunci, awal == true) == true
	if nyala then
		rel.BackgroundColor3 = C.aksen
		knop.Position = UDim2.fromOffset(19, 3)
		task.spawn(aksi, true)
	elseif awal == true then
		task.spawn(aksi, false) -- bawaan aktif, tapi tersimpan nonaktif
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
		simpan(kunci, nyala)
		tween(rel, {BackgroundColor3 = nyala and C.aksen or C.garis})
		tween(knop, {Position = UDim2.fromOffset(nyala and 19 or 3, 3)})
		aksi(nyala)
		notif(teks .. (nyala and " aktif" or " nonaktif"))
	end)
end

local status = label(badan, "RightShift: sembunyikan panel", UDim2.new(1, -24, 0, 24),
	UDim2.new(0, 12, 1, -84), C.redup, 11)
status.Size = UDim2.new(1, -24, 0, 20)
status.Position = UDim2.new(0, 12, 1, -82)
status.BackgroundTransparency, status.BackgroundColor3 = 0.35, C.latar
status.TextColor3 = Color3.fromRGB(205, 210, 222)
sudut(status, 6)
buat("UIPadding", {PaddingLeft = UDim.new(0, 8)}, status)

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
			if i.UserInputState == Enum.UserInputState.End then
				geser = nil
				simpan("_sys/pos", {root.Position.X.Offset, root.Position.Y.Offset})
			end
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
	simpan("_sys/pos", {30, 30})
	simpan("_sys/ukuran", {w = L, h = T, f = 1})
end)
tambahTombol(setelan, "Hapus config tersimpan", function()
	simpanan, menunggu = {}, false
	tulisConfig()
	notif("Config dihapus. Buka ulang panel")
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
local skalaAsli = skala.Scale
local ukuran = skalaAsli * ((type(ukSimpan) == "table" and math.clamp(tonumber(ukSimpan.f) or 1, 0.85, 1.4)) or 1)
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
	BackgroundColor3 = C.latar, TextColor3 = C.teks, TextSize = 24,
	Font = FONT_JUDUL, AutoButtonColor = false,
}, gui)
sudut(bulat, 22)
local cincin = buat("UIStroke", {
	Color = C.aksen, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, bulat)
TweenService:Create(cincin, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{Transparency = 0.7}):Play()
-- Geser tombol ke mana saja; saat dilepas menempel ke sisi layar terdekat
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
			math.clamp(posB.X + d.X, 0, ukur.X - 44),
			math.clamp(posB.Y + d.Y, 0, ukur.Y - 44))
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

-- ===== SLIDER =====
local function tambahSlider(hal, teks, min, maks, awal, aksi, satuan)
	satuan = satuan or ""
	local kunci = hal.Name .. "/" .. teks
	local nilaiAwal = math.clamp(tonumber(ambil(kunci, awal)) or awal, min, maks)
	local b = baris(hal, "")
	b.Parent.Size = UDim2.new(1, -8, 0, 43)
	local judul = label(b, teks .. ": " .. nilaiAwal .. satuan, UDim2.new(1, -24, 0, 22),
		UDim2.fromOffset(12, 2), C.teks, 13)
	local jalur = buat("Frame", {
		Size = UDim2.new(1, -24, 0, 6), Position = UDim2.fromOffset(12, 28),
		BackgroundColor3 = C.garis,
	}, b)
	sudut(jalur, 3)
	jalur:SetAttribute("Tetap", true)
	local isiJalur = buat("Frame", {
		Size = UDim2.fromScale((nilaiAwal - min) / (maks - min), 1), BackgroundColor3 = C.aksen,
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
	local terakhir = nilaiAwal
	if nilaiAwal ~= awal then task.spawn(aksi, nilaiAwal) end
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
			simpan(kunci, terakhir)
			aksi(terakhir)
		end
	end)
	saatTutup(function()
		a:Disconnect()
		z:Disconnect()
		if terakhir ~= awal then aksi(awal) end -- kembali ke nilai awal
	end)
end

-- ===== ELEMEN TAMBAHAN =====
local E = {}

local function isiBaris(b, lebarLabel)
	local lb = b:FindFirstChildWhichIsA("TextLabel")
	lb.Size = lebarLabel
	return lb
end

function E.Label(hal, teks)
	urutan += 1
	local l = buat("TextLabel", {
		Size = UDim2.new(1, -8, 0, 26), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.latar, BackgroundTransparency = 0.35,
		Text = teks, TextColor3 = Color3.fromRGB(205, 210, 222), TextSize = 12,
		Font = FONT_ISI, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
		TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = urutan,
	}, hal)
	sudut(l, 8)
	buat("UIPadding", {
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
		PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
	}, l)
	return {Set = function(_, t) l.Text = t end}
end

function E.Bagian(hal, teks)
	urutan += 1
	local f = buat("Frame", {
		Size = UDim2.new(1, -8, 0, 26), BackgroundTransparency = 1, LayoutOrder = urutan,
	}, hal)
	buat("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = C.garis}, f)
	local t = label(f, string.upper(teks), UDim2.new(0, 0, 0, 20), UDim2.fromOffset(0, 3),
		Color3.fromRGB(150, 190, 255), 11, FONT_JUDUL)
	t.AutomaticSize = Enum.AutomaticSize.X
	t.TextTruncate = Enum.TextTruncate.None
	t.BackgroundTransparency, t.BackgroundColor3 = 0.2, C.latar
	sudut(t, 6)
	buat("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, t)
end

function E.Grid(hal, kolom)
	kolom = math.clamp(math.floor(kolom or 2), 1, 4)
	urutan += 1
	local wadah = buat("Frame", {
		Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, LayoutOrder = urutan,
	}, hal)
	buat("UIGridLayout", {
		CellSize = UDim2.new(1 / kolom, -8 * (kolom - 1) / kolom, 0, 43),
		CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder,
	}, wadah)
	local ukuranTeks = kolom >= 3 and 11 or 12

	-- satu petak = baris biasa yang teksnya dipusatkan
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
			aksi()
		end)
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
		sudut(penanda, 2)
		if nyala then
			task.spawn(aksi, true)
		elseif awal == true then
			task.spawn(aksi, false)
		end
		saatTutup(function()
			if nyala then
				nyala = false
				aksi(false)
			end
		end)
		b.Activated:Connect(function()
			if sudahBersih then return end
			b.Position = UDim2.new()
			nyala = not nyala
			simpan(kunci, nyala)
			tween(penanda, {BackgroundColor3 = nyala and C.aksen or C.garis})
			aksi(nyala)
			notif(teks .. (nyala and " aktif" or " nonaktif"))
		end)
	end
	return G
end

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
		aksi(tb.Text)
	end)
	if nilai ~= "" then task.spawn(aksi, nilai) end
	return {Set = function(_, t) tb.Text = tostring(t) end}
end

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
	elseif type(pilihan) ~= "string" or not table.find(daftar, pilihan) then
		pilihan = awal or daftar[1]
	end

	local b = baris(hal, teks)
	local wadah = b.Parent
	isiBaris(b, UDim2.new(0.45, 0, 1, 0))
	local nilaiLb = label(b, "", UDim2.new(0.55, -34, 1, 0), UDim2.new(0.45, 0, 0, 0), C.aksen, 12)
	nilaiLb.TextXAlignment = Enum.TextXAlignment.Right
	nilaiLb.TextTruncate = Enum.TextTruncate.AtEnd
	local panah = label(b, "▾", UDim2.fromOffset(14, 38), UDim2.new(1, -24, 0, 0), C.redup, 16)

	local function hasil()
		if not multi then return pilihan end
		local n = {}
		for _, d in ipairs(daftar) do
			if pilihan[d] then table.insert(n, d) end
		end
		return n
	end

	local tinggiOpsi = math.min(#daftar, 5) * 32 + 6
	local daftarFrame = buat("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, tinggiOpsi), Position = UDim2.fromOffset(0, 46),
		BackgroundTransparency = 1, Visible = false, ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.aksen, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, wadah)
	buat("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, daftarFrame)

	local tombolOpsi, terbuka = {}, false
	local function segarkan()
		nilaiLb.Text = multi and (#hasil() == 0 and "-" or table.concat(hasil(), ", ")) or pilihan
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
			aksi(hasil())
		end)
	end
	b.Activated:Connect(function() atur(not terbuka) end)
	segarkan()
	if simpanan[kunci] ~= nil then task.spawn(aksi, hasil()) end
end

function E.Keybind(hal, teks, aksi, awal)
	local kunci = hal.Name .. "/" .. teks
	local nama = ambil(kunci, awal and awal.Name or "None")
	local b = baris(hal, teks)
	isiBaris(b, UDim2.new(1, -100, 1, 0))
	local chip = label(b, nama, UDim2.fromOffset(72, 24), UDim2.new(1, -84, 0, 8), C.teks, 12, FONT_JUDUL)
	chip.BackgroundTransparency, chip.BackgroundColor3 = 0, C.latar
	chip.TextXAlignment, chip.TextScaled = Enum.TextXAlignment.Center, true
	buat("UITextSizeConstraint", {MaxTextSize = 12, MinTextSize = 7}, chip)
	sudut(chip, 6)

	local dengar = false
	b.Activated:Connect(function()
		dengar = true
		chip.Text = "..."
	end)
	local kon = UIS.InputBegan:Connect(function(i, diproses)
		if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if dengar then
			dengar = false
			nama = (i.KeyCode == Enum.KeyCode.Backspace) and "None" or i.KeyCode.Name
			chip.Text = nama
			simpan(kunci, nama)
		elseif not diproses and nama ~= "None" and i.KeyCode.Name == nama then
			aksi()
		end
	end)
	saatTutup(function() kon:Disconnect() end)
end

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
		Size = UDim2.fromOffset(40, 22), Position = UDim2.new(1, -52, 0, 9),
		BackgroundColor3 = Color3.fromHSV(h, s, v),
	}, b)
	swatch:SetAttribute("Tetap", true)
	sudut(swatch, 6)
	local panel = buat("Frame", {
		Size = UDim2.new(1, 0, 0, 96), Position = UDim2.fromOffset(0, 48),
		BackgroundTransparency = 1, Visible = false,
	}, wadah)

	local gS, gV
	local function perbarui()
		swatch.BackgroundColor3 = Color3.fromHSV(h, s, v)
		gS.Color = ColorSequence.new(Color3.fromHSV(h, 0, v), Color3.fromHSV(h, 1, v))
		gV.Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.fromHSV(h, s, 1))
	end
	local function selesai() simpan(kunci, {h, s, v}) end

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
			if aktif and (i == aktif or i.UserInputType == Enum.UserInputType.MouseMovement) then
				geser(i.Position.X)
			end
		end)
		local k2 = UIS.InputEnded:Connect(function(i)
			if aktif and (i == aktif or i.UserInputType == Enum.UserInputType.MouseButton1) then
				aktif, hal.ScrollingEnabled = nil, true
				selesai()
			end
		end)
		saatTutup(function()
			k1:Disconnect()
			k2:Disconnect()
		end)
		return g
	end

	local pelangi = {}
	for i = 0, 6 do
		table.insert(pelangi, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
	end
	bar(6, h, function(r) h = r; perbarui(); aksi(Color3.fromHSV(h, s, v)) end).Color = ColorSequence.new(pelangi)
	gS = bar(38, s, function(r) s = r; perbarui(); aksi(Color3.fromHSV(h, s, v)) end)
	gV = bar(70, v, function(r) v = r; perbarui(); aksi(Color3.fromHSV(h, s, v)) end)
	perbarui()

	local terbuka = false
	b.Activated:Connect(function()
		terbuka = not terbuka
		panel.Visible = terbuka
		tween(wadah, {Size = UDim2.new(1, -8, 0, terbuka and 148 or 43)})
	end)
	if simpanan[kunci] ~= nil then task.spawn(aksi, Color3.fromHSV(h, s, v)) end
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
	simpan("_sys/tema", {t = "g", n = nomor})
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
		simpan("_sys/tema", {t = "h"})
		return
	end
	local id = tonumber(kotak.Text:match("%d+"))
	if id and pasangGambar(id) then simpan("_sys/tema", {t = "i", id = id}) end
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

local skalaDasar = skalaAsli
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
	simpan("_sys/ukuran", {w = lebar, h = tinggi, f = ukuran / skalaDasar})
end)
btnMin.Activated:Connect(function()
	task.defer(function() pegang.Visible = not kecil end) -- tunggu status minimize berubah
end)
saatTutup(function()
	r1:Disconnect()
	r2:Disconnect()
end)

-- Pulihkan tema terakhir
local temaSimpan = ambil("_sys/tema", nil)
pasangGradasi()
if type(temaSimpan) == "table" then
	if temaSimpan.t == "g" and TEMA[temaSimpan.n] then
		nomor = temaSimpan.n
		pasangGradasi(TEMA[nomor])
	elseif temaSimpan.t == "i" and tonumber(temaSimpan.id) then
		kotak.Text = tostring(temaSimpan.id)
		task.spawn(pasangGambar, tonumber(temaSimpan.id))
	end
end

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

-- Elemen yang dibuat setelah panel jadi ikut menerima tema dan transparansi
local jadwal = false
local function jadwalTerapkan()
	if jadwal then return end
	jadwal = true
	task.defer(function()
		jadwal = false
		terapkanTampilan()
	end)
end

function Window:Tab(nama)
	jumlahTab += 1
	local hal, pilih = buatTab(nama, jumlahTab)
	if jumlahTab == 1 then pilih() end
	local Tab = {}
	local function selesai(hasil)
		jadwalTerapkan()
		return hasil
	end
	function Tab:Tombol(teks, aksi) return selesai(tambahTombol(hal, teks, aksi)) end
	function Tab:Saklar(teks, aksi, awal) return selesai(tambahSaklar(hal, teks, aksi, awal)) end
	function Tab:Slider(teks, min, maks, awal, aksi, satuan)
		return selesai(tambahSlider(hal, teks, min, maks, awal, aksi, satuan))
	end
	function Tab:Grid(kolom)
		local G = E.Grid(hal, kolom)
		jadwalTerapkan()
		local W = {}
		function W:Tombol(teks, aksi)
			G:Tombol(teks, aksi)
			jadwalTerapkan()
		end
		function W:Saklar(teks, aksi, awal)
			G:Saklar(teks, aksi, awal)
			jadwalTerapkan()
		end
		return W
	end
	function Tab:Label(teks) return selesai(E.Label(hal, teks)) end
	function Tab:Bagian(teks) return selesai(E.Bagian(hal, teks)) end
	function Tab:Kotak(teks, aksi, awal, petunjuk) return selesai(E.Kotak(hal, teks, aksi, awal, petunjuk)) end
	function Tab:Dropdown(teks, daftar, aksi, awal) return selesai(E.Dropdown(hal, teks, daftar, aksi, awal)) end
	function Tab:Keybind(teks, aksi, awal) return selesai(E.Keybind(hal, teks, aksi, awal)) end
	function Tab:Warna(teks, aksi, awal) return selesai(E.Warna(hal, teks, aksi, awal)) end
	return Tab
end

-- Simpan data bebas milikmu ke config yang sama
function Window:Simpan(kunci, nilai) simpan("user/" .. kunci, nilai) end
function Window:Ambil(kunci, bawaan) return ambil("user/" .. kunci, bawaan) end

function Window:Notif(teks)
	notif(teks)
end

function Window:SaatTutup(fn)
	saatTutup(fn)
end

return Window
end

return Library
