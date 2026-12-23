-- Minimal runner-style jump button with a soft clockwise cooldown ring.
-- The server remains authoritative for jump eligibility and cooldown.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local GameConfig = require(
    ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig")
)
local raceInput = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RaceInput")

local previousGui = playerGui:FindFirstChild("CheeseRushHUD")
if previousGui then
    previousGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CheeseRushHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 20
screenGui.Parent = playerGui

local button = Instance.new("TextButton")
button.Name = "JumpOrb"
button.AnchorPoint = Vector2.new(0, 1)
button.Position = UDim2.new(0, 24, 1, -24)
button.Size = UDim2.fromOffset(100, 100)
button.BackgroundColor3 = Color3.fromRGB(30, 40, 54)
button.BorderSizePixel = 0
button.Text = ""
button.AutoButtonColor = false
button.Active = true
button.Selectable = true
button.Parent = screenGui

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(1, 0)
buttonCorner.Parent = button

local buttonGradient = Instance.new("UIGradient")
buttonGradient.Rotation = 35
buttonGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 62, 79)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(23, 32, 45)),
})
buttonGradient.Parent = button

local outerStroke = Instance.new("UIStroke")
outerStroke.Color = Color3.fromRGB(111, 128, 145)
outerStroke.Thickness = 2
outerStroke.Transparency = 0.2
outerStroke.Parent = button

local center = Instance.new("Frame")
center.Name = "IconBackground"
center.AnchorPoint = Vector2.new(0.5, 0.5)
center.Position = UDim2.fromScale(0.5, 0.5)
center.Size = UDim2.fromOffset(66, 66)
center.BackgroundColor3 = Color3.fromRGB(20, 29, 42)
center.BorderSizePixel = 0
center.ZIndex = 2
center.Parent = button

local centerCorner = Instance.new("UICorner")
centerCorner.CornerRadius = UDim.new(1, 0)
centerCorner.Parent = center

local centerStroke = Instance.new("UIStroke")
centerStroke.Color = Color3.fromRGB(89, 105, 123)
centerStroke.Thickness = 1
centerStroke.Transparency = 0.5
centerStroke.Parent = center

-- Draw a clean running-person glyph from rounded UI strokes, avoiding external assets.
local function makeStroke(name, x1, y1, x2, y2, thickness)
    local dx = x2 - x1
    local dy = y2 - y1

    local stroke = Instance.new("Frame")
    stroke.Name = name
    stroke.AnchorPoint = Vector2.new(0.5, 0.5)
    stroke.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
    stroke.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), thickness)
    stroke.Rotation = math.deg(math.atan2(dy, dx))
    stroke.BackgroundColor3 = Color3.fromRGB(246, 248, 250)
    stroke.BorderSizePixel = 0
    stroke.ZIndex = 5
    stroke.Parent = button

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = stroke

    return stroke
end

local head = Instance.new("Frame")
head.Name = "RunnerHead"
head.Position = UDim2.fromOffset(56, 23)
head.Size = UDim2.fromOffset(11, 11)
head.BackgroundColor3 = Color3.fromRGB(246, 248, 250)
head.BorderSizePixel = 0
head.ZIndex = 5
head.Parent = button

local headCorner = Instance.new("UICorner")
headCorner.CornerRadius = UDim.new(1, 0)
headCorner.Parent = head

makeStroke("RunnerBody", 54, 37, 47, 52, 6)
makeStroke("RunnerFrontArm", 52, 40, 65, 44, 5)
makeStroke("RunnerBackArm", 52, 40, 41, 34, 5)
makeStroke("RunnerFrontLeg", 47, 52, 62, 59, 5)
makeStroke("RunnerFrontFoot", 62, 59, 68, 67, 5)
makeStroke("RunnerBackLeg", 47, 52, 35, 65, 5)
makeStroke("RunnerBackFoot", 35, 65, 28, 65, 5)

local DOT_COUNT = 32
local DOT_RADIUS = 45
local DOT_WIDTH = 8
local DOT_HEIGHT = 3.5
local dots = {}

for index = 1, DOT_COUNT do
    -- Starts at twelve o'clock and advances clockwise as the cooldown recharges.
    local angle = (-math.pi / 2) + ((index - 1) / DOT_COUNT) * (math.pi * 2)

    local dot = Instance.new("Frame")
    dot.Name = string.format("ChargeSegment%02d", index)
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Position = UDim2.new(
        0.5,
        math.cos(angle) * DOT_RADIUS,
        0.5,
        math.sin(angle) * DOT_RADIUS
    )
    dot.Size = UDim2.fromOffset(DOT_WIDTH, DOT_HEIGHT)
    dot.Rotation = math.deg(angle)
    dot.BackgroundColor3 = Color3.fromRGB(72, 85, 101)
    dot.BorderSizePixel = 0
    dot.ZIndex = 4
    dot.Parent = button

    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot

    dots[index] = dot
end

local cooldownText = Instance.new("TextLabel")
cooldownText.Name = "CooldownText"
cooldownText.AnchorPoint = Vector2.new(0.5, 0)
cooldownText.Position = UDim2.new(0.5, 0, 1, 3)
cooldownText.Size = UDim2.fromOffset(48, 15)
cooldownText.BackgroundTransparency = 1
cooldownText.Font = Enum.Font.GothamMedium
cooldownText.Text = ""
cooldownText.TextColor3 = Color3.fromRGB(218, 190, 135)
cooldownText.TextSize = 10
cooldownText.Parent = button

local lastServerRemaining = player:GetAttribute("JumpCooldownRemaining")
if typeof(lastServerRemaining) ~= "number" then
    lastServerRemaining = 0
end
local lastServerUpdateAt = os.clock()

player:GetAttributeChangedSignal("JumpCooldownRemaining"):Connect(function()
    local value = player:GetAttribute("JumpCooldownRemaining")
    if typeof(value) == "number" then
        lastServerRemaining = value
        lastServerUpdateAt = os.clock()
    end
end)

local function requestJump()
    if player:GetAttribute("RaceStarted") ~= true then
        -- Keep normal Roblox jumping available in the staging area.
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Jump = true
        end
        return
    end

    raceInput:FireServer({ Jump = true })
end

button.Activated:Connect(requestJump)

RunService.RenderStepped:Connect(function()
    local cooldown = player:GetAttribute("JumpCooldown")
    if typeof(cooldown) ~= "number" or cooldown <= 0 then
        cooldown = GameConfig.Race.JumpCooldown
    end

    -- Smooth the server's cooldown snapshots between network updates.
    local remaining = math.max(0, lastServerRemaining - (os.clock() - lastServerUpdateAt))
    remaining = math.clamp(remaining, 0, cooldown)
    local progress = math.clamp(1 - (remaining / cooldown), 0, 1)
    local ready = remaining <= 0.03
    local chargedSegments = math.floor(progress * DOT_COUNT + 0.5)

    local chargeColor = ready
        and Color3.fromRGB(174, 205, 177)
        or Color3.fromRGB(218, 174, 104)

    for index, dot in ipairs(dots) do
        if index <= chargedSegments then
            dot.BackgroundColor3 = chargeColor
            dot.BackgroundTransparency = 0
        else
            dot.BackgroundColor3 = Color3.fromRGB(72, 85, 101)
            dot.BackgroundTransparency = 0.08
        end
    end

    outerStroke.Color = ready
        and Color3.fromRGB(134, 165, 143)
        or Color3.fromRGB(153, 130, 99)

    cooldownText.Text = ready and "" or string.format("%.1fs", remaining)
    cooldownText.TextColor3 = chargeColor
end)
