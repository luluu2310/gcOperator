#' Pantau Penggunaan Energi
#'
#' Meringkas dan (opsional) memvisualisasikan konsumsi energi dari log sesi
#' pengisian, dikelompokkan per stasiun atau per charger, dalam rentang
#' waktu tertentu. Digunakan Operator Stasiun untuk memantau beban energi
#' secara berkala (harian/mingguan/bulanan).
#'
#' @param log_df Data frame log sesi (lihat \code{record_session()}).
#' @param group_by Karakter, salah satu dari "stasiun_id" atau "charger_id".
#' @param periode Vektor tanggal panjang 2, mis. c("2025-11-01","2025-11-30").
#'   Jika NULL, semua data dipakai.
#' @param plot Logical. Jika TRUE, mengembalikan juga objek ggplot.
#'
#' @return List berisi \code{ringkasan} (data frame) dan \code{plot}
#'   (objek ggplot, jika \code{plot = TRUE}).
#' @export
monitor_energy <- function(log_df, group_by = c("stasiun_id", "charger_id"),
                            periode = NULL, plot = TRUE) {

  group_by <- match.arg(group_by)

  data_filtered <- log_df
  if (!is.null(periode)) {
    data_filtered <- log_df %>%
      dplyr::filter(
        as.Date(waktu_mulai) >= as.Date(periode[1]),
        as.Date(waktu_mulai) <= as.Date(periode[2])
      )
  }

  ringkasan <- data_filtered %>%
    dplyr::group_by(dplyr::across(dplyr::all_of(group_by))) %>%
    dplyr::summarise(
      total_sesi       = dplyr::n(),
      total_energi_kwh = sum(energi_kwh, na.rm = TRUE),
      rata_durasi_menit = mean(durasi_menit, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    dplyr::arrange(dplyr::desc(total_energi_kwh))

  hasil <- list(ringkasan = ringkasan)

  if (plot) {
    hasil$plot <- ggplot2::ggplot(
      ringkasan,
      ggplot2::aes(x = reorder(.data[[group_by]], total_energi_kwh), y = total_energi_kwh)
    ) +
      ggplot2::geom_col(fill = "#1f77b4") +
      ggplot2::coord_flip() +
      ggplot2::labs(
        title = paste("Konsumsi Energi per", group_by),
        x = NULL, y = "Total Energi (kWh)"
      ) +
      ggplot2::theme_minimal()
  }

  hasil
}
