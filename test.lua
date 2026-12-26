local Kit = dofile("LootKit.lua")
local rows = {{"Scrap", 75}, {"Motor", 20}, {"Core", 5}}
local roll = Kit.newPool(rows)
rows[1][2] = 1
local seen = {Scrap = 0, Motor = 0, Core = 0}
for i = 1, 100 do
    local item = roll(function(low, high)
        assert(low == 1 and high == 100)
        return i
    end)
    assert(item == (i <= 75 and "Scrap" or i <= 95 and "Motor" or "Core"))
    seen[item] = seen[item] + 1
end
assert(seen.Scrap == 75 and seen.Motor == 20 and seen.Core == 5)
assert(Kit.newPool({{"Solo", 1}})() == "Solo")
for _, bad in ipairs({{}, {{"A", 0}}, {{"A", -1}}, {{"A", 1.5}},
    {{"A", math.huge}}, {[2] = {"A", 1}}, {{"A", 2147483647}, {"B", 1}}}) do
    assert(not pcall(Kit.newPool, bad))
end
for _, ticket in ipairs({0, 101, 1.5}) do
    assert(not pcall(roll, function() return ticket end))
end
local t = 0
local gate = Kit.newCooldown(5, function() return t end)
assert(gate:try(1))
t = 2
local ok, remaining = gate:try(1)
assert(not ok and remaining == 3)
assert(gate:try(2))
t = 5
assert(gate:try(1))
assert(not gate:try(2))
gate:clear(2)
assert(gate:try(2))
assert(not pcall(Kit.newCooldown, -1))

local drops = {{"Bolt", 9}, {"Core", 1}}
local pity = Kit.newPityPool(drops, "Core", 3)
local function first(low) return low end
local function last(_, high) return high end
local function forbidden() error("forced rolls must skip RNG") end
local item, misses, forced = pity(0, first)
assert(item == "Bolt" and misses == 1 and not forced)
item, misses, forced = pity(misses, first)
assert(item == "Bolt" and misses == 2 and not forced)
item, misses, forced = pity(misses, forbidden)
assert(item == "Core" and misses == 0 and forced)
item, misses, forced = pity(1, last)
assert(item == "Core" and misses == 0 and not forced)
assert(pity(10, forbidden) == "Core")
assert(Kit.newPityPool(drops, "Core", 1)(0, forbidden) == "Core")
assert(not pcall(Kit.newPityPool, drops, "Missing", 3))
for _, bad in ipairs({-1, 1.5, math.huge, "3"}) do
    assert(not pcall(Kit.newPityPool, drops, "Core", bad))
    assert(not pcall(pity, bad))
end
assert(not pcall(Kit.newPityPool, drops, "Core", 0))

-- Compare binary search with a linear reference across uneven pool sizes.
for size = 1, 32 do
    local pool, expected = {}, {}
    for index = 1, size do
        local weight = (index * 7) % 11 + 1
        pool[index] = {index, weight}
        for j = 1, weight do
            expected[#expected + 1] = index
        end
    end
    local pick = Kit.newPool(pool)
    for ticket, reward in ipairs(expected) do
        assert(pick(function() return ticket end) == reward)
    end
end
print("Passed pool, cooldown and guaranteed-drop tests")
