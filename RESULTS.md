# Results log — DIGITAL FIRST transnational paper

Companion repository for the study of the transnational pilot of the DIGITAL FIRST functional approach (Erasmus+ 101132761).
This file is the execution base of the paper. It records, section by section, the results computed in R, the script that produces them and the output file that supports them.

**Status legend:** `R-OK` run in R and recorded here · `PENDING` not yet run (no rows are pending at present).

**Data policy.** Participant-level data are not published. The repository contains scripts, table structures, a data dictionary and a synthetic dataset with the same structure so that scripts can be run end to end.

**Software.** R 4.6.2; lme4 2.1-0, lmerTest 3.2-1, pbkrtest 0.5.5, RLRsim 3.1-9, Matrix 1.7-6. Runs dated 2026-11-08 and 2026-11-09.

| Section | Content | Script | Status |
|---|---|---|---|
| 4.1 | Overview: descriptive statistics, students and teachers | `R/check_4_1_overview.R` | R-OK |
| 4.2 | Common and contextual variance (RQ1), Table 3 | `R/check_4_2_variance.R` | R-OK |
| 4.3 | Implementation conditions (RQ2), Table 4 | `R/check_4_3_conditions.R`, `R/check_4_3_diagnostics.R`, `R/check_4_3_group_and_length.R` | R-OK |
| 4.4 | Paired change and independent contrast (RQ3), Table 6 and Fig. 3 | `R/check_4_4_paired.R` | R-OK |
| 4.5 | Integration with implementation evidence, Table 5 | `R/check_4_5_integration.R` | R-OK; time pressure read manually |
| 3.4–3.5 | Reliability, analytic records and pre–post linkage | `R/check_3_psychometrics.R` | R-OK |
| 3.6 | Inter-coder agreement (three coders) and sensitivity of Table 4 | `R/check_3_6_second_coder.R`, `R/check_3_6_three_coders.R` | R-OK |

## 3.4–3.5 Reliability, analytic records and linkage

**Script** `R/check_3_psychometrics.R` (requires `readxl`, `psych`); **output** [`outputs/3_psychometrics_R_output.txt`](outputs/3_psychometrics_R_output.txt). Reads the harmonised masters (Annexes 1–4) and the paired-analysis control workbook; writes nothing.

**Confidence and appraisal scales** (complete cases; alpha with 500-resample percentile bootstrap, seed 1; omega from a one-factor maximum-likelihood model on the item correlations).

| Level | Scale | Items | n | Alpha [95% CI] | Omega | Loadings |
|---|---|---|---|---|---|---|
| Primary | Confidence | 8 | 258 | .889 [.848, .917] | .891 | .65–.79 |
| Primary | Appraisal | 7 | 250 | .928 [.899, .947] | .928 | .72–.85 |
| Secondary | Confidence | 8 | 315 | .890 [.861, .913] | .891 | .65–.75 |
| Secondary | Appraisal | 7 | 311 | .917 [.893, .936] | .917 | .71–.82 |

**Function indices** (two items per function; Pearson r between the items and the Spearman–Brown coefficient 2r/(1+r); pre and post records pooled).

| Function | n | r | Spearman–Brown |
|---|---|---|---|
| Interactional (Greece only) | 40 | −.09 | −.19 |
| Regulatory | 228 | .65 | .79 |
| Representational | 303 | .29 | .45 |
| Heuristic | 215 | .13 | .22 |
| Imaginative | 487 | .57 | .73 |
| Instrumental | 43 | .62 | .77 |

The personal function has three items: alpha = .92 (n = 20, Cyprus excluded because its form merged two items). By wave, Spearman–Brown: interactional −.92 (pre) and .02 (post), regulatory .72 and .88, representational .32 and .53, heuristic .20 and .26, imaginative .70 and .76, instrumental .91 and .43. Because Greek students contribute a pre and a post record, the pooled coefficients are not independent observations.

**Analytic records.**

| Quantity | Result |
|---|---|
| Function records, pre / post | 757 / 599 (Greek cohort measured on two functions) |
| Post-pilot student records | 589; with confidence 582, with appraisal 577 (at least four valid items) |
| Records by function, pre / post | HEU 129 / 86; IMA 283 / 204; INS 24 / 19; INT 20 / 20; PER 20 / 20; REG 116 / 112; REP 165 / 138 |

