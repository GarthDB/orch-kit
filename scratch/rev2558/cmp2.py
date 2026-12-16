import json,os,sys,re,collections
C="text-field text-area number-field date-field date-picker time-field radio-button switch action-button link".split()
N=re.compile(r'packages/design-data/relationships/[a-z-]+\.json:\d+')
def norm(b): return N.sub('REL',b.decode())
def sig(f):
    d=json.load(open(f)); out=[]
    for n in d['nodes']:
        for t in n.get('tokens') or []:
            out.append((n['part'],t['prop'],N.sub('REL',t['token']),t['value'],t.get('chain') and json.dumps(t['chain'])))
    return out
v=sys.argv[1]
for c in C:
    a=f'out/base/{c}'; b=f'out/{v}/{c}'
    ids=[f[:-4] for f in os.listdir(a) if f.endswith('.svg')]
    cases=json.load(open(f'cases-{c}.json'))
    svg=tk=0; flips=collections.Counter(); ex={}
    for i in ids:
        sa=norm(open(f'{a}/{i}.svg','rb').read()); sb=norm(open(f'{b}/{i}.svg','rb').read())
        ta,tb=sig(f'{a}/{i}.scene.json'),sig(f'{b}/{i}.scene.json')
        scn=N.sub('REL',open(f'{a}/{i}.scene.json').read())!=N.sub('REL',open(f'{b}/{i}.scene.json').read())
        if sa!=sb: svg+=1
        if ta!=tb:
            tk+=1
            for x,y in zip(ta,tb):
                if x!=y: flips[(x[0],x[1])]+=1; ex.setdefault((x[0],x[1]),(i,x[2:4],y[2:4]))
    print(f'{v} {c}: cases {len(ids)} svgdiff(norm) {svg} tokendiff(norm) {tk} flips {dict(flips)}')
    for k,(i,x,y) in ex.items(): print('   e.g',k,cases[int(i.rsplit("-",1)[1])],x,y)
