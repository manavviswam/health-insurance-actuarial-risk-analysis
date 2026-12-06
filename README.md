# Statistical Analysis of Indian Health Insurance Claim Charges and Actuarial Risk Factors

**Course:** Data Analytics for Finance (DAF) — M.Tech Financial Engineering  
**Author:** Manav VS  
**Language:** R (100% Base R Statistical Pipeline)  

---

## 1. Project Overview
This project performs an empirical actuarial and statistical investigation into Indian health insurance claim payouts (`total_claim_amount` in INR) across **7,070 cleaned policyholder claim records** (filtered from 8,000 raw records). Specifically, it evaluates right-skewed tail risk, dispersion across risk pools, hospital infrastructure cost inflation (`Govt` vs. `Private_small` vs. `Private_corporate`), and compounding lifestyle risk segments (`Obesity × Tobacco`).

## 2. Repository Structure
```text
health-insurance-actuarial-risk-analysis/
├── data/
│   ├── indian_insurance_raw.csv        # Raw Indian health insurance dataset (8,000 rows, 38 columns)
│   └── indian_insurance_clean.csv      # Cleaned & feature-engineered dataset (7,070 valid rows)
├── scripts/
│   └── actuarial_analysis.R            # Complete data cleaning, hypothesis testing & plotting script
├── results/
│   ├── table1_descriptive_stats.csv    # Overall mean, median, SD, variance, IQR, skewness & kurtosis
│   ├── table2_tobacco_group_stats.csv  # Risk comparison: Tobacco Users vs. Non-Users
│   ├── table3_hospital_tier_stats.csv  # Claim escalation across Indian hospital tiers
│   └── table4_actuarial_risk_segments.csv # Compounding Obesity x Tobacco risk segmentation
├── figures/
│   ├── fig01_claim_distribution_skewness.png
│   ├── fig02_tobacco_boxplot.png
│   ├── fig03_hospital_tier_boxplot.png
│   ├── fig04_compounding_risk_segments.png
│   └── fig05_age_claim_regression.png
├── README.md
└── report.md