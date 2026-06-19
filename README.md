# Heart Failure Mortality Prediction — Logistic Regression

Statistical consulting project predicting in-hospital death for heart failure patients using multiple logistic regression, with model evaluation via 1,000 Monte Carlo simulations and Youden-index cutoff optimization.

**Course:** Statistical Consulting/Project (22718) — Faculty of Sciences, University of Lisbon (FCUL), 2025/2026
**Authors:** Ricardo Morais, Martim Diniz

## Overview

This project analyzes a clinical dataset of 299 heart failure patients to build a model that predicts the risk of death from variables available at admission (age, anemia, creatinine phosphokinase, diabetes, ejection fraction, high blood pressure, platelets, serum creatinine, serum sodium, sex, and smoking status). The `time` (follow-up) variable was excluded from modeling since it constitutes data leakage — it isn't known at admission.

**Key results:**

| Metric | Value |
|---|---|
| Mean AUC | 0.78 |
| Mean Accuracy | 72.70% |
| Mean Sensitivity | 71.40% |
| Mean Specificity | 73.30% |
| Mean NPV | 84.60% |
| Mean PPV | 55.60% |

Final model predictors (selected via backward stepwise AIC, final AIC = 312.05): age, anemia, creatinine phosphokinase, ejection fraction, high blood pressure, serum creatinine, serum sodium. Serum creatinine and age carry the largest standardized effect on death risk; ejection fraction and serum sodium are protective factors.

## Methodology

1. **Exploratory analysis** — Shapiro-Wilk normality tests, Spearman correlation, boxplots by outcome, and categorical outcome proportions.
2. **Model fitting** — Multiple logistic regression (binomial GLM) on the full predictor set, VIF check for multicollinearity (all VIF < 2), backward stepwise selection by AIC.
3. **Odds ratios** — Raw and standardized odds ratios (continuous predictors scaled) to allow direct comparison of effect sizes across variables on different units.
4. **Model evaluation** — 1,000 Monte Carlo simulations with stratified 70/30 train/test splits. In each iteration the model is refit on training data only, the optimal cutoff is chosen via the Youden index on the training ROC curve (blind to the test set), and performance metrics are computed on the held-out test set. The mean ROC curve and its 95% confidence band (2.5th/97.5th percentiles across simulations) are reported alongside the mean AUC.

See `report/` for the full write-up (methodology, figures, and clinical interpretation) in Portuguese and English.

## Repository structure

```
heart-failure-mortality-prediction/
├── data/
│   └── heart_failure_clinical_records.csv   # n = 299 patients, 13 variables
├── scripts/
│   └── analysis.R                            # Full analysis pipeline
├── report/
│   ├── report_PT.pdf                         # Original report (Portuguese)
│   └── report_EN.pdf                         # English translation
└── README.md
```

## Data

299 patients, 13 variables, no missing values. Variable descriptions:

| Variable | Description | Type |
|---|---|---|
| `age` | Age at admission (years) | Continuous |
| `anemia` | Anemia diagnosis | Binary (0/1) |
| `creatinine_phosphokinase` | CPK enzyme level (mcg/L) | Continuous |
| `diabetes` | Diabetes diagnosis | Binary (0/1) |
| `ejection_fraction` | % of blood leaving the heart per contraction | Continuous |
| `high_blood_pressure` | Hypertension diagnosis | Binary (0/1) |
| `platelets` | Platelet count (kiloplatelets/mL) | Continuous |
| `serum_creatinine` | Serum creatinine level (mg/dL) | Continuous |
| `serum_sodium` | Serum sodium level (mEq/L) | Continuous |
| `sex` | Sex (0 = female, 1 = male) | Binary |
| `smoking` | Smoking status | Binary (0/1) |
| `time` | Follow-up period (days) — *excluded from modeling, data leakage* | Continuous |
| `DEATH_EVENT` | Outcome — death during follow-up | Binary (0/1) |

This is the well-known heart failure clinical records dataset (Chicco & Jurman, 2020, *BMC Medical Informatics and Decision Making*), used here under the course's statistical consulting brief.

## Running the analysis

Requires R with the following packages: `readxl`, `dplyr`, `ggplot2`, `factoextra`, `car`, `caret`, `pROC`, `gtsummary`, `gridExtra`, `ggcorrplot`, `OptimalCutpoints`, `scales`.

```r
install.packages(c("dplyr", "ggplot2", "factoextra", "car", "caret", "pROC",
                    "gtsummary", "gridExtra", "ggcorrplot", "OptimalCutpoints"))
source("scripts/analysis.R")
```

The script expects to be run from the repository root, reading `data/heart_failure_clinical_records.csv`.

## Limitations & future work

- Sample size is modest (n = 299) and classes are imbalanced (68% survived vs. 32% died).
- Suggested next steps: external validation on a larger/independent sample, and class-balancing techniques (e.g., SMOTE) to improve minority-class detection.

## Notes

- Generative AI (Gemini) was used to support and validate reasoning during the original coursework, per the course report.
- All statistical results, figures, and tables were produced using R.

## License

Educational project. Dataset is publicly available; see citation above.
