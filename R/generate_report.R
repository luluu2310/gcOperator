#' Generate Laporan Operasional Otomatis
#'
#' Wrapper yang memanggil template R Markdown (\code{laporan_bulanan_greencharge.Rmd})
#' untuk menghasilkan laporan operasional otomatis dalam format HTML/PDF,
#' berdasarkan data KPI yang dihitung Operator Stasiun.
#'
#' @param rmd_path Path ke file template R Markdown.
#' @param output_format Karakter, "html_document" atau "pdf_document".
#' @param params_list List parameter yang diteruskan ke template (bulan, tahun,
#'   nama_bulan, data_path, target_utilisasi).
#' @param output_dir Folder tempat menyimpan hasil laporan.
#'
#' @return Path file laporan yang dihasilkan (invisibly).
#' @export
generate_operational_report <- function(rmd_path = "laporan_bulanan_greencharge.Rmd",
                                         output_format = "html_document",
                                         params_list = list(),
                                         output_dir = "output") {

  if (!dir.exists(output_dir)) dir.create(output_dir, recursive = TRUE)

  hasil <- rmarkdown::render(
    input = rmd_path,
    output_format = output_format,
    output_dir = output_dir,
    params = params_list,
    envir = new.env()
  )

  message("Laporan berhasil dibuat: ", hasil)
  invisible(hasil)
}
