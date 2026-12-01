import re, json, sys, collections
RES, EXP, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
res = {}
pat = re.compile(r'\[(\d+)\] = \{id=\d+,en="((?:[^"\\]|\\.)*)",ja="[^"]*",enl="((?:[^"\\]|\\.)*)",jal="[^"]*",(.*)\},?$')
for line in open(RES, encoding='utf-8'):
    m = pat.search(line)
    if not m: continue
    iid, en, enl, rest = m.groups()
    cm = re.search(r'category="(\w+)"', rest); cat = cm.group(1) if cm else '?'
    en = en.replace('\\"','"').replace("\\'","'"); enl = enl.replace('\\"','"').replace("\\'","'")
    d = dict(id=int(iid), en=en, enl=enl, cat=cat)
    for k in ('jobs','slots','item_level','level','skill'):
        mm = re.search(r'\b%s=(\d+)' % k, rest)
        if mm: d[k] = int(mm.group(1))
    if en in res and res[en]['cat'] in ('Armor','Weapon'):
        if d['cat'] not in ('Armor','Weapon') or d.get('item_level', d.get('level',0)) <= res[en].get('item_level', res[en].get('level',0)): continue
    res[en] = d
items = []
for line in open(EXP, encoding='utf-8'):
    s = line.strip().rstrip(',')
    m = re.match(r'(\w+)=(.*)$', s)
    if not m or s.startswith('sets.'): continue
    slot, val = m.groups()
    if val.startswith('{'):
        nm = re.search(r'name="((?:[^"\\]|\\.)*)"', val).group(1).replace("\\'","'")
        am = re.search(r'augments=\{(.*)\}\s*\}$', val)
        augs = re.findall(r"'((?:[^'\\]|\\.)*)'", am.group(1)) if am else []
        augs = [a.replace("\\'","'") for a in augs]
    else:
        nm = val.strip('"').replace("\\'","'"); augs = []
    items.append((slot, nm, tuple(augs)))
json.dump({'res': res, 'items': items}, open(OUT,'w'))
c = collections.Counter(i[0] for i in items)
print(c)
miss = sorted({i[1] for i in items if i[1] not in res})
print('unresolved', len(miss), miss[:40])
eq_as_item = sorted({i[1] for i in items if i[0]=='item' and res.get(i[1],{}).get('cat') in ('Armor','Weapon')})
print('equip listed as item', eq_as_item)
