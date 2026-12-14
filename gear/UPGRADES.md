# Upgrade priorities for the main jobs

Built from the 2026-11-30 gear export ([INVENTORY.md](INVENTORY.md)) and the job LUAs in [`Treasurehider/`](../Treasurehider).

**Read this first: storage slips.** The export can't see items stored on Porter Moogle slips, and you own 18 slips (01–08, 10, 11, 13–15, 17, 19, 20, 22, 23). Anything marked *missing* below may be on a slip. Your PLD and GEO LUAs name Chevalier's, Reverence and Azimuth pieces that aren't in the export, which suggests some are. Check a slip at the Porter Moogle before buying or farming anything.

## How the upgrade caps work

| Armor | Max | How to upgrade the last step |
|---|---|---|
| Artifact (AF) | **+4** | Trade the +3 piece to the **Apollyon Furnace** in Apollyon. You need Apollyon Units and a verification key item, which drop from floors and chests. |
| Relic | **+4** | The same process at the **Temenos Furnace** in Temenos, using Temenos Units. |
| Empyrean | **+3** | +3 is the cap. No +4 version exists in the game's item data. |
| Job necks, Sortie earrings | **+2** | |

Sources: the official [June 10, 2025 version update](https://forum.square-enix.com/ffxi/threads/62862) says "The ability to reforge Item Level 119 artifact and relic armor even further has been added" and describes the Apollyon and Temenos furnaces. The caps come from the current game item list (Windower resources), which has +4 versions of every AF and Relic piece below but no Empyrean +4. For materials per piece, see BG-Wiki: [Reforged Artifact +4](https://www.bg-wiki.com/ffxi/Reforged_Artifact_Armor_%2B4), [Reforged Relic +4](https://www.bg-wiki.com/ffxi/Reforged_Relic_Armor_%2B4) and [Reforged Empyrean +3](https://www.bg-wiki.com/ffxi/Reforged_Empyrean_Armor_%2B3).

## At a glance

✅ = at cap, a number = current level, ❌ = not in the export.

| Job | AF (cap +4) | Relic (cap +4) | Empyrean (cap +3) | JSE neck | JSE earring |
|---|---|---|---|---|---|
| DRK | H+3 B✅ **Hands❌ Feet❌** L✅ | H+3 B+3 Ha✅ L✅ F✅ | all ✅ | Abyssal +2 ✅ | Heathen +1 |
| GEO | H+3 B✅ Ha+3 L+3 F+3 | H+3 B+3 Ha✅ L+3 F+3 | **Head +3; body, hands, legs, feet +1** (2026-12-14) | Bagua +2 ✅ | Azimuth +1 |
| DNC | **H+2** B✅ Ha✅ **L+2 F+2** | all +3 | **Body +1**, rest ✅ | Etoile +2 ✅ | Maculele +1 |
| THF | H+3 B+3 **Hands❌** L+3 F+3 | H+3 B+3 Ha+3 L+3 F✅ | all ✅ | Assassin's +2 ✅ | Skulker's +1 |
| RUN | all +3 | all +3 | all ✅ | **Futhark Torque ❌** | Erilaz +2 ✅ |
| PLD | **Body +3 only. Head, hands, legs and feet ❌** | H+3 B+3 Ha+3 **L+1** F+3 | **all ❌** | **Knight's Beads ❌** | **❌. You have an unappraised "??? Ear.: PLD +1"** |
| BLM | H+3 B+3 Ha+3 L+3 **F+2** | all +3 | **all base (NQ)** | Sorcerer's +2 ✅ | Wicce +2 ✅ |

## Recommendations by job

These are my judgment calls about what gives the most value. I verified every item name, level and ownership against your export and the game's item data. I did not confirm stat comparisons on BG-Wiki this time because the site blocked automated reads, so check a piece's page before you spend a lot on it.

### PLD (biggest gaps)
1. **Appraise the "??? Ear.: PLD +1"** in your inventory. That's a Sortie job earring (Chevalier's Earring) waiting to be identified. It's free value.
2. **Chevalier's (Empyrean) set.** None of it is in the export, but PLD.lua references Chev. Cuirass and Chev. Sabatons +1, so check your slips first. Empyrean +3 is a core part of PLD enmity, Cure and defense sets.
3. **Knight's Beads (job neck).** Not owned, and PLD.lua references Kgt. Beads +2.
4. **Caballarius Breeches +1 → +3/+4.** It's your only Relic piece below +3, and the LUA already expects +3.
5. **Reverence (AF).** Only the Surcoat is in the export. The LUA still names older Rev. +1/+2 pieces.
6. **Souveran Cuirass +1** would complete your Souveran +1 set (the LUA asks for it).
7. **You own the full Sakpata's set, but PLD.lua never uses it.** It's a strong melee/DT option for PLD and worth adding to an idle or engaged set.

