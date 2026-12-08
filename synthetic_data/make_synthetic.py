"""Synthetic dataset with the same file structure as the private analysis data (no real participant data).

Usage (from the repository root):   python synthetic_data/make_synthetic.py
Writes synthetic_data/analysis_data/ with data/, coding/, national_report_text/, second_coding/.
Then point the scripts at it:        DF_DATA_DIR=synthetic_data/analysis_data   (R scripts)
                                    cd synthetic_data/analysis_data && python ../../python/04_rq2_context.py   (Python scripts)

Values are simulated (three-level structure: country, implementation unit, student, plus modest effects of educational level and of
the coded implementation conditions). They have no empirical meaning and the numbers will NOT match RESULTS.md.
The unit list (country, level, topic, function) is the study design, not participant data.
Scripts that need the unpublished harmonised masters, the paired-records control workbook or the real national reports
(R/check_3_psychometrics.R, python/01_build_dataset.py, python/build_derived_files.py, python/02_models.py, python/07_v5_checks.py)
cannot be run on this dataset."""
import pathlib
import numpy as np
import pandas as pd

OUT = pathlib.Path(__file__).parent / 'analysis_data'
for d in ('data', 'coding', 'national_report_text', 'second_coding'):
    (OUT / d).mkdir(parents=True, exist_ok=True)
rng = np.random.default_rng(20261109)

# ---- design: unit, country, level, topic, functions, programming flag, infrastructure flag, number of class groups ----
U = [  # unit, country, level, topic, functions, prog, infra, groups
    ('BU-P-T01', 'Bulgaria', 'Primary', 'T01', 'PER', 0, 0, 1), ('BU-S-T09', 'Bulgaria', 'Secondary', 'T09', 'INS', 0, 0, 1),
    ('CR-P-T03', 'Croatia', 'Primary', 'T03', 'REG', 0, 0, 1), ('CR-P-T10', 'Croatia', 'Primary', 'T10', 'REP', 0, 0, 2),
    ('CR-S-T03', 'Croatia', 'Secondary', 'T03', 'REG', 0, 0, 2), ('CR-S-T10', 'Croatia', 'Secondary', 'T10', 'REP', 0, 0, 1),
    ('CY-S-T01', 'Cyprus', 'Secondary', 'T01', 'PER', 0, 0, 1),
    ('FI-P-T08', 'Finland', 'Primary', 'T08', 'IMA', 1, 0, 1), ('FI-P-T09', 'Finland', 'Primary', 'T09', 'INS', 0, 0, 1),
    ('FI-S-T08', 'Finland', 'Secondary', 'T08', 'IMA', 1, 0, 1),
    ('GR-S-T02T06', 'Greece', 'Secondary', 'T02;T06', 'INT;HEU', 0, 0, 1),
    ('IT-S-T04', 'Italy', 'Secondary', 'T04', 'REP', 0, 1, 1), ('IT-S-T06', 'Italy', 'Secondary', 'T06', 'HEU', 0, 1, 1),
    ('LI-P-T05', 'Lithuania', 'Primary', 'T05', 'HEU', 1, 1, 0), ('LI-P-T08', 'Lithuania', 'Primary', 'T08', 'IMA', 1, 1, 0),
    ('LI-S-T08', 'Lithuania', 'Secondary', 'T08', 'IMA', 1, 1, 0),
    ('PO-P-T03', 'Portugal', 'Primary', 'T03', 'REG', 0, 1, 2), ('PO-P-T10', 'Portugal', 'Primary', 'T10', 'REP', 0, 1, 1),
    ('PO-S-T03', 'Portugal', 'Secondary', 'T03', 'REG', 0, 1, 2), ('PO-S-T10', 'Portugal', 'Secondary', 'T10', 'REP', 0, 1, 1),
    ('SL-P-T05', 'Slovenia', 'Primary', 'T05', 'HEU', 1, 0, 0), ('SL-P-T07', 'Slovenia', 'Primary', 'T07', 'IMA', 1, 0, 0),
    ('SL-S-T07', 'Slovenia', 'Secondary', 'T07', 'IMA', 1, 0, 0),
    ('SP-P-T04', 'Spain', 'Primary', 'T04', 'REP', 0, 0, 0), ('SP-P-T07', 'Spain', 'Primary', 'T07', 'IMA', 1, 0, 0),
    ('SP-S-T04', 'Spain', 'Secondary', 'T04', 'REP', 0, 0, 0), ('SP-S-T07', 'Spain', 'Secondary', 'T07', 'IMA', 1, 0, 0)]
