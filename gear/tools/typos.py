import re, json, sys, os, difflib
P, LUADIR = sys.argv[1], sys.argv[2]
res = json.load(open(P))['res']
names = {}
for en, r in res.items():
    if r['cat'] in ('Armor','Weapon'):
        names[en.lower()] = en; names[r['enl'].lower()] = en
keys = list(names)
slot = r'(?:main|sub|range|ranged|ammo|head|neck|ear1|ear2|left_ear|right_ear|lear|rear|body|hands|ring1|ring2|left_ring|right_ring|lring|rring|back|waist|legs|feet|name|Head|Body|Hands|Legs|Feet|Neck|Back|Waist|Ear1|Ear2|Ring1|Ring2|Main|Sub|Range|Ammo)'
for f in sys.argv[3:]:
    for n, line in enumerate(open(os.path.join(LUADIR, f), encoding='utf-8', errors='replace'), 1):
        code = re.sub(r'--.*$', '', line)
        for m in re.finditer(r'\b' + slot + r'\s*=\s*"([^"]+)"', code):
            s = m.group(1)
            if s.lower() in names or s.lower() in ('empty',''): continue
            sug = difflib.get_close_matches(s.lower(), keys, n=1, cutoff=0.8)
            print(f'{f}:{n}: "{s}" -> {names[sug[0]] + " / " + sug[0] if sug else "?"}')
