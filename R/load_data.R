load_ab_data <- function() {
  readr::read_csv(
    here::here("data", "raw", "marketing_AB.csv"),
    show_col_types = FALSE
  ) |>
    janitor::clean_names() |>
    dplyr::select(-x1) |>                      # drop the row-index column
    dplyr::mutate(
      test_group = factor(test_group, levels = c("psa", "ad"))  # control first
    )
}