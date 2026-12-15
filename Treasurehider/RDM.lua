
--[[
        Custom commands:

        Becasue /sch can be a thing... I've opted to keep this part 

        Shorthand versions for each strategem type that uses the version appropriate for
        the current Arts.
                                        Light Arts              Dark Arts
        gs c scholar light              Light Arts/Addendum
        gs c scholar dark                                       Dark Arts/Addendum
        gs c scholar cost               Penury                  Parsimony
        gs c scholar speed              Celerity                Alacrity
        gs c scholar aoe                Accession               Manifestation
        gs c scholar addendum           Addendum: White         Addendum: Black
    
        Toggle Function: 
        gs c toggle melee               Toggle Melee mode on / off for locking of weapons
        gs c toggle idlemode            Toggles between Refresh, DT and MDT idle mode.
        gs c toggle nukemode            Toggles between Normal and Accuracy mode for midcast Nuking sets (MB included)  
        gs c toggle mainweapon			cycles main weapons in the list you defined below
		gs c toggle subweapon			cycles main weapons in the list you defined below

        Casting functions:
        these are to set fewer macros (1 cycle, 5 cast) to save macro space when playing lazily with controler
        
        gs c nuke cycle                 Cycles element type for nuking
        gs c nuke cycledown             Cycles element type for nuking in reverse order    
	gs c nuke enspellup             Cycles element type for enspell
	gs c nuke enspelldown		Cycles element type for enspell in reverse order 

        gs c nuke t1                    Cast tier 1 nuke of saved element 
        gs c nuke t2                    Cast tier 2 nuke of saved element 
        gs c nuke t3                    Cast tier 3 nuke of saved element 
        gs c nuke t4                    Cast tier 4 nuke of saved element 
        gs c nuke t5                    Cast tier 5 nuke of saved element 
        gs c nuke helix                 Cast helix2 nuke of saved element 
        gs c nuke storm                 Cast Storm buff of saved element  if /sch
	gs c nuke enspell		Cast enspell of saved enspell element		

        HUD Functions:
        gs c hud hide                   Toggles the Hud entirely on or off
        gs c hud hidemode               Toggles the Modes section of the HUD on or off
        gs c hud hidejob		Toggles the Job section of the HUD on or off
        gs c hud lite			Toggles the HUD in lightweight style for less screen estate usage. Also on ALT-END
        gs c hud keybinds               Toggles Display of the HUD keybindings (my defaults) You can change just under the binds in the Gearsets file. Also on CTRL-END

        // OPTIONAL IF YOU WANT / NEED to skip the cycles...  
        gs c nuke Ice                   Set Element Type to Ice DO NOTE the Element needs a Capital letter. 
        gs c nuke Air                   Set Element Type to Air DO NOTE the Element needs a Capital letter. 
        gs c nuke Dark                  Set Element Type to Dark DO NOTE the Element needs a Capital letter. 
        gs c nuke Light                 Set Element Type to Light DO NOTE the Element needs a Capital letter. 
        gs c nuke Earth                 Set Element Type to Earth DO NOTE the Element needs a Capital letter. 
        gs c nuke Lightning             Set Element Type to Lightning DO NOTE the Element needs a Capital letter. 
        gs c nuke Water                 Set Element Type to Water DO NOTE the Element needs a Capital letter. 
        gs c nuke Fire                  Set Element Type to Fire DO NOTE the Element needs a Capital letter. 
--]]

include('organizer-lib') -- optional
res = require('resources')
texts = require('texts')
include('Modes.lua')

-- Add Treasure Hunter Tagging
include('Mote-TreasureHunter')
state.TreasureMode:set('Tag')

-- Define your modes: 
-- You can add or remove modes in the table below, they will get picked up in the cycle automatically. 
-- to define sets for idle if you add more modes, name them: sets.me.idle.mymode and add 'mymode' in the group.
-- Same idea for nuke modes. 
idleModes = M('refresh') -- one idle set with DT capped (dt/mdt removed)
meleeModes = M('normal', 'acc', 'dt', 'mdt')
nukeModes = M('normal', 'acc')

------------------------------------------------------------------------------------------------------
-- Important to read!
------------------------------------------------------------------------------------------------------
-- This will be used later down for weapon combos, here's mine for example, you can add your REMA+offhand of choice in there
-- Add you weapons in the Main list and/or sub list.
-- Don't put any weapons / sub in your IDLE and ENGAGED sets'
-- You can put specific weapons in the midcasts and precast sets for spells, but after a spell is 
-- cast and we revert to idle or engaged sets, we'll be checking the following for weapon selection. 
-- Defaults are the first in each list

