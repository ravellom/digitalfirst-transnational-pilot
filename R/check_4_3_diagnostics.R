# Diagnostics for section 4.3 (read-only). Run after check_4_3_conditions.R.
# A. Contextual variance explained by MAJOR_ADAPT (CONF), to two decimals
# B. Stability of the profile CI of TECH_DEMAND (ACT) across optimizers and a parametric bootstrap; singular fits
# C. Models without unit FI-S-T08, profile CIs to three decimals
# D. Unit-level Spearman correlation of teacher-rated materials (T_MAT) with CONF and ACT, with ties
# Usage (from the repository root, with the private data in place; see README):  source("R/check_4_3_diagnostics.R")
suppressPackageStartupMessages({library(lme4); library(lmerTest)})
base <- Sys.getenv("DF_DATA_DIR", unset = "analysis_data")   # private data folder (data/, coding/, national_report_text/, second_coding/); not published
s  <- read.csv(file.path(base, "data", "post_students.csv")); cd <- read.csv(file.path(base, "coding", "implementation_context_coding.csv"))
s <- merge(s, cd[, c("Unit", "TECH_DEMAND", "TECH_INCIDENT", "MAJOR_ADAPT", "MATERIALS_UNCLEAR")], by = "Unit")
cat("lme4", as.character(packageVersion("lme4")), "| lmerTest", as.character(packageVersion("lmerTest")), "\n")
fitm <- function(y, fx, d, ...) lmer(as.formula(paste(y, "~", paste(fx, collapse = " + "), "+ (1|Country) + (1|Unit)")), data = d[!is.na(d[[y]]), ], REML = TRUE, ...)
ctxvar <- function(m) { v <- as.data.frame(VarCorr(m)); sum(v$vcov[v$grp %in% c("Country", "Unit")]) }

## A. Contextual variance explained by MAJOR_ADAPT on confidence
m0 <- fitm("CONF", "Secondary", s); mA <- fitm("CONF", c("Secondary", "MAJOR_ADAPT"), s)
cat("\nA. MAJOR_ADAPT, CONF, contextual variance explained:", round(100 * (1 - ctxvar(mA) / ctxvar(m0)), 2), "%\n")

## B. Profile CI of TECH_DEMAND on appraisal: stability across optimizers
cat("\nB. TECH_DEMAND, ACT\n")
mD <- fitm("ACT", c("Secondary", "TECH_DEMAND"), s)
cat("Singular fit? ", isSingular(mD), "| level-only model singular? ", isSingular(fitm("ACT", "Secondary", s)), "\n")
vc <- as.data.frame(VarCorr(mD))[, c("grp", "vcov")]; vc$vcov <- round(vc$vcov, 4); print(vc)
for (opt in c("bobyqa", "Nelder_Mead")) {
  m <- fitm("ACT", c("Secondary", "TECH_DEMAND"), s, control = lmerControl(optimizer = opt))
  ci <- confint(m, method = "profile", parm = "beta_", oldNames = FALSE, quiet = TRUE)
  cat(sprintf("optimizer %-12s TECH_DEMAND profile CI [%.3f, %.3f]\n", opt, ci["TECH_DEMAND", 1], ci["TECH_DEMAND", 2]))
}
set.seed(1); cb <- confint(mD, method = "boot", nsim = 500, parm = "beta_", oldNames = FALSE, quiet = TRUE)
cat(sprintf("Parametric bootstrap CI (500) TECH_DEMAND [%.3f, %.3f]\n", cb["TECH_DEMAND", 1], cb["TECH_DEMAND", 2]))

## C. Without FI-S-T08: limits to three decimals
cat("\nC. Without FI-S-T08, profile CI to three decimals\n")
d2 <- s[s$Unit != "FI-S-T08", ]
for (y in c("CONF", "ACT")) for (cod in c("MATERIALS_UNCLEAR", "TECH_DEMAND")) {
  m <- fitm(y, c("Secondary", cod), d2); ci <- confint(m, method = "profile", parm = "beta_", oldNames = FALSE, quiet = TRUE)
  cat(sprintf("%-4s %-18s b = %.3f [%.3f, %.3f]\n", y, cod, fixef(m)[[cod]], ci[cod, 1], ci[cod, 2]))
}

## D. Unit-level Spearman correlation with four decimals and n
cat("\nD. Unit-level Spearman\n")
um <- data.frame(Unit = sort(unique(s$Unit)))
um$CONF <- as.numeric(tapply(s$CONF, s$Unit, mean, na.rm = TRUE)); um$ACT <- as.numeric(tapply(s$ACT, s$Unit, mean, na.rm = TRUE))
um$T_MAT <- sapply(um$Unit, function(u) { x <- s$T_MAT[s$Unit == u]; if (all(is.na(x))) NA else x[!is.na(x)][1] })
cat("Units without T_MAT:", um$Unit[is.na(um$T_MAT)], "| units with data:", sum(!is.na(um$T_MAT)), "\n")
cat("rho T_MAT-CONF:", round(cor(um$T_MAT, um$CONF, method = "spearman", use = "complete.obs"), 4),
    "| rho T_MAT-ACT:", round(cor(um$T_MAT, um$ACT, method = "spearman", use = "complete.obs"), 4), "\n")
cat("Distinct T_MAT values:", length(unique(na.omit(um$T_MAT))), "\n")
print(sort(table(round(um$T_MAT, 6)), decreasing = TRUE)[1:6])
