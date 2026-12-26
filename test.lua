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
print("Passed all 100 tickets, invalid inputs and cooldown checks")
