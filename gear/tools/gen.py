import json, csv, collections, sys
d = json.load(open('parsed.json')); res = d['res']; items = d['items']
u = json.load(open('usage.json'))
OUTDIR = sys.argv[1]
JOBS = 'WAR MNK WHM BLM RDM THF PLD DRK BST BRD RNG SAM NIN DRG SMN BLU COR PUP DNC SCH GEO RUN'.split()
MAINS = ['DRK','GEO','DNC','THF','RUN','PLD','BLM']
SLOT = {'main':'Main','sub':'Sub','range':'Range','ammo':'Ammo','head':'Head','neck':'Neck','left_ear':'Earring','body':'Body','hands':'Hands','left_ring':'Ring','back':'Back','waist':'Waist','legs':'Legs','feet':'Feet'}
ORDER = list(SLOT.values())
def jobs(nm):
    m = res[nm].get('jobs', 0); js = [j for i,j in enumerate(JOBS,1) if m>>i&1]
    return 'All' if len(js) == 22 else ' '.join(js)
cnt = collections.Counter((s,n,tuple(a)) for s,n,a in items if s!='item')
rows = []
for (s,n,a),q in cnt.items():
    r = res[n]
    used = [f.replace('.lua','') for f in u['used_by'][n] if f.replace('.lua','') in MAINS]
    rows.append(dict(slot=SLOT[s], name=n, full_name=r['enl'].title().replace("'S","'s"), item_level=r.get('item_level', r.get('level','')),
                     jobs=jobs(n), augments='; '.join(a), qty=q, in_main_luas=' '.join(used)))
rows.sort(key=lambda r:(ORDER.index(r['slot']), r['name'].lower(), r['augments']))
with open(f'{OUTDIR}/inventory.csv','w',newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
other = collections.Counter(n for s,n,a in items if s=='item')
md = ['# Treasurehider gear inventory', '',
 'Snapshot from the GearSwap export of 2026-11-30 (all bags GearSwap can see: inventory, wardrobes, safe, storage, locker, satchel, sack, case).',
 'Items stored on **Porter Moogle storage slips are not included** — you own 18 slips, so older AF/Relic/Empyrean pieces may be there.', '',
 f'Equipment: **{sum(r["qty"] for r in rows)}** pieces ({len(rows)} distinct). Machine-readable copy: [`inventory.csv`](inventory.csv).', '',
 'Columns: **iLv** = item level (for weapons that share a name across upgrade stages, such as Relic, Mythic and Empyrean weapons, this shows the highest stage); **Jobs** = who can equip it; **Main LUAs** = which of your main-job LUAs reference it (blank = none of DRK/GEO/DNC/THF/RUN/PLD/BLM use it).', '']
for sl in ORDER:
    rs = [r for r in rows if r['slot']==sl]
    if not rs: continue
    md += [f'## {sl} ({len(rs)})', '', '| Item | iLv | Jobs | Augments / path | Main LUAs |', '|---|---|---|---|---|']
    for r in rs:
        nm = r['name'] + (f' ×{r["qty"]}' if r['qty']>1 else '')
        j = r['jobs'] if len(r['jobs']) <= 40 else f"{len(r['jobs'].split())} jobs"
        md.append(f"| {nm} | {r['item_level']} | {j} | {r['augments'].replace('|','/')} | {r['in_main_luas']} |")
    md.append('')
md += ['## Other items (non-equipment)', '', ', '.join(f'{k} ×{v}' if v>1 else k for k,v in sorted(other.items())), '']
open(f'{OUTDIR}/INVENTORY.md','w').write('\n'.join(md))
print(len(rows))
