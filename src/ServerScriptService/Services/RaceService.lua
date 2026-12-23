-- Server-authoritative runner movement.
-- Clients send only lateral input and a jump request; distance and progression
-- are measured and enforced by the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local NetworkNames = require(Shared:WaitForChild("NetworkNames"))

local RaceService = {}
local states = {}
local remotesFolder
local raceStateRemote
local raceInputRemote
local returnToSpawnRemote

local function getOrCreateRemote(name)
    local remote = remotesFolder:FindFirstChild(name)
    if not remote then
        remote = Instance.new("RemoteEvent")
        remote.Name = name
        remote.Parent = remotesFolder
    end
    return remote
end

local function calculateDuration(cheeseLevel)
    return GameConfig.Race.BaseRunDuration
        + cheeseLevel * GameConfig.Race.RunDurationPerCheeseLevel
end

local function getSpeedAtElapsed(startSpeed, elapsed)
    local stopDuration = GameConfig.Race.DecelerationDuration
    local elapsedTime = math.max(0, elapsed)

    if stopDuration <= 0 or elapsedTime >= stopDuration then
        return 0
    end

    -- Quadratic easing: speed loss becomes stronger as elapsed time increases.
    local progress = elapsedTime / stopDuration
    return math.max(0, startSpeed * (1 - progress * progress))
end

local function calculateMaxDistance(startSpeed, duration)
    local stopDuration = GameConfig.Race.DecelerationDuration
    if stopDuration <= 0 or startSpeed <= 0 or duration <= 0 then
        return 0
    end

    local movingTime = math.min(duration, stopDuration)

    -- Integral of speed = startSpeed * (1 - (t / stopDuration)^2).
    local totalDistance = startSpeed * (
        movingTime - (movingTime * movingTime * movingTime)
            / (3 * stopDuration * stopDuration)
    )

    return math.min(GameConfig.Race.FinishDistance, math.max(0, totalDistance))
end

local function resetRaceStateForRespawn(state)
    -- A new character gets a fresh attempt and must cross the start trigger again.
    -- Reset Finished as well as Active, otherwise Begin can reject every later run.
    state.Active = false
    state.Character = nil
    state.StartZ = nil
    state.Distance = 0
    state.Elapsed = 0
    state.Speed = state.StartSpeed
    state.MaxDistance = calculateMaxDistance(state.StartSpeed, state.Duration)
    state.Lateral = 0
    state.JumpRequested = false
    state.LastJumpAt = -math.huge
    state.LastJumpRequestAt = -math.huge
    state.LastInputAt = 0
    state.Finished = false
    state.ReturnAt = nil
    state.ReturnToken = (state.ReturnToken or 0) + 1
end

local function prepareCharacter(player, state)
    local character = player.Character
    if not character then return nil, nil end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return nil, nil end

    if state.Character ~= character then
        state.Character = character
        state.StartZ = root.Position.Z
        state.Distance = 0
        state.Elapsed = 0
        state.Finished = false
        state.LastJumpAt = -math.huge

        humanoid.AutoRotate = false
        humanoid.WalkSpeed = 0
        humanoid.UseJumpPower = true
        humanoid.JumpPower = 0

        -- Face down the track (+Z). Server ownership keeps the auto-run speed
        -- and lateral limits authoritative rather than client-controlled.
        root.CFrame = CFrame.lookAt(
            root.Position,
            root.Position + Vector3.new(0, 0, 1)
        )
        pcall(function()
            root:SetNetworkOwner(nil)
        end)
    end

    return humanoid, root
end

local function returnPlayerToSpawn(player, expectedCharacter, expectedToken)
    local state = states[player]
    if not state or not state.Finished or state.ReturnToken ~= expectedToken then
        return false
    end

    local character = player.Character
    if not character or (expectedCharacter and character ~= expectedCharacter) then
        return false
    end

    local track = workspace:FindFirstChild("CheeseRushTrack")
    local startingArea = track and track:FindFirstChild("StartingArea")
    local lobbySpawn = startingArea and startingArea:FindFirstChild("LobbySpawn")
    if not lobbySpawn or not lobbySpawn:IsA("BasePart") then
        warn("[CheeseRush] LobbySpawn is missing; cannot return the player.")
        return false
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.Health <= 0 then
        return false
    end

    -- Move the character safely above the lobby spawn and clear leftover momentum.
    root.CFrame = lobbySpawn.CFrame * CFrame.new(0, 4, 0)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero

    -- Restore normal lobby movement after the server-controlled race.
    humanoid.AutoRotate = true
    humanoid.WalkSpeed = 16
    humanoid.UseJumpPower = true
    humanoid.JumpPower = 50

    pcall(function()
        root:SetNetworkOwner(player)
    end)

    resetRaceStateForRespawn(state)
    return true
end

