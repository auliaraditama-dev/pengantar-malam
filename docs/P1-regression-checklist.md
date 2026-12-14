# Checklist regresi — P1

Status mencerminkan hasil pemeriksaan pada 13 Desember 2026. PASS berarti diuji otomatis oleh runner P1; NOT TESTED berarti membutuhkan pemeriksaan manual atau belum dilakukan. Jangan mengubah status manual menjadi PASS sebelum memainkannya di Godot.

## Otomatis

- [PASS] Import dan parse scan project dengan Godot 4.7.2 berjalan tanpa error script/resource.
- [PASS] Autoload `GameManager`, `MissionManager`, dan `AudioManager` tersedia.
- [PASS] Katalog misi dimuat dan konfigurasi valid; konfigurasi cacat ditolak.
- [PASS] `PrologWorld.tscn` dapat dimuat dan diinstansiasi; node pemain, motor, trigger motor mogok, dan zona Rumah Tua terhubung.
- [PASS] Stage 1–7 aktif dan selesai berurutan; loncatan stage, stage tidak ditemukan, serta completion berulang ditolak.
- [PASS] Paket salah tujuan, ID tidak dikenal, sudah diserahkan, serta inventaris duplikat ditolak tanpa perubahan state.
- [PASS] Pengambilan paket sebelum stage aktif dan serah-terima ketika stage belum aktif atau sudah selesai ditolak tanpa perubahan state.
- [PASS] Serah-terima Bu Ratna dan paket merah hanya berjalan sekali; serah-terima paket merah mengaktifkan stage 7.
- [PASS] Cutscene mogok tidak menyelesaikan stage 6; turun motor membuka pengambilan paket tanpa menyelesaikan stage.
- [PASS] Integrasi stage 6–7 menyalakan pengejaran, membuka jalan setelah tiga dobrakan, menyelesaikan stage 7 di zona jalan, lalu memicu ending tepat satu kali.
- [PASS] Pemulihan scene saat stage 6 mengembalikan state pengejaran dan zona aman tanpa menyelesaikan stage 7.
- [PASS] Refactor P2.1 mempertahankan jumlah node/mesh/collision/lampu/partikel/label/audio dan jalur roadside interaction.
- [PASS] Refactor P2.2 mempertahankan hierarki serta jumlah node menu, dan menguji buka/tutup panel kontrol, Escape, serta koneksi aksi mulai dan keluar.
- [PASS] Smoke test AI P2.3 menjaga jumlah/detail visual hantu, memeriksa aktivasi pengejaran, arah ke target bebas rintangan, stun/pelepasan stun, dan penghentian pengejaran.
- [PASS] Refactor P2.4 menghilangkan wrapper physics tanpa collision, mempertahankan semua 247 collision shape, mesh, dimensi/posisi marka, lampu, partikel, dan interaksi roadside.
- [PASS] Sweep P2.5 pada commit P2.2–P2.4 menjalankan import, parse, smoke test, seluruh runner P1, dan integrasi gameplay stage 1–7 dengan 0 kegagalan.

## Pemeriksaan manual — wajib sebelum menyatakan playthrough lolos

