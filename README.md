# Pengantar Malam: Rute Terlarang

Prototipe horor orang pertama untuk Godot 4.7. Pemain mengantar paket dengan motor melewati desa berkabut, lalu menghadapi kejadian supernatural di sepanjang rute.

Lingkungan, bangunan, properti, pencahayaan, dan efek visual dibuat secara prosedural sebagai greybox. Proyek tidak memerlukan model, tekstur, font, atau audio eksternal untuk dimainkan; aset asli dapat ditambahkan kemudian.

## Menjalankan

1. Buka `project.godot` dengan Godot 4.7.
2. Jalankan proyek. Scene awal adalah `scenes/main/MainMenu.tscn`.
3. Pilih **MULAI SHIFT** untuk prolog baru, atau **LANJUTKAN SHIFT** bila ada checkpoint tersimpan.

Renderer yang digunakan adalah **GL Compatibility**.

## Kontrol

| Tombol | Aksi |
| --- | --- |
| **WASD** | Bergerak saat berjalan kaki; saat mengendarai motor, W/S mengatur gas dan rem atau mundur, sedangkan A/D membelokkan stang. |
| **Ctrl** | Berlari dengan kecepatan sedang saat berjalan kaki. |
| **Shift** | Sprint saat berjalan kaki. |
| **Mouse** | Melihat; gerakan mouse juga membelokkan stang saat mengendarai motor. |
| **E** | Berinteraksi, mengambil atau menaruh paket, naik motor, dan turun saat motor bergerak pelan. |
| **F** | Menyalakan atau mematikan senter. |
| **Tab** atau **klik kanan** | Membuka atau menutup HP. HP tidak dapat dibuka saat motor dikendarai. |
| **Klik kiri** | Memakai flash kamera HP saat HP terbuka. Flash memiliki waktu isi ulang. |
| **Esc** | Membuka atau menutup menu jeda. |
| **R** | Memulihkan motor ke posisi aman terakhir. |

### Pemulihan motor

Saat berjalan kaki, pemain harus berada dalam jarak 6 meter dari motor. Motor harus hampir berhenti (maksimal 0,8 m/s), tidak sedang dalam transisi atau cutscene, dan telah bergeser setidaknya 0,75 meter dari posisi aman terakhir. Motor yang jatuh di bawah Y = -8 saat dikendarai dipulihkan otomatis. Pemulihan tidak memperbaiki motor yang mogok.

## Alur prolog

Peta semi-terbuka memiliki jalan utama sepanjang sekitar 720 meter, kawasan permukiman di awal rute, jalan kolektor lingkungan di sisi timur blok perumahan, lalu hutan berkabut menuju Rumah Tua. Rute dibuka bertahap mengikuti progres cerita.

1. **Gudang:** ambil tiga paket—dua paket cokelat untuk Bu Ratna dan satu paket merah untuk Rumah Tua. Bawa paket satu per satu melewati pintu, muat ke motor, lalu selesaikan kejadian gudang.
2. **Rumah Bu Ratna:** berkendara ke sekitar `(-34.5, 0, -180)`, turun dekat rumah No. 04, ambil dua paket cokelat dari motor, lalu ketuk pintu untuk menyerahkannya.
3. **Pos Ronda:** berkendara ke sekitar `(10, 0, -340)`, periksa papan jalan dan pos ronda yang kosong, lalu buka HP dan tatap hantu di atap selama setengah detik. HP retak dan rute menuju Rumah Tua terbuka; tidak ada paket yang diserahkan di pos.
4. **Rumah Tua — stage 6:** berkendara ke sekitar `(12, 0, -480)`. Setelah motor mogok, ambil paket merah dari jok, buka gerbang dan pintu rumah, lalu serahkan paket di meja ruang tamu. Stage ini baru selesai setelah serah-terima paket berhasil.
5. **Pelarian — stage 7:** setelah paket diterima, tahan hantu dengan flash HP, dobrak pintu dapur tiga kali, lalu lari melalui jalan setapak berpagar. Stage terakhir dan ending baru aktif saat pemain mencapai jalan raya.