**Pre–post linkage** (control workbook, sheet "Paired Records", one row per student and function).

| Country | Student-function rows | Students | Included in the main analysis |
|---|---|---|---|
| Spain | 129 | 129 | 127 |
| Greece | 40 | 20 | 20 |
| Cyprus | 10 | 10 | 10 |
| Total | 179 | 159 | 157 |

Two Spanish students lack the two target items in both waves and are excluded from the main index (`Include main` = 0).

---

## 3.6 Inter-coder agreement and sensitivity of Table 4

**Scripts** `R/check_3_6_second_coder.R` (first and second coder) and `R/check_3_6_three_coders.R` (all three coders; requires `readxl`, `lme4`, `lmerTest`); **outputs** [`outputs/3_6_second_coder_R_output.txt`](outputs/3_6_second_coder_R_output.txt) and [`outputs/3_6_three_coders_R_output.txt`](outputs/3_6_three_coders_R_output.txt). The first coding (C1, `coding/implementation_context_coding.csv`) was done by the research team. Two further coders (C2 = `Second_coding_C2.xlsx`, C3 = `Second_coding_C3.xlsx`), blind to the questionnaire results and to the other coders' codes, coded the 27 units independently from the national reports. The coding workbooks are not published because they contain report excerpts. All 40 excerpts supplied by C2 appear literally in the reports. Bootstrap intervals resample units (2,000 resamples, seed 1).

**Agreement among the three coders.**

| Code | Units coded 1 (C1 / C2 / C3) | κ C1–C2 / C1–C3 / C2–C3 | Fleiss κ [95% bootstrap CI] | Krippendorff α | Unanimous units |
|---|---|---|---|---|---|
| Technical incident | 8 / 8 / 8 | 1.00 / 1.00 / 1.00 | 1.00 | 1.00 | 100% |
| Unclear materials | 11 / 13 / 9 | .85 / .68 / .70 | .74 [.50, .94] | .75 | 81% |
| Technical demand | 9 / 5 / 6 | .62 / .55 / .89 | .67 [.27, .91] | .67 | 81% |
| Major adaptation | 21 / 14 / 12 | .47 / .37 / .85 | .54 [.30, .75] | .55 | 67% |

For C1 against C2 alone: technical demand κ = .62 [.27, .91] (85% agreement), major adaptation κ = .47 [.18, .75] (74%), unclear materials κ = .85 [.63, 1.00] (93%); PABAK .70, .48, .85 and AC1 .76, .52, .85.

**Units without unanimous agreement** (C1 / C2 / C3).
- Technical demand: LI-P-T05 (0/0/1); SL-P-T07, SL-S-T07, SP-P-T07, SP-S-T07 (1/0/0).
- Major adaptation: FI-P-T08, FI-S-T08, IT-S-T04, PO-P-T03, PO-P-T10, PO-S-T03, PO-S-T10 (1/0/0); SL-P-T07, SL-S-T07 (1/1/0).
- Unclear materials: FI-P-T08, SL-P-T07, SL-S-T07 (1/1/0); FI-P-T09 (0/1/0); LI-P-T05 (0/1/1).

C2 and C3 agree closely with each other on technical demand (κ = .89) and major adaptation (κ = .85); C1 applied the broadest criterion for both. Notes from the disagreements: C2 and C3 do not classify the creative-production units (topic 7) as requiring a programming environment, and count recommended future reductions (Portugal) and rewritten instructions (Finland) as something other than adaptation made during the pilot; the Italian report places the slower pace in the artificial-intelligence sessions (topic 6), not in IT-S-T04; the Finnish report states that the materials of Scenario 9 "were perceived as less clear and user-friendly" (FI-P-T09). The majority vote (two of three) equals C2 for technical demand and major adaptation, and differs from C1 only for LI-P-T05 in unclear materials.

**Units coded 1 (demand / incident / adaptation / unclear) and φ between demand and unclear materials.**

| Coding | Units coded 1 | φ |
|---|---|---|
| C1 | 9 / 8 / 21 / 11 | .85 |
| C2 | 5 / 8 / 14 / 13 | .49 |
| C3 | 6 / 8 / 12 / 9 | .57 |
| Majority vote | 5 / 8 / 14 / 12 | .53 |

