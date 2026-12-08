"""Build analysis-ready long datasets for the transnational paper from the
harmonised D6.3 masters (v2). Read-only on sources."""
import pandas as pd, numpy as np, re, sys, pathlib
SRC=pathlib.Path(sys.argv[1]); OUT=pathlib.Path(sys.argv[2]); OUT.mkdir(parents=True,exist_ok=True)
F={'A1':'DF_T63_Annex01_Pre_Primary_Master_EN_v2.xlsx','A2':'DF_T63_Annex02_Pre_Secondary_Master_EN_v2.xlsx',
   'A3':'DF_T63_Annex03_Post_Primary_Master_EN_v2.xlsx','A4':'DF_T63_Annex04_Post_Secondary_Master_EN_v2.xlsx',
   'A8':'DF_T63_Annex08_Post_Teachers_Master_EN_v2.xlsx'}
FUN_ITEMS={'PER':3,'INT':2,'REG':2,'REP':2,'HEU':2,'IMA':2,'INS':2}
# Task demand coded from D6.2 national profiles: scenarios built around a programming / game-construction
# environment (Scratch, Minecraft Education, Tinkercad, micro:bit, Bebras-style CT) vs analysis/discussion/production.
PROGRAMMING_TOPICS={'T05','T07','T08'}
# Infrastructure reported as a material constraint in the national report (D6.2 sections 6.2 and 7.x)
INFRA_COUNTRIES={'Italy','Portugal','Lithuania'}

def unit_of(row):
    t=str(row['Topic_Code']).replace(';','')
    return f"{row['Country'][:2].upper()}-{row['Educational_Level'][0]}-{t}"

def load(k):
    d=pd.read_excel(SRC/F[k],'Data'); d['Source']=k; return d

def fun_long(d, wave):
    rows=[]
    for _,r in d.iterrows():
        for fc in str(r['Function_Code']).split(';'):
            n=FUN_ITEMS[fc]; cols=[f'FUN_{fc}_{i:02d}_SCORE' for i in range(1,n+1)]
            if r['Country']=='Cyprus' and fc=='PER': cols=['FUN_PER_01_SCORE']   # harmonised common item only
            vals=r[cols].astype(float)
            if vals.notna().all():
                rows.append({'Record_ID':r['Record_ID'],'Country':r['Country'],'Level':r['Educational_Level'],
                             'Topic':r['Topic_Code'],'Function':fc,'Unit':unit_of(r),'Wave':wave,
                             'Pair_ID':r.get('Pair_ID'),'FUN':vals.mean(),'n_items':len(cols)})
    return pd.DataFrame(rows)

pre=pd.concat([load('A1'),load('A2')]); post=pd.concat([load('A3'),load('A4')])
fun=pd.concat([fun_long(pre,'Pre'),fun_long(post,'Post')],ignore_index=True)
fun['Post']=(fun.Wave=='Post').astype(int)

# Post-pilot student composites (D6.3 rule: at least 4 valid items)
C=[f'CONF_{i:02d}_SCORE' for i in range(1,9)]; A=[f'ACT_{i:02d}_SCORE' for i in range(1,8)]
post['Unit']=post.apply(unit_of,axis=1)
post['CONF_n']=post[C].notna().sum(1); post['ACT_n']=post[A].notna().sum(1)
post['CONF']=post[C].mean(1).where(post.CONF_n>=4); post['ACT']=post[A].mean(1).where(post.ACT_n>=4)
post['Secondary']=(post.Educational_Level=='Secondary').astype(int)
post['Programming']=post.Topic_Code.apply(lambda t: int(any(x in PROGRAMMING_TOPICS for x in str(t).split(';'))))
post['Infra_constraint']=post.Country.isin(INFRA_COUNTRIES).astype(int)
stud=post[['Record_ID','Country','Educational_Level','Secondary','Topic_Code','Function_Code','Unit','Programming','Infra_constraint','CONF','ACT','CONF_n','ACT_n']+C+A]

# Teacher evaluations aggregated to implementation unit (Country-Level-Topic)
t=load('A8'); t['Unit']=t.apply(unit_of,axis=1)
def comp(prefix,k): 
    cols=[f'{prefix}_{i:02d}_SCORE' for i in range(1,k+1)]; return t[cols].mean(1)
t['T_MAT']=comp('TCH_MAT',3); t['T_OUT']=comp('TCH_OUT',5); t['T_WEA']=comp('TCH_WEA',4); t['T_THR']=comp('TCH_THR',4)
t['T_STR']=comp('TCH_STR',5); t['T_OPP']=comp('TCH_OPP',4)
ped=[c for c in t.columns if re.match(r'TCH_[A-Z]{3}_PED_0\d_SCORE',c)]; con=[c for c in t.columns if re.match(r'TCH_[A-Z]{3}_CON_0\d_SCORE',c)]
t['T_PED']=t[ped].mean(1); t['T_CON']=t[con].mean(1)
tu=t.groupby('Unit')[['T_PED','T_CON','T_MAT','T_OUT','T_STR','T_WEA','T_OPP','T_THR']].mean(); tu['T_records']=t.groupby('Unit').size()
stud=stud.merge(tu,left_on='Unit',right_index=True,how='left')

fun.to_csv(OUT/'function_long.csv',index=False); stud.to_csv(OUT/'post_students.csv',index=False)
t[['Record_ID','Country','Educational_Level','Topic_Code','Unit','T_PED','T_CON','T_MAT','T_OUT','T_STR','T_WEA','T_OPP','T_THR']+[f'TCH_WEA_{i:02d}_SCORE' for i in range(1,5)]].to_csv(OUT/'teachers.csv',index=False)
tu.to_csv(OUT/'teacher_units.csv')
print('function records',fun.groupby('Wave').size().to_dict()); print('post students',len(stud),'CONF valid',stud.CONF.notna().sum(),'ACT valid',stud.ACT.notna().sum())
print('units',stud.Unit.nunique(),'units with teacher data',stud.dropna(subset=['T_WEA']).Unit.nunique())
print(stud.groupby('Unit').size().to_string())
