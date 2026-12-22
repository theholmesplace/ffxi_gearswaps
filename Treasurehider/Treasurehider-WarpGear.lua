-------------------------------------------------------------------------------------------------------------------
-- Warp / utility gear lock, shared by every job file (include('Treasurehider-WarpGear.lua') next to Doom).
-- Put any item below on by hand and GearSwap leaves it alone, so its enchantment timer can run out.
-- It unlocks when you take the item off yourself, or when you zone (your normal gear then goes back on).
-- To protect another item, add its exact in-game name to WARP_GEAR. This is the only list; job files don't have one.
-------------------------------------------------------------------------------------------------------------------
local WARP_GEAR = S{
    "Warp Ring", "Dim. Ring (Dem)", "Dim. Ring (Holla)", "Dim. Ring (Mea)",     -- teleport rings
    "Maat's Cap",                                                               -- teleport: Ru'Lude Gardens
    "Tavnazian Ring",                                                           -- teleport: Tavnazian Safehold
    "Tengu Shawl", "Guide Beret",
    "Trizek Ring", "Echad Ring", "Facility Ring", "Capacity Ring",              -- XP / CP rings
    "Reraise Hairpin", "Airmid's Gorget",
}
local WARP_SLOTS = {'head', 'neck', 'ring1', 'ring2', 'back'}
local DOOM_USES = S{'neck', 'ring1', 'ring2'}   -- Treasurehider-Doom.lua controls these while Doomed

local locked = {}     -- slots this file has disabled
local released = {}   -- slot = item that may be swapped off even though it's on the list
local released_until = 0
local RELEASE_SECONDS = 15   -- then the same item locks again if you put it back on

local function check_warp_gear()
    local doomed = doom_active or buffactive.doom
    if os.clock() > released_until then released = {} end
    for _, slot in ipairs(WARP_SLOTS) do
        local worn = player.equipment[slot]
        if released[slot] ~= worn then released[slot] = nil end
        if doomed and DOOM_USES:contains(slot) then
            locked[slot] = nil
        elseif WARP_GEAR:contains(worn) and not released[slot] then
            disable(slot)
            locked[slot] = true
        elseif locked[slot] then
            locked[slot] = nil
            enable(slot)
        end
    end
end

-- Let go of any warp gear being worn. Returns true if there was some.
function release_warp_gear()
    local found = false
    released_until = os.clock() + RELEASE_SECONDS
    for _, slot in ipairs(WARP_SLOTS) do
        local worn = player.equipment[slot]
        if WARP_GEAR:contains(worn) then
            released[slot] = worn
            found = true
        end
    end
    return found
end

-- Every gear change in every job file goes through equip(), so check there instead of in each job's functions.
local gearswap_equip = equip
function equip(...)
    check_warp_gear()
    return gearswap_equip(...)
end

windower.register_event('zone change', function()
    if not release_warp_gear() then return end
    if type(handle_equipping_gear) == 'function' then   -- Mote-based jobs (COR DNC DRK MNK PLD RUN THF)
        handle_equipping_gear(player.status)
    elseif type(status_change) == 'function' then       -- BLM, GEO, RDM, SCH, WAR
        status_change(player.status, player.status)
    end
end)
