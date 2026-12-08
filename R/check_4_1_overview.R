# Check of section 4.1 (Overview) of the DIGITAL FIRST transnational paper
# Read-only. Base R only.
# Usage (R console, from the repository root):  source("R/check_4_1_overview.R")
# Solo lee datos; no modifica nada. Solo usa R base.

base <- Sys.getenv("DF_DATA_DIR", unset = "analysis_data")   # private data folder (data/, coding/, national_report_text/, second_coding/); not published
s <- read.csv(file.path(base, "data", "post_students.csv"))
t <- read.csv(file.path(base, "data", "teachers.csv"))

r2 <- function(x) round(x, 2)

## ---- 1. Students: confidence (CONF) and appraisal of activities (ACT) ----
cat("\n== Students: n with data ==\n")
print(c(CONF = sum(!is.na(s$CONF)), ACT = sum(!is.na(s$ACT))))

cat("\n== Overall mean and SD ==\n")
print(r2(sapply(s[c("CONF", "ACT")], function(x) c(M = mean(x, na.rm = TRUE), SD = sd(x, na.rm = TRUE)))))

cat("\n== By level ==\n")
print(r2(sapply(s[c("CONF", "ACT")], function(x) tapply(x, s$Secondary, mean, na.rm = TRUE))))  # rows: 0 = primary, 1 = secondary

## ---- 2. Confidence items ----
cat("\n== Means of the 8 CONF items ==\n")
items <- paste0("CONF_0", 1:8, "_SCORE")
im <- sapply(s[items], mean, na.rm = TRUE)
print(r2(im))
cat("Highest:", names(which.max(im)), r2(max(im)), "| lowest:", names(which.min(im)), r2(min(im)), "\n")
# Item wording is in docs/instrument_items.md.

## ---- 3. Range of unit means ----
um <- data.frame(CONF = tapply(s$CONF, s$Unit, mean, na.rm = TRUE),
                 ACT  = tapply(s$ACT,  s$Unit, mean, na.rm = TRUE))
cat("\n== Units:", nrow(um), "==\n")
print(r2(sapply(um, range)))   # row 1 = minimum, row 2 = maximum

## ---- 4. Teachers ----
cat("\n== Teachers: n, mean and SD by dimension ==\n")
tv <- c("T_CON", "T_STR", "T_PED", "T_OPP", "T_MAT", "T_OUT", "T_WEA")
print(r2(sapply(t[tv], function(x) c(n = sum(!is.na(x)), M = mean(x, na.rm = TRUE), SD = sd(x, na.rm = TRUE)))))
