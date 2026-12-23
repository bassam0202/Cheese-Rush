-- Shared tuning values. The server remains authoritative for movement and progression.
local GameConfig = {}

GameConfig.Race = {
    BaseSpeed = 30,
    MinRunSpeed = 0,
    MaxSpeed = 70,
    -- The runner slows progressively and reaches a complete stop after six seconds.
    DecelerationDuration = 6,
    LateralSpeed = 28,
    TrackWidth = 44,
    BaseBiomeLength = 400,
    BiomeLengthIncrement = 10,
    BaseRunDuration = 15,
    RunDurationPerCheeseLevel = 15,
    JumpPower = 52,
    JumpCooldown = 1.25,
    FinishDistance = 0,
    RewardPerCheese = 1,
}

GameConfig.Upgrades = {
    Speed = {
        BaseCost = 50,
        CostMultiplier = 1.6,
        SpeedPerLevel = 2,
        MaxLevel = 20,
    },
    CheeseSize = {
        BaseCost = 75,
        CostMultiplier = 1.65,
        SizePerLevel = 0.08,
        MaxLevel = 14,
    },
}

GameConfig.DailyRewards = { 50, 75, 100, 125, 150, 200, 300 }

GameConfig.Biomes = {
    "Floresta Inicial",
    "Esgoto",
    "Cidade",
    "Reino dos Doces",
    "Montanhas Geladas",
    "Deserto",
    "Selva Tropical",
    "Vulcão",
    "Mundo Submarino",
    "Castelo Medieval",
    "Estação Espacial",
    "Cyber City",
    "Reino dos Cogumelos",
    "Reino das Nuvens",
    "Reino Supremo do Queijo",
}

-- Total course distance is the sum of all progressively longer biomes:
-- 400, 410, 420, ... studs.
for biomeIndex = 1, #GameConfig.Biomes do
    GameConfig.Race.FinishDistance += GameConfig.Race.BaseBiomeLength
        + (biomeIndex - 1) * GameConfig.Race.BiomeLengthIncrement
end

return GameConfig
