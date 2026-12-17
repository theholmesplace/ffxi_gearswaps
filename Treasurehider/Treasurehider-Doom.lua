-------------------------------------------------------------------------------------------------------------------
-- Doom lock, shared by every job file (include('Treasurehider-Doom.lua') near the top).
-- When Doom lands: equips Nicander's Necklace (Cursna received +20%) and Gishdubar Sash (Cursna received +10%),
-- then locks the neck and waist so no other set can swap them off. When Doom wears off or is cured, it unlocks
-- them and puts your normal gear back on.
-- Doom is buff id 15. GearSwap's windower.register_event wraps the function so equip() works here, and it
-- unregisters the events on //gs reload or job change, so this never stacks up.
-------------------------------------------------------------------------------------------------------------------
local DOOM = 15
local DoomLock = {neck="Nicander's Necklace", waist="Gishdubar Sash"}

windower.register_event('gain buff', function(buff_id)
    if buff_id ~= DOOM then return end
    enable('neck', 'waist')        -- in case something else had them locked
    equip(DoomLock)
    disable('neck', 'waist')
    add_to_chat(167, '*** DOOM: Nicander\'s Necklace + Gishdubar Sash locked on until it\'s gone ***')
end)

windower.register_event('lose buff', function(buff_id)
    if buff_id ~= DOOM then return end
    enable('neck', 'waist')
    add_to_chat(158, '*** Doom gone: neck and waist unlocked ***')
    -- Put the right gear back for whatever you're doing now
    if type(handle_equipping_gear) == 'function' then   -- Mote-based jobs (COR DNC DRK MNK PLD RUN THF)
        handle_equipping_gear(player.status)
    elseif type(status_change) == 'function' then       -- BLM, GEO, RDM, SCH, WAR libs
        status_change(player.status, player.status)
    end
end)