CC = {'Bulgaria': 'BG', 'Croatia': 'HR', 'Cyprus': 'CY', 'Finland': 'FI', 'Greece': 'GR', 'Italy': 'IT', 'Lithuania': 'LT', 'Portugal': 'PT', 'Slovenia': 'SI', 'Spain': 'ES'}
countries = sorted({u[1] for u in U})
ceff = {c: rng.normal(0, .20) for c in countries}
ueff = {u[0]: rng.normal(0, .25) for u in U}
codes = {u[0]: dict(TECH_DEMAND=int(u[5] == 1), TECH_INCIDENT=int(u[6] == 1 and rng.random() < .7), MAJOR_ADAPT=int(rng.random() < .75),
                    MATERIALS_UNCLEAR=int(u[5] == 1 and rng.random() < .8)) for u in U}
items = lambda lat, k: np.clip(np.round(lat[:, None] + rng.normal(0, .6, (len(lat), k))), 1, 5)

# ---- teachers (one to a few records per unit; one unit without student data, one student unit without teacher data) ----
tunits = [u for u in U if u[0] != 'FI-S-T08'] + [('SL-S-T05', 'Slovenia', 'Secondary', 'T05', 'HEU', 1, 0, 0)]
trows = []
for u in tunits:
    for i in range(int(rng.integers(1, 4))):
        base = 4.3 - .35 * codes.get(u[0], {'MATERIALS_UNCLEAR': 0})['MATERIALS_UNCLEAR'] + rng.normal(0, .3)
        sc = {k: float(np.clip(np.round((base + rng.normal(0, .3)) * 4) / 4, 1, 5)) for k in ('PED', 'CON', 'MAT', 'OUT', 'STR', 'WEA', 'OPP', 'THR')}
        wea = np.clip(np.round(base + rng.normal(0, .8, 4)), 1, 5)
        trows.append({'Record_ID': f'DF-A08-{CC[u[1]]}-{len(trows) + 1:04d}', 'Country': u[1], 'Educational_Level': u[2], 'Topic_Code': u[3], 'Unit': u[0],
                      **{f'T_{k}': v for k, v in sc.items()}, **{f'TCH_WEA_{j + 1:02d}_SCORE': int(w) for j, w in enumerate(wea)}})
T = pd.DataFrame(trows)
TN = [f'T_{k}' for k in ('PED', 'CON', 'MAT', 'OUT', 'STR', 'WEA', 'OPP', 'THR')]
TU = T.groupby('Unit')[TN].mean(); TU['T_records'] = T.groupby('Unit').size()
T.to_csv(OUT / 'data/teachers.csv', index=False); TU.to_csv(OUT / 'data/teacher_units.csv')

