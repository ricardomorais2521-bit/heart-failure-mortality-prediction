# ==============================================================================
# Heart Failure Mortality Prediction — Logistic Regression
# Statistical Consulting (22718), FCUL, 2025/2026
# Authors: Ricardo Morais, Martim Diniz
# ==============================================================================
#
# Note: this script reproduces the original project code, with two bug fixes
# relative to the version submitted for the course (variable assignments that
# were missing in the exploratory plots, and a stray pipe operator before a
# gtsummary call). The statistical methodology and results are unchanged.

rm(list = ls())

library(readxl)

# Set this to the location of the CSV/Excel file on your machine, e.g.:
# dados <- read_excel("data/heart_failure_clinical_records.xlsx")
dados <- read.csv("data/heart_failure_clinical_records.csv")

# install.packages(c("dplyr", "ggcorrplot", "ggplot2", "factoextra", "car",
#                     "caret", "pROC", "gtsummary", "gridExtra", "OptimalCutpoints"))
library(OptimalCutpoints)
library(dplyr)
library(ggplot2)
library(factoextra)
library(car)
library(caret)
library(pROC)
library(gtsummary)
library(gridExtra)
library(ggcorrplot)

dados$DEATH_EVENT <- as.factor(dados$DEATH_EVENT)
dados$anemia <- as.factor(dados$anemia)
dados$diabetes <- as.factor(dados$diabetes)
dados$high_blood_pressure <- as.factor(dados$high_blood_pressure)
dados$sex <- as.factor(dados$sex)
dados$smoking <- as.factor(dados$smoking)

obito <- factor(dados$DEATH_EVENT,
                levels = c(0, 1),
                labels = c("Sobreviveu", "Faleceu"))

# ==============================================================================
# 1. Exploratory Analysis
# ==============================================================================

by(dados, dados$DEATH_EVENT, summary)

cores_grafico <- c("Sobreviveu" = "steelblue", "Faleceu" = "tomato")

tema <- theme_minimal() +
  theme(
    legend.position = "none",
    plot.title = element_text(face = "bold", size = 11, hjust = 0),
    plot.subtitle = element_text(size = 9, color = "gray40", margin = margin(b = 10)),
    axis.title.x = element_text(size = 9, face = "bold", margin = margin(t = 8)),
    axis.title.y = element_blank(),
    axis.text.y = element_text(face = "bold", size = 10, color = "black"),
    panel.grid.major.y = element_blank(),
    panel.grid.minor.x = element_blank()
  )

# --- Continuous variables ---------------------------------------------------

# Age
g_idade <- ggplot(dados, aes(y = obito, x = age, fill = obito)) +
  geom_boxplot(alpha = 0.8, outlier.shape = 21, outlier.fill = "black") +
  scale_fill_manual(values = cores_grafico) +
  labs(
    title = "Idade dos Pacientes",
    subtitle = "Distribuição etária à data de admissão",
    x = "Anos"
  ) + tema

# Ejection Fraction
g_fracao <- ggplot(dados, aes(y = obito, x = ejection_fraction, fill = obito)) +
  geom_boxplot(alpha = 0.8, outlier.shape = 21, outlier.fill = "black") +
  scale_fill_manual(values = cores_grafico) +
  labs(
    title = "Fração de Ejeção",
    subtitle = "Eficiência de bombeamento ventricular",
    x = "Percentagem (%)"
  ) + tema

# Serum Sodium
g_sodio <- ggplot(dados, aes(y = obito, x = serum_sodium, fill = obito)) +
  geom_boxplot(alpha = 0.8, outlier.shape = 21, outlier.fill = "black") +
  scale_fill_manual(values = cores_grafico) +
  labs(
    title = "Sódio Sérico",
    subtitle = "Níveis de sódio no sangue (risco de hiponatremia)",
    x = "mEq/L"
  ) + tema

