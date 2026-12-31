# ==============================================================
# Final Project Statistika - Analisis Data Daun Mangga
# Data   : ../input/data_daun_mangga.csv (200 baris)
#          kolom: No, Varietas, Panjang_cm, Lebar_cm, Rasio_PL, Luas_cm2, Sumber
# Isi    : CLO 3 (regresi linier) dan CLO 4 (deskriptif + multivariabel)
# Catatan: file ini berisi HINT saja; tulis kodenya di bawah tiap hint.
# PENTING: visualisasi.R memanggil file ini dengan source() dan memakai
#          objek hasilnya. Simpan hasil dengan NAMA PERSIS seperti ini:
#            daun          data frame hasil import (Varietas = factor)
#            model         model regresi CLO 3 (lm)
#            daun_long     data format panjang untuk 4 variabel numerik
#            korelasi      matriks korelasi Pearson (cor)
#            model_berganda  model regresi berganda CLO 4
#            pca           hasil prcomp (opsional)
# ==============================================================


# --- LANGKAH 0: Persiapan ----------------------------------------
# Hint: muat paket tidyverse.
# Hint: Session > Set Working Directory > To Source File Location.
library(tidyverse)


# --- LANGKAH 1: Import dan kenali data ---------------------------
# Hint: read.csv("../input/data_daun_mangga.csv"), simpan ke variabel daun.
# Hint: ubah Varietas jadi factor dengan as.factor().
# Hint: cek dengan head(), str(), summary(), table(daun$Varietas).
# Pertanyaan: ada NA? Semua kolom ukuran bertipe num?
daun <- read.csv("../input/data_daun_mangga.csv")
daun$Varietas <- as.factor(daun$Varietas)

head(daun)
str(daun)
summary(daun)
table(daun$Varietas)
sum(is.na(daun))          # 0 = tidak ada data hilang


# ==============================================================
# CLO 3 - REGRESI LINIER SEDERHANA (Section 2 bagian A)
# ==============================================================

# --- LANGKAH 2: Pilih x dan y ------------------------------------
# Hint: pilih dua variabel skala rasio yang DIUKUR langsung,
#       mis. x = Panjang_cm, y = Lebar_cm. Tulis alasannya.
# Jebakan: jangan pakai Luas_cm2 atau Rasio_PL sebagai pasangan
#       Panjang/Lebar, karena keduanya dihitung dari Panjang dan Lebar.
# x = Panjang_cm, y = Lebar_cm: keduanya skala rasio dan diukur langsung.
summary(daun[c("Panjang_cm", "Lebar_cm")])
sapply(daun[c("Panjang_cm", "Lebar_cm")], sd)


# --- LANGKAH 3: Korelasi -----------------------------------------
# Hint: cor(x, y) untuk r, lalu cor.test(x, y) untuk uji signifikansi.
# Pertanyaan: arah (+/-) dan kekuatannya bagaimana? (lihat catatan W10)
cor(daun$Panjang_cm, daun$Lebar_cm)
cor.test(daun$Panjang_cm, daun$Lebar_cm)


# --- LANGKAH 4: Model regresi ------------------------------------
# Hint: model <- lm(y ~ x, data = daun); coef(model).   -> objek: model
# Hint: tulis persamaannya: y_topi = b0 + b1 * x.
# Hint: tafsirkan b1 ("tiap +1 cm panjang, lebar naik ... cm") dan b0
#       (apakah x = 0 masuk akal untuk daun?).
model <- lm(Lebar_cm ~ Panjang_cm, data = daun)
coef(model)


# --- LANGKAH 5: Ringkasan dan uji signifikansi -------------------
# Hint: summary(model) -> baca Estimate, Std. Error, t value, Pr(>|t|),
#       Residual standard error, R-squared, F-statistic.
# Hint: H0: b1 = 0 vs H1: b1 != 0, alpha = 0.05. Tolak H0 kalau p < alpha.
# Hint: cek R-squared = r^2 dan F = t^2 (untuk regresi sederhana).
# Hint: confint(model) untuk selang kepercayaan koefisien.
summary(model)
confint(model)

