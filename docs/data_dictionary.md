# Data dictionary

The participant-level files are **not published**. `synthetic_data/` reproduces the same file and column structure with simulated values so that the code can be inspected and run. All files are CSV (UTF-8) unless stated.

## Conventions
- **Record_ID** `DF-A0X-CC-NNNN` (annex, country code, running number). **Unit** `CC-L-TNN` (country, level P/S, topic; the Greek unit `GR-S-T02T06` covers two topics).
- **Function codes** PER, INT, REG, REP, HEU, IMA, INS (instructional function of the unit). Topics T01–T10.
- **Scoring** Likert 1–5. Index scores are item means; a student index is computed only when at least 4 items are answered (see `RESULTS.md`, 4.1).
- `Programming` and `Infra_constraint` are **design flags** of the unit, not the coded implementation conditions (those are in the coding file).

## data/post_students.csv (one row per post-pilot student)
Record_ID, Country, Educational_Level, Secondary (0/1), Topic_Code, Function_Code, Unit, Programming, Infra_constraint, CONF (confidence index, 8 items), ACT (actitude index, 7 items), CONF_n and ACT_n (items in the index), CONF_01–08_SCORE, ACT_01–07_SCORE, T_PED, T_CON, T_MAT, T_OUT, T_STR, T_WEA, T_OPP, T_THR (teacher-unit means merged by Unit), T_records (number of teacher records in the unit).

## data/function_long.csv (function index, pre and post)
Record_ID, Country, Level, Topic, Function, Unit, Wave (Pre/Post), Pair_ID, FUN (index), n_items, Post (0/1).

## data/teachers.csv and data/teacher_units.csv
Teacher records (Record_ID, Country, Educational_Level, Topic_Code, Unit, T_PED…T_THR, TCH_WEA_01–04_SCORE) and unit means (Unit, T_PED…T_THR, T_records).

## data/post_groups.csv
Record_ID, Group_ID (class group, available for 17 units; empty otherwise).

## data/paired_records.csv and data/greece_items_paired.csv
Paired pre/post records: Country, Pair_ID, Level, Function, Pre, Post, Change. Greek item level: Pair_ID plus FUN_INT_01/02 and FUN_HEU_01/02 `_SCORE_pre` / `_SCORE_post`.

## coding/implementation_context_coding.csv (first coder)
Unit, Tools_reported, Dose_reported, TECH_DEMAND, TECH_INCIDENT, MAJOR_ADAPT, MATERIALS_UNCLEAR (0/1), Evidence (excerpt from the national report; placeholder in the synthetic file).

## second_coding/Second_coding_C2.xlsx and _C3.xlsx
Sheet `Coding`: Unit, Country, Level, Topic, then one 0/1 column and one Excerpt column for each of the four conditions, and Notes.

## national_report_text/<Country>.txt
Plain text of the national implementation reports (placeholders in the synthetic set).