# ---- post-pilot students ----
srows, grows = [], []
for u in U:
    n = int(rng.integers(8, 40)); sec = int(u[2] == 'Secondary')
    lat = 4.1 + ceff[u[1]] + ueff[u[0]] - .15 * sec - .35 * codes[u[0]]['MATERIALS_UNCLEAR'] - .10 * codes[u[0]]['TECH_DEMAND'] + rng.normal(0, .55, n)
    C = items(lat, 8); A = items(lat - .1 + rng.normal(0, .3, n), 7)
    C[rng.random(C.shape) < .03] = np.nan; A[rng.random(A.shape) < .03] = np.nan
    tr = TU.loc[u[0]] if u[0] in TU.index else None
    for i in range(n):
        cn, an = int(np.sum(~np.isnan(C[i]))), int(np.sum(~np.isnan(A[i])))
        rid = f"DF-A0{4 if sec else 3}-{CC[u[1]]}-{len(srows) + 1:04d}"
        srows.append({'Record_ID': rid, 'Country': u[1], 'Educational_Level': u[2], 'Secondary': sec, 'Topic_Code': u[3], 'Function_Code': u[4], 'Unit': u[0],
                      'Programming': u[5], 'Infra_constraint': u[6], 'CONF': np.nanmean(C[i]) if cn >= 4 else np.nan, 'ACT': np.nanmean(A[i]) if an >= 4 else np.nan,
                      'CONF_n': 8, 'ACT_n': 7, **{f'CONF_{j + 1:02d}_SCORE': C[i, j] for j in range(8)}, **{f'ACT_{j + 1:02d}_SCORE': A[i, j] for j in range(7)},
                      **{k: (tr[k] if tr is not None else np.nan) for k in TN}, 'T_records': (tr['T_records'] if tr is not None else np.nan)})
        grows.append({'Record_ID': rid, 'Group_ID': f"{CC[u[1]]}-GRP-{u[2][0]}-{u[3].replace(';', '')}-{int(rng.integers(1, u[7] + 1)):02d}" if u[7] else np.nan})
S = pd.DataFrame(srows); S.to_csv(OUT / 'data/post_students.csv', index=False); pd.DataFrame(grows).to_csv(OUT / 'data/post_groups.csv', index=False)

# ---- Greek item-level pairs and paired records (Spain, Greece, Cyprus) ----
gi = {'Pair_ID': [f'DF-GR-PAIR-{i + 1:03d}' for i in range(20)]}
ab = rng.normal(0, .5, 20)
for w, shift in (('pre', 0), ('post', .35)):
    for it in ('FUN_INT_01_SCORE', 'FUN_INT_02_SCORE', 'FUN_HEU_01_SCORE', 'FUN_HEU_02_SCORE'):
        gi[f'{it}_{w}'] = np.clip(np.round(4 + ab + shift + rng.normal(0, .7, 20)), 1, 5)
G = pd.DataFrame(gi); G = G[['Pair_ID'] + [f'{it}_pre' for it in ('FUN_INT_01_SCORE', 'FUN_INT_02_SCORE', 'FUN_HEU_01_SCORE', 'FUN_HEU_02_SCORE')]
                         + [f'{it}_post' for it in ('FUN_INT_01_SCORE', 'FUN_INT_02_SCORE', 'FUN_HEU_01_SCORE', 'FUN_HEU_02_SCORE')]]
G.to_csv(OUT / 'data/greece_items_paired.csv', index=False)
P = []
for _, r in G.iterrows():
    for f in ('INT', 'HEU'):
        pre = (r[f'FUN_{f}_01_SCORE_pre'] + r[f'FUN_{f}_02_SCORE_pre']) / 2; post = (r[f'FUN_{f}_01_SCORE_post'] + r[f'FUN_{f}_02_SCORE_post']) / 2
        P.append(('Greece', r.Pair_ID, 'Secondary', f, pre, post, post - pre))
for i in range(10):
    pre = float(np.clip(np.round(3.2 + rng.normal(0, .8)), 1, 5)); post = float(np.clip(np.round(pre + 1 + rng.normal(0, .8)), 1, 5)); P.append(('Cyprus', f'CY-{i + 1:02d}', 'Secondary', 'PER', pre, post, post - pre))
