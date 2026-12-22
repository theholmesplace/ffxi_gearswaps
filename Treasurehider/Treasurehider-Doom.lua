-------------------------------------------------------------------------------------------------------------------
-- Doom lock, shared by every job file (include('Treasurehider-Doom.lua') near the top).
-- When Doom lands it equips and locks:
--   Nicander's Necklace (Cursna received +20%), Gishdubar Sash (+10%), Eshmun's Ring (+20%), Purity Ring (+7%)
-- so nothing else can swap them off. When Doom wears off or is cured, it unlocks those slots and puts your normal gear back.
-- Job files no longer have their own Doom gear; their sets.buff.Doom is empty so the two never fight.
-- Doom is buff id 15. GearSwap's windower.register_event wraps the function so equip() works here, and it
-- unregisters the events on //gs reload or job change, so this never stacks up.
-------------------------------------------------------------------------------------------------------------------
local DOOM = 15
local DOOM_SLOTS = {'neck', 'waist', 'ring1', 'ring2'}

-- GearSwap can't move a ring from one ring slot to the other in one swap, so keep each ring in the slot
-- it's already in (e.g. GEO idle wears Purity Ring in ring2).
local function doom_set()
    local r1, r2 = player.equipment.ring1, player.equipment.ring2
    if r2 == "Purity Ring" or r1 == "Eshmun's Ring" then
        return {neck="Nicander's Necklace", waist="Gishdubar Sash", ring1="Eshmun's Ring", ring2="Purity Ring"}
    end
    return {neck="Nicander's Necklace", waist="Gishdubar Sash", ring1="Purity Ring", ring2="Eshmun's Ring"}
end

windower.register_event('gain buff', function(buff_id)
    if buff_id ~= DOOM then return end
    doom_active = true          -- tells Treasurehider-WarpGear.lua to leave the neck and rings to us
    enable(DOOM_SLOTS)          -- in case something else had them locked
    equip(doom_set())
    disable(DOOM_SLOTS)
    add_to_chat(167, '*** DOOM: Nicander\'s, Gishdubar, Eshmun\'s and Purity locked on until it\'s gone ***')
end)

windower.register_event('lose buff', function(buff_id)
    if buff_id ~= DOOM then
        -- Some job files unlock every slot when another debuff (stun, terror...) ends. Re-lock if still Doomed.
        if buffactive.doom then
            enable(DOOM_SLOTS)
            equip(doom_set())
            disable(DOOM_SLOTS)
        end
        return
    end
    doom_active = false
    enable(DOOM_SLOTS)
    add_to_chat(158, '*** Doom gone: neck, waist and rings unlocked ***')
    -- Put the right gear back for whatever you're doing now
    if type(handle_equipping_gear) == 'function' then   -- Mote-based jobs (COR DNC DRK MNK PLD RUN THF)
        handle_equipping_gear(player.status)
    elseif type(status_change) == 'function' then       -- BLM, GEO, RDM, SCH, WAR
        status_change(player.status, player.status)
    end
end)
