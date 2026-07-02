#' Catat Sesi Pengisian Baru
#'
#' Fungsi ini dipanggil oleh sistem front-end/aplikasi setiap kali seorang
#' pengguna EV memulai atau mengakhiri sesi pengisian daya. Data yang masuk
#' divalidasi lalu disimpan ke dalam log sesi (data frame atau database).
#'
#' @param stasiun_id Karakter. ID stasiun, mis. "STA-01".
#' @param charger_id Karakter. ID charger di dalam stasiun tersebut.
#' @param user_id Karakter. ID pengguna EV.
#' @param waktu_mulai POSIXct. Waktu mulai pengisian.
#' @param waktu_selesai POSIXct. Waktu selesai pengisian.
#' @param energi_kwh Numerik. Jumlah energi yang disalurkan (kWh).
#' @param log_df Data frame log sesi yang sudah ada (default membuat baru).
#'
#' @return Data frame log sesi yang sudah diperbarui dengan baris baru.
#' @export
#'
#' @examples
#' log_awal <- record_session(
#'   stasiun_id = "STA-01", charger_id = "CHG-01A", user_id = "USR-1001",
#'   waktu_mulai = as.POSIXct("2025-11-01 08:00:00"),
#'   waktu_selesai = as.POSIXct("2025-11-01 08:45:00"),
#'   energi_kwh = 12.5
#' )
record_session <- function(stasiun_id, charger_id, user_id,
                            waktu_mulai, waktu_selesai, energi_kwh,
                            log_df = NULL) {

  # ---- Validasi input dasar ----
  if (energi_kwh <= 0) {
    stop("energi_kwh harus lebih besar dari 0")
  }
  if (waktu_selesai <= waktu_mulai) {
    stop("waktu_selesai harus setelah waktu_mulai")
  }

  durasi_menit <- as.numeric(difftime(waktu_selesai, waktu_mulai, units = "mins"))

  sesi_baru <- tibble::tibble(
    stasiun_id    = stasiun_id,
    charger_id    = charger_id,
    user_id       = user_id,
    waktu_mulai   = waktu_mulai,
    waktu_selesai = waktu_selesai,
    durasi_menit  = round(durasi_menit, 1),
    energi_kwh    = energi_kwh,
    status        = "selesai"
  )

  if (is.null(log_df)) {
    return(sesi_baru)
  }

  dplyr::bind_rows(log_df, sesi_baru)
}