- [NOT TESTED] Tampilan menu pada resolusi berbeda dan transisi permainan nyata dari tombol mulai sampai prolog.
- [NOT TESTED] Awal prolog: urutan scan paket gudang, jumpscare, gembok, dan objective.
- [NOT TESTED] Rumah Bu Ratna: pintu berputar dan menutup dengan benar, NPC terlihat, serta sequence serah-terima paket berjalan melalui input pemain.
- [NOT TESTED] Akses Bu Ratna: pemain dan motor dapat melintasi bukaan pagar dan driveway tanpa tersangkut atau menabrak dekorasi gang.
- [NOT TESTED] Setback rumah Bu Ratna: rumah utama berada 4,5 m lebih belakang dari posisi sebelumnya, dua kontrakan tetangga tetap di tempat, papan Gang Haji Somad tetap di mulut gang, dan driveway menyambung ke teras baru.
- [NOT TESTED] Kontrakan Gang Haji Somad: dekorasi baru tidak menutupi pintu/jendela, tidak menghalangi ruang gang, dan pencahayaan rumah bervariasi dengan benar.
- [NOT TESTED] Pos Ronda: panggung dapat dinaiki, radio/meja/balok atap tidak menambah collider dekoratif, papan desa dan papan peringatan masih dapat diperiksa.
- [NOT TESTED] Rumah kosong Desa Sukamati: pintu inspeksi tetap dapat dijangkau, talang dan rumput dekoratif tidak menghalangi jalur, dan tidak ada clipping pada dinding/atap.
- [NOT TESTED] GhostAtap: siluet terbaca dari sudut kamera gameplay, tetap visible dan dormant sebelum sequence HP, serta sorot belakang tidak menyilaukan.
- [NOT TESTED] Infrastruktur desa: kabel listrik tersambung pada bentangan normal dan tetap kosong di zona misi; kabut tidak menutup pandangan atau menurunkan frame rate secara tidak wajar.
- [NOT TESTED] Dialog, subtitle, telepon, dan kamera HP selama alur misi.
- [NOT TESTED] Inventaris paket melalui input pemain dan tampilan visual paket di motor.
- [NOT TESTED] Kendali, collision, fisika, rem, belok, naik/turun motor dalam gameplay.
- [NOT TESTED] Cutscene mogok secara visual/audio dan interaksi pemain setelah cooldown turun motor.
- [NOT TESTED] Navigasi AI hantu ketika mengejar melalui lorong, sudut, pintu, serta transisi halaman belakang.
- [NOT TESTED] Perilaku tertangkap dan pemulihan full prolog dalam sesi permainan nyata.
- [NOT TESTED] Pintu/gerbang Rumah Tua, pengambilan paket merah, dan serah-terima melalui raycast/interaksi normal.
- [NOT TESTED] Setelah paket merah diletakkan, pintu utama menutup, collider memblokir jalan keluar, dan status terkunci tetap ada setelah checkpoint pelarian dipulihkan.
- [NOT TESTED] Perimeter Rumah Tua: uji dari sisi kiri/kanan, sambungan sudut belakang, dan sisi ekstensi dapur; pemain tidak dapat mengitari rumah atau keluar melalui celah samping.
- [NOT TESTED] Renovasi ekstensi Rumah Tua: atap menutupi seluruh sayap dapur, lantai tersambung, pintu dapur tetap menjadi bukaan keluar yang benar, dan threshold menyatu dengan jalur escape.
- [NOT TESTED] Pelarian stage 7 melalui input pemain sampai zona aman.
- [NOT TESTED] Visual/audio ending dan kondisi saat pemain mencapai batas jalan raya.
- [NOT TESTED] Playthrough penuh dari gudang sampai ending dan pengulangan setelah game dimulai ulang.

## Ringkasan status

- PASS: 16
- FAIL: 0
- NOT TESTED: 23

Automated runner terakhir setelah P2.5: `P1_SUMMARY|PASS=91|FAIL=0|NOT_TESTED=0`. Angka ini menghitung hasil kasus dan pemeriksaan runner otomatis, bukan assertion individual atau item manual pada daftar di atas.

Catatan Phase 2: `tests/P1TestRunner.gd` kini memiliki assertion khusus struktur rumah Bu Ratna, pintu delivery, NPC, pagar, akses paving, empat kontrakan, dan dekorasi visual-only. Assertion tersebut belum dijalankan pada pass Phase 2 ini karena Godot 4.7.2 tidak tersedia di lingkungan pengerjaan.

Catatan Phase 3: assertion untuk Pos Ronda, papan interaksi, rumah kosong, `GhostAtap`, kabut, dan 204 segmen kabel telah ditambahkan ke `tests/P1TestRunner.gd`. Expected snapshot lingkungan diperbarui untuk 180 mesh kabel tambahan. Runner ini belum dijalankan pada ZIP Phase 3 karena Godot 4.7.2 tidak tersedia di lingkungan pengerjaan.


Catatan Phase 4: `tests/P1TestRunner.gd` kini berisi assertion untuk AABB/overlap dinding ekstensi, collider perimeter, cakupan atap/lantai, pintu dapur, threshold, enam segmen jalur escape, trigger jalan raya, serta empat probe `CharacterBody3D` pada sisi kiri, kanan, sudut belakang kiri, dan sudut belakang kanan. Test ini belum dijalankan karena Godot 4.7.2 tidak tersedia pada lingkungan pengerjaan. Dua item manual baru untuk perimeter dan ekstensi Rumah Tua tetap `NOT TESTED` sampai diuji melalui gameplay aktual.
