# Check of section 4.4 (RQ3): within-student change in the functions (Greece, Cyprus; Spain as reference),
# item-level change in Greece and the independent pre/post contrast. Read-only.
# Usage (from the repository root, with the private data in place; see README):  source("R/check_4_4_paired.R")
suppressPackageStartupMessages({library(lme4); library(lmerTest)})
base <- Sys.getenv("DF_DATA_DIR", unset = "analysis_data")   # private data folder (data/, coding/, national_report_text/, second_coding/); not published
pr <- read.csv(file.path(base, "data", "paired_records.csv"))      # from D6_3_Paired_Analysis_Control_v1.xlsx, 'Include main' = 1 (student-function records)
gi <- read.csv(file.path(base, "data", "greece_items_paired.csv")) # Greek INT/HEU items, pre and post
fl <- read.csv(file.path(base, "data", "function_long.csv"))
r2 <- function(x) round(x, 2); r4 <- function(x) round(x, 4)

## Three versions of the Wilcoxon signed-rank test (zeros dropped; ties present)
p_R      <- function(x) suppressWarnings(wilcox.test(x, exact = FALSE, correct = TRUE )$p.value)  # normal approximation with continuity correction (R default)
p_nocorr <- function(x) suppressWarnings(wilcox.test(x, exact = FALSE, correct = FALSE)$p.value)  # normal approximation without correction
p_exact  <- function(x) {                                                                            # exact sign-flip test on mid-ranks (handles ties)
  d <- x[x != 0]; k <- length(d); if (k > 20) return(NA_real_)   # 2^k combinations: only for small k (Greece, Cyprus)
  r <- rank(abs(d)); V <- sum(r[d > 0]); mu <- k * (k + 1) / 4
  S <- as.matrix(expand.grid(rep(list(c(0, 1)), k))); Vp <- as.vector(S %*% r)
  mean(abs(Vp - mu) >= abs(V - mu) - 1e-9) }

cell_stats <- function(x) {
  n <- length(x); m <- mean(x); s <- sd(x); ci <- t.test(x)$conf.int
  set.seed(1); bs <- replicate(3000, { xb <- sample(x, n, replace = TRUE); if (sd(xb) > 0) mean(xb) / sd(xb) else NA })
  data.frame(n = n, change = m, ci_lo = ci[1], ci_hi = ci[2], dz = m / s, dz_lo = quantile(bs, .025, na.rm = TRUE), dz_hi = quantile(bs, .975, na.rm = TRUE),
             higher = sum(x > 0), same = sum(x == 0), lower = sum(x < 0), p_R = p_R(x), p_nocorr = p_nocorr(x), p_exact = p_exact(x), row.names = NULL)
}

## ---- 1. Paired change by country, level and function ----
cat("== Paired change (post - pre), function index ==\n")
cells <- unique(pr[, c("Country", "Level", "Function")])
res <- do.call(rbind, lapply(seq_len(nrow(cells)), function(i) {
  x <- pr$Change[pr$Country == cells$Country[i] & pr$Level == cells$Level[i] & pr$Function == cells$Function[i]]
  pre <- mean(pr$Pre[pr$Country == cells$Country[i] & pr$Level == cells$Level[i] & pr$Function == cells$Function[i]])
  post <- mean(pr$Post[pr$Country == cells$Country[i] & pr$Level == cells$Level[i] & pr$Function == cells$Function[i]])
  cbind(cells[i, ], pre = pre, post = post, cell_stats(x)) }))
nw <- res$Country != "Spain"   # new evidence (Greece, Cyprus); Spain is cited from its own paper
for (v in c("p_R", "p_nocorr", "p_exact")) res[[paste0("holm_", sub("p_", "", v))]] <- NA
for (v in c("p_R", "p_nocorr", "p_exact")) res[nw, paste0("holm_", sub("p_", "", v))] <- p.adjust(res[nw, v], "holm")
num <- sapply(res, is.numeric); res[num] <- lapply(res[num], function(z) round(z, 4))
print(res[order(res$Country, res$Function), ], row.names = FALSE)

## ---- 2. Greek items ----
cat("\n\n== Greece, change by item ==\n")
its <- c("FUN_INT_01", "FUN_INT_02", "FUN_HEU_01", "FUN_HEU_02")
ir <- do.call(rbind, lapply(its, function(it) { x <- gi[[paste0(it, "_SCORE_post")]] - gi[[paste0(it, "_SCORE_pre")]]; x <- x[!is.na(x)]
  data.frame(item = it, n = length(x), change = mean(x), dz = mean(x) / sd(x), p_R = p_R(x), p_nocorr = p_nocorr(x), p_exact = p_exact(x)) }))
ir[-1] <- lapply(ir[-1], function(z) round(z, 4)); print(ir, row.names = FALSE)

## ---- 3. Independent pre/post contrast, within units ----
cat("\n\n== Independent pre/post contrast (post - pre) ==\n")
ind <- function(d, form) { m <- lmer(form, data = d, REML = TRUE); cf <- coef(summary(m, ddf = "Kenward-Roger"))
  ci <- tryCatch(confint(m, method = "profile", parm = "beta_", oldNames = FALSE, quiet = TRUE)["Post", ], error = function(e) c(NA, NA))
  data.frame(b = cf["Post", "Estimate"], ci_lo = ci[1], ci_hi = ci[2], p_KR = cf["Post", "Pr(>|t|)"], singular = isSingular(m), row.names = NULL) }
out <- list(cbind(Function = "All", n_pre = sum(fl$Wave == "Pre"), n_post = sum(fl$Wave == "Post"), units = length(unique(fl$Unit)), ind(fl, FUN ~ Post + (1|Country) + (1|Unit))))
for (fc in c("REP", "IMA", "HEU", "REG")) { g <- fl[fl$Function == fc, ]
  out[[fc]] <- cbind(Function = fc, n_pre = sum(g$Wave == "Pre"), n_post = sum(g$Wave == "Post"), units = length(unique(g$Unit)), ind(g, FUN ~ Post + (1|Unit))) }
o <- do.call(rbind, out); o[sapply(o, is.numeric)] <- lapply(o[sapply(o, is.numeric)], function(z) round(z, 4)); print(o, row.names = FALSE)
cat("\nHEU: units with pre/post data:\n"); print(table(fl$Unit[fl$Function == "HEU"], fl$Wave[fl$Function == "HEU"]))
