# Check of section 4.2 (RQ1: common and contextual variance) of the DIGITAL FIRST transnational paper
# Reproduces Table 3 and the variance-component tests. Read-only.
# Packages: lme4, lmerTest, pbkrtest (Kenward-Roger); optional RLRsim (exact test)
# Usage (from the repository root, with the private data in place; see README):  source("R/check_4_2_variance.R")

suppressPackageStartupMessages({library(lme4); library(lmerTest)})
base <- Sys.getenv("DF_DATA_DIR", unset = "analysis_data")   # private data folder (data/, coding/, national_report_text/, second_coding/); not published
s <- read.csv(file.path(base, "data", "post_students.csv"))

# Likelihood-ratio test of a variance component (REML, same fixed effects),
# reference: 50:50 mixture of chi2(0) and chi2(1)  ->  p = 0.5 * P(chi2_1 > LR)
lrt_mix <- function(full, reduced) {
  lr <- as.numeric(2 * (logLik(full) - logLik(reduced)))
  c(LR = lr, p = 0.5 * pchisq(lr, 1, lower.tail = FALSE))
}

res <- list()
for (y in c("CONF", "ACT")) {
  d <- s[!is.na(s[[y]]), ]
  cat("\n==================", y, "| n =", nrow(d), "| units =", length(unique(d$Unit)), "| countries =", length(unique(d$Country)), "==================\n")

  # Three-level null model: students in units (Unit), units in countries (Country)
  # Unit labels are unique (e.g. BU-P-T01), so (1|Unit) is equivalent to Country:Unit
  m0   <- lmer(as.formula(paste(y, "~ 1 + (1|Country) + (1|Unit)")), data = d, REML = TRUE)
  mnoC <- lmer(as.formula(paste(y, "~ 1 + (1|Unit)")),    data = d, REML = TRUE)
  mnoU <- lmer(as.formula(paste(y, "~ 1 + (1|Country)")), data = d, REML = TRUE)

  vc <- as.data.frame(VarCorr(m0)); v <- setNames(vc$vcov, vc$grp)
  tot <- sum(v)
  tab <- data.frame(
    grand_mean = fixef(m0)[[1]],
    var_country = v[["Country"]], var_unit = v[["Unit"]], var_resid = v[["Residual"]],
    ICC_country = v[["Country"]] / tot, ICC_unit = v[["Unit"]] / tot,
    ICC_context = (v[["Country"]] + v[["Unit"]]) / tot,
    within_unit_share = v[["Residual"]] / tot)
  cat("\n-- Variance decomposition (Table 3) --\n"); print(round(tab, 3), row.names = FALSE)

  lc <- lrt_mix(m0, mnoC); lu <- lrt_mix(m0, mnoU)
  cat("\n-- LRT of variance components (chi2 mixture) --\n")
  cat(sprintf("Country: chi2 = %.2f, p = %.4f\n", lc["LR"], lc["p"]))
  cat(sprintf("Unit   : chi2 = %.2f, p = %.2e\n", lu["LR"], lu["p"]))

  # Exact test (optional), RLRsim: m = only the tested effect, mA = full model, m0 = without it
  if (requireNamespace("RLRsim", quietly = TRUE)) {
    ex <- function(m, mA, m0_) tryCatch(RLRsim::exactRLRT(m, mA, m0_), error = function(e) NULL)
    ec <- ex(mnoU, m0, mnoC); eu <- ex(mnoC, m0, mnoU)
    if (!is.null(ec)) cat(sprintf("RLRsim exact, country: RLRT = %.2f, p = %.4f\n", ec$statistic, ec$p.value))
    if (!is.null(eu)) cat(sprintf("RLRsim exact, unit   : RLRT = %.2f, p = %.2e\n", eu$statistic, eu$p.value))
  }

  # Effect of educational level (Secondary = 1) with Kenward-Roger, and contextual variance after controlling for it
  m1 <- lmer(as.formula(paste(y, "~ Secondary + (1|Country) + (1|Unit)")), data = d, REML = TRUE)
  cf <- coef(summary(m1, ddf = "Kenward-Roger"))
  cat("\n-- Secondary vs primary (Kenward-Roger) --\n"); print(round(cf, 3))
  v1 <- as.data.frame(VarCorr(m1)); cat("Contextual variance after controlling for level:",
        round(sum(v1$vcov[v1$grp %in% c("Country", "Unit")]) / sum(v1$vcov), 3), "\n")

  res[[y]] <- tab
}

cat("\nRaw means (4.1) versus the model grand mean (intercept):\n")
print(round(c(CONF_raw = mean(s$CONF, na.rm = TRUE), ACT_raw = mean(s$ACT, na.rm = TRUE),
              CONF_model = res$CONF$grand_mean, ACT_model = res$ACT$grand_mean), 2))
