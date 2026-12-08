# Smoke test: run every R check on the synthetic dataset and log the outcome.
# Usage (R console, from the repository root):  source("synthetic_data/run_all.R")
# Results have no empirical meaning; the goal is to confirm that the scripts run without errors.
# R/check_3_psychometrics.R is skipped because it needs the unpublished masters.

Sys.setenv(DF_DATA_DIR = "synthetic_data/analysis_data")
logdir <- "synthetic_data/run_log"
dir.create(logdir, showWarnings = FALSE)

scripts <- sort(list.files("R", pattern = "\\.R$", full.names = TRUE))
scripts <- scripts[basename(scripts) != "check_3_psychometrics.R"]

res <- data.frame(script = character(), status = character(), seconds = numeric(), message = character(), stringsAsFactors = FALSE)
for (f in scripts) {
  con <- file(file.path(logdir, sub("\\.R$", ".txt", basename(f))), open = "wt")
  sink(con); sink(con, type = "message")
  t0 <- Sys.time()
  out <- tryCatch({ source(f, local = new.env(), echo = FALSE); "OK" },
                  error = function(e) paste("ERROR:", conditionMessage(e)))
  secs <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
  sink(type = "message"); sink(); close(con)
  res[nrow(res) + 1, ] <- list(basename(f), if (out == "OK") "OK" else "FAILED", secs, if (out == "OK") "" else out)
}

print(res, row.names = FALSE)
write.csv(res, file.path(logdir, "summary.csv"), row.names = FALSE)
writeLines(capture.output(sessionInfo()), file.path(logdir, "sessionInfo.txt"))
cat("\nLogs in", logdir, "\n")
