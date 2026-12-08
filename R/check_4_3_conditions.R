# Check of section 4.3 (RQ2: implementation conditions and contextual variance), Table 4 and sensitivity analyses
# Read-only. Packages: lme4, lmerTest, pbkrtest.
# Takes a few minutes (profile likelihood intervals).
# Usage (from the repository root, with the private data in place; see README):  source("R/check_4_3_conditions.R")

suppressPackageStartupMessages({library(lme4); library(lmerTest)})
base <- Sys.getenv("DF_DATA_DIR", unset = "analysis_data")   # private data folder (data/, coding/, national_report_text/, second_coding/); not published
s  <- read.csv(file.path(base, "data", "post_students.csv"))
cd <- read.csv(file.path(base, "coding", "implementation_context_coding.csv"))
codes <- c("TECH_DEMAND", "TECH_INCIDENT", "MAJOR_ADAPT", "MATERIALS_UNCLEAR")
s <- merge(s, cd[, c("Unit", codes)], by = "Unit", all.x = TRUE)
stopifnot(!anyNA(s[codes]))
r2 <- function(x) round(x, 2)

fitm <- function(y, fx, d) lmer(as.formula(paste(y, "~", paste(fx, collapse = " + "), "+ (1|Country) + (1|Unit)")), data = d[!is.na(d[[y]]), ], REML = TRUE)
ctxvar <- function(m) { v <- as.data.frame(VarCorr(m)); sum(v$vcov[v$grp %in% c("Country", "Unit")]) }

## ---- 1. Codes by unit, overlap and phi ----
u <- cd[, c("Unit", codes)]
cat("== Units coded 1 ==\n"); print(colSums(u[codes])); cat("Units:", nrow(u), "\n")
cat("\n== TECH_DEMAND x MATERIALS_UNCLEAR ==\n"); print(table(TECH_DEMAND = u$TECH_DEMAND, MATERIALS_UNCLEAR = u$MATERIALS_UNCLEAR))
cat("phi:", r2(cor(u$TECH_DEMAND, u$MATERIALS_UNCLEAR)), "\n")
cat("\nUnits with MATERIALS_UNCLEAR=1 and TECH_DEMAND=0:\n")
print(u$Unit[u$MATERIALS_UNCLEAR == 1 & u$TECH_DEMAND == 0])
cat("\nUnits with MAJOR_ADAPT = 0:\n"); print(u$Unit[u$MAJOR_ADAPT == 0])

## ---- 2. Table 4: one model per code, controlling for level; profile CI; Kenward-Roger p ----
cat("\n\n================ TABLE 4 ================\n")
for (y in c("CONF", "ACT")) {
  cat("\n#####", y, "#####\n")
  m_lv <- fitm(y, "Secondary", s); ctx0 <- ctxvar(m_lv)
  for (fx in c(codes, "TECH_DEMAND + MATERIALS_UNCLEAR")) {
    m <- fitm(y, c("Secondary", fx), s)
    cf <- coef(summary(m, ddf = "Kenward-Roger"))
    ci <- confint(m, method = "profile", parm = "beta_", oldNames = FALSE, quiet = TRUE)
    keep <- setdiff(rownames(cf), c("(Intercept)", "Secondary"))
    out <- data.frame(b = cf[keep, "Estimate"], ci_lo = ci[keep, 1], ci_hi = ci[keep, 2], p_KR = cf[keep, "Pr(>|t|)"])
    cat("\n---", fx, "--- contextual variance explained (vs level only):", round(100 * (1 - ctxvar(m) / ctx0)), "%\n")
    print(r2(out)); 
  }
}

## ---- 3. Leaving one country out at a time (coefficient only) ----
cat("\n\n================ LEAVE-ONE-COUNTRY-OUT: range of the coefficient ================\n")
for (cod in codes) for (y in c("CONF", "ACT")) {
  bs <- sapply(unique(s$Country), function(cc) fixef(fitm(y, c("Secondary", cod), s[s$Country != cc, ]))[[cod]])
  cat(sprintf("%-18s %-4s min %.2f  max %.2f   (smallest |b| when excluding: %s)\n", cod, y, min(bs), max(bs), names(bs)[which.min(abs(bs))]))
}
cat("\nTECH_DEMAND without Finland:\n")
for (y in c("CONF", "ACT")) cat(y, r2(fixef(fitm(y, c("Secondary", "TECH_DEMAND"), s[s$Country != "Finland", ]))[["TECH_DEMAND"]]), "\n")