mainWeapon = M('Naegling', 'Mandau', 'Maxentius', 'Kraken Club') -- Crocea Mors not owned
subWeapon = M('Genmei Shield', 'Ammurapi Shield', "Gleti's Knife", 'Ternion Dagger +1', 'Daybreak') -- Machaera +3 / Kaja Knife not owned
------------------------------------------------------------------------------------------------------

----------------------------------------------------------
-- Auto CP Cape: Will put on CP cape automatically when
-- fighting Apex mobs and job is not mastered
----------------------------------------------------------
CP_CAPE = "Mecisto. Mantle" -- Put your CP cape here
----------------------------------------------------------

-- Setting this to true will stop the text spam, and instead display modes in a UI.
-- Currently in construction.
use_UI = true
hud_x_pos = 1027    --important to update these if you have a smaller screen
hud_y_pos = 50     --important to update these if you have a smaller screen
hud_draggable = true
hud_font_size = 10
hud_transparency = 200 -- a value of 0 (invisible) to 255 (no transparency at all)
hud_font = 'Impact'


-- Setup your Key Bindings here:
	windower.send_command('bind insert gs c nuke cycle')        -- insert to Cycles Nuke element
	windower.send_command('bind delete gs c nuke cycledown')    -- delete to Cycles Nuke element in reverse order   
	windower.send_command('bind f9 gs c toggle idlemode')       -- F9 to change Idle Mode    
	windower.send_command('bind f8 gs c toggle meleemode')      -- F8 to change Melee Mode  
	windower.send_command('bind !f9 gs c toggle melee') 		-- Alt-F9 Toggle Melee mode on / off, locking of weapons
	windower.send_command('bind !f8 gs c toggle mainweapon')	-- Alt-F8 Toggle Main Weapon
	windower.send_command('bind ^f8 gs c toggle subweapon')		-- CTRL-F8 Toggle sub Weapon.
	windower.send_command('bind !` input /ma Stun <t>') 		-- Alt-` Quick Stun Shortcut.
	windower.send_command('bind home gs c nuke enspellup')		-- Home Cycle Enspell Up
	windower.send_command('bind PAGEUP gs c nuke enspelldown')  -- PgUP Cycle Enspell Down
	windower.send_command('bind ^f10 gs c toggle mb')           -- F10 toggles Magic Burst Mode on / off.
	windower.send_command('bind !f10 gs c toggle nukemode')		-- Alt-F10 to change Nuking Mode
	windower.send_command('bind F10 gs c toggle matchsc')		-- CTRL-F10 to change Match SC Mode      	
	windower.send_command('bind !end gs c hud lite')            -- Alt-End to toggle light hud version       
	windower.send_command('bind ^end gs c hud keybinds')        -- CTRL-End to toggle Keybinds  

--[[
    This gets passed in when the Keybinds is turned on.
    IF YOU CHANGED ANY OF THE KEYBINDS ABOVE, edit the ones below so it can be reflected in the hud using the "//gs c hud keybinds" command
]]
keybinds_on = {}
keybinds_on['key_bind_idle'] = '(F9)'
keybinds_on['key_bind_melee'] = '(F8)'
keybinds_on['key_bind_casting'] = '(ALT-F10)'
keybinds_on['key_bind_mainweapon'] = '(ALT-F8)'
keybinds_on['key_bind_subweapon'] = '(CTRL-F8)'
keybinds_on['key_bind_element_cycle'] = '(INS + DEL)'
keybinds_on['key_bind_enspell_cycle'] = '(HOME + PgUP)'
keybinds_on['key_bind_lock_weapon'] = '(ALT-F9)'
keybinds_on['key_bind_matchsc'] = '(F10)'

-- Remember to unbind your keybinds on job change.
function user_unload()
    send_command('unbind insert')
    send_command('unbind delete')	
    send_command('unbind f9')
    send_command('unbind !f9')
    send_command('unbind f8')
    send_command('unbind !f8')
    send_command('unbind ^f8')
    send_command('unbind f10')
    send_command('unbind f12')
    send_command('unbind !`')
    send_command('unbind home')
    send_command('unbind !f10')	
    send_command('unbind `f10')
    send_command('unbind !end')  
    send_command('unbind ^end')  	