### BLM
1. **Wicce (Empyrean) +3.** All five pieces are base quality. This is the largest single upgrade for magic-burst and Manawall sets.
2. **Taranus's Cape.** There's no BLM Ambuscade cape in the export. You're using Bane Capes instead.
3. **Spaekona's Sabots +2 → +3**, then the +4 path for AF and Relic.
4. Amalric Gages +1 is owned but unused by BLM.lua.

### GEO
1. **Azimuth Coat, Gloves, Tights and Gaiters +1 → +3.** Done to +1 on 2026-12-14. The +1s are the older version of the set and carry almost no defensive stats, so only two earn a slot today: Gaiters +1 in the Indi set (Indicolure duration +20) and Tights +1 in Drain/Aspir (Dark Magic skill +20). The big gains are at +2/+3 (game item text):
   - **Gaiters +2: done 2026-12-14** (seen on Guildwork). Indi duration +25, DT-10%, now in the Indi set. **Gaiters +3** adds only Indi +5 and DT-1% more, so Gloves +2/+3 is the better next step.
   - **Gloves +3**: DT-12%, M.Acc+62, Enfeebling skill+28. Could replace Nyame in idle/luopan sets for DT.
   - **Coat +3**: Refresh+4, MAB+59, Magic Burst Damage II+5. Competes with Shamash Robe in idle and Amalric in nukes.
   - **Tights +3**: Magic Burst Damage+15, MAB+58, Dark Magic skill+30. A nuke/MB legs option.
2. **Azimuth Earring +1 → +2.**
3. **A second Nantosuelta's Cape** (you have one, the pet Regen version). Typical builds also use a Fast Cast or nuking version.
4. AF and Relic pieces +3 → +4 (you already have the Tunic and Mitaines at +4).

### DNC
1. **Maculele Casaque +1 → +3.** It's the only Empyrean piece below cap.
2. **Maxixi Tiara, Tights and Toe Shoes +2 → higher.** The Casaque and Bangles are already +4.
3. **Maculele Earring +1 → +2.**
4. **Malignance Chapeau, Tabard and Tights.** You only have the Gloves and Boots, and the full set is a standard DT/TP set for DNC and THF.
5. **Gleti's Mask.** You have the other four Gleti's pieces.

