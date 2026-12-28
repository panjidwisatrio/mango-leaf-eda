# ==============================================================
# Final Project Statistika - Simulasi Data Daun Mangga
# Membuat 194 sampel SIMULASI (97 per varietas) dari 6 daun yang
# diukur langsung, lalu menyimpan semuanya ke ../input/data_daun_mangga.xlsx.
# Juga disimpan sebagai ../input/data_daun_mangga.csv.
# Kolom Sumber membedakan "Observasi" (diukur) dan "Simulasi".
#
# Metode: normal bivariat per varietas (paket MASS, bawaan R)
#   - mean    : rata-rata 6 daun observasi per varietas
#   - sd      : CV 10% dari mean (3 daun terlalu sedikit untuk sd yang stabil)
#   - korelasi: 0,6 antara panjang dan lebar
# Seed tetap supaya hasilnya bisa diulang persis.
# ==============================================================

library(tidyverse)
library(readxl)
library(writexl)   # install.packages("writexl") kalau belum ada

set.seed(2025)
n_sim  <- 97       # per varietas -> 6 + 2 x 97 = 200
cv     <- 0.10
rho    <- 0.6

observasi <- tribble(
  ~Varietas,      ~Panjang_cm, ~Lebar_cm,
  "Madu Keraton", 17.5,        4.0,
  "Madu Keraton", 15.3,        3.5,
  "Madu Keraton", 16.8,        4.0,
  "Arumanis",     18.0,        5.5,
  "Arumanis",     21.0,        6.0,
  "Arumanis",     17.9,        5.5
) |> mutate(Sumber = "Observasi")

simulasi <- observasi |>
  group_by(Varietas) |>
  group_modify(function(d, key) {
    mu  <- c(mean(d$Panjang_cm), mean(d$Lebar_cm))
    sdv <- cv * mu
    sigma <- diag(sdv) %*% matrix(c(1, rho, rho, 1), 2) %*% diag(sdv)
    x <- MASS::mvrnorm(n_sim, mu, sigma)
    tibble(Panjang_cm = round(x[, 1], 1), Lebar_cm = round(x[, 2], 1))
  }) |>
  ungroup() |>
  mutate(Sumber = "Simulasi")

# Variabel turunan (luas: Araujo dkk., 2005; k = 0,76 nilai tengah 0,74-0,78)
daun <- bind_rows(observasi, simulasi) |>
  mutate(No = row_number(), .before = 1) |>
  mutate(
    Rasio_PL = round(Panjang_cm / Lebar_cm, 2),
    Luas_cm2 = round(0.76 * Panjang_cm * Lebar_cm, 1)
  ) |>
  relocate(Sumber, .after = last_col())

stopifnot(nrow(daun) == 200, all(daun$Panjang_cm > 0), all(daun$Lebar_cm > 0))
count(daun, Varietas, Sumber)

write_xlsx(list(data = daun), "../input/data_daun_mangga.xlsx")
write.csv(daun, "../input/data_daun_mangga.csv", row.names = FALSE)
