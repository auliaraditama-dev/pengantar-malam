# Fase 1 — Overhaul Lingkungan Gudang

## Audit awal

`GreyboxWarehouseBuilder.gd` sudah berisi cangkang gudang, rak paket, badan paket COD yang dapat diambil, daun rolling door, meja resepsionis, perlengkapan meja, trigger jumpscare, dan beberapa detail visual. Pass ini mempertahankan anchor gameplay tersebut dan memperkaya susunan prosedural yang ada tanpa mengganti builder.

## Implementasi

- Jendela samping industrial kini memakai kaca gelap transparan-terkendali, mullion tengah, bilah louver, dan rel kusen.
- Ditambahkan tiang baja perimeter, balok silang dan siku atap, talang kabel, klip, kotak sambungan, serta panel listrik belakang. Semuanya mesh visual tanpa collider.
- Ditambahkan marka zona sortir/muat dan panah pendek di lantai. Mesh menempel pada permukaan lantai tanpa collision.
- Ditambahkan variasi kardus sortir dan label rak tanpa menggeser tiga badan paket COD.
- APAR berbentuk balok diganti dengan tabung delapan sisi, braket, pegangan, selang, dan label.
- Area admin mendapat kursi pekerja, stempel, gelas, telepon meja, dan dokumen pengiriman.
- Rolling door mendapat rivet dan rel samping. Daun pintu, interaksi gembok, dan perilaku collision tetap dikendalikan script level yang ada.
- Ditambahkan satu spotlight mengarah ke rak dengan bayangan. Neon dan lampu hangat resepsionis yang ada tetap dipakai.
- Tinggi kardus dekoratif pada palet dan troli dikoreksi agar bertumpu pada penyangganya.

## Anchor gameplay yang dipertahankan

- `PaketCOD_1` sampai `PaketCOD_3` tetap pada posisi semula dan mempertahankan ID interaksi serta collider.
- `TriggerJumpscare1` tetap pada posisi prolog/non-prolog dan memakai callback yang sama.
- `DaunPintuGudangKiri`, `DaunPintuGudangKanan`, `KaitGembokPintuGudang`, dan visual gembok mempertahankan nama dan alur kontrolnya.
- Builder tidak mengubah posisi pemain, motor, area resepsionis, properti pintu keluar, atau callback misi.
- Properti dan struktur dekoratif baru menggunakan visual `MeshInstance3D` tanpa collision. Collider rak dan gameplay lama tetap ada.

## File perubahan

- `scripts/systems/GreyboxWarehouseBuilder.gd` — jendela, detail struktur, marka lantai, properti logistik, detail resepsionis, pencahayaan, dan trim rolling door.
- `tests/P1TestRunner.gd` — assertion regresi gudang untuk paket, trigger, pintu, gembok, dan dekorasi tanpa collider.
- `docs/warehouse-environment-overhaul.md` — audit, keputusan implementasi, dan status verifikasi.

`GreyboxLevelBuilder.gd`, `NeighborhoodBuilder.gd`, dan `NeighborhoodGeometryFactory.gd` diaudit tetapi tidak perlu diubah untuk pass lokal gudang ini. Collision bersama, distribusi dunia, dan perilaku material PSX yang sudah ada tetap digunakan.

## Verifikasi

- Import dan parsing editor headless Godot 4.7.2: **PASS**.
- Pemeriksaan warehouse di `P1TestRunner`: seluruh assertion gudang **PASS** untuk posisi/ID/collider paket, koneksi handler, posisi/callback trigger, collider daun rolling door, hitbox gembok, mesh dekorasi tanpa collision, lampu rak, balok atap, dan marka lantai.
- Suite P1 penuh: **115 PASS, 8 FAIL, 0 NOT TESTED**. Delapan kegagalan adalah snapshot jumlah node/body/mesh/light/label `NeighborhoodBuilder` yang sudah gagal pada baseline sebelum pass gudang ini. Tidak ada kegagalan dari assertion warehouse.
- Pemeriksaan ruang visual, pengambilan paket melalui raycast saat bermain, pemicu jumpscare, membuka pintu, kamera dekat rak, dan clearance motor masih memerlukan playthrough manual. Pemeriksaan headless tidak membuktikan hal-hal tersebut secara visual/fisik.
- Dampak performa belum diprofilkan; pass ini menambah mesh dekoratif serta satu spotlight berbayang.


## Tinjauan lanjutan — 14 Desember 2026

### Perubahan tambahan

- `PlafonGudang`, `PapanNamaGudang`, dan `PapanNamaRuangResepsionis` sebelumnya dibuat melalui `_make_box(..., solid=false)`. Helper tersebut tetap membuat `StaticBody3D` tanpa `CollisionShape3D`, sehingga ketiganya merupakan wrapper fisika yang tidak dibutuhkan.
- Ketiga objek sekarang dibuat langsung melalui `_make_visual_box()` sebagai `MeshInstance3D`. Nama node, posisi, ukuran, warna, dan tekstur plafon dipertahankan.
- Tidak ditemukan referensi script/scene lain ke ketiga nama tersebut saat audit statis; nama node tetap dipertahankan untuk meminimalkan perubahan hierarchy eksternal.
- `tests/P1TestRunner.gd` kini memeriksa tipe node dan memastikan ketiga dekorasi tersebut tidak memiliki `CollisionObject3D` atau `CollisionShape3D` di bawahnya.

### Status verifikasi pada pass ini

- Pemeriksaan statis terhadap ketiga perubahan: PASS.
- Pemeriksaan referensi aset wajib dan CRC arsip: akan dicatat pada laporan handoff.
- Godot 4.7.2 executable tidak tersedia pada lingkungan audit ini; import/parser dan runner belum dapat dijalankan ulang setelah perubahan tambahan ini: NOT TESTED.
- Pengujian visual, raycast paket saat bermain, jumpscare, animasi rolling door, kamera, clearance motor, dan profiling GPU tetap memerlukan runtime interaktif: NOT TESTED.

Hasil historis pada bagian Verifikasi di atas berasal dari pass sebelumnya dan bukan hasil pengujian ulang pada perubahan 14 Desember 2026.
