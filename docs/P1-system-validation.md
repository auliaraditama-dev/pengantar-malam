# P1 — Validasi sistem dan automated testing

## Cakupan validasi

- `MissionCatalog.validate_catalog()` memeriksa ID dan urutan stage, ID misi, tujuan, manifest dan slot paket, referensi paket, aturan pembukaan stage, serta kecocokan paket dengan stage gudang dan serah-terima. `MissionManager._ready()` menjalankan validasi terhadap resource katalog yang di-preload; prolog menolak dimulai jika katalog tidak valid.
- Operasi inventaris memvalidasi seluruh catatan paket sebelum mengubah state. Paket tidak dikenal, salah tujuan/slot, duplikat, dan paket yang sudah diserahkan ditolak. Pengambilan dan serah-terima hanya berjalan pada stage yang aktif.
- Stage hanya dapat berpindah satu langkah. Penyelesaian di luar urutan, stage yang tidak tersedia, dan pemanggilan penyelesaian berulang ditolak tanpa mengubah state atau mengirim sinyal completion kedua.
- Integrasi Rumah Tua memeriksa cutscene motor mogok dan turun motor, pembukaan paket merah, pengambilan paket, serah-terima stage 6, aktivasi stage 7, pengejaran dan pembukaan rute keluar, pemulihan state stage 6, serta penyelesaian dan pemicu ending satu kali di zona jalan raya.
- Smoke test memuat resource proyek, menginstansiasi `PrologWorld.tscn`, memeriksa autoload, resource katalog, referensi pemain/motor/trigger/zona misi, dan inisialisasi stage pertama.
- Smoke test P2.2/P2.3 menjaga hierarchy dan interaksi utama menu, lalu memeriksa visual dan transisi state GhostStalker serta steering langsung di area tanpa rintangan.
- Snapshot lingkungan P2.4 memastikan body tanpa collision tidak dibuat untuk geometri dekoratif dan seluruh collider yang tersisa memiliki shape.

## Menjalankan

Jalankan dari root repository dengan Godot Console 4.7.2:

```powershell
$env:APPDATA = "$PWD\.godot\godot_appdata"
.\tools\check_godot_project.ps1 -GodotExecutable "D:\Program Files\Godot\Godot_v4.7.2-stable_mono_win64_console.exe"
```

Skrip melakukan pemeriksaan versi, import/editor parse scan, kemudian menjalankan `tests/P1TestRunner.tscn`. Argumen `-GodotExecutable` dapat berupa path executable atau nama perintah yang tersedia di `PATH`.

Untuk hanya menjalankan runner:

```powershell
$env:APPDATA = "$PWD\.godot\godot_appdata"
godot --headless --path . --scene res://tests/P1TestRunner.tscn --quit-after 3600
```

Runner dibuat dengan GDScript bawaan Godot; tidak ada plugin atau framework eksternal yang perlu dipasang. Hasil mesin ditandai `PASS`, `FAIL`, dan `P1_SUMMARY`.

## Catatan hasil dan batas

- Dua warning `Transisi misi ditolak` memang diharapkan: test sengaja mencoba loncat ke stage 2 saat progres 0 dan mencoba stage 8 setelah stage 7. Runner harus melaporkan hasil test tetap lulus dan tidak ada kegagalan.
- Editor import pada lingkungan ini mengeluarkan notice `Safe save failed`. Import tetap selesai dengan exit code 0 dan tidak ada kegagalan parsing/script; penyebab filesystem spesifiknya belum dapat dipastikan. Skrip memisahkan pesan ini dari error project, sementara pesan error lain tetap menggagalkan pemeriksaan.
- Smoke test menggunakan scene dan state produksi, tetapi tidak menggantikan playthrough manual, uji fisika motor, evaluasi navigasi hantu melalui level berhalang, atau pemeriksaan visual cutscene/ending. Kebijakan tertangkap tetap mengulang seluruh prolog dan save/load permanen belum tersedia. Runner juga membandingkan snapshot lingkungan serta struktur menu dengan baseline sebelum refactor.

## Berkas terkait

- `scripts/missions/MissionCatalog.gd` — validasi katalog tunggal.
- `scripts/autoload/MissionManager.gd` — validasi transaksi paket dan transisi.
- `tests/MissionManagerTests.gd` — test state mesin misi dan inventaris.
- `tests/P1TestRunner.gd` dan `tests/P1TestRunner.tscn` — runner headless, pemuatan resource, smoke test scene, dan integrasi stage 6–7.
- `scripts/systems/GhostChaseNavigator.gd` dan `GhostVisualFactory.gd` — steering lokal dan construction visual procedural hantu.
- `tools/check_godot_project.ps1` — prosedur import, parse scan, dan test yang dapat diulang.
- `tools/profile_neighborhood.gd` dan `.tscn` — probe terpisah untuk profil build headless dan inventaris node lingkungan.
- `docs/P1-regression-checklist.md` — status pemeriksaan regresi.
