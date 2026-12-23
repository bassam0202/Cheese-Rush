local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local PlayerData = require(script.Parent.PlayerData)

local UpgradeService = {}

function UpgradeService.GetCost(upgradeName, currentLevel)
    local config = GameConfig.Upgrades[upgradeName]
    if not config then return nil end
    return math.floor(config.BaseCost * (config.CostMultiplier ^ currentLevel))
end

function UpgradeService.Purchase(player, upgradeName)
    if typeof(upgradeName) ~= "string" then return false, "Invalid upgrade" end
    local config = GameConfig.Upgrades[upgradeName]
    local profile = PlayerData.Get(player)
    if not config or not profile then return false, "Unavailable" end

    local level = profile.Upgrades[upgradeName]
    if level >= config.MaxLevel then return false, "Max level" end

    local cost = UpgradeService.GetCost(upgradeName, level)
    if not PlayerData.SpendCoins(player, cost) then return false, "Not enough coins" end

    profile.Upgrades[upgradeName] = level + 1
    return true, profile.Upgrades[upgradeName]
end

return UpgradeService