**Table 4 re-estimated with each coding** (one model per code, level controlled; Kenward–Roger p in brackets; contextual variance explained in %). Five models are singular fits; no profile intervals were computed. Confidence / appraisal.

| Condition | C1 | C2 | C3 | Majority vote |
|---|---|---|---|---|
| Technical demand | −0.33 (.029), 34% / −0.50 (.009), 35% | −0.29 (.098), 19% / −0.50 (.031), 25% | −0.43 (.017), 28% / −0.68 (.003), 38% | −0.29 (.098), 19% / −0.50 (.031), 25% |
| Technical incident | 0.07 (.749) / 0.13 (.634), none | identical | identical | identical |
| Major adaptation | −0.49 (.021), 34% / −0.62 (.019), 31% | −0.21 (.289), 3% / −0.18 (.454), 0.3% | −0.19 (.302), none / −0.19 (.410), none | −0.21 (.289), 3% / −0.18 (.454), 0.3% |
| Unclear materials | −0.45 (.006), 51% / −0.52 (.011), 42% | −0.52 (.004), 62% / −0.58 (.007), 55% | −0.50 (.003), 51% / −0.66 (.002), 44% | −0.54 (.002), 66% / −0.62 (.003), 60% |
| Joint model: technical demand | −0.01 (.968) / −0.15 (.650) | −0.11 (.508) / −0.24 (.272) | −0.12 (.580) / −0.35 (.198) | −0.05 (.786) / −0.19 (.380) |
| Joint model: unclear materials | −0.44 (.093) / −0.41 (.222) | −0.48 (.012) / −0.49 (.030) | −0.43 (.053) / −0.44 (.091) | −0.52 (.007) / −0.54 (.021) |

**Reading.** The association with unclear materials holds with every coding (single-code estimates −0.45 to −0.66, all p ≤ .011) and is larger with the majority vote, which explains 66% and 60% of the contextual variance. In the joint model it is significant with C2 and with the majority vote, borderline with C3 and not significant with C1, whose overlap between conditions is largest (φ = .85). Technical demand is weaker with the majority vote and does not survive the joint model. The association with major adaptation holds only with C1; it is not significant with C2, C3 or the majority vote, so it depends on the coding threshold. Technical incidents give identical results because all coders agreed on every unit. Agreement for major adaptation is moderate and prevalence is high (21 of 27 units coded 1 by C1), which lowers κ; PABAK and AC1 are reported for that reason. Table 4 in the manuscript keeps the first coder's codes as the main analysis; the majority-vote results are reported as a sensitivity analysis. Disagreements have not been resolved by consensus, and `coding/implementation_context_coding.csv` is unchanged.

---

## 4.1 Overview

**Instruments.** Student post-pilot questionnaires (Annexes 3 and 4 of D5.3): confidence (8 items, `CONF_01`–`CONF_08`) and appraisal of activities and materials (7 items, `ACT_01`–`ACT_07`). Teacher questionnaire (Annex 8 of D5.3): scales for pedagogical relevance (`PED`), content relevance (`CON`), materials (`MAT`, 3 items), observed outcomes (`OUT`, 5), strengths (`STR`, 5), weaknesses (`WEA`, 4), opportunities (`OPP`, 4) and threats (`THR`, 4). Scale sections follow the questionnaire; scores are simple item means.

**Scoring rules.**
- Student `CONF` and `ACT` = mean of the items answered, computed only if at least 4 items were answered.
- Teacher `PED` and `CON` = mean of the items of the function(s) the teacher implemented (4 to 8 items; seven functions × 4 items in the instrument). Other teacher scales have fixed items and no missing data.
- Reported means are means of individual scores (students or teachers), not weighted by unit.

| Quantity | Result |
|---|---|
| Students with data (confidence / appraisal) | 582 / 577 |
| Confidence M (SD); primary; secondary | 4.04 (0.70); 4.13; 3.96 |
| Appraisal M (SD); primary; secondary | 3.91 (0.84); 4.08; 3.77 |
| Highest / lowest confidence item | `CONF_04` 4.23 / `CONF_06` 3.87 |
| Unit means range, confidence (27 units) | 3.28–4.84 |
| Unit means range, appraisal (27 units) | 2.62–4.84 |
| Teachers (n = 45): CON / STR / PED / OPP / MAT / OUT / WEA | 4.41 / 4.34 / 4.32 / 4.23 / 4.17 / 3.96 / 3.96 (SD for MAT 0.91) |

