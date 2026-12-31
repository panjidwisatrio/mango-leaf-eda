# ==============================================================
# Final Project Statistika - Visualisasi Data Daun Mangga
# Sumber : objek hasil analisis_data.R (tidak menghitung ulang apa pun)
# Output : gambar PNG di folder ../output/ untuk laporan
# Catatan: file ini berisi HINT saja; tulis kodenya di bawah tiap hint.
# ==============================================================


# --- LANGKAH 0: Ambil hasil analisis -----------------------------
# Hint: source("analisis_data.R") -> semua objek analisis tersedia di sini:
#       daun, model, daun_long, korelasi, model_berganda, pca.
# Hint: muat tidyverse (untuk ggplot2).
# Hint: dir.create("../output", showWarnings = FALSE)
# Hint: simpan tiap grafik ggplot dengan ggsave("../output/nama.png", width = 8, height = 5).
# Jebakan: kalau muncul "object 'model' not found", berarti analisis_data.R
#       belum membuat objek dengan nama itu (lihat daftar di kepala file itu).
source("analisis_data.R")
dir.create("../output", showWarnings = FALSE)
warna <- c("Arumanis" = "#1B6E8C", "Madu Keraton" = "#D9822B")


# ==============================================================
# CLO 3 - REGRESI (pakai objek: daun, model)
# ==============================================================

# --- 1. Scatter plot + garis regresi -----------------------------
# Hint: ggplot(daun, aes(x = Panjang_cm, y = Lebar_cm)) + geom_point()
# Hint: garis dari model: + geom_abline(intercept = coef(model)[1], slope = coef(model)[2])
# Hint (opsional): tulis persamaan dan R² di judul/subtitle,
#       R² diambil dari summary(model)$r.squared.
# Hint (opsional): aes(colour = Varietas) untuk melihat pola tiap varietas.
persamaan <- sprintf("Lebar = %.3f + %.3f × Panjang;  R² = %.3f",
                     coef(model)[1], coef(model)[2], summary(model)$r.squared)
persamaan <- gsub(".", ",", persamaan, fixed = TRUE)   # koma desimal

# Satu garis untuk seluruh data (model CLO 3)
p_regresi <- ggplot(daun, aes(x = Panjang_cm, y = Lebar_cm)) +
  geom_point(aes(colour = Varietas, shape = Varietas), alpha = 0.7, size = 2) +
  geom_abline(intercept = coef(model)[1], slope = coef(model)[2], linewidth = 1) +
  scale_colour_manual(values = warna) +
  labs(title = "Regresi lebar daun terhadap panjang daun", subtitle = persamaan,
       x = "Panjang daun (cm)", y = "Lebar daun (cm)") +
  theme_minimal(base_size = 13) + theme(legend.position = "bottom")
ggsave("../output/regresi_scatter.png", p_regresi, width = 8, height = 5, bg = "white")

# Pembanding: garis terpisah per varietas (garis putus-putus = model gabungan)
p_varietas <- ggplot(daun, aes(x = Panjang_cm, y = Lebar_cm, colour = Varietas)) +
  geom_point(aes(shape = Varietas), alpha = 0.5, size = 2) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = 1.1) +
  geom_abline(intercept = coef(model)[1], slope = coef(model)[2], linetype = "dashed") +
  scale_colour_manual(values = warna) +
  labs(title = "Garis regresi per varietas",
       subtitle = "Garis putus-putus: model gabungan",
       x = "Panjang daun (cm)", y = "Lebar daun (cm)") +
  theme_minimal(base_size = 13) + theme(legend.position = "bottom")
ggsave("../output/regresi_per_varietas.png", p_varietas, width = 8, height = 5, bg = "white")


# --- 2. Diagnostik residual --------------------------------------
# Hint: png("../output/residual.png"); par(mfrow = c(2, 2)); plot(model); dev.off()
# Pertanyaan: Residuals vs Fitted acak di sekitar 0? Q-Q plot lurus?
png("../output/residual.png", width = 1800, height = 1400, res = 180)
par(mfrow = c(2, 2))
plot(model, col = warna[as.character(daun$Varietas)], pch = 19, cex = 0.6)
dev.off()


# ==============================================================
# CLO 4 - EDA (pakai objek: daun_long, daun, korelasi, pca)
# ==============================================================

# --- 3. Histogram dan distribusi ---------------------------------
# Hint: ggplot(daun_long, aes(nilai, fill = Varietas)) + geom_histogram()
#       + facet_wrap(~ variabel, scales = "free")
# Hint: position = "identity", alpha = 0.5 agar histogram bertumpuk.
# Pertanyaan: simetris atau menceng? unimodal?


# --- 4. Boxplot per varietas -------------------------------------
# Hint: ggplot(daun_long, aes(Varietas, nilai)) + geom_boxplot() + facet_wrap(~ variabel)
# Pertanyaan: cocokkan outlier di grafik dengan outlier dari LANGKAH 8 analisis.


# --- 5. Scatter plot antar-variabel ------------------------------
# Hint: pairs(daun[c("Panjang_cm", "Lebar_cm", "Rasio_PL", "Luas_cm2")],
#             col = daun$Varietas)


# --- 6. Heatmap matriks korelasi ---------------------------------
# Hint: ubah korelasi ke format panjang:
#       as.data.frame(korelasi) |> rownames_to_column("x") |> pivot_longer(-x, names_to = "y", values_to = "r")
# Hint: geom_tile(aes(x, y, fill = r)) + geom_text(aes(label = round(r, 2)))
# Hint: scale_fill_gradient2(limits = c(-1, 1)) supaya 0 di tengah.


# --- 7 (opsional). Regresi berganda dan PCA ----------------------
# Hint: garis per varietas dari model_berganda: simpan predict(model_berganda)
#       ke kolom baru di daun, lalu geom_line(aes(y = prediksi, colour = Varietas)).
# Hint: PCA: biplot(pca), atau ggplot dari as_tibble(pca$x) berwarna Varietas.