Jika pemain tertangkap, permainan menghapus checkpoint dan mengulang seluruh prolog setelah adegan tertangkap. Save otomatis dibuat setelah stage 1–6 selesai. Stage 7 berakhir langsung di ending dan tidak disimpan sebagai checkpoint.

### Save dan lanjutkan permainan

Save diletakkan di `user://pengantar_malam/` dalam dua slot bergantian. Data memakai schema berversi dan menyimpan stage terakhir, ID misi berikutnya, daftar paket di motor, paket yang sudah diserahkan, serta status layar HP retak. Save hanya dibuat pada batas stage yang tervalidasi; posisi pemain, posisi motor, kecepatan, kamera, dan state animasi tidak disimpan. Saat dilanjutkan, dunia menempatkan pemain dan motor pada checkpoint baku untuk stage tersebut agar progres tidak dapat dilewati melalui perubahan posisi.

File baru ditulis dan dibaca ulang melalui file sementara sebelum slot lama diganti. Jika slot terbaru rusak, sistem mencoba slot valid sebelumnya. Data dengan schema yang tidak dikenal tidak dimuat atau ditimpa otomatis. **MULAI SHIFT** membersihkan checkpoint lama; keluar ke menu dari jeda mempertahankannya.

## Struktur proyek

| Lokasi | Isi |
| --- | --- |
| `scenes/main/` | Menu utama dan wrapper permainan. |
| `scenes/levels/` | Scene dunia prolog. |
| `scenes/entities/` | Pemain, motor, hantu, dan properti interaktif. |
| `scenes/ui/` | HP, menu jeda, dan layar ending. |
| `scripts/autoload/GameManager.gd` | Sinyal UI, subtitle, HP, perpindahan level, dan state aplikasi. |
| `scripts/autoload/MissionManager.gd` | Progres misi, rute paket, inventaris paket, dan transisi stage. |
| `scripts/autoload/SaveManager.gd` dan `SaveFileStore.gd` | Validasi checkpoint, autosave, pemulihan progres, dan dua slot file `user://`. |
| `scripts/autoload/AudioManager.gd` | Pemutaran SFX, ambience, prioritas suara, dan fallback audio. |
| `scripts/missions/` dan `resources/missions/` | Resource konfigurasi stage, manifest paket, jumlah dan ID paket wajib, serta syarat pembukaan tujuan. |
| `scripts/player/` | Kontrol pemain dan fisika motor; komponen visual POV berada di script terpisah. |
| `scripts/systems/` | Orchestrator dan builder area, visual/audio kendaraan, interaksi, cutscene, dan UI. |
| `shaders/` | Shader langit malam, permukaan PSX, dan dithering. |
| `assets/` | Lokasi opsional untuk model, tekstur, font, dan audio. |

`PrologWorldController.gd` mengatur scene dunia. `NeighborhoodBuilder.gd` menjadi orchestrator untuk jalan prosedural; `NeighborhoodResidentialBuilder.gd`, `NeighborhoodInfrastructureBuilder.gd`, `NeighborhoodRoadsideBuilder.gd`, dan `NeighborhoodAtmosphereBuilder.gd` membangun area sesuai tanggung jawabnya, dengan `NeighborhoodGeometryFactory.gd` sebagai pembuat mesh, material, dan collision bersama. Balok `solid=false` dibuat sebagai `MeshInstance3D` visual langsung; hanya balok solid yang memakai `StaticBody3D` dan `CollisionShape3D`. `GreyboxLevel.gd` mengatur state cerita dan interaksi satu lokasi; `GreyboxLevelBuilder.gd` menyediakan geometri umum, sedangkan builder gudang, Bu Ratna, desa, dan Rumah Tua membangun lokasi masing-masing. `PrologRoadStop.gd` dan `CutsceneMotorMogok.gd` menangani titik kedatangan dan kejadian di rute.

