# Check of section 4.5 (integration with the implementation evidence), Table 5 and supporting figures
# Read-only (data/, coding/, national_report_text/).
# What it does:
#   1. Quantitative values of Table 5 (coefficients and contextual variance explained, from Table 4)
#   2. Figures cited in the text: extreme units, Cyprus/Croatia among the highest, Spanish units, Portugal and Italy (technical incidents)
#   3. Whether each verbatim quotation used (text and Table 5) appears literally in the national report
#   4. Whether each quoted fragment of the Evidence field of the coding appears in the report of its country
#   5. Time pressure: keyword counts by country (indicative; the final reading is manual)
# Usage (from the repository root, with the private data in place; see README):  source("R/check_4_5_integration.R")

suppressPackageStartupMessages({library(lme4); library(lmerTest)})
base <- Sys.getenv("DF_DATA_DIR", unset = "analysis_data")   # private data folder (data/, coding/, national_report_text/, second_coding/); not published
s  <- read.csv(file.path(base, "data", "post_students.csv"))
cd <- read.csv(file.path(base, "coding", "implementation_context_coding.csv"), stringsAsFactors = FALSE)
codes <- c("TECH_DEMAND", "TECH_INCIDENT", "MAJOR_ADAPT", "MATERIALS_UNCLEAR")
s <- merge(s, cd[, c("Unit", codes)], by = "Unit", all.x = TRUE)
r2 <- function(x) round(x, 2)

## ---- 1. Quantitative values of Table 5 ----
cat("== 1. Table 5, quantitative column (estimate, contextual variance explained) ==\n")
fitm <- function(y, fx, d) lmer(as.formula(paste(y, "~", paste(fx, collapse = " + "), "+ (1|Country) + (1|Unit)")), data = d[!is.na(d[[y]]), ], REML = TRUE)
ctxvar <- function(m) { v <- as.data.frame(VarCorr(m)); sum(v$vcov[v$grp %in% c("Country", "Unit")]) }
tab <- do.call(rbind, lapply(c("CONF", "ACT"), function(y) {
  ctx0 <- ctxvar(fitm(y, "Secondary", s))
  do.call(rbind, lapply(c("MATERIALS_UNCLEAR", "TECH_DEMAND", "TECH_INCIDENT"), function(cod) {
    m <- fitm(y, c("Secondary", cod), s); cf <- coef(summary(m, ddf = "Kenward-Roger"))
    data.frame(outcome = y, code = cod, b = cf[cod, "Estimate"], p_KR = cf[cod, "Pr(>|t|)"], ctx_expl_pct = 100 * (1 - ctxvar(m) / ctx0)) })) }))
tab[, 3:5] <- round(tab[, 3:5], 3); print(tab, row.names = FALSE)

## ---- 2. Figures in the text: unit means ----
cat("\n\n== 2. Unit means (CONF = confidence; ACT = appraisal of activities and materials) ==\n")
agg <- function(d) data.frame(Country = d$Country[1], Topic = d$Topic_Code[1], Level = d$Educational_Level[1], Prog = d$Programming[1],
                              n = nrow(d), CONF = mean(d$CONF, na.rm = TRUE), ACT = mean(d$ACT, na.rm = TRUE))
um <- do.call(rbind, lapply(split(s, s$Unit), agg)); um$Unit <- rownames(um)
um <- merge(um, cd[, c("Unit", codes)], by = "Unit")
um$CONF <- r2(um$CONF); um$ACT <- r2(um$ACT)
print(um[order(-um$ACT), c("Unit", "Country", "Level", "Topic", "Prog", "n", "CONF", "ACT", codes)], row.names = FALSE)
cat("\nOverall mean (students): CONF", r2(mean(s$CONF, na.rm = TRUE)), " ACT", r2(mean(s$ACT, na.rm = TRUE)), "\n")

cat("\n-- Country means (student level) --\n")
cm <- aggregate(cbind(CONF, ACT) ~ Country, data = s, FUN = function(x) mean(x, na.rm = TRUE))
cm$rank_CONF <- rank(-cm$CONF); cm$rank_ACT <- rank(-cm$ACT); cm[, 2:3] <- r2(cm[, 2:3]); print(cm[order(cm$rank_ACT), ], row.names = FALSE)

cat("\n-- Spanish units --\n")
sp <- um[um$Country == "Spain", c("Unit", "Topic", "Prog", "n", "CONF", "ACT", "MATERIALS_UNCLEAR", "TECH_DEMAND")]; print(sp, row.names = FALSE)

cat("\n-- Technical incidents by unit and their mean against the rest --\n")
inc <- um[um$TECH_INCIDENT == 1, c("Unit", "Country", "n", "CONF", "ACT")]; print(inc, row.names = FALSE)
cat("Units with incident: mean CONF", r2(mean(um$CONF[um$TECH_INCIDENT == 1])), " ACT", r2(mean(um$ACT[um$TECH_INCIDENT == 1])),
    "| without incident: CONF", r2(mean(um$CONF[um$TECH_INCIDENT == 0])), " ACT", r2(mean(um$ACT[um$TECH_INCIDENT == 0])), "(unit means, unweighted)\n")
