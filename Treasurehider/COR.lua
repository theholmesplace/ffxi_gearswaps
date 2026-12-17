-- Original: Motenten / Modified: Arislan
-- Treasurehider COR: built 2026-12-15 on the same Mote/Arislan frame as THF.lua, from gear in the Dec 15 export.
-- Haste/DW detection and movement gear while running need the GearInfo addon (same as DRK/DNC/THF).
--
-- No set here touches the ammo slot, so your bullet never gets swapped off (ranged attacks, Last Stand and
-- Leaden Salute need one equipped). Quick Draw uses Trump Card from your inventory on its own.

-------------------------------------------------------------------------------------------------------------------
--  Keybinds
-------------------------------------------------------------------------------------------------------------------

--  Modes:      [ F9 ]              Cycle Offense Modes (Normal / Acc)
--              [ CTRL+F9 ]         Cycle Hybrid Modes (Normal / DT)
--              [ ALT+F9 ]          Cycle Ranged Modes (Normal / Acc)
--              [ ALT+F10 ]         Toggle Kiting Mode (Carmine Cuisses +1 on all the time)
--              [ F12 ]             Update Current Gear / Report Current Status
--
--  WS:         [ CTRL+Numpad7 ]    Savage Blade
--              [ CTRL+Numpad8 ]    Leaden Salute
--              [ CTRL+Numpad9 ]    Last Stand
--              [ CTRL+Numpad4 ]    Wildfire
--              [ CTRL+Numpad5 ]    Evisceration
--              [ CTRL+Numpad1 ]    Aeolian Edge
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
    state.Buff['Triple Shot'] = buffactive['Triple Shot'] or false

    no_swap_gear = S{"Warp Ring", "Dim. Ring (Dem)", "Dim. Ring (Holla)", "Dim. Ring (Mea)",
              "Trizek Ring", "Echad Ring", "Facility Ring", "Capacity Ring",
              "Reraise Earring", "Reraise Hairpin", "Airmid's Gorget",
              "Warp Ring", "Maat's Cap"}

    elemental_ws = S{'Aeolian Edge', 'Leaden Salute', 'Wildfire'}

    -- lockstyleset = 1   -- set your COR lockstyle number here, then uncomment set_lockstyle() in user_setup
end

-------------------------------------------------------------------------------------------------------------------
-- User setup functions for this job.
-------------------------------------------------------------------------------------------------------------------

