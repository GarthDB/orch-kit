import json,os,sys,glob
C="text-field text-area number-field date-field date-picker time-field radio-button switch action-button link".split()
def toks(f):
    d=json.load(open(f)); out=[]
    def walk(n):
        for t in n.get('tokens',[]) or []:
            out.append((n['part'],t['prop'],t['token'],t['value'],(t.get('relationship') or {}).get('uuid')))
    for n in d['nodes']: walk(n)
    return out,d
for v in sys.argv[1:]:
    for c in C:
        a=f'out/base/{c}'; b=f'out/{v}/{c}'
        if not os.path.isdir(b): continue
        ids=[f[:-4] for f in os.listdir(a) if f.endswith('.svg')]
        sv=sc=tok=uu=miss=0; ex=[]
        for i in ids:
            if not os.path.exists(f'{b}/{i}.svg'): miss+=1; continue
            if open(f'{a}/{i}.svg','rb').read()!=open(f'{b}/{i}.svg','rb').read(): sv+=1
            fa,fb=f'{a}/{i}.scene.json',f'{b}/{i}.scene.json'
            if open(fa,'rb').read()!=open(fb,'rb').read():
                sc+=1
                ta,_=toks(fa);tb,_=toks(fb)
                if [x[:4] for x in ta]!=[x[:4] for x in tb]: tok+=1
                else: uu+=1
                if len(ex)<3: ex.append(i)
        print(f'{v} {c}: cases {len(ids)} missing {miss} svgdiff {sv} scenediff {sc} (token/value differs {tok}, only winning uuid differs {uu}) {ex}')
