# ==============================================================================
# M.Tech Financial Engineering - Data Analytics for Finance (DAF) Micro Project
# Title: Statistical Analysis of Indian Health Insurance Claim Charges and 
#        Actuarial Risk Factors: A Hypothesis-Testing & Risk-Segmentation Study
# Note: Written in 100% Base R (Zero external dependencies)
# ==============================================================================

# 1. Load Raw Dataset (Verify data/indian_insurance_raw.csv exists first)
if (!file.exists("data/indian_insurance_raw.csv")) {
  if (exists("df") && is.data.frame(df)) {
    dir.create("data", showWarnings = FALSE)
    write.csv(df, "data/indian_insurance_raw.csv", row.names = FALSE)
    cat("[INFO] Saved loaded dataframe 'df' to 'data/indian_insurance_raw.csv'.\n")
  } else {
    stop("Please run: df <- read.csv(file.choose()); write.csv(df, 'data/indian_insurance_raw.csv', row.names=FALSE) first!")
  }
}

dir.create("results", showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)

raw_df <- read.csv("data/indian_insurance_raw.csv", stringsAsFactors = FALSE)
cat("\n[INFO] Raw dataset loaded:", nrow(raw_df), "rows and", ncol(raw_df), "columns.\n")

# 2. Data Cleaning & Preprocessing Pipeline (Base R)
clean_df <- raw_df

# Standardize gender
g_clean <- tolower(trimws(clean_df$gender))
clean_df$gender <- ifelse(g_clean %in% c("f", "female"), "Female",
                          ifelse(g_clean %in% c("m", "male"), "Male", NA))

# Standardize tobacco usage
t_clean <- tolower(trimws(clean_df$tobacco_usage))
clean_df$tobacco_usage <- t_clean
clean_df$tobacco_user  <- ifelse(t_clean %in% c("smoking", "chewing"), "Tobacco User",
                                 ifelse(t_clean == "none", "Non-User", NA))

# Standardize hospital tier (Title Case)
h_clean <- trimws(clean_df$hospital_tier)
clean_df$hospital_tier <- paste0(toupper(substr(h_clean, 1, 1)), tolower(substr(h_clean, 2, nchar(h_clean))))

# Clean annual_income_inr ("1.5 LPA" -> 150000)
inc_raw <- as.character(clean_df$annual_income_inr)
inc_num <- suppressWarnings(as.numeric(gsub("[^0-9.]", "", inc_raw)))
clean_df$annual_income_clean <- ifelse(grepl("LPA", inc_raw, ignore.case = TRUE), inc_num * 100000, inc_num)

# Clean numeric financial & clinical columns
to_num <- function(x) suppressWarnings(as.numeric(gsub("[^0-9.]", "", as.character(x))))
clean_df$total_claim_amount   <- to_num(clean_df$total_claim_amount)
clean_df$hospital_bill_amount <- to_num(clean_df$hospital_bill_amount)
clean_df$bmi                  <- to_num(clean_df$bmi)
clean_df$age                  <- to_num(clean_df$age)
clean_df$icu_days             <- to_num(clean_df$icu_days)
clean_df$length_of_stay       <- to_num(clean_df$length_of_stay)
clean_df$sum_insured          <- to_num(clean_df$sum_insured)

# Filter valid complete records for core analysis
valid_idx <- !is.na(clean_df$total_claim_amount) & clean_df$total_claim_amount > 0 &
  !is.na(clean_df$bmi) & !is.na(clean_df$age) &
  !is.na(clean_df$tobacco_user) &
  !is.na(clean_df$hospital_tier) & clean_df$hospital_tier != "" &
  !is.na(clean_df$gender)

clean_df <- clean_df[valid_idx, ]

# Novelty Feature Engineering: Compounding Actuarial Risk Segments
clean_df$bmi_category <- ifelse(clean_df$bmi >= 30, "Obese (BMI >= 30)", "Non-Obese (BMI < 30)")
clean_df$actuarial_risk_tier <- ifelse(clean_df$tobacco_user == "Tobacco User" & clean_df$bmi >= 30, "High Risk (Obese + Tobacco)",
                                       ifelse(clean_df$tobacco_user == "Tobacco User" & clean_df$bmi < 30,  "Moderate Risk (Tobacco Only)",
                                              ifelse(clean_df$tobacco_user == "Non-User"     & clean_df$bmi >= 30, "Moderate Risk (Obese Only)",
                                                     "Baseline Low Risk")))

