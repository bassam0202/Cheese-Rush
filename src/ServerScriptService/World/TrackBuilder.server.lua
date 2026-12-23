-- Greybox generator for the 15 sequential biomes.
-- Replace materials, meshes, landmarks, obstacles, and wall art during art production.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)

local folder = workspace:FindFirstChild("CheeseRushTrack")
if folder then folder:Destroy() end
folder = Instance.new("Folder")
folder.Name = "CheeseRushTrack"
folder.Parent = workspace

-- Replace the Baseplate template spawn with a dedicated staging-area spawn.
for _, descendant in ipairs(workspace:GetDescendants()) do
    if descendant:IsA("SpawnLocation") then
        descendant:Destroy()
    end
end

local width = GameConfig.Race.TrackWidth
local totalLength = GameConfig.Race.FinishDistance
local segmentStart = 0

for index, biomeName in ipairs(GameConfig.Biomes) do
    local segmentLength = GameConfig.Race.BaseBiomeLength
        + (index - 1) * GameConfig.Race.BiomeLengthIncrement

    local segment = Instance.new("Model")
    segment.Name = string.format("%02d_%s", index, biomeName:gsub("%s+", ""))
    segment.Parent = folder

    local ground = Instance.new("Part")
    ground.Name = "Track"
    ground.Anchored = true
    ground.Size = Vector3.new(width, 2, segmentLength)
    ground.Position = Vector3.new(0, -1, segmentStart + segmentLength / 2)
    ground.Material = Enum.Material.Grass
    ground.Color = Color3.fromRGB(105, 160, 92)
    ground.Parent = segment

    local marker = Instance.new("Part")
    marker.Name = "BiomeMarker"
    marker.Anchored = true
    marker.CanCollide = false
    marker.Size = Vector3.new(width, 1, 1)
    marker.Position = Vector3.new(0, 0.5, segmentStart + segmentLength)
    marker.Transparency = 0.65
    marker.Color = Color3.fromRGB(255, 220, 90)
    marker.Parent = segment

    segment:SetAttribute("BiomeName", biomeName)
    segment:SetAttribute("BiomeIndex", index)
    segment:SetAttribute("StartDistance", segmentStart)
    segment:SetAttribute("BiomeLength", segmentLength)

    segmentStart += segmentLength
end

-- Staging area sits behind the race course. Players can walk and jump here
-- with normal Roblox controls until they cross the start trigger.
local startingArea = Instance.new("Model")
startingArea.Name = "StartingArea"
startingArea.Parent = folder

local lobbyFloor = Instance.new("Part")
lobbyFloor.Name = "LobbyFloor"
lobbyFloor.Anchored = true
lobbyFloor.Size = Vector3.new(72, 2, 72)
lobbyFloor.Position = Vector3.new(0, -1, -46)
lobbyFloor.Material = Enum.Material.Slate
lobbyFloor.Color = Color3.fromRGB(62, 77, 88)
lobbyFloor.Parent = startingArea

local entryWalkway = Instance.new("Part")
entryWalkway.Name = "EntryWalkway"
entryWalkway.Anchored = true
entryWalkway.Size = Vector3.new(width, 2, 12)
entryWalkway.Position = Vector3.new(0, -1, -4)
entryWalkway.Material = Enum.Material.SmoothPlastic
entryWalkway.Color = Color3.fromRGB(210, 190, 120)
entryWalkway.Parent = startingArea

local lobbySpawn = Instance.new("SpawnLocation")
lobbySpawn.Name = "LobbySpawn"
lobbySpawn.Anchored = true
lobbySpawn.Neutral = true
lobbySpawn.AllowTeamChangeOnTouch = false
lobbySpawn.Duration = 0
lobbySpawn.Size = Vector3.new(9, 1, 9)
lobbySpawn.Position = Vector3.new(0, 0.5, -50)
lobbySpawn.Material = Enum.Material.Neon
lobbySpawn.Color = Color3.fromRGB(238, 192, 75)
lobbySpawn.Parent = startingArea

local startTrigger = Instance.new("Part")
startTrigger.Name = "StartTrigger"
startTrigger.Anchored = true
startTrigger.CanCollide = false
startTrigger.CanTouch = true
startTrigger.CanQuery = false
startTrigger.Transparency = 1
startTrigger.Size = Vector3.new(width, 14, 4)
startTrigger.Position = Vector3.new(0, 7, 0)
startTrigger.Parent = startingArea

local startLine = Instance.new("Part")
startLine.Name = "StartLine"
startLine.Anchored = true
startLine.CanCollide = false
startLine.Size = Vector3.new(width, 0.18, 1.5)
startLine.Position = Vector3.new(0, 0.1, 3)
startLine.Material = Enum.Material.Neon
startLine.Color = Color3.fromRGB(255, 213, 95)
startLine.Parent = startingArea

-- Visible start posts frame the entry to the running course.
for _, side in ipairs({ -1, 1 }) do
    local post = Instance.new("Part")
    post.Name = side < 0 and "StartPostLeft" or "StartPostRight"
    post.Anchored = true
    post.Size = Vector3.new(1.5, 13, 1.5)
    post.Position = Vector3.new(side * (width / 2 - 1), 6.5, 2)
    post.Material = Enum.Material.SmoothPlastic
    post.Color = Color3.fromRGB(239, 190, 74)
    post.Parent = startingArea
end

local startHeader = Instance.new("Part")
startHeader.Name = "StartHeader"
startHeader.Anchored = true
startHeader.Size = Vector3.new(width, 1.5, 1.5)
startHeader.Position = Vector3.new(0, 13, 2)
startHeader.Material = Enum.Material.SmoothPlastic
startHeader.Color = Color3.fromRGB(239, 190, 74)
startHeader.Parent = startingArea

local startSign = Instance.new("BillboardGui")
startSign.Name = "StartSign"
startSign.Adornee = startHeader
startSign.Size = UDim2.fromOffset(330, 58)
startSign.StudsOffset = Vector3.new(0, 2.6, 0)
startSign.AlwaysOnTop = true
startSign.Parent = startHeader

local startSignText = Instance.new("TextLabel")
startSignText.Name = "Instruction"
startSignText.Size = UDim2.fromScale(1, 1)
startSignText.BackgroundColor3 = Color3.fromRGB(24, 34, 49)
startSignText.BackgroundTransparency = 0.08
startSignText.BorderSizePixel = 0
startSignText.Font = Enum.Font.GothamBlack
startSignText.Text = "ATRAVESSE PARA COMEÇAR"
startSignText.TextColor3 = Color3.fromRGB(255, 225, 153)
startSignText.TextScaled = true
startSignText.Parent = startSign

local startSignCorner = Instance.new("UICorner")
startSignCorner.CornerRadius = UDim.new(0, 10)
startSignCorner.Parent = startSignText

local startSignPadding = Instance.new("UIPadding")
startSignPadding.PaddingLeft = UDim.new(0, 10)
startSignPadding.PaddingRight = UDim.new(0, 10)
startSignPadding.Parent = startSignText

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
