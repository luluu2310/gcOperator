#' Kelola Tarif Pengisian
#'
#' Memperbarui tarif per kWh untuk satu atau beberapa stasiun. Dipakai
#' Operator Stasiun saat ada penyesuaian harga (mis. tarif jam sibuk/off-peak).
#'
#' @param tarif_df Data frame tarif saat ini dengan kolom \code{stasiun_id}
#'   dan \code{tarif_per_kwh}. Jika NULL, membuat tabel tarif baru.
#' @param stasiun_id Karakter. ID stasiun yang tarifnya diubah.
#' @param tarif_baru Numerik. Tarif baru per kWh (Rupiah).
#'
#' @return Data frame tarif yang sudah diperbarui.
#' @export
manage_tariff <- function(tarif_df = NULL, stasiun_id, tarif_baru) {

  if (tarif_baru <= 0) stop("tarif_baru harus lebih besar dari 0")

  if (is.null(tarif_df)) {
    return(tibble::tibble(stasiun_id = stasiun_id, tarif_per_kwh = tarif_baru,
                           diperbarui_pada = Sys.time()))
  }

  if (stasiun_id %in% tarif_df$stasiun_id) {
    tarif_df <- tarif_df %>%
      dplyr::mutate(
        tarif_per_kwh = dplyr::if_else(stasiun_id == !!stasiun_id, tarif_baru, tarif_per_kwh),
        diperbarui_pada = dplyr::if_else(stasiun_id == !!stasiun_id, Sys.time(), diperbarui_pada)
      )
  } else {
    tarif_df <- dplyr::bind_rows(
      tarif_df,
      tibble::tibble(stasiun_id = stasiun_id, tarif_per_kwh = tarif_baru,
                      diperbarui_pada = Sys.time())
    )
  }

  tarif_df
}


#' Cek Status Ketersediaan Charger
#'
#' Mengembalikan status terkini tiap charger (available / in_use /
#' maintenance) berdasarkan sesi yang sedang berjalan pada log.
#'
#' @param log_df Data frame log sesi (lihat \code{record_session()}).
#' @param daftar_charger Vektor karakter berisi semua charger_id yang terdaftar
#'   di stasiun (termasuk yang belum pernah dipakai).
#' @param charger_maintenance Vektor karakter charger_id yang sedang maintenance.
#'
#' @return Data frame status tiap charger.
#' @export
check_charger_status <- function(log_df, daftar_charger, charger_maintenance = character(0)) {

  sedang_aktif <- log_df %>%
    dplyr::filter(status == "berjalan" | is.na(waktu_selesai)) %>%
    dplyr::pull(charger_id) %>%
    unique()

  tibble::tibble(charger_id = daftar_charger) %>%
    dplyr::mutate(
      status = dplyr::case_when(
        charger_id %in% charger_maintenance ~ "maintenance",
        charger_id %in% sedang_aktif        ~ "in_use",
        TRUE                                 ~ "available"
      )
    )
}
