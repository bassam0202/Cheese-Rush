-- Simple greybox track generator for the 15 sequential biomes.
-- Replace materials, meshes, lighting, landmarks, and obstacles during art production.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)

local folder = workspace:FindFirstChild("CheeseRushTrack")
if folder then folder:Destroy() end
folder = Instance.new("Folder")
folder.Name = "CheeseRushTrack"
folder.Parent = workspace

local segmentLength = 120
local width = 44

for index, biomeName in ipairs(GameConfig.Biomes) do
    local segment = Instance.new("Model")
    segment.Name = string.format("%02d_%s", index, biomeName:gsub("%s+", ""))
    segment.Parent = folder

    local ground = Instance.new("Part")
    ground.Name = "Track"
    ground.Anchored = true
    ground.Size = Vector3.new(width, 2, segmentLength)
    ground.Position = Vector3.new(0, -1, (index - 1) * segmentLength)
    ground.Material = Enum.Material.Grass
    ground.Color = Color3.fromRGB(105, 160, 92)
    ground.Parent = segment

    local marker = Instance.new("Part")
    marker.Name = "BiomeMarker"
    marker.Anchored = true
    marker.CanCollide = false
    marker.Size = Vector3.new(width, 1, 1)
    marker.Position = Vector3.new(0, 1, index * segmentLength - segmentLength / 2)
    marker.Transparency = 0.65
    marker.Color = Color3.fromRGB(255, 220, 90)
    marker.Parent = segment

    segment:SetAttribute("BiomeName", biomeName)
    segment:SetAttribute("BiomeIndex", index)
end