# Serum Creatinine
g_creatinina <- ggplot(dados, aes(y = obito, x = serum_creatinine, fill = obito)) +
  geom_boxplot(alpha = 0.8, outlier.shape = 21, outlier.fill = "black") +
  scale_fill_manual(values = cores_grafico) +
  labs(
    title = "Creatinina Sérica",
    subtitle = "Marcador de função e falência renal",
    x = "mg/dL"
  ) + tema

# Creatinine Phosphokinase (CPK)
g_cpk <- ggplot(dados, aes(y = obito, x = creatinine_phosphokinase, fill = obito)) +
  geom_boxplot(alpha = 0.8, outlier.shape = 21, outlier.fill = "black") +
  scale_fill_manual(values = cores_grafico) +
  labs(
    title = "Creatinina Fosfoquinase (CPK)",
    subtitle = "Enzima indicadora de lesão muscular/cardíaca",
    x = "mcg/L"
  ) + tema

# Platelets
g_plaquetas <- ggplot(dados, aes(y = obito, x = platelets, fill = obito)) +
  geom_boxplot(alpha = 0.8, outlier.shape = 21, outlier.fill = "black") +
  scale_fill_manual(values = cores_grafico) +
  labs(
    title = "Contagem de Plaquetas",
    subtitle = "Volume plaquetário no sangue",
    x = "kiloplaquetas/mL"
  ) + tema

# --- Categorical variables --------------------------------------------------

# Anemia
g_anemia <- ggplot(dados, aes(x = factor(anemia, levels = c(0, 1), labels = c("Não", "Sim")), fill = obito)) +
  geom_bar(position = "fill", alpha = 0.8, color = "black", width = 0.6) +
  scale_fill_manual(values = cores_grafico) +
  scale_y_continuous(labels = scales::percent_format()) +
  labs(title = "Proporção de Sobrevivência por Anemia",
       y = "Proporção", x = "Diagnóstico de Anemia", fill = "Desfecho") +
  tema

# Diabetes
g_diabetes <- ggplot(dados, aes(x = factor(diabetes, levels = c(0, 1), labels = c("Não", "Sim")), fill = obito)) +
  geom_bar(position = "fill", alpha = 0.8, color = "black", width = 0.6) +
  scale_fill_manual(values = cores_grafico) +
  scale_y_continuous(labels = scales::percent_format()) +
  labs(title = "Proporção de Sobrevivência por Diabetes",
       y = "Proporção", x = "Diagnóstico de Diabetes", fill = "Desfecho") +
  tema

# High Blood Pressure
g_hbp <- ggplot(dados, aes(x = factor(high_blood_pressure, levels = c(0, 1), labels = c("Não", "Sim")), fill = obito)) +
  geom_bar(position = "fill", alpha = 0.8, color = "black", width = 0.6) +
  scale_fill_manual(values = cores_grafico) +
  scale_y_continuous(labels = scales::percent_format()) +
  labs(title = "Proporção de Sobrevivência por Hipertensão",
       y = "Proporção", x = "Diagnóstico de Hipertensão", fill = "Desfecho") +
  tema

# Sex
g_sexo <- ggplot(dados, aes(x = factor(sex, levels = c(0, 1), labels = c("Mulher", "Homem")), fill = obito)) +
  geom_bar(position = "fill", alpha = 0.8, color = "black", width = 0.6) +
  scale_fill_manual(values = cores_grafico) +
  scale_y_continuous(labels = scales::percent_format()) +
  labs(title = "Proporção de Sobrevivência por Sexo",
       y = "Proporção", x = "Sexo do Paciente", fill = "Desfecho") +
  tema

# Smoking
g_fumo <- ggplot(dados, aes(x = factor(smoking, levels = c(0, 1), labels = c("Não", "Sim")), fill = obito)) +
  geom_bar(position = "fill", alpha = 0.8, color = "black", width = 0.6) +
  scale_fill_manual(values = cores_grafico) +
  scale_y_continuous(labels = scales::percent_format()) +
  labs(title = "Proporção de Sobrevivência por Hábitos Tabágicos",
       y = "Proporção", x = "Fumador", fill = "Desfecho") +
  tema

