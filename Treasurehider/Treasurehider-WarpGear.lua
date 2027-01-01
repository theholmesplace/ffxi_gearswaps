-------------------------------------------------------------------------------------------------------------------
-- Warp / utility gear lock, shared by every job file (include('Treasurehider-WarpGear.lua') next to Doom).
-- Put any item below on by hand and GearSwap leaves it alone, so its enchantment timer can run out.
-- It unlocks when you take the item off yourself, or when you zone (your normal gear then goes back on).
-- Items a gear set puts on (Tidal Talisman in the THF/DNC town sets, RUN's WarpMode rings) are not locked.
-- To protect another item, add its exact in-game name to WARP_GEAR. This is the only list; job files don't have one.
-------------------------------------------------------------------------------------------------------------------
local WARP_GEAR = S{
    -- Rings
    "Warp Ring", "Dim. Ring (Dem)", "Dim. Ring (Holla)", "Dim. Ring (Mea)",
    "Tavnazian Ring",                       -- Tavnazian Safehold
    "Olduum Ring",                          -- Wajaom Woodlands
    "Trizek Ring", "Echad Ring", "Facility Ring", "Capacity Ring",      -- XP / CP rings
    -- Head
    "Maat's Cap",                           -- Ru'Lude Gardens
    "Behe. Masque +1",                      -- Behemoth's Dominion
    "Chocobo Masque +1",                    -- chocogirl nearest your home nation
    "Cumulus Masque +1",                    -- the place of parting
    "Guide Beret", "Reraise Hairpin",
    -- Neck
    "Airmid's Gorget",                      -- Reraise III
    -- Back
    "Nexus Cape",                           -- party leader
    "Tengu Shawl",                          -- Sneak + Invisible
    -- Body
    "Delegate's Garb",                      -- Adoulin Castle Gates
    "Tidal Talisman",                       -- nations / Jeuno / ferry towns
    "Shadow Lord Shirt",                    -- Castle Zvahl Keep
    "Custom Gilet +1",                      -- Purgonorgo Isle
    "Wyrmking Suit +1",                     -- Riverne - Site #A01
    -- Feet
    "Talaria",                              -- movement speed
    -- Weapons
    "Rounsey Wand",                         -- Chocobo Circuit
    "Artemis's Bow +1",                     -- Ro'Maeve
    "Cobra Staff", "Fourth Staff", "Ram Staff",     -- Retrace: Windurst / Bastok / San d'Oria
}
local WARP_SLOTS = {'main', 'sub', 'range', 'head', 'neck', 'body', 'ring1', 'ring2', 'back', 'feet'}
local ALL_SLOTS = {'main', 'sub', 'range', 'ammo', 'head', 'neck', 'body', 'hands', 'ring1', 'ring2', 'back', 'legs', 'feet'}

-- Swapping these other slots could knock the item off, so they're held too.
local SLOT_PARTNER = {main='sub', sub='main', range='ammo'}
local ITEM_PARTNER = {["Custom Gilet +1"]='hands', ["Wyrmking Suit +1"]='legs'}    -- can't wear hands / legs with these

local SLOT_ALIAS = {ranged='range', left_ring='ring1', lring='ring1', right_ring='ring2', rring='ring2'}
local DOOM_USES = S{'neck', 'ring1', 'ring2'}   -- Treasurehider-Doom.lua controls these while Doomed

local locked = {}     -- slots this file has disabled
local from_set = {}   -- slot = {item=, wanted=}: warp gear that a gear set put on
local released = {}   -- slot = item that may be swapped off after zoning
local released_until = 0
local RELEASE_SECONDS = 15   -- then the same item locks again if you put it back on

local listed = {}     -- lower-case name = exact name, because gear sets don't always match the game's capitals
for name in pairs(WARP_GEAR) do listed[name:lower()] = name end

local gearswap_enable = enable

local function check_warp_gear()
    local doomed = doom_active or buffactive.doom
    if os.clock() > released_until then released = {} end

    local hold = {}
    for _, slot in ipairs(WARP_SLOTS) do
        local worn = player.equipment[slot]
        local auto = from_set[slot]
        if auto and auto.item ~= worn and not auto.wanted then
            from_set[slot] = nil
            auto = nil
        end
        if WARP_GEAR:contains(worn) and released[slot] ~= worn and not (auto and auto.item == worn) then
            hold[slot] = true
            local partner = SLOT_PARTNER[slot] or ITEM_PARTNER[worn]
            if partner then hold[partner] = true end
        end
    end

    for _, slot in ipairs(ALL_SLOTS) do
        if doomed and DOOM_USES:contains(slot) then
            locked[slot] = nil
        elseif hold[slot] then
            -- If something else already locked the slot (e.g. the weapon lock), leave it to unlock it too.
            if locked[slot] or not gearswap.disable_table[gearswap.slot_map[slot]] then
                disable(slot)
                locked[slot] = true
            end
        elseif locked[slot] then
            locked[slot] = nil
            gearswap_enable(slot)
        end
    end
end

-- Remember which warp gear came from a gear set rather than from you.
local function note_sets(...)
    for i = 1, select('#', ...) do
        local set = select(i, ...)
        if type(set) == 'table' then
            for key, item in pairs(set) do
                local slot = SLOT_ALIAS[key] or key
                local name = type(item) == 'table' and item.name or item
                local warp = type(name) == 'string' and listed[name:lower()]
                if warp and not locked[slot] then
                    from_set[slot] = {item=warp, wanted=true}
                elseif from_set[slot] then
                    from_set[slot].wanted = false
                end
            end
        end
    end
end

-- Every gear change in every job file goes through equip(), so check there instead of in each job's functions.
local gearswap_equip = equip
function equip(...)
    check_warp_gear()
    note_sets(...)
    return gearswap_equip(...)
end

-- enable() also equips whatever was waiting for that slot, so a job file unlocking its own slots (RUN after a stun,
-- the run-speed toggle on BLM/GEO/SCH) would knock the item off. Skip the slots held here; check_warp_gear unlocks them.
function enable(...)
    local slots = type(...) == 'table' and (...) or {...}
    local doomed = doom_active or buffactive.doom
    local free = {}
    for _, key in ipairs(slots) do
        local slot = SLOT_ALIAS[key] or key
        if not locked[slot] or (doomed and DOOM_USES:contains(slot)) then free[#free + 1] = key end
    end
    return gearswap_enable(free)
end

windower.register_event('zone change', function()
    local found = false
    for _, slot in ipairs(WARP_SLOTS) do
        local worn = player.equipment[slot]
        if WARP_GEAR:contains(worn) then
            released[slot] = worn
            found = true
        end
    end
    if not found then return end
    released_until = os.clock() + RELEASE_SECONDS
    if type(handle_equipping_gear) == 'function' then   -- Mote-based jobs (COR DNC DRK MNK PLD RUN THF)
        handle_equipping_gear(player.status)
    elseif type(status_change) == 'function' then       -- BLM, GEO, RDM, SCH, WAR
        status_change(player.status, player.status)
    end
end)
