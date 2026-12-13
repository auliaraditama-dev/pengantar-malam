# P0 — Progres misi Rumah Tua

## Perilaku yang ditetapkan

- Stage 6 mencakup cutscene motor mogok, pengambilan paket merah, masuk ke rumah, dan serah-terima paket. Stage ini selesai hanya jika paket `paket_3` berhasil diserahkan.
- Stage 7 dimulai setelah serah-terima. Pemain harus mendobrak pintu dapur dan mencapai zona jalan raya; hanya zona tersebut yang menyelesaikan stage dan memulai ending.
- Saat scene dipulihkan pada progres stage 6 atau lebih, state pelarian dipasang kembali: rute paket tetap tertutup, gerbang terbuka, pintu depan tertutup dan terkunci, pintu dapur hilang, dan pengejaran aktif.
- Jika tertangkap, `GhostStalker` tetap mengulang seluruh prolog. Checkpoint tidak menyimpan progres permanen dan save/load belum tersedia.

## Validasi dan transaksi

`MissionCatalog.validate_catalog()` memeriksa urutan stage, ID unik, tujuan, manifest paket, slot motor, jumlah dan referensi paket, tujuan serah-terima, serta pembukaan stage. `MissionManager.complete_stage()` mengembalikan `bool`; `can_complete_stage()` memvalidasi transisi sebelum perubahan inventaris. Data paket baru dihapus dari tangan dan rute hanya maju setelah validasi berhasil.

## Berkas yang berubah

- `scripts/missions/MissionCatalog.gd`, `scripts/missions/MissionDefinition.gd`, dan `resources/missions/PrologMissionCatalog.tres`: validasi katalog, data handover, koreksi stage 2, dan definisi stage 7.
- `scripts/autoload/MissionManager.gd`: progres stage tervalidasi, transaksi serah-terima, daftar tujuan dari katalog, dan pemulihan rute setelah pengantaran.
- `scripts/player/MotorController.gd`: paket Rumah Tua hanya dapat diambil pada stage 6 yang aktif (progres selesai 5).
- `scripts/systems/CutsceneMotorMogok.gd` dan `scripts/systems/PrologWorldController.gd`: cutscene membuka area pengantaran, bukan menyelesaikan stage; koneksi sinyal serta pemulihan scene diselaraskan.
- `scripts/systems/GreyboxLevelBuilder.gd` dan `scripts/systems/GreyboxOldHouseBuilder.gd`: referensi pintu disimpan agar state pelarian dapat dipulihkan.
- `scripts/systems/GreyboxLevel.gd`: setelah paket diletakkan, pintu utama menutup dan collider-nya aktif kembali; interaksi pintu memberi respons terkunci. State yang sama dipulihkan pada checkpoint pelarian. Penyelesaian stage 7 tetap di zona jalan raya.
- `README.md`: alur stage, kebijakan tertangkap, dan batas save/load diperbarui.

## Pemeriksaan

- Godot 4.7.2 headless memuat `PrologWorld.tscn` selama 120 frame tanpa error script atau runtime.
- Pemeriksaan progres sementara memvalidasi katalog, penolakan paket salah dan transisi di luar urutan tanpa konsumsi inventaris, keberhasilan serah-terima stage 6, aktifnya stage 7, dan penyelesaian stage 7.
- Pemeriksaan integrasi sementara memuat kembali state stage 6, memverifikasi pengejaran dan zona aman, lalu memanggil callback zona jalan raya dan memastikan stage 7 serta ending aktif.
- Skrip pemeriksaan sementara dihapus setelah selesai. Belum dilakukan playthrough manual penuh dari gudang; perilaku berkendara dan fisika motor tidak diklaim telah diverifikasi oleh pemeriksaan ini.