function RaceService.Init()
    remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
    if not remotesFolder then
        remotesFolder = Instance.new("Folder")
        remotesFolder.Name = "Remotes"
        remotesFolder.Parent = ReplicatedStorage
    end

    raceStateRemote = getOrCreateRemote(NetworkNames.RaceState)
    raceInputRemote = getOrCreateRemote(NetworkNames.RaceInput)
    returnToSpawnRemote = getOrCreateRemote(NetworkNames.ReturnToSpawn)

    returnToSpawnRemote.OnServerEvent:Connect(function(player)
        local state = states[player]
        if not state or not state.Finished then
            return
        end

        -- A player may skip the countdown, but the server validates the finished run.
        returnPlayerToSpawn(player, state.Character, state.ReturnToken)
    end)

    raceInputRemote.OnServerEvent:Connect(function(player, input)
        local state = states[player]
        if not state or not state.Active or state.Finished or typeof(input) ~= "table" then return end

        local now = os.clock()
        if now - state.LastInputAt < 0.02 then return end
        state.LastInputAt = now

        local lateral = input.Lateral
        if typeof(lateral) == "number" and lateral == lateral
            and lateral > -math.huge and lateral < math.huge then
            state.Lateral = math.clamp(lateral, -1, 1)
        end

        if input.Jump == true and now - state.LastJumpRequestAt >= 0.15 then
            state.JumpRequested = true
            state.LastJumpRequestAt = now
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        local state = states[player]
        if state and state.CharacterAddedConnection then
            state.CharacterAddedConnection:Disconnect()
        end
        states[player] = nil
    end)

    -- The player can explore the staging area first. Crossing the start trigger
    -- is the only way to begin the automatic run.
    task.spawn(function()
        local track = workspace:WaitForChild("CheeseRushTrack", 30)
        if not track then
            warn("[CheeseRush] Track was not created; start trigger was not connected.")
            return
        end

        local startingArea = track:WaitForChild("StartingArea", 30)
        if not startingArea then
            warn("[CheeseRush] StartingArea is missing.")
            return
        end

        local trigger = startingArea:WaitForChild("StartTrigger", 30)
        if not trigger or not trigger:IsA("BasePart") then
            warn("[CheeseRush] StartTrigger is missing or invalid.")
            return
        end

        trigger.Touched:Connect(function(hit)
            local character = hit:FindFirstAncestorOfClass("Model")
            if not character then return end

            local player = Players:GetPlayerFromCharacter(character)
            if player then
                RaceService.Begin(player)
            end
        end)
    end)

    local broadcastAccumulator = 0
    RunService.Heartbeat:Connect(function(dt)
        for player, state in pairs(states) do
            if player.Parent == Players
                and state.Character
                and state.Character ~= player.Character then
                -- Fallback if the character changes before CharacterAdded is processed.
                resetRaceStateForRespawn(state)
            end

            if player.Parent == Players and state.Active then
                local humanoid, root = prepareCharacter(player, state)

                if humanoid and root and humanoid.Health > 0 then
                    if not state.Finished then
                        state.Elapsed += dt
                        state.Speed = getSpeedAtElapsed(state.StartSpeed, state.Elapsed)

                        local currentVelocity = root.AssemblyLinearVelocity
                        local lateralVelocity = state.Lateral * GameConfig.Race.LateralSpeed

                        -- Invisible track walls are the physical boundary. These
                        -- checks also prevent the controller from pushing outward
                        -- once the character reaches either edge.
                        local halfWidth = GameConfig.Race.TrackWidth / 2 - 2
                        if root.Position.X <= -halfWidth and lateralVelocity < 0 then
                            lateralVelocity = 0
                        elseif root.Position.X >= halfWidth and lateralVelocity > 0 then
                            lateralVelocity = 0
                        end

                        local verticalVelocity = currentVelocity.Y
                        if state.JumpRequested then
                            if humanoid.FloorMaterial ~= Enum.Material.Air
                                and os.clock() - state.LastJumpAt >= GameConfig.Race.JumpCooldown then
                                verticalVelocity = GameConfig.Race.JumpPower
                                state.LastJumpAt = os.clock()
                                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                            end
                            state.JumpRequested = false
                        end

                        root.AssemblyLinearVelocity = Vector3.new(
                            lateralVelocity,
                            verticalVelocity,
                            state.Speed
                        )

                        state.Distance = math.max(
                            state.Distance,
                            math.max(0, root.Position.Z - state.StartZ)
                        )

                        if state.Distance >= state.MaxDistance
                            or state.Elapsed >= GameConfig.Race.DecelerationDuration
                            or state.Elapsed >= state.Duration then
                            state.Distance = math.min(state.Distance, state.MaxDistance)
                            if state.Elapsed >= GameConfig.Race.DecelerationDuration then
                                state.Elapsed = GameConfig.Race.DecelerationDuration
                            end
                            state.Speed = 0
                            state.Finished = true
                            state.Lateral = 0
                            local finishVelocity = root.AssemblyLinearVelocity
                            root.AssemblyLinearVelocity = Vector3.new(0, finishVelocity.Y, 0)

                            -- Start a five-second server-side return countdown once.
                            state.ReturnAt = os.clock() + 5
                            state.ReturnToken = (state.ReturnToken or 0) + 1
                            local expectedCharacter = state.Character
                            local expectedToken = state.ReturnToken
                            task.delay(5, function()
                                returnPlayerToSpawn(player, expectedCharacter, expectedToken)
                            end)
                        end
                    else
                        local finishVelocity = root.AssemblyLinearVelocity
                        root.AssemblyLinearVelocity = Vector3.new(0, finishVelocity.Y, 0)
                    end
                end
            end
        end

        broadcastAccumulator += dt
        if broadcastAccumulator >= 0.1 then
            broadcastAccumulator = 0
            for player, state in pairs(states) do
                if player.Parent == Players then
                    raceStateRemote:FireClient(player, {
                        Distance = state.Distance,
                        Speed = state.Speed,
                        Lateral = state.Lateral,
                        Finished = state.Finished,
                        MaxDistance = state.MaxDistance,
                        Duration = state.Duration,
                        Elapsed = state.Elapsed,
                        CheeseLevel = state.CheeseLevel,
                        StartSpeed = state.StartSpeed,
                        MinSpeed = GameConfig.Race.MinRunSpeed,
                        JumpCooldown = GameConfig.Race.JumpCooldown,
                        JumpCooldownRemaining = math.max(
                            0,
                            GameConfig.Race.JumpCooldown - (os.clock() - state.LastJumpAt)
                        ),
                        Active = state.Active,
                        ReturnCountdown = state.ReturnAt
                            and math.max(0, state.ReturnAt - os.clock()) or 0,
                    })
                end
            end
        end
    end)