Menu utama memakai `MainMenuController.gd` sebagai orchestrator tipis. `MainMenuViewBuilder.gd` membangun layout dan menerapkan penyesuaian ukuran, `MainMenuNavigationController.gd` menangani panel kontrol dan input Escape, sedangkan `MainMenuSceneTransition.gd` menangani permainan baru, lanjutkan checkpoint, dan keluar. Menu saat ini tidak menyediakan panel pengaturan audio; pemutaran audio tetap menjadi tanggung jawab `AudioManager` dan tidak ditambahkan sebagai fitur baru dalam refactor ini.

`GhostStalker.gd` mengatur state pengejaran, stun, dan tertangkap. `GhostChaseNavigator.gd` memilih arah lokal dengan pemeriksaan collision, sementara `GhostVisualFactory.gd` membangun siluet procedural hantu. Pemicu cerita dan validasi flash tetap berada pada pemilik gameplay masing-masing; AI belum memiliki patroli atau pencarian target.

## Batas tanggung jawab sistem

- `GameManager` menangani state aplikasi dan komunikasi ke UI. Audio serta progres misi tidak disimpan di singleton ini.
- `MissionManager` menjadi pemilik state paket, titik pemulihan prolog, dan progres stage. Perpindahan stage hanya menerima tahap berikutnya yang terdaftar. Serah-terima memvalidasi paket dan stage sebelum mengubah inventaris. `PrologMissionCatalog.tres` menyimpan tujuh definisi stage serta manifest paket dan divalidasi saat manager aktif.
- `SaveManager` hanya menerima checkpoint stage 1–6 dengan komposisi paket, urutan rute, misi berikutnya, dan state HP yang sesuai katalog. `SaveFileStore` menulis ke dua slot bergantian. Saat pemain tertangkap atau ending dimulai, save dihapus sehingga kebijakan reset seluruh prolog tetap berlaku.
- `AudioManager` memiliki player SFX/ambience, prioritas suara, dan fallback audio prosedural. `MotorAudioController` memutar mesin melalui player terpisah supaya ambience dunia tetap berjalan sendiri.
- `MotorController.gd` menangani input, fisika, kamera berkendara, dan transisi naik/turun. `MotorAudioController.gd`, `MotorCargoVisuals.gd`, `MotorVisualEnhancer.gd`, dan `MotorFirstPersonView.gd` menangani audio serta animasi visual tanpa mengambil alih collision motor.
- Builder level berbagi fungsi geometri, tetapi isi empat area misi dipisahkan ke script lokasi. Callback interaksi tetap diarahkan ke `GreyboxLevel` sebagai pemilik event cerita.
- Koneksi pemain, kamera, motor, dan NPC memakai grup atau referensi bertipe yang dicache; node-path lokal hanya dipakai untuk bagian scene yang memang dimiliki komponennya.

## Visual dan kontrol motor

`shaders/psx_night_sky.gdshader` membuat gradasi langit, bintang, bulan, dan pendar. Lampu, kabut, serta partikel juga dibuat dengan node Godot. Jalan dan tanah dibagi menjadi segmen agar pencahayaan lokal lebih stabil pada renderer Compatibility.

Motor menggunakan kamera POV, pivot terpisah untuk stang dan roda depan, lampu depan yang mengikuti belokan, suspensi ringan, getaran, serta perubahan FOV berdasarkan kecepatan. Naik dan turun motor memakai transisi kamera. Kamera pemain, motor, dan cutscene memiliki jarak pandang 26 meter.

## Mengganti aset

Greybox tetap digunakan jika aset pengganti belum tersedia. Simpan aset opsional di lokasi berikut:

- Model properti: `assets/models/props/NAMA_OBJEK.glb`
- Model lingkungan: `assets/models/environment/NAMA_LEVEL_NAMA_OBJEK.glb`
- Model hantu: `assets/models/characters/NAMA_HANTU.glb`
- Tekstur lokal: `assets/textures/local_photos/NAMA_OBJEK.png`
- Efek suara: `assets/audio/sfx/`
- Musik dan ambience: `assets/audio/ambience/`

Model motor dapat menggantikan visual di `scenes/entities/MotorHonda.tscn`. Pertahankan node `HeadPivot`, `StangPivot`, `SlotPaket`, dan `PosisiTurun` agar kamera, kontrol, lampu, dan paket tetap tersambung. Letakkan origin model dekat pusatnya dan gunakan skala meter. Jika model memiliki collider, hapus collider duplikat atau sesuaikan collider placeholder.

