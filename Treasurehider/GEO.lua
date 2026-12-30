
--[[
        Custom commands:
    
        Toggle Function: 
        gs c toggle melee               Locks / unlocks weapon, shield and bell together so you keep TP (F12). HUD: Lock Weapon
        gs c toggle mb                  Toggles Magic Burst Mode on / off.
        gs c toggle runspeed            Toggles locking on / off Geomancy Sandals +3
        gs c toggle subtleblow          Toggles the Subtle Blow melee sets on / off (short form: gs c toggle sb). Macro: /console gs c toggle subtleblow
        gs c toggle idlemode            Toggles between Refresh and DT idle mode. Activating Sublimation JA will auto replace refresh set for sublimation set. DT set will superceed both.        
        gs c toggle regenmode           Toggles between Hybrid, Duration and Potency mode for regen set  
        gs c toggle nukemode            Toggles between Normal and Accuracy mode for midcast Nuking sets (MB included)  
        gs c toggle matchsc             Toggles auto swapping element to match the last SC that just happenned.
		
        Casting functions:
        these are to set fewer macros (2 cycle, 5 cast) to save macro space when playing lazily with controler
        
        gs c nuke cycle              	Cycles element type for nuking & SC
		gs c nuke cycledown				Cycles element type for nuking & SC	in reverse order
        gs c nuke t1                    Cast tier 1 nuke of saved element 
        gs c nuke t2                    Cast tier 2 nuke of saved element 
        gs c nuke t3                    Cast tier 3 nuke of saved element 
        gs c nuke t4                    Cast tier 4 nuke of saved element 
        gs c nuke t5                    Cast tier 5 nuke of saved element 
        gs c nuke ra1                   Cast tier 1 -ra nuke of saved element 
        gs c nuke ra2                   Cast tier 2 -ra nuke of saved element 
        gs c nuke ra3                   Cast tier 3 -ra nuke of saved element 	
		
		gs c geo geocycle				Cycles Geomancy Spell
		gs c geo geocycledown			Cycles Geomancy Spell in reverse order
		gs c geo indicycle				Cycles IndiColure Spell
		gs c geo indicycledown			Cycles IndiColure Spell in reverse order
		gs c geo geo					Cast saved Geo Spell
		gs c geo indi					Cast saved Indi Spell

        HUD Functions:
        gs c hud hide                   Toggles the Hud entirely on or off
        gs c hud hidemode               Toggles the Modes section of the HUD on or off
        gs c hud hidejob                Toggles the job section of the HUD on or off
        gs c hud hidebattle             Toggles the Battle section of the HUD on or off
        gs c hud lite                   Toggles the HUD in lightweight style for less screen estate usage. Also on ALT-END
        gs c hud keybinds               Toggles Display of the HUD keybindings (my defaults) You can change just under the binds in the Gearsets file.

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


include('organizer-lib') -- Remove if you dont use Organizer

--------------------------------------------------------------------------------------------------------------
res = require('resources')      -- leave this as is    
texts = require('texts')        -- leave this as is    
include('Modes.lua')            -- leave this as is      
--------------------------------------------------------------------------------------------------------------

-- Define your modes: 
-- You can add or remove modes in the table below, they will get picked up in the cycle automatically. 
-- to define sets for idle if you add more modes, name them: sets.me.idle.mymode and add 'mymode' in the group.
-- to define sets for regen if you add more modes, name them: sets.midcast.regen.mymode and add 'mymode' in the group.
-- Same idea for nuke modes. 
-- One idle mode: each idle set already caps DT- while keeping refresh / pet stats, so a separate DT mode isn't needed.
idleModes = M('normal')
-- To add a new mode to nuking, you need to define both sets: sets.midcast.nuking.mynewmode as well as sets.midcast.MB.mynewmode
nukeModes = M('normal', 'acc')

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
    windower.send_command('bind insert gs c nuke cycle')            -- insert Cycles Nuke element
    windower.send_command('bind delete gs c nuke cycledown')        -- delete Cycles Nuke element in reverse order   
    windower.send_command('bind home gs c geo geocycle') 			-- home Cycles Geomancy Spell
    windower.send_command('bind PAGEUP gs c geo geocycledown') 		-- end Cycles Geomancy Spell in reverse order	
    windower.send_command('bind PAGEDOWN gs c geo indicycle') 		-- PgUP Cycles IndiColure Spell
    windower.send_command('bind end gs c geo indicycledown') 	    -- PgDown Cycles IndiColure Spell in reverse order	
    windower.send_command('bind !f9 gs c toggle runspeed') 			-- Alt-F9 toggles locking on / off Herald's Gaiters
	windower.send_command('bind f10 gs c toggle mb')				-- F10 toggles Magic Burst Mode on / off.
    windower.send_command('bind !f10 gs c toggle nukemode')         -- Alt-F10 to change Nuking Mode
    windower.send_command('bind ^F10 gs c toggle matchsc')          -- CTRL-F10 to change Match SC Mode         
    windower.send_command('bind f12 gs c toggle melee')				-- F12 Toggle Melee mode on / off and locking of weapons
	windower.send_command('bind f9 gs c toggle idlemode')			-- F9 Toggles between MasterRefresh or MasterDT when no luopan is out
--[[
    This gets passed in when the Keybinds is turned on.
    Each one matches to a given variable within the text object
    IF you changed the Default Keybind above, Edit the ones below so it can be reflected in the hud using "//gs c hud keybinds" command
]]																	-- or between Full Pet Regen+DT or Hybrid PetDT and MasterDT when a Luopan is out
keybinds_on = {}
keybinds_on['key_bind_idle'] = '(F9)'
keybinds_on['key_bind_regen'] = '(END)'
keybinds_on['key_bind_casting'] = '(ALT-F10)'
keybinds_on['key_bind_mburst'] = '(F10)'
keybinds_on['key_bind_matchsc'] = '(CTRL-F10)'

keybinds_on['key_bind_element_cycle'] = '(INS + DEL)'
keybinds_on['key_bind_geo_cycle'] = '(HOME + PgUP)'
keybinds_on['key_bind_indi_cycle'] = '(End + PgDOWN)'
keybinds_on['key_bind_lock_weapon'] = '(F12)'
keybinds_on['key_bind_movespeed_lock'] = '(ALT-F9)'
keybinds_on['key_bind_subtleblow'] = '       '   -- no key bound: use /console gs c toggle subtleblow


-- Remember to unbind your keybinds on job change.
function user_unload()
    send_command('unbind insert')
    send_command('unbind delete')
    send_command('unbind home')
    send_command('unbind PAGEUP')
    send_command('unbind PAGEDOWN')
    send_command('unbind end')
    send_command('unbind f10')
    send_command('unbind f12')
    send_command('unbind f9')
    send_command('unbind !f9')
end

--------------------------------------------------------------------------------------------------------------
include('GEO_Lib.lua')          -- leave this as is     
--------------------------------------------------------------------------------------------------------------

geomancy:set('Geo-Frailty')     -- Geo Spell Default      (when you first load lua / change jobs the saved spells is this one)
indicolure:set('Indi-Refresh')  -- Indi Spell Default     (when you first load lua / change jobs the saved spells is this one)
validateTextInformation()

-- Optional. Swap to your geo macro sheet / book
set_macros(5,18) -- Sheet, Book   
windower.send_command('wait 6;input /lockstyleset 181')

-- Optional 
include('Treasurehider-Globals.lua') -- I list all my Augmented gears in a sidecar file since it's shared across many jobs. 
include('Treasurehider-Doom.lua')   -- Doom: auto-lock Nicander's Necklace + Gishdubar Sash until it's gone
include('Treasurehider-WarpGear.lua')   -- Warp Ring, Maat's Cap etc.: stay on when equipped by hand

-- Shield follows the weapon: any time the main slot is locked, the shield is locked too, because swapping either one wipes TP.
-- F12 (gs c toggle melee) already locks main, sub and range together. This also covers locking only the weapon, e.g. //gs disable main.
-- The shield unlocks by itself once the main slot is unlocked. The flag lives on gearswap so it survives //gs reload, like the lock does.
local equip_before_shield_lock = equip
function equip(...)
    local locks, slots = gearswap.disable_table, gearswap.slot_map
    if locks[slots.main] then
        if not locks[slots.sub] then
            disable('sub')
            gearswap.geo_shield_held = true
        end
    elseif gearswap.geo_shield_held then
        gearswap.geo_shield_held = nil
        enable('sub')
    end
    return equip_before_shield_lock(...)
end

-- Setup your Gear Sets below:
function get_sets()
  
    -- My formatting is very easy to follow. All sets that pertain to my character doing things are under 'me'.
    -- All sets that are equipped to faciliate my.pan's behaviour or abilities are under .pan', eg, Perpetuation, Blood Pacts, etc
      
    sets.me = {}        -- leave this empty
    sets.pan = {}       -- leave this empty
	sets.me.idle = {}	-- leave this empty    
	sets.pan.idle = {}	-- leave this empty 

	-- sets starting with sets.me means you DONT have a luopan currently out.
	-- sets starting with sets.pan means you DO have a luopan currently out.

    -- Your idle set when you DON'T have a luopan out
    -- DT: PDT-60 (Genmei 10, Null Masque 10, Nyame 8, Loricate 6, Alabaster 5, Azimuth ear 5, Murky 10, Moonlight 6), MDT-50 (same minus Genmei). Both at the 50 cap.
    -- Nyame legs kept for their Defense, Evasion, VIT and Magic Evasion.
    -- Refresh: Null Masque +1, Azimuth Coat +4, Bagua Mitaines, Stikini +1. Gishdubar: received Refresh lasts longer.
    sets.me.idle.normal = {
        main="Idris",
        sub="Genmei Shield",          -- PDT-10
        range="Dunna",            -- keep the bell on in every set: an ammo here would knock Dunna off
        head="Null Masque",    -- DT-10 Refresh+1 Regen+3 (Azimuth Hood: DT-12; Alabaster makes up the DT)
        body="Azimuth Coat +3",       -- Refresh+4 (Shamash Robe: Refresh+3, PDT-10; PDT is over the cap without it)
        hands="Bagua Mitaines +4",    -- Refresh (+2 at +3)
        legs="Nyame Flanchard",       -- DT-8, DEF/Evasion/VIT/Magic Evasion
        feet="Geomancy Sandals +3",   -- Movement speed +18% (slot was empty)
        neck="Loricate Torque +1",    -- DT-6 (Bagua Charm does nothing without a luopan)
        ear1="Alabaster Earring",     -- DT-5 HP+100 (was Etiolation, MDT-3)
        ear2="Azimuth Earring +1",    -- DT-5
        ring1="Murky Ring",           -- DT-10
        ring2={name="Stikini Ring +1", bag="wardrobe5"}, -- Refresh+1 (Gelatinous PDT is over cap here)
        back="Moonlight Cape",        -- DT-6
        waist="Gishdubar Sash",       -- Refresh received +20s duration (Isa Belt is pet-only, useless with no luopan)
    }
	
	-- This or herald gaiters or +1 +2 +3... 
	sets.me.movespeed = {feet="Geomancy Sandals +3"}	
	

    -- Your MP Recovered Whilst Resting Set
    sets.me.resting = { 
		-- Chatoyant Staff isn't in your inventory export, so nothing to swap here.
    }
	
	sets.me.latent_refresh = {waist="Fucho-no-obi"}
	
	
    -----------------------
    -- Luopan Perpetuation
    -----------------------
      
    -- Luopan's Out --  notice sets.pan 
    -- This is the base for all perpetuation scenarios, as seen below
    -- Priority: Luopan DT cap (-87.5%, reached by Idris + Geomancy Mitaines), then Luopan regen, then your own DT.
    -- Your DT: PDT-59 (Genmei 10, Hood 12, Loricate 6, Alabaster 5, Azimuth ear 5, Mitaines 3, Murky 10, Nyame 8),
    -- MDT-50 (same minus Genmei and Mitaines, plus Purity 4). Both at the 50 cap. Refresh+4 from the Coat (was +5 from Shamash and two Stikinis, but DT was under the cap).
    sets.pan.idle.normal = {
        main="Idris",
        sub="Genmei Shield",          -- PDT-10
        range="Dunna",
        head="Azimuth Hood +3",       -- DT-12, Luopan Regen+5
        neck="Loricate Torque +1",    -- DT-6 (was Bagua Charm, which only matters while casting)
        ear1="Alabaster Earring",     -- DT (replaces Sanare, which is magic DT only)
        ear2="Azimuth Earring +1",    -- DT-5
		body="Azimuth Coat +3",       -- Refresh+4 (Shamash Robe: Refresh+3, PDT-10)
        hands="Geomancy Mitaines +3", -- Luopan DT-13, PDT-3
		ring1="Murky Ring",           -- DT-10 (replaces a Stikini: without it PDT was 49 and MDT 36)
		ring2={name="Purity Ring", bag="wardrobe"}, -- MDT-4 (replaces the other Stikini so magic DT reaches 50; Defending Ring is in the Mog Locker, which GearSwap can't use)
        back="Nantosuelta's Cape",    -- Pet Regen
        waist="Isa Belt",
        legs="Nyame Flanchard",       -- DT-8
        feet="Bagua Sandals +3",      -- Luopan regen
    }

    -- Combat Related Sets
      
    -- Melee
    -- Anything you equip here will overwrite the perpetuation/refresh in that slot.
	-- No Luopan out
	-- they end in [idleMode] so it will derive from either the normal or the dt set depending in which mode you are then add the pieces filled in below.
    -- Idris is your best club: DMG 175, Exudation aftermath (Lv3 occasionally attacks 2-3x), and Luopan DT-25%.
    -- Swap main to Maxentius by hand if you want Black Halo (it needs Maxentius or Kaja Rod in the main hand).
    sets.me.melee = set_combine(sets.me.idle.normal,{
		main="Idris",
		sub="Genmei Shield",
		range="Dunna",            -- keep the bell on in every set: an ammo here would knock Dunna off
        head="Nyame Helm",
        body="Nyame Mail",
        hands="Azimuth Gloves +3",    -- DT-12 and Acc+62 (Nyame: DT-7, Acc+40)
		legs="Nyame Flanchard",
        feet="Azimuth Gaiters +3",    -- DT-11 and Acc+60 (Nyame: DT-7, Acc+40)
        neck="Bathy Choker +1",       -- Subtle Blow+11: less TP for the mob (was Combatant's Torque)
        ear1="Brutal Earring",        -- Double Attack (you can't dual wield, so multi-attack matters more)
        ear2="Telos Earring",
        ring1={name="Chirich Ring +1", bag="wardrobe3"},
        ring2={name="Chirich Ring +1", bag="wardrobe5"},
        waist="Cornelia's Belt",      -- Haste+10% toward the 25% gear haste cap
    })
	
    -- Luopan is out
	-- Same as above, but keeps Geomancy Mitaines so the luopan stays at the -87.5% DT cap.
	sets.pan.melee = set_combine(sets.pan.idle.normal,{
		main="Idris",
		sub="Genmei Shield",
		range="Dunna",
        head="Nyame Helm",
        body="Nyame Mail",
        hands="Geomancy Mitaines +3", -- Luopan DT-13% (Idris -25% + base -50% + this = cap)
		legs="Nyame Flanchard",
        feet="Azimuth Gaiters +3",    -- DT-11 and Acc+60 (Nyame: DT-7, Acc+40)
        neck="Bathy Choker +1",       -- Subtle Blow+11: less TP for the mob (was Combatant's Torque)
        ear1="Telos Earring",
        ear2="Azimuth Earring +1",    -- DT-5. Keep in ear2 like the idle set: GearSwap can't move an earring between slots in one swap.
        -- DT: Nyame head/body/legs ~24 + Azimuth Gaiters 11 + Murky 10 + Azimuth ear 5 = ~DT-50; Genmei/Mitaines push PDT past the cap.
        ring1="Murky Ring",           -- DT-10
        ring2={name="Chirich Ring +1", bag="wardrobe5"}, -- Store TP / Accuracy
        waist="Cornelia's Belt",
    }) 
    
    -- Subtle Blow melee sets: toggled with //gs c toggle subtleblow (macro: /console gs c toggle subtleblow).
    -- Subtle Blow lowers the TP the mob gains from your hits. Caps: Subtle Blow 50%, Subtle Blow II 50%, both together 75%.
    -- You own no Subtle Blow II gear a GEO can wear, so these only use Subtle Blow (I).
    -- No luopan: Bathy Choker +1 (11) + 2x Chirich Ring +1 (20) + Dignitary's Earring (5) + Isa Belt (5) = Subtle Blow 41.
    -- DT: Nyame head/body/legs 24 + Azimuth Gloves 12 + Azimuth Gaiters 11 + Isa Belt 3 = DT-50 (cap), PDT-60 with Genmei.
    -- Cost: Brutal Earring (Double Attack) and Cornelia's Belt (Haste+10%).
    sets.me.meleeSB = set_combine(sets.me.melee,{
        head="Null Masque",           -- Haste+10% (Nyame: 6%): wins back some of the haste lost with Cornelia's Belt. DT-10, Acc+50
        ear1="Dignitary's Earring",   -- Subtle Blow+5, Store TP+3, Acc+10 (replaces Brutal Earring)
        waist="Isa Belt",             -- Subtle Blow+5, DT-3 (replaces Cornelia's Belt)
    })

    -- Luopan out: Bathy (11) + Chirich +1 (10) + Dignitary's (5) + Isa Belt (5) = Subtle Blow 31.
    -- Murky Ring stays: swapping it for the second Chirich would give Subtle Blow 41 but drop DT to 43 (MDT under the cap).
    -- DT: Nyame head/body/legs 24 + Azimuth Gaiters 11 + Azimuth Earring 5 + Murky 10 + Isa Belt 3 = DT-53, PDT-66 with Genmei and Mitaines.
    sets.pan.meleeSB = set_combine(sets.pan.melee,{
        head="Null Masque",           -- Haste+10% (Nyame: 6%), DT-10, Acc+50
        ear1="Dignitary's Earring",   -- Subtle Blow+5 (replaces Telos Earring)
        waist="Isa Belt",             -- Subtle Blow+5, DT-3 (replaces Cornelia's Belt)
    })

    -- Weapon Skill sets
	-- Example:
    -- No main/sub in WS sets: changing weapons during a weapon skill wipes your TP.
    sets.me["Flash Nova"] = {
        head="Nyame Helm",
        body="Nyame Mail",
        hands="Nyame Gauntlets",
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck="Baetyl Pendant",
        ear1="Regal Earring",
        ear2="Moonshade Earring",     -- TP Bonus +250 (Malignance Earring not owned)
        ring1="Epaminondas's Ring",   -- (Karieyh Ring +1 not owned)
        ring2="Freke Ring",
        waist="Fotia Belt",
    }

    sets.me["Black Halo"] = {
        head="Nyame Helm",
        body="Nyame Mail",
        hands="Nyame Gauntlets",
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        range="Dunna",            -- keep the bell on in every set: an ammo here would knock Dunna off
        neck="Republican Platinum Medal", -- STR+10, Attack+30
        ear1="Moonshade Earring",     -- TP Bonus: Black Halo's fTP rises steeply with TP (3.0 / 7.25 / 9.75)
        ear2="Regal Earring",         -- MND (Black Halo is 70% MND)
        ring1="Epaminondas's Ring",   -- WS damage (same slot as Exudation/Judgment)
        ring2="Metamorph Ring +1",    -- MND (Black Halo is 70% MND)
        waist="Grunfeld Rope",
		back="Null Shawl"        -- Acc+50, Double Attack+7% (Nantosuelta's has no WS stats)
    }

    -- Judgment (BG-Wiki): single-hit PHYSICAL club WS, 50% STR / 50% MND, fTP 3.5 / 8.75 / 12.0.
    -- One big hit whose fTP climbs with TP, so: WS damage, TP Bonus, STR/MND and Attack. Works with Idris or Maxentius.
    sets.me["Judgment"] = {
        range="Dunna",            -- keep the bell on in every set: an ammo here would knock Dunna off
        head="Nyame Helm",            -- Nyame: Accuracy, Attack and WS damage on every piece
        body="Nyame Mail",
        hands="Nyame Gauntlets",
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck="Republican Platinum Medal", -- STR+10, Attack+30
        ear1="Moonshade Earring",     -- TP Bonus +250: pushes fTP toward the 12.0 at 3000 TP
        ear2="Regal Earring",         -- MND
        ring1="Epaminondas's Ring",   -- WS damage
        ring2="Metamorph Ring +1",
        waist="Grunfeld Rope",
        back="Null Shawl",        -- Acc+50, Double Attack+7% (Nantosuelta's has no WS stats)
    }

    -- Multi-hit physical club WS: Fotia neck/belt boost every hit; Nyame adds the Accuracy/Attack the Bagua set lacks.
    sets.me["Realmrazer"] = {
        range="Dunna",            -- keep the bell on in every set: an ammo here would knock Dunna off
        head="Nyame Helm",
        body="Nyame Mail",
        hands="Nyame Gauntlets",
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck="Fotia Gorget",
        ear1="Regal Earring",
        ear2="Telos Earring",         -- Accuracy (Realmrazer's TP raises accuracy, not damage, so no Moonshade)
        ring1="Rufescent Ring",
        ring2="Epaminondas's Ring",
        waist="Fotia Belt",
        back="Null Shawl",        -- Acc+50, Double Attack+7% (Nantosuelta's has no WS stats)
    }
	
    -- Exudation (BG-Wiki): single-target PHYSICAL club WS, 50% INT / 50% MND, fTP 2.8,
    -- and TP raises ATTACK (+50% / +262.5% / +375%). So: Attack, WS damage, INT/MND, TP Bonus.
    -- The old Bagua set had no Attack and no WS damage, which is why it hit soft.
    sets.me["Exudation"] = {
        range="Dunna",            -- keep the bell on in every set: an ammo here would knock Dunna off
        head="Nyame Helm",            -- Nyame Path B: Accuracy, Attack and WS damage on every piece
        body="Nyame Mail",
        hands="Nyame Gauntlets",
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck="Republican Platinum Medal", -- Attack+30
        ear1="Moonshade Earring",     -- TP Bonus +250: more TP = more Attack on Exudation
        ear2="Regal Earring",         -- INT/MND
        ring1="Epaminondas's Ring",   -- WS damage
        ring2="Metamorph Ring +1",
        waist="Fotia Belt",
        back="Null Shawl",        -- Acc+50, Double Attack+7% (Nantosuelta's has no WS stats)
    } 
    -- Feel free to add new weapon skills, make sure you spell it the same as in game.
  
    ---------------
    -- Casting Sets
    ---------------
      
    sets.precast = {}               -- leave this empty    
    sets.midcast = {}               -- leave this empty    
    sets.aftercast = {}             -- leave this empty    
    sets.midcast.nuking = {}        -- leave this empty
    sets.midcast.MB = {}            -- leave this empty    
    ----------
    -- Precast
    ----------
      
    -- NOTE: Dunna stays in the range slot in EVERY set and no set lists an ammo. Equipping an ammo
    -- removes the bell, which drops your Handbell skill (weaker Geo/Indi) and makes you blink.
    -- Generic Casting Set that all others take off of. Here you should add all your fast cast  
    sets.precast.casting = {
    --  /RDM --15
		main="Malevolence", --5
        range="Dunna", --3
        head="Amalric Coif +1", --11
        body="Dalmatica", --5 (augment)
        hands="Jhakri Cuffs +2",
        legs="Geomancy Pants +3", --15
        feet="Jhakri Pigaches +2", --1
        neck="Incanter's Torque",
        ear1="Etiolation Earring", --1
		ear2="Enchanter's Earring +1", --2 (Azimuth Earring has no Fast Cast)
        ring1="Kishar Ring", --4
		ring2="Prolix Ring", --2
        back="Lifestream Cape", --7
    }   

    sets.precast.geomancy = set_combine(sets.precast.casting,{
        
    })
    -- Enhancing Magic, eg. Siegal Sash, etc
    sets.precast.enhancing = set_combine(sets.precast.casting,{

    })
  
    -- Stoneskin casting time -, works off of enhancing -
    sets.precast.stoneskin = set_combine(sets.precast.enhancing,{

    })
      
    -- Curing Precast, Cure Spell Casting time -
    sets.precast.cure = set_combine(sets.precast.casting,{
		main="Serenity", -- "Cure" spellcasting time -10% (Gada is -4%)
		sub="Enki Strap",
		range="Dunna",            -- keep the bell on in every set: an ammo here would knock Dunna off
        head="Amalric Coif +1",
        body="Jhakri Robe +2",
        hands="Jhakri Cuffs +2",
        legs="Geomancy Pants +3",
        feet="Medium's Sabots",
        neck="Incanter's Torque",
        ear1="Regal Earring",
        ear2="Mendicant's Earring",
        ring1="Lebeche Ring",
        ring2="Prolix Ring",
        waist="Luminary Sash",
		back="Tempered Cape +1",
    })
    sets.precast.regen = set_combine(sets.precast.casting,{

    })     
    ---------------------
    -- Ability Precasting
    ---------------------
	
	-- Fill up with your JSE! 
    sets.precast["Life Cycle"] = {
    	body = "Geomancy Tunic +4",
    }
    sets.precast["Bolster"] = {
    	body = "Bagua Tunic +3",
    }
    sets.precast["Primeval Zeal"] = {
    	head = "Bagua Galero +3",
    }  
    sets.precast["Cardinal Chant"] = {
    	head = "Geomancy Galero +3",
    }  
    sets.precast["Full Circle"] = {
    	head = "Azimuth Hood +3",
    }  
    sets.precast["Curative Recantation"] = {
    	hands = "Bagua mitaines +4",
    }  
    sets.precast["Mending Halation"] = {
    	legs = "Bagua Pants +3",
    }
    sets.precast["Radial Arcana"] = {
    	feet = "Bagua Sandals +3",
    }

    ----------
    -- Midcast
    ----------
            
    -- Whatever you want to equip mid-cast as a catch all for all spells, and we'll overwrite later for individual spells
    sets.midcast.casting = {
		main="Wizard's rod",
		sub="Ammurapi Shield",
		--ammo="Pemphredo Tathlum",
		range="Dunna",            -- keep the bell on in every set: an ammo here would knock Dunna off
        head="Bagua Galero +3",
        body="Amalric Doublet +1",
        hands="Amalric Gages +1",
        legs="Geomancy Pants +3",
        feet="Bagua Sandals +3",
        neck="Incanter's Torque",
        ear1="Barkarole Earring",
		ear2="Azimuth Earring +1",
        ring1="Locus Ring",
        ring2="Freke Ring",
        waist="Yamabuki-no-obi",
		back="Nantosuelta's Cape",
    }
	
	-- +skill for Geo spells /
    sets.midcast.geo = set_combine(sets.midcast.casting,{
		--447geo + 412hand = 839 Base
		main="Idris", --10
		sub="Genmei Shield", -- PDT-10 (Ammurapi only helps nukes)
        range="Dunna", --5
        head="Azimuth Hood +3", --20
        body="Bagua Tunic +3", --16
        hands="Geomancy Mitaines +3", --19
        legs="Geomancy Pants +3", -- SIRD 24%
        feet="Azimuth Gaiters +3", -- DT-11 (Nyame was DT-7); you're over 900 skill without Medium's Sabots
        neck="Bagua Charm +2", --7
        ear1="Etiolation Earring",
        ring1="Murky Ring", -- DT-10
        ring2={name="Stikini Ring +1", bag="wardrobe5"},
        back="Lifestream Cape", --15
		-- ~924 combined skill; 900 is the cap, so remaining slots go to DT
    })
	-- For Indi Spells
    sets.midcast.indi = set_combine(sets.midcast.geo,{
		legs="Bagua Pants +3",  -- Indicolure duration +21
		feet="Azimuth Gaiters +3", -- Indicolure duration +30, DT-11. Feet add no Geomancy skill, so skill stays ~924 (cap 900).
        back="Lifestream Cape", -- Geomancy skill + Indi duration (Nantosuelta's pet-regen cape adds nothing to an Indi)
    })

	sets.midcast.Obi = {
	    waist="Hachirin-no-Obi",
	}
	
	-- Nuking
    sets.midcast.nuking.normal = set_combine(sets.midcast.casting,{
		main="Idris", -- Bunzi's Rod isn't owned, so the precast weapon was staying on
		sub="Culminus",           -- M.Dmg+75 MAB+20: a little more damage than Ammurapi; acc modes keep Ammurapi
		head="Azimuth Hood +3", -- MAB+51, Magic Damage+31, M.Acc+61 (vs Bagua Galero MAB+49)
		body="Azimuth Coat +3",   -- MAB+59, M.Acc+64, Magic Damage+34, Elemental skill+28, INT+50, MBD II+5 (Amalric Doublet: no Magic Damage)
		hands="Azimuth Gloves +3", -- MAB+52, M.Acc+62, Magic Damage+32, DT-12 (Amalric Gages: no Magic Damage, M.Acc only 20)
		legs="Azimuth Tights +3", -- MAB+58, M.Acc+63, Magic Damage+33, INT+55 (Bagua Pants: MAB+51, no Magic Damage)
		feet="Azimuth Gaiters +3", -- MAB+50, M.Acc+60, Magic Damage+30, DT-11 (Bagua Sandals: MAB+48, no Magic Damage)
		neck="Sibyl Scarf",
		waist="Orpheus's Sash",
		back="Null Shawl",        -- M.Acc+50 (Nantosuelta's from the casting set is only M.Acc+10; neither has MAB)
    })
	sets.midcast.MB.normal = set_combine(sets.midcast.nuking.normal, {
		head="Ea Hat +1",
		body="Ea Houppe. +1",
		hands="Bagua Mitaines +4", -- Magic Burst damage +12 (at +3), MAB+50
		legs="Ea Slops +1",
		-- Mujin Band isn't owned; ring stays Locus Ring
		-- Azimuth Tights +3 (MB damage+15) stays out: Ea Hat/Houppe/Slops + Mitaines + Locus already reach the 40% MB damage cap, and the Ea pieces add MB damage II+24, which has no cap
	})
    sets.midcast.nuking.acc = set_combine(sets.midcast.nuking.normal,{
		sub="Ammurapi Shield",    -- M.Acc+38 INT+13
		range="Dunna",            -- keep the bell on in every set: an ammo here would knock Dunna off
		ear2="Azimuth Earring +1",
		ring2={name="Stikini Ring +1", bag="wardrobe5"},
    })
    sets.midcast.MB.acc = set_combine(sets.midcast.MB.normal, {
		sub="Ammurapi Shield",
		range="Dunna",            -- keep the bell on in every set: an ammo here would knock Dunna off
		ear2="Azimuth Earring +1",
    })

	-- Enfeebling
	sets.midcast.IntEnfeebling = set_combine(sets.midcast.casting,{
		main="Contemplator +1",
		sub="Enki Strap",
		range="Dunna",            -- keep the bell on in every set: an ammo here would knock Dunna off
        head="Geomancy Galero +3",
        body="Geomancy Tunic +4",
        hands="Azimuth Gloves +3",    -- M.Acc+62, Enfeebling skill+28, DT-12 (see MND set note)
        legs="Geomancy Pants +3",
        feet="Geomancy Sandals +3",
        neck="Null Loop",         -- M.Acc+50 (Bagua Charm: M.Acc+30, its other stats are for the luopan)
		ear1="Barkarole Earring",
		ear2="Azimuth Earring +1",
        ring1={name="Stikini Ring +1", bag="wardrobe4"},
        ring2={name="Stikini Ring +1", bag="wardrobe5"},
        waist="Luminary Sash",
		back="Null Shawl",        -- M.Acc+50 beats Altruistic Cape's small skill bonus for landing enfeebles
    })
	sets.midcast.MndEnfeebling = set_combine(sets.midcast.casting,{
		main="Idris",
		sub="Ammurapi Shield",
		range="Dunna",            -- keep the bell on in every set: an ammo here would knock Dunna off
        head="Geomancy Galero +3",
        body="Geomancy Tunic +4",
        hands="Azimuth Gloves +3",    -- M.Acc+62 + Enfeebling skill+28 + DT-12. Outweighs Geomancy Mitaines (M.Acc+48) plus the one Geomancy set-bonus step you give up
        legs="Geomancy Pants +3",
        feet="Geomancy Sandals +3",
        neck="Null Loop",         -- M.Acc+50 (Erra Pendant: M.Acc+17, its other stats are for dark magic)
        ear1="Regal Earring",
		ear2="Azimuth Earring +1",
        ring1={name="Stikini Ring +1", bag="wardrobe4"},
        ring2="Kishar Ring",
        waist="Luminary Sash",
		back="Null Shawl",        -- M.Acc+50 beats Altruistic Cape's small skill bonus for landing enfeebles
    })
	
    -- Enhancing
    sets.midcast.enhancing = set_combine(sets.midcast.casting,{
        ring1={name="Stikini Ring +1", bag="wardrobe4"},
        ring2={name="Stikini Ring +1", bag="wardrobe5"},
    })
	
    -- Stoneskin
    sets.midcast.stoneskin = set_combine(sets.midcast.enhancing,{

    })
    sets.midcast.refresh = set_combine(sets.midcast.enhancing,{
    })
    sets.midcast.aquaveil = sets.midcast.refresh
	
	sets.midcast["Drain"] = set_combine(sets.midcast.IntEnfeebling, {
		main="Rubicundity",
		sub="Ammurapi Shield",
		range="Dunna",
        head="Bagua Galero +3", -- Drain/Aspir potency +35
        body="Geomancy Tunic +4", -- Dark Magic skill +22
        hands="Jhakri Cuffs +2",
        legs="Azimuth Tights +3", -- Dark Magic skill +30, M.Acc+63: Drain/Aspir potency scales with dark skill (Geomancy Pants have none)
        feet="Jhakri Pigaches +2",
        neck="Erra Pendant",
        ear1="Hirudinea Earring",
		ear2="Azimuth Earring +1",
        ring1="Metamor. Ring +1",
        ring2={name="Stikini Ring +1", bag="wardrobe5"},
        waist="Austerity Belt +1",
		back="Nantosuelta's Cape",
	})

	sets.midcast["Aspir"] = sets.midcast["Drain"]
     
    sets.midcast.cure = {} -- Leave This Empty
    -- Cure Potency
    sets.midcast.cure.normal = set_combine(sets.midcast.casting,{

    })
    sets.midcast.cure.weather = set_combine(sets.midcast.cure.normal,{

    })    
    sets.midcast.regen = set_combine(sets.midcast.enhancing,{

    }) 
   
    ------------
    -- Aftercast
    ------------
      
    -- I don't use aftercast sets, as we handle what to equip later depending on conditions using a function, eg, do we have a Luopan pan out?
  
end
