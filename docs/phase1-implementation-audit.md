# Laporan Implementasi & Audit — Fase 1 Gudang Ekspedisi

Tanggal: 14 Desember 2026
Basis: `pengantar-malam-main(1).zip` yang diunggah pengguna
Engine target repository: Godot 4.7.2, renderer GL Compatibility

## Ringkasan

Pass Fase 1 untuk gudang sudah terdapat di repository yang diunggah melalui `GreyboxWarehouseBuilder.gd` dan `docs/warehouse-environment-overhaul.md`. Karena mayoritas pekerjaan visual sudah terimplementasi, pass ini tidak menggandakan geometri atau menggeser anchor gameplay. Audit menemukan tiga dekorasi yang masih dibuat sebagai `StaticBody3D` tanpa collider; ketiganya dikonversi menjadi `MeshInstance3D` langsung.

## Kondisi awal yang dikonfirmasi

`GreyboxWarehouseBuilder.gd` sudah membangun:

- Dinding dan cangkang gudang dengan bukaan jendela industrial.
- Kaca gelap, louver, kusen, dan mullion.
- Rangka baja, balok silang, siku atap, serta talang dan kabel internal.
- Marka zona kerja, panah alur, noda lembap, dan genangan visual.
- Rak kiri dan rak COD kanan, kardus sortir, label, dan tiga paket interaktif.
- Palet, troli dekoratif, APAR, meja resepsionis, monitor, kursi, dokumen, telepon, dan perlengkapan kecil.
- Neon, lampu lokal, spotlight rak, serta detail rolling door dan gembok.

## Anchor gameplay yang dipertahankan

Pemeriksaan source memastikan kode tetap menggunakan:

- Paket COD pada `(2.46, 0.70, -2.35)`, `(2.46, 0.70, -1.15)`, dan `(2.46, 0.70, -0.10)`.
- ID interaksi paket berpola `paket_1` sampai `paket_3`.
- `TriggerJumpscare1` pada posisi prolog `(0, 1, 2)` dan callback `_on_warehouse_scare`.
- Node `DaunPintuGudangKiri`, `DaunPintuGudangKanan`, `KaitGembokPintuGudang`, dan `GembokTerkunciVisual`.
- Collision rak, paket, daun pintu, serta hitbox gembok yang dipakai sistem gameplay.

Tidak ada perubahan posisi paket, trigger, pemain, motor, pintu, ID interaksi, callback, atau urutan misi pada pass ini.

## Perubahan yang diterapkan pada pass audit

File `scripts/systems/GreyboxWarehouseBuilder.gd`:

- `PlafonGudang` diubah dari `_make_box(..., solid=false)` menjadi `_make_visual_box(...)`.
- `PapanNamaGudang` diubah menjadi `_make_visual_box(...)`.
- `PapanNamaRuangResepsionis` diubah menjadi `_make_visual_box(...)`.

Nama node, posisi, ukuran, warna, dan tekstur plafon dipertahankan. Pencarian referensi statis tidak menemukan pemakaian eksternal ketiga nama tersebut. Perubahan menghindari tiga wrapper `StaticBody3D` yang tidak memiliki `CollisionShape3D`.

File `tests/P1TestRunner.gd`:

- Ditambahkan assertion bahwa ketiga objek di atas harus berupa `MeshInstance3D` langsung.
- Ditambahkan assertion bahwa ketiganya tidak boleh memiliki `CollisionObject3D` atau `CollisionShape3D` di subtree.

## File yang berubah pada pass ini

- `scripts/systems/GreyboxWarehouseBuilder.gd`
- `tests/P1TestRunner.gd`
- `docs/warehouse-environment-overhaul.md`
- `docs/phase1-implementation-audit.md` (laporan ini)
- `README.md` (tautan ke dokumentasi Fase 1)

## Pemeriksaan statis yang dilakukan

| Pemeriksaan | Hasil |
|---|---|
| CRC arsip ZIP masukan | PASS |
| Resource path statis wajib (mengabaikan cache impor `.godot`) | 0 missing |
| Aset opsional yang tidak ada | 5; seluruh pemakaiannya memiliki fallback / pemeriksaan `ResourceLoader.exists()` |
| Referensi ke tiga node dekoratif yang dikonversi | Tidak ditemukan di script/scene lain |
| Pemanggilan `_make_box(..., false)` di warehouse builder | 0 tersisa |
| Assertion regresi untuk tiga visual-only node | Ada |
| Posisi paket, trigger, dan nama node pintu | Tidak diubah |

File `.godot/imported/*` yang tercantum di `.import` adalah cache hasil impor yang dibuat ulang oleh editor Godot dan tidak wajib dibawa di dalam ZIP sumber. Aset opsional yang tidak ada adalah `pohon_psx.glb`, `timber_framed_house_lod1.glb`, `foto_keluarga_pudar.png`, `stone_pavers_weathered.png`, dan `terracotta_roof_weathered.png`; seluruh jalur tersebut memiliki fallback atau pemeriksaan keberadaan sebelum digunakan.

## Status pengujian

### Historis — berasal dari dokumentasi pass Fase 1 sebelumnya

`docs/warehouse-environment-overhaul.md` mencatat:

- Import dan parsing Godot 4.7.2: PASS.
- Assertion warehouse pada `P1TestRunner`: PASS.
- Suite P1 penuh: 115 PASS, 8 FAIL, 0 NOT TESTED.
- Delapan kegagalan dilaporkan sebagai snapshot jumlah node/body/mesh/light/label pada `NeighborhoodBuilder`, bukan assertion warehouse.

Angka historis tersebut bukan hasil pengujian ulang pada pass tanggal 14 Desember 2026.

### Pass audit saat ini

- Pemeriksaan statis kode dan resource path: PASS.
- `git diff --check`: NOT RUN karena ZIP tidak menyertakan metadata repository Git.
- Import/parser Godot 4.7.2: NOT TESTED; executable Godot tidak tersedia pada lingkungan ini dan unduhan engine tidak berhasil.
- Runner P1 setelah enam assertion baru ditambahkan: NOT TESTED.
- Pemeriksaan visual runtime, raycast paket, trigger jumpscare, animasi pintu, kamera, dan clearance motor: NOT TESTED.
- Profil performa setelah spotlight dan detail mesh gudang: NOT TESTED.

## Risiko tersisa

1. Delapan kegagalan snapshot yang tercatat pada laporan historis harus direproduksi dan dibandingkan dengan baseline `NeighborhoodBuilder` terbaru; jangan mengubah expected count hanya untuk membuat suite hijau.
2. Paket harus diambil melalui raycast pemain sungguhan, bukan hanya diverifikasi lewat node dan ID.
3. Trigger jumpscare, animasi rolling door, dan gembok perlu diuji dalam playthrough.
4. Kamera dan jalur motor perlu diperiksa di editor/runtime pada gudang.
5. Spotlight berbayang dan tambahan mesh belum memiliki profil GPU terbaru.

## Kesimpulan

Fase 1 pada source yang diunggah sudah mempunyai visual pass prosedural yang cukup lengkap. Pass ini menutup tiga wrapper fisika dekoratif yang tidak diperlukan serta menambah regression assertion untuk mencegahnya kembali. Implementasi source Fase 1 dapat ditandai **IMPLEMENTED**; validasi parser, automated runner terkini, visual runtime, dan performance untuk keadaan ZIP terbaru tetap **NOT TESTED**.
