# Pengantar Malam: Rute Terlarang

**Pengantar Malam: Rute Terlarang** adalah game horor psikologis orang pertama (*first-person*) berlatar pedesaan Indonesia dengan estetika visual *PSX low-poly horror*. Pemain berperan sebagai kurir malam yang mengendarai sepeda motor melewati jalanan desa berkabut untuk mengantarkan paket, sebelum akhirnya terjebak dalam rangkaian teror supranatural di sepanjang rute terlarang.

## Tentang Game

Berlatar di sebuah kawasan pedesaan sunyi pada malam hari, pemain harus menyelesaikan shift pengantaran paket dari gudang menuju beberapa titik tujuan—mulai dari kawasan permukiman warga, pos ronda yang terbengkalai, hingga sebuah rumah tua di balik hutan berkabut. 

Seluruh atmosfer dirancang untuk membangun ketegangan secara bertahap melalui pencahayaan lampu jalan yang temaram, efek jalan aspal basah, kabut rendah, serta suara lingkungan malam yang imersif.

### Fitur Utama

* **Simulasi Berkendara Motor POV:** Kendali motor sudut pandang orang pertama lengkap dengan pergerakan stang, suspensi ringan, getaran mesin, lampu depan yang mengikuti arah belokan, serta efek perubahan jarak pandang (*FOV*) sesuai kecepatan.
* **Eksplorasi & Pengantaran Paket:** Sistem interaksi fisik untuk mengambil, memuat paket ke rak motor, hingga menyerahkannya ke alamat tujuan. Pemain juga dapat memeriksa petunjuk rute dan objek sekitar di sepanjang jalan.
* **Mekanik Bertahan Hidup dengan Ponsel:** Ponsel (*HP*) berfungsi sebagai alat navigasi cerita sekaligus pertahanan diri menggunakan fitur *flash* kamera untuk menahan kejaran entitas supranatural.
* **Atmosfer PSX Rural Horror:** Gaya visual retro 3D bergaya PlayStation klasik dengan tekstur permukaan kasar, *dithering*, langit malam berbintang, serta tata suara ambien pedesaan (suara jangkrik, dengung lampu neon, siaran radio samar, hingga deru mesin motor).
* **Sistem Progres & Checkpoint:** Penyimpanan progres otomatis (*autosave*) pada setiap tahapan misi yang berhasil diselesaikan.

## Cara Memainkan

### Menjalankan Game
1. Buka aplikasi **Pengantar Malam** (atau jalankan proyek melalui **Godot Engine 4.7** dengan renderer *GL Compatibility*).
2. Pada menu utama, pilih **MULAI SHIFT** untuk memulai permainan baru dari awal, atau **LANJUTKAN SHIFT** untuk melanjutkan dari titik *checkpoint* terakhir.

### Kontrol Permainan

| Tombol | Aksi |
| --- | --- |
| **W, A, S, D** | Berjalan kaki / Mengatur gas, rem, mundur, serta belokan stang saat naik motor |
| **Ctrl** | Berlari santai (saat berjalan kaki) |
| **Shift** | Berlari cepat / *Sprint* (saat berjalan kaki) |
| **Mouse** | Mengarahkan pandangan kamera & membantu kemudi motor |
| **E** | Berinteraksi, mengambil/menaruh paket, memeriksa objek, serta naik/turun motor |
| **F** | Menyalakan atau mematikan senter |
| **Tab** / **Klik Kanan** | Membuka atau menutup layar ponsel (*hanya saat berjalan kaki*) |
| **Klik Kiri** | Mengaktifkan *flash* kamera ponsel untuk menghalau ancaman (*memiliki jeda isi ulang*) |
| **R** | Memulihkan posisi motor ke titik aman terdekat jika tersangkut |
| **Esc** | Membuka atau menutup menu jeda |

## Alur Cerita (Babak Prolog)

1. **Gudang Logistik:** Mengambil tiga paket kiriman (dua paket cokelat untuk Bu Ratna dan satu paket merah untuk alamat di Rumah Tua), memuatnya ke motor, dan memulai perjalanan malam.
2. **Permukiman Warga (Rumah Bu Ratna):** Menyusuri jalan utama desa menuju kawasan perumahan untuk mengantarkan dua paket pertama.
3. **Pos Ronda Desa Sukamati:** Memeriksa pos penjagaan yang kosong di perbatasan desa dan menghadapi anomali pertama melalui kamera ponsel sebelum akses menuju hutan terbuka.
4. **Rumah Tua:** Melanjutkan perjalanan menembus hutan berkabut ketika kendaraan mulai bermasalah, lalu mengantarkan paket merah terakhir ke dalam rumah tua.
5. **Pelarian:** Bertahan hidup menggunakan *flash* kamera ponsel, membuka jalan keluar, dan melarikan diri menuju jalan raya utama.

## Struktur Folder Proyek

| Lokasi Folder | Fungsi & Isi |
| --- | --- |
| `scenes/main/` | Scene utama permainan, mencakup tampilan Menu Utama (*Main Menu*) dan pengelola transisi layar. |
| `scenes/levels/` | Scene dunia permainan (*Prolog World*) yang memuat peta desa, jalan raya, hutan, dan area misi. |
| `scenes/entities/` | Aset entitas interaktif dalam game, seperti karakter pemain, sepeda motor, paket, pintu, dan entitas hantu. |
| `scenes/ui/` | Antarmuka pengguna (*UI*), meliputi tampilan layar ponsel (*HP*), menu jeda (*pause*), dan layar akhir (*ending*). |
| `scripts/autoload/` | Sistem inti global yang berjalan sepanjang permainan (manajemen alur misi, penyimpanan *save/load*, audio, dan status aplikasi). |
| `scripts/missions/` & `resources/missions/` | Konfigurasi tahapan misi, daftar manifest paket, rute tujuan, serta syarat penyelesaian tiap babak. |
| `scripts/player/` | Logika pergerakan karakter, fisika berkendara motor, serta animasi sudut pandang orang pertama (*POV*). |
| `scripts/systems/` | Pembangun lingkungan dunia, interaksi objek, kendaraan, pencahayaan, dan pengatur adegan (*cutscene*). |
| `shaders/` | Efek visual khusus (*shader*) untuk langit malam, permukaan retro PSX, dan efek *dithering*. |
| `assets/` | Penyimpanan aset multimedia produksi, meliputi tekstur permukaan dunia, efek suara (*SFX*), dan audio ambien. |
| `docs/` | Dokumentasi desain level, audit lingkungan, dan catatan validasi produksi. |
| `tools/` & `tests/` | Utilitas pengujian otomatis, profil performa, serta skrip *build* rilis Windows. |

## Lisensi & Kredit Aset

* Dibangun menggunakan **Godot Engine 4.7** (lihat `GODOT_COPYRIGHT.txt` untuk informasi lisensi engine dan dependensi pihak ketiga).
* Rincian penggunaan tekstur, efek suara, dan audio ambien tercatat pada berkas [ASSET_CREDITS.md](ASSET_CREDITS.md).