# Cek: R-squared = r^2 dan F = t^2
cor(daun$Panjang_cm, daun$Lebar_cm)^2
summary(model)$coefficients["Panjang_cm", "t value"]^2


# --- LANGKAH 6: Cek asumsi residual ------------------------------
# Hint: residuals(model) -> rata-rata harus ~0.
# Hint: shapiro.test(residuals(model)) untuk normalitas.
# Hint: plot residual vs fitted dibuat di visualisasi.R (memakai objek model).
mean(residuals(model))
shapiro.test(residuals(model))

# Rata-rata residual per varietas: kalau jauh dari 0, varietas ikut
# memengaruhi lebar dan belum tertangkap oleh model ini.
tapply(residuals(model), daun$Varietas, mean)
table(daun$Varietas, residuals(model) > 0)   # TRUE = titik di atas garis

aggregate(cbind(Panjang_cm, Lebar_cm) ~ Varietas, data = daun, FUN = mean)

# Pembanding: regresi yang sama, dihitung terpisah untuk tiap varietas
for (v in levels(daun$Varietas)) {
  m <- lm(Lebar_cm ~ Panjang_cm, data = subset(daun, Varietas == v))
  cat("\n", v, "\n")
  print(c(coef(m), R2 = summary(m)$r.squared, RSE = summary(m)$sigma,
          p = summary(m)$coefficients["Panjang_cm", "Pr(>|t|)"]))
}


# --- LANGKAH 7: Prediksi -----------------------------------------
# Hint: predict(model, newdata = data.frame(Panjang_cm = ...), interval = "prediction")
# Jebakan: prediksi hanya di dalam range(x), jangan ekstrapolasi.
range(daun$Panjang_cm)
daun_baru <- data.frame(Panjang_cm = c(15, 18, 21))
cbind(daun_baru, predict(model, newdata = daun_baru, interval = "confidence"))
cbind(daun_baru, predict(model, newdata = daun_baru, interval = "prediction"))


# ==============================================================
# CLO 4 - EDA DAN MULTIVARIABEL (Section 2 bagian B)
# ==============================================================

# --- LANGKAH 8: Statistik deskriptif per varietas ----------------
# Hint: group_by(Varietas) |> summarise(mean, sd, min, median, max, ...)
#       untuk Panjang_cm, Lebar_cm, Rasio_PL, Luas_cm2.
# Hint: tambahkan kuartil (quantile), IQR, dan CV = sd / mean * 100.
# Hint: cari outlier dengan aturan Q1 - 1.5*IQR dan Q3 + 1.5*IQR.
# Hint: siapkan data format panjang untuk grafik:
#       daun_long <- pivot_longer(daun, c(Panjang_cm, Lebar_cm, Rasio_PL, Luas_cm2),
#                                 names_to = "variabel", values_to = "nilai")


# --- LANGKAH 9: Matriks korelasi ---------------------------------
# Hint: korelasi <- cor() pada 4 kolom numerik (Pearson)   -> objek: korelasi
# Hint: bandingkan dengan method = "spearman".


# --- LANGKAH 10: Perbandingan antar varietas ---------------------
# Hint: t.test(Panjang_cm ~ Varietas, data = daun), ulangi untuk tiap variabel.
# Pertanyaan: variabel mana yang paling membedakan kedua varietas?


# --- LANGKAH 11: Regresi berganda --------------------------------
# Hint: model_berganda <- lm(Lebar_cm ~ Panjang_cm + Varietas, data = daun)
# Hint: bandingkan dengan model CLO 3 lewat anova(model, model_berganda)
#       dan Adjusted R-squared. Apakah varietas menambah daya jelas?


# --- LANGKAH 12 (opsional): PCA ----------------------------------
# Hint: pca <- prcomp(daun[c("Panjang_cm", "Lebar_cm", "Rasio_PL")], scale. = TRUE)
# Hint: summary() untuk proporsi varians, $rotation untuk loading.
