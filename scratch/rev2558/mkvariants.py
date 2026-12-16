import json,sys
C="text-field text-area number-field date-field date-picker time-field radio-button switch action-button link".split()
def ident(r):
    s=r['scope']
    def t(k):
        v=s.get(k)
        if isinstance(v,str):return v
        if isinstance(v,dict):return f"{v.get('from','*')}>{v.get('to','*')}"
        return '-'
    return ' / '.join(t(k) for k in('property','attribute','part','between'))+(f" / #{s['ordinal']}" if 'ordinal' in s else '')
for c in C:
    p=f'packages/design-data/relationships/{c}.json'
    base=json.load(open('base/'+p))
    # R: whole file reversed
    json.dump(base[::-1],open('R/'+p,'w'),indent=1)
    # G: reverse members of each identity in place
    pos={}
    for i,r in enumerate(base): pos.setdefault(ident(r),[]).append(i)
    g=list(base)
    for k,ix in pos.items():
        for a,b in zip(ix,ix[::-1]): g[a]=base[b]
    json.dump(g,open('G/'+p,'w'),indent=1)
    # P: swap the specific tied pair
    P=list(base)
    def find(ctx,keys):
        return [i for i,r in enumerate(base) if r['scope'].get('property')=='color' and ctx(r) and set(r['scope'].get('options',{}))-{'state'}==set(keys)]
    pair=None
    if c in('text-field','text-area','number-field','date-field','date-picker','time-field'):
        a=[i for i,r in enumerate(base) if ident(r).startswith('color / border / field') and r['scope'].get('options',{}).get('isError') is True and set(r['scope']['options'])<= {'isError','state'} ]
        b=[i for i,r in enumerate(base) if ident(r).startswith('color / border / field') and r['scope'].get('options',{}).get('isDisabled') is True and set(r['scope']['options'])<= {'isDisabled','state'}]
        pair=(a,b)
    elif c in('radio-button','switch'):
        idn='color / background / control' if c=='radio-button' else 'color / background / track'
        a=[i for i,r in enumerate(base) if ident(r)==idn and {'isSelected','isEmphasized'}<=set(r['scope'].get('options',{})) and 'isDisabled' not in r['scope']['options']]
        b=[i for i,r in enumerate(base) if ident(r)==idn and {'isSelected','isDisabled'}<=set(r['scope'].get('options',{})) and 'isEmphasized' not in r['scope']['options']]
        pair=(a,b)
    if pair:
        a,b=pair; print(c,'pair sizes',len(a),len(b),[base[i]['context'] for i in a[:2]],[base[i]['context'] for i in b[:2]])
        # swap positions: first tied record of a-set exchanged with first of b-set, pairwise
        for x,y in zip(a,b): P[x],P[y]=base[y],base[x]
    json.dump(P,open('P/'+p,'w'),indent=1)
