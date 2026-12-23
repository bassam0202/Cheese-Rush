-- Greybox generator for the 15 sequential biomes.
-- Replace materials, meshes, landmarks, obstacles, and wall art during art production.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)

local folder = workspace:FindFirstChild("CheeseRushTrack")
if folder then folder:Destroy() end
folder = Instance.new("Folder")
folder.Name = "CheeseRushTrack"
folder.Parent = workspace

local segmentLength = GameConfig.Race.BiomeLength
local width = GameConfig.Race.TrackWidth
local totalLength = segmentLength * #GameConfig.Biomes

for index, biomeName in ipairs(GameConfig.Biomes) do
    local segment = Instance.new("Model")
    segment.Name = string.format("%02d_%s", index, biomeName:gsub("%s+", ""))
    segment.Parent = folder

    local ground = Instance.new("Part")
    ground.Name = "Track"
    ground.Anchored = true
    ground.Size = Vector3.new(width, 2, segmentLength)
    ground.Position = Vector3.new(0, -1, (index - 0.5) * segmentLength)
    ground.Material = Enum.Material.Grass
    ground.Color = Color3.fromRGB(105, 160, 92)
    ground.Parent = segment

    local marker = Instance.new("Part")
    marker.Name = "BiomeMarker"
    marker.Anchored = true
    marker.CanCollide = false
    marker.Size = Vector3.new(width, 1, 1)
    marker.Position = Vector3.new(0, 0.5, index * segmentLength)
    marker.Transparency = 0.65
    marker.Color = Color3.fromRGB(255, 220, 90)
    marker.Parent = segment

    segment:SetAttribute("BiomeName", biomeName)
    segment:SetAttribute("BiomeIndex", index)
end

-- Invisible side barriers keep free lateral movement inside the playable track.
for _, side in ipairs({ -1, 1 }) do
    local wall = Instance.new("Part")
    wall.Name = side < 0 and "LeftBoundary" or "RightBoundary"
    wall.Anchored = true
    wall.CanCollide = true
    wall.Transparency = 1
    wall.Size = Vector3.new(2, 28, totalLength)
    wall.Position = Vector3.new(side * (width / 2 + 1), 13, totalLength / 2)
    wall.Parent = folder
end
