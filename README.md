# Eksplorasi Ukuran Daun Mangga Arumanis dan Madu Keraton

Final Project mata kuliah **Statistika**, S1 Informatika (Ekstensi), Telkom University.
Evaluasi **CLO 3** (regresi linier) dan **CLO 4** (eksplorasi data multi-dimensi) dengan R.

## Overview Project

Project ini membandingkan ukuran daun dua varietas mangga (*Mangifera indica* L.),
**Arumanis** dan **Madu Keraton**, berdasarkan data hasil pengukuran langsung di lapangan.
Analisis yang dilakukan:

- **Statistik deskriptif**: mean, simpangan baku, kuartil, koefisien variasi, outlier per varietas
- **Visualisasi / EDA**: histogram, boxplot, scatter plot, scatter plot matrix, heatmap korelasi
- **CLO 3, regresi linier sederhana**: lebar daun (y) terhadap panjang daun (x), beserta uji koefisien, R², dan diagnostik residual
- **CLO 4, analisis multivariabel**: uji beda rata-rata antar varietas, regresi berganda (panjang + varietas), dan PCA

## Pembagian Kerja

| Nama | NIM | Tugas |
|------|-----|-------|
| Panji Dwi Satrio | 103042680008 | **Penyedia data**: Section 1 Pendahuluan, tabel data final (`input/`), judul, tabel Data Kelompok, Lampiran 2 (foto observasi) |
| Irsal Lazuard Izzatillah | 103042680004 | **CLO 3, regresi linier**: Section 2 bagian A, video bagian regresi (±5 menit) |
| _TODO_ | _TODO_ | **CLO 4, EDA dan multivariabel**: Section 2 bagian B, video bagian EDA (±5 menit) |

Bersama: Section 3 Kesimpulan, Referensi, penggabungan dan cek format laporan, Lampiran 1 (video YouTube publik, maks. 15 menit).

## Overview Data

File: [`input/data_daun_mangga.csv`](input/data_daun_mangga.csv) (salinan Excel: `input/data_daun_mangga.xlsx`, sheet `data`). 200 baris, 100 per varietas.

| Kolom | Tipe | Skala | Keterangan |
|-------|------|-------|------------|
| `No` | integer | - | Nomor sampel |
| `Varietas` | kategori | nominal | `Arumanis` atau `Madu Keraton` |
| `Panjang_cm` | numerik | rasio | Panjang helai daun dari pangkal (tanpa tangkai) sampai ujung, cm |
| `Lebar_cm` | numerik | rasio | Lebar daun di bagian terlebar, tegak lurus tulang daun utama, cm |
| `Rasio_PL` | numerik | rasio | Panjang / Lebar; bentuk daun, makin besar makin ramping |
| `Luas_cm2` | numerik | rasio | Estimasi luas daun = 0,76 × Panjang × Lebar, cm² |
| `Sumber` | kategori | nominal | `Observasi` (diukur langsung) atau `Simulasi` |

`Rasio_PL` dan `Luas_cm2` adalah variabel turunan dari panjang dan lebar. Faktor 0,76 adalah nilai tengah
faktor 0,74 (Tommy Atkins) dan 0,78 (Haden) dari Araújo dkk. (2005), karena belum ada faktor khusus
Arumanis dan Madu Keraton.

**Cara pembuatan data:**

- **6 sampel observasi** (3 per varietas) diukur manual dengan penggaris (ketelitian 0,1 cm).
  _TODO: lokasi pohon, tanggal pengambilan._
- **194 sampel simulasi** (97 per varietas) dibangkitkan dengan [`scripts/simulasi_data.R`](scripts/simulasi_data.R)
  karena akses ke pohon mangga terbatas. Tiap varietas memakai distribusi normal bivariat dengan
  mean dari data observasi, simpangan baku 10% dari mean, dan korelasi panjang–lebar 0,6 (seed 2025).
  Karena itu, hasil analisis menggambarkan model simulasi ini, bukan populasi daun mangga yang sebenarnya.

## Struktur Folder

```
.
├── input/
│   ├── data_daun_mangga.csv    # 6 data observasi + 194 data simulasi
│   └── data_daun_mangga.xlsx   # isi sama, format Excel
├── output/                     # gambar hasil visualisasi.R (dibuat otomatis)
├── scripts/
│   ├── simulasi_data.R         # membangkitkan data simulasi ke input/
│   ├── analisis_data.R         # hint analisis: regresi (CLO 3), deskriptif + multivariabel (CLO 4)
│   └── visualisasi.R           # hint grafik dari objek hasil analisis_data.R (via source())
└── README.md
```

## Cara Menjalankan

1. Install paket: `install.packages(c("tidyverse", "readxl", "writexl"))`
2. Buka script di folder `scripts/` di RStudio, lalu **Session → Set Working Directory → To Source File Location** (path data memakai `../input/`).
3. Data sudah tersedia di `input/`. `simulasi_data.R` hanya perlu dijalankan ulang kalau data observasi berubah.
4. `analisis_data.R` dan `visualisasi.R` berisi langkah dan hint; kode diisi oleh penanggung jawab CLO 3 dan CLO 4.

## Laporan Akhir

- Laporan: [Laporan Final Project Statistika - Daun Mangga](https://1drv.ms/w/c/a25d4340a5c3b14c/IQA4fXrqgbIHS41rrzKoMyKOAdHpc_cGBNWnqfWZF7qg5xU?e=OCW77P)
- Video presentasi: _TODO: URL video_

## Referensi

- Araújo, E. C. E., Santos, E. P., & Prado, C. H. B. A. (2005). Leaf area estimation of mango (*Mangifera indica* L.) cvs Tommy Atkins and Haden, using linear dimensions. *Revista Brasileira de Fruticultura*, 27(2), 308–309. https://doi.org/10.1590/S0100-29452005000200030
