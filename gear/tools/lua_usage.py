import re, json, sys, os, collections
P, LUADIR, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
d = json.load(open(P)); res = d['res']; items = d['items']
JOBS = 'WAR MNK WHM BLM RDM THF PLD DRK BST BRD RNG SAM NIN DRG SMN BLU COR PUP DNC SCH GEO RUN'.split()
def jobs_of(m): return [j for i,j in enumerate(JOBS, start=1) if m >> i & 1]
names_l = {}
for en, r in res.items():
    if r['cat'] in ('Armor','Weapon'):
        names_l[en.lower()] = en; names_l[r['enl'].lower()] = en
strings = {}
for f in sorted(os.listdir(LUADIR)):
    if not f.endswith('.lua'): continue
    txt = open(os.path.join(LUADIR,f), encoding='utf-8', errors='replace').read()
    # strip comments
    txt2 = re.sub(r'--\[\[.*?\]\]', '', txt, flags=re.S)
    txt2 = '\n'.join(re.sub(r'--.*$', '', l) for l in txt2.split('\n'))
    ss = set(s.lower() for s in re.findall(r'"((?:[^"\\]|\\.)*)"', txt2)) | set(s.lower() for s in re.findall(r"'((?:[^'\\]|\\.)*)'", txt2))
    ss = {s.replace("\\'", "'") for s in ss}
    strings[f] = {names_l[s] for s in ss if s in names_l}
owned = sorted({i[1] for i in items if i[0] != 'item'})
used_by = {o: sorted(f for f, s in strings.items() if o in s) for o in owned}
out = {'used_by': used_by, 'lua_items': {f: sorted(s) for f, s in strings.items()},
       'jobs': {o: jobs_of(res[o].get('jobs',0)) for o in owned}}
mains = ['DRK','GEO','DNC','THF','RUN','PLD','BLM']
glob = strings.get('Treasurehider-Globals.lua', set())
for j in mains:
    lua = strings.get(j+'.lua', set()) | strings.get(j+'_Lib.lua', set()) | glob
    notowned = sorted(s for s in strings.get(j+'.lua', set()) if s not in used_by)
    unused = sorted(o for o in owned if j in out['jobs'][o] and len(out['jobs'][o]) <= 6 and o not in lua)
    out[j] = {'not_owned': notowned, 'unused_specific': unused}
    print('==', j, 'LUA refs', len(strings.get(j+'.lua', set())), '| LUA items not in export:', notowned)
    print('   unused job-specific (<=6 jobs):', unused)
json.dump(out, open(OUT,'w'), indent=1)
