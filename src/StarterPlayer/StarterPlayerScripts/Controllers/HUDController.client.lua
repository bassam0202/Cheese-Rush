-- Polished jump ability HUD with keyboard and touch support.
-- Cooldown state is still authored and validated by the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(shared:WaitForChild("GameConfig"))
local raceInput = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RaceInput")

local oldGui = playerGui:FindFirstChild("CheeseRushHUD")
if oldGui then
    oldGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CheeseRushHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 20
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local panel = Instance.new("TextButton")
panel.Name = "JumpAbility"
panel.AnchorPoint = Vector2.new(0, 1)
panel.Position = UDim2.new(0, 26, 1, -34)
panel.Size = UDim2.fromOffset(286, 104)
panel.BackgroundColor3 = Color3.fromRGB(18, 25, 39)
panel.BackgroundTransparency = 0.04
panel.BorderSizePixel = 0
panel.Text = ""
panel.AutoButtonColor = false
panel.Active = true
panel.Selectable = true
panel.Parent = screenGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 17)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(93, 113, 140)
panelStroke.Transparency = 0.3
panelStroke.Thickness = 1.2
panelStroke.Parent = panel

local panelGradient = Instance.new("UIGradient")
panelGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(31, 43, 62)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 21, 34)),
})
panelGradient.Rotation = 90
panelGradient.Parent = panel

local accent = Instance.new("Frame")
accent.Name = "TopAccent"
accent.Position = UDim2.fromOffset(17, 0)
accent.Size = UDim2.new(1, -34, 0, 3)
accent.BackgroundColor3 = Color3.fromRGB(245, 190, 75)
accent.BorderSizePixel = 0
accent.Parent = panel

local accentCorner = Instance.new("UICorner")
accentCorner.CornerRadius = UDim.new(1, 0)
accentCorner.Parent = accent

local iconBox = Instance.new("Frame")
iconBox.Name = "IconBox"
iconBox.Position = UDim2.fromOffset(14, 18)
iconBox.Size = UDim2.fromOffset(62, 68)
iconBox.BackgroundColor3 = Color3.fromRGB(54, 65, 82)
iconBox.BorderSizePixel = 0
iconBox.Parent = panel

local iconCorner = Instance.new("UICorner")
iconCorner.CornerRadius = UDim.new(0, 13)
iconCorner.Parent = iconBox

local iconStroke = Instance.new("UIStroke")
iconStroke.Color = Color3.fromRGB(245, 190, 75)
iconStroke.Transparency = 0.58
iconStroke.Thickness = 1
iconStroke.Parent = iconBox

local jumpIcon = Instance.new("TextLabel")
jumpIcon.Name = "JumpIcon"
jumpIcon.BackgroundTransparency = 1
jumpIcon.Size = UDim2.fromScale(1, 1)
jumpIcon.Font = Enum.Font.GothamBlack
jumpIcon.Text = "↑"
jumpIcon.TextColor3 = Color3.fromRGB(255, 218, 135)
jumpIcon.TextSize = 42
jumpIcon.Parent = iconBox

local eyebrow = Instance.new("TextLabel")
eyebrow.Name = "Eyebrow"
eyebrow.BackgroundTransparency = 1
eyebrow.Position = UDim2.fromOffset(89, 15)
eyebrow.Size = UDim2.fromOffset(112, 14)
eyebrow.Font = Enum.Font.GothamBold
eyebrow.Text = "HABILIDADE"
eyebrow.TextColor3 = Color3.fromRGB(151, 166, 188)
eyebrow.TextSize = 9
eyebrow.TextXAlignment = Enum.TextXAlignment.Left
eyebrow.Parent = panel

local title = Instance.new("TextLabel")
title.Name = "Title"
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(88, 28)
title.Size = UDim2.fromOffset(112, 27)
title.Font = Enum.Font.GothamBlack
title.Text = "PULO"
title.TextColor3 = Color3.fromRGB(250, 252, 255)
title.TextSize = 21
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local keyHint = Instance.new("TextLabel")
keyHint.Name = "KeyHint"
keyHint.AnchorPoint = Vector2.new(1, 0)
keyHint.Position = UDim2.new(1, -14, 0, 17)
keyHint.Size = UDim2.fromOffset(70, 25)
keyHint.BackgroundColor3 = Color3.fromRGB(245, 190, 75)
keyHint.BorderSizePixel = 0
keyHint.Font = Enum.Font.GothamBlack
keyHint.Text = UserInputService.TouchEnabled and "TOQUE" or "ESPAÇO"
keyHint.TextColor3 = Color3.fromRGB(37, 34, 26)
keyHint.TextSize = 10
keyHint.Parent = panel

