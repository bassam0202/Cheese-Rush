-- In-memory development profile.
-- TODO(production): replace with DataStore-backed profiles, retries, versioning,
-- session locking, and safe migration before any public release.
local PlayerData = {}
local profiles = {}

local DEFAULT = {
    Coins = 0,
    Wins = 0,
    Upgrades = { Speed = 0, CheeseSize = 0 },
    LastDailyClaim = 0,
    DailyStreak = 0,
}

local function copyTable(source)
    local result = {}
    for key, value in pairs(source) do
        result[key] = typeof(value) == "table" and copyTable(value) or value
    end
    return result
end

function PlayerData.Load(player)
    local profile = copyTable(DEFAULT)
    profiles[player.UserId] = profile
    return profile
end

function PlayerData.Get(player)
    return profiles[player.UserId]
end

function PlayerData.Remove(player)
    profiles[player.UserId] = nil
end

function PlayerData.AddCoins(player, amount)
    local profile = profiles[player.UserId]
    if not profile or typeof(amount) ~= "number" or amount <= 0 then return false end
    profile.Coins += math.floor(amount)
    return true
end

function PlayerData.SpendCoins(player, amount)
    local profile = profiles[player.UserId]
    amount = math.floor(amount)
    if not profile or amount <= 0 or profile.Coins < amount then return false end
    profile.Coins -= amount
    return true
end

return PlayerData
