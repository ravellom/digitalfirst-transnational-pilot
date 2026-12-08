# DIGITAL FIRST transnational pilot: analysis code and results log

Code and verification log behind the manuscript on the DIGITAL FIRST transnational pilot (Erasmus+ project 101132761; 27 implementation units in 10 countries). The repository contains the R and Python analysis scripts, the instrument item lists, a data dictionary, a synthetic dataset with the same structure as the real data, and `RESULTS.md`, the log of every R result with its raw console output in `outputs/`.

## Data policy
Participant-level data, the harmonised masters, open-text responses, the national implementation reports and the coders' workbooks are **not published**. `synthetic_data/` reproduces the file structure with simulated values. Numbers obtained on it have no empirical meaning and will not match `RESULTS.md`.

## Structure
```
R/                 analysis scripts (one per manuscript section)
python/            data preparation (masters to analysis files)
docs/              data_dictionary.md, instrument_items.md
synthetic_data/    make_synthetic.py, run_all.R and the simulated analysis_data/ folder
outputs/           raw R outputs recorded in RESULTS.md
RESULTS.md         results log (R is the execution base)
```

## How to run
R scripts take their inputs from environment variables, run from the repository root:

| Variable | Content | Default |
|---|---|---|
| `DF_DATA_DIR` | folder with `data/`, `coding/`, `national_report_text/`, `second_coding/` | `analysis_data` |
| `DF_MASTERS_DIR` | harmonised masters (unpublished) | `masters` |
| `DF_PAIRED_CONTROL` | paired-records control workbook (unpublished) | `paired_control/D6_3_Paired_Analysis_Control_v1.xlsx` |

```
python synthetic_data/make_synthetic.py
DF_DATA_DIR=synthetic_data/analysis_data Rscript R/check_4_2_variance.R
# or run every script and write a log (from an R console, at the repository root)
source("synthetic_data/run_all.R")
```

Workflow: the analysis files are prepared once from the unpublished masters with the two Python scripts (`python/01_build_dataset.py <masters_dir> <out_dir>` and `python/build_derived_files.py <masters_dir> <paired_control_xlsx> <out_dir>`); all checks and results are then produced with the R scripts, and the manuscript was written from `RESULTS.md`.

R packages: lme4, lmerTest, pbkrtest, RLRsim, readxl (and those loaded at the top of each script). Developed with R 4.6.2 and Python 3.10 (pandas, numpy, openpyxl).

## What runs on what
- **Synthetic data**: all R scripts except `R/check_3_psychometrics.R`. `synthetic_data/run_all.R` runs them in sequence and logs each one in `synthetic_data/run_log/` (ignored by git). The last run (R 4.6.2, 8 December 2026) completed all nine scripts without errors; `boundary (singular) fit` messages are expected because the simulated data have almost no contextual variance.
- **Unpublished inputs needed**: `R/check_3_psychometrics.R` (masters and paired-records control), `python/01_build_dataset.py` and `python/build_derived_files.py` (masters and control workbook).
- Real coder workbooks must be named `Second_coding_C2.xlsx` and `Second_coding_C3.xlsx` inside `second_coding/`.

## Notes
- The raw console outputs in `outputs/` were produced by the original Spanish-language versions of the scripts, so their labels are in Spanish; the computations are identical.
- `Programming` and `Infra_constraint` are design flags of the units, not the coded implementation conditions (see `docs/data_dictionary.md`).

## Licence and citation
Code: MIT (`LICENSE`). Documentation and results log: CC BY 4.0. Citation metadata in `CITATION.cff` (paper reference pending).
