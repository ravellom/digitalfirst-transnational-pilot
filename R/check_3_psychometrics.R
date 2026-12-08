# Check of sections 3.4-3.5 (instruments and data preparation): reliability and record flow
# Read-only. Packages: readxl, psych   (install.packages(c("readxl", "psych")) if missing)
# What it does:
#   1. Internal consistency of confidence (8 items) and appraisal of activities and materials (7 items) by level: alpha, omega (one factor, ML), loadings
#   2. Reliability of the function indices (2 items; PER 3 items): correlation, Spearman-Brown, alpha; by function and by wave
#   3. Analytic records: pre and post function records, students with confidence / appraisal scores
#   4. Pre-post linkage: linked students (Spain, Greece, Cyprus) and students with complete data
# Usage (from the repository root, with the private data in place; see README):  source("R/check_3_psychometrics.R")

suppressPackageStartupMessages({library(readxl); library(psych)})
base <- Sys.getenv("DF_DATA_DIR", unset = "analysis_data")   # private data folder (data/, coding/, national_report_text/, second_coding/); not published
mdir <- Sys.getenv("DF_MASTERS_DIR", unset = "masters")   # harmonised masters (not published)
ctrl <- Sys.getenv("DF_PAIRED_CONTROL", unset = "paired_control/D6_3_Paired_Analysis_Control_v1.xlsx")   # verified paired records (not published)
r2 <- function(x) round(x, 2)
s <- read.csv(file.path(base, "data", "post_students.csv"))

## ---- 1. Confidence and appraisal: alpha and omega by level (complete cases) ----
alpha_raw <- function(X) { k <- ncol(X); k / (k - 1) * (1 - sum(apply(X, 2, var)) / var(rowSums(X))) }
omega1 <- function(X) { f <- fa(X, nfactors = 1, fm = "ml", warnings = FALSE); l <- as.vector(f$loadings); l <- l * sign(sum(l))
  c(omega = sum(l)^2 / (sum(l)^2 + sum(1 - l^2)), min_load = min(l), max_load = max(l)) }
cat("== 1. Internal consistency, complete cases ==\n")
rows <- list()
for (lev in c("Primary", "Secondary")) for (sc in c("CONF", "ACT")) {
  k <- if (sc == "CONF") 8 else 7
  X <- s[s$Educational_Level == lev, sprintf("%s_%02d_SCORE", sc, 1:k)]; X <- X[complete.cases(X), ]
  o <- omega1(X); set.seed(1)
  bs <- replicate(500, alpha_raw(X[sample(nrow(X), replace = TRUE), ]))
  rows[[length(rows) + 1]] <- data.frame(Level = lev, Scale = sc, items = k, n_complete = nrow(X), alpha = alpha_raw(X),
                                         alpha_lo = quantile(bs, .025), alpha_hi = quantile(bs, .975), omega = o["omega"], min_load = o["min_load"], max_load = o["max_load"], row.names = NULL)
}
res1 <- do.call(rbind, rows); res1[, 5:10] <- round(res1[, 5:10], 3); print(res1, row.names = FALSE)

## ---- 2. Function indices ----
cat("\n\n== 2. Function indices: correlation between the two items and Spearman-Brown ==\n")
ff <- c("DF_T63_Annex01_Pre_Primary_Master_EN_v2.xlsx", "DF_T63_Annex02_Pre_Secondary_Master_EN_v2.xlsx",
        "DF_T63_Annex03_Post_Primary_Master_EN_v2.xlsx", "DF_T63_Annex04_Post_Secondary_Master_EN_v2.xlsx")
dl <- lapply(ff, function(f) { x <- as.data.frame(read_excel(file.path(mdir, f), sheet = "Data"))
  sc <- grep("^FUN_.*_SCORE$", names(x), value = TRUE); for (v in sc) x[[v]] <- as.numeric(x[[v]])
  x$Wave <- if (grepl("Pre", f)) "Pre" else "Post"; x[, c("Country", "Wave", sc)] })
allc <- unique(unlist(lapply(dl, names)))
d <- do.call(rbind, lapply(dl, function(x) { for (v in setdiff(allc, names(x))) x[[v]] <- NA_real_; x[, allc] }))
rel <- function(dd, fc) { x <- dd[, paste0("FUN_", fc, c("_01_SCORE", "_02_SCORE"))]; x <- x[complete.cases(x), ]
  r <- cor(x[, 1], x[, 2]); data.frame(Function = fc, n = nrow(x), r = r2(r), SB = r2(2 * r / (1 + r))) }
fcs <- c("INT", "REG", "REP", "HEU", "IMA", "INS")
cat("\n-- Pre and post pooled --\n"); print(do.call(rbind, lapply(fcs, function(fc) rel(d, fc))), row.names = FALSE)
cat("\n-- By wave --\n")
print(do.call(rbind, lapply(c("Pre", "Post"), function(w) cbind(Wave = w, do.call(rbind, lapply(fcs, function(fc) rel(d[d$Wave == w, ], fc)))))), row.names = FALSE)
x <- d[d$Country != "Cyprus", paste0("FUN_PER_0", 1:3, "_SCORE")]; x <- x[complete.cases(x), ]
cat("\nPER (3 items, excluding Cyprus): n =", nrow(x), " alpha =", r2(alpha_raw(x)), "\n")
cat("Note: Greek rows enter twice (pre and post of the same student), so the pooled correlation is not independent.\n")

## ---- 3. Analytic records ----
cat("\n\n== 3. Analytic records ==\n")
fl <- read.csv(file.path(base, "data", "function_long.csv"))
print(table(Wave = fl$Wave)); cat("Students with CONF:", sum(!is.na(s$CONF)), " with ACT:", sum(!is.na(s$ACT)), " (post records:", nrow(s), ")\n")
cat("Function records by function and wave:\n"); print(table(fl$Function, fl$Wave))

## ---- 4. Pre-post linkage ----
cat("\n\n== 4. Linkage ==\n")
raw <- as.data.frame(read_excel(ctrl, sheet = "Paired Records", col_names = FALSE))
h <- which(raw[[1]] == "Country")[1]; nm <- as.character(unlist(raw[h, ])); pr <- raw[(h + 1):nrow(raw), ]; names(pr) <- nm
pr <- pr[!is.na(pr$Country) & pr$Country %in% c("Spain", "Greece", "Cyprus"), ]
cat("Rows (student x function) by country:\n"); print(table(pr$Country))
idc <- grep("ID|code|Code|Pair", nm, value = TRUE); cat("Identifier columns detected:", paste(idc, collapse = ", "), "\n")
stud <- pr$Country == "Greece"
cat("Linked students (Greece = rows/2, two functions each):  Spain", sum(pr$Country == "Spain"), " Greece", sum(pr$Country == "Greece") / 2, " Cyprus", sum(pr$Country == "Cyprus"),
    " Total", sum(pr$Country == "Spain") + sum(pr$Country == "Greece") / 2 + sum(pr$Country == "Cyprus"), "\n")
inc <- as.numeric(pr[["Include main"]]); cat("Include main = 1 by country (student x function):\n"); print(table(pr$Country, inc))
cat("Students with complete data in at least one function:",
    sum(pr$Country == "Spain" & inc == 1) + sum(pr$Country == "Greece" & inc == 1) / 2 + sum(pr$Country == "Cyprus" & inc == 1), "\n")
