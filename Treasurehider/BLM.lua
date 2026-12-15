
--[[
        Custom commands:
    
        Toggle Function: 
        gs c toggle melee               Toggle Melee mode on / off and locking of weapons
        gs c toggle mb                  Toggles Magic Burst Mode on / off.
        gs c toggle runspeed            Toggles locking on / off Herald's Gaiters
        gs c toggle idlemode            Toggles between Idle and DT idle mode. Activating Sublimation JA will auto replace refresh set for sublimation set. DT set will superceed both.        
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
        gs c nuke t6                    Cast tier 6 nuke of saved element
        gs c nuke ga1                   Cast tier 1 -ga nuke of saved element 
        gs c nuke ga2                   Cast tier 2 -ga nuke of saved element 
        gs c nuke ga3                   Cast tier 3 -ga nuke of saved element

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

-- Optional 
include('Treasurehider-Globals.lua') -- I list all my Augmented gears in a sidecar file since it's shared across many jobs. 

-- Define your modes: 
-- You can add or remove modes in the table below, they will get picked up in the cycle automatically. 
-- to define sets for idle if you add more modes, name them: sets.me.idle.mymode and add 'mymode' in the group.
-- Same idea for nuke modes. 
idleModes = M('normal')   -- one idle set with DT capped inside it (no separate DT mode)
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
    windower.send_command('bind !f9 gs c toggle runspeed') 			-- Alt-F9 toggles locking on / off Herald's Gaiters
	windower.send_command('bind f10 gs c toggle mb')				-- F10 toggles Magic Burst Mode on / off.
    windower.send_command('bind !f10 gs c toggle nukemode')         -- Alt-F10 to change Nuking Mode
    windower.send_command('bind ^F10 gs c toggle matchsc')          -- CTRL-F10 to change Match SC Mode
    windower.send_command('bind !` input /ma Stun <t>')				-- Alt-` Quick Stun Shortcut.
    windower.send_command('bind f12 gs c toggle melee')				-- F12 Toggle Melee mode on / off and locking of weapons
	windower.send_command('bind f9 gs c toggle idlemode')			-- F9 Toggles between MasterRefresh or MasterDT when no luopan is out
    windower.send_command('bind !end gs c hud lite')				-- Alt-End to toggle light hud version   

--[[
    This gets passed in when the Keybinds is turned on.
    Each one matches to a given variable within the text object
    IF you changed the Default Keybind above, Edit the ones below so it can be reflected in the hud using "//gs c hud keybinds" command
]]
keybinds_on = {}
keybinds_on['key_bind_idle'] = '(F9)'
keybinds_on['key_bind_casting'] = '(ALT-F10)'
keybinds_on['key_bind_mburst'] = '(F10)'
keybinds_on['key_bind_matchsc'] = '(CTRL-F10)'

keybinds_on['key_bind_element_cycle'] = '(INS + DEL)'
keybinds_on['key_bind_lock_weapon'] = '(F12)'
keybinds_on['key_bind_movespeed_lock'] = '(ALT-F9)'


-- Remember to unbind your keybinds on job change.
function user_unload()
    send_command('unbind insert')
    send_command('unbind delete')
    send_command('unbind home')
    send_command('unbind end')
    send_command('unbind !`')
    send_command('unbind f10')
    send_command('unbind f12')
    send_command('unbind f9')
    send_command('unbind !f9')
    send_command('unbind !end')
end

--------------------------------------------------------------------------------------------------------------
include('BLM_Lib.lua')          -- leave this as is
refreshType = idleModes[1]      -- leave this as is
--------------------------------------------------------------------------------------------------------------

-- Optional. Swap to your geo macro sheet / book
set_macros(1,14) -- Sheet, Book   
windower.send_command('wait 6;input /lockstyleset 182')

-- Setup your Gear Sets below:
function get_sets()

    -- My formatting is very easy to follow. All sets that pertain to my character doing things are under 'me'.
    -- All sets that are equipped to faciliate my.pan's behaviour or abilities are under .pan', eg, Perpetuation, Blood Pacts, etc

    -- JSE
    AF = {}         -- leave this empty
    RELIC = {}      -- leave this empty
    EMPY = {}       -- leave this empty


    --Spaekona's
    AF.Head		=	"Spae. Petasos +3"
    AF.Body		=	"Spaekona's Coat +3"
    AF.Hands	=	"Spae. Gloves +3"
    AF.Legs		=	"Spae. Tonban +3"
    AF.Feet		=	"Spae. Sabots +2"

    --Archmage's
    RELIC.Head		=	"Arch. Petasos +3"
    RELIC.Body		=	"Arch. Coat +3"
    RELIC.Hands 	=	"Arch. Gloves +3"
    RELIC.Legs		=	"Arch. Tonban +3"
    RELIC.Feet		=	"Arch. Sabots +3"

    --Wicce's
    -- Wicce +3 (being reforged). Each line falls back to the piece you already use until you flip it to true.
    -- A missing item makes GearSwap print "Failed to equip" and leave whatever was on, so keep a piece false until it's done.
    wicce3 = {head=true, body=true, hands=true, legs=true, feet=true}
    EMPY.Head		=	"Wicce Petasos +3"
    EMPY.Body		=	"Wicce Coat +3"
    EMPY.Hands		=	"Wicce Gloves +3"
    EMPY.Legs		=	"Wicce Chausses +3"
    EMPY.Feet		=	"Wicce Sabots +3"
    -- W('head', "Arch. Petasos +3") -> Wicce head +3 if wicce3.head is true, otherwise the fallback
    function W(slot, fallback)
        if wicce3[slot] then return EMPY[slot:sub(1,1):upper()..slot:sub(2)] end
        return fallback
    end

    -- Capes:
    -- Toutatis's and such
    -- No Taranus's Cape owned yet (top upgrade). You have two Bane Capes, so name the augments or GearSwap grabs either one.
    BLMCape = {}
	BLMCape.NUKE		=	{ name="Bane Cape", augments={'Elem. magic skill +8','"Mag.Atk.Bns."+4',}}
	BLMCape.FC			=	{ name="Bane Cape", augments={'Elem. magic skill +6','Dark magic skill +9','"Mag.Atk.Bns."+2','"Fast Cast"+5',}}

    sets.me = {}        		-- leave this empty
    sets.buff = {} 				-- leave this empty
    sets.me.idle = {}			-- leave this empty

    -- Your idle set
    -- PDT-65 / MDT-55 with Wicce head (61/51 with Nyame Helm); both capped at 50. Refresh: Shamash 3, Volte Gloves 1, Volte Gaiters 1, Stikini 1, Contemplator 1-2.
    -- Old normal set was only PDT-36 / MDT-26; the DT mode is folded in here (Defending Ring is in the Mog Locker).
    sets.me.idle.normal = {
        main="Contemplator +1",			-- Refresh+1~2 (Unity)
        sub="Mensch Strap +1",			--5/0
        ammo="Staunch Tathlum +1",		--3/3
        head=W('head', "Nyame Helm"),	--11/11 Wicce +3 (Nyame Helm 7/7 until then)
        body="Shamash Robe",			--10/0, Refresh+3
        hands="Volte Gloves",			-- Refresh+1
        legs="Nyame Flanchard",			--8/8 (replaces Volte Brais Refresh+1; needed for MDT)
        feet="Volte Gaiters",			-- Refresh+1 (Herald's Gaiters is not in your inventory; Crier's Gaiters on the run speed toggle)
        neck="Loricate Torque +1",		--6/6
        ear1="Odnowa Earring +1",		--3/5
        ear2="Etiolation Earring",		--0/3
        ring1="Murky Ring",				--10/10
        ring2={name="Stikini Ring +1", bag="wardrobe5"},	-- Refresh+1
        back="Moonlight Cape",			--6/6
        waist="Platinum Moogle Belt"	--3/3
    }

	sets.me.idle.sublimation = set_combine(sets.me.idle.normal,{

    })

	-- Movement speed
	sets.me.movespeed = {feet="Crier's Gaiters"}	-- Movement speed +12% (same as Herald's, which you no longer have)

    -- Your MP Recovered Whilst Resting Set
    sets.me.resting = { 
		main="Contemplator +1",
    }
	
	sets.me.latent_refresh = {waist="Fucho-no-obi"}
	

    -- Combat Related Sets
      
    -- Melee
    -- Anything you equip here will overwrite the perpetuation/refresh in that slot.
	-- they end in [idleMode] so it will derive from either the normal or the dt set depending in which mode you are then add the pieces filled in below.
    sets.me.melee = {
		main="Maxentius",
		sub="Genmei shield",
		ammo="Staunch Tathlum +1",
        head="Blistering sallet +1",
        body="Volte Jupon",
        hands="Volte Bracers",
		legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck="Combatant's Torque",
        ear1="Cessance Earring",
        ear2="Telos Earring",
        ring1={name="Chirich Ring +1", bag="wardrobe3"},
        ring2={name="Chirich Ring +1", bag="wardrobe5"},
        waist="Grunfeld Rope"
    }
    
    -- Weapon Skill sets
	-- Myrkr only works with Hvergelmir in hand, and it restores MP based on max MP and TP, so stack MP.
	-- (Old set had Bagua pieces, which are GEO-only, and Niobid Strap / Karieyh Ring, which aren't in your inventory.)
	sets.me["Myrkr"] = {
        ammo="Ghastly Tathlum +1",		-- MP+35
        head="Amalric Coif +1",			-- MP+141
        body="Amalric Doublet +1",		-- MP+153
        hands="Spae. Gloves +3",		-- MP+106
        legs="Spae. Tonban +3",			-- MP+158
        feet="Nyame Sollerets",			-- MP+44
        neck="Sanctity Necklace",
        ear1="Moonshade Earring",		-- TP Bonus+250
        ear2="Etiolation Earring",		-- MP+50
        ring1="Lebeche Ring",			-- MP+40
        ring2="Metamor. Ring +1",
		back=BLMCape.NUKE,				-- Bane Cape MP+90
        waist="Luminary Sash",			-- MP+45
    }

    sets.me["Gate of Tartarus"] = {
        main="Claustrum",
        sub="Enki Strap",
        ammo="Ghastly tathlum +1",
        head="Ea Hat +1",
        neck="Src. Stole +2",
        body="Jhakri Robe +2",
        hands="Jhakri Cuffs +2",
        legs="Volte Brais",
        feet="Volte Gaiters",
        ear1="Regal Earring",
        ear2="Barkarole Earring",
        ring1="Freke Ring",
        ring2="Metamorph Ring +1",
        back="Moonlight Cape",
        waist="Yamabuki-no-obi"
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
      
    -- Generic Casting Set that all others take off of. Here you should add all your fast cast  
    -- Fast Cast 55 from gear (+15 on /RDM = 70; cap is 80). Old set was about 25.
    sets.precast.casting = {
        ammo="Sapience Orb",			--2
        head="Amalric Coif +1",			--11
        body="Volte Doublet",			--10
        hands="Volte Gloves",			--6
        legs="Volte Brais",				--8
        feet="Volte Gaiters",			--6
        neck="Loricate Torque +1",		-- no FC neck owned; DT-6 while casting
        ear1="Odnowa Earring +1",		-- DT (keep in ear1 like idle: an earring can't jump slots mid-swap)
        ear2="Etiolation Earring",		--1
        ring1="Kishar Ring",			--4
		ring2="Prolix Ring",			--2
		back=BLMCape.FC,				--5
		waist="Platinum Moogle Belt",	-- DT-3
    }
    -- Used by the lib when /SCH with Dark Arts / Addendum: Black
    sets.precast.grimoire = sets.precast.casting

    -- Enhancing Magic, eg. Siegal Sash, etc
    sets.precast.enhancing = set_combine(sets.precast.casting,{

    })

    -- Enfeebling Magic
    sets.precast.enfeebling = set_combine(sets.precast.casting,{
		neck="Sorcerer's Stole +2"
    })

    -- Elemental Magic
    -- Elemental magic casting time - stacks with FC
    sets.precast.elemental = set_combine(sets.precast.casting,{
		ear2="Barkaro. Earring",		-- Elemental casting time -3%
		head=W('head', "Amalric Coif +1"),	-- Wicce +3: elemental casting time -18% and DT-11 (Coif gives FC+11)
    })
  
    -- Stoneskin casting time -, works off of enhancing -
    sets.precast.stoneskin = set_combine(sets.precast.enhancing,{

    })
      
    -- Curing Precast, Cure Spell Casting time -
    sets.precast.cure = set_combine(sets.precast.casting,{
		main="Gada",
		sub="Sors Shield",
		ammo="Esper Stone +1",
        head="Amalric Coif +1",
        body="Jhakri Robe +2",
        hands="Jhakri Cuffs +2",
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
    sets.precast["Manafont"] = {
    	body = "Archmage's Coat +3",
    }

    ----------
    -- Midcast
    ----------
            
    -- Whatever you want to equip mid-cast as a catch all for all spells, and we'll overwrite later for individual spells
    sets.midcast.casting = {

    }

    -- Just go make it, inventory will thank you and making rules for each is meh.
    sets.midcast.Obi = {
    	waist="Hachirin-no-Obi",
    }
	
	-- Nuking
    -- Free nuke. Based on the BG Wiki Community BLM Guide free-nuke set, using what you own.
    sets.midcast.nuking.normal = set_combine(sets.midcast.casting,{
		main="Daybreak",				-- M.Dmg+241 MAB+40 M.Acc+40 (beats Septoptic +1: M.Dmg+124 MAB+16)
		sub="Ammurapi Shield",			-- MAB+38 M.Acc+38 INT+13
		ammo="Ghastly Tathlum +1",		-- Magic Damage+11
        head=W('head', "Archmage's Petasos +3"),	-- Wicce +3: MAB+51 M.Dmg+31 M.Acc+61 skill+35 DT-11
        body="Spaekona's Coat +3",		-- M.Dmg+48 M.Acc+55 and returns 2% of damage as MP (guide's free-nuke body)
        hands=W('hands', "Archmage's Gloves +3"),	-- Wicce +3: MAB+57 M.Dmg+32 M.Acc+62, magic crit +13%/+13%, DT-13
        legs=W('legs', "Archmage's Tonban +3"),		-- Wicce +3: INT+53 MAB+58 M.Dmg+33 M.Acc+63
        feet=W('feet', "Archmage's Sabots +3"),		-- Wicce +3: MAB+50 M.Dmg+30 M.Acc+60 DT-11
        neck="Src. Stole +2",			-- M.Acc+30 MAB+7 INT+15 (Incanter's Torque was only skill+10)
        ear1="Regal Earring",			-- INT+10 MAB+7 (Barkarole is INT+3 MAB+8)
        ear2="Wicce Earring +2",
        ring1="Freke Ring",
        ring2="Metamor. Ring +1",		-- INT; Locus Ring only helps bursts
        waist="Orpheus's Sash",			-- up to +15% at close range; Hachirin still swaps in on matching weather/day
		back=BLMCape.NUKE,
    })
	-- Magic Burst (BG Wiki guide BiS is Ea Hat +1, Wicce Coat +3, Agwu's Gages, Wicce Chausses +3, Agwu's Pigaches).
	-- MB Damage I caps at 40%. With Wicce: Stole 10 + Ea Hat 7 + Wicce legs 15 + Jhakri feet 7 = 39.
	-- MB Damage II (no cap): Ea Hat 7 + Wicce Coat 5 + Spae. Gloves 8 = 20, plus far more MAB/M.Dmg than the Ea body/legs.
	-- Before the Wicce pieces are done, the fallbacks (Ea Houppe/Ea Slops) give MBD I 41 / MBD II 32.
	sets.midcast.MB.normal = set_combine(sets.midcast.nuking.normal, {
		head="Ea Hat +1",
		body=W('body', "Ea Houppe. +1"),	-- Wicce +3: MAB+59 M.Dmg+34 MBD II+5 INT+50
		hands="Spae. Gloves +3",		-- MBD II+8 (Arch. Gloves' MBD+20 would be wasted over the cap)
		legs=W('legs', "Ea Slops +1"),		-- Wicce +3: MBD+15
		feet="Jhakri Pigaches +2",		-- MBD+7 to reach the cap
	})
    sets.midcast.nuking.acc = set_combine(sets.midcast.nuking.normal,{
		ammo="Pemphredo Tathlum",
        head="Spaekona's Petasos +3",
        hands="Spaekona's Gloves +3",
        legs="Spaekona's Tonban +3",
        feet="Spaekona's Sabots +2",	-- Spaekona set bonus adds M.Acc
        back="Null Shawl",				-- M.Acc+50
        waist="Null Belt",				-- M.Acc+30
    })
    sets.midcast.MB.acc = set_combine(sets.midcast.MB.normal, {
		ammo="Pemphredo Tathlum",
        back="Null Shawl",
        waist="Null Belt",
    })

	-- Enfeebling
	sets.midcast.IntEnfeebling = set_combine(sets.midcast.casting,{
		main="Gada",
		sub="Ammurapi Shield",
		ammo="Pemphredo Tathlum",
        head="Spaekona's Petasos +3",
        body="Spaekona's Coat +3",
        hands="Spaekona's Gloves +3",
        legs=W('legs', "Spaekona's Tonban +3"),		-- Wicce +3: M.Acc+63 and magic effect duration +50 (guide's enfeebling legs)
        feet=W('feet', "Spaekona's Sabots +2"),		-- Wicce +3: M.Acc+60 (guide's enfeebling feet)
        neck="Src. Stole +2",			-- M.Acc+30 (was Incanter's, skill+10)
        ear1="Regal Earring",
        ear2="Wicce Earring +2",		-- M.Acc+19 INT/MND+13 (was Barkarole)
        ring1="Kishar Ring",			-- duration+10%, M.Acc+5
        ring2={name="Stikini Ring +1", bag="wardrobe5"},
        waist="Null Belt",				-- M.Acc+30 (was Luminary Sash, M.Acc+10)
		back="Null Shawl",        -- M.Acc+50 beats Altruistic Cape's small skill bonus for landing enfeebles
    })
	-- White enfeebles on /RDM or /WHM (Slow, Paralyze, Silence). The lib calls this set; it was missing.
	sets.midcast.MndEnfeebling = sets.midcast.IntEnfeebling

	-- Dispelga needs Daybreak in the main hand during the cast
	sets.midcast["Dispelga"] = set_combine(sets.midcast.IntEnfeebling, {main="Daybreak", sub="Ammurapi Shield"})
	sets.precast["Dispelga"] = {main="Daybreak", sub="Ammurapi Shield"}
	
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
		ammo="Pemphredo Tathlum",
        head="Archmage's Petasos +3",
        body="Spaekona's Coat +3",
        hands="Archmage's Gloves +3",
        legs="Spaekona's Tonban +3",
        feet="Archmage's Sabots +3",
        neck="Erra Pendant",
        ear1="Hirudinea Earring",
        ear2="Wicce Earring +2",
        ring1="Archon Ring",
        ring2="Evanescence Ring",
        waist="Fucho-no-Obi",			-- Drain/Aspir potency+8 (Austerity Belt +1 is +5)
		back=BLMCape.FC,				-- the Bane Cape with Dark magic skill+9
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
  
end
