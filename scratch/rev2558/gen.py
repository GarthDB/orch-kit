import json,itertools,sys
C="text-field text-area number-field date-field date-picker time-field radio-button switch action-button link".split()
R='base/packages/design-data/'
comps={c:json.load(open(R+f'components/{c}.json')) for c in C}
rels={c:json.load(open(R+f'relationships/{c}.json')) for c in C}
allbool=sorted({k for c in comps.values() for k,v in c['options'].items() if v.get('type')=='boolean'}|{'isHovered','isFocused','bogus'})
def vals(c,k):
    o=comps[c]['options'].get(k)
    if o is None: return [True,False]
    if o.get('type')=='boolean': return [False,True]
    return [v['value'] for v in o['values']]
def stateSets(c):
    st=[s['name'] for s in comps[c].get('states',[]) if s.get('trigger')=='interaction']
    out=[[]]+[[s] for s in st]+[list(p) for p in itertools.combinations(st,2)]
    if len(st)>2: out.append(st)
    # engine accepts any listed; also 'open'/pairs for date-picker
    return out
U=sorted({k for c in C for r in rels[c] for k,v in r['scope'].get('options',{}).items() if isinstance(v,bool)}|{'bogus'})
print(U,file=sys.stderr)
out={}
for c in C:
    comp=comps[c]
    pinned=sorted({k for r in rels[c] for k in r['scope'].get('options',{}) if k not in('state','scale','colorScheme','from','to','qualifier','script','visibleMonths') and k in comp['options']})
    if c=='action-button': pinned=[k for k in pinned if k!='size']; 
    sizes=['m'] if c in('action-button','date-picker') else ['m']
    cases=[]
    for scale in('desktop','mobile'):
      for scheme in('light','dark','wireframe'):
        for combo in itertools.product(*[vals(c,k) for k in pinned]):
          o=dict(zip(pinned,combo))
          if c=='date-picker':
              pass
          for ss in stateSets(c):
            cases.append({'component':c,'options':o,'states':ss,'colorScheme':scheme,'scale':scale})
    for n in (1,2,3):
      for sub in itertools.combinations(U,n):
        sts=stateSets(c); 
        for ss in (sts[0],sts[1] if len(sts)>1 else [],sts[-1]):
          cases.append({'component':c,'options':{k:True for k in sub},'states':ss})
    for i,x in enumerate(cases): x['id']=f'{c}-{i}'
    out[c]=cases
    print(c,len(pinned),pinned,len(cases),file=sys.stderr)
    json.dump(cases,open(f'cases-{c}.json','w'))
