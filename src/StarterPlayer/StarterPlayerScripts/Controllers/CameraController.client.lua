-- Keep Roblox's default camera controls enabled during both lobby and race.
-- No custom CFrame or MouseBehavior is forced here, so orbit, zoom and Shift Lock
-- remain controlled by Roblox's standard camera module.
local Players = game:GetService("Players")

local player = Players.LocalPlayer

local function applyCameraToCharacter(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
        or character:WaitForChild("Humanoid", 10)

    local camera = workspace.CurrentCamera
    if not camera or not humanoid then
        return
    end

    camera.CameraType = Enum.CameraType.Custom
    camera.CameraSubject = humanoid
end

local function refreshCurrentCamera()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end

    camera.CameraType = Enum.CameraType.Custom

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        camera.CameraSubject = humanoid
    end
end

player.CharacterAdded:Connect(function(character)
    task.defer(applyCameraToCharacter, character)
end)

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(refreshCurrentCamera)

if player.Character then
    task.defer(applyCameraToCharacter, player.Character)
else
    refreshCurrentCamera()
end