### THF
1. **Pillager's Armlets.** It's the only missing AF piece. Check your slips, since THF.lua names the older Rogue's Armlets +1.
2. **Skulker's Earring +1 → +2.**
3. The Malignance pieces and Gleti's Mask described under DNC above.
4. AF and Relic pieces +3 → +4 (Plunderer's Poulaines are already +4).

### RUN
1. **Futhark Torque (job neck).** Not in the export at all, and it's a standard RUN tanking neck.
2. AF and Relic pieces +3 → +4. Erilaz is already maxed.
3. **Only one Moonlight Ring.** Tank builds usually use two.

### DRK
1. **Ignominy Gauntlets and Sollerets.** These are the only missing AF pieces (DRK.lua doesn't reference them either, so you likely never had them).
2. **Heathen's Earring +1 → +2.**
3. Fallen's Burgeonet and Cuirass, and Ignominy Burgeonet, +3 → +4.
4. **Gleti's Mask** (the same gap as on DNC and THF).

## Problems found in your LUAs (fixed in this PR)

GearSwap only equips an item when the name exactly matches the item's short or long in-game name (case doesn't matter). When you list augments, each one must match the item's augment text, ignoring spaces and punctuation other than "-". A misspelled name is skipped silently. These are the problems I found and fixed:

| File | Was | Now | Effect before fix |
|---|---|---|---|
| DRK.lua | Ignominy Burgonet +3 | Ignominy Burgeonet +3 | AF head never equipped |
| DRK.lua | Heathen's Flanchard +3 | Heathen's Flanchards +3 | Empyrean legs never equipped |
| DRK.lua | Sapkata's Helm | Sakpata's Helm | |
| DRK.lua | Nyame Cuisses | Nyame Flanchard | |
| DRK.lua | Seehing Bomblet +1 | Seething Bomblet +1 | |
| GEO.lua | Geomancy Tunic +3 | Geomancy Tunic +4 | Synced from your PC. You'd already fixed this |
| GEO.lua | Bugua Mitaines +4 | Bagua Mitaines +4 | |
| GEO.lua | Geo. Pants +3 | Geomancy Pants +3 | |
| GEO.lua | Crepuscular | Crepuscular Pebble | |
| THF.lua | Rogue's. Bonnet | Rogue's Bonnet | |
| RUN.lua | Runeist boots +3 | Runeist Bottes +3 | AF feet never equipped |
| RUN.lua | Enchanter Earring +1 | Enchanter's Earring +1 | |
| PLD.lua | Souv. Handschuhs +1 / Souv. Schuhs +1 | Souveran Handschuhs +1 / Souveran Schuhs +1 | Enmity hands and feet never equipped |
| PLD.lua | Rudianos's Mantle "Emnity+10" (7 sets), Fast Cast cape "down 10%" (2) | exact augments | Capes never equipped |
| PLD.lua | Odyssean Greaves, Odyssean Chestplate, Odyssean Cuisses, Weard Mantle augment typos | exact augments | Phalanx and SIRD pieces never equipped |
| PLD.lua | Altrustic cape / Karieyh's Ring +1 | Altruistic Cape / Karieyh Ring +1 | |
| BLM.lua | EMPY legs and feet = Goetia's Chausses +2 / Goet. Sabots +2 (not owned) | Wicce Chausses / Wicce Sabots | |
| BLM.lua | Archmage's / Spaekona's **Tonbon** +3 | **Tonban** +3 | Legs never equipped in nuke and magic-burst sets |
| BLM.lua | Spaekona Coat +3 / Evanescance Ring | Spaekona's Coat +3 / Evanescence Ring | |
| Treasurehider-Globals.lua | Valor. Hose | Valorous Hose | Name only. The augments still don't match yours (below) |

### Items your LUAs expect but the export doesn't have

These sets reference augmented pieces you don't own, or own with different augments. GearSwap skips them. Either update the LUA to the piece you have or farm the piece:

- **DRK:** `gear.DRK_FC_Cape` (Ankou's Mantle with Fast Cast+10).
- **DNC:** Senuna's Mantle with Store TP, with STR/Double Attack and with Crit rate (DNC.lua lines 263, 266 and 267). You own the DEX/Double Attack, DEX/WSD and CHR/Enmity versions.
- **THF and RUN:** Herculean Boots with Triple Attack+4 (THF.lua:458, RUN.lua:431).
- **RUN:** Ogma's Cape with Fast Cast+10 (RUN.lua:214).
- **PLD:** Rudianos's Mantle with Double Attack and with Crit rate (lines 193, 231, 616), and two Valorous Greaves variants (lines 245, 262, 332, 337).
- **Treasurehider-Globals.lua:** most Valorous, Herculean, Odyssean, Gada, Lathi and Grioavolr entries no longer match what you own. Your own comments already mark some as "Don't have".

The full list of pieces each LUA names but the export doesn't contain (some are on slips, some sold, some never obtained) can be regenerated with the scripts in [`tools/`](tools/).