## Pemeriksaan

Jalankan import resource, pemeriksaan parsing, automated tests, dan smoke test `PrologWorld` dengan Godot 4.7.2:

```powershell
$env:APPDATA = "$PWD\.godot\godot_appdata"
.\tools\check_godot_project.ps1 -GodotExecutable "D:\Program Files\Godot\Godot_v4.7.2-stable_mono_win64_console.exe"
```

Runner menggunakan GDScript bawaan Godot tanpa framework eksternal. Periksa import dan jalankan test misi/smoke dengan `tools/check_godot_project.ps1`; test save/load terisolasi dijalankan dengan `godot --headless --path . --scene res://tests/P3SaveTestRunner.tscn`. Rincian validasi P1 ada di [docs/P1-system-validation.md](docs/P1-system-validation.md), checklist regresi ada di [docs/P1-regression-checklist.md](docs/P1-regression-checklist.md), dan arsitektur save/load ada di [docs/P3.1-save-load.md](docs/P3.1-save-load.md). Audit dan keputusan visual Fase 1 gudang ada di [docs/warehouse-environment-overhaul.md](docs/warehouse-environment-overhaul.md) dan [docs/phase1-implementation-audit.md](docs/phase1-implementation-audit.md). Renovasi rumah Bu Ratna dan Gang Haji Somad Fase 2 dicatat di [docs/phase2-bu-ratna-house-gang.md](docs/phase2-bu-ratna-house-gang.md); perubahan setback rumah berdasarkan pemeriksaan screenshot dicatat di [docs/phase2-house-setback-correction.md](docs/phase2-house-setback-correction.md). Renovasi perimeter Rumah Tua, atap ekstensi dapur, threshold pintu belakang, dan regression checks Fase 4 dicatat di [docs/phase4-old-house-renovation.md](docs/phase4-old-house-renovation.md).

Profil baseline pembangunan lingkungan headless bisa diulang dengan `godot --headless --path . --scene res://tools/profile_neighborhood.tscn`. Probe mencatat waktu instansiasi/build, statistik frame headless, jumlah node, body, collision shape, mesh, dan body statis yang tidak memiliki collider. Hasil refactor P2 tercatat di `docs/P2.1-neighborhood-refinement.md`, `docs/P2.2-main-menu-refinement.md`, `docs/P2.3-ghost-ai-refinement.md`, `docs/P2.4-collision-performance.md`, dan `docs/P2.5-regression-results.md`.

Preset Windows x86_64 tersedia di `export_presets.cfg`. Untuk membangun dan menjalankan smoke test executable dari direktori terisolasi, gunakan `tools/export_windows.ps1`; prosedur serta cakupan uji dijelaskan di [docs/P3.2-windows-export.md](docs/P3.2-windows-export.md). Hasil export tersimpan pada `build/windows/` dan tidak masuk Git.

Profil windowed untuk menu, gudang, desa, Rumah Tua, pengejaran, dan pelarian dapat dijalankan dengan `tools/profile_release.ps1`; cakupan dan hasil pada mesin pengujian saat ini ada di [docs/P3.3-performance-profile.md](docs/P3.3-performance-profile.md). Profil ini tidak melakukan optimasi otomatis dan tidak menggantikan pengujian pada perangkat target.

Checklist dan keputusan kelayakan distribusi P3.5 ada di [docs/P3.5-release-validation.md](docs/P3.5-release-validation.md). Build lulus smoke test headless, tetapi catatan lisensi aset dan pemeriksaan manual pada executable final masih menjadi pekerjaan rilis.


## Pembaruan aset lingkungan dan audio

Paket proyek ini menyertakan art pass tambahan untuk satu rute prolog. Gaya visual mengikuti **PSX low-poly rural horror**: permukaan kasar dan tileable, bangunan desa sederhana yang kaya detail siluet, cahaya praktis hangat, jalan aspal basah, dan kabut rendah. Detail dibuat sebagai geometri prosedural agar mudah diedit tanpa ketergantungan model eksternal.