local keyCorner = Instance.new("UICorner")
keyCorner.CornerRadius = UDim.new(0, 7)
keyCorner.Parent = keyHint

local status = Instance.new("TextLabel")
status.Name = "Status"
status.BackgroundTransparency = 1
status.Position = UDim2.fromOffset(89, 56)
status.Size = UDim2.fromOffset(157, 16)
status.Font = Enum.Font.GothamBold
status.Text = "PRONTO PARA PULAR"
status.TextColor3 = Color3.fromRGB(111, 226, 157)
status.TextSize = 10
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = panel

local timer = Instance.new("TextLabel")
timer.Name = "Timer"
timer.AnchorPoint = Vector2.new(1, 0)
timer.Position = UDim2.new(1, -15, 0, 56)
timer.Size = UDim2.fromOffset(42, 16)
timer.BackgroundTransparency = 1
timer.Font = Enum.Font.GothamBold
timer.Text = "OK"
timer.TextColor3 = Color3.fromRGB(111, 226, 157)
timer.TextSize = 10
timer.TextXAlignment = Enum.TextXAlignment.Right
timer.Parent = panel

local barBackground = Instance.new("Frame")
barBackground.Name = "CooldownBarBackground"
barBackground.Position = UDim2.fromOffset(89, 81)
barBackground.Size = UDim2.new(1, -105, 0, 7)
barBackground.BackgroundColor3 = Color3.fromRGB(57, 69, 87)
barBackground.BorderSizePixel = 0
barBackground.ClipsDescendants = true
barBackground.Parent = panel

local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(1, 0)
barCorner.Parent = barBackground

local barFill = Instance.new("Frame")
barFill.Name = "CooldownProgress"
barFill.Size = UDim2.fromScale(1, 1)
barFill.BackgroundColor3 = Color3.fromRGB(111, 226, 157)
barFill.BorderSizePixel = 0
barFill.Parent = barBackground

local barFillCorner = Instance.new("UICorner")
barFillCorner.CornerRadius = UDim.new(1, 0)
barFillCorner.Parent = barFill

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
        -- In the staging area, retain normal Roblox jumping before the race.
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Jump = true
        end
        return
    end

    -- During the run, the server validates the jump and cooldown.
    raceInput:FireServer({ Jump = true })
end

panel.Activated:Connect(requestJump)

local lastReady = true
RunService.RenderStepped:Connect(function()
    local cooldown = player:GetAttribute("JumpCooldown")
    if typeof(cooldown) ~= "number" or cooldown <= 0 then
        cooldown = GameConfig.Race.JumpCooldown
    end

    -- Smoothly interpolate between the server's authoritative state packets.
    local remaining = math.max(0, lastServerRemaining - (os.clock() - lastServerUpdateAt))
    remaining = math.clamp(remaining, 0, cooldown)
    local progress = math.clamp(1 - (remaining / cooldown), 0, 1)
    local ready = remaining <= 0.03

    barFill.Size = UDim2.fromScale(progress, 1)

    if ready then
        status.Text = "PRONTO PARA PULAR"
        timer.Text = "OK"
        status.TextColor3 = Color3.fromRGB(111, 226, 157)
        timer.TextColor3 = Color3.fromRGB(111, 226, 157)
        barFill.BackgroundColor3 = Color3.fromRGB(111, 226, 157)
        accent.BackgroundColor3 = Color3.fromRGB(245, 190, 75)
        iconStroke.Color = Color3.fromRGB(245, 190, 75)
        keyHint.BackgroundColor3 = Color3.fromRGB(245, 190, 75)
    else
        status.Text = "RECARREGANDO"
        timer.Text = string.format("%.1fs", remaining)
        status.TextColor3 = Color3.fromRGB(255, 190, 102)
        timer.TextColor3 = Color3.fromRGB(255, 210, 150)
        barFill.BackgroundColor3 = Color3.fromRGB(255, 174, 82)
        accent.BackgroundColor3 = Color3.fromRGB(255, 174, 82)
        iconStroke.Color = Color3.fromRGB(255, 174, 82)
        keyHint.BackgroundColor3 = Color3.fromRGB(255, 205, 130)
    end

    if ready ~= lastReady then
        lastReady = ready
        panelStroke.Transparency = ready and 0.18 or 0.42
    end
end)
