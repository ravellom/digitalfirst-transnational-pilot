# Check of section 4.3: (1) sensitivity with a fourth level (class group) and (2) length of the national reports against the codes.
# Read-only (data/post_students.csv, data/post_groups.csv, coding/..., national_report_text/*.txt).
# Note: the reports contain non-breaking spaces (U+00A0); they are counted as word separators (otherwise the Croatian and Finnish reports are undercounted).
# Usage (from the repository root, with the private data in place; see README):  source("R/check_4_3_group_and_length.R")
suppressPackageStartupMessages({library(lme4); library(lmerTest)})
base <- Sys.getenv("DF_DATA_DIR", unset = "analysis_data")   # private data folder (data/, coding/, national_report_text/, second_coding/); not published
s  <- read.csv(file.path(base, "data", "post_students.csv"))
gr <- read.csv(file.path(base, "data", "post_groups.csv"))          # Record_ID, Group_ID (from the post-pilot masters)
cd <- read.csv(file.path(base, "coding", "implementation_context_coding.csv"))
codes <- c("TECH_DEMAND", "TECH_INCIDENT", "MAJOR_ADAPT", "MATERIALS_UNCLEAR")
r2 <- function(x) round(x, 2); r3 <- function(x) round(x, 3)

## ---- 1. Fourth level: class group (countries with a group identifier) ----
g <- merge(merge(s, gr, by = "Record_ID"), cd[, c("Unit", codes)], by = "Unit")
g <- g[!is.na(g$Group_ID) & g$Group_ID != "", ]
cat("== Subset with group identifier ==\n")
print(c(students = nrow(g), countries = length(unique(g$Country)), groups = length(unique(g$Group_ID)), units = length(unique(g$Unit))))
icc <- function(m) { v <- as.data.frame(VarCorr(m)); setNames(v$vcov / sum(v$vcov), v$grp) }
for (y in c("CONF", "ACT")) {
  d <- g[!is.na(g[[y]]), ]
  m4 <- lmer(as.formula(paste(y, "~ 1 + (1|Country) + (1|Unit) + (1|Group_ID)")), data = d, REML = TRUE)
  m3 <- lmer(as.formula(paste(y, "~ 1 + (1|Country) + (1|Unit)")), data = d, REML = TRUE)
  cat("\n#####", y, "| n =", nrow(d), "#####\nICC 4 levels:  "); print(r3(icc(m4)))
  cat("ICC 3 levels (same subset): "); print(r3(icc(m3)))
  e <- lmer(as.formula(paste(y, "~ Secondary + MATERIALS_UNCLEAR + (1|Country) + (1|Unit) + (1|Group_ID)")), data = d, REML = TRUE)
  ci <- tryCatch(confint(e, method = "profile", parm = "beta_", oldNames = FALSE, quiet = TRUE)["MATERIALS_UNCLEAR", ], error = function(err) c(NA, NA))
  cat("MATERIALS_UNCLEAR, 4 levels: b =", r2(fixef(e)[["MATERIALS_UNCLEAR"]]), " profile CI [", r2(ci[1]), ",", r2(ci[2]), "]  singular? ", isSingular(e), "\n")
}
cat("Units with MATERIALS_UNCLEAR=1 in this subset:", sort(unique(g$Unit[g$MATERIALS_UNCLEAR == 1])), "\n")

## ---- 2. Report length (words) and codes ----
cat("\n\n== Words per report ==\n")
f <- list.files(file.path(base, "national_report_text"), pattern = "\\.txt$", full.names = TRUE)
wc <- sapply(f, function(x) length(strsplit(trimws(paste(readLines(x, warn = FALSE, encoding = "UTF-8"), collapse = " ")), "[[:space:]\u00a0]+", perl = FALSE)[[1]]))
names(wc) <- sub("\\.txt$", "", basename(f)); print(sort(wc))
cm <- c(BU = "Bulgaria", CR = "Croatia", CY = "Cyprus", FI = "Finland", GR = "Greece", IT = "Italy", LI = "Lithuania", PO = "Portugal", SL = "Slovenia", SP = "Spain")
cd$words <- wc[cm[substr(cd$Unit, 1, 2)]]
cat("\nMean words of the unit's country report, by code value\n")
for (k in codes) { cat(k, ": code 0 =", round(mean(cd$words[cd[[k]] == 0])), "| code 1 =", round(mean(cd$words[cd[[k]] == 1])), "\n") }
cat("\nShare of units with any code = 1, by country:\n")
print(tapply(rowSums(cd[codes]) > 0, substr(cd$Unit, 1, 2), mean))