**Notes.**
- Item wording checked against the D5.3 deliverable and the Item_Dictionary sheets of the harmonised masters: `CONF_04` = "use technology responsibly and safely", `CONF_06` = "expressing ideas through digital media".
- Mean of teacher scale scores equals the pooled item mean in all seven scales (no item-level missingness effect).
- `ACT` combines engagement (items 1–2), critical thinking (3) and materials (items 4–7); it is a heterogeneous scale.
- Teacher scales are section-based and were not independently validated; reliability coefficients are descriptive (3–5 items, n = 45).

**Output:** [`outputs/4_1_overview_R_output.txt`](outputs/4_1_overview_R_output.txt).

---

## 4.2 Common and contextual variance (RQ1)

**Model.** Three-level random-intercept model (students in 27 implementation units in 10 countries), REML, `lme4`/`lmerTest`. Variance components tested with likelihood-ratio tests (REML, same fixed effects) against a 50:50 mixture of χ²(0) and χ²(1). Educational-level effect with Kenward–Roger degrees of freedom.

| Outcome | Grand mean | Country var (ICC) | Unit var (ICC) | Residual | Contextual ICC | Secondary vs primary b (SE) |
|---|---|---|---|---|---|---|
| Confidence (n = 582) | 4.13 | 0.047 (.10) | 0.056 (.11) | 0.393 | .21 | −0.22 (0.10), p = .04 |
| Appraisal (n = 577) | 4.00 | 0.031 (.04) | 0.142 (.19) | 0.573 | .23 | −0.36 (0.15), p = .02 |

Likelihood-ratio tests: confidence, country χ² = 3.74 (p = .027), unit χ² = 19.84 (p < .001); appraisal, country χ² = 0.68 (p = .204), unit χ² = 41.98 (p < .001). Contextual ICC after controlling educational level: .212 (confidence) and .217 (appraisal).

| Test (country variance) | Mixture χ² | Exact RLRT (`RLRsim`) |
|---|---|---|
| Confidence | χ² = 3.74, p = .027 | RLRT = 3.74, p = .017 |
| Appraisal | χ² = 0.68, p = .204 | RLRT = 0.68, p = .155 |

Unit variance: p < .001 under both procedures (the exact test returns p = 0 numerically). Both procedures lead to the same conclusions (country variance significant for confidence, not for appraisal).

**Notes.**
- "Grand mean" is the model intercept and differs from the raw means in 4.1 (4.04 and 3.91) because it weights units and countries differently.
- With 10 countries the country variance is imprecise and the mixture-χ² reference is approximate; the exact test is the sensitivity check.
- A Python implementation (own REML) and an earlier R run (`results_R/model_output.txt`, 2026-11-03) agree with these values to the third decimal.

**Output:** [`outputs/4_2_variance_R_output.txt`](outputs/4_2_variance_R_output.txt).

---

## 4.3 Implementation conditions and contextual variance (RQ2)

**Model.** For each coded condition (`TECH_DEMAND`, `TECH_INCIDENT`, `MAJOR_ADAPT`, `MATERIALS_UNCLEAR`), a three-level random-intercept model (REML) with educational level and the condition as fixed effects. 95% profile-likelihood intervals, Kenward–Roger p-values, contextual variance explained = reduction in country + unit variance relative to the model with level only. Sensitivity: leave-one-country-out, exclusion of unit FI-S-T08, demand × level interaction, residual contextual variance, teacher ratings aggregated by unit.

**Output:** [`outputs/4_3_conditions_R_output.txt`](outputs/4_3_conditions_R_output.txt). The run gives 18 "boundary (singular) fit" warnings: in several models (mostly appraisal) a variance component is estimated at zero, which makes profile intervals less stable.

