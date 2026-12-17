-- Original: Motenten / Modified: Arislan
-- Haste/DW Detection Requires Gearinfo Addon

-------------------------------------------------------------------------------------------------------------------
--  Keybinds
-------------------------------------------------------------------------------------------------------------------

--  Modes:      [ F9 ]              Cycle Offense Modes
--              [ CTRL+F9 ]         Cycle Hybrid Modes
--              [ WIN+F9 ]          Cycle Weapon Skill Modes
--              [ F10 ]             Emergency -PDT Mode
--              [ ALT+F10 ]         Toggle Kiting Mode
--              [ F11 ]             Emergency -MDT Mode
--              [ F12 ]             Update Current Gear / Report Current Status
--              [ CTRL+F12 ]        Cycle Idle Modes
--              [ ALT+F12 ]         Cancel Emergency -PDT/-MDT Mode
--              [ WIN+F ]           Toggle Closed Position (Facing) Mode
--              [ WIN+C ]           Toggle Capacity Points Mode
--
--  Abilities:  [ CTRL+- ]          Primary step element cycle forward.
--              [ CTRL+= ]          Primary step element cycle backward.
--              [ ALT+- ]           Secondary step element cycle forward.
--              [ ALT+= ]           Secondary step element cycle backward.
--              [ CTRL+[ ]          Toggle step target type.
--              [ CTRL+] ]          Toggle use secondary step.
--              [ Numpad0 ]         Perform Current Step
--
--              [ CTRL+` ]          Saber Dance
--              [ ALT+` ]           Chocobo Jig II
--              [ ALT+[ ]           Contradance
--              [ CTRL+Numlock ]    Reverse Flourish
--              [ CTRL+Numpad/ ]    Berserk/Meditate
--              [ CTRL+Numpad* ]    Warcry/Sekkanoki
--              [ CTRL+Numpad- ]    Aggressor/Third Eye
--              [ CTRL+Numpad+ ]    Climactic Flourish
--              [ CTRL+NumpadEnter ]Building Flourish
--              [ CTRL+Numpad0 ]    Sneak Attack
--              [ CTRL+Numpad. ]    Trick Attack
--
--  Spells:     [ WIN+, ]           Utsusemi: Ichi
--              [ WIN+. ]           Utsusemi: Ni
--
--  WS:         [ CTRL+Numpad7 ]    Exenterator
--              [ CTRL+Numpad4 ]    Evisceration
--              [ CTRL+Numpad5 ]    Rudra's Storm
--              [ CTRL+Numpad6 ]    Pyrrhic Kleos
--              [ CTRL+Numpad8 ]    Ruthless Stroke
--              [ CTRL+Numpad1 ]    Aeolian Edge
--
--
--              (Global-Binds.lua contains additional non-job-related keybinds)


-------------------------------------------------------------------------------------------------------------------
--  Custom Commands (preface with /console to use these in macros)
-------------------------------------------------------------------------------------------------------------------

--  gs c step                       Uses the currently configured step on the target, with either <t> or
--                                  <stnpc> depending on setting.
--  gs c step t                     Uses the currently configured step on the target, but forces use of <t>.
--
--  gs c cycle mainstep             Cycles through the available steps to use as the primary step when using
--                                  one of the above commands.
--  gs c cycle altstep              Cycles through the available steps to use for alternating with the
--                                  configured main step.
--  gs c toggle usealtstep          Toggles whether or not to use an alternate step.
--  gs c toggle selectsteptarget    Toggles whether or not to use <stnpc> (as opposed to <t>) when using a step.


-------------------------------------------------------------------------------------------------------------------
-- Setup functions for this job.  Generally should not be modified.
-------------------------------------------------------------------------------------------------------------------

-- Initialization function for this job file.
function get_sets()
    mote_include_version = 2

    -- Load and initialize the include file.
    include('Mote-Include.lua')

	-- Add Treasure Hunter Tagging
	include('Mote-TreasureHunter')
	state.TreasureMode:set('Tag')
end


-- Setup vars that are user-independent.  state.Buff vars initialized here will automatically be tracked.
function job_setup()
	-- load addons
	--send_command('lua l DNC-hud')

    state.Buff['Climactic Flourish'] = buffactive['climactic flourish'] or false
    state.Buff['Sneak Attack'] = buffactive['sneak attack'] or false

    state.MainStep = M{['description']='Main Step', 'Box Step', 'Quickstep', 'Feather Step', 'Stutter Step'}
    state.AltStep = M{['description']='Alt Step', 'Quickstep', 'Feather Step', 'Stutter Step', 'Box Step'}
    state.UseAltStep = M(false, 'Use Alt Step')
    state.SelectStepTarget = M(false, 'Select Step Target')
    state.IgnoreTargetting = M(true, 'Ignore Targetting')

    state.ClosedPosition = M(false, 'Closed Position')

    state.CurrentStep = M{['description']='Current Step', 'Main', 'Alt'}
--  state.SkillchainPending = M(false, 'Skillchain Pending')

    state.CP = M(false, "Capacity Points Mode")

    no_swap_gear = S{"Warp Ring", "Dim. Ring (Dem)", "Dim. Ring (Holla)", "Dim. Ring (Mea)", "Maat's Cap",
              "Guide Beret", "Trizek Ring", "Echad Ring", "Facility Ring", "Capacity Ring",
              "Airmid's Gorget"}

    lockstyleset = 187
end

-------------------------------------------------------------------------------------------------------------------
-- User setup functions for this job.  Recommend that these be overridden in a sidecar file.
-------------------------------------------------------------------------------------------------------------------

-- Setup vars that are user-dependent.  Can override this function in a sidecar file.
function user_setup()
    state.OffenseMode:options('Normal', 'LowAcc', 'MidAcc', 'HighAcc', 'STP')
    state.HybridMode:options('Normal', 'DT')
    state.WeaponskillMode:options('Normal', 'PDL', 'Acc') -- PDL = high-buff party (BRD+COR, Sortie). Cycle with WIN+F9
    state.IdleMode:options('Normal', 'DT')

    -- Additional local binds
    -- include('Global-Binds.lua') -- OK to remove this line
    -- include('Global-GEO-Binds.lua') -- OK to remove this line

    send_command('bind ^- gs c cycleback mainstep')
    send_command('bind ^= gs c cycle mainstep')
    send_command('bind !- gs c cycleback altstep')
    send_command('bind != gs c cycle altstep')
    send_command('bind ^] gs c toggle usealtstep')
    send_command('bind ![ input /ja "Contradance" <me>')
    send_command('bind ^` input /ja "Saber Dance" <me>')
    send_command('bind !` input /ja "Fan Dance" <me>')
    send_command('bind @` input /ja "Chocobo Jig II" <me>')
    send_command('bind @f gs c toggle ClosedPosition')
    send_command('bind ^numlock input /ja "Reverse Flourish" <me>')

    send_command('bind @c gs c toggle CP')

    if player.sub_job == 'WAR' then
        send_command('bind ^numpad/ input /ja "Berserk" <me>')
        send_command('bind ^numpad* input /ja "Warcry" <me>')
        send_command('bind ^numpad- input /ja "Aggressor" <me>')
    elseif player.sub_job == 'SAM' then
        send_command('bind ^numpad/ input /ja "Meditate" <me>')
        send_command('bind ^numpad* input /ja "Sekkanoki" <me>')
        send_command('bind ^numpad- input /ja "Third Eye" <me>')
    elseif player.sub_job == 'THF' then
        send_command('bind ^numpad0 input /ja "Sneak Attack" <me>')
        send_command('bind ^numpad. input /ja "Trick Attack" <me>')
    end

    send_command('bind ^numpad+ input /ja "Climactic Flourish" <me>')
    send_command('bind ^numpadenter input /ja "Building Flourish" <me>')

    send_command('bind ^numpad7 input /ws "Exenterator" <t>')
    send_command('bind ^numpad4 input /ws "Evisceration" <t>')
    send_command('bind ^numpad5 input /ws "Rudra\'s Storm" <t>')
    send_command('bind ^numpad6 input /ws "Pyrrhic Kleos" <t>')
    send_command('bind ^numpad8 input /ws "Ruthless Stroke" <t>')
    send_command('bind ^numpad1 input /ws "Aeolian Edge" <t>')

    send_command('bind %numpad0 gs c step t')

    select_default_macro_book()
    set_lockstyle()

    state.Auto_Kite = M(false, 'Auto_Kite')
    Haste = 0
    DW_needed = 0
    DW = false
    moving = false
    update_combat_form()
    determine_haste_group()
end


-- Called when this job file is unloaded (eg: job change)
function user_unload()
    send_command('unbind ^-')
    send_command('unbind ^=')
    send_command('unbind !-')
    send_command('unbind !=')
    send_command('unbind ^]')
    send_command('unbind ^[')
    send_command('unbind ^]')
    send_command('unbind ![')
    send_command('unbind ^`')
    send_command('unbind !`')
    send_command('unbind @`')
    send_command('unbind ^,')
    send_command('unbind @f')
    send_command('unbind @c')
    send_command('unbind ^numlock')
    send_command('unbind ^numpad/')
    send_command('unbind ^numpad*')
    send_command('unbind ^numpad-')
    send_command('unbind ^numpad+')
    send_command('unbind ^numpadenter')
    send_command('unbind ^numpad7')
    send_command('unbind ^numpad4')
    send_command('unbind ^numpad5')
    send_command('unbind ^numpad6')
    send_command('unbind ^numpad8')
    send_command('unbind ^numpad1')
    send_command('unbind numpad0')
    send_command('unbind ^numpad0')
    send_command('unbind ^numpad.')

    send_command('unbind #`')
    send_command('unbind #1')
    send_command('unbind #2')
    send_command('unbind #3')
    send_command('unbind #4')
    send_command('unbind #5')
    send_command('unbind #6')
    send_command('unbind #7')
    send_command('unbind #8')
    send_command('unbind #9')
    send_command('unbind #0')
end


-- Define sets and vars used by this job file.
function init_gear_sets()

    -- Optional 
    include('Treasurehider-Globals.lua') -- I list all my Augmented gears in a sidecar file since it's shared across many jobs. 
    include('Treasurehider-Doom.lua')   -- Doom: auto-lock Nicander's Necklace + Gishdubar Sash until it's gone

    -- JSE
    AF = {}         -- leave this empty
    RELIC = {}      -- leave this empty
    EMPY = {}       -- leave this empty

	-- Fill this with your own JSE. 
    --Maxixi
    AF.Head		=	"Maxixi Tiara +2"
    AF.Body		=	"Maxixi Casaque +4"
    AF.Hands	=	"Maxixi Bangles +4"
    AF.Legs		=	"Maxixi Tights +2"
    AF.Feet		=	"Maxixi Toe Shoes +2"

    --Horos
    RELIC.Head		=	"Horos Tiara +3"
    RELIC.Body		=	"Horos Casaque +3"
    RELIC.Hands 	=	"Horos Bangles +3"
    RELIC.Legs		=	"Horos Tights +4"
    RELIC.Feet		=	"Horos T. Shoes +3"

    --Maculele
    EMPY.Head		=	"Maculele Tiara +3"
    EMPY.Body		=	"Maculele Casaque +1"
    EMPY.Hands		=	"Maculele Bangles +3"
    EMPY.Legs		=	"Maculele Tights +3"
    EMPY.Feet		=	"Maculele Toe Shoes +3"
	
	EMPY.Ear2		=	"Macu. Earring +1"

    -- Capes:
    -- Senuna's And such, add your own.
	DNCCape = {}
	-- TP cape: the owned Double Attack one. The old Store TP spec matched no cape you own, so GearSwap never equipped it.
	DNCCape.TP = {name="Senuna's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','"Dbl.Atk."+10','Phys. dmg. taken-10%',}}
	DNCCape.WTZ = {name="Senuna's Mantle", augments={'CHR+20','Eva.+20 /Mag. Eva.+20','CHR+10','Enmity +10',}} --*
	DNCCape.WS1 = {name="Senuna's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','Weapon skill damage +10%',}} --*
	DNCCape.WS2 = {name="Senuna's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','"Dbl.Atk."+10',}} --NOT OWNED (unused)
	DNCCape.WS3 = {name="Senuna's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','Crit.hit rate+10',}} --NOT OWNED (unused)


	--TH on first hit
	sets.TreasureHunter = {
		ammo="Perfect lucky egg",
		head="Volte Cap",
		body="Volte Jupon",
		hands="Volte Bracers",
		legs="Volte Hose",
		feet="Volte Boots",
		waist="Chaac Belt",
	}

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Precast Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Enmity set
    sets.Enmity = {
        ammo="Sapience Orb",		--2
        head="Halitus Helm",		--8
        body="Emet Harness +1",		--10
        hands=RELIC.Hands,			--9
        legs="Zoar Subligar +1",    --6 Keeper of Heiligtum U122
        feet="Ahosi Leggings",		--7
        neck="Unmoving Collar +1",	--10
        ear1="Cryptic Earring",		--4
        ear2="Trux Earring",		--5
        ring1="Provocare Ring", 	--5
        ring2="Eihwaz Ring",		--5
        back=DNCCape.WTZ,			--10
        waist="Kasiri Belt",		--3
        }   -- Emnity               ==84

    sets.precast.JA['Provoke'] = sets.Enmity
    sets.precast.JA['No Foot Rise'] = {body=RELIC.Body}
    sets.precast.JA['Trance'] = {head=RELIC.Head}

    -- Waltz potency caps at 50% and Waltz potency *recieved* caps at 30%. CHR should be used after.
    sets.precast.Waltz = {
		ammo="Voluspa Tathlum",     --0/5
        head=RELIC.Head,            --15/26
        neck="Etoile Gorget +2",    --10/25
        body=AF.Body,               --19(8)/33
        hands=RELIC.Hands,          --0/36
        --legs="Dashing Subligar",  --10/11
        legs="Nyame Flanchard",     --0/24 -- don't need dashing since capped waltz - provides highest CHR with DT-8%
        feet=AF.Feet,               --12/35
        back=DNCCape.WTZ,           --0/30
        ring1="Metamorph Ring +1",  --0/16
        ear1="Handler's Earring +1",--0/5
        ear2="Enchanter's Earring +1"--0/5
        } -- Waltz Potency/CHR      ==56(8)/240

    sets.precast.WaltzSelf = set_combine(sets.precast.Waltz, {
        head="Mummu Bonnet +2", --(9)
        ring1="Asklepian Ring", --(3)
        }) -- Waltz effects received gear - body already equipped from Waltz

    sets.precast.Waltz['Healing Waltz'] = {}
    sets.precast.Samba = {head=AF.Head, back=DNCCape.TP}
    sets.precast.Jig = set_combine(sets.precast.Samba, {legs=RELIC.Legs, feet=AF.Feet})

    sets.precast.Step = {
        ammo="Yamarang",
        head=AF.Head,
        body=AF.Body,
        hands=AF.Hands,
        legs=AF.Legs,
        feet=RELIC.Feet,
        neck="Etoile Gorget +2",
        ear1="Mache Earring +1",
        ear2=EMPY.Ear2,
        ring1="Regal Ring",
        ring2={name="Chirich Ring +1", bag="wardrobe5"},
        waist="Olseni Belt",
        back="Null Shawl"   -- Acc+50 (TP cape is Acc+20 plus DEX). Steps only check accuracy
        } -- Step Accuracy > Accuracy

    sets.precast.Step['Feather Step'] = set_combine(sets.precast.Step, {feet=EMPY.Feet})
    sets.precast.Flourish1 = {}
    sets.precast.Flourish1['Animated Flourish'] = sets.Enmity
    sets.precast.Flourish1['Desperate Flourish'] = set_combine(sets.precast.Step, {}) -- Accuracy

    sets.precast.Flourish1['Violent Flourish'] = {
        ammo="Yamarang",
        head=EMPY.Head,
        body=RELIC.Body,
        hands=EMPY.Hands,
        legs=EMPY.Legs,
        feet=EMPY.Feet,
        neck="Etoile Gorget +2",
        ear1="Digni. Earring",
        ear2=EMPY.Ear2,
        ring1="Metamorph Ring +1",
        ring2={name="Stikini Ring +1", bag="wardrobe5"},
        waist="Eschan Stone",
        back="Null Shawl"   -- M.Acc+50 (no cape was set here)
        } -- Magic Accuracy

    sets.precast.Flourish2 = {}
    sets.precast.Flourish2['Reverse Flourish'] = {hands=EMPY.Hands,    back="Toetapper Mantle"}
    sets.precast.Flourish3 = {}
    sets.precast.Flourish3['Striking Flourish'] = {body=EMPY.Body}
    sets.precast.Flourish3['Climactic Flourish'] = {head=EMPY.Head}

    sets.precast.FC = {
        ammo="Sapience Orb",        --2
        head=gear.Herc_MAB_head,    --7
        body=gear.Taeon_FC_body,    --4 -- Should use Adhemar Jacket +1 Path D
        hands="Leyline Gloves",     --8
        --legs=gear.Herc_FC_feet,
        --feet=gear.Herc_FC_feet,
        --neck="Orunmila's Torque", --5 --meebles Umagrhk
        ear1="Etiolation Earring",  --1
        ear2="Enchntr. Earring +1", --2
		ring2="Prolix Ring",
        }

    sets.precast.FC.Utsusemi = set_combine(sets.precast.FC, {
        --ammo="Impatiens",
        --body="Passion Jacket",
        ring1="Lebeche Ring",
        })


    ------------------------------------------------------------------------------------------------
    ------------------------------------- Weapon Skill Sets ----------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.precast.WS = {
        ammo="Coiste Bodhar",
        head=EMPY.Head,
        neck="Etoile Gorget +2",
        ear1="Moonshade Earring",
        ear2=EMPY.Ear2,
        body="Nyame Mail",
        hands=AF.Hands,
        ring1="Ephramad's Ring",    -- PDL+10% (was Regal Ring)
        ring2="Epaminondas's Ring",
        legs="Nyame Flanchard",    -- matches Kaius's current dnc.lua (was Horos Tights +3)
        feet="Nyame Sollerets",
        back=DNCCape.WS1,
        waist="Kentarch Belt +1",
        } -- default set

    sets.precast.WS.Acc = set_combine(sets.precast.WS, {
        })

    -- Ruthless Stroke / Rudra's sets follow BG-Wiki "All Jobs Gear Sets/Dancer" (simulator-tested,
    -- edited 13 Jul 2026), "Mid buff" = Normal, "High buff" = PDL. Not owned: Hoxne Earring and
    -- Alabaster Mantle (WSD+11) -> Macu. Earring +1 and Senuna's WSD cape stand in.
    -- PDL mode = high-buff party (BRD + COR): attack is capped, so Physical Damage Limit beats Attack.

    -- Ruthless Stroke (Mpu Gandring prime WS)
    -- DEX 25% / AGI 25% - 4-hit, fTP 5.375 / 14 / 23 - scales hard with TP, so Centovente offhand + Moonshade matter
    sets.precast.WS['Ruthless Stroke'] = set_combine(sets.precast.WS, {
        ammo="C. Palug Stone",      -- DEX/AGI+10
        waist="Sailfi Belt +1",
        })
    sets.precast.WS['Ruthless Stroke'].PDL = set_combine(sets.precast.WS, {
        ammo="Crepuscular Pebble",  -- PDL+3%
        legs=EMPY.Legs,             -- Maculele Tights +3: PDL+10%
        })
    sets.precast.WS['Ruthless Stroke'].Acc = sets.precast.WS.Acc

    -- Rudra's Storm
    -- DEX 80% - 1-hit 5x WS
    sets.precast.WS['Rudra\'s Storm'] = set_combine(sets.precast.WS, {
        legs=RELIC.Legs,            -- Horos Tights +4 (WSD+12%)
        })
    sets.precast.WS['Rudra\'s Storm'].PDL = set_combine(sets.precast.WS, {
        ammo="Crepuscular Pebble",  -- PDL+3%
        body="Gleti's Cuirass",     -- PDL+9%
        legs=EMPY.Legs,             -- Maculele Tights +3: PDL+10%
        })
    sets.precast.WS['Rudra\'s Storm'].Acc = sets.precast.WS.Acc

    -- Laid over whichever WS set was chosen when Climactic Flourish is up (first hit crits).
    sets.buff.ClimacticWS = {
        head=EMPY.Head,             -- Maculele Tiara +3: crit damage +31% with Climactic
        }

    -- Pyrrhic Kleos
    -- STR 40% / DEX 40% - 4-hit WS
    sets.precast.WS['Pyrrhic Kleos'] = set_combine(sets.precast.WS, {
		body=EMPY.Body,
        hands=EMPY.Hands,
        legs="Gleti's Breeches",
        feet=EMPY.Feet,
        ear1="Sherida Earring",
        ring2="Gere Ring",
        back=DNCCape.WS1, -- Should be WS2 or STR+20, Accuracy+20 Attack+20, STR+10, Dbl.Atk.+10
        waist="Fotia Belt"
        })

    -- Evisceration
    -- DEX 50% - 5-hit WS
    sets.precast.WS['Evisceration'] = set_combine(sets.precast.WS, {
        ammo="Charis Feather",
        head="Blistering Sallet +1",
        neck="Fotia Gorget",
		body="Gleti's Cuirass",
        hands="Gleti's Gauntlets",
        legs="Gleti's Breeches",
		feet=EMPY.Feet,
        ear1="Odr Earring",
        ring2="Gere Ring",          -- Lehko's traded for Ephramad's (ring1 from base set)
        back=DNCCape.WS1, -- WS3 (Crit cape) not owned; was silently skipped
        waist="Fotia Belt"
        })

    -- Exenterator
    -- AGI 73~85% - 4-hit WS
    sets.precast.WS['Exenterator'] = set_combine(sets.precast.WS, {
        ammo="C. Palug Stone",
        neck="Fotia Gorget",
        ear1="Sherida Earring",
		body="Gleti's Cuirass",
        hands="Gleti's Gauntlets",
        legs="Gleti's Breeches",
		feet=EMPY.Feet,
        ring2="Ilabrat Ring",
        waist="Fotia Belt"
        })

    -- Shark Bite
    -- DEX 40% / AGI 40% - 2-hit WS
    sets.precast.WS['Shark Bite'] = {
		body="Gleti's Cuirass",
        }

    -- Aeolian Edge
    -- DEX 40% / INT 40% - AoE elemental hit WS
    sets.precast.WS['Aeolian Edge'] = {
        ammo="Pemphredo Tathlum",
        head="Nyame Helm",
        neck="Baetyl Pendant",
        ear1="Moonshade Earring",
        ear2="Friomisi Earring",
        hands="Nyame Gauntlets",
        ring1="Metamor. Ring +1",
        legs="Nyame Flanchard",
        feet=gear.Herc_MAB_feet,
        back="Argocham. Mantle",
        waist="Orpheus's Sash"
        }

    sets.precast.Skillchain = {
        hands=EMPY.Hands,
        }

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Midcast Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.midcast.FastRecast = sets.precast.FC

    sets.midcast.SpellInterrupt = {
        ammo="Staunch Tathlum +1", --11
        body=gear.Taeon_Phalanx_body, --9
        hands="Rawhide Gloves", --15
        legs=gear.Taeon_Phalanx_legs, --0 --FIX THIS!
        feet=gear.Taeon_Phalanx_feet, --9
        neck="Loricate Torque +1", --5
        ear1="Halasz Earring", --5
        ear2="Magnetic Earring", --8 --TRADE SUPPA with THIS
        ring2="Evanescence Ring", --5
        }

    sets.midcast.Utsusemi = sets.midcast.SpellInterrupt

    ------------------------------------------------------------------------------------------------
    ----------------------------------------- Idle Sets --------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.resting = {}

    sets.idle = {
        ammo="Staunch Tathlum +1",  --3/3
        head="Turms Cap +1",
        body="Gleti's Cuirass",     --9/0
        hands="Gleti's Gauntlets",  --8/8
        legs="Gleti's Breeches",    --8/0
        feet="Gleti's Boots",       --5/0
        neck="Loricate Torque +1",  --6/6
        ear1="Hearty Earring",
        ear2="Alabaster Earring",   --5/5
        ring1={name="Chirich Ring +1", bag="wardrobe3"},
        ring2={name="Chirich Ring +1", bag="wardrobe5"},
        back="Solemnity Cape",      --4/4
        }                           --45/23

    sets.idle.DT = set_combine(sets.idle, {
        head="Nyame helm",      --7/7
        body="Nyame Mail",      --9/9
        hands="Nyame Gauntlets",--7/7
        legs="Nyame Flanchard", --8/8
        feet="Nyame Sollerets", --7/7
        neck="Warder's Charm +1",
        ear2="Sanare Earring",
        ring1="Purity Ring",    --0/4
        ring2="Murky Ring",     --10/10
        back="Moonlight Cape",  --6/6
        })                      --54/57

    sets.idle.Town = set_combine(sets.idle, {
        ammo="Per. Lucky Egg",
		head="Turms Cap +1",
		body="Tidal Talisman",
		hands="Turms Mittens +1",
		legs=RELIC.Legs,
        feet="Skadi's jambeaux +1",
        neck="Bathy Choker +1",
        ear1="Sherida Earring",
        ear2="Reraise Earring",
        back=DNCCape.TP,
        waist="Plat. Mog. Belt",
		back="Nexus Cape"
        })

    sets.idle.Weak = sets.idle.DT

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Defense Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.defense.PDT = sets.idle.DT
    sets.defense.MDT = sets.idle.DT

    sets.Kiting = {feet="Skadi's jambeaux +1"}

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Engaged Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Variations for TP weapon and (optional) offense/defense modes.  Code will fall back on previous
    -- sets if more refined versions aren't defined.
    -- If you create a set with both offense and defense modes, the offense mode should be first.
    -- EG: sets.engaged.Dagger.Accuracy.Evasion

    sets.engaged = {
        ammo="Coiste Bodhar",
        head=EMPY.Head,
        neck="Etoile Gorget +2",
        ear1="Sherida Earring",
        ear2="Telos Earring",
        body="Duty Cyclas",         -- DA+7 DT-7 (was Gleti's Cuirass PDT-9; Gleti's stays in WS sets)
        hands="Gleti's Gauntlets",  -- PDT-7  (was Adhemar Wrist. +1)
        ring1="Gere Ring",
        ring2="Moonlight Ring",     -- DT-5   (was Epona's)
        back=DNCCape.TP,            -- PDT-10
        waist="Windbuffet Belt +1", -- BG-Wiki TP sets (was Kentarch Belt +1)
        legs="Gleti's Breeches",    -- PDT-8
        feet=EMPY.Feet,             -- DT-10
        }   -- ~47% physical / 22% magic damage taken with no toggle

    sets.engaged.LowAcc = set_combine(sets.engaged, {
        })

    sets.engaged.MidAcc = set_combine(sets.engaged.LowAcc, {
        })

    sets.engaged.HighAcc = set_combine(sets.engaged.MidAcc, {
        ammo="C. Palug Stone",
        })

    sets.engaged.STP = set_combine(sets.engaged, {
        })

    -- * DNC Native DW Trait: 30% DW
    -- * DNC Job Points DW Gift: 5% DW

    -- No Magic Haste (74% DW to cap)
    sets.engaged.DW = set_combine(sets.engaged, {
        --ammo="Aurgelmir Orb +1",
        --head=gear.Adhemar_B_head,
        --body=EMPY.Body, --11
        --hands=gear.Adhemar_A_hands,
		-- I DONT HAVE THESE: hands=gear.Adhemar_B_hands,
        --legs="Samnuha Tights",
        --feet=gear.Taeon_DW_feet, --9
        --neck="Charis Necklace", --5 --abyssea Konstat Khalamari
        --ear1="Eabani Earring", --4
        --ear2="Suppanomimi", --5 -- unatainable sky mission
        --ring1="Gere Ring",
        --ring2="Epona's Ring",
        --back=DNCCape.TP,
        --waist="Reiki Yotai", --7
        }) -- 41%

    sets.engaged.DW.LowAcc = set_combine(sets.engaged.DW, {
        })

    sets.engaged.DW.MidAcc = set_combine(sets.engaged.DW.LowAcc, {
        })

    sets.engaged.DW.HighAcc = set_combine(sets.engaged.DW.MidAcc, {
        })

    sets.engaged.DW.STP = set_combine(sets.engaged.DW, {
        })

    -- 15% Magic Haste (67% DW to cap)
    sets.engaged.DW.LowHaste = set_combine(sets.engaged.DW, {
        }) -- 32%

    sets.engaged.DW.LowAcc.LowHaste = set_combine(sets.engaged.DW.LowHaste, {
        })

    sets.engaged.DW.MidAcc.LowHaste = set_combine(sets.engaged.DW.LowAcc.LowHaste, {
        })

    sets.engaged.DW.HighAcc.LowHaste = set_combine(sets.engaged.DW.MidAcc.LowHaste, {
        })

    sets.engaged.DW.STP.LowHaste = set_combine(sets.engaged.DW.LowHaste, {
        })

    -- 30% Magic Haste (56% DW to cap)
    sets.engaged.DW.MidHaste = set_combine(sets.engaged.DW, {
        }) -- 22%

    sets.engaged.DW.LowAcc.MidHaste = set_combine(sets.engaged.DW.MidHaste, {
        })

    sets.engaged.DW.MidAcc.MidHaste = set_combine(sets.engaged.DW.LowAcc.MidHaste, {
        })

    sets.engaged.DW.HighAcc.MidHaste = set_combine(sets.engaged.DW.MidAcc.MidHaste, {
        })

    sets.engaged.DW.STP.MidHaste = set_combine(sets.engaged.DW.MidHaste, {
        })

    -- 35% Magic Haste (51% DW to cap)
    sets.engaged.DW.HighHaste = set_combine(sets.engaged.DW, {
        })

    sets.engaged.DW.LowAcc.HighHaste = set_combine(sets.engaged.DW.HighHaste, {
        })

    sets.engaged.DW.MidAcc.HighHaste = set_combine(sets.engaged.DW.LowAcc.HighHaste, {
        })

    sets.engaged.DW.HighAcc.HighHaste = set_combine(sets.engaged.DW.MidAcc.HighHaste, {
        })

    sets.engaged.DW.STP.HighHaste = set_combine(sets.engaged.DW.HighHaste, {
        })

    -- 45% Magic Haste (36% DW to cap)
    sets.engaged.DW.MaxHaste = set_combine(sets.engaged.DW, {
        }) -- 0%

    sets.engaged.DW.LowAcc.MaxHaste = set_combine(sets.engaged.DW.MaxHaste, {
        })

    sets.engaged.DW.MidAcc.MaxHaste = set_combine(sets.engaged.DW.LowAcc.MaxHaste, {
        })

    sets.engaged.DW.HighAcc.MaxHaste = set_combine(sets.engaged.DW.MidAcc.MaxHaste, {
        })

    sets.engaged.DW.STP.MaxHaste = set_combine(sets.engaged.DW.MaxHaste, {
        })

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Hybrid Sets -------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- DT overlay for magic-heavy moments: the TP set already sits near the 50% physical cap,
    -- so these 3 swaps add magic DT.  Result: physical 50% (capped) / magic 44%
    -- For more magic DT: ring1="Murky Ring" (-10, replaces Gere) -> magic 50% (capped)
    sets.engaged.Hybrid = {
        neck="Loricate Torque +1",  -- DT-6   (replaces Etoile: Acc+25)
        ear2="Alabaster Earring",   -- DT-5   (replaces Telos)
        hands=EMPY.Hands,           -- DT-11  Maculele Bangles +3 (replaces Gleti's Gauntlets, PDT-7)
        }

    sets.engaged.DT = set_combine(sets.engaged, sets.engaged.Hybrid)
    sets.engaged.LowAcc.DT = set_combine(sets.engaged.LowAcc, sets.engaged.Hybrid)
    sets.engaged.MidAcc.DT = set_combine(sets.engaged.MidAcc, sets.engaged.Hybrid)
    sets.engaged.HighAcc.DT = set_combine(sets.engaged.HighAcc, sets.engaged.Hybrid)
    sets.engaged.STP.DT = set_combine(sets.engaged.STP, sets.engaged.Hybrid)

    sets.engaged.DW.DT = set_combine(sets.engaged.DW, sets.engaged.Hybrid)
    sets.engaged.DW.LowAcc.DT = set_combine(sets.engaged.DW.LowAcc, sets.engaged.Hybrid)
    sets.engaged.DW.MidAcc.DT = set_combine(sets.engaged.DW.MidAcc, sets.engaged.Hybrid)
    sets.engaged.DW.HighAcc.DT = set_combine(sets.engaged.DW.HighAcc, sets.engaged.Hybrid)
    sets.engaged.DW.STP.DT = set_combine(sets.engaged.DW.STP, sets.engaged.Hybrid)

    sets.engaged.DW.DT.LowHaste = set_combine(sets.engaged.DW.LowHaste, sets.engaged.Hybrid)
    sets.engaged.DW.LowAcc.DT.LowHaste = set_combine(sets.engaged.DW.LowAcc.LowHaste, sets.engaged.Hybrid)
    sets.engaged.DW.MidAcc.DT.LowHaste = set_combine(sets.engaged.DW.MidAcc.LowHaste, sets.engaged.Hybrid)
    sets.engaged.DW.HighAcc.DT.LowHaste = set_combine(sets.engaged.DW.HighAcc.LowHaste, sets.engaged.Hybrid)
    sets.engaged.DW.STP.DT.LowHaste = set_combine(sets.engaged.DW.STP.LowHaste, sets.engaged.Hybrid)

    sets.engaged.DW.DT.MidHaste = set_combine(sets.engaged.DW.MidHaste, sets.engaged.Hybrid)
    sets.engaged.DW.LowAcc.DT.MidHaste = set_combine(sets.engaged.DW.LowAcc.MidHaste, sets.engaged.Hybrid)
    sets.engaged.DW.MidAcc.DT.MidHaste = set_combine(sets.engaged.DW.MidAcc.MidHaste, sets.engaged.Hybrid)
    sets.engaged.DW.HighAcc.DT.MidHaste = set_combine(sets.engaged.DW.HighAcc.MidHaste, sets.engaged.Hybrid)
    sets.engaged.DW.STP.DT.MidHaste = set_combine(sets.engaged.DW.STP.MidHaste, sets.engaged.Hybrid)

    sets.engaged.DW.DT.HighHaste = set_combine(sets.engaged.DW.HighHaste, sets.engaged.Hybrid)
    sets.engaged.DW.LowAcc.DT.HighHaste = set_combine(sets.engaged.DW.LowAcc.HighHaste, sets.engaged.Hybrid)
    sets.engaged.DW.MidAcc.DT.HighHaste = set_combine(sets.engaged.DW.MidAcc.HighHaste, sets.engaged.Hybrid)
    sets.engaged.DW.HighAcc.DT.HighHaste = set_combine(sets.engaged.DW.HighAcc.HighHaste, sets.engaged.Hybrid)
    sets.engaged.DW.STP.DT.HighHaste = set_combine(sets.engaged.DW.HighHaste.STP, sets.engaged.Hybrid)

    sets.engaged.DW.DT.MaxHaste = set_combine(sets.engaged.DW.MaxHaste, sets.engaged.Hybrid)
    sets.engaged.DW.LowAcc.DT.MaxHaste = set_combine(sets.engaged.DW.LowAcc.MaxHaste, sets.engaged.Hybrid)
    sets.engaged.DW.MidAcc.DT.MaxHaste = set_combine(sets.engaged.DW.MidAcc.MaxHaste, sets.engaged.Hybrid)
    sets.engaged.DW.HighAcc.DT.MaxHaste = set_combine(sets.engaged.DW.HighAcc.MaxHaste, sets.engaged.Hybrid)
    sets.engaged.DW.STP.DT.MaxHaste = set_combine(sets.engaged.DW.STP.MaxHaste, sets.engaged.Hybrid)


    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Special Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.buff['Saber Dance'] = {legs=RELIC.Legs}
    sets.buff['Fan Dance'] = {body=RELIC.Hands}
    sets.buff['Climactic Flourish'] = {head=EMPY.Head}
    sets.buff['Closed Position'] = {feet=RELIC.Feet}

    --sets.buff.Doom = {
    --    neck="Nicander's Necklace", --20
    --    ring1="Purity Ring", --7
    --    ring2="Eshmun's Ring", --20
    --    waist="Gishdubar Sash", --10
    --} - this exists in TH.LUA

    sets.CP = {back="Mecisto. Mantle"}
    --sets.Reive = {neck="Ygnas's Resolve +1"}

end


-------------------------------------------------------------------------------------------------------------------
-- Job-specific hooks for standard casting events.
-------------------------------------------------------------------------------------------------------------------

-- Set eventArgs.handled to true if we don't want any automatic gear equipping to be done.
-- Set eventArgs.useMidcastGear to true if we want midcast gear equipped on precast.
function job_precast(spell, action, spellMap, eventArgs)
    --auto_presto(spell)
    if spellMap == 'Utsusemi' then
        if buffactive['Copy Image (3)'] or buffactive['Copy Image (4+)'] then
            cancel_spell()
            add_to_chat(123, '**!! '..spell.english..' Canceled: [3+ IMAGES] !!**')
            eventArgs.handled = true
            return
        elseif buffactive['Copy Image'] or buffactive['Copy Image (2)'] then
            send_command('cancel 66; cancel 444; cancel Copy Image; cancel Copy Image (2)')
        end
    end

    if spell.type == 'WeaponSkill' then
        -- Very important: Sneak Attack critical boost (if you still want it)
        if state.Buff['Sneak Attack'] then
            equip(sets.precast.WS.Critical)
        end

        -- Climactic Flourish is now handled in job_post_precast as an overlay on the normal WS set,
        -- so the WS-specific set and the PDL/Acc mode still apply.
    end
end

function job_post_precast(spell, action, spellMap, eventArgs)
    if spell.type == "WeaponSkill" then
        if state.Buff['Sneak Attack'] == true then
            equip(sets.precast.WS.Critical)
        end
        if buffactive['Climactic Flourish'] and spell.english ~= 'Aeolian Edge' then
            equip(sets.buff.ClimacticWS)
        end
    end
    if spell.type=='Waltz' and spell.english:startswith('Curing') and spell.target.type == 'SELF' then
        equip(sets.precast.WaltzSelf)
    end
end

-- Set eventArgs.handled to true if we don't want any automatic gear equipping to be done.
function job_aftercast(spell, action, spellMap, eventArgs)
    -- Weaponskills wipe SATA.  Turn those state vars off before default gearing is attempted.
    if spell.type == 'WeaponSkill' and not spell.interrupted then
        state.Buff['Sneak Attack'] = false
    end
end

-------------------------------------------------------------------------------------------------------------------
-- Job-specific hooks for non-casting events.
-------------------------------------------------------------------------------------------------------------------

-- Called when a player gains or loses a buff.
-- buff == buff gained or lost
-- gain == true if the buff was gained, false if it was lost.
function job_buff_change(buff,gain)
    if buff == 'Saber Dance' or buff == 'Climactic Flourish' or buff == 'Fan Dance' then
        handle_equipping_gear(player.status)
    end

--    if buffactive['Reive Mark'] then
--        if gain then
--            equip(sets.Reive)
--            disable('neck')
--        else
--            enable('neck')
--        end
--    end

    if buff == "doom" then
        if gain then
            equip(sets.buff.Doom)
            send_command('@input /p Doomed.')
             disable('ring1','ring2','waist')
        else
            enable('ring1','ring2','waist')
            handle_equipping_gear(player.status)
        end
    end

end

-------------------------------------------------------------------------------------------------------------------
-- User code that supplements standard library decisions.
-------------------------------------------------------------------------------------------------------------------

-- Called by the 'update' self-command, for common needs.
-- Set eventArgs.handled to true if we don't want automatic equipping of gear.
function job_handle_equipping_gear(playerStatus, eventArgs)
    check_gear()
    update_combat_form()
    determine_haste_group()
    check_moving()
end

function job_update(cmdParams, eventArgs)
    handle_equipping_gear(player.status)
end

function update_combat_form()
    if DW == true then
        state.CombatForm:set('DW')
    elseif DW == false then
        state.CombatForm:reset()
    end
end

function get_custom_wsmode(spell, action, spellMap)
    local wsmode
    if state.OffenseMode.value == 'MidAcc' or state.OffenseMode.value == 'HighAcc' then
        wsmode = 'Acc'
    elseif state.WeaponskillMode.value == 'Normal' and buffactive['Minuet'] and buffactive['Chaos Roll'] then
        -- Auto-PDL: with a BRD Minuet and COR Chaos Roll up, attack is (near) capped, so use the PDL set.
        wsmode = 'PDL'
    end

    return wsmode
end

function customize_idle_set(idleSet)
    if state.CP.current == 'on' then
        equip(sets.CP)
        disable('back')
    else
        enable('back')
    end
    if state.Auto_Kite.value == true then
       idleSet = set_combine(idleSet, sets.Kiting)
    end

    return idleSet
end

function customize_melee_set(meleeSet)
    --if state.Buff['Climactic Flourish'] then
    --    meleeSet = set_combine(meleeSet, sets.buff['Climactic Flourish'])
    --end
    if state.ClosedPosition.value == true then
        meleeSet = set_combine(meleeSet, sets.buff['Closed Position'])
    end

    return meleeSet
end

-- Handle auto-targetting based on local setup.
function job_auto_change_target(spell, action, spellMap, eventArgs)
    if spell.type == 'Step' then
        if state.IgnoreTargetting.value == true then
            state.IgnoreTargetting:reset()
            eventArgs.handled = true
        end

        eventArgs.SelectNPCTargets = state.SelectStepTarget.value
    end
end


-- Function to display the current relevant user state when doing an update.
-- Set eventArgs.handled to true if display was handled, and you don't want the default info shown.
function display_current_job_state(eventArgs)
    local cf_msg = ''
    if state.CombatForm.has_value then
        cf_msg = ' (' ..state.CombatForm.value.. ')'
    end

    local m_msg = state.OffenseMode.value
    if state.HybridMode.value ~= 'Normal' then
        m_msg = m_msg .. '/' ..state.HybridMode.value
    end

    local ws_msg = state.WeaponskillMode.value

    local s_msg = state.MainStep.current
    if state.UseAltStep.value == true then
        s_msg = s_msg .. '/'..state.AltStep.current
    end

    local d_msg = 'None'
    if state.DefenseMode.value ~= 'None' then
        d_msg = state.DefenseMode.value .. state[state.DefenseMode.value .. 'DefenseMode'].value
    end

    local i_msg = state.IdleMode.value

    local msg = ''
    if state.Kiting.value then
        msg = msg .. ' Kiting: On |'
    end

    add_to_chat(002, '| ' ..string.char(31,210).. 'Melee' ..cf_msg.. ': ' ..string.char(31,001)..m_msg.. string.char(31,002)..  ' |'
        ..string.char(31,207).. ' WS: ' ..string.char(31,001)..ws_msg.. string.char(31,002)..  ' |'
        ..string.char(31,060).. ' Step: '  ..string.char(31,001)..s_msg.. string.char(31,002)..  ' |'
        ..string.char(31,004).. ' Defense: ' ..string.char(31,001)..d_msg.. string.char(31,002)..  ' |'
        ..string.char(31,008).. ' Idle: ' ..string.char(31,001)..i_msg.. string.char(31,002)..  ' |'
        ..string.char(31,002)..msg)

    eventArgs.handled = true
end


-------------------------------------------------------------------------------------------------------------------
-- User self-commands.
-------------------------------------------------------------------------------------------------------------------

-------------------------------------------------------------------------------------------------------------------
-- Utility functions specific to this job.
-------------------------------------------------------------------------------------------------------------------

function determine_haste_group()
    classes.CustomMeleeGroups:clear()
    if DW == true then
        if DW_needed <= 1 then
            classes.CustomMeleeGroups:append('MaxHaste')
        elseif DW_needed > 1 and DW_needed <= 9 then
            classes.CustomMeleeGroups:append('HighHaste')
        elseif DW_needed > 9 and DW_needed <= 21 then
            classes.CustomMeleeGroups:append('MidHaste')
        elseif DW_needed > 21 and DW_needed <= 39 then
            classes.CustomMeleeGroups:append('LowHaste')
        elseif DW_needed > 39 then
            classes.CustomMeleeGroups:append('')
        end
    end
end

function job_self_command(cmdParams, eventArgs)
    if cmdParams[1] == 'step' then
        if cmdParams[2] == 't' then
            state.IgnoreTargetting:set()
        end

        local doStep = ''
        if state.UseAltStep.value == true then
            doStep = state[state.CurrentStep.current..'Step'].current
            state.CurrentStep:cycle()
        else
            doStep = state.MainStep.current
        end

        send_command('@input /ja "'..doStep..'" <t>')
    end

    gearinfo(cmdParams, eventArgs)
end

function gearinfo(cmdParams, eventArgs)
    if cmdParams[1] == 'gearinfo' then
        if type(tonumber(cmdParams[2])) == 'number' then
            if tonumber(cmdParams[2]) ~= DW_needed then
            DW_needed = tonumber(cmdParams[2])
            DW = true
            end
        elseif type(cmdParams[2]) == 'string' then
            if cmdParams[2] == 'false' then
                DW_needed = 0
                DW = false
            end
        end
        if type(tonumber(cmdParams[3])) == 'number' then
            if tonumber(cmdParams[3]) ~= Haste then
                Haste = tonumber(cmdParams[3])
            end
        end
        if type(cmdParams[4]) == 'string' then
            if cmdParams[4] == 'true' then
                moving = true
            elseif cmdParams[4] == 'false' then
                moving = false
            end
        end
        if not midaction() then
            job_update()
        end
    end
end


-- Automatically use Presto for steps when it's available and we have less than 3 finishing moves
function job_pretarget(spell, action, spellMap, eventArgs)
    if spell.type == 'Step' then
        local allRecasts = windower.ffxi.get_ability_recasts()
        local prestoCooldown = allRecasts[236]
        --local under3FMs = not buffactive['Finishing Move 3'] and not buffactive['Finishing Move 4'] and not buffactive['Finishing Move 5']

        if player.main_job_level >= 77 and prestoCooldown < 1 then --and under3FMs then
            cast_delay(1.1)
            send_command('input /ja "Presto" <me>')
        end
    end
end

function check_moving()
    if state.DefenseMode.value == 'None'  and state.Kiting.value == false then
        if state.Auto_Kite.value == false and moving then
            state.Auto_Kite:set(true)
        elseif state.Auto_Kite.value == true and moving == false then
            state.Auto_Kite:set(false)
        end
    end
end

function check_gear()
    if no_swap_gear:contains(player.equipment.head) then
        disable("head")
    else
        enable("head")
    end
    if no_swap_gear:contains(player.equipment.neck) then
        disable("neck")
    else
        enable("neck")
    end
    if no_swap_gear:contains(player.equipment.left_ear) then
        disable("ear1")
    else
        enable("ear1")
    end
    if no_swap_gear:contains(player.equipment.right_ear) then
        disable("ear2")
    else
        enable("ear2")
    end
    if no_swap_gear:contains(player.equipment.body) then
        disable("body")
    else
        enable("body")
    end
    if no_swap_gear:contains(player.equipment.hands) then
        disable("hands")
    else
        enable("hands")
    end
    if no_swap_gear:contains(player.equipment.left_ring) then
        disable("ring1")
    else
        enable("ring1")
    end
    if no_swap_gear:contains(player.equipment.right_ring) then
        disable("ring2")
    else
        enable("ring2")
    end
    if no_swap_gear:contains(player.equipment.back) then
        disable("back")
    else
        enable("back")
    end
    if no_swap_gear:contains(player.equipment.waist) then
        disable("waist")
    else
        enable("waist")
    end
    if no_swap_gear:contains(player.equipment.legs) then
        disable("legs")
    else
        enable("legs")
    end
    if no_swap_gear:contains(player.equipment.feet) then
        disable("feet")
    else
        enable("feet")
    end
end

windower.register_event('zone change',
    function()
        if no_swap_gear:contains(player.equipment.left_ring) then
            enable("ring1")
            equip(sets.idle)
        end
        if no_swap_gear:contains(player.equipment.right_ring) then
            enable("ring2")
            equip(sets.idle)
        end
    end
)

-- Select default macro book on initial load or subjob change.
function select_default_macro_book()
    -- Default macro set/book: (set, book)
    if player.sub_job == 'WAR' then
        set_macro_page(1, 11)
    elseif player.sub_job == 'THF' then
        set_macro_page(1, 11)
    elseif player.sub_job == 'NIN' then
        set_macro_page(1, 11)
    elseif player.sub_job == 'RUN' then
        set_macro_page(1, 11)
    elseif player.sub_job == 'SAM' then
        set_macro_page(1, 11)
    else
        set_macro_page(1, 11)
    end
end

function set_lockstyle()
    send_command('wait 2; input /lockstyleset ' .. lockstyleset)
end