### Aset lingkungan

- Jalan utama: aspal basah bertekstur, garis tepi, marka putus-putus, paku reflektor, tambalan, genangan, trotoar paving, bibir trotoar, saluran drainase dan kisi.
- Infrastruktur: tiang listrik, kabel melengkung antar tiang, lampu jalan, laron, rambu gang, patok reflektor, serta kabut rendah di segmen hutan.
- Permukiman: rumah warga beratap pelana dengan kusen, jendela, teras, pagar, pot, bangku dan lampu; jalan kolektor 4,2 m yang menghubungkan baris rumah sekunder melalui dua simpang ke jalan utama, dengan dua kavling sudut tambahan; warung Pak Darto; akses paving ke Rumah Tua.
- Area misi: gudang dengan rak dan zona paket, rumah Bu Ratna dengan fasad dan interior, pos ronda dengan rangka kayu, radio piket, talang, pencahayaan hangat, serta rumah kosong Desa Sukamati dengan papan peringatan, dinding berlumut, genteng rusak, dan siluet GhostAtap; Rumah Tua memiliki perimeter sisi yang tersambung ke ekstensi dapur, atap seng penuh, dinding lembap, jendela rusak, furnitur dan noda lembap.
- Kendaraan dan karakter: detail visual motor (mesin, sirip pendingin, rangka, knalpot, lampu, sein, pelat, rak paket, hub, piringan rem dan jari-jari roda) serta siluet hantu low-poly berlapis.

### Fitur eksplorasi tambahan

- Rambu rute dan etalase warung dapat diperiksa dengan **E** saat pemain berjalan kaki.
- Informasi rambu memberi petunjuk lokasi Bu Ratna, Pos Ronda dan Rumah Tua; interaksi ini tidak mengubah urutan progres prolog.
- Ambience malam, dengung neon gudang, radio TV samar, detak jam, mesin motor, dan efek suara tersedia di `assets/audio/`. Asal dan lisensi file audio belum tercatat; lihat [ASSET_CREDITS.md](ASSET_CREDITS.md).

### Lokasi aset dan sumber

| Lokasi | Konten |
| --- | --- |
| `assets/textures/world/` | Delapan tekstur prosedural 256 × 256: aspal basah, beton tua, seng berkarat, tanah berumput, plester berlumut, paving, genteng tanah liat dan kayu lapuk. |
| `assets/audio/ambience/` | `malam_jangkrik.ogg`, `dengung_neon.ogg`, `radio_tv.ogg`, `detak_jam.ogg`, `mesin_motor_loop.ogg`. |
| `assets/audio/sfx/` | Efek langkah, ketukan, pintu, flash, notifikasi, scan dan stinger. |
| `scripts/systems/NeighborhoodBuilder.gd` | Mengatur urutan pembuatan jalan, perumahan, infrastruktur, roadside, dan atmosfer. |
| `scripts/systems/Neighborhood*Builder.gd` | Builder khusus perumahan/pohon, infrastruktur, roadside, dan atmosfer. |
| `scripts/systems/NeighborhoodGeometryFactory.gd` | Factory bersama untuk material PSX, mesh balok, dan collision lingkungan. |
| `docs/P5.5-residential-road-network.md` | Audit dan implementasi jalan kolektor perumahan, koneksi kavling sekunder, serta validasi sumber kabel listrik. |
| `scripts/systems/GreyboxLevel.gd` | State, event, dan interaksi area misi. |
| `scripts/systems/Greybox*Builder.gd` | Geometri bersama dan pembangun khusus gudang, rumah Bu Ratna, desa, serta Rumah Tua. |
| `scripts/systems/MotorCargoVisuals.gd` | Visual paket COD yang ditampilkan pada rak motor. |
| `scripts/systems/MotorVisualEnhancer.gd` | Geometri dekoratif motor; tidak mengubah fisika atau node gameplay. |
| `assets/` | Tekstur dan audio yang dipakai game. |

