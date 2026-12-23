-- Bottom-center spawn button with a one-second countdown beside its label.
-- The server remains authoritative for the five-second return and teleport.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local returnToSpawnRemote = ReplicatedStorage
    :WaitForChild("Remotes")
    :WaitForChild("ReturnToSpawn")

local previousGui = playerGui:FindFirstChild("ReturnToSpawnHUD")
if previousGui then
    previousGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ReturnToSpawnHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 40
screenGui.Parent = playerGui

local spawnButton = Instance.new("TextButton")
spawnButton.Name = "SpawnButton"
spawnButton.AnchorPoint = Vector2.new(0.5, 1)
spawnButton.Position = UDim2.new(0.5, 0, 1, -28)
spawnButton.Size = UDim2.fromOffset(184, 56)
spawnButton.BackgroundColor3 = Color3.fromRGB(210, 48, 48)
spawnButton.BorderSizePixel = 0
spawnButton.AutoButtonColor = true
spawnButton.Text = ""
spawnButton.Visible = false
spawnButton.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 13)
corner.Parent = spawnButton

-- Keep the two labels together, centered inside the red button.
local content = Instance.new("Frame")
content.Name = "ButtonContent"
content.AnchorPoint = Vector2.new(0.5, 0.5)
content.Position = UDim2.fromScale(0.5, 0.5)
content.Size = UDim2.fromOffset(126, 34)
content.BackgroundTransparency = 1
content.Parent = spawnButton

local spawnLabel = Instance.new("TextLabel")
spawnLabel.Name = "SpawnLabel"
spawnLabel.Position = UDim2.fromOffset(0, 0)
spawnLabel.Size = UDim2.fromOffset(82, 34)
spawnLabel.BackgroundTransparency = 1
spawnLabel.Font = Enum.Font.GothamBlack
spawnLabel.Text = "spawn"
spawnLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
spawnLabel.TextSize = 23
spawnLabel.TextXAlignment = Enum.TextXAlignment.Center
spawnLabel.TextYAlignment = Enum.TextYAlignment.Center
spawnLabel.Parent = content

local countdownLabel = Instance.new("TextLabel")
countdownLabel.Name = "CountdownLabel"
countdownLabel.Position = UDim2.fromOffset(87, 0)
countdownLabel.Size = UDim2.fromOffset(39, 34)
countdownLabel.BackgroundTransparency = 1
countdownLabel.Font = Enum.Font.GothamBold
countdownLabel.Text = "5s"
countdownLabel.TextColor3 = Color3.fromRGB(255, 220, 220)
countdownLabel.TextSize = 17
countdownLabel.TextXAlignment = Enum.TextXAlignment.Center
countdownLabel.TextYAlignment = Enum.TextYAlignment.Center
countdownLabel.Parent = content

local requestSent = false

local function updateCountdown()
    local remaining = player:GetAttribute("RaceReturnCountdown")
    if typeof(remaining) ~= "number" then
        remaining = 5
    end

    local seconds = math.clamp(math.ceil(remaining), 0, 5)
    countdownLabel.Text = string.format("%ds", seconds)
end

local function updateVisibility()
    local finished = player:GetAttribute("RaceFinished") == true
    spawnButton.Visible = finished

    if not finished then
        requestSent = false
        spawnButton.Active = true
        spawnButton.AutoButtonColor = true
        updateCountdown()
    else
        updateCountdown()
    end
end

player:GetAttributeChangedSignal("RaceReturnCountdown"):Connect(updateCountdown)
player:GetAttributeChangedSignal("RaceFinished"):Connect(updateVisibility)

spawnButton.Activated:Connect(function()
    if requestSent or player:GetAttribute("RaceFinished") ~= true then
        return
    end

    requestSent = true
    spawnButton.Active = false
    spawnButton.AutoButtonColor = false
    countdownLabel.Text = "..."
    returnToSpawnRemote:FireServer()
end)

updateVisibility()