**Coding of units** (27 units): coded 1 for technical demand / technical incident / major adaptation / unclear materials = 9 / 8 / 21 / 11. Cross-tab demand × unclear materials: demand 0 → unclear 0 = 16, unclear 1 = 2; demand 1 → unclear 0 = 0, unclear 1 = 9; φ = .85. The two units with unclear materials and no technical demand are SP-P-T04 and SP-S-T04. `MAJOR_ADAPT` = 0 in CR-P-T03, CR-P-T10, CR-S-T03, CR-S-T10, CY-S-T01 and FI-P-T09.

**Table 4** (b, 95% profile CI, contextual variance explained; Kenward–Roger p in brackets where relevant).

| Condition | Confidence | Appraisal |
|---|---|---|
| Technical demand | −0.33 [−0.61, −0.04], 34% | −0.50 [−0.79, −0.18], 35% |
| Technical incident | 0.07 [−0.30, 0.44], no reduction (−9%) | 0.13 [−0.33, 0.61], no reduction (−9%) |
| Major adaptation | −0.49 [−0.82, −0.15], 34% | −0.62 [−1.05, −0.22], 31% |
| Unclear materials | −0.45 [−0.67, −0.21], 51% (p = .006) | −0.52 [−0.79, −0.25], 42% (p = .011) |
| Joint model: technical demand | −0.01 [−0.40, 0.38], 47% (p = .97) | −0.15 [−0.65, 0.36], 39% (p = .65) |
| Joint model: unclear materials | −0.44 [−0.83, −0.05] (p = .09) | −0.40 [−0.89, 0.08] (p = .22) |

**Sensitivity analyses.**

| Analysis | Result |
|---|---|
| Leave-one-country-out | incident 0.02 to 0.18; unclear materials −0.36 to −0.56 (confidence), −0.41 to −0.67 (appraisal); demand weakest without Finland (−0.18, confidence) |
| Without FI-S-T08, point estimates | unclear materials −0.37 / −0.43; demand −0.20 / −0.33 |
| Without FI-S-T08, profile intervals | unclear materials [−0.61, −0.09] / [−0.67, −0.15]; demand [−0.50, 0.06] / [−0.65, 0.00] |
| Demand × level interaction | −0.04 [−0.51, 0.40] / −0.15 [−0.73, 0.43] |
| Residual contextual variance with unclear materials + level | 12% / 14%; country ICC .02 / 0 |
| Teacher ratings by unit (WEA, MAT, OUT) | none significant (all p_KR ≥ .14) |
| Spearman, teacher materials vs student outcome (26 units) | ρ = .57 (confidence), .47 (appraisal) |

**Diagnostics** ([`outputs/4_3_diagnostics_R_output.txt`](outputs/4_3_diagnostics_R_output.txt)).

1. *Adaptation, confidence.* Contextual variance explained = 34.49%.
2. *Demand, appraisal.* The model is a singular fit (country variance 0.000; unit 0.1030; residual 0.5724). Profile interval [−0.791, −0.176] with both `bobyqa` and `Nelder_Mead`. Parametric bootstrap (500 simulations, seed 1) = [−0.788, −0.202]. The limits differ by about 0.03 and all exclude zero. The run of 2026-11-03 gave [−0.7905, −0.2096] (lme4 version at that time unknown).
3. *Intervals without FI-S-T08.* Profile intervals with 3 decimals: unclear materials [−0.611, −0.085] and [−0.670, −0.147]; demand [−0.497, 0.064] (confidence) and [−0.650, 0.000] (appraisal). The last upper limit touches zero. Wald-type intervals from the Python implementation are wider.
4. *Spearman and ties.* Teacher materials ratings (`T_MAT`) are means of 1–9 records, and mathematically equal values are stored with floating-point noise (e.g. 3.3333333333333333 vs 3.3333333333333335). The default CSV reader in Python merged one such pair (ρ = .5933), R kept them apart (ρ = .5966), and neither handles the ties correctly. Rounding to 8 decimals gives 15 distinct values and ρ = .57 and .47 (n = 26 units; cross-checked in Python with exact parsing). `check_4_3_conditions.R` rounds before ranking.
5. *26 units, not 27, in the teacher analyses.* FI-S-T08 (Finnish secondary) has no teacher record (both Finnish teacher records are primary) and SL-S-T05 has teacher data but no post-pilot student data. The teacher-rating analyses omit the lowest-rated unit.