Tekstur dan audio yang dipakai game tersimpan di `assets/`, tetapi catatan repository belum membuktikan asal, pembuat, atau lisensi tiap file. Tidak ada file model GLB maupun font produksi di checkout ini; level tetap memakai geometri prosedural di GDScript. Inventaris lengkap dan daftar tindak lanjut ada di [ASSET_CREDITS.md](ASSET_CREDITS.md). Build Windows menyertakan notice engine dan dependensi Godot dari versi 4.7.2 di `GODOT_COPYRIGHT.txt`.

### Kompatibilitas

Nama node gameplay seperti `HeadPivot`, `StangPivot`, `LampuDepan`, `SlotPaket`, `PosisiTurun`, node pintu, ID paket, trigger, raycast dan checkpoint dipertahankan. `MotorVisualEnhancer.gd` hanya menambah anak visual tanpa collider baru. Rambu/etalase menggunakan collision layer interaksi terpisah agar tidak menjadi penghalang gerak pemain.


## Fase 6.2 — Environmental Props

Art pass tahap ini menambahkan halte sederhana Desa Sukamati, tempat sampah, pagar kayu lapuk, puing tepi hutan, serta detail palang dan isolator pada tiang listrik. Properti tambahan bersifat visual-only dan tidak menambahkan collision atau trigger gameplay. Rincian implementasi ada di [docs/phase6.2-environmental-props.md](docs/phase6.2-environmental-props.md).


## Fase 6.3–6.4 — Vegetation & Lighting Atmosphere

- Variasi pohon prosedural: broadleaf, palm-like, banana-like, dan tajuk runcing; collider batang yang sudah ada dipertahankan.
- Vegetasi pinggir jalan dibuat dengan MultiMesh per-segmen, memiliki AABB culling eksplisit, visual-only, dan dilewati pada bukaan akses serta area misi.
- Lampu jalan memakai jangkauan/intensitas lebih terkendali, tanpa shadow map per lampu; partikel kunang-kunang dikurangi.
- Atmosfer malam memakai depth fog jarak dekat yang berubah per zona misi; kabut rendah ditempatkan lebih jauh dari landmark misi dan lebih rapat menuju hutan.
- Renderer tetap GL Compatibility; volumetric fog tidak digunakan.


### Fase 6.3–6.4 — Vegetation & Lighting polish

Variasi vegetasi PSX dan kepadatan bertahap menuju hutan ditambahkan dengan MultiMesh per segmen. Pencahayaan jalan, teras, warung, gang, dan gudang diseimbangkan; kabut kedalaman diatur untuk GL Compatibility. Detail pengujian runtime tercatat di `docs/phase6.3-6.4-vegetation-lighting.md`.


## Fase 6.5–6.6 — Environmental Storytelling & Optimization

- Rumah kosong di samping pos ronda dan Rumah Tua tetap memakai builder misi yang sudah ada; tidak dibuat bangunan duplikat dan tidak diubah interaksi atau ghost state.
- Vinyet baru di bahu luar hutan menambahkan motor bebek terlantar, peti terbuka, jeriken, sandal, dan jejak samar. Seluruh bagian vinyet bersifat visual-only, tanpa `StaticBody3D`, `CollisionShape3D`, `Area3D`, atau trigger baru. Lokasinya tetap tunduk pada pemeriksaan bukaan jalan dan mission clearance.
- Detail paku reflektor, nat paving, kisi, slot drainase, lumut trotoar, serta kabel listrik digabung ke `MultiMesh` per chunk 80 m. Pembagian chunk menjaga culling lokal dan tidak membuat satu MultiMesh sepanjang seluruh rute.
- Kamera pemain, motor, dan cutscene tetap menggunakan `far = 26.0`; jarak pandang tidak diperlebar. Render count, draw calls, primitives, CPU frame time, physics time, node, collision, mesh, dan MultiMesh tersedia melalui `tools/profile_release.ps1`.
- Tidak ada collision gameplay atau collision pohon yang dihapus. Optimasi ini memadatkan objek render dekoratif, bukan menyederhanakan collider level.
- Pengukuran GPU time dan FPS pada perangkat target harus dijalankan lewat profile windowed; pemeriksaan statis tidak dapat membuktikan performa runtime.

