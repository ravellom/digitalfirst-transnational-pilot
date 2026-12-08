# Check of section 3.6 with three coders: agreement and sensitivity of Table 4 to the majority vote
# Read-only. Packages: readxl, lme4, lmerTest
# What it does:
#   1. Agreement: pairwise Cohen's kappa, Fleiss' kappa, Krippendorff's alpha (nominal), % of units with unanimous agreement; bootstrap CIs over units
#   2. Units without unanimous agreement, with the three codes
#   3. Table 4 re-estimated with each coder's codes and with the majority vote (2 of 3); joint demand + materials model
# Coders: C1 = first coder (implementation_context_coding.csv); C2 = Second_coding_C2.xlsx; C3 = Second_coding_C3.xlsx
# Usage (from the repository root, with the private data in place; see README):  source("R/check_3_6_three_coders.R")

suppressPackageStartupMessages({library(readxl); library(lme4); library(lmerTest)})
base <- Sys.getenv("DF_DATA_DIR", unset = "analysis_data")   # private data folder (data/, coding/, national_report_text/, second_coding/); not published
codes <- c("TECH_DEMAND", "TECH_INCIDENT", "MAJOR_ADAPT", "MATERIALS_UNCLEAR")
rd <- function(f) { x <- as.data.frame(read_excel(file.path(base, "second_coding", f), sheet = "Coding")); names(x) <- sub(" \\(0/1\\)$", "", names(x))
  x <- x[, c("Unit", codes)]; for (v in codes) x[[v]] <- as.integer(x[[v]]); x }
C1 <- read.csv(file.path(base, "coding", "implementation_context_coding.csv"), stringsAsFactors = FALSE)[, c("Unit", codes)]
C2 <- rd("Second_coding_C2.xlsx"); C3 <- rd("Second_coding_C3.xlsx")
units <- C1$Unit; C2 <- C2[match(units, C2$Unit), ]; C3 <- C3[match(units, C3$Unit), ]; stopifnot(nrow(C1) == 27, !anyNA(C2$Unit), !anyNA(C3$Unit))
r2 <- function(x) round(x, 2)

kap  <- function(x, y) { po <- mean(x == y); pe <- mean(x) * mean(y) + (1 - mean(x)) * (1 - mean(y)); if (pe < 1) (po - pe) / (1 - pe) else NA_real_ }
fleiss <- function(X) { k <- ncol(X); s <- rowSums(X); P <- (s^2 + (k - s)^2 - k) / (k * (k - 1)); p1 <- mean(X); pe <- p1^2 + (1 - p1)^2; if (pe < 1) (mean(P) - pe) / (1 - pe) else NA_real_ }
kalpha <- function(X) { k <- ncol(X); s <- rowSums(X); N <- length(X); Do <- sum(s * (k - s) * 2 / (k - 1)) / N; p1 <- mean(X); De <- 2 * p1 * (1 - p1) * N / (N - 1)
  if (De > 0) 1 - Do / De else NA_real_ }

## ---- 1. Agreement ----
cat("== 1. Agreement among the three coders (27 units) ==\n")
set.seed(1)
tab <- do.call(rbind, lapply(codes, function(cd) {
  X <- cbind(C1[[cd]], C2[[cd]], C3[[cd]])
  bs <- replicate(2000, { i <- sample(27, replace = TRUE); c(fleiss(X[i, ]), kalpha(X[i, ])) })
  data.frame(code = cd, n1 = sum(X[, 1]), n2 = sum(X[, 2]), n3 = sum(X[, 3]), k12 = r2(kap(X[, 1], X[, 2])), k13 = r2(kap(X[, 1], X[, 3])), k23 = r2(kap(X[, 2], X[, 3])),
             fleiss = r2(fleiss(X)), fl_lo = r2(quantile(bs[1, ], .025, na.rm = TRUE)), fl_hi = r2(quantile(bs[1, ], .975, na.rm = TRUE)),
             kalpha = r2(kalpha(X)), unanim_pct = round(100 * mean(rowSums(X) %% 3 == 0)), row.names = NULL) }))
print(tab, row.names = FALSE)
cat("(Bootstrap CI over units for Fleiss, 2000 resamples, seed 1; INCIDENT has no disagreements)\n")

## ---- 2. Units without unanimous agreement ----
cat("\n\n== 2. Units without unanimous agreement (codes C1 / C2 / C3) ==\n")
for (cd in codes) { X <- cbind(C1[[cd]], C2[[cd]], C3[[cd]]); w <- which(rowSums(X) %% 3 != 0)
  cat(sprintf("%-18s %s\n", cd, if (length(w)) paste(sprintf("%s (%d/%d/%d)", units[w], X[w, 1], X[w, 2], X[w, 3]), collapse = ", ") else "none")) }

## ---- 3. Table 4 with each coding and with the majority vote ----
MAJ <- data.frame(Unit = units); for (cd in codes) MAJ[[cd]] <- as.integer(rowSums(cbind(C1[[cd]], C2[[cd]], C3[[cd]])) >= 2)
cat("\n\nUnits coded 1 (demand / incident / adaptation / materials):\n")
for (nm in c("C1", "C2", "C3", "MAJ")) cat(sprintf("%-4s %s   phi demand-materials = %.2f\n", nm, paste(colSums(get(nm)[codes]), collapse = " / "),
                                              cor(get(nm)$TECH_DEMAND, get(nm)$MATERIALS_UNCLEAR)))
s <- read.csv(file.path(base, "data", "post_students.csv"))
fitm <- function(y, fx, d) lmer(as.formula(paste(y, "~", paste(fx, collapse = " + "), "+ (1|Country) + (1|Unit)")), data = d[!is.na(d[[y]]), ], REML = TRUE)
ctxvar <- function(mod) { v <- as.data.frame(VarCorr(mod)); sum(v$vcov[v$grp %in% c("Country", "Unit")]) }
run <- function(cdf, label) {
  d <- merge(s, cdf, by = "Unit", all.x = TRUE); stopifnot(!anyNA(d[codes]))
  do.call(rbind, lapply(c("CONF", "ACT"), function(y) { ctx0 <- ctxvar(fitm(y, "Secondary", d))
    one <- do.call(rbind, lapply(codes, function(cd) { mod <- fitm(y, c("Secondary", cd), d); cf <- coef(summary(mod, ddf = "Kenward-Roger"))
      data.frame(coder = label, outcome = y, model = cd, b = cf[cd, "Estimate"], p_KR = cf[cd, "Pr(>|t|)"], ctx_pct = 100 * (1 - ctxvar(mod) / ctx0)) }))
    mod <- fitm(y, c("Secondary", "TECH_DEMAND", "MATERIALS_UNCLEAR"), d); cf <- coef(summary(mod, ddf = "Kenward-Roger")); k <- c("TECH_DEMAND", "MATERIALS_UNCLEAR")
    rbind(one, data.frame(coder = label, outcome = y, model = c("JOINT DEMAND", "JOINT UNCLEAR"), b = cf[k, "Estimate"], p_KR = cf[k, "Pr(>|t|)"], ctx_pct = 100 * (1 - ctxvar(mod) / ctx0))) })) }
cat("\n== 3. Table 4 (one model per code, level controlled; KR p; contextual variance explained, %) ==\n")
cat("A 'singular fit' warning may appear when a model does not converge; profile intervals are not computed.\n")
out <- rbind(run(C1, "C1"), run(C2, "C2"), run(C3, "C3"), run(MAJ, "MAJ")); out[, c("b", "p_KR", "ctx_pct")] <- round(out[, c("b", "p_KR", "ctx_pct")], 3)
print(out, row.names = FALSE)
