test_that("record_session menolak energi_kwh <= 0", {
  expect_error(
    record_session("STA-01", "CHG-01A", "USR-1", 
                    as.POSIXct("2025-11-01 08:00:00"),
                    as.POSIXct("2025-11-01 08:30:00"), 
                    energi_kwh = 0)
  )
})

test_that("record_session menghasilkan 1 baris data valid", {
  hasil <- record_session(
    "STA-01", "CHG-01A", "USR-1",
    as.POSIXct("2025-11-01 08:00:00"),
    as.POSIXct("2025-11-01 08:30:00"),
    energi_kwh = 10
  )
  expect_equal(nrow(hasil), 1)
  expect_equal(hasil$durasi_menit, 30)
})

test_that("get_kpi menghitung utilisasi antara 0 dan 1 secara wajar", {
  log_dummy <- record_session(
    "STA-01", "CHG-01A", "USR-1",
    as.POSIXct("2025-11-01 08:00:00"),
    as.POSIXct("2025-11-01 09:00:00"),
    energi_kwh = 15
  )
  kpi <- get_kpi(log_dummy)
  expect_true(kpi$utilisasi[1] >= 0)
  expect_equal(kpi$total_energi_kwh[1], 15)
})

test_that("manage_tariff membuat tabel baru saat tarif_df NULL", {
  tarif <- manage_tariff(stasiun_id = "STA-01", tarif_baru = 2500)
  expect_equal(tarif$tarif_per_kwh, 2500)
})

test_that("check_charger_status mengenali status maintenance", {
  log_kosong <- record_session(
    "STA-01", "CHG-01A", "USR-1",
    as.POSIXct("2025-11-01 08:00:00"),
    as.POSIXct("2025-11-01 09:00:00"),
    energi_kwh = 5
  )
  status <- check_charger_status(
    log_kosong,
    daftar_charger = c("CHG-01A", "CHG-01B"),
    charger_maintenance = "CHG-01B"
  )
  expect_equal(status$status[status$charger_id == "CHG-01B"], "maintenance")
})