for lvl, k, fn in (('Primary', 17, 'IMA'), ('Primary', 16, 'REP'), ('Secondary', 46, 'IMA'), ('Secondary', 48, 'REP')):
    for i in range(k):
        pre = float(np.clip(np.round((3.4 + rng.normal(0, .8)) * 2) / 2, 1, 5)); post = float(np.clip(np.round((pre + .2 + rng.normal(0, .8)) * 2) / 2, 1, 5))
        P.append(('Spain', f'ES-{lvl[0]}{fn}{i + 1:03d}', lvl, fn, pre, post, post - pre))
pd.DataFrame(P, columns=['Country', 'Pair_ID', 'Level', 'Function', 'Pre', 'Post', 'Change']).to_csv(OUT / 'data/paired_records.csv', index=False)

# ---- function records, pre and post (independent samples, one unit measured only before) ----
fl = []
for u in U + [('SL-S-T05', 'Slovenia', 'Secondary', 'T05', 'HEU', 1, 0, 0)]:
    for wave in ('Pre', 'Post'):
        if u[0] == 'SL-S-T05' and wave == 'Post': continue
        n = int(rng.integers(8, 30))
        for f in u[4].split(';'):
            for i in range(n):
                fl.append({'Record_ID': f"DF-A0{'12'[u[2] == 'Secondary']}-{CC[u[1]]}-{len(fl) + 1:04d}" if wave == 'Pre' else f"DF-A0{'34'[u[2] == 'Secondary']}-{CC[u[1]]}-{len(fl) + 1:04d}",
                           'Country': u[1], 'Level': u[2], 'Topic': u[3], 'Function': f, 'Unit': u[0], 'Wave': wave, 'Pair_ID': np.nan,
                           'FUN': float(np.clip(np.round((3.8 + (.3 if wave == 'Post' else 0) + ueff.get(u[0], 0) + rng.normal(0, .7)) * 2) / 2, 1, 5)), 'n_items': 3 if f == 'PER' else 2,
                           'Post': int(wave == 'Post')})
pd.DataFrame(fl).to_csv(OUT / 'data/function_long.csv', index=False)

# ---- implementation coding (placeholder evidence) and two further synthetic coders ----
cd = pd.DataFrame([{'Unit': u[0], 'Tools_reported': 'Synthetic placeholder', 'Dose_reported': 'Not stated', **codes[u[0]], 'Evidence': 'Synthetic placeholder; no report text'} for u in U])
cd.to_csv(OUT / 'coding/implementation_context_coding.csv', index=False)
hdr = ['Unit', 'Country', 'Level', 'Topic', 'TECH_DEMAND (0/1)', 'Excerpt', 'TECH_INCIDENT (0/1)', 'Excerpt', 'MAJOR_ADAPT (0/1)', 'Excerpt', 'MATERIALS_UNCLEAR (0/1)', 'Excerpt', 'Notes']
for name, flip in (('C2', .12), ('C3', .12)):
    rows = []
    for u in U:
        c = codes[u[0]]; v = {k: (1 - x if rng.random() < flip else x) for k, x in c.items()}
        rows.append([u[0], u[1], u[2], u[3], v['TECH_DEMAND'], None, v['TECH_INCIDENT'], None, v['MAJOR_ADAPT'], None, v['MATERIALS_UNCLEAR'], None, None])
    pd.DataFrame(rows, columns=hdr).to_excel(OUT / f'second_coding/Second_coding_{name}.xlsx', sheet_name='Coding', index=False)

# ---- placeholder national reports (the real reports are not published) ----
for c in countries:
    (OUT / f'national_report_text/{c}.txt').write_text(
        f'Synthetic placeholder for the {c} national implementation report. The real report is not published. '
        'Teachers adapted activities and reported limited time. Materials needed more guidance. No technical incident is described here.\n', encoding='utf-8')
print('synthetic dataset written to', OUT, '|', len(S), 'students,', len(T), 'teacher records,', len(P), 'paired rows,', len(fl), 'function records')
