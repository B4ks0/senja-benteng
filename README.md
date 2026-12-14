# Senja Benteng

Platformer naratif 2D untuk Godot 4 dengan 12 level. Ikuti jejak Putri Larasati, ajak tokoh berbicara, dan selesaikan perjalanan hingga epilog.

Buka `project.godot` di Godot, lalu jalankan proyek. Di Android, gunakan tombol arah, **Lompat**, dan **Bicara** saat dekat tokoh. Di komputer, gunakan A/D atau panah, Spasi untuk melompat, dan E untuk berbicara.

## Baru di v1.1: Tantangan Hujan Meteor

Mulai level 3, meteor jatuh ke pijakan di depan pemain antara Gardu Singgah pertama dan pelataran akhir. Tanda merah berkedip di tanah menunjukkan titik jatuh. Makin tinggi level, meteor makin rapat dan waktu tandanya makin singkat; mulai level 7 meteor bisa jatuh kembar. Tersambar berarti kembali ke Gardu Singgah. Tantangan ini bisa dimatikan di **Pengaturan**. Kodenya ada di [`scripts/meteor_shower.gd`](scripts/meteor_shower.gd).

## Dokumen dan unduhan

- [Game Design Document v2.1 (PDF)](docs/GDD_Senja_Benteng_v2.1.pdf)
- [Panduan bermain](CARA_MAIN.txt) dan [catatan mekanisme adaptif](research/METODE_ML.txt)
- APK Android: lihat halaman [Releases](https://github.com/B4ks0/senja-benteng/releases)
