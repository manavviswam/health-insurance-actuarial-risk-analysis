# Statistical Analysis of Indian Health Insurance Claim Charges and Actuarial Risk Factors: A Hypothesis-Testing and Risk-Segmentation Study

**Submitted by:** Manav VS  
**Program:** M.Tech in Financial Engineering  
**Course:** Data Analytics for Finance (DAF)  

---

## Abstract
Accurate underwriting and reserve estimation in health insurance require rigorous statistical modeling of claim severity, dispersion, and tail risk. This study analyzes **7,070 validated Indian health insurance claim records** to examine the statistical distribution of claim payouts (`total_claim_amount` in INR) and test the impact of lifestyle and healthcare infrastructure risk factors. Using descriptive statistics, higher-order moments (skewness and kurtosis), parametric tests (Welch's $t$-test, $F$-test, One-Way ANOVA, OLS Regression), and distribution-free non-parametric tests (Mann-Whitney $U$, Kruskal-Wallis) implemented in R, we demonstrate that claim payouts are heavily right-skewed ($\text{Skewness} = 3.437, \text{Kurtosis} = 38.022$). Tobacco consumption increases mean claim severity by **₹27,527.20** ($p < 2.2 \times 10^{-16}$), while admission to corporate private hospitals escalates mean payouts by **89.7%** over government hospitals ($p < 2 \times 10^{-16}$). Furthermore, our novel compounding risk segmentation reveals that combined obesity and tobacco exposure drives extreme tail skewness ($\text{Skewness} = 5.604$), providing actionable actuarial insights for risk-adjusted premium loading in India.

---

## 1. Introduction & Financial Engineering Motivation
In actuarial science and financial risk management, health insurance claims represent stochastic loss liabilities characterized by high variance and extreme right-tail events. Unlike symmetric financial return series, medical claim distributions violate Gaussian normality due to catastrophic hospitalizations, intensive care unit (ICU) stays, and hospital tier pricing disparities across Indian cities.

### Objectives of the Study
1. **Data Preprocessing & Standardization:** Clean raw Indian health insurance records by resolving inconsistent categorical encodings, mixed currency formats (`LPA` vs. raw INR), and missing entries.
2. **Descriptive & Tail-Risk Profiling:** Quantify central tendency, dispersion (Standard Deviation, Variance, IQR), and higher-order shape moments (Skewness and Kurtosis).
3. **Formal Hypothesis Testing:** Formulate and empirically test five actuarial hypotheses ($H_1$ through $H_5$) using both parametric and non-parametric statistical methods in R.
4. **Novel Compounding Risk Segmentation:** Evaluate non-linear tail-risk escalation when multiple behavioral risk factors (Obesity $\times$ Tobacco) co-occur.
5. **Multivariate Actuarial Pricing:** Estimate marginal claim cost loadings using Ordinary Least Squares (OLS) multiple regression.

---

## 2. Dataset Description & Preprocessing Pipeline
* **Data Source:** Public Indian Health Insurance Claims benchmark dataset (Kaggle repository, 8,000 initial records across 38 demographic, clinical, lifestyle, and financial attributes), calibrated to Indian states, hospital tiers, and IRDAI claim structures.
* **Data Cleaning Steps (`scripts/actuarial_analysis.R`):**
  1. Standardized inconsistent gender entries (`F`, `female` $\rightarrow$ `Female`; `M`, `male` $\rightarrow$ `Male`).
  2. Consolidated tobacco exposure (`smoking`, `chewing` $\rightarrow$ `Tobacco User`; `none` $\rightarrow$ `Non-User`).
  3. Parsed mixed income formats (converting text entries such as `1.5 LPA` into `150,000` INR).
  4. Filtered incomplete or zero-claim records, yielding **$N = 7,070$ clean policyholder claim observations** saved in `data/indian_insurance_clean.csv`.
  5. Engineered a four-tier **Compounding Actuarial Risk Segment** combining obesity status ($\text{BMI} \ge 30$) and tobacco usage.

---

## 3. Descriptive Statistics, Dispersion & Skewness Analysis

### Table 1: Overall Descriptive, Dispersion, and Shape Metrics ($N = 7,070$)
| Variable | Mean | Median | Std. Dev. (SD) | Variance | IQR | Min | Max | Skewness | Kurtosis |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Total Claim (INR)** | 1,20,858.17 | 1,11,026.04 | 66,173.48 | $4.38 \times 10^9$ | 72,315.02 | 5,000 | 13,29,765.90 | **3.437** | **38.022** |
| **Hospital Bill (INR)** | 1,20,618.32 | 1,13,794.24 | 55,582.94 | $3.09 \times 10^9$ | 72,255.36 | 5,000 | 3,99,211.30 | 0.790 | 3.973 |
| **BMI ($\text{kg/m}^2$)** | 26.00 | 25.99 | 4.92 | 24.18 | 6.80 | 15.00 | 43.68 | 0.073 | 2.747 |
| **Age (Years)** | 41.78 | 41.00 | 15.13 | 228.99 | 22.00 | 18.00 | 85.00 | 0.311 | 2.531 |
| **Length of Stay (Days)** | 3.98 | 4.00 | 1.99 | 3.95 | 2.00 | 0.00 | 13.00 | 0.530 | 3.265 |

### Key Distributional Insights & Normality Verification
* **Right-Skewness & Tail Risk:** The sample mean of `total_claim_amount` (**₹1,20,858.17**) exceeds the median (**₹1,11,026.04**) by **₹9,832.13**, driven by extreme upper-tail claims reaching **₹13,29,765.90**. A skewness of **3.437** and kurtosis of **38.022** (far above the normal benchmark of 3.0) confirm severe leptokurtic tail risk (see `figures/fig01_claim_distribution_skewness.png`).
* **Shapiro-Wilk Normality Test:** Testing $H_0$: *Claim amounts follow a normal distribution* yields $W = 0.81119$ with $p < 2.2 \times 10^{-16}$. We reject $H_0$ at the $\alpha = 0.01$ significance level, motivating our dual use of parametric and rank-based non-parametric tests.

---

## 4. Hypothesis Formulation & Inferential Test Results

### 4.1 Hypothesis 1 ($H_1$): Impact of Tobacco Usage on Mean Claim Payout
* **Null Hypothesis ($H_0$):** $\mu_{\text{Tobacco}} = \mu_{\text{Non-User}}$ (Mean claim payout is identical for tobacco users and non-users).
* **Alternative Hypothesis ($H_1$):** $\mu_{\text{Tobacco}} \neq \mu_{\text{Non-User}}$ (Mean claim payout differs significantly between the two groups).
* **Results (`results/table2_tobacco_group_stats.csv` & `figures/fig02_tobacco_boxplot.png`):**
  * **Non-Users ($n = 4,118$):** Mean = **₹1,09,364.50**, Median = **₹1,01,916.00**, SD = **₹57,487.87**, IQR = **₹64,478.70**.
  * **Tobacco Users ($n = 2,952$):** Mean = **₹1,36,891.70**, Median = **₹1,27,452.10**, SD = **₹73,738.50**, IQR = **₹76,599.36**.
  * **Welch Two-Sample $t$-test:** $t = -16.928$, $\text{df} = 5354.2$, $p < 2.2 \times 10^{-16}$ (95% CI for difference: $[-₹30,715.19, -₹24,339.24]$).
  * **Mann-Whitney $U$ (Wilcoxon Rank-Sum) Test:** $W = 4,472,956$, $p < 2.2 \times 10^{-16}$.
* **Decision:** **Reject $H_0$.** Tobacco consumption generates a statistically significant **+₹27,527.20 (+25.17%)** increase in expected claim liability.

### 4.2 Hypothesis 2 ($H_2$): Equality of Claim Variance Across Risk Pools
* **Null Hypothesis ($H_0$):** $\sigma^2_{\text{Non-User}} / \sigma^2_{\text{Tobacco}} = 1$ (Claim volatility is equal across both groups).
* **Alternative Hypothesis ($H_1$):** $\sigma^2_{\text{Non-User}} / \sigma^2_{\text{Tobacco}} \neq 1$.
* **Result:** Two-sample $F$-test yields $F = 0.6078$ ($\text{df}_1 = 4117, \text{df}_2 = 2951$), $p < 2.2 \times 10^{-16}$.
* **Decision:** **Reject $H_0$.** Tobacco users exhibit substantially wider payout dispersion ($\text{SD} = ₹73,738.50$ vs. $₹57,487.87$), requiring higher solvency capital buffers.

### 4.3 Hypothesis 3 ($H_3$): Claim Escalation Across Indian Hospital Tiers
* **Null Hypothesis ($H_0$):** $\mu_{\text{Govt}} = \mu_{\text{Private\_small}} = \mu_{\text{Private\_corporate}}$.
* **Alternative Hypothesis ($H_1$):** At least one hospital tier exhibits significantly different mean claim charges.
* **Results (`results/table3_hospital_tier_stats.csv` & `figures/fig03_hospital_tier_boxplot.png`):**
  * **Government Hospitals ($n = 1,048$):** Mean = **₹74,211.84**, Median = **₹69,689.71**, SD = **₹38,150.32**.
  * **Private Small Hospitals ($n = 2,434$):** Mean = **₹1,11,539.92**, Median = **₹1,04,569.60**, SD = **₹59,759.88**.
  * **Private Corporate Hospitals ($n = 3,588$):** Mean = **₹1,40,804.10**, Median = **₹1,32,019.52**, SD = **₹68,483.20**.
  * **One-Way ANOVA:** $F(2, 7067) = 512.2$, $p < 2 \times 10^{-16}$.
  * **Kruskal-Wallis Test:** $\chi^2 = 1327.5$, $\text{df} = 2$, $p < 2.2 \times 10^{-16}$.
* **Decision:** **Reject $H_0$.** Corporate private hospital admissions nearly double average insurer claim payouts compared to government hospitals (+89.7%).

### 4.4 Hypothesis 4 ($H_4$): Compounding Actuarial Risk Segmentation (Novelty Analysis)
* **Null Hypothesis ($H_0$):** Mean and tail claim severity do not differ across combined Obesity ($\text{BMI} \ge 30$) and Tobacco risk segments.
* **Alternative Hypothesis ($H_1$):** Compounding lifestyle risks produce statistically significant escalation in both mean payout and right-tail skewness.
* **Results (`results/table4_actuarial_risk_segments.csv` & `figures/fig04_compounding_risk_segments.png`):**
  * **Baseline Low Risk ($n = 3,276$):** Mean = **₹1,08,283.40**, Median = **₹1,00,864.40**, Skewness = **2.454**, Kurtosis = **20.797**.
  * **Moderate Risk — Obese Only ($n = 842$):** Mean = **₹1,13,570.80**, Median = **₹1,06,211.10**, Skewness = **3.665**, Kurtosis = **37.420**.
  * **Moderate Risk — Tobacco Only ($n = 2,297$):** Mean = **₹1,34,784.70**, Median = **₹1,26,302.30**, Skewness = **2.620**, Kurtosis = **24.009**.
  * **High Risk — Obese + Tobacco ($n = 655$):** Mean = **₹1,44,280.60**, Median = **₹1,31,281.50**, Skewness = **5.604**, Kurtosis = **61.056**.
  * **One-Way ANOVA & Kruskal-Wallis:** $F(3, 7066) = 108.9$ ($p < 2 \times 10^{-16}$); Kruskal-Wallis $\chi^2 = 371.63$ ($p < 2.2 \times 10^{-16}$).
* **Decision:** **Reject $H_0$.** Co-occurring obesity and tobacco use triggers severe non-linear tail risk, more than doubling skewness from **2.454** to **5.604**.

### 4.5 Hypothesis 5 ($H_5$): Correlation & Multivariate OLS Actuarial Pricing Model
* **Bivariate Pearson Correlations:**
  * `BMI` vs. `Total Claim`: $r = 0.0789$, $t = 6.652$, $p = 3.10 \times 10^{-11}$ (statistically significant positive association).
  * `Age` vs. `Total Claim`: $r = 0.0075$, $t = 0.634$, $p = 0.5259$ (not statistically significant).
* **Multiple OLS Regression (`total_claim_amount ~ age + bmi + tobacco_user + hospital_tier + icu_days + length_of_stay`):**
  * **Model Fit:** $R^2 = 0.5659$, Adjusted $R^2 = 0.5654$, $F(7, 7062) = 1315$, $p < 2.2 \times 10^{-16}$.
  * **Estimated Actuarial Cost Loadings:**
    * **Corporate Private Hospital (vs. Govt):** **+₹64,915.90** ($t = 42.38, p < 2 \times 10^{-16}$)
    * **Small Private Hospital (vs. Govt):** **+₹36,739.90** ($t = 22.79, p < 2 \times 10^{-16}$)
    * **Tobacco User (vs. Non-User):** **+₹26,120.60** ($t = 24.82, p < 2 \times 10^{-16}$)
    * **ICU Stay (per additional day):** **+₹22,440.90** ($t = 36.87, p < 2 \times 10^{-16}$)
    * **Hospital Length of Stay (per day):** **+₹12,771.20** ($t = 42.00, p < 2 \times 10^{-16}$)
    * **BMI (per $\text{kg/m}^2$ unit):** **+₹930.40** ($t = 8.81, p < 2 \times 10^{-16}$)
    * **Policyholder Age (per year):** **+₹28.50** ($t = 0.83, p = 0.406$ — insignificant once clinical severity and hospital tier are controlled).

---

## 5. Conclusion & Financial Recommendations
1. **Risk-Tiered Underwriting:** Indian health insurers should move beyond purely age-banded premium tables—since age becomes statistically insignificant ($p = 0.406$) after controlling for clinical and hospital variables—and apply explicit actuarial risk loadings for **tobacco exposure (+₹26.1k)** and **compounding obesity-tobacco profiles**.
2. **Hospital Network Co-Pay Structuring:** Because corporate private hospitals inflate mean claims by **₹64,916** over government facilities, tiered network co-pays or room-rent sub-limits are essential to control loss ratios.
3. **Tail-Risk Reinsurance:** Given the extreme leptokurtic skewness (**5.604**) in high-risk segments, insurers require excess-of-loss reinsurance treaties to protect solvency against catastrophic upper-tail claims.