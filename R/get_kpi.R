#' Hitung KPI Operasional Stasiun
#'
#' Menghitung indikator kinerja utama (Key Performance Indicators) yang
#' dipakai Operator Stasiun untuk laporan harian/mingguan/bulanan: tingkat
#' utilisasi charger, total energi tersalurkan, dan pendapatan.
#'
#' @param log_df Data frame log sesi (lihat \code{record_session()}).
#' @param jam_operasional Numerik. Jam operasional charger per hari (default 24).
#' @param tarif_per_kwh Numerik. Tarif per kWh dalam Rupiah (default 2500).
#'
#' @return Data frame KPI per stasiun: total_sesi, total_energi_kwh,
#'   pendapatan, dan utilisasi.
#' @export
get_kpi <- function(log_df, jam_operasional = 24, tarif_per_kwh = 2500) {

  log_df %>%
    dplyr::mutate(tanggal = as.Date(waktu_mulai)) %>%
    dplyr::group_by(stasiun_id) %>%
    dplyr::summarise(
      total_sesi        = dplyr::n(),
      total_energi_kwh  = sum(energi_kwh, na.rm = TRUE),
      total_jam_aktif   = sum(durasi_menit, na.rm = TRUE) / 60,
      jumlah_hari       = dplyr::n_distinct(tanggal),
      pendapatan        = total_energi_kwh * tarif_per_kwh,
      utilisasi         = round(total_jam_aktif / (jumlah_hari * jam_operasional), 3),
      .groups = "drop"
    ) %>%
    dplyr::select(stasiun_id, total_sesi, total_energi_kwh, pendapatan, utilisasi)
}