ip <- um[um$Country %in% c("Portugal", "Italy"), c("Unit", "Country", "TECH_INCIDENT", "CONF", "ACT")]; print(ip, row.names = FALSE)

cat("\n-- Implementation without major adaptation (MAJOR_ADAPT = 0) and its ratings --\n")
print(um[um$MAJOR_ADAPT == 0, c("Unit", "Country", "CONF", "ACT")], row.names = FALSE)

## ---- 3. Verbatim quotations (text and Table 5) against the reports ----
norm <- function(x) { x <- gsub("[\u2018\u2019\u201C\u201D`\u00B4]", "'", x); x <- gsub("[\u2010-\u2015]", "-", x)
                      x <- gsub("[[:space:]\u00a0]+", " ", x); tolower(trimws(x)) }
rep_txt <- sapply(list.files(file.path(base, "national_report_text"), "\\.txt$", full.names = TRUE),
                  function(f) norm(paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = " ")))
names(rep_txt) <- sub("\\.txt$", "", basename(names(rep_txt)))
find_in <- function(q, only = NULL) { qq <- norm(q); w <- names(rep_txt); if (!is.null(only)) w <- only
  w[vapply(w, function(k) grepl(qq, rep_txt[[k]], fixed = TRUE), logical(1))] }
cat("\n\n== 3. Verbatim quotations (country cited in the second element) ==\n")
quotes <- list(
  list("fully implemented with minor pedagogical enhancements", "Croatia"),
  list("difficult to master within the allocated time", "Finland"),
  list("lacked clarity and therefore required adaptation", "Finland"),
  list("barriers were not technical but pedagogical and organisational", "Finland"),
  list("too many activities for four 45-minute sessions", "Spain"),
  list("many tasks to complete in just 50 minutes", "Portugal"))
for (q in quotes) { hit <- find_in(q[[1]]); ok <- q[[2]] %in% hit
  cat(sprintf("%-4s \"%s\"  quoted from %s; found in: %s\n", if (ok) "OK" else "CHECK", q[[1]], q[[2]], if (length(hit)) paste(hit, collapse = ", ") else "none"))
  if (!length(hit)) { ch <- unlist(strsplit(rep_txt[[q[[2]]]], "(?<=[.;])\\s+", perl = TRUE)); cand <- agrep(norm(q[[1]]), ch, max.distance = 0.25, value = TRUE)
    if (length(cand)) cat("      similar:", substr(cand[1], 1, 260), "\n") } }

cat("\n-- Keywords by country (read the context if needed) --\n")
kw <- list(Italy = c("block", "firewall", "platform"), Portugal = c("obsolete", "outdated", "connectivity", "internet"),
           Finland = c("microsoft", "login", "minecraft", "did not complete", "not complete", "pedagog"), Spain = c("pedagog", "organisational", "organizational", "prepare"))
for (k in names(kw)) cat(k, ":", paste(sprintf("%s=%d", kw[[k]], sapply(kw[[k]], function(w) lengths(regmatches(rep_txt[[k]], gregexpr(w, rep_txt[[k]], fixed = TRUE))))), collapse = "  "), "\n")

## ---- 4. Traceability: quoted fragments of Evidence against the country report ----
cat("\n\n== 4. Evidence fragments (coding field) not found literally in the country report ==\n")
u2c <- unique(s[, c("Unit", "Country")]); cd <- merge(cd, u2c, by = "Unit")
bad <- 0; tot <- 0
for (i in seq_len(nrow(cd))) {
  fr <- regmatches(cd$Evidence[i], gregexpr('"[^"]+"', cd$Evidence[i]))[[1]]; fr <- gsub('^"|"$', "", fr)
  parts <- unlist(strsplit(fr, "\\s*(\\.\\.\\.|\u2026)\\s*")); parts <- parts[nchar(trimws(parts)) >= 12]
  for (p in parts) { tot <- tot + 1; if (!grepl(norm(p), rep_txt[[cd$Country[i]]], fixed = TRUE)) { bad <- bad + 1
    cat(sprintf("CHECK %s (%s): \"%s\"\n", cd$Unit[i], cd$Country[i], substr(p, 1, 160))) } } }
cat(sprintf("Fragments checked: %d; not found literally: %d\n", tot, bad))

## ---- 5. Time pressure ----
cat("\n\n== 5. Time pressure: keyword matches by country (indicative) ==\n")
pat <- c("time pressure", "time constraint", "limited time", "not enough time", "insufficient time", "lack of time", "short time", "too many activities",
         "too little time", "more time", "tight", "within the allocated time", "in just", "not (have|had) enough time")
cnt <- sapply(names(rep_txt), function(k) sapply(pat, function(p) lengths(regmatches(rep_txt[[k]], gregexpr(p, rep_txt[[k]], perl = TRUE)))))
cnt <- t(cnt); colnames(cnt) <- abbreviate(pat, 8); print(cnt); tt <- rowSums(cnt)
cat("\nTotal matches by country:\n"); print(sort(tt, decreasing = TRUE)); cat("Countries with no match:", paste(names(tt)[tt == 0], collapse = ", "), "\n")
cat("(Deciding whether a country reports time pressure requires manual reading; this count only flags which report to read.)\n")
