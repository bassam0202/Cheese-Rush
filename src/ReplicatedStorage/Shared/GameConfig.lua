-- Shared tuning values. The server remains authoritative for rewards and progression.
local GameConfig = {}

GameConfig.Race = {
    BaseSpeed = 24,
    MaxSpeed = 70,
    TrackWidth = 44,
    BiomeLength = 120,
    StartingUnlockedBiomes = 1,
    JumpPower = 52,
    FinishDistance = 1800,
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
        MaxLevel = 20,
    },
    Progression = {
        BaseCost = 100,
        CostMultiplier = 1.65,
        BiomesPerLevel = 1,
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

return GameConfig
