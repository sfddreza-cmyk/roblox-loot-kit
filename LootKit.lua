-- LootKit | Put this ModuleScript in ServerScriptService.
local LootKit = {}

-- Compile once. Each row is {reward, positive integer weight}.
function LootKit.newPool(rows)
    assert(type(rows) == "table", "expected an array of rewards")
    local count = 0
    for key in pairs(rows) do
        assert(type(key) == "number" and key > 0 and key % 1 == 0, "invalid index")
        count = count + 1
    end
    assert(count > 0, "empty pool")
    local limits, rewards, total = {}, {}, 0
    for i = 1, count do
        local row = rows[i]
        assert(type(row) == "table" and row[1] ~= nil, "missing reward")
        local weight = row[2]
        assert(type(weight) == "number" and weight > 0 and weight % 1 == 0,
            "expected a positive integer weight")
        assert(weight <= 2147483647 - total, "total weight exceeds 2147483647")
        total = total + weight
        limits[i], rewards[i] = total, row[1]
    end

    return function(draw)
        local ticket = (draw or math.random)(1, total)
        assert(type(ticket) == "number" and ticket % 1 == 0
            and ticket >= 1 and ticket <= total, "ticket outside pool")
        local low, high = 1, count
        while low < high do
            local mid = math.floor((low + high) / 2)
            if ticket <= limits[mid] then
                high = mid
            else
                low = mid + 1
            end
        end
        return rewards[low]
    end
end

-- Use one gate per action. A rejected attempt never extends the timer.
function LootKit.newCooldown(seconds, clock)
    assert(type(seconds) == "number" and seconds >= 0 and seconds < math.huge,
        "expected a finite nonnegative duration")
    local now = clock or os.clock
    local deadlines, gate = {}, {}

    function gate:try(key)
        local t = now()
        local deadline = deadlines[key]
        if deadline and deadline > t then
            return false, deadline - t
        end
        deadlines[key] = t + seconds
        return true, 0
    end

    function gate:clear(key)
        deadlines[key] = nil
    end

    return gate
end

-- Guarantee one designated reward by the Nth attempt. The caller owns
-- the miss count so it can be saved with the player's inventory.
function LootKit.newPityPool(rows, target, limit)
    local roll = LootKit.newPool(rows)
    assert(type(limit) == "number" and limit >= 1 and limit % 1 == 0,
        "expected a positive integer limit")
    local found = false
    for _, row in ipairs(rows) do
        if row[1] == target then
            found = true
            break
        end
    end
    assert(found, "guaranteed reward must be in the pool")

    return function(misses, draw)
        assert(type(misses) == "number" and misses >= 0 and misses % 1 == 0,
            "expected a nonnegative integer miss count")
        if misses >= limit - 1 then
            return target, 0, true
        end
        local reward = roll(draw)
        if reward == target then
            return reward, 0, false
        end
        return reward, misses + 1, false
    end
end

return LootKit