function user_setup()
    state.OffenseMode:options('Normal', 'Acc')
    state.HybridMode:options('Normal', 'DT')
    state.RangedMode:options('Normal', 'Acc')
    state.WeaponskillMode:options('Normal')
    state.IdleMode:options('Normal') -- one idle set with DT capped (no separate DT idle)

    send_command('bind !f9 gs c cycle RangedMode')

    send_command('bind ^numpad7 input /ws "Savage Blade" <t>')
    send_command('bind ^numpad8 input /ws "Leaden Salute" <t>')
    send_command('bind ^numpad9 input /ws "Last Stand" <t>')
    send_command('bind ^numpad4 input /ws "Wildfire" <t>')
    send_command('bind ^numpad5 input /ws "Evisceration" <t>')
    send_command('bind ^numpad1 input /ws "Aeolian Edge" <t>')

    -- select_default_macro_book()
    -- set_lockstyle()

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
    send_command('unbind !f9')
    send_command('unbind ^numpad7')
    send_command('unbind ^numpad8')
    send_command('unbind ^numpad9')
    send_command('unbind ^numpad4')
    send_command('unbind ^numpad5')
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
        Head  = best({"Laksa. Tricorne +4","Laksa. Tricorne +3","Laksa. Tricorne +2","Laksa. Tricorne +1","Laksa. Tricorne"}),
        Body  = best({"Laksa. Frac +4","Laksa. Frac +3","Laksa. Frac +2","Laksa. Frac +1","Laksa. Frac"}),
        Hands = best({"Lak. Gants +4","Laksa. Gants +3","Laksa. Gants +2","Laksa. Gants +1","Laksa. Gants"}),
        Legs  = best({"Laksa. Trews +4","Laksa. Trews +3","Laksa. Trews +2","Laksa. Trews +1","Laksa. Trews"}),
        Feet  = best({"Laksa. Bottes +4","Laksa. Bottes +3","Laksa. Bottes +2","Laksa. Bottes +1","Laksa. Bottes"}),
    }
    RELIC = {
        Head  = best({"Lanun Tricorne +4","Lanun Tricorne +3","Lanun Tricorne +2","Lanun Tricorne +1","Lanun Tricorne"}),
        Body  = best({"Lanun Frac +4","Lanun Frac +3","Lanun Frac +2","Lanun Frac +1","Lanun Frac"}),
        Hands = best({"Lanun Gants +4","Lanun Gants +3","Lanun Gants +2","Lanun Gants +1","Lanun Gants"}),
        Legs  = best({"Lanun Trews +4","Lanun Trews +3","Lanun Trews +2","Lanun Trews +1","Lanun Trews"}),
        Feet  = best({"Lanun Bottes +4","Lanun Bottes +3","Lanun Bottes +2","Lanun Bottes +1","Lanun Bottes"}),
    }
    EMPY = {
        Head  = best({"Chass. Tricorne +3","Chass. Tricorne +2","Chass. Tricorne +1","Chass. Tricorne"}),
        Body  = best({"Chasseur's Frac +3","Chasseur's Frac +2","Chasseur's Frac +1","Chasseur's Frac"}),
        Hands = best({"Chasseur's Gants +3","Chasseur's Gants +2","Chasseur's Gants +1","Chasseur's Gants"}),
        Legs  = best({"Chas. Culottes +3","Chas. Culottes +2","Chas. Culottes +1","Chas. Culottes"}),
        Feet  = best({"Chass. Bottes +3","Chass. Bottes +2","Chass. Bottes +1","Chasseur's Bottes"}),
    }
    if #jse_missing > 0 then
        windower.add_to_chat(167, 'COR JSE not in inventory/wardrobes (on a slip?): '..table.concat(jse_missing, ', '))
    end

    -- Earrings and rings stay in one slot across every set (GearSwap can't move a piece from ear1 to ear2 in one swap).
    --   ear1: Telos, Moonshade, Eabani, Hecate's, Odnowa +1, Enchntr. +1    ear2: Sherida, Friomisi, Crep., Odr, Tuisto, Etiolation
    --   ring1: Petrov, Ephramad's, Archon, Acumen, Gelatinous +1, Cacoethic +1, Prolix
    --   ring2: Epona's, Epaminondas's, Murky, Crepuscular, Kishar, Eshmun's

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Precast Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- DT base the roll sets sit on, so you are never naked while rolling (DT-55)
    sets.RollBase = {
        head="Nyame Helm",          -- DT7
        body="Nyame Mail",          -- DT9
        hands="Nyame Gauntlets",    -- DT7
        legs="Nyame Flanchard",     -- DT8
        feet="Nyame Sollerets",     -- DT7
        neck="Loricate Torque +1",  -- DT6
        ring1="Gelatinous Ring +1", -- DT7
        ring2="Murky Ring",         -- DT10
        }

    -- Phantom Roll (Arislan's pieces; JSE only equips if you carry it). No Luzaf's Ring, Regal Necklace or
    -- Camulus's Mantle in the export, so rolls have normal range: stand close to the party.
    sets.precast.CorsairRoll = set_combine(sets.RollBase, {
        head=RELIC.Head,
        hands=EMPY.Hands,
        back="Gunslinger's Cape",   -- your augment: "Phantom Roll" ability delay -3
        })
    sets.precast.CorsairRoll["Caster's Roll"] = set_combine(sets.precast.CorsairRoll, {legs=EMPY.Legs})
    sets.precast.CorsairRoll["Courser's Roll"] = set_combine(sets.precast.CorsairRoll, {feet=EMPY.Feet})
    sets.precast.CorsairRoll["Blitzer's Roll"] = set_combine(sets.precast.CorsairRoll, {head=EMPY.Head})
    sets.precast.CorsairRoll["Tactician's Roll"] = set_combine(sets.precast.CorsairRoll, {body=EMPY.Body})
    sets.precast.CorsairRoll["Allies' Roll"] = set_combine(sets.precast.CorsairRoll, {hands=EMPY.Hands})

    sets.precast.JA['Double-Up'] = sets.precast.CorsairRoll
    sets.precast.JA['Snake Eye'] = {legs=RELIC.Legs}
    sets.precast.JA['Wild Card'] = {feet=RELIC.Feet}
    sets.precast.JA['Random Deal'] = {body=RELIC.Body}
    sets.precast.JA['Fold'] = {hands=RELIC.Hands}

    sets.precast.FC = {
        neck="Baetyl Pendant",      -- FC4
        ear1="Enchntr. Earring +1", -- FC2
        ear2="Etiolation Earring",  -- FC1
        body="Samnuha Coat",        -- FC3
        hands="Leyline Gloves",     -- FC5
        feet="Carmine Greaves +1",  -- FC8
        ring1="Prolix Ring",        -- FC2
        }
    sets.precast.FC.Utsusemi = sets.precast.FC

    -- Snapshot: Volte Tiara 3 + Volte Mittens 2 + Volte Tights 5 + Meg. Jam. +2 10 + Crepuscular 3 = 23
    sets.precast.RA = {
        head="Volte Tiara",
        body="Nyame Mail",
        hands="Volte Mittens",
        legs="Volte Tights",
        feet="Meg. Jam. +2",
        ring2="Crepuscular Ring",
        back="Gunslinger's Cape",
        waist="Eschan Stone",
        }

    ------------------------------------------------------------------------------------------------
    ------------------------------------- Quick Draw Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Elemental damage shots
    sets.precast.CorsairShot = {
        head="Nyame Helm",          -- MAB30
        body="Nyame Mail",          -- MAB30
        hands="Nyame Gauntlets",    -- MAB30
        legs="Nyame Flanchard",     -- MAB30
        feet=EMPY.Feet or "Herculean Boots", -- Herculean: your MAB+43 pair
        neck="Baetyl Pendant",      -- MAB13
        ear1="Hecate's Earring",
        ear2="Friomisi Earring",    -- MAB10
        ring1="Acumen Ring",
        ring2="Crepuscular Ring",
        back="Gunslinger's Cape",
        waist="Orpheus's Sash",
        }

    -- Light Shot / Dark Shot only need to land
    sets.precast.CorsairShot['Light Shot'] = set_combine(sets.precast.CorsairShot, {
        feet="Malignance Boots",
        neck="Sanctity Necklace",
        ring2="Kishar Ring",
        back="Null Shawl",          -- MAcc50
        waist="Null Belt",          -- MAcc30
        })
    sets.precast.CorsairShot['Dark Shot'] = sets.precast.CorsairShot['Light Shot']

    ------------------------------------------------------------------------------------------------
    ------------------------------------- Weapon Skill Sets ----------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Physical default (Savage Blade with Naegling; also used for anything not listed)
    sets.precast.WS = {
        head="Nyame Helm",
        body="Nyame Mail",
        hands="Meg. Gloves +2",     -- WSD7
        legs="Nyame Flanchard",
        feet=RELIC.Feet or "Nyame Sollerets",
        neck="Rep. Plat. Medal",    -- STR10 Att30
        ear1="Moonshade Earring",   -- TP Bonus+250
        ear2="Sherida Earring",
        ring1="Ephramad's Ring",    -- PDL10
        ring2="Epaminondas's Ring", -- WSD5
        back="Null Shawl",
        waist="Sailfi Belt +1",
        }
    sets.precast.WS['Savage Blade'] = sets.precast.WS

    -- Ranged physical (Fomalhaut)
    sets.precast.WS['Last Stand'] = set_combine(sets.precast.WS, {
        body="Meg. Cuirie +2",      -- RAcc50 RAtt46
        neck="Fotia Gorget",
        ear2="Crep. Earring",
        back="Gunslinger's Cape",   -- RAcc20
        waist="Fotia Belt",
        })

    -- Magic WS
    sets.precast.WS['Wildfire'] = {
        head="Nyame Helm",
        body="Nyame Mail",
        hands="Nyame Gauntlets",
        legs="Nyame Flanchard",
        feet=RELIC.Feet or "Nyame Sollerets",
        neck="Baetyl Pendant",
        ear1="Hecate's Earring",    -- Wildfire ignores TP, so no Moonshade
        ear2="Friomisi Earring",
        ring1="Acumen Ring",
        ring2="Epaminondas's Ring",
        back="Gunslinger's Cape",
        waist="Orpheus's Sash",
        }
    sets.precast.WS['Leaden Salute'] = set_combine(sets.precast.WS['Wildfire'], {
        head="Pixie Hairpin +1",    -- Dark affinity
        ear1="Moonshade Earring",
        ring1="Archon Ring",        -- Dark affinity
        })
    sets.precast.WS['Aeolian Edge'] = set_combine(sets.precast.WS['Wildfire'], {
        ear1="Moonshade Earring",
        })

    -- Crit WS (Gleti's Knife)
    sets.precast.WS['Evisceration'] = set_combine(sets.precast.WS, {
        head="Mummu Bonnet +2",     -- crit rate5
        body="Meg. Cuirie +2",      -- crit dmg6
        hands="Adhemar Wrist. +1",
        legs="Samnuha Tights",
        feet="Malignance Boots",
        neck="Fotia Gorget",
        ear2="Odr Earring",         -- crit rate5
        ring2="Epona's Ring",
        waist="Fotia Belt",
        })

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Midcast Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.midcast.SpellInterrupt = {head="Taeon Chapeau"} -- SIRD8
    sets.midcast.Utsusemi = sets.midcast.SpellInterrupt

    -- Ranged attack (DT-30 built in)
    sets.midcast.RA = {
        head="Nyame Helm",          -- RAcc40 RAtt30 DT7
        body="Meg. Cuirie +2",      -- RAcc50 RAtt46 DT8
        hands="Malignance Gloves",  -- RAcc50 STP12 DT5
        legs="Meg. Chausses +2",    -- RAcc49 RAtt45 DT6
        feet="Malignance Boots",    -- RAcc50 STP9 DT4
        neck="Iskur Gorget",        -- RAcc30 RAtt30 STP8
        ear1="Telos Earring",
        ear2="Crep. Earring",
        ring1="Ephramad's Ring",    -- RAcc20 RAtt20
        ring2="Crepuscular Ring",
        back="Gunslinger's Cape",   -- RAcc20
        waist="Eschan Stone",       -- RAcc15 RAtt15
        }
    sets.midcast.RA.Acc = set_combine(sets.midcast.RA, {
        ring1="Cacoethic Ring +1",  -- RAcc16
        back="Null Shawl",          -- RAcc50
        waist="Null Belt",          -- RAcc30
        })

    sets.TripleShot = {body=EMPY.Body}

    ------------------------------------------------------------------------------------------------
    ----------------------------------------- Idle Sets --------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Nyame x5 (38) + Murky (10) + Gelatinous +1 (7) = DT-55
    sets.idle = {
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
        waist="Flume Belt +1",      -- PDT4
        }

    sets.idle.Town = set_combine(sets.idle, {legs="Carmine Cuisses +1"})

    sets.defense.PDT = sets.idle
    sets.defense.MDT = sets.idle

    sets.Kiting = {legs="Carmine Cuisses +1"} -- Movement speed +18%

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Engaged Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Single wield (subjob without Dual Wield)
    sets.engaged = {
        head="Adhemar Bonnet +1",   -- TA4
        body="Meg. Cuirie +2",      -- DT8
        hands="Adhemar Wrist. +1",  -- TA4 STP7
        legs="Meg. Chausses +2",    -- TA5 DT6
        feet="Malignance Boots",    -- STP9 DT4
        neck="Iskur Gorget",        -- STP8
        ear1="Telos Earring",
        ear2="Sherida Earring",     -- DA5 STP5
        ring1="Petrov Ring",        -- DA1 STP5
        ring2="Epona's Ring",       -- DA3 TA3
        back="Null Shawl",          -- DA7 STP7
        waist="Windbuffet Belt +1", -- TA2 QA2
        }

    sets.engaged.Acc = set_combine(sets.engaged, {
        hands="Malignance Gloves",  -- Acc50
        ring1="Cacoethic Ring +1",
        waist="Null Belt",          -- Acc30
        })

    -- Nyame head, Malignance hands, Loricate, Gelatinous, Murky: 7+8+5+6+4+6+7+10 = DT-53
    sets.engaged.Hybrid = {
        head="Nyame Helm",
        hands="Malignance Gloves",
        neck="Loricate Torque +1",
        ring1="Gelatinous Ring +1",
        ring2="Murky Ring",
        }

    sets.engaged.DT = set_combine(sets.engaged, sets.engaged.Hybrid)
    sets.engaged.Acc.DT = set_combine(sets.engaged.Acc, sets.engaged.Hybrid)

    -- Dual Wield (/NIN or /DNC). Owned DW gear: Reiki Yotai 7, Floral Gauntlets 5, Eabani Earring 4 = 16.
    -- GearInfo picks the haste group; less haste = more DW gear.
    local DW_gear = {
        Full = {ear1="Eabani Earring", hands="Floral Gauntlets", waist="Reiki Yotai"}, -- DW16
        High = {ear1="Eabani Earring", waist="Reiki Yotai"},                           -- DW11
        Max  = {waist="Reiki Yotai"},                                                  -- DW7
    }
    -- DT versions keep Malignance hands (Floral would drop DT to 48)
    local DW_gear_DT = {
        Full = {ear1="Eabani Earring", waist="Reiki Yotai"},
        High = {ear1="Eabani Earring", waist="Reiki Yotai"},
        Max  = {waist="Reiki Yotai"},
    }
    local groups = {LowHaste='Full', MidHaste='Full', HighHaste='High', MaxHaste='Max'}

    sets.engaged.DW = set_combine(sets.engaged, DW_gear.Full)
    sets.engaged.DW.Acc = set_combine(sets.engaged.Acc, DW_gear.Full)
    sets.engaged.DW.DT = set_combine(sets.engaged.DT, DW_gear_DT.Full)
    sets.engaged.DW.Acc.DT = set_combine(sets.engaged.Acc.DT, DW_gear_DT.Full)
    for group,amount in pairs(groups) do
        sets.engaged.DW[group] = set_combine(sets.engaged, DW_gear[amount])
        sets.engaged.DW.Acc[group] = set_combine(sets.engaged.Acc, DW_gear[amount])
        sets.engaged.DW.DT[group] = set_combine(sets.engaged.DT, DW_gear_DT[amount])
        sets.engaged.DW.Acc.DT[group] = set_combine(sets.engaged.Acc.DT, DW_gear_DT[amount])
    end

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Special Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.buff.Doom = {
        neck="Nicander's Necklace",
        ring2="Eshmun's Ring",
        waist="Gishdubar Sash",
        }
    sets.Obi = {waist="Hachirin-no-Obi"}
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
    -- Hachirin-no-Obi beats Orpheus's Sash on matching double weather (without a day conflict)
    if (spell.type == 'WeaponSkill' and elemental_ws:contains(spell.english)) or
        (spell.type == 'CorsairShot' and spell.english ~= 'Light Shot' and spell.english ~= 'Dark Shot') then
        if spell.element == world.weather_element and (get_weather_intensity() == 2 and spell.element ~= elements.weak_to[world.day_element]) then
            equip(sets.Obi)
        end
    end
end

function job_post_midcast(spell, action, spellMap, eventArgs)
    if spell.action_type == 'Ranged Attack' and buffactive['Triple Shot'] and EMPY.Body then
        equip(sets.TripleShot)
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

function customize_idle_set(idleSet)
    if state.Auto_Kite.value == true then
       idleSet = set_combine(idleSet, sets.Kiting)
    end
    return idleSet
end

-------------------------------------------------------------------------------------------------------------------
-- Utility functions specific to this job.
-------------------------------------------------------------------------------------------------------------------

function determine_haste_group()
    classes.CustomMeleeGroups:clear()
    if DW == true then
        if DW_needed <= 6 then
            classes.CustomMeleeGroups:append('MaxHaste')
        elseif DW_needed > 6 and DW_needed <= 22 then
            classes.CustomMeleeGroups:append('HighHaste')
        elseif DW_needed > 22 and DW_needed <= 26 then
            classes.CustomMeleeGroups:append('MidHaste')
        elseif DW_needed > 26 then
            classes.CustomMeleeGroups:append('LowHaste')
        end
    end
end

function job_self_command(cmdParams, eventArgs)
    gearinfo(cmdParams, eventArgs)
end

-- GearInfo sends: gs c gearinfo <DW needed> <haste> <moving>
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
    -- set_macro_page(1, 10)  -- set your COR macro page/book here
end

function set_lockstyle()
    if lockstyleset then
        send_command('wait 2; input /lockstyleset ' .. lockstyleset)
    end
end
