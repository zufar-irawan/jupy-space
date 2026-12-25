# jupy-space

Bar vertikal Quickshell di sisi kiri desktop, full height. Workspace ada di
pojok atas; baterai & sound (diputar 90°), Wi-Fi, tanggal, lalu jam ada di
pojok bawah (jam paling bawah). Ada juga selector wallpaper yang muncul dari
bawah layar saat menekan `SUPER + W`. Tiap komponen punya file sendiri supaya
gampang diedit atau ditambah.

## Jalankan

```bash
qs -c jupy-space
# atau dari folder ini:
qs -p .
```

Quickshell otomatis reload kalau file di folder ini diubah.

## Struktur

```
shell.qml                 # root, memuat components/Bar.qml
components/
├── Bar.qml               # panel kiri + posisi komponen (atas/bawah)
├── Theme.qml             # warna (dari ColorPalette), ukuran, font, jumlah workspace
├── ColorPalette.qml      # hasil generate matugen dari wallpaper (jangan edit manual)
├── Card.qml              # kotak/kartu dasar untuk semua komponen
├── Workspaces.qml        # workspace Hyprland (pojok atas)
├── Clock.qml             # jam (HH:mm)
├── Date.qml              # tanggal (hari + tanggal)
├── Battery.qml           # baterai (UPower)
├── Sound.qml             # volume output (PipeWire)
├── Wifi.qml              # nama Wi-Fi yang terhubung (NetworkManager)
└── WallpaperSelector.qml # bottom sheet pemilih wallpaper (SUPER + W)
templates/
└── ColorPalette.qml      # template warna untuk matugen
```

## Tema dinamis (matugen)

Warna bar mengikuti wallpaper melalui [matugen](https://github.com/InioX/matugen)
(Material You). Matugen hanya jalan sekali saat ganti wallpaper (~0,1 dtk),
tanpa daemon, jadi praktis tidak memakai resource.

- `~/.config/matugen/config.toml` mengarahkan template
  `templates/ColorPalette.qml` ke `components/ColorPalette.qml`.
- `components/Theme.qml` memetakan warna hasil generate ke peran bar
  (`text`, `accent`, `blue`, `green`, dst.).
- Autostart (`~/.config/hypr/config/autostarts.lua`) menjalankan matugen
  setelah `awww img`.
- Saat ganti wallpaper dari selector, matugen langsung menimpa
  `components/ColorPalette.qml` — tidak ada cache palet per-wallpaper; hanya
  palet aktif yang tersimpan.

Kalau ganti wallpaper manual, jalankan ulang matugen:

```bash
matugen image --prefer saturation --mode dark "/path/ke/wallpaper.jpg"
```

Kalau `matugen` tidak ada di PATH, pakai `~/.local/bin/matugen`; untuk
memasang lewat paket resmi Arch: `sudo pacman -S matugen`.

## Kustomisasi

- **Ukuran / font / jumlah workspace** → `components/Theme.qml`.
  `workspaceCount` mengatur banyak tombol workspace (default 5).
- **Warna** → otomatis dari wallpaper. Ubah pemetaan warna di
  `components/Theme.qml`, atau ubah template/rumus warna lalu generate
  ulang di `templates/ColorPalette.qml`.
- **Pindah komponen atas/bawah atau urutannya** → edit `Item` di
  `components/Bar.qml`. Grup bawah ada di `Column` yang di-anchor ke
  `parent.bottom` dengan urutan baterai, sound, Wi-Fi, tanggal, jam;
  workspace di-anchor ke `parent.top`. Baterai & sound diputar `-90°`
  di dalam slot `26×56` (ikon di bawah, teks di atas, sejajar).
- **Ubah tampilan satu komponen** → edit file komponennya sendiri
  (`Clock.qml`, `Battery.qml`, dst.). Semua komponen memakai `Card` dan
  `Theme` yang sama.
- **Workspace**: klik nomor untuk pindah workspace. Mendukung Hyprland
  mode Lua (`hl.dsp.focus`) maupun config biasa (`workspace N`).
- **Sound**: klik kiri untuk mute/unmute, scroll untuk ubah volume 2%; teks
  volume muncul ke atas dari ikon saat di-hover.
- **Baterai**: ikon memakai warna aksen yang sama dengan jam; teks persentase
  muncul ke atas dari ikon saat di-hover dan berubah merah saat ≤10% / kuning
  saat ≤20% (tidak saat charging). Hover juga menampilkan popup mengambang
  berisi perkiraan waktu menuju 10% (fallback ke waktu menuju habis bila
  perhitungan tidak masuk akal).
- **Wi-Fi**: ikon memakai warna aksen yang sama dengan jam; teks SSID yang
  terhubung (atau `Offline` / `Off`) muncul saat di-hover sebagai jendela
  mengambang di samping ikon dengan latar tema dan border rounded.
- **Jam**: format dua baris — dua angka jam di atas, dua angka menit di bawah.
- **Tanggal**: memakai locale `id_ID`; ganti di `Date.qml` kalau mau format lain.
- **Wallpaper**: tekan `SUPER + W` untuk membuka bottom sheet berisi thumbnail
  dari `~/Pictures/Wallpapers` (format jpg/jpeg/png/webp/gif/bmp/avif), tetap
  muncul meskipun hanya ada satu wallpaper. Gunakan panah kiri/kanan untuk
  memilih lalu `Enter`/`Space` untuk menerapkan, atau klik langsung thumbnail
  (`awww img` + `matugen`). Tutup dengan klik di luar panel atau `Esc`. Bisa
  juga lewat IPC: `qs -c jupy-space ipc call wallpaper toggle`. Keybind ada di
  `~/.config/hypr/config/keybindings.lua`.

## Catatan sistem

- Autostart ada di `~/.config/hypr/config/autostarts.lua`:
  `hl.exec_cmd("qs -c jupy-space")`. Waybar lama sudah tidak dijalankan.
- Config Waybar lama masih tersimpan di `~/.config/waybar` kalau mau kembali.
