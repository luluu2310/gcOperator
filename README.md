# gcOperator

Package R untuk **Operator Stasiun** PT Green Charge Indonesia — dipakai untuk
**menerima**, **memantau**, dan **mengelola** penggunaan energi pada jaringan
stasiun pengisian kendaraan listrik (EV Charging Station), sesuai use case
diagram "Station Operator" pada studi kasus Sistem Pengisian Kendaraan Listrik.

## Fungsi yang tersedia

| Fungsi | Use case yang dipenuhi | Kegunaan |
|---|---|---|
| `record_session()` | Menerima penggunaan energi | Mencatat sesi pengisian baru (stasiun, charger, user, energi, durasi) |
| `monitor_energy()` | Memantau Penggunaan Energi | Ringkasan + visualisasi konsumsi energi per stasiun/charger |
| `get_kpi()` | Melihat KPI Stasiun | Hitung utilisasi, total energi, dan pendapatan |
| `manage_tariff()` | Mengelola Tarif Pengisian | Update/tambah tarif per kWh per stasiun |
| `check_charger_status()` | Dashboard Monitoring | Status real-time tiap charger (available/in_use/maintenance) |
| `generate_operational_report()` | Membuat Laporan Operasional (R Markdown) | Render laporan otomatis dari template `.Rmd` |

## Instalasi (lokal, sebelum dipush ke repository)

```r
install.packages("devtools")
devtools::document("gcOperator")   # generate ulang NAMESPACE & dokumentasi (man/)
devtools::check("gcOperator")      # cek package lolos R CMD check
devtools::install("gcOperator")    # install ke library lokal
```

## Contoh penggunaan

```r
library(gcOperator)

# 1. Operator menerima data sesi pengisian
log <- record_session(
  stasiun_id = "STA-01", charger_id = "CHG-01A", user_id = "USR-1001",
  waktu_mulai = as.POSIXct("2025-11-01 08:00:00"),
  waktu_selesai = as.POSIXct("2025-11-01 08:45:00"),
  energi_kwh = 12.5
)

# 2. Operator memantau energi
hasil_monitor <- monitor_energy(log, group_by = "stasiun_id")
hasil_monitor$ringkasan
hasil_monitor$plot

# 3. Operator melihat KPI
get_kpi(log)

# 4. Operator mengelola tarif
tarif <- manage_tariff(stasiun_id = "STA-01", tarif_baru = 2700)

# 5. Operator generate laporan otomatis
generate_operational_report(
  rmd_path = "laporan_bulanan_greencharge.Rmd",
  params_list = list(bulan = "11", tahun = "2025", nama_bulan = "November")
)
```

## Menyimpan package ke repository (Git/GitHub)

Agar mudah diinterpretasi ulang oleh tim lain, package ini disimpan sebagai
repository Git:

```bash
cd gcOperator
git init
git add .
git commit -m "Initial commit: gcOperator package for Station Operator"

# Hubungkan ke remote repository (GitHub/GitLab)
git remote add origin https://github.com/<organisasi>/gcOperator.git
git branch -M main
git push -u origin main
```

Setelah berada di repository, siapa pun di tim dapat menginstal langsung
dengan:

```r
# install.packages("devtools")
devtools::install_github("<organisasi>/gcOperator")
```

## Struktur folder

```
gcOperator/
├── DESCRIPTION          # metadata package
├── NAMESPACE            # daftar fungsi yang diexport
├── R/                    # source code fungsi
│   ├── record_session.R
│   ├── monitor_energy.R
│   ├── get_kpi.R
│   ├── manage_tariff.R
│   └── generate_report.R
├── tests/
│   └── testthat/
│       └── test-functions.R
└── README.md
```
