"""Derived analysis files used by the R scripts that 01_build_dataset.py does not produce.
Usage: python build_derived_files.py <masters_dir> <paired_control_xlsx> <out_dir>
  masters_dir          folder with DF_T63_Annex0X_*_Master_EN_v2.xlsx (harmonised masters, not published)
  paired_control_xlsx  D6_3_Paired_Analysis_Control_v1.xlsx (verified paired records, not published)
  out_dir              folder where post_groups.csv, paired_records.csv and greece_items_paired.csv are written
Read-only on the sources."""
import sys, pathlib
import pandas as pd

M = pathlib.Path(sys.argv[1]); CTRL = sys.argv[2]; OUT = pathlib.Path(sys.argv[3]); OUT.mkdir(parents=True, exist_ok=True)
F = {'A1': 'DF_T63_Annex01_Pre_Primary_Master_EN_v2.xlsx', 'A2': 'DF_T63_Annex02_Pre_Secondary_Master_EN_v2.xlsx',
     'A3': 'DF_T63_Annex03_Post_Primary_Master_EN_v2.xlsx', 'A4': 'DF_T63_Annex04_Post_Secondary_Master_EN_v2.xlsx'}
load = lambda k: pd.read_excel(M / F[k], 'Data')

# 1. Class-group identifier of each post-pilot record (four-level sensitivity analysis)
post = pd.concat([load('A3'), load('A4')], ignore_index=True)
post[['Record_ID', 'Group_ID']].to_csv(OUT / 'post_groups.csv', index=False)

# 2. Verified paired records used in the main paired analysis ('Include main' = 1)
P = pd.read_excel(CTRL, 'Paired Records', header=4)
P = P[P['Include main'] == 1]
P = P.rename(columns={'Pair ID': 'Pair_ID', 'Pre index': 'Pre', 'Post index': 'Post', 'Paired change': 'Change'})
P[['Country', 'Pair_ID', 'Level', 'Function', 'Pre', 'Post', 'Change']].to_csv(OUT / 'paired_records.csv', index=False)

# 3. Greek item-level paired data (interactional and heuristic functions, two items each)
pre = pd.concat([load('A1'), load('A2')], ignore_index=True); pre = pre[pre.Country == 'Greece']
pos = pd.concat([load('A3'), load('A4')], ignore_index=True); pos = pos[pos.Country == 'Greece']
items = [f'FUN_{f}_0{i}_SCORE' for f in ('INT', 'HEU') for i in (1, 2)]
g = pre[['Pair_ID'] + items].merge(pos[['Pair_ID'] + items], on='Pair_ID', suffixes=('_pre', '_post')).dropna(subset=['Pair_ID'])
g.to_csv(OUT / 'greece_items_paired.csv', index=False)
print('written:', len(post), 'post rows;', len(P), 'paired rows;', len(g), 'Greek pairs')