**Group-class sensitivity and report length** ([`outputs/4_3_group_and_length_R_output.txt`](outputs/4_3_group_and_length_R_output.txt)).

| Item | Result |
|---|---|
| Subset with group identifier | 274 students, 7 countries, 21 groups (17 units) |
| Four-level ICC, confidence (country / unit / group) | .074 / .092 / .198 |
| Four-level ICC, appraisal | .032 / .109 / .297 |
| Unclear materials, four-level estimate | −0.63 (confidence), −1.02 (appraisal) |
| Profile intervals for those estimates | [−1.12, −0.14], [−1.59, −0.45] (Python Wald: [−1.35, 0.08], [−1.87, −0.18]) |
| Report length range | 825 to 4,923 words |
| Mean words, units with / without technical demand | 3,325 vs 3,379 |
| Mean words, units with / without unclear materials | 3,471 vs 3,285 |
| Codes by report length | the three shortest reports (Cyprus, Bulgaria, Greece) recorded no technical demand, incident or unclear materials; Bulgaria and Greece recorded major adaptation; the longest report (Croatia) recorded none of the four |

6. *Group-level intervals.* Both four-level models are singular fits, and the units with unclear materials in this subset are only the two Finnish units (FI-P-T08, FI-S-T08), so the effect cannot be separated from Finland. The profile intervals are narrower than the Python ones and exclude zero, but they should not be read as precision; no interval is reported for this model.
7. *Word counts.* The national reports contain non-breaking spaces (U+00A0): 32 in the Croatian report and 17 in the Finnish one. Counting them as separators gives 4,923 and 2,755 words (Python). The R output recorded in this log did not split on U+00A0 and gave 4,901 and 2,738 (means 3,321 vs 3,373 and 3,468 vs 3,279); the Python count is the reference for the word totals.
8. *Coding versus report length.* Units with any code equal to 1, by country: Bulgaria 100%, Greece 100%, Cyprus 0%, Croatia 0%.

---

## 4.4 Paired change and independent pre/post contrast (RQ3)

**Script** `R/check_4_4_paired.R`; **output** [`outputs/4_4_paired_R_output.txt`](outputs/4_4_paired_R_output.txt).

**Data and tests.** Paired records with `Include main = 1` (177 pairs: Spain 127, Greece 20, Cyprus 10, plus complete data). Change = post − pre of the function index; t-based 95% CI; dz = mean change / SD of change with percentile bootstrap CI (3,000 resamples, seed 1); Wilcoxon signed-rank test in three versions (normal approximation with continuity correction, without, and exact sign-flip on mid-ranks, computed only up to 20 non-zero differences). Holm correction across the three Greece/Cyprus cells; Spanish cells are shown for reference and are not in the Holm family.

| Country, level, function | n | Pre | Post | Change [95% CI] | dz [bootstrap CI] | Higher / same / lower | p (R default / exact) | Holm p (R default / exact) |
|---|---|---|---|---|---|---|---|---|
| Greece, secondary, INT | 20 | 4.125 | 4.500 | +0.375 [0.10, 0.65] | 0.64 [0.22, 1.33] | 12 / 4 / 4 | .0113 / .0099 | .034 / .030 |
| Greece, secondary, HEU | 20 | 4.025 | 4.375 | +0.350 [0.10, 0.60] | 0.65 [0.22, 1.26] | 11 / 6 / 3 | .0127 / .0121 | .034 / .030 |
| Cyprus, secondary, PER | 10 | 3.200 | 4.300 | +1.100 [0.18, 2.02] | 0.85 [0.46, 1.60] | 5 / 5 / 0 | .0568 / .0625 | .057 / .0625 |
| Spain, primary, IMA | 17 | 3.588 | 3.647 | +0.059 [−0.47, 0.59] | 0.06 [−0.53, 0.52] | 5 / 5 / 7 | .873 / .859 | — |
| Spain, secondary, IMA | 46 | 3.674 | 3.902 | +0.228 [−0.03, 0.49] | 0.26 [−0.03, 0.64] | 24 / 12 / 10 | .040 / — | — |
| Spain, primary, REP | 16 | 2.844 | 3.469 | +0.625 [0.23, 1.02] | 0.84 [0.41, 1.49] | 11 / 3 / 2 | .0084 / .0071 | — |
| Spain, secondary, REP | 48 | 3.479 | 3.698 | +0.219 [−0.06, 0.49] | 0.23 [−0.06, 0.58] | 23 / 11 / 14 | .056 / — | — |