# Save Cleaned Dataset
write.csv(clean_df, "data/indian_insurance_clean.csv", row.names = FALSE)
cat("[SUCCESS] Cleaned dataset saved to 'data/indian_insurance_clean.csv' with", nrow(clean_df), "valid records.\n")

# 3. Descriptive Statistics, Dispersion & Skewness Functions (Base R)
calc_skewness <- function(x) {
  n <- length(x)
  m <- mean(x)
  s <- sd(x)
  sum((x - m)^3) / (n * s^3)
}

calc_kurtosis <- function(x) {
  n <- length(x)
  m <- mean(x)
  s <- sd(x)
  sum((x - m)^4) / (n * s^4)
}

calc_metrics <- function(x) {
  x <- x[!is.na(x)]
  c(
    N        = length(x),
    Mean     = mean(x),
    Median   = median(x),
    SD       = sd(x),
    Variance = var(x),
    IQR      = IQR(x),
    Min      = min(x),
    Max      = max(x),
    Skewness = calc_skewness(x),
    Kurtosis = calc_kurtosis(x)
  )
}

desc_overall <- rbind(
  Total_Claim_INR   = calc_metrics(clean_df$total_claim_amount),
  Hospital_Bill_INR = calc_metrics(clean_df$hospital_bill_amount),
  BMI               = calc_metrics(clean_df$bmi),
  Age               = calc_metrics(clean_df$age),
  Length_of_Stay    = calc_metrics(clean_df$length_of_stay)
)

cat("\n================ 1. OVERALL DESCRIPTIVE, DISPERSION & SKEWNESS ================\n")
print(round(desc_overall, 3))
write.csv(round(desc_overall, 3), "results/table1_descriptive_stats.csv")

# Group Summary Helper
group_summary <- function(df_sub, group_col) {
  groups <- sort(unique(df_sub[[group_col]]))
  res <- do.call(rbind, lapply(groups, function(g) {
    vals <- df_sub$total_claim_amount[df_sub[[group_col]] == g]
    data.frame(
      Group      = g,
      Count      = length(vals),
      Mean_INR   = round(mean(vals), 2),
      Median_INR = round(median(vals), 2),
      SD_INR     = round(sd(vals), 2),
      IQR_INR    = round(IQR(vals), 2),
      Skewness   = round(calc_skewness(vals), 3),
      Kurtosis   = round(calc_kurtosis(vals), 3)
    )
  }))
  res
}

desc_tobacco <- group_summary(clean_df, "tobacco_user")
cat("\n================ 2. CLAIM CHARGES BY TOBACCO RISK GROUP ================\n")
print(desc_tobacco, row.names = FALSE)
write.csv(desc_tobacco, "results/table2_tobacco_group_stats.csv", row.names = FALSE)

desc_hospital <- group_summary(clean_df, "hospital_tier")
cat("\n================ 3. CLAIM CHARGES BY INDIAN HOSPITAL TIER ================\n")
print(desc_hospital, row.names = FALSE)
write.csv(desc_hospital, "results/table3_hospital_tier_stats.csv", row.names = FALSE)

desc_risk <- group_summary(clean_df, "actuarial_risk_tier")
cat("\n================ 4. COMPOUNDING ACTUARIAL RISK SEGMENTATION ================\n")
print(desc_risk, row.names = FALSE)
write.csv(desc_risk, "results/table4_actuarial_risk_segments.csv", row.names = FALSE)

# 4. Normality Check (Shapiro-Wilk)
set.seed(42)
sample_claims <- if (nrow(clean_df) > 5000) sample(clean_df$total_claim_amount, 5000) else clean_df$total_claim_amount
cat("\n================ 5. NORMALITY TEST (SHAPIRO-WILK) ================\n")
print(shapiro.test(sample_claims))

# 5. Formal Hypothesis Testing
cat("\n================ 6. HYPOTHESIS TESTING RESULTS ================\n")

cat("\n--- H1: Claim Amount Difference (Tobacco Users vs. Non-Users) ---\n")
print(t.test(total_claim_amount ~ tobacco_user, data = clean_df))
print(wilcox.test(total_claim_amount ~ tobacco_user, data = clean_df))

cat("\n--- H2: F-Test for Equality of Claim Variance (Tobacco Users vs. Non-Users) ---\n")
print(var.test(total_claim_amount ~ tobacco_user, data = clean_df))