Detail implementasi dan batas validasi tercatat di [docs/phase6.5-6.6-environmental-storytelling-optimization.md](docs/phase6.5-6.6-environmental-storytelling-optimization.md).


## Perbaikan Save/Continue dan pemulihan motor

- Saat checkpoint dimuat, `PrologWorldController` menyelaraskan transform keselamatan motor dengan posisi hasil restore. Tombol R tidak lagi memakai transform awal `MotorHonda.tscn` yang tercatat sebelum checkpoint diterapkan.
- Pada stage Pos Ronda (progress 4 dan 5), motor diparkir di sisi kanan zona pada jarak sekitar 2,8 m dari titik spawn pemain awal, menjauhi dua papan pengumuman dan tiang penyangganya. Pada progress 5, pemain ditempatkan 2,0 m di samping motor.
- Saat save dilanjutkan, `GreyboxLevel` menerapkan ulang posisi daun pintu, collision, dan visual gembok gudang dari `MissionManager.gudang_sudah_digembok`. Save schema tetap sama; save lama tetap kompatibel.
- Perbaikan tidak mengubah progres misi, manifest paket, trigger kedatangan, collision papan, atau sistem checkpoint.
- Parser/runtime Godot dan regression gameplay tetap perlu dijalankan pada instalasi Godot 4.7.2 karena executable engine tidak tersedia dalam lingkungan patch ini.


## Fase 7 — People & Player Polish

- Humanoid prosedural mendapat detail wajah low-poly (telinga, alis, dan kelopak mata) serta blink dan mikro-gerak idle. Pak Darto mendapat kopiah dan celemek; atribut Raka dilengkapi tali tas, ID kurir, dan radio.
- Kamera first-person Raka mendapat bob ringan yang mengikuti cadence berjalan/berlari dan kembali ke gerak idle minimal saat diam.
- Rig tetap visual-only. Nilai gerak, collision, mount/dismount motor, raycast interaksi, paket, misi, checkpoint, dan schema save tidak diubah. NPC Pos Ronda tetap tidak ditambah agar suasana lokasi kosong tetap terjaga.
- Rincian implementasi dan checklist pengujian ada di [docs/phase7-people-player.md](docs/phase7-people-player.md).
- Pengujian parser dan gameplay runtime tetap memerlukan Godot 4.7.2; pemeriksaan statis saja belum membuktikan kompatibilitas runtime.


## Main Menu Redesign — PSX Horror

- Main menu backdrop rebuilt as a real-time 3D SubViewport scene.
- Procedural abandoned rural house, dark tree line, sealed entrance, and low warm porch light.
- Porch light uses restrained irregular flicker.
- A distant, low-contrast apparition briefly fades into view at intervals.
- Menu actions retain the existing Start Shift, Continue Shift, Controls, and Quit handlers.
- Continue Shift remains visible only when `SaveManager.has_valid_save()` reports a valid save.
- UI keeps responsive sizing and keyboard focus behavior; no save schema or gameplay scene logic changed.
- Renderer remains Godot 4.7 GL Compatibility.
- Main-menu backdrop polish reuses the repository's existing plaster, moss, wood, terracotta, rust, concrete, mud, and paving textures with nearest filtering for a restrained PSX material response.
- The old house now has an asymmetrical weathered facade, roof wear, boarded/curtained windows, porch structure, exposed meter cable, patched annex, broken fence, yard stones, weeds, sandals, and wet ground details.
- Menu navigation, UI layout, save/continue flow, and gameplay scenes remain unchanged.
- Full notes and local validation checklist: [docs/main-menu-backdrop-polish.md](docs/main-menu-backdrop-polish.md).

Visual note: the reference uses a tall, hand-drawn display face. The repository currently contains no font file in `assets/fonts/`; the redesign therefore retains the engine fallback font rather than introducing a missing runtime resource. Amatic SC is a suitable external typeface candidate (SIL Open Font License), but it must be bundled with its license before it can be enabled in the project.