The Wilcoxon version without continuity correction gives p = .0105 and .0116 (Greece) and .0412 (Cyprus); the exact test gives .0625 for Cyprus. Cyprus has only five non-zero differences, so the exact version is the appropriate one and is the one reported.

**Greek items (sensitivity, n = 20 each).**

| Item | Change | dz | p (R default / no correction / exact) |
|---|---|---|---|
| FUN_INT_01 | +0.25 | 0.39 | .120 / .096 / .188 |
| FUN_INT_02 | +0.50 | 0.50 | .043 / .040 / .051 |
| FUN_HEU_01 | +0.35 | 0.34 | .143 / .134 / .150 |
| FUN_HEU_02 | +0.35 | 0.38 | .115 / .106 / .143 |

All four items moved in the same direction. None is significant under the exact test.

**Independent pre/post contrast** (mixed model with random intercept for unit, plus country for "All"; Kenward–Roger tests; profile CIs; no singular fits).

| Function | n pre | n post | Units | b | 95% CI | p (KR) |
|---|---|---|---|---|---|---|
| All | 757 | 599 | 28 | +0.22 | [0.14, 0.31] | < .001 |
| REP | 165 | 138 | 7 | +0.40 | [0.23, 0.58] | < .001 |
| IMA | 283 | 204 | 8 | +0.25 | [0.09, 0.41] | .003 |
| HEU | 129 | 86 | 5 | +0.03 | [−0.17, 0.24] | .78 |
| REG | 116 | 112 | 4 | +0.08 | [−0.11, 0.28] | .41 |

HEU units with data by wave (pre / post): GR-S-T02T06 20/20; IT-S-T06 12/12; LI-P-T05 46/34; SL-P-T05 27/20; SL-S-T05 24/0 (the Slovenian secondary cohort completed the pre-pilot questionnaire only).

**Notes.**
- Spanish cells are reported in the separate Spanish paper. Pooling them with Greece and Cyprus was evaluated and not adopted: Spain shares no function with Greece (INT, HEU) or Cyprus (PER); Spain would account for 81% of the pooled pairs; under a seven-test Holm none of the cells remains below .05 (Spain primary REP .053; Greece .063; others ≥ .156). A random-effects summary of dz over the seven cells (0.43 [0.22, 0.64], τ² = .031, I² = .40) is available if needed.
- The R warnings "'oldNames' is deprecated" come from a package and do not affect results.

---

## 4.5 Integration with implementation evidence

**Script** `R/check_4_5_integration.R`; **output** [`outputs/4_5_integration_R_output.txt`](outputs/4_5_integration_R_output.txt). The section is mostly qualitative; the script verifies the figures behind the joint display (Table 5), the unit-level statements, and the traceability of every quotation.

**Quantitative column of Table 5** (one model per condition, controlling for educational level; Kenward–Roger p; contextual variance explained). These are the same models as Table 4.

| Condition | Confidence b (p), variance explained | Appraisal b (p), variance explained |
|---|---|---|
| Unclear materials | −0.448 (.006), 50.6% | −0.521 (.011), 41.8% |
| Technical demand | −0.330 (.029), 34.3% | −0.500 (.009), 35.3% |
| Technical incident | 0.068 (.749), −9.2% | 0.126 (.634), −9.1% |

**Unit means** (27 units; confidence / appraisal): highest appraisal CR-P-T10 (n = 21) 4.83 / 4.84, then CR-P-T03 4.84 / 4.76, FI-P-T09 4.39 / 4.48; lowest FI-S-T08 (n = 13) 3.28 / 2.62, then SL-P-T05 3.79 / 3.53 and SP-S-T07 3.88 / 3.57. Overall student means: confidence 4.04, appraisal 3.91.