end

function RaceService.Start(player, speed, cheeseLevel)
    cheeseLevel = math.max(0, math.floor(cheeseLevel or 0))
    speed = math.clamp(speed, GameConfig.Race.BaseSpeed, GameConfig.Race.MaxSpeed)
    local duration = calculateDuration(cheeseLevel)

    local previousState = states[player]
    if previousState and previousState.CharacterAddedConnection then
        previousState.CharacterAddedConnection:Disconnect()
    end

    local state = {
        Distance = 0,
        Active = false,
        StartSpeed = speed,
        Speed = speed,
        CheeseLevel = cheeseLevel,
        Duration = duration,
        MaxDistance = calculateMaxDistance(speed, duration),
        Elapsed = 0,
        Lateral = 0,
        JumpRequested = false,
        LastJumpAt = -math.huge,
        LastJumpRequestAt = -math.huge,
        LastInputAt = 0,
        Finished = false,
        Character = nil,
        StartZ = nil,
        CharacterAddedConnection = nil,
        ReturnAt = nil,
        ReturnToken = 0,
    }
    states[player] = state

    state.CharacterAddedConnection = player.CharacterAdded:Connect(function()
        resetRaceStateForRespawn(state)
    end)
end

function RaceService.Begin(player)
    local state = states[player]
    if not state or state.Active or state.Finished then
        return false
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or not root or humanoid.Health <= 0 then
        return false
    end

    state.Active = true
    state.Character = nil
    state.StartZ = nil
    state.Distance = 0
    state.Elapsed = 0
    state.Speed = state.StartSpeed
    state.MaxDistance = calculateMaxDistance(state.StartSpeed, state.Duration)
    state.Lateral = 0
    state.JumpRequested = false
    state.LastJumpAt = -math.huge
    state.LastJumpRequestAt = -math.huge
    state.LastInputAt = 0
    state.Finished = false
    state.ReturnAt = nil
    state.ReturnToken = (state.ReturnToken or 0) + 1
    return true
end

function RaceService.SetSpeed(player, speed)
    local state = states[player]
    if not state or typeof(speed) ~= "number" then return false end

    state.StartSpeed = math.clamp(speed, GameConfig.Race.BaseSpeed, GameConfig.Race.MaxSpeed)
    state.Speed = getSpeedAtElapsed(state.StartSpeed, state.Elapsed)
    state.MaxDistance = calculateMaxDistance(state.StartSpeed, state.Duration)
    return true
end

function RaceService.SetCheeseLevel(player, cheeseLevel)
    local state = states[player]
    if not state or typeof(cheeseLevel) ~= "number" then return false end

    state.CheeseLevel = math.max(0, math.floor(cheeseLevel))
    state.Duration = calculateDuration(state.CheeseLevel)
    state.MaxDistance = calculateMaxDistance(state.StartSpeed, state.Duration)
    return true
end

function RaceService.GetState(player)
    return states[player]
end

return RaceService
