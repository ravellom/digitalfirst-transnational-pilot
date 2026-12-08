# Check of section 3.6: agreement between the first and the second coder, and sensitivity of Table 4 to the second coder's codes
# Read-only. Packages: readxl, lme4, lmerTest, pbkrtest
# What it does:
#   1. Cohen's kappa, observed agreement, PABAK and AC1 (prevalence-robust) with bootstrap CIs over units, for the four codes
#   2. Table of disagreements between the two codings
#   3. Table 4 models (one model per code, controlling for level) with the codes of the first and the second coder:
#      estimate, Kenward-Roger p and contextual variance explained; plus the joint demand + materials model
# Fast (no profile intervals).
# Usage (from the repository root, with the private data in place; see README):  source("R/check_3_6_second_coder.R")
# Tarda poco (no calcula intervalos de perfil).

suppressPackageStartupMessages({library(readxl); library(lme4); library(lmerTest)})
base <- Sys.getenv("DF_DATA_DIR", unset = "analysis_data")   # private data folder (data/, coding/, national_report_text/, second_coding/); not published
codes <- c("TECH_DEMAND", "TECH_INCIDENT", "MAJOR_ADAPT", "MATERIALS_UNCLEAR")
c1 <- read.csv(file.path(base, "coding", "implementation_context_coding.csv"), stringsAsFactors = FALSE)[, c("Unit", codes)]
c2 <- as.data.frame(read_excel(file.path(base, "second_coding", "Second_coding_C2.xlsx"), sheet = "Coding"))
names(c2) <- sub(" \\(0/1\\)$", "", names(c2)); c2 <- c2[, c("Unit", codes)]
for (v in codes) c2[[v]] <- as.integer(c2[[v]])
m <- merge(c1, c2, by = "Unit", suffixes = c("_1", "_2")); stopifnot(nrow(m) == 27)
r2 <- function(x) round(x, 2)

## ---- 1. Agreement ----
agree <- function(x, y) { po <- mean(x == y); pe <- mean(x) * mean(y) + (1 - mean(x)) * (1 - mean(y))
  pi <- (mean(x) + mean(y)) / 2; c(kappa = if (pe < 1) (po - pe) / (1 - pe) else NA, agreement = po, PABAK = 2 * po - 1,
                                  AC1 = (po - 2 * pi * (1 - pi)) / (1 - 2 * pi * (1 - pi))) }
cat("== 1. Agreement between coders (27 units) ==\n")
set.seed(1)
tab <- do.call(rbind, lapply(codes, function(cd) {
  x <- m[[paste0(cd, "_1")]]; y <- m[[paste0(cd, "_2")]]; a <- agree(x, y)
  bs <- replicate(2000, { i <- sample(27, replace = TRUE); agree(x[i], y[i])["kappa"] })
  data.frame(code = cd, n1 = sum(x), n2 = sum(y), kappa = r2(a["kappa"]), kappa_lo = r2(quantile(bs, .025, na.rm = TRUE)), kappa_hi = r2(quantile(bs, .975, na.rm = TRUE)),
             agreement = r2(a["agreement"]), PABAK = r2(a["PABAK"]), AC1 = r2(a["AC1"]), row.names = NULL) }))
print(tab, row.names = FALSE)
cat("(n1, n2 = units coded 1 by the first and the second coder; bootstrap CI over units, 2000 resamples, seed 1; the INCIDENT CI is degenerate because there are no disagreements)\n")

## ---- 2. Disagreements ----
cat("\n\n== 2. Disagreements (coder 1 / coder 2) ==\n")
for (cd in codes) { d <- m[m[[paste0(cd, "_1")]] != m[[paste0(cd, "_2")]], "Unit"]
  cat(sprintf("%-18s %s\n", cd, if (length(d)) paste(sprintf("%s (%d/%d)", d, m[match(d, m$Unit), paste0(cd, "_1")], m[match(d, m$Unit), paste0(cd, "_2")]), collapse = ", ") else "none")) }

## ---- 3. Sensitivity of Table 4 ----
s <- read.csv(file.path(base, "data", "post_students.csv"))
fitm <- function(y, fx, d) lmer(as.formula(paste(y, "~", paste(fx, collapse = " + "), "+ (1|Country) + (1|Unit)")), data = d[!is.na(d[[y]]), ], REML = TRUE)
ctxvar <- function(mod) { v <- as.data.frame(VarCorr(mod)); sum(v$vcov[v$grp %in% c("Country", "Unit")]) }
run <- function(codesdf, label) {
  d <- merge(s, codesdf, by = "Unit", all.x = TRUE); stopifnot(!anyNA(d[codes]))
  do.call(rbind, lapply(c("CONF", "ACT"), function(y) { ctx0 <- ctxvar(fitm(y, "Secondary", d))
    rbind(do.call(rbind, lapply(codes, function(cd) { mod <- fitm(y, c("Secondary", cd), d); cf <- coef(summary(mod, ddf = "Kenward-Roger"))
      data.frame(coder = label, outcome = y, model = cd, b = cf[cd, "Estimate"], p_KR = cf[cd, "Pr(>|t|)"], ctx_pct = 100 * (1 - ctxvar(mod) / ctx0)) })),
      { mod <- fitm(y, c("Secondary", "TECH_DEMAND", "MATERIALS_UNCLEAR"), d); cf <- coef(summary(mod, ddf = "Kenward-Roger"))
        data.frame(coder = label, outcome = y, model = paste0("JOINT ", c("DEMAND", "UNCLEAR")), b = cf[c("TECH_DEMAND", "MATERIALS_UNCLEAR"), "Estimate"],
                   p_KR = cf[c("TECH_DEMAND", "MATERIALS_UNCLEAR"), "Pr(>|t|)"], ctx_pct = 100 * (1 - ctxvar(mod) / ctx0)) }) })) }
cat("\n\n== 3. Table 4 with each coder's codes (one model per code, level controlled; KR p; contextual variance explained, %) ==\n")
r1 <- run(c1, "coder1"); rr2 <- run(c2, "coder2"); out <- rbind(r1, rr2); out[, c("b", "p_KR", "ctx_pct")] <- round(out[, c("b", "p_KR", "ctx_pct")], 3)
print(out, row.names = FALSE)
cat("\nUnits coded 1 (demand / incident / adaptation / materials): coder1", colSums(c1[codes]), "| coder2", colSums(c2[codes]), "\n")
cat("Phi correlation demand-materials: coder1", r2(cor(c1$TECH_DEMAND, c1$MATERIALS_UNCLEAR)), " coder2", r2(cor(c2$TECH_DEMAND, c2$MATERIALS_UNCLEAR)), "\n")