| Country | Confidence (rank) | Appraisal (rank) |
|---|---|---|
| Cyprus | 4.41 (2) | 4.37 (1) |
| Croatia | 4.53 (1) | 4.37 (2) |
| Greece | 4.41 (3) | 4.35 (3) |
| Bulgaria | 4.38 (4) | 4.21 (4) |
| Portugal | 4.05 (6) | 4.03 (5) |
| Italy | 4.25 (5) | 3.89 (6) |
| Slovenia | 3.92 (7) | 3.80 (7) |
| Spain | 3.82 (10) | 3.71 (8) |
| Lithuania | 3.85 (9) | 3.69 (9) |
| Finland | 3.87 (8) | 3.56 (10) |

- Units implemented without major adaptation (`MAJOR_ADAPT` = 0): CR-P-T03 4.84 / 4.76, CR-P-T10 4.83 / 4.84, CR-S-T03 4.27 / 3.89, CR-S-T10 4.28 / 4.46, CY-S-T01 4.41 / 4.37, FI-P-T09 4.39 / 4.48.
- Spanish units with unclear materials and no technical demand (media literacy, `T04`): SP-P-T04 3.89 / 3.83 and SP-S-T04 3.80 / 3.76, both below the overall means. The two Spanish programming units (`T07`) also have unclear materials and technical demand: SP-P-T07 3.70 / 3.83, SP-S-T07 3.88 / 3.57.
- Units with a technical incident (8, in Italy, Lithuania and Portugal): mean of unit means 4.12 / 4.02; without incident 4.13 / 4.00. Italy (IT-S-T04, IT-S-T06) 4.41 / 3.88 and 4.10 / 3.89; Portugal (PO-P-T03, PO-P-T10, PO-S-T03, PO-S-T10) 4.24 / 4.22, 4.28 / 4.40, 3.69 / 3.57, 4.18 / 4.22.

**Quotations in the text and in Table 5** (searched literally in the national report of the country cited, after normalising spaces and quotation marks).

| Quotation | Country | Found |
|---|---|---|
| "fully implemented with minor pedagogical enhancements" | Croatia | yes |
| "difficult to master within the allocated time" | Finland | yes |
| "lacked clarity and therefore required adaptation" | Finland | yes |
| "too many activities for four 45-minute sessions" | Spain | yes |
| "many tasks to complete in just 50 minutes" | Portugal | yes |
| "the main barriers to implementation were not technical but pedagogical and organisational" | Finland | yes (full sentence: "Taken together, the findings suggest that the main barriers to implementation were not technical but pedagogical and organisational") |

**Traceability of the coding.** Of the 52 quoted fragments (≥ 12 characters) in the `Evidence` field of the coding file, 50 appear literally in the report of the unit's country. The other two are not verbatim report text: FI-P-T09 is a paraphrase of the Finnish report's statement that Scenario 9 "received consistently positive evaluations", and SP-S-T07 quotes a teacher from the Spanish paper (T3), not the national report.

**Keyword checks on the reports.** Italy: "platform" 4 matches, none for "block" or "firewall" in these exact forms. Portugal: "obsolete" 3, "internet" 6. Finland: "microsoft" 1, "login" 1, "minecraft" 8, "pedagog" 6. Spain: "pedagog" 12, "prepare" 2.

**Time pressure (reported in 9 of 10 countries).** The keyword count (time constraint, limited time, more time, too many activities, etc.) gives matches in eight reports (Croatia 11, Portugal 8, Finland 7, Slovenia 6, Spain 5, Lithuania 4, Greece 1, Italy 1) and none in Bulgaria and Cyprus. Reading the contexts: Bulgaria reports "limited classroom time" that required selecting and adapting activities to fit four teaching hours; Greece reports that time constraints forced the selection of scenario parts; Italy reports sessions starting with less time for hands-on practice than planned. Cyprus mentions only a "short delivering time" within a positive statement and reports no time pressure. Nine countries therefore report time pressure; Cyprus does not.

---

## Repository structure

```
R/                 analysis scripts (inputs via DF_DATA_DIR, DF_MASTERS_DIR, DF_PAIRED_CONTROL)
python/            data preparation (masters to analysis files)
docs/              data dictionary, instrument item lists
synthetic_data/    simulated dataset with the same structure (clearly labelled)
outputs/           raw R console outputs behind this log
RESULTS.md         this file
```

Not published: participant-level data, harmonised masters, the `Lineage` sheets (open-text responses), unreleased partner material and the coder workbooks. Short literal excerpts from the national reports are reproduced in this log for traceability of the coding.