# --- Outlier screening -------------------------------------------------------

out_sev <- function(x) {
  q1 <- quantile(x, 0.25, na.rm = TRUE)
  q3 <- quantile(x, 0.75, na.rm = TRUE)
  iqr <- q3 - q1
  limite_inferior <- q1 - 3 * iqr
  limite_superior <- q3 + 3 * iqr
  return(x < limite_inferior | x > limite_superior)
}

vars_cont <- c("age", "creatinine_phosphokinase", "ejection_fraction",
               "platelets", "serum_creatinine", "serum_sodium")

matriz_out_sev <- sapply(dados[vars_cont], out_sev)
linhas_para_remover <- rowSums(matriz_out_sev) > 0
sum(linhas_para_remover)
# 37 severe outliers (kept in the analysis; see report for justification)

# --- Normality tests ---------------------------------------------------------

shapiro.test(dados$age)
shapiro.test(dados$creatinine_phosphokinase)
shapiro.test(dados$ejection_fraction)
shapiro.test(dados$platelets)
shapiro.test(dados$serum_creatinine)
shapiro.test(dados$serum_sodium)

# --- Descriptive summary table -----------------------------------------------

tabela_1a <- dados %>%
  select(-time) %>%
  tbl_summary(
    by = DEATH_EVENT,
    statistic = list(
      all_continuous() ~ "{median} ({p25}, {p75})",
      all_categorical() ~ "{n} ({p}%)"
    ),
    missing = "no"
  )
tabela_1a

grid.arrange(g_idade, g_fracao, g_sodio,
             g_creatinina, g_cpk, g_plaquetas,
             ncol = 3, nrow = 2,
             top = "Análise de Distribuição: Variáveis Contínuas (Boxplots)")

grid.arrange(g_anemia, g_diabetes, g_hbp,
             g_sexo, g_fumo,
             ncol = 3, nrow = 2,
             top = "Proporção de Mortalidade: Variáveis Categóricas")

# ==============================================================================
# 2. Logistic Regression Model
# ==============================================================================

# 2.a) Train/test split
index_treino <- createDataPartition(dados$DEATH_EVENT, p = 0.7, list = FALSE)
treino <- dados[index_treino, ]
teste <- dados[-index_treino, ]

# Multiple logistic regression model (time excluded — data leakage)
modelo_log <- glm(DEATH_EVENT ~ . - time,
                   family = "binomial", data = treino)

# Multicollinearity check (VIF)
vif(modelo_log)

# 2.b) Backward stepwise selection (AIC)
summary(modelo_log)

modelo_log_step <- step(modelo_log, direction = "backward")

modelo_final <- glm(DEATH_EVENT ~ age + anemia + creatinine_phosphokinase +
                       ejection_fraction + high_blood_pressure +
                       serum_creatinine + serum_sodium,
                     family = "binomial",
                     data = treino)

# 2.c) Odds Ratios

or <- exp(coef(modelo_final))
print(round(sort(or, decreasing = TRUE), 2))

# Standardized Odds Ratios
dados_z <- dados
dados_z[vars_cont] <- scale(dados_z[vars_cont])
modelo_z <- glm(formula(modelo_final), family = "binomial", data = dados_z)
or_padronizados <- exp(coef(modelo_z))
print(round(sort(or_padronizados, decreasing = TRUE), 2))

# ==============================================================================
# 3. Model Evaluation — 1000 Monte Carlo Simulations (Youden Index cutoff)
# ==============================================================================

n_sim <- 1000
matriz_acumulada <- matrix(0, nrow = 2, ncol = 2,
                            dimnames = list(Prediction = c("0", "1"), Reference = c("0", "1")))
matriz_acumulada <- as.table(matriz_acumulada)
resultados_auc <- numeric(n_sim)
resultados_acc <- numeric(n_sim)
resultados_sens <- numeric(n_sim)
resultados_spec <- numeric(n_sim)
resultados_prec <- numeric(n_sim)
lista_rocs <- list()
formula_mc <- formula(modelo_final)