## ---- 4. Excluding unit FI-S-T08 ----
cat("\n\n================ WITHOUT UNIT FI-S-T08 ================\n")
d2 <- s[s$Unit != "FI-S-T08", ]
for (y in c("CONF", "ACT")) for (cod in c("MATERIALS_UNCLEAR", "TECH_DEMAND")) {
  m <- fitm(y, c("Secondary", cod), d2); ci <- confint(m, method = "profile", parm = "beta_", oldNames = FALSE, quiet = TRUE)
  cat(sprintf("%-4s %-18s b = %.2f [%.2f, %.2f]\n", y, cod, fixef(m)[[cod]], ci[cod, 1], ci[cod, 2]))
}

## ---- 5. TECH_DEMAND x level interaction ----
cat("\n\n================ DEMAND x LEVEL INTERACTION ================\n")
for (y in c("CONF", "ACT")) {
  m <- fitm(y, "Secondary * TECH_DEMAND", s); ci <- confint(m, method = "profile", parm = "beta_", oldNames = FALSE, quiet = TRUE)
  cat(y, ": b =", r2(fixef(m)[["Secondary:TECH_DEMAND"]]), " profile CI [", r2(ci["Secondary:TECH_DEMAND", 1]), ",", r2(ci["Secondary:TECH_DEMAND", 2]), "]\n")
}

## ---- 6. Contextual variance remaining with MATERIALS_UNCLEAR + level ----
cat("\n\n================ RESIDUAL CONTEXTUAL VARIANCE ================\n")
for (y in c("CONF", "ACT")) {
  m <- fitm(y, c("Secondary", "MATERIALS_UNCLEAR"), s); v <- as.data.frame(VarCorr(m)); vv <- setNames(v$vcov, v$grp); tot <- sum(vv)
  cat(y, ": contextual =", round(100 * (vv[["Country"]] + vv[["Unit"]]) / tot), "% | ICC country =", r2(vv[["Country"]] / tot), "| ICC unit =", r2(vv[["Unit"]] / tot), "\n")
}

## ---- 7. Teacher ratings aggregated by unit (z score across the 27 units) as predictors ----
cat("\n\n================ TEACHER RATINGS BY UNIT ================\n")
un <- s[!duplicated(s$Unit), c("Unit", "T_WEA", "T_MAT", "T_OUT")]
for (v in c("T_WEA", "T_MAT", "T_OUT")) un[[paste0(v, "_z")]] <- (un[[v]] - mean(un[[v]], na.rm = TRUE)) / sd(un[[v]], na.rm = TRUE)
s2 <- merge(s, un[, c("Unit", "T_WEA_z", "T_MAT_z", "T_OUT_z")], by = "Unit")
for (y in c("CONF", "ACT")) for (v in c("T_WEA_z", "T_MAT_z", "T_OUT_z")) {
  m <- fitm(y, c("Secondary", v), s2); cf <- coef(summary(m, ddf = "Kenward-Roger"))
  cat(sprintf("%-4s %-8s b = %6.2f  p_KR = %.3f\n", y, v, cf[v, "Estimate"], cf[v, "Pr(>|t|)"]))
}
um <- data.frame(Unit = names(tapply(s$CONF, s$Unit, mean, na.rm = TRUE)), CONF = as.numeric(tapply(s$CONF, s$Unit, mean, na.rm = TRUE)),
                 ACT = as.numeric(tapply(s$ACT, s$Unit, mean, na.rm = TRUE)))
um <- merge(um, un[, c("Unit", "T_MAT")], by = "Unit")
# T_MAT are means of 1 to 9 records; mathematically equal values differ by floating-point noise (1e-16), so they are rounded before ranking to keep ties as ties
um$T_MAT <- round(um$T_MAT, 8)
cat("\nUnit-level Spearman, T_MAT with CONF (ties handled):", r2(cor(um$T_MAT, um$CONF, method = "spearman", use = "complete.obs")), "\n")
cat("Unit-level Spearman, T_MAT with ACT:", r2(cor(um$T_MAT, um$ACT, method = "spearman", use = "complete.obs")), "\n")

print(sessionInfo())
