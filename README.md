# UK Road Accident Time-Series Forecasting

Forecasting total UK road accidents using **STL decomposition**, **Box-Cox transformation**, and **ARIMA modelling** in R, applied to a real UK accident dataset.

Built as the capstone project for the Statistical Forecasting course — Predictive Analytics (Sem 2), Conestoga College.

---

## Objective

Analyse trends and seasonality in UK road accident data, apply appropriate transformations, and compare the forecasting accuracy of Naive, Seasonal Naive, and ARIMA models across a held-out test set.

---

## Dataset

**File:** `data/accident_UK.csv` (included in repo)

| Variable | Description |
|---|---|
| `Date` | Date of observation (DD/MM/YYYY) |
| `Total_Accident` | Total road accidents recorded |

- Time series split: training set (pre-2017) / test set (2017 onwards)

---

## Methodology

### 1. Time series visualisation
Time plot and ACF plot to identify trend, seasonality, and autocorrelation structure.

### 2. STL decomposition
Seasonal and Trend decomposition using Loess to separate trend, seasonality, and remainder components:

```r
accident_ts %>%
  model(STL(Total_Accident ~ season(window = "periodic"))) %>%
  components() %>%
  autoplot()
```

### 3. Box-Cox transformation
Guerrero method used to select optimal lambda and stabilise variance:

```r
accident_ts %>%
  features(Total_Accident, features = guerrero) %>%
  pull(lambda_guerrero) -> lambda_value
```

### 4. Train / test split
- Training: all data before 2017
- Test: 2017 onwards (1-year forecast horizon)

### 5. Model comparison

| Model | Description |
|---|---|
| Naive | Last observed value carried forward |
| Seasonal Naive | Last observed seasonal value carried forward |
| ARIMA | Auto-selected ARIMA via `fpp3::ARIMA()` |

Accuracy evaluated on the test set using RMSE and MAE.

### 6. Residual diagnostics
`gg_tsresiduals()` used to check for remaining autocorrelation and normality in model residuals.

---

## Key Findings

- Clear **seasonal pattern** visible in the accident data — higher accidents in certain months
- **Box-Cox transformation** (lambda ≠ 1) helped stabilise variance before modelling
- **ARIMA** outperformed both Naive benchmarks on the test set
- Residual plots for ARIMA showed no significant autocorrelation remaining, confirming a good model fit

---

## Repo Structure

```
uk-accident-forecasting/
│
├── README.md
├── .gitignore
│
├── analysis/
│   └── project_main.R          # Full forecasting pipeline
│
├── data/
│   └── accident_UK.csv         # UK road accident dataset
│
├── labs/                       # Supporting skill labs
│   ├── lab01_time_series_intro.R     # tsibble, time plots, industry jobs data
│   ├── lab02_stl_decomposition.R     # STL decomposition on food prices
│   ├── lab03_benchmark_forecasts.R   # Mean, Naive, Seasonal Naive forecasts
│   ├── lab04_train_test_split.R      # Train/test on GAFA stock data
│   ├── lab05_acf_stationarity.R      # ACF plots, stationarity checks (Apple stock)
│   └── lab07_arima_differencing.R    # ARIMA, seasonal differencing (Australian gas)
│
├── report/
│   └── Project_1_Report.docx   # Full written analysis and interpretation
│
└── outputs/                    # Saved plots (time plot, STL, ACF, forecasts)
```

---

## How to Run

**Prerequisites:** R (≥ 4.0) with the following packages:

```r
install.packages(c("tidyverse", "tsibble", "fpp3", "readr", "urca"))
```

**Run the main analysis** (from the repo root):

```r
source("analysis/project_main.R")
```

The dataset is included in `data/` — no external download needed. The file path is already set to `data/accident_UK.csv` relative to the project root.

> Tip: Open the repo as an RStudio Project (File → New Project → Existing Directory) so the working directory is set automatically.

---

## Skills Demonstrated

`Time Series Analysis` · `STL Decomposition` · `Box-Cox Transformation` · `ARIMA` · `Seasonal Naive` · `ACF / PACF` · `Train-Test Evaluation` · `Residual Diagnostics` · `tsibble` · `fpp3` · `ggplot2` · `R`

---

## Academic Context

**Course:** Statistical Forecasting  
**Program:** Post-Graduate Diploma in Predictive Analytics  
**Institution:** Conestoga College, Ontario, Canada  
**Semester:** Winter 2025
