# Gear tools

Python 3 scripts that turn a GearSwap `//gs export all` file into the inventory and check the job LUAs against it.
They need the Windower item list: download `items.lua` from https://github.com/Windower/Resources/tree/master/resources_data.

```sh
python3 parse.py items.lua ../exports/<export>.lua parsed.json          # parse the export, resolve names
python3 lua_usage.py parsed.json ../../Treasurehider usage.json         # which owned items each LUA uses
python3 gen.py ..                                                       # writes ../inventory.csv and ../INVENTORY.md (run where parsed.json/usage.json are)
python3 typos.py parsed.json ../../Treasurehider DRK.lua PLD.lua ...    # gear names that match no real item
python3 augs.py parsed.json ../../Treasurehider DRK.lua PLD.lua ...     # augment specs that match none of your pieces
```
