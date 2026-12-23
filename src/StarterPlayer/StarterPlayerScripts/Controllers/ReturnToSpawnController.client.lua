-- Minimal bottom-center spawn button shown after the race ends.
-- The server controls the five-second automatic return and validates manual requests.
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
spawnButton.Size = UDim2.fromOffset(190, 54)
spawnButton.BackgroundColor3 = Color3.fromRGB(210, 48, 48)
spawnButton.BorderSizePixel = 0
spawnButton.AutoButtonColor = true
spawnButton.Font = Enum.Font.GothamBold
spawnButton.Text = "spawnn"
spawnButton.TextColor3 = Color3.fromRGB(255, 255, 255)
spawnButton.TextSize = 20
spawnButton.Visible = false
spawnButton.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = spawnButton

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 120, 120)
stroke.Thickness = 1.5
stroke.Transparency = 0.2
stroke.Parent = spawnButton

local requestSent = false

local function updateVisibility()
    local finished = player:GetAttribute("RaceFinished") == true
    spawnButton.Visible = finished

    if not finished then
        requestSent = false
        spawnButton.Active = true
        spawnButton.AutoButtonColor = true
    end
end

player:GetAttributeChangedSignal("RaceFinished"):Connect(updateVisibility)

spawnButton.Activated:Connect(function()
    if requestSent or player:GetAttribute("RaceFinished") ~= true then
        return
    end

    requestSent = true
    spawnButton.Active = false
    spawnButton.AutoButtonColor = false
    returnToSpawnRemote:FireServer()
end)

updateVisibility()