cat("\n--- H3: Claim Amount Across Hospital Tiers (ANOVA & Kruskal-Wallis) ---\n")
print(summary(aov(total_claim_amount ~ hospital_tier, data = clean_df)))
print(kruskal.test(total_claim_amount ~ hospital_tier, data = clean_df))

cat("\n--- H4: Compounding Actuarial Risk Segments (ANOVA & Kruskal-Wallis) ---\n")
print(summary(aov(total_claim_amount ~ actuarial_risk_tier, data = clean_df)))
print(kruskal.test(total_claim_amount ~ actuarial_risk_tier, data = clean_df))

cat("\n--- H5: Pearson Correlation (Age & BMI vs. Claim Amount) ---\n")
print(cor.test(clean_df$age, clean_df$total_claim_amount))
print(cor.test(clean_df$bmi, clean_df$total_claim_amount))

cat("\n--- H6: Multiple Linear Regression (Actuarial Claim Drivers) ---\n")
reg_model <- lm(total_claim_amount ~ age + bmi + tobacco_user + hospital_tier + icu_days + length_of_stay, data = clean_df)
print(summary(reg_model))

# 6. Generate High-Resolution Charts (Base R PNG Graphics)
claims_k <- clean_df$total_claim_amount / 1000

# Fig 1: Histogram & Density Curve
png("figures/fig01_claim_distribution_skewness.png", width = 1000, height = 600, res = 130)
hist(claims_k, breaks = 40, probability = TRUE, col = "#2874A6", border = "white",
     main = "Distribution of Indian Health Insurance Claim Amounts\n(Illustrating Right-Skewness & Heavy Actuarial Tail Risk)",
     xlab = "Total Claim Amount (INR in Thousands)", ylab = "Density")
lines(density(claims_k), col = "#C0392B", lwd = 2.5)
grid()
dev.off()

# Fig 2: Boxplot by Tobacco Usage
png("figures/fig02_tobacco_boxplot.png", width = 900, height = 600, res = 130)
boxplot(claims_k ~ clean_df$tobacco_user, col = c("#2E86C1", "#E74C3C"),
        main = "Claim Payout Dispersion: Tobacco Users vs. Non-Users",
        xlab = "Risk Category", ylab = "Total Claim Amount (INR in Thousands)", outline = FALSE)
grid()
dev.off()

# Fig 3: Boxplot by Hospital Tier
png("figures/fig03_hospital_tier_boxplot.png", width = 950, height = 600, res = 130)
boxplot(claims_k ~ clean_df$hospital_tier, col = c("#1ABC9C", "#F39C12", "#8E44AD", "#3498DB"),
        main = "Claim Charges Across Indian Hospital Tiers",
        xlab = "Hospital Tier", ylab = "Total Claim Amount (INR in Thousands)", outline = FALSE)
grid()
dev.off()

# Fig 4: Boxplot by Compounding Actuarial Risk Segments
png("figures/fig04_compounding_risk_segments.png", width = 1100, height = 650, res = 130)
par(mar = c(5, 14, 4, 2))
boxplot(claims_k ~ clean_df$actuarial_risk_tier, horizontal = TRUE, las = 1,
        col = c("#27AE60", "#F1C40F", "#E67E22", "#C0392B"),
        main = "Compounding Risk Analysis: Obesity x Tobacco Interaction",
        xlab = "Total Claim Amount (INR in Thousands)", ylab = "", outline = FALSE)
grid()
dev.off()

# Fig 5: Scatter Plot of Age vs. Claim Amount
png("figures/fig05_age_claim_regression.png", width = 1000, height = 600, res = 130)
pt_cols <- ifelse(clean_df$tobacco_user == "Tobacco User", rgb(0.9, 0.2, 0.2, 0.35), rgb(0.18, 0.53, 0.76, 0.35))
plot(clean_df$age, claims_k, col = pt_cols, pch = 16,
     main = "Policyholder Age vs. Total Claim Amount (Segmented by Tobacco Risk)",
     xlab = "Policyholder Age (Years)", ylab = "Total Claim Amount (INR in Thousands)")
abline(lm(claims_k ~ clean_df$age), col = "#1B2631", lwd = 2.5)
legend("topleft", legend = c("Tobacco User", "Non-User", "OLS Trend Line"),
       col = c("#E74C3C", "#2E86C1", "#1B2631"), pch = c(16, 16, NA), lty = c(NA, NA, 1), lwd = 2)
grid()
dev.off()

cat("\n[COMPLETE] All tables saved in 'results/' and all 5 figures saved in 'figures/'!\n")