for (i in 1:n_sim) {
  idx <- createDataPartition(dados$DEATH_EVENT, p = 0.7, list = FALSE)
  treino_i <- dados[idx, ]
  teste_i <- dados[-idx, ]
  modelo_i <- glm(formula_mc, family = "binomial", data = treino_i)
  probs_treino_i <- predict(modelo_i, newdata = treino_i, type = "response")
  roc_treino_i <- roc(treino_i$DEATH_EVENT, probs_treino_i, quiet = TRUE)
  limiar_youden_i <- as.numeric(coords(roc_treino_i, "best", ret = "threshold", best.method = "youden")$threshold)[1]
  probs_i <- predict(modelo_i, newdata = teste_i, type = "response")
  preds_i <- factor(ifelse(probs_i > limiar_youden_i, "1", "0"), levels = c("0", "1"))
  mc <- confusionMatrix(preds_i, teste_i$DEATH_EVENT, positive = "1")
  matriz_acumulada <- matriz_acumulada + mc$table
  resultados_acc[i] <- mc$overall["Accuracy"]
  resultados_sens[i] <- mc$byClass["Sensitivity"]
  resultados_spec[i] <- mc$byClass["Specificity"]
  resultados_prec[i] <- mc$byClass["Pos Pred Value"]
  roc_i <- roc(teste_i$DEATH_EVENT, probs_i, quiet = TRUE)
  resultados_auc[i] <- as.numeric(auc(roc_i))
  lista_rocs[[i]] <- roc_i
}

# --- Mean ROC curve with 95% CI ----------------------------------------------

grelha_fpr <- seq(0, 1, by = 0.01)
matriz_sens <- matrix(NA, nrow = n_sim, ncol = length(grelha_fpr))

for (i in 1:n_sim) {
  fpr_val <- 1 - lista_rocs[[i]]$specificities
  tpr_val <- lista_rocs[[i]]$sensitivities
  matriz_sens[i, ] <- approx(x = fpr_val, y = tpr_val, xout = grelha_fpr, ties = mean, rule = 2)$y
}

sens_media <- colMeans(matriz_sens, na.rm = TRUE)
ic_inferior <- apply(matriz_sens, 2, quantile, probs = 0.025, na.rm = TRUE)
ic_superior <- apply(matriz_sens, 2, quantile, probs = 0.975, na.rm = TRUE)
ic_inferior[ic_inferior < 0] <- 0
ic_superior[ic_superior > 1] <- 1

# --- Aggregated results -------------------------------------------------------

matriz_media_tabela <- as.table(round(matriz_acumulada / n_sim))
output_matriz_final <- confusionMatrix(matriz_media_tabela, positive = "1")
print(output_matriz_final)

cat("\nAUC Médio (Área sob a Curva ROC):", round(mean(resultados_auc, na.rm = TRUE), 2), "\n\n")

# --- Mean ROC plot -------------------------------------------------------------

par(mfrow = c(1, 1))
par(pty = "s")
plot(1, 1, type = "n",
     xlim = c(0, 1), ylim = c(0, 1),
     xlab = "1 - Especificidade (Taxa de Falsos Positivos)",
     ylab = "Sensibilidade (Taxa de Verdadeiros Positivos)",
     main = "Curva ROC Média")
grid(col = "lightgray", lty = "dotted")
polygon(c(grelha_fpr, rev(grelha_fpr)), c(ic_inferior, rev(ic_superior)),
        col = rgb(196 / 255, 78 / 255, 82 / 255, alpha = 0.2), border = NA)
lines(grelha_fpr, sens_media, col = "tomato", lwd = 3)
abline(a = 0, b = 1, lty = 2, col = "gray")
legend("bottomright", legend = paste0("AUC Médio = ", round(mean(resultados_auc, na.rm = TRUE), 2)),
       bty = "n", cex = 1.1, text.font = 2)