end

include('RDM_Lib.lua')

-- Optional. Swap to your sch macro sheet / book
set_macros(1,16) -- Sheet, Book
windower.send_command('wait 6;input /lockstyleset 183')

refreshType = idleModes[1] -- leave this as is     

-- Setup your Gear Sets below:
function get_sets()

    -- JSE: picks the best version of each piece you are carrying (inventory or any wardrobe).
    -- GearSwap can't see storage slips: take the gear out of the slip first, then //gs reload.
    local carried = {}
    local bags = windower.ffxi.get_items()
    for _,bag in ipairs({'inventory','wardrobe','wardrobe2','wardrobe3','wardrobe4','wardrobe5','wardrobe6','wardrobe7','wardrobe8'}) do
        if bags and bags[bag] then
            for _,item in ipairs(bags[bag]) do
                if item.id and item.id > 0 and res.items[item.id] then carried[res.items[item.id].en:lower()] = true end
            end
        end
    end
    jse_missing = {}
    local function best(list)
        for _,name in ipairs(list) do
            if carried[name:lower()] then return name end
        end
        jse_missing[#jse_missing+1] = list[#list]
        return list[#list] -- not carried: falls back to the lowest version
    end

    AF = {}         -- leave this empty
    RELIC = {}      -- leave this empty
    EMPY = {}       -- leave this empty

    --Atrophy
    AF.Head     =   best({"Atro. Chapeau +4","Atrophy Chapeau +3","Atro. Chapeau +2","Atro. Chapeau +1","Atrophy Chapeau"})
    AF.Body     =   best({"Atrophy Tabard +4","Atrophy Tabard +3","Atrophy Tabard +2","Atrophy Tabard +1","Atrophy Tabard"})
    AF.Hands    =   best({"Atro. Gloves +4","Atrophy Gloves +3","Atrophy Gloves +2","Atrophy Gloves +1","Atrophy Gloves"})
    AF.Legs     =   best({"Atro. Tights +4","Atrophy Tights +3","Atrophy Tights +2","Atrophy Tights +1","Atrophy Tights"})
    AF.Feet     =   best({"Atro. Boots +4","Atro. Boots +3","Atro. Boots +2","Atrophy Boots +1","Atrophy Boots"})

    --Vitiation
    RELIC.Head  =   best({"Viti. Chapeau +4","Viti. Chapeau +3","Viti. Chapeau +2","Viti. Chapeau +1","Vitiation Chapeau"})
    RELIC.Body  =   best({"Viti. Tabard +4","Viti. Tabard +3","Viti. Tabard +2","Viti. Tabard +1","Vitiation Tabard"})
    RELIC.Hands =   best({"Viti. Gloves +4","Viti. Gloves +3","Viti. Gloves +2","Viti. Gloves +1","Vitiation Gloves"})
    RELIC.Legs  =   best({"Viti. Tights +4","Viti. Tights +3","Viti. Tights +2","Viti. Tights +1","Vitiation Tights"})
    RELIC.Feet  =   best({"Viti. Boots +4","Vitiation Boots +3","Vitiation Boots +2","Vitiation Boots +1","Vitiation Boots"})

    --Lethargy
    EMPY.Head   =   best({"Leth. Chappel +3","Leth. Chappel +2","Leth. Chappel +1","Lethargy Chappel"})
    EMPY.Body   =   best({"Lethargy Sayon +3","Lethargy Sayon +2","Lethargy Sayon +1","Lethargy Sayon"})
    EMPY.Hands  =   best({"Leth. Ganth. +3","Leth. Ganth. +2","Leth. Gantherots +1","Leth. Gantherots"})
    EMPY.Legs   =   best({"Leth. Fuseau +3","Leth. Fuseau +2","Leth. Fuseau +1","Leth. Fuseau"})
    EMPY.Feet   =   best({"Leth. Houseaux +3","Leth. Houseaux +2","Leth. Houseaux +1","Leth. Houseaux"})
    if #jse_missing > 0 then
        windower.add_to_chat(167, 'JSE not in inventory/wardrobes (on a slip?): '..table.concat(jse_missing, ', '))
    end

    -- Capes: you have no Sucellos's Cape yet, so both use Null Shawl (Acc/M.Acc+50, DA/STP+7).
    -- When you make the Ambuscade capes, put them back here:
    -- TP:   { name="Sucellos's Cape", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Dual Wield"+10','Phys. dmg. taken-10%',}}
    -- MACC: { name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20','MND+10','Weapon skill damage +10%',}}
    RDMCape = {}
    RDMCape.TP      =   "Null Shawl"
    RDMCape.MACC    =   "Null Shawl"

    -- SETS
    sets.me = {}                -- leave this empty
    sets.buff = {}              -- leave this empty
    sets.me.idle = {}           -- leave this empty
    sets.me.melee = {}          -- leave this empty
    sets.weapons = {}           -- leave this empty

    --TH on first hit
    sets.TreasureHunter = {
        ammo="Per. Lucky Egg",
        head="Volte Cap",
        body="Volte Jupon",
        hands="Volte Bracers",
        legs="Volte Hose",
        feet="Volte Boots",
        waist="Chaac Belt",
    }

    include('Treasurehider-Globals.lua')

    -- Leave weapons out of the idle and melee sets.
    -- One idle set, DT capped (no separate DT idle): DT-51 / PDT-65 / MDT-56. Refresh: Homiliary 1 + Shamash 3 + Stikini 1.
    sets.me.idle.refresh = {
        ammo        =   "Homiliary",            -- Refresh+1
        head        =   "Nyame Helm",           -- DT-7
        body        =   "Shamash Robe",         -- PDT-10, Refresh+3
        hands       =   "Nyame Gauntlets",      -- DT-7
        legs        =   "Nyame Flanchard",      -- DT-8
        feet        =   "Nyame Sollerets",      -- DT-7
        neck        =   "Loricate Torque +1",   -- DT-6
        waist       =   "Flume Belt +1",        -- PDT-4
        left_ear    =   "Etiolation Earring",   -- MDT-3
        right_ear   =   "Odnowa Earring +1",    -- MDT-2
        left_ring   =   "Stikini Ring +1",      -- Refresh+1
        right_ring  =   "Murky Ring",           -- DT-10 (Defending Ring is in the Mog Locker)
        back        =   "Moonlight Cape",       -- DT-6
    }
    -- The dt/mdt idle modes point at the same capped set, so F9 can't drop you into an uncapped one.
    sets.me.idle.dt = sets.me.idle.refresh
    sets.me.idle.mdt = sets.me.idle.refresh

    sets.me.resting = {}

    sets.me.latent_refresh = {waist="Fucho-no-Obi"}

    ------------------------------------------------------------------------------------------------------
    -- Dual Wield sets
    ------------------------------------------------------------------------------------------------------
    -- DT-25 (Nyame head/body, Malignance gloves/boots)
    sets.me.melee.normaldw = {
        ammo        =   "Coiste Bodhar",
        head        =   "Nyame Helm",           -- DT-7
        body        =   "Nyame Mail",           -- DT-9
        hands       =   "Malignance Gloves",    -- DT-5, STP+12
        legs        =   "Carmine Cuisses +1",
        feet        =   "Malignance Boots",     -- DT-4, STP+9
        neck        =   "Combatant's Torque",
        waist       =   "Reiki Yotai",          -- DW+7
        left_ear    =   "Eabani Earring",       -- DW+4
        right_ear   =   "Sherida Earring",
        left_ring   =   {name="Chirich Ring +1", bag="wardrobe3"},
        right_ring  =   {name="Chirich Ring +1", bag="wardrobe5"},
        back        =   RDMCape.TP,
    }
    sets.me.melee.accdw = set_combine(sets.me.melee.normaldw,{
        neck        =   "Sanctity Necklace",
        right_ear   =   "Mache Earring +1",
        waist       =   "Kentarch Belt +1",
    })
    -- TP+DT toggle (F8): DT-52
    sets.me.melee.dtdw = set_combine(sets.me.melee.normaldw,{
        legs        =   "Nyame Flanchard",      -- DT-8
        feet        =   "Nyame Sollerets",      -- DT-7
        neck        =   "Loricate Torque +1",   -- DT-6
        right_ring  =   "Murky Ring",           -- DT-10
    })
    sets.me.melee.mdtdw = sets.me.melee.dtdw

    ------------------------------------------------------------------------------------------------------
    -- Single Wield sets (shield in the off hand)
    ------------------------------------------------------------------------------------------------------
    sets.me.melee.normalsw = set_combine(sets.me.melee.normaldw,{
        waist       =   "Windbuffet Belt +1",
        left_ear    =   "Telos Earring",
    })
    sets.me.melee.accsw = set_combine(sets.me.melee.accdw,{
        left_ear    =   "Telos Earring",
    })
    sets.me.melee.dtsw = set_combine(sets.me.melee.dtdw,{
        waist       =   "Windbuffet Belt +1",
        left_ear    =   "Telos Earring",
    })
    sets.me.melee.mdtsw = sets.me.melee.dtsw

    ------------------------------------------------------------------------------------------------------
    -- Weapon Skills sets just add them by name.
    ------------------------------------------------------------------------------------------------------
    sets.me["Savage Blade"] = {
        ammo        =   "Oshasha's Treatise",   -- WSD+3
        head        =   RELIC.Head,             -- Vitiation: WSD
        body        =   "Nyame Mail",
        hands       =   AF.Hands,               -- Atrophy: WSD
        legs        =   "Nyame Flanchard",
        feet        =   EMPY.Feet,              -- Lethargy +2: WSD+8
        neck        =   "Rep. Plat. Medal",     -- STR+10, Attack+30
        waist       =   "Sailfi Belt +1",
        left_ear    =   { name="Moonshade Earring", augments={'Attack+4','TP Bonus +250',}},
        right_ear   =   "Regal Earring",
        left_ring   =   "Epaminondas's Ring",
        right_ring  =   "Ephramad's Ring",
        back        =   RDMCape.MACC,
    }
    sets.me["Black Halo"] = set_combine(sets.me["Savage Blade"], {
        right_ring  =   "Metamor. Ring +1",     -- MND (Black Halo is STR/MND)
    })
    sets.me["Requiescat"] = {
        ammo        =   "Coiste Bodhar",
        head        =   "Nyame Helm",
        body        =   "Nyame Mail",
        hands       =   "Malignance Gloves",
        legs        =   "Nyame Flanchard",
        feet        =   "Nyame Sollerets",
        neck        =   "Fotia Gorget",
        waist       =   "Fotia Belt",
        left_ear    =   { name="Moonshade Earring", augments={'Attack+4','TP Bonus +250',}},
        right_ear   =   "Sherida Earring",
        left_ring   =   "Metamor. Ring +1",
        right_ring  =   "Rufescent Ring",
        back        =   RDMCape.TP,
    }
    sets.me["Chant du Cygne"] = {
        ammo        =   "Yetshila +1",
        head        =   "Blistering Sallet +1",
        body        =   "Nyame Mail",
        hands       =   "Malignance Gloves",
        legs        =   "Nyame Flanchard",
        feet        =   "Nyame Sollerets",
        neck        =   "Fotia Gorget",
        waist       =   "Fotia Belt",
        left_ear    =   "Mache Earring +1",
        right_ear   =   "Sherida Earring",
        left_ring   =   "Ilabrat Ring",
        right_ring  =   "Ephramad's Ring",
        back        =   RDMCape.TP,
    }
    sets.me["Sanguine Blade"] = {
        ammo        =   "Pemphredo Tathlum",
        head        =   "Pixie Hairpin +1",
        body        =   "Nyame Mail",
        hands       =   "Jhakri Cuffs +2",
        legs        =   "Nyame Flanchard",
        feet        =   "Nyame Sollerets",
        neck        =   "Sibyl Scarf",
        waist       =   "Orpheus's Sash",
        left_ear    =   "Regal Earring",
        right_ear   =   "Friomisi Earring",
        left_ring   =   "Archon Ring",
        right_ring  =   "Epaminondas's Ring",
        back        =   RDMCape.MACC,
    }
    sets.me["Red Lotus Blade"] = set_combine(sets.me["Sanguine Blade"], {
        head        =   "Nyame Helm",
        left_ring   =   "Freke Ring",
    })
    sets.me["Seraph Blade"] = sets.me["Red Lotus Blade"]

    ---------------
    -- Casting Sets
    ---------------
    sets.precast = {}
    sets.midcast = {}
    sets.aftercast = {}
    sets.midcast.nuking = {}
    sets.midcast.MB = {}
    sets.midcast.enhancing = {}

    ----------
    -- Precast
    ----------
    -- Fast Cast: RDM traits give 30 (38 with job points); cap is 80.
    -- Atrophy head and Vitiation body give FC+14 each at +2/+3.
    sets.precast.casting = {
        ammo        =   "Sapience Orb",         -- 2
        head        =   AF.Head,                -- 14+
        body        =   RELIC.Body,             -- 14+
        hands       =   "Leyline Gloves",       -- 8
        legs        =   "Aya. Cosciales +2",    -- 6
        feet        =   "Carmine Greaves +1",   -- 8
        neck        =   "Loricate Torque +1",
        waist       =   "Flume Belt +1",
        left_ear    =   "Etiolation Earring",   -- 1
        right_ear   =   "Enchntr. Earring +1",  -- 2
        left_ring   =   "Kishar Ring",          -- 4
        right_ring  =   "Prolix Ring",          -- 2
        back        =   "Moonlight Cape",
    }

    sets.precast["Stun"] = sets.precast.casting
    sets.precast.enhancing = sets.precast.casting
    sets.precast.stoneskin = sets.precast.enhancing
    sets.precast.cure = set_combine(sets.precast.casting,{
        left_ring   =   "Lebeche Ring",         -- Cure casting time -10%
    })

    sets.precast["Chainspell"] = {body = RELIC.Body}

    ----------
    -- Midcast
    ----------
    sets.midcast.Obi = {waist="Hachirin-no-Obi"}
    sets.midcast.Orpheus = {waist="Orpheus's Sash"}

    sets.midcast.DarkHelix = {
        head        =   "Pixie Hairpin +1",
        waist       =   "Eschan Stone",
        left_ring   =   "Archon Ring",
    }
    sets.midcast.Helix = {
        waist       =   "Eschan Stone",
    }

    -- Catch-all for spells without their own set
    sets.midcast.casting = {
        ammo        =   "Pemphredo Tathlum",
        head        =   "Ea Hat +1",
        body        =   "Amalric Doublet +1",
        hands       =   "Amalric Gages +1",
        legs        =   "Ea Slops +1",
        feet        =   "Jhakri Pigaches +2",
        neck        =   "Sibyl Scarf",
        waist       =   "Eschan Stone",
        left_ear    =   "Friomisi Earring",
        right_ear   =   "Regal Earring",
        left_ring   =   "Metamor. Ring +1",
        right_ring  =   "Freke Ring",
        back        =   RDMCape.MACC,
    }

    sets.midcast.nuking.normal = sets.midcast.casting
    -- Magic Burst: Ea Hat +1 and Ea Slops +1 carry the MB damage; Locus Ring adds MB+5
    sets.midcast.MB.normal = set_combine(sets.midcast.nuking.normal, {
        right_ring  =   "Locus Ring",
    })
    sets.midcast.nuking.acc = set_combine(sets.midcast.nuking.normal, {
        body        =   "Jhakri Robe +2",
        neck        =   "Erra Pendant",         -- M.Acc+17
        right_ear   =   "Digni. Earring",
    })
    sets.midcast.MB.acc = set_combine(sets.midcast.nuking.acc, {
        right_ring  =   "Locus Ring",
    })

    -- Enfeebling
    sets.midcast.Enfeebling = {} -- leave Empty
    -- Type A: pure magic accuracy
    sets.midcast.Enfeebling.macc = {
        ammo        =   "Pemphredo Tathlum",
        head        =   RELIC.Head,             -- Enfeebling skill
        body        =   AF.Body,                -- Enfeebling skill
        hands       =   EMPY.Hands,             -- Enfeebling skill, DT
        legs        =   "Chironic Hose",        -- M.Acc+28, Enfeebling skill +13
        feet        =   RELIC.Feet,             -- Enfeebling skill and effect
        neck        =   "Erra Pendant",         -- M.Acc+17
        waist       =   "Luminary Sash",        -- M.Acc+10, MND+10
        left_ear    =   "Regal Earring",
        right_ear   =   "Digni. Earring",       -- M.Acc+10
        left_ring   =   "Stikini Ring +1",
        right_ring  =   "Stikini Ring +1",
        back        =   RDMCape.MACC,
    }
    sets.midcast["Stun"] = sets.midcast.Enfeebling.macc
    -- Type B: MND + potency (Paralyze, Slow, Addle)
    sets.midcast.Enfeebling.mndpot = set_combine(sets.midcast.Enfeebling.macc, {
        body        =   EMPY.Body,              -- Enfeebling magic effect
        right_ring  =   "Metamor. Ring +1",     -- MND
    })
    -- Type C: INT + potency (Blind)
    sets.midcast.Enfeebling.intpot = set_combine(sets.midcast.Enfeebling.macc, {
        body        =   EMPY.Body,
        right_ring  =   "Freke Ring",           -- INT
    })
    -- Type D: skill + potency (Frazzle, Distract)
    sets.midcast.Enfeebling.skillpot = set_combine(sets.midcast.Enfeebling.macc, {
        neck        =   "Incanter's Torque",    -- Magic skills +10
    })
    -- Type E: skill + MND + potency
    sets.midcast.Enfeebling.skillmndpot = set_combine(sets.midcast.Enfeebling.skillpot, {
        body        =   EMPY.Body,
        right_ring  =   "Metamor. Ring +1",
    })
    -- Type F: potency gear only (Dia, Bio, Gravity). This set was missing, so those spells got no gear.
    sets.midcast.Enfeebling.potency = set_combine(sets.midcast.Enfeebling.macc, {
        body        =   EMPY.Body,
    })

    -- Enhancing yourself (duration)
    sets.midcast.enhancing.duration = {
        ammo        =   "Homiliary",
        body        =   RELIC.Body,             -- Enhancing duration +10%
        hands       =   AF.Hands,               -- Enhancing duration +18% (+2)
        feet        =   EMPY.Feet,              -- Enhancing duration +35% (+2)
        neck        =   "Incanter's Torque",
        waist       =   "Olympus Sash",
        left_ear    =   "Etiolation Earring",
        right_ear   =   "Mimir Earring",        -- Enhancing skill +10
        left_ring   =   "Stikini Ring +1",
        right_ring  =   "Stikini Ring +1",
        back        =   RDMCape.MACC,
    }
    -- Potency spells like Temper and Enspells (skill)
    sets.midcast.enhancing.potency = set_combine(sets.midcast.enhancing.duration, {
        hands       =   RELIC.Hands,            -- Enhancing skill
        legs        =   AF.Legs,
    })
    -- Composure on someone else
    sets.midcast.enhancing.composure = set_combine(sets.midcast.enhancing.duration, {
        head        =   EMPY.Head,
        body        =   EMPY.Body,
        legs        =   EMPY.Legs,
    })

    -- Phalanx: Taeon pieces with Phalanx +3
    sets.midcast.phalanx = set_combine(sets.midcast.enhancing.duration, {
        body        =   { name="Taeon Tabard", augments={'Accuracy+20 Attack+20','Spell interruption rate down -9%','Phalanx +3',}},
        hands       =   { name="Taeon Gloves", augments={'Accuracy+22','Phalanx +3',}},
        legs        =   { name="Taeon Tights", augments={'Accuracy+20 Attack+20','"Cure" potency +3%','Phalanx +3',}},
        feet        =   { name="Taeon Boots", augments={'Accuracy+18 Attack+18','Spell interruption rate down -9%','Phalanx +3',}},
    })

    sets.midcast.stoneskin = set_combine(sets.midcast.enhancing.duration, {})
    sets.midcast.refresh = set_combine(sets.midcast.enhancing.duration, {
        body        =   AF.Body,                -- Refresh potency
        legs        =   EMPY.Legs,              -- Refresh potency
    })
    sets.midcast.aquaveil = sets.midcast.refresh

    sets.midcast["Drain"] = set_combine(sets.midcast.nuking.normal, {
        head        =   "Pixie Hairpin +1",
        neck        =   "Erra Pendant",
        left_ring   =   "Archon Ring",
    })
    sets.midcast["Aspir"] = sets.midcast["Drain"]

    sets.midcast.cure = {} -- Leave This Empty
    sets.midcast.cure.normal = {
        ammo        =   "Homiliary",
        head        =   "Nyame Helm",
        body        =   "Nyame Mail",
        hands       =   "Nyame Gauntlets",
        legs        =   "Chironic Hose",        -- Cure potency
        feet        =   "Medium's Sabots",      -- Cure potency
        neck        =   "Incanter's Torque",
        waist       =   "Luminary Sash",
        left_ear    =   "Mendi. Earring",       -- Cure potency +5%
        right_ear   =   "Regal Earring",
        left_ring   =   "Stikini Ring +1",
        right_ring  =   "Lebeche Ring",         -- Cure potency +3%
        back        =   "Moonlight Cape",
    }
    sets.midcast.cure.weather = set_combine(sets.midcast.cure.normal,{
        waist       =   "Hachirin-no-Obi",
    })

    sets.midcast.regen = set_combine(sets.midcast.enhancing.duration, {})

    -- No aftercast sets: the library picks idle/melee gear itself.

end
