-- Original: Motenten / Modified: Arislan
-- Treasurehider MNK: built 2026-12-15 on the same Mote/Arislan frame as THF.lua, from gear in the Dec 15 export.
-- Movement gear while running needs the GearInfo addon (same as DRK/DNC/THF).

-------------------------------------------------------------------------------------------------------------------
--  Keybinds
-------------------------------------------------------------------------------------------------------------------

--  Modes:      [ F9 ]              Cycle Offense Modes (Normal / Acc)
--              [ CTRL+F9 ]         Cycle Hybrid Modes (Normal / DT)
--              [ ALT+F10 ]         Toggle Kiting Mode (Crier's Gaiters on all the time)
--              [ F12 ]             Update Current Gear / Report Current Status
--
--  WS:         [ CTRL+Numpad7 ]    Victory Smite
--              [ CTRL+Numpad8 ]    Shijin Spiral
--              [ CTRL+Numpad9 ]    Asuran Fists
--              [ CTRL+Numpad4 ]    Raging Fists
--              [ CTRL+Numpad5 ]    Howling Fist
--              [ CTRL+Numpad6 ]    Tornado Kick
--              [ CTRL+Numpad1 ]    Dragon Kick
--
--  Commands for macros: /console gs c cycle OffenseMode, /console gs c cycle HybridMode, /console gs c toggle Kiting

-------------------------------------------------------------------------------------------------------------------
    -- Start of the setup, sets, and functions.
-------------------------------------------------------------------------------------------------------------------

function get_sets()
    mote_include_version = 2

    -- Load and initialize the include file.
    include('Mote-Include.lua')

    -- Optional
    include('Treasurehider-Globals.lua')
    include('Treasurehider-Doom.lua')   -- Doom: auto-lock Nicander's Necklace + Gishdubar Sash until it's gone
end


-- Setup vars that are user-independent.  state.Buff vars initialized here will automatically be tracked.
function job_setup()
    state.Buff.Impetus = buffactive.Impetus or false
    state.Buff.Footwork = buffactive.Footwork or false

    no_swap_gear = S{"Warp Ring", "Dim. Ring (Dem)", "Dim. Ring (Holla)", "Dim. Ring (Mea)",
              "Trizek Ring", "Echad Ring", "Facility Ring", "Capacity Ring",
              "Reraise Earring", "Reraise Hairpin", "Airmid's Gorget",
              "Warp Ring", "Maat's Cap"}

    -- lockstyleset = 1   -- set your MNK lockstyle number here, then uncomment set_lockstyle() in user_setup
end

-------------------------------------------------------------------------------------------------------------------
-- User setup functions for this job.
-------------------------------------------------------------------------------------------------------------------

function user_setup()
    state.OffenseMode:options('Normal', 'Acc')
    state.HybridMode:options('Normal', 'DT')
    state.WeaponskillMode:options('Normal')
    state.IdleMode:options('Normal') -- one idle set with DT capped (no separate DT idle)

    send_command('bind ^numpad7 input /ws "Victory Smite" <t>')
    send_command('bind ^numpad8 input /ws "Shijin Spiral" <t>')
    send_command('bind ^numpad9 input /ws "Asuran Fists" <t>')
    send_command('bind ^numpad4 input /ws "Raging Fists" <t>')
    send_command('bind ^numpad5 input /ws "Howling Fist" <t>')
    send_command('bind ^numpad6 input /ws "Tornado Kick" <t>')
    send_command('bind ^numpad1 input /ws "Dragon Kick" <t>')

    -- select_default_macro_book()
    -- set_lockstyle()

    state.Auto_Kite = M(false, 'Auto_Kite')
    Haste = 0
    DW_needed = 0
    DW = false
    moving = false
end


-- Called when this job file is unloaded (eg: job change)
function user_unload()
    send_command('unbind ^numpad7')
    send_command('unbind ^numpad8')
    send_command('unbind ^numpad9')
    send_command('unbind ^numpad4')
    send_command('unbind ^numpad5')
    send_command('unbind ^numpad6')
    send_command('unbind ^numpad1')
end


-- Define sets and vars used by this job file.
function init_gear_sets()

    --Artifact / Relic / Empyrean--
    -- None of these were in the Dec 15 export (they may be on storage slip 25/27/30).
    -- best() picks the highest version you are carrying in inventory or a wardrobe; a piece you don't carry
    -- is left out of every set, and its name is printed in chat once at load.
    -- GearSwap can't see storage slips: take the gear out of the slip first, then //gs reload.
    local res = require('resources') -- GearSwap has no global res unless the job file loads it
    local carried = {}
    local bags = windower.ffxi.get_items()
    for _,bag in ipairs({'inventory','wardrobe','wardrobe2','wardrobe3','wardrobe4','wardrobe5','wardrobe6','wardrobe7','wardrobe8'}) do
        if bags and bags[bag] then
            for _,item in ipairs(bags[bag]) do
                if item.id and item.id > 0 and res.items[item.id] then carried[res.items[item.id].en:lower()] = true end
            end
        end
    end
    local jse_missing = {}
    local function best(list)
        for _,name in ipairs(list) do
            if carried[name:lower()] then return name end
        end
        jse_missing[#jse_missing+1] = list[#list]
        return nil
    end
    AF = {
        Head  = best({"Anchor. Crown +4","Anch. Crown +3","Anch. Crown +2","Anchor. Crown +1","Anchorite's Crown"}),
        Body  = best({"Anch. Cyclas +4","Anch. Cyclas +3","Anch. Cyclas +2","Anch. Cyclas +1","Anchorite's Cyclas"}),
        Hands = best({"Anch. Gloves +4","Anchor. Gloves +3","Anchor. Gloves +2","Anch. Gloves +1","Anchorite's Gloves"}),
        Legs  = best({"Anch. Hose +4","Anch. Hose +3","Anch. Hose +2","Anch. Hose +1","Anchorite's Hose"}),
        Feet  = best({"Anch. Gaiters +4","Anch. Gaiters +3","Anch. Gaiters +2","Anch. Gaiters +1","Anch. Gaiters"}),
    }
    RELIC = {
        Head  = best({"Hes. Crown +4","Hes. Crown +3","Hes. Crown +2","Hes. Crown +1","Hes. Crown"}),
        Body  = best({"Hesy. Cyclas +4","Hes. Cyclas +3","Hes. Cyclas +2","Hes. Cyclas +1","Hes. Cyclas"}),
        Hands = best({"Hesy. Gloves +4","Hes. Gloves +3","Hes. Gloves +2","Hes. Gloves +1","Hes. Gloves"}),
        Legs  = best({"Hesy. Hose +4","Hes. Hose +3","Hes. Hose +2","Hes. Hose +1","Hes. Hose"}),
        Feet  = best({"Hesy. Gaiters +4","Hes. Gaiters +3","Hes. Gaiters +2","Hes. Gaiters +1","Hes. Gaiters"}),
    }
    EMPY = {
        Head  = best({"Bhikku Crown +3","Bhikku Crown +2","Bhikku Crown +1","Bhikku Crown"}),
        Body  = best({"Bhikku Cyclas +3","Bhikku Cyclas +2","Bhikku Cyclas +1","Bhikku Cyclas"}),
        Hands = best({"Bhikku Gloves +3","Bhikku Gloves +2","Bhikku Gloves +1","Bhikku Gloves"}),
        Legs  = best({"Bhikku Hose +3","Bhikku Hose +2","Bhikku Hose +1","Bhikku Hose"}),
        Feet  = best({"Bhikku Gaiters +3","Bhikku Gaiters +2","Bhikku Gaiters +1","Bhikku Gaiters"}),
        Ear   = "Bhikku Earring +2", -- right ear only (official text: "Right ear: Hand-to-Hand skill +12")
    }
    if #jse_missing > 0 then
        windower.add_to_chat(167, 'MNK JSE not in inventory/wardrobes (on a slip?): '..table.concat(jse_missing, ', '))
    end

    -- Earrings and rings stay in one slot across every set (GearSwap can't move a piece from ear1 to ear2 in one swap).
    --   ear1: Sherida, Moonshade, Telos, Odnowa +1, Enchntr. +1     ear2: Bhikku +2, Schere, Odr, Tuisto, Etiolation
    --   ring1: Niqmaddu, Ephramad's, Gelatinous +1, Prolix          ring2: Gere, Murky, Chirich +1, Eshmun's

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Precast Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- JA gear (Arislan's MNK.lua pieces; only equips what you carry)
    sets.precast.JA['Focus'] = {head=AF.Head}
    sets.precast.JA['Dodge'] = {feet=AF.Feet}
    sets.precast.JA['Boost'] = {hands=AF.Hands}
    sets.precast.JA['Chakra'] = {body=AF.Body, hands=RELIC.Hands}
    sets.precast.JA['Counterstance'] = {feet=RELIC.Feet}
    sets.precast.JA['Mantra'] = {feet=RELIC.Feet}
    sets.precast.JA['Formless Strikes'] = {body=RELIC.Body}
    sets.precast.JA['Hundred Fists'] = {legs=RELIC.Legs}
    sets.precast.JA['Footwork'] = {feet=EMPY.Feet}

    sets.precast.FC = {
        ammo="Sapience Orb",        -- FC2
        neck="Baetyl Pendant",      -- FC4
        ear1="Enchntr. Earring +1", -- FC2
        ear2="Etiolation Earring",  -- FC1
        body="Samnuha Coat",        -- FC3
        hands="Leyline Gloves",     -- FC5
        ring1="Prolix Ring",        -- FC2
        }

    sets.precast.FC.Utsusemi = sets.precast.FC

    ------------------------------------------------------------------------------------------------
    ------------------------------------- Weapon Skill Sets ----------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Default for Raging Fists, Howling Fist, Tornado Kick, Dragon Kick, Asuran Fists and anything not listed
    sets.precast.WS = {
        ammo="Knobkierrie",         -- WSD6
        head="Adhemar Bonnet +1",
        body="Nyame Mail",
        hands="Nyame Gauntlets",
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck="Fotia Gorget",
        ear1="Moonshade Earring",   -- TP Bonus+250
        ear2="Schere Earring",      -- STR5 DA6
        ring1="Ephramad's Ring",    -- PDL10
        ring2="Gere Ring",          -- TA5
        back="Null Shawl",
        waist="Fotia Belt",
        }

    -- Crit WS (Victory Smite: crit rate goes up with TP)
    sets.precast.WS['Victory Smite'] = set_combine(sets.precast.WS, {
        ear2="Odr Earring",         -- crit rate5
        })

    -- DEX WS with no TP modifier on damage, so no Moonshade
    sets.precast.WS['Shijin Spiral'] = set_combine(sets.precast.WS, {
        ammo="Aurgelmir Orb +1",
        hands="Adhemar Wrist. +1",
        legs="Samnuha Tights",
        feet="Malignance Boots",
        ear1="Sherida Earring",
        ear2="Odr Earring",
        })

    -- 8 hits, accuracy goes up with TP
    sets.precast.WS['Asuran Fists'] = set_combine(sets.precast.WS, {
        ear1="Sherida Earring",
        ear2=EMPY.Ear,
        })

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Midcast Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.midcast.SpellInterrupt = {
        head="Taeon Chapeau",       -- SIRD8
        }
    sets.midcast.Utsusemi = sets.midcast.SpellInterrupt

    ------------------------------------------------------------------------------------------------
    ----------------------------------------- Idle Sets --------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Nyame x5 (38) + Murky (10) + Gelatinous +1 (7) = DT-55
    sets.idle = {
        ammo="Staunch Tathlum +1",
        head="Nyame Helm",          -- DT7
        body="Nyame Mail",          -- DT9
        hands="Nyame Gauntlets",    -- DT7
        legs="Nyame Flanchard",     -- DT8
        feet="Nyame Sollerets",     -- DT7
        neck="Bathy Choker +1",
        ear1="Odnowa Earring +1",
        ear2="Tuisto Earring",
        ring1="Gelatinous Ring +1", -- DT7
        ring2="Murky Ring",         -- DT10
        back="Null Shawl",          -- Eva/MEva+50
        waist="Null Belt",
        }

    sets.idle.Town = set_combine(sets.idle, {feet="Crier's Gaiters"})

    sets.defense.PDT = sets.idle
    sets.defense.MDT = sets.idle

    sets.Kiting = {feet="Crier's Gaiters"} -- Movement speed +12%

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Engaged Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.engaged = {
        ammo="Coiste Bodhar",       -- DA3 STP3
        head="Adhemar Bonnet +1",   -- TA4
        body="Duty Cyclas",         -- DA7 DT7
        hands="Adhemar Wrist. +1",  -- TA4 STP7
        legs="Samnuha Tights",      -- DA3 TA2
        feet="Malignance Boots",    -- STP9 DT4
        neck="Combatant's Torque",  -- STP4
        ear1="Sherida Earring",     -- DA5 STP5
        ear2=EMPY.Ear,              -- STP7, H2H skill +12
        ring1="Niqmaddu Ring",      -- QA3
        ring2="Gere Ring",          -- TA5
        back="Null Shawl",          -- DA7 STP7
        waist="Windbuffet Belt +1", -- TA2 QA2
        }

    sets.engaged.Acc = set_combine(sets.engaged, {
        head="Mummu Bonnet +2",     -- Acc44
        hands="Malignance Gloves",  -- Acc50
        ear1="Telos Earring",
        ring2="Chirich Ring +1",
        waist="Null Belt",          -- Acc30
        })

    -- Head/legs Nyame, Malignance hands, Loricate, Murky, Staunch: Duty 7 + Malignance 9 + Nyame 15 + 6 + 10 + 3 = DT-50
    sets.engaged.Hybrid = {
        ammo="Staunch Tathlum +1",  -- DT3
        head="Nyame Helm",          -- DT7
        hands="Malignance Gloves",  -- DT5
        legs="Nyame Flanchard",     -- DT8
        neck="Loricate Torque +1",  -- DT6
        ring2="Murky Ring",         -- DT10
        }

    sets.engaged.DT = set_combine(sets.engaged, sets.engaged.Hybrid)
    sets.engaged.Acc.DT = set_combine(sets.engaged.Acc, sets.engaged.Hybrid)

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Special Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.buff.Impetus = {body=EMPY.Body}

    sets.buff.Doom = {
        neck="Nicander's Necklace",
        ring2="Eshmun's Ring",
        waist="Gishdubar Sash",
        }
end


-------------------------------------------------------------------------------------------------------------------
-- Job-specific hooks for standard casting events.
-------------------------------------------------------------------------------------------------------------------

function job_post_precast(spell, action, spellMap, eventArgs)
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
    -- Victory Smite and the kicks hit harder with Impetus up; keep the Impetus body on if you carry it.
    if spell.type == 'WeaponSkill' and buffactive.Impetus and EMPY.Body
        and (spell.english == 'Victory Smite' or spell.english == 'Ascetic\'s Fury') then
        equip(sets.buff.Impetus)
    end
end

-------------------------------------------------------------------------------------------------------------------
-- Job-specific hooks for non-casting events.
-------------------------------------------------------------------------------------------------------------------

function job_buff_change(buff,gain)
    if buff == "doom" then
        if gain then
            equip(sets.buff.Doom)
            send_command('@input /p Doom! Ahh!')
            disable('ring2','waist','neck')
        else
            enable('ring2','waist','neck')
            handle_equipping_gear(player.status)
        end
    end

    if not midaction() then
        handle_equipping_gear(player.status)
    end
end

-------------------------------------------------------------------------------------------------------------------
-- User code that supplements standard library decisions.
-------------------------------------------------------------------------------------------------------------------

function job_handle_equipping_gear(playerStatus, eventArgs)
    check_gear()
    check_moving()
end

function job_update(cmdParams, eventArgs)
    handle_equipping_gear(player.status)
end

function customize_idle_set(idleSet)
    if state.Auto_Kite.value == true then
       idleSet = set_combine(idleSet, sets.Kiting)
    end
    return idleSet
end

function customize_melee_set(meleeSet)
    if buffactive.Impetus and EMPY.Body and state.HybridMode.value ~= 'DT' then
        meleeSet = set_combine(meleeSet, sets.buff.Impetus)
    end
    return meleeSet
end

-------------------------------------------------------------------------------------------------------------------
-- Utility functions specific to this job.
-------------------------------------------------------------------------------------------------------------------

function job_self_command(cmdParams, eventArgs)
    gearinfo(cmdParams, eventArgs)
end

-- GearInfo sends: gs c gearinfo <DW needed> <haste> <moving>
function gearinfo(cmdParams, eventArgs)
    if cmdParams[1] == 'gearinfo' then
        if type(tonumber(cmdParams[2])) == 'number' then
            DW_needed = tonumber(cmdParams[2])
        end
        if type(tonumber(cmdParams[3])) == 'number' then
            Haste = tonumber(cmdParams[3])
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
    -- set_macro_page(1, 9)  -- set your MNK macro page/book here
end

function set_lockstyle()
    if lockstyleset then
        send_command('wait 2; input /lockstyleset ' .. lockstyleset)
    end
end
