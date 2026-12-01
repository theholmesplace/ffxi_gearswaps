import re, json, sys, os
d = json.load(open(sys.argv[1])); res = d['res']; items = d['items']
names = {}
for en, r in res.items():
    if r['cat'] in ('Armor','Weapon'): names[en.lower()] = en; names[r['enl'].lower()] = en
owned = {}
for s,n,a in items:
    if s != 'item': owned.setdefault(n, []).append(tuple(a))
for f in sys.argv[3:]:
    for i, line in enumerate(open(os.path.join(sys.argv[2], f), encoding='utf-8', errors='replace'), 1):
        code = re.sub(r'--.*$', '', line)
        for m in re.finditer(r'name\s*=\s*"([^"]+)"\s*,\s*augments\s*=\s*\{(.*?)\}\s*\}', code):
            nm = names.get(m.group(1).lower())
            augs = tuple(a.replace("\\'", "'") for a in re.findall(r"'((?:[^'\\]|\\.)*)'", m.group(2)))
            if not nm or nm not in owned: continue
            st = lambda x: re.sub(r'[^-a-z0-9,]', '', x.lower())
            def ok(goal, cur):
                cur = [st(c) for c in cur]
                for g in goal:
                    if st(g) in cur: cur.remove(st(g))
                    else: return False
                return True
            if not any(ok(augs, o) for o in owned[nm]):
                print(f'{f}:{i}: {nm} {list(augs)}  | owned: {owned[nm]}')
