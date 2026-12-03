-- BZHUB GUI-only module revision 76
local GameModule = {}

function GameModule.Register(api)
    api.AddCategory("Automation", "AUTOMATION", function(page)
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local TweenService = game:GetService("TweenService")
        local UserInputService = game:GetService("UserInputService")
        local player = Players.LocalPlayer
        local playerGui = player:WaitForChild("PlayerGui")
        local accent = Color3.fromRGB(91, 190, 255)
        local panelColor = Color3.fromRGB(16, 21, 32)
        local cardColor = Color3.fromRGB(23, 31, 45)
        local textColor = Color3.fromRGB(235, 240, 250)
        local mutedColor = Color3.fromRGB(145, 155, 170)
        local borderColor = Color3.fromRGB(61, 79, 104)

        local function make(className, properties, parent)
            local object = Instance.new(className)
            for key, value in pairs(properties) do
                object[key] = value
            end
            object.Parent = parent
            return object
        end

        local function corner(object, radius)
            make("UICorner", {CornerRadius = UDim.new(0, radius)}, object)
        end

        local function outline(object, transparency)
            return make("UIStroke", {
                Color = borderColor,
                Transparency = transparency or 0.25,
                Thickness = 1
            }, object)
        end

        local function makeLabel(parent, name, value, position, size, fontSize, color, bold)
            return make("TextLabel", {
                Name = name,
                BackgroundTransparency = 1,
                Position = position,
                Size = size,
                Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
                Text = value,
                TextColor3 = color or textColor,
                TextSize = fontSize,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center
            }, parent)
        end

        local oldPicker = playerGui:FindFirstChild("BZHUB_WorldPicker")
        if oldPicker then oldPicker:Destroy() end

        local card = make("Frame", {
            Name = "AutoFarmCard",
            Position = UDim2.fromOffset(18, 18),
            Size = UDim2.new(1, -36, 0, 280),
            BackgroundColor3 = panelColor,
            BorderSizePixel = 0,
            ClipsDescendants = true
        }, page)
        corner(card, 12)
        outline(card, 0.18)

        local mainToggle = make("TextButton", {
            Name = "AutoFarmToggle",
            Position = UDim2.fromOffset(14, 13),
            Size = UDim2.new(1, -28, 0, 44),
            BackgroundColor3 = cardColor,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 10
        }, card)
        corner(mainToggle, 9)
        outline(mainToggle, 0.35)
        for _, child in ipairs(mainToggle:GetDescendants()) do
            if child:IsA("GuiObject") then child.ZIndex = 11 end
        end

        makeLabel(mainToggle, "ToggleTitle", "AUTO FARM WINS",
            UDim2.fromOffset(13, 0), UDim2.new(1, -75, 1, 0), 13, textColor, true)

        local mainState = make("TextLabel", {
            Name = "ToggleState",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -13, 0.5, 0),
            Size = UDim2.fromOffset(48, 22),
            BackgroundColor3 = Color3.fromRGB(65, 70, 80),
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            Text = "OFF",
            TextColor3 = textColor,
            TextSize = 10
        }, mainToggle)
        corner(mainState, 7)

        local unfinishedNotice = makeLabel(card, "UnfinishedNotice", "THIS GAME'S SCRIPT IS CURRENTLY UNFINISHED.",
            UDim2.fromOffset(15, 54), UDim2.new(1, -30, 0, 28), 12, Color3.fromRGB(255, 75, 75), true)
        unfinishedNotice.TextXAlignment = Enum.TextXAlignment.Center
        unfinishedNotice.TextWrapped = true

        local options = make("Frame", {
            Name = "FarmOptions",
            Position = UDim2.fromOffset(14, 88),
            Size = UDim2.new(1, -28, 0, 130),
            BackgroundTransparency = 1
        }, card)

        local speedRow = make("Frame", {
            Name = "SpeedBoostRow",
            Size = UDim2.new(1, -138, 0, 88),
            BackgroundColor3 = cardColor,
            BorderSizePixel = 0
        }, options)
        corner(speedRow, 9)

        makeLabel(speedRow, "SpeedBoostTitle", "SPEED BOOST",
            UDim2.fromOffset(12, 7), UDim2.new(1, -145, 0, 20), 12, textColor, true)
        makeLabel(speedRow, "SpeedBoostHint", "Additional movement speed",
            UDim2.fromOffset(12, 22), UDim2.new(1, -145, 0, 17), 10, mutedColor, false)

        local worldButton = make("TextButton", {
            Name = "WorldSelector",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.fromOffset(126, 88),
            BackgroundColor3 = Color3.fromRGB(35, 58, 82),
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Font = Enum.Font.GothamSemibold,
            Text = "SELECT WORLD  v",
            TextColor3 = textColor,
            TextSize = 11,
            TextWrapped = true
        }, options)
        corner(worldButton, 7)
        outline(worldButton, 0.4)

        local sliderTrack = make("Frame", {
            Name = "SpeedTrack",
            Position = UDim2.fromOffset(12, 62),
            Size = UDim2.new(1, -24, 0, 6),
            BackgroundColor3 = Color3.fromRGB(49, 57, 71),
            BorderSizePixel = 0
        }, speedRow)
        corner(sliderTrack, 5)

        local sliderFill = make("Frame", {
            Name = "SpeedFill",
            Size = UDim2.new(0, 0, 1, 0),
            BackgroundColor3 = accent,
            BorderSizePixel = 0
        }, sliderTrack)
        corner(sliderFill, 5)

        local sliderKnob = make("Frame", {
            Name = "SpeedKnob",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(13, 13),
            BackgroundColor3 = Color3.fromRGB(245, 248, 255),
            BorderSizePixel = 0
        }, sliderTrack)
        corner(sliderKnob, 10)

        local speedValue = makeLabel(speedRow, "SpeedValue", "5x",
            UDim2.new(1, -66, 0, 22), UDim2.fromOffset(54, 20), 11, accent, true)
        speedValue.TextXAlignment = Enum.TextXAlignment.Right

        local status = makeLabel(options, "FarmStatus", "Farm is OFF.",
            UDim2.fromOffset(3, 104), UDim2.new(1, -6, 0, 22), 10, mutedColor, false)

        -- Shared fixed info window: warning mode or live farm telemetry.
        local oldInfoGui = playerGui:FindFirstChild("BZHUB_InfoWindow")
        if oldInfoGui then oldInfoGui:Destroy() end
        local infoGui, infoPanel, infoTitle, infoDetail, infoPercent, progressFill
        local infoSequence = 0

        local function ensureInfoWindow()
            if infoGui and infoGui.Parent then return end
            infoGui = make("ScreenGui", {
                Name = "BZHUB_InfoWindow", ResetOnSpawn = false,
                IgnoreGuiInset = true, DisplayOrder = 10030,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            }, playerGui)
            infoPanel = make("Frame", {
                Name = "InfoPanel", AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -18, 0, 18),
                Size = UDim2.fromOffset(360, 154),
                BackgroundColor3 = Color3.fromRGB(12, 19, 29),
                BorderSizePixel = 0
            }, infoGui)
            corner(infoPanel, 13)
            local edge = outline(infoPanel, 0.08)
            edge.Color = accent
            edge.Thickness = 1.5
            makeLabel(infoPanel, "InfoBrand", "BZHUB  /  AUTO FARM",
                UDim2.fromOffset(16, 10), UDim2.new(1, -32, 0, 18), 10, accent, true)
            infoTitle = makeLabel(infoPanel, "InfoTitle", "INITIALIZING",
                UDim2.fromOffset(16, 34), UDim2.new(1, -32, 0, 26), 16,
                Color3.fromRGB(245, 248, 255), true)
            infoDetail = makeLabel(infoPanel, "InfoDetail", "Preparing route...",
                UDim2.fromOffset(16, 64), UDim2.new(1, -32, 0, 35), 11,
                Color3.fromRGB(180, 194, 212), false)
            local track = make("Frame", {
                Name = "ProgressTrack", Position = UDim2.fromOffset(16, 111),
                Size = UDim2.new(1, -32, 0, 9),
                BackgroundColor3 = Color3.fromRGB(35, 45, 59),
                BorderSizePixel = 0
            }, infoPanel)
            corner(track, 6)
            progressFill = make("Frame", {
                Name = "ProgressFill", Size = UDim2.new(0, 0, 1, 0),
                BackgroundColor3 = accent, BorderSizePixel = 0
            }, track)
            corner(progressFill, 6)
            infoPercent = makeLabel(infoPanel, "ProgressPercent", "0%",
                UDim2.new(1, -52, 0, 126), UDim2.fromOffset(36, 16), 10,
                Color3.fromRGB(220, 230, 242), true)
            infoPercent.TextXAlignment = Enum.TextXAlignment.Right
        end

        local function setInfo(title, detail, percent, mode)
            ensureInfoWindow()
            infoSequence += 1
            infoTitle.Text = title or "AUTO FARM"
            infoDetail.Text = detail or ""
            local value = math.clamp(tonumber(percent) or 0, 0, 100)
            infoPercent.Text = string.format("%d%%", math.floor(value + 0.5))
            progressFill.Size = UDim2.new(value / 100, 0, 1, 0)
            if mode == "warning" then
                infoPanel.BackgroundColor3 = Color3.fromRGB(65, 17, 25)
                infoTitle.TextColor3 = Color3.fromRGB(255, 220, 220)
            else
                infoPanel.BackgroundColor3 = Color3.fromRGB(12, 19, 29)
                infoTitle.TextColor3 = Color3.fromRGB(245, 248, 255)
            end
        end

        local function showUnsupportedWarning()
            setInfo("STAGE NOT SUPPORTED",
                "World 1 / Win: 1, 3, 10, 20 and 50 are currently supported.", 0, "warning")
            local thisSequence = infoSequence
            task.delay(5, function()
                if infoSequence == thisSequence and infoGui and infoGui.Parent then
                    infoGui:Destroy()
                    infoGui, infoPanel, infoTitle, infoDetail, infoPercent, progressFill = nil, nil, nil, nil, nil, nil
                end
            end)
        end

        local function clearInfoWindow()
            infoSequence += 1
            if infoGui and infoGui.Parent then infoGui:Destroy() end
            infoGui, infoPanel, infoTitle, infoDetail, infoPercent, progressFill = nil, nil, nil, nil, nil, nil
        end

        local originalCardPosition = card.Position
        local originalCardColor = card.BackgroundColor3
        local originalToggleColor = mainToggle.BackgroundColor3
        local cardWarningSequence = 0
        local function showWorldWarning()
            cardWarningSequence += 1
            local sequence = cardWarningSequence
            task.spawn(function()
                local red = Color3.fromRGB(145, 35, 45)
                TweenService:Create(card, TweenInfo.new(0.12), {BackgroundColor3 = red}):Play()
                TweenService:Create(mainToggle, TweenInfo.new(0.12), {BackgroundColor3 = red}):Play()
                for _, offset in ipairs({-7, 7, -5, 5, -2, 2, 0}) do
                    if sequence ~= cardWarningSequence then return end
                    local shake = TweenService:Create(card,
                        TweenInfo.new(0.045, Enum.EasingStyle.Linear),
                        {Position = originalCardPosition + UDim2.fromOffset(offset, 0)})
                    shake:Play()
                    shake.Completed:Wait()
                end
                if sequence ~= cardWarningSequence then return end
                TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
                    BackgroundColor3 = originalCardColor, Position = originalCardPosition
                }):Play()
                TweenService:Create(mainToggle, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
                    BackgroundColor3 = originalToggleColor
                }):Play()
            end)
        end


        -- Auto Farm Wins route
        local farmEnabled = false
        local speedBoost = 60
        local stage3SpeedMode = false
        local cachedHumanoid = nil
        local baseWalkSpeed = nil
        local selectedWorld = nil
        local draggingSlider = false
        local mouse = player:GetMouse()
        local previousMouseIcon = mouse.Icon
        local sliderHovering = false
        local farmSession = 0

        -- Local-only position lock. This does not alter server ownership or remotes.
        local freezeEnabled = false
        local frozenRoot = nil
        local frozenOriginalAnchored = false
        local freezeGui = make("ScreenGui", {
            Name = "BZHUB_FreezeControl",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 10040,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        }, playerGui)
        local freezeButton = make("TextButton", {
            Name = "FreezePositionToggle",
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -18, 1, -72),
            Size = UDim2.fromOffset(164, 38),
            BackgroundColor3 = Color3.fromRGB(34, 43, 56),
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Font = Enum.Font.GothamBold,
            Text = "FREEZE POSITION: OFF",
            TextColor3 = textColor,
            TextSize = 11,
            ZIndex = 50
        }, freezeGui)
        corner(freezeButton, 9)
        outline(freezeButton, 0.2)

        local function setFreezeEnabled(enabled)
            if enabled then
                if farmEnabled then
                    status.Text = "Turn Auto Farm off before freezing your position."
                    return
                end
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if not root or not root:IsA("BasePart") then
                    status.Text = "Freeze unavailable: character root not found."
                    return
                end
                frozenRoot = root
                frozenOriginalAnchored = root.Anchored
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                root.Anchored = true
                freezeEnabled = true
            else
                if frozenRoot and frozenRoot.Parent then
                    frozenRoot.Anchored = frozenOriginalAnchored
                    if not frozenOriginalAnchored then
                        frozenRoot.AssemblyLinearVelocity = Vector3.zero
                        frozenRoot.AssemblyAngularVelocity = Vector3.zero
                    end
                end
                frozenRoot = nil
                freezeEnabled = false
            end
            freezeButton.Text = freezeEnabled and "FREEZE POSITION: ON" or "FREEZE POSITION: OFF"
            freezeButton.BackgroundColor3 = freezeEnabled
                and Color3.fromRGB(30, 105, 82)
                or Color3.fromRGB(34, 43, 56)
        end

        freezeButton.MouseButton1Click:Connect(function()
            setFreezeEnabled(not freezeEnabled)
        end)

        local freezeCharacterRemoving = player.CharacterRemoving:Connect(function(character)
            if frozenRoot and frozenRoot:IsDescendantOf(character) then
                setFreezeEnabled(false)
            end
        end)

        local function stopFarm()
            farmSession += 1
            stage3SpeedMode = false

            -- Cancel the current movement immediately when the GUI is switched OFF.
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if humanoid and root then
                humanoid:Move(Vector3.zero, false)
                humanoid:MoveTo(root.Position)
                local velocity = root.AssemblyLinearVelocity
                root.AssemblyLinearVelocity = Vector3.new(0, velocity.Y, 0)
                if cachedHumanoid == humanoid and baseWalkSpeed then
                    humanoid.WalkSpeed = baseWalkSpeed
                end
            end
        end

        local function startFarm()
            farmSession += 1
            local mySession = farmSession

            local function running()
                return farmEnabled and farmSession == mySession
            end

            task.spawn(function()
                local wins = player:WaitForChild("leaderstats"):WaitForChild("Wins")
                local spawnPart = workspace:WaitForChild("SpawnLocation")
                local structure = workspace:WaitForChild("Structure")
                local stage2 = structure:WaitForChild("Stage2")
                local isStage2Farm = selectedWorld == "[ World 1 ] Win: 3"
                local isStage5Farm = selectedWorld == "[ World 1 ] Win: 50"
                local isStage3Farm = selectedWorld == "[ World 1 ] Win: 10" or selectedWorld == "[ World 1 ] Win: 20" or isStage5Farm
                local isStage4Farm = selectedWorld == "[ World 1 ] Win: 20" or isStage5Farm
                local stageGate = stage2:WaitForChild("TransparentWallStage2")
                local safeGate = structure:WaitForChild("Stage1"):WaitForChild("TransparentWallSafeZone1")
                local stage3Gate = isStage3Farm and structure:WaitForChild("Stage3"):WaitForChild("TransparentWallStage3") or nil
                local winBlock = isStage5Farm
                    and structure:WaitForChild("Stage6"):WaitForChild("WinBlock5")
                    or (isStage4Farm
                    and structure:WaitForChild("Stage5"):WaitForChild("WinBlock4"))
                    or (isStage3Farm
                        and structure:WaitForChild("Stage4"):WaitForChild("WinBlock3")
                        or (isStage2Farm
                            and structure:WaitForChild("Stage3"):WaitForChild("WinBlock2")
                            or stage2:WaitForChild("WinBlock1")))

                local function positionOf(object)
                    if object:IsA("BasePart") then return object.Position end
                    return object:GetPivot().Position
                end

                local winPos = positionOf(winBlock)
                local spawnPos = spawnPart.Position
                local winBlockReached = false

                local function getCharacter()
                    local character = player.Character or player.CharacterAdded:Wait()
                    local humanoid = character:WaitForChild("Humanoid")
                    local root = character:WaitForChild("HumanoidRootPart")
                    return character, humanoid, root
                end

                local function moveToXZ(targetX, targetZ, oldWins, targetLabel, speedCap, avoidSnap, continuous, jumpAtStart, infiniteJump, minimumSpeed)
                    local started = os.clock()
                    local didJump = false
                    local nextInfiniteJumpAt = 0
                    local jumpsInCycle = 0
                    local startRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                    local initialDistance = startRoot and (Vector2.new(targetX, targetZ) - Vector2.new(startRoot.Position.X, startRoot.Position.Z)).Magnitude or 0
                    targetLabel = targetLabel or "destination"
                    local maxSpeed = 0
                    local lastMove = 0

                    local function hardStop(humanoid, root)
                        -- Cancel the active MoveTo and remove momentum immediately.
                        humanoid:Move(Vector3.zero, false)
                        humanoid:MoveTo(root.Position)
                        humanoid.WalkSpeed = 0

                        -- Correct only the final high-speed frame displacement so
                        -- the character cannot coast past the waypoint into Stage 2.
                        if not avoidSnap then
                            local current = root.CFrame
                            root.CFrame = CFrame.new(targetX, current.Position.Y, targetZ) * (current - current.Position)
                        end
                        for _ = 1, 3 do
                            if not running() or not root.Parent then break end
                            root.AssemblyLinearVelocity = Vector3.zero
                            root.AssemblyAngularVelocity = Vector3.zero
                            RunService.Heartbeat:Wait()
                        end
                    end

                    while running() do
                        if oldWins and wins.Value > oldWins then return "WIN" end

                        local character = player.Character
                        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                        local root = character and character:FindFirstChild("HumanoidRootPart")
                        if not humanoid or not root or humanoid.Health <= 0 then
                            return false
                        end

                        local dx = targetX - root.Position.X
                        local dz = targetZ - root.Position.Z
                        local distance = math.sqrt(dx * dx + dz * dz)
                        local progress = initialDistance > 0.01 and ((initialDistance - distance) / initialDistance * 100) or 100
                        setInfo("MOVING TO " .. string.upper(targetLabel), string.format("Distance remaining: %.1f studs", distance), progress)

                        -- Apply the selected additive speed immediately, without acceleration tweening.
                        if cachedHumanoid ~= humanoid then
                            cachedHumanoid = humanoid
                            baseWalkSpeed = humanoid.WalkSpeed
                        end
                        maxSpeed = stage3SpeedMode and 140 or ((baseWalkSpeed or humanoid.WalkSpeed) + speedBoost)
                        if speedCap then maxSpeed = math.min(maxSpeed, speedCap) end
                        if minimumSpeed then maxSpeed = math.max(maxSpeed, minimumSpeed) end
                        humanoid.WalkSpeed = maxSpeed
                        if jumpAtStart and not didJump then
                            -- Start the jump immediately at the requested launch point.
                            humanoid.Jump = true
                            didJump = true
                        end
                        if infiniteJump and jumpsInCycle < 4 then
                            -- Perform exactly four jump pulses, then continue to Stage 5.
                            if jumpsInCycle == 0
                                or os.clock() >= nextInfiniteJumpAt then
                                humanoid.Jump = true
                                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                                root.AssemblyLinearVelocity = Vector3.new(
                                    root.AssemblyLinearVelocity.X, 30, root.AssemblyLinearVelocity.Z
                                )
                                jumpsInCycle = jumpsInCycle + 1
                                nextInfiniteJumpAt = os.clock() + 0.22
                            end
                        end

                        -- Bypass gradual humanoid acceleration: apply full horizontal
                        -- velocity toward the current waypoint immediately.
                        if distance > 0.001 then
                            local direction = Vector3.new(dx / distance, 0, dz / distance)
                            humanoid:Move(direction, false)
                            local velocity = root.AssemblyLinearVelocity
                            local horizontalSpeed = maxSpeed
                            if infiniteJump and distance < 12 then
                                horizontalSpeed = math.min(maxSpeed, math.max(10, distance * 7))
                            end
                            root.AssemblyLinearVelocity = Vector3.new(
                                direction.X * horizontalSpeed,
                                velocity.Y,
                                direction.Z * horizontalSpeed
                            )
                        end

                        local stopRadius = infiniteJump and 0.65 or math.max(1.5, maxSpeed / 60 * 1.35)
                        if distance <= stopRadius then
                            if continuous then return true end
                            hardStop(humanoid, root)
                            setInfo("ARRIVED", "WinBlock reached. Movement is locked until reset.", 100)

                            -- Once the character reaches a WinBlock, never issue
                            -- another movement command before the character resets.
                            if oldWins and string.find(string.lower(targetLabel), "win", 1, true) then
                                winBlockReached = true
                                local confirmUntil = os.clock() + 1
                                while running() do
                                    if wins.Value > oldWins then
                                        return "WIN"
                                    end
                                    root.AssemblyLinearVelocity = Vector3.zero
                                    root.AssemblyAngularVelocity = Vector3.zero
                                    humanoid:Move(Vector3.zero, false)
                                    humanoid:MoveTo(root.Position)
                                    if os.clock() >= confirmUntil then
                                        return "WINBLOCK_LOCKED"
                                    end
                                    RunService.Heartbeat:Wait()
                                end
                                return false
                            end
                            return true
                        end

                        if os.clock() - lastMove >= 0.03 then
                            humanoid:MoveTo(Vector3.new(targetX, root.Position.Y, targetZ))
                            lastMove = os.clock()
                        end

                        if os.clock() - started > 45 then
                            hardStop(humanoid, root)
                            return false
                        end
                        RunService.Heartbeat:Wait()
                    end
                    return false
                end
                local function stage2Route(before, stopAtSafeGate)
                    local gateCF = stageGate.CFrame
                    local gatePos = stageGate.Position
                    local approach = gatePos - gateCF.LookVector * 3
                    setInfo("STAGE 2", "Moving to 3 studs behind the Stage 2 gate.", 0)
                    if not moveToXZ(approach.X, approach.Z, before, "Stage 2 gate approach") then return false end
                    if not running() or wins.Value > before then return wins.Value > before end

                    setInfo("STAGE 2", "Pausing for 0.30 seconds before crossing.", 100)
                    task.wait(0.30)
                    if not running() or wins.Value > before then return wins.Value > before end

                    local afterGate = gatePos + gateCF.LookVector * 5
                    setInfo("STAGE 2", "Crossing the gate and moving 5 studs forward.", 0)
                    if not moveToXZ(afterGate.X, afterGate.Z, before, "through Stage 2 gate") then return false end
                    if not running() or wins.Value > before then return wins.Value > before end

                    -- First leg cuts diagonally to the left; second leg turns diagonally
                    -- back toward the Safe Zone gate instead of continuing straight.
                    local safeCF = safeGate.CFrame
                    local safeTarget = safeGate.Position + safeCF.LookVector * 5

                    local routeForward = Vector3.new(
                        safeTarget.X - afterGate.X, 0, safeTarget.Z - afterGate.Z
                    )
                    if routeForward.Magnitude < 0.001 then return false end
                    routeForward = routeForward.Unit

                    local left = Vector3.new(-gateCF.RightVector.X, 0, -gateCF.RightVector.Z)
                    if left.Magnitude < 0.001 then return false end
                    left = left.Unit

                    local totalDistance = (Vector2.new(safeTarget.X, safeTarget.Z) - Vector2.new(afterGate.X, afterGate.Z)).Magnitude
                    local halfDistance = totalDistance / 2
                    local firstLegTarget = afterGate
                        + routeForward * (halfDistance / math.sqrt(2))
                        + left * (halfDistance / math.sqrt(2))

                    setInfo("STAGE 2", string.format("First half: diagonal left for %.1f studs.", halfDistance), 0)
                    if not moveToXZ(firstLegTarget.X, firstLegTarget.Z, before, "left diagonal") then return false end
                    if not running() or wins.Value > before then return wins.Value > before end

                    local secondDistance = (Vector2.new(safeTarget.X, safeTarget.Z) - Vector2.new(firstLegTarget.X, firstLegTarget.Z)).Magnitude
                    setInfo("STAGE 2", string.format("Second half: diagonal toward the gate for %.1f studs.", secondDistance), 50)
                    if not moveToXZ(safeTarget.X, safeTarget.Z, before, "diagonal toward Safe Zone gate") then return false end
                    if not running() or wins.Value > before then return wins.Value > before end

                    if stopAtSafeGate then
                        setInfo("STAGE 2 COMPLETE", "Safe Zone crossed. Continuing toward Stage 3.", 100)
                        return running() and wins.Value <= before
                    end

                    setInfo("GOING TO +3 WIN", "Moving to Stage 3 WinBlock2.", 0)
                    local result = moveToXZ(winPos.X, winPos.Z, before, "+3 Win block")
                    return result == "WIN" or wins.Value > before
                end

                local function stage3Route(before)
                    -- Fixed staging point immediately before the Stage 3 gate.
                    -- The movement helper follows X/Z and preserves the character's current Y.
                    local gateApproach = Vector3.new(24.8559475, 5.9927702, 526.6651)
                    setInfo("STAGE 3", "Moving to the specified staging point before TransparentWallStage3.", 0)
                    if not moveToXZ(gateApproach.X, gateApproach.Z, before, "Stage 3 gate approach") then return false end
                    if not running() or wins.Value > before then return wins.Value > before end

                    local pointA = Vector3.new(18.4403706, 6.57207966, 528.486938)
                    local pointB = Vector3.new(19.6395149, 74.4405289, 747.035706)
                    setInfo("STAGE 3", "Following the straight line between the two specified coordinates.", 0)
                    if not moveToXZ(pointA.X, pointA.Z, before, "Stage 3 route point A", nil, true) then return false end
                    if not running() or wins.Value > before then return wins.Value > before end
                    if not moveToXZ(pointB.X, pointB.Z, before, "Stage 3 route point B", nil, true) then return false end
                    if not running() or wins.Value > before then return wins.Value > before end

                    local treadmillRoot = workspace:WaitForChild("Treadmill")
                    local treadmill = treadmillRoot:GetChildren()[9]:GetChildren()[12]
                    local treadmillPos = positionOf(treadmill)
                    setInfo("GOING TO TREADMILL", "Moving to the Stage 3 treadmill.", 0)
                    if not moveToXZ(treadmillPos.X, treadmillPos.Z, before, "Stage 3 treadmill", nil, true) then return false end
                    if not running() or wins.Value > before then return wins.Value > before end

                    -- +10 ends on Stage 4 WinBlock3. Do not step onto it while
                    -- farming +20: that block would award the wrong win.
                    if not isStage4Farm then
                        setInfo("GOING TO +10 WIN", "Moving to Stage 4 WinBlock3.", 95)
                        local result = moveToXZ(winPos.X, winPos.Z, before, "+10 Win block")
                        return result == "WIN" or wins.Value > before
                    end

                    -- For +20, bypass Stage 4 WinBlock3 entirely and head
                    -- directly from the Stage 3 treadmill to the first keycap.
                    -- Ordered keycap centers supplied by the user (not Explorer order).
                    local launchPoints = {
                        Vector3.new(1.50269365, 74.9521561, 785.673584),
                        Vector3.new(1.50303125, 74.9521561, 870.428955),
                    }

                    for index, point in ipairs(launchPoints) do
                        if not running() or wins.Value > before then return wins.Value > before end
                        setInfo("STAGE 4", "Moving to jump launch point " .. index .. " of 2.", (index - 1) / 8 * 100)
                        if not moveToXZ(point.X, point.Z, before, "Stage 4 launch point " .. index, 140, true, true, false) then
                            return false
                        end
                    end

                    -- From the second point, jump continuously in the direction
                    -- of the final keycap. Intermediate keycap calculations are skipped.
                    local finalKeycap = Vector3.new(1.50303125, 74.9521561, 1058.6134)
                    setInfo("STAGE 4", "Infinite-jumping directly to the final keycap.", 75)
                    if not moveToXZ(finalKeycap.X, finalKeycap.Z, before, "Final Stage 4 keycap", 140, false, true, true, true) then
                        return false
                    end

                    -- Force-reset the reduced-speed mode before leaving the keycaps.
                    -- The Stage 4 treadmill approach gets a 1000-speed minimum so
                    -- no stale 140-speed mode or cached WalkSpeed can slow this leg.
                    stage3SpeedMode = false

                    local stage4Treadmill = workspace:WaitForChild("Treadmill"):GetChildren()[15]:GetChildren()[13]
                    local stage4TreadmillPos = positionOf(stage4Treadmill)
                    setInfo("STAGE 4", "Sprinting to the Stage 4 treadmill at extreme speed.", 90)
                    if not moveToXZ(stage4TreadmillPos.X, stage4TreadmillPos.Z, before, "Stage 4 treadmill", nil, true, true, true, false, 1000) then
                        return false
                    end
                    if not running() or wins.Value > before then return wins.Value > before end

                    if not isStage5Farm then
                        setInfo("GOING TO +20 WIN", "Moving to Stage 5 WinBlock4 (without touching +10).", 95)
                        local result = moveToXZ(winPos.X, winPos.Z, before, "+20 Win block")
                        return result == "WIN" or wins.Value > before
                    end

                    -- +50: pass Stage 5, wait for the bridge timer window,
                    -- cross to the supplied waypoint, then enter Stage 6.
                    local stage5Gate = structure:WaitForChild("Stage5"):WaitForChild("TransparentWallStage5")
                    local gateCF = stage5Gate.CFrame
                    local gatePos = stage5Gate.Position
                    local gateApproach = gatePos - gateCF.LookVector * 3
                    setInfo("STAGE 5", "Approaching TransparentWallStage5.", 0)
                    if not moveToXZ(gateApproach.X, gateApproach.Z, before, "Stage 5 gate approach") then return false end
                    if not running() or wins.Value > before then return wins.Value > before end

                    local gateExit = gatePos + gateCF.LookVector * 5
                    setInfo("STAGE 5", "Crossing TransparentWallStage5.", 10)
                    if not moveToXZ(gateExit.X, gateExit.Z, before, "through Stage 5 gate") then return false end
                    if not running() or wins.Value > before then return wins.Value > before end

                    local timerPart = workspace:WaitForChild("Keycaps"):WaitForChild("Bridge"):WaitForChild("Bridge1"):WaitForChild("Timer")
                    local timerLabel = timerPart:WaitForChild("StageGui"):WaitForChild("Timer")
                    local timerValue = tonumber(string.match(timerLabel.Text, "%d+%.?%d*")) or 0
                    setInfo("BRIDGE TIMER", string.format("Timer: %.2f — waiting until it is above 0.50.", timerValue), 15)
                    while running() and wins.Value <= before do
                        timerValue = tonumber(string.match(timerLabel.Text, "%d+%.?%d*")) or 0
                        if timerValue > 0.50 then break end
                        RunService.Heartbeat:Wait()
                    end
                    if not running() or wins.Value > before then return wins.Value > before end

                    local bridgePoint = Vector3.new(1.50269365, 74.9521561, 1374.12476)
                    setInfo("BRIDGE", string.format("Timer %.2f — sprinting to the bridge waypoint.", timerValue), 25)
                    if not moveToXZ(bridgePoint.X, bridgePoint.Z, before, "Stage 5 bridge waypoint", nil, false, false, false, false, 700) then return false end
                    if not running() or wins.Value > before then return wins.Value > before end

                    local stage6Gate = workspace:WaitForChild("Zones"):WaitForChild("Stages"):WaitForChild("6")
                    if stage6Gate:IsA("BasePart") then
                        local stage6CF = stage6Gate.CFrame
                        local stage6Approach = stage6Gate.Position - stage6CF.LookVector * 3
                        setInfo("STAGE 6", "Approaching the Stage 6 gate.", 55)
                        if not moveToXZ(stage6Approach.X, stage6Approach.Z, before, "Stage 6 gate approach") then return false end
                        if not running() or wins.Value > before then return wins.Value > before end
                        local stage6Exit = stage6Gate.Position + stage6CF.LookVector * 5
                        setInfo("STAGE 6", "Crossing into Stage 6.", 70)
                        if not moveToXZ(stage6Exit.X, stage6Exit.Z, before, "through Stage 6 gate") then return false end
                    else
                        local stage6Pos = positionOf(stage6Gate)
                        setInfo("STAGE 6", "Moving through the Stage 6 zone.", 70)
                        if not moveToXZ(stage6Pos.X, stage6Pos.Z, before, "Stage 6 zone") then return false end
                    end
                    if not running() or wins.Value > before then return wins.Value > before end

                    setInfo("GOING TO +50 WIN", "Moving to Stage 6 WinBlock5.", 90)
                    local result = moveToXZ(winPos.X, winPos.Z, before, "+50 Win block")
                    return result == "WIN" or wins.Value > before
                end

                while running() do
                    local character = getCharacter()
                    local before = wins.Value

                    -- Keep retrying on the same character until the server
                    -- confirms a new win. A route completion alone is not success.
                    local retryAfterReset = false
                    while running() and wins.Value <= before do
                        local succeeded = false

                        if isStage3Farm then
                            status.Text = isStage5Farm and "Route: Stage 2 through Stage 6 +50..." or (isStage4Farm and "Route: Stage 2 then Stage 4 +20..." or "Route: Stage 2 then +10...")
                            succeeded = stage2Route(before, true)
                            if running() and wins.Value <= before and succeeded then
                                stage3SpeedMode = true
                                succeeded = stage3Route(before)
                                stage3SpeedMode = false
                            end
                        elseif isStage2Farm then
                            status.Text = "Route: Stage 2..."
                            succeeded = stage2Route(before)
                        else
                            local treadmillFolder = workspace:WaitForChild("Treadmill"):WaitForChild("Treadmill")
                            local treadmill = treadmillFolder:GetChildren()[5]
                            local treadmillPos = positionOf(treadmill)
                            status.Text = "Route: aligning Z..."
                            setInfo("GOING TO TREADMILL", "Aligning with the treadmill on the Z axis.", 0)
                            moveToXZ(spawnPos.X, treadmillPos.Z, nil, "treadmill (Z alignment)")
                            if running() then
                                status.Text = "Route: aligning X..."
                                setInfo("GOING TO TREADMILL", "Aligning with the treadmill on the X axis.", 0)
                                moveToXZ(treadmillPos.X, treadmillPos.Z, nil, "treadmill")
                            end
                            if running() then
                                status.Text = "Route: going to +1 Win..."
                                setInfo("GOING TO +1 WIN", "Moving from the treadmill to the WinBlock.", 0)
                                local result = moveToXZ(winPos.X, winPos.Z, before, "+1 Win block")
                                succeeded = result == "WIN" or wins.Value > before
                            end
                        end

                        if wins.Value > before then
                            break
                        end

                        if running() and winBlockReached then
                            status.Text = "Win not confirmed — resetting in place..."
                            setInfo("WINBLOCK LOCKED", "Movement remains disabled. Resetting without walking back...", 100)
                            local lockedHumanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                            if lockedHumanoid then lockedHumanoid:ChangeState(Enum.HumanoidStateType.Dead) end
                            if player.Character == character then player.CharacterAdded:Wait() end
                            winBlockReached = false
                            if running() then task.wait(2) end
                            break
                        end

                        if running() and isStage3Farm and wins.Value <= before then
                            local expectedWin = isStage5Farm and "+50" or (isStage4Farm and "+20" or "+10")
                            status.Text = expectedWin .. " not received — resetting..."
                            setInfo("WIN NOT RECEIVED", expectedWin .. " Win was not confirmed. Resetting and retrying the full route.", 0)
                            retryAfterReset = true
                            local currentHumanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                            if currentHumanoid then currentHumanoid:ChangeState(Enum.HumanoidStateType.Dead) end
                            if player.Character == character then player.CharacterAdded:Wait() end
                            if running() then task.wait(2) end
                            break
                        elseif running() then
                            status.Text = "Win not received — retrying..."
                            setInfo("WIN NOT RECEIVED", "Returning to spawn, then retrying until the win is confirmed.", 0)
                            moveToXZ(spawnPos.X, spawnPos.Z, nil, "SpawnLocation")
                            if running() and wins.Value <= before then
                                -- Give the game's win cooldown a moment to expire.
                                task.wait(1)
                            end
                        end
                    end

                    if running() and wins.Value > before then
                        -- A win can be registered while the previous MoveTo/velocity
                        -- command is still active. Cancel both immediately so the
                        -- character stays on the win block during the 1-second hold.
                        local winCharacter = player.Character
                        local winHumanoid = winCharacter and winCharacter:FindFirstChildOfClass("Humanoid")
                        local winRoot = winCharacter and winCharacter:FindFirstChild("HumanoidRootPart")
                        if winHumanoid and winRoot then
                            winHumanoid:Move(Vector3.zero, false)
                            winHumanoid:MoveTo(winRoot.Position)
                            winHumanoid.WalkSpeed = 0
                            winRoot.AssemblyLinearVelocity = Vector3.zero
                            winRoot.AssemblyAngularVelocity = Vector3.zero
                        end

                        status.Text = "Win received — resetting..."
                        setInfo("WIN RECEIVED", "Win confirmed after the 1-second WinBlock hold. Resetting character...", 100)
                        if not running() then break end
                        local humanoid = character:FindFirstChildOfClass("Humanoid")
                        if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Dead) end

                        setInfo("WAITING FOR RESPAWN", "Win secured. Preparing the next farming cycle...", 100)
                        if player.Character == character then
                            player.CharacterAdded:Wait()
                        end
                        if running() then
                            setInfo("RESPAWN COOLDOWN", "Waiting 2 seconds after respawn before the next route.", 100)
                            task.wait(2)
                        end
                    end
                end
            end)
        end

        local function setSpeed(value)
            speedBoost = math.clamp(math.floor(value + 0.5), 60, 600)
            local alpha = (speedBoost - 60) / 540
            local info = TweenInfo.new(0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            TweenService:Create(sliderFill, info, {Size = UDim2.new(alpha, 0, 1, 0)}):Play()
            TweenService:Create(sliderKnob, info, {Position = UDim2.new(alpha, 0, 0.5, 0)}):Play()
            speedValue.Text = string.format("+%d", speedBoost)
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if humanoid and farmEnabled then
                if cachedHumanoid ~= humanoid then
                    cachedHumanoid = humanoid
                    baseWalkSpeed = humanoid.WalkSpeed
                end
                humanoid.WalkSpeed = (baseWalkSpeed or humanoid.WalkSpeed) + speedBoost
            end
        end

        local function updateWorldButton()
            local name = selectedWorld or "Select World"
            if #name > 13 then name = string.sub(name, 1, 11) .. ".." end
            worldButton.Text = name .. "  v"
        end

        local pickerGui = make("ScreenGui", {
            Name = "BZHUB_WorldPicker",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 10020,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        }, playerGui)

        local picker = make("Frame", {
            Name = "WorldPickerPanel",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromOffset(286, 430),
            BackgroundColor3 = Color3.fromRGB(17, 24, 36),
            BorderSizePixel = 0,
            Visible = false,
            ClipsDescendants = true,
            ZIndex = 20
        }, pickerGui)
        corner(picker, 13)
        outline(picker, 0.12)

        makeLabel(picker, "PickerTitle", "SELECT WORLD",
            UDim2.fromOffset(16, 12), UDim2.new(1, -50, 0, 26), 14, textColor, true).ZIndex = 3

        local closePicker = make("TextButton", {
            Name = "ClosePicker",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -10, 0, 10),
            Size = UDim2.fromOffset(28, 28),
            BackgroundColor3 = cardColor,
            BorderSizePixel = 0,
            Text = "X",
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = mutedColor,
            ZIndex = 21
        }, picker)
        corner(closePicker, 7)

        local worldList = make("ScrollingFrame", {
            Name = "WorldList",
            Position = UDim2.fromOffset(12, 50),
            Size = UDim2.new(1, -24, 1, -62),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = accent,
            CanvasSize = UDim2.fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 21
        }, picker)
        make("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder
        }, worldList)

        -- All individual win gates grouped under their actual world.
        local WORLD_WINS = {
            ["World 1"] = {"1","3","10","20","50","100","150","300","500","1000","2500","10k","50k","150k"},
            ["World 2"] = {"250k","400k","600k","1M","1.5M","2.5M","4M","6M","10M","15M","20M","25M","40M","60M","100M"},
            ["World 3"] = {"300M","500M","800M","1.25B","2B","5.5B","8.5B","16B","25B","40B","65B","100B","200B"}
        }

        local pickerOpen = false
        local pickerTween
        local pickerAnimationId = 0

        local function getPickerTarget()
            local camera = workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
            local pagePos, pageSize = page.AbsolutePosition, page.AbsoluteSize
            local x = pagePos.X + pageSize.X + 12
            if x + 286 > viewport.X - 8 then
                x = pagePos.X - 286 - 12
            end
            x = math.clamp(x, 8, math.max(8, viewport.X - 286 - 8))
            local y = math.clamp(pagePos.Y + 82, 8, math.max(8, viewport.Y - 430 - 8))
            return UDim2.fromOffset(x + 143, y + 215)
        end

        local function getWorldButtonOrigin()
            local pos, size = worldButton.AbsolutePosition, worldButton.AbsoluteSize
            return UDim2.fromOffset(pos.X + size.X / 2, pos.Y + size.Y / 2)
        end

        local pickerFollowConnection
        local function refreshWorlds()
            for _, child in ipairs(worldList:GetChildren()) do
                if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
            end

            local order = 0
            for worldName, wins in pairs(WORLD_WINS) do
                local worldIndex = tonumber(string.match(worldName, "%d+")) or 0
                order += 1
                local heading = makeLabel(worldList, "Heading_" .. worldIndex, worldName:upper(),
                    UDim2.fromOffset(4, 0), UDim2.new(1, -8, 0, 25), 11, accent, true)
                heading.LayoutOrder = worldIndex * 100
                heading.ZIndex = 22

                for index, win in ipairs(wins) do
                    local item = make("TextButton", {
                        Name = "World" .. worldIndex .. "_Win_" .. index,
                        Size = UDim2.new(1, -4, 0, 30),
                        BackgroundColor3 = selectedWorld == ("[ " .. worldName .. " ] Win: " .. win) and Color3.fromRGB(34, 66, 91) or cardColor,
                        BorderSizePixel = 0,
                        AutoButtonColor = false,
                        Font = Enum.Font.GothamSemibold,
                        Text = "[ " .. worldName .. " ]  Win: " .. win,
                        TextColor3 = textColor,
                        TextSize = 10,
                        ZIndex = 22,
                        LayoutOrder = worldIndex * 100 + index
                    }, worldList)
                    corner(item, 7)
                    item.MouseButton1Click:Connect(function()
                        selectedWorld = "[ " .. worldName .. " ] Win: " .. win
                        worldButton.Text = selectedWorld
                        for _, entry in ipairs(worldList:GetChildren()) do
                            if entry:IsA("TextButton") then
                                entry.BackgroundColor3 = entry == item and Color3.fromRGB(34, 66, 91) or cardColor
                            end
                        end
                    end)
                end
            end
        end

        local function setPickerVisible(visible)
            pickerAnimationId += 1
            local animationId = pickerAnimationId
            pickerOpen = visible
            if pickerTween then pickerTween:Cancel() pickerTween = nil end

            local duration = 0.26
            local easing = TweenInfo.new(duration, Enum.EasingStyle.Back, visible and Enum.EasingDirection.Out or Enum.EasingDirection.In)
            local origin = getWorldButtonOrigin()
            local targetPosition = getPickerTarget()

            if visible then
                refreshWorlds()
                picker.Position = origin
                picker.Size = UDim2.fromOffset(4, 4)
                picker.Visible = true
                picker.BackgroundTransparency = 0.18
                if pickerFollowConnection then pickerFollowConnection:Disconnect() end
                pickerFollowConnection = RunService.RenderStepped:Connect(function()
                    if pickerOpen then
                        local nextTarget = getPickerTarget()
                        if pickerTween == nil then picker.Position = nextTarget end
                    end
                end)
                pickerTween = TweenService:Create(picker, easing, {
                    Position = targetPosition,
                    Size = UDim2.fromOffset(286, 430),
                    BackgroundTransparency = 0
                })
                pickerTween:Play()
                pickerTween.Completed:Connect(function()
                    if pickerAnimationId == animationId then pickerTween = nil end
                end)
            else
                if pickerFollowConnection then
                    pickerFollowConnection:Disconnect()
                    pickerFollowConnection = nil
                end
                pickerTween = TweenService:Create(picker, easing, {
                    Position = origin,
                    Size = UDim2.fromOffset(4, 4),
                    BackgroundTransparency = 0.18
                })
                pickerTween:Play()
                pickerTween.Completed:Connect(function()
                    if pickerAnimationId == animationId and not pickerOpen then
                        picker.Visible = false
                        pickerTween = nil
                    end
                end)
            end
        end

        worldButton.MouseButton1Click:Connect(function()
            if options.Visible then setPickerVisible(not picker.Visible) end
        end)
        closePicker.MouseButton1Click:Connect(function() setPickerVisible(false) end)

        local optionTweens = {}
        local optionTransparency = {}

        -- Capture each option's original visual transparency once so the
        -- panel can smoothly slide/fade in and out without changing styling.
        for _, object in ipairs(options:GetDescendants()) do
            local values = {}
            if object:IsA("Frame") or object:IsA("TextButton") or object:IsA("TextLabel") then
                if object:IsA("Frame") or object:IsA("TextButton") then
                    values.BackgroundTransparency = object.BackgroundTransparency
                end
                if object:IsA("TextButton") or object:IsA("TextLabel") then
                    values.TextTransparency = object.TextTransparency
                end
                optionTransparency[object] = values
            elseif object:IsA("UIStroke") then
                optionTransparency[object] = {Transparency = object.Transparency}
            end
        end

        local optionAnimationId = 0
        local function animateOptions(show)
            optionAnimationId += 1
            local thisAnimation = optionAnimationId

            for _, tween in ipairs(optionTweens) do
                pcall(function() tween:Cancel() end)
            end
            table.clear(optionTweens)

            local duration = 0.26
            local info = TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

            if show then
                options.Visible = true
                options.Position = UDim2.fromOffset(14, 68)
                for object, values in pairs(optionTransparency) do
                    if object and object.Parent then
                        for property, original in pairs(values) do
                            object[property] = original
                        end
                    end
                end
            end

            local cardTween = TweenService:Create(card, info, {
                Size = UDim2.new(1, -36, 0, show and 198 or 88)
            })
            table.insert(optionTweens, cardTween)
            cardTween:Play()

            local positionTween = TweenService:Create(options, info, {
                Position = show and UDim2.fromOffset(14, 86) or UDim2.fromOffset(14, 56)
            })
            table.insert(optionTweens, positionTween)
            positionTween:Play()

            for object, values in pairs(optionTransparency) do
                if object and object.Parent then
                    local goals = {}
                    for property, original in pairs(values) do
                        goals[property] = show and original or 1
                    end
                    local tween = TweenService:Create(object, info, goals)
                    table.insert(optionTweens, tween)
                    tween:Play()
                end
            end

            if not show then
                task.delay(duration, function()
                    if optionAnimationId == thisAnimation and farmEnabled then
                        options.Visible = false
                    end
                end)
            end
        end

        local function setFarmEnabled(enabled)
            farmEnabled = enabled
            mainState.Text = enabled and "ON" or "OFF"
            mainState.BackgroundColor3 = enabled and Color3.fromRGB(34, 150, 105) or Color3.fromRGB(65, 70, 80)
            mainToggle.BackgroundColor3 = enabled and Color3.fromRGB(24, 43, 49) or cardColor
            -- Keep the options background visible while OFF; collapse it while ON.
            animateOptions(not enabled)

            if enabled then
                if not selectedWorld then
                    farmEnabled = false
                    mainState.Text = "OFF"
                    mainState.BackgroundColor3 = Color3.fromRGB(65, 70, 80)
                    mainToggle.BackgroundColor3 = cardColor
                    animateOptions(true)
                    status.Text = "Farm is OFF. Select a world first."
                    showWorldWarning()
                    return
                end
                if selectedWorld ~= "[ World 1 ] Win: 1" and selectedWorld ~= "[ World 1 ] Win: 3" and selectedWorld ~= "[ World 1 ] Win: 10" and selectedWorld ~= "[ World 1 ] Win: 20" and selectedWorld ~= "[ World 1 ] Win: 50" then
                    farmEnabled = false
                    mainState.Text = "OFF"
                    mainState.BackgroundColor3 = Color3.fromRGB(65, 70, 80)
                    mainToggle.BackgroundColor3 = cardColor
                    animateOptions(true)
                    status.Text = "Farm is OFF. This stage is not supported yet."
                    showWorldWarning()
                    showUnsupportedWarning()
                    return
                end
                clearInfoWindow()
                setInfo("AUTO FARM STARTED", (selectedWorld == "[ World 1 ] Win: 10" or selectedWorld == "[ World 1 ] Win: 20" or selectedWorld == "[ World 1 ] Win: 50") and "Initializing the " .. (selectedWorld == "[ World 1 ] Win: 50" and "Stage 2 → Stage 6 +50 Win route..." or (selectedWorld == "[ World 1 ] Win: 20" and "Stage 2 → Stage 4 +20 Win route..." or "Stage 2 → +10 Win route...")) or (selectedWorld == "[ World 1 ] Win: 3" and "Initializing the Stage 2 +3 Win route..." or "Initializing the +1 Win route..."), 0)
                status.Text = (selectedWorld == "[ World 1 ] Win: 50") and "Starting +50 Win route..." or ((selectedWorld == "[ World 1 ] Win: 10" or selectedWorld == "[ World 1 ] Win: 20") and (selectedWorld == "[ World 1 ] Win: 20" and "Starting +20 Win route..." or "Starting +10 Win route...") or (selectedWorld == "[ World 1 ] Win: 3" and "Starting +3 Win route..." or "Starting +1 Win route..."))
                startFarm()
            else
                stopFarm()
                status.Text = "Farm is disabled."
                clearInfoWindow()
            end

            if not enabled then
                setPickerVisible(false)
            end
        end

        mainToggle.MouseButton1Click:Connect(function()
            setFarmEnabled(not farmEnabled)
        end)

        local function updateSlider(input)
            local alpha = math.clamp(
                (input.Position.X - sliderTrack.AbsolutePosition.X) / sliderTrack.AbsoluteSize.X,
                0, 1
            )
            setSpeed(60 + alpha * 540)
        end

        sliderTrack.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                draggingSlider = true
                updateSlider(input)
            end
        end)
        sliderKnob.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                draggingSlider = true
                updateSlider(input)
            end
        end)
        local function setSliderHover(hovered)
            if sliderHovering == hovered then return end
            sliderHovering = hovered
            mouse.Icon = hovered and "rbxasset://SystemCursors/PointingHand" or previousMouseIcon
        end
        sliderTrack.MouseEnter:Connect(function() setSliderHover(true) end)
        sliderTrack.MouseLeave:Connect(function()
            if not draggingSlider then setSliderHover(false) end
        end)
        sliderKnob.MouseEnter:Connect(function() setSliderHover(true) end)
        sliderKnob.MouseLeave:Connect(function()
            if not draggingSlider then setSliderHover(false) end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                updateSlider(input)
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                draggingSlider = false
            end
        end)

        setSpeed(60)
        options.Visible = true
        options.Position = UDim2.fromOffset(14, 86)
        card.Size = UDim2.new(1, -36, 0, 198)

        page.AncestryChanged:Connect(function(_, parent)
            if not parent then
                mouse.Icon = previousMouseIcon
                if pickerFollowConnection then pickerFollowConnection:Disconnect() end
                if pickerGui and pickerGui.Parent then pickerGui:Destroy() end
                setFreezeEnabled(false)
                if freezeCharacterRemoving then freezeCharacterRemoving:Disconnect() end
                if freezeGui and freezeGui.Parent then freezeGui:Destroy() end
            end
        end)

    end)

    api.AddCategory("Movement", "MOVEMENT", function(page)
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local UIS = game:GetService("UserInputService")
        local player = Players.LocalPlayer
        local gui = player:WaitForChild("PlayerGui")
        local old = gui:FindFirstChild("BZHUB_MovementControls")
        if old then old:Destroy() end
        local screen = Instance.new("ScreenGui")
        screen.Name, screen.ResetOnSpawn, screen.DisplayOrder = "BZHUB_MovementControls", false, 10041
        screen.Parent = gui
        local panel = Instance.new("Frame")
        panel.Position, panel.Size = UDim2.fromOffset(18,18), UDim2.new(1,-36,0,142)
        panel.BackgroundColor3, panel.BorderSizePixel = Color3.fromRGB(16,21,32), 0
        panel.Parent = page
        Instance.new("UICorner",panel).CornerRadius = UDim.new(0,12)
        local run = Instance.new("TextButton")
        run.Name, run.Position, run.Size = "AutoRunToggle", UDim2.fromOffset(12,12), UDim2.new(1,-24,0,40)
        run.BackgroundColor3, run.BorderSizePixel, run.AutoButtonColor = Color3.fromRGB(34,43,56), 0, false
        run.Font, run.TextSize, run.TextColor3, run.Text = Enum.Font.GothamBold, 12, Color3.new(1,1,1), "AUTO RUN: OFF"
        run.Parent = panel
        Instance.new("UICorner",run).CornerRadius = UDim.new(0,8)
        local label = Instance.new("TextLabel")
        label.BackgroundTransparency, label.Position, label.Size = 1, UDim2.fromOffset(14,60), UDim2.new(1,-28,0,20)
        label.Font, label.TextSize, label.TextColor3, label.TextXAlignment = Enum.Font.GothamSemibold, 11, Color3.new(1,1,1), Enum.TextXAlignment.Left
        label.Text, label.Parent = "TWEEN SPEED: 16", panel
        local track = Instance.new("TextButton")
        track.Name, track.Position, track.Size = "TweenSpeedSlider", UDim2.fromOffset(14,91), UDim2.new(1,-28,0,12)
        track.BackgroundColor3, track.BorderSizePixel, track.Text, track.AutoButtonColor = Color3.fromRGB(49,57,71), 0, "", false
        track.Parent = panel
        Instance.new("UICorner",track).CornerRadius = UDim.new(1,0)
        local fill = Instance.new("Frame")
        fill.Size, fill.BackgroundColor3, fill.BorderSizePixel, fill.Parent = UDim2.new(0,0,1,0), Color3.fromRGB(91,190,255), 0, track
        Instance.new("UICorner",fill).CornerRadius = UDim.new(1,0)
        local hint = Instance.new("TextLabel")
        hint.BackgroundTransparency, hint.Position, hint.Size = 1, UDim2.fromOffset(14,110), UDim2.new(1,-28,0,25)
        hint.Font, hint.TextSize, hint.TextColor3, hint.TextXAlignment = Enum.Font.Gotham, 9, Color3.fromRGB(145,155,170), Enum.TextXAlignment.Left
        hint.Text, hint.Parent = "Camera-relative forward movement; speed applies while Auto Run is active.", panel
        local enabled, dragging, speed = false, false, 16
        local connection
        local function humanoid()
            local c = player.Character
            return c and c:FindFirstChildOfClass("Humanoid")
        end
        local function setSpeed(v)
            speed = math.clamp(math.floor(v+0.5),16,250)
            label.Text = "TWEEN SPEED: "..speed
            fill.Size = UDim2.new((speed-16)/234,0,1,0)
            local h = humanoid()
            if h and enabled then game:GetService("TweenService"):Create(h,TweenInfo.new(0.15),{WalkSpeed=speed}):Play() end
        end
        local function setEnabled(v)
            enabled = v
            run.Text = "AUTO RUN: "..(v and "ON" or "OFF")
            run.BackgroundColor3 = v and Color3.fromRGB(30,105,82) or Color3.fromRGB(34,43,56)
            if connection then connection:Disconnect() connection=nil end
            if v then
                connection = RunService.Heartbeat:Connect(function()
                    local h, camera = humanoid(), workspace.CurrentCamera
                    if not h or not camera then return end
                    h.WalkSpeed = speed
                    local f = Vector3.new(camera.CFrame.LookVector.X,0,camera.CFrame.LookVector.Z)
                    if f.Magnitude > 0.01 then h:Move(f.Unit,false) end
                end)
            else
                local h = humanoid()
                if h then h:Move(Vector3.zero,false) end
            end
        end
        run.MouseButton1Click:Connect(function() setEnabled(not enabled) end)
        local function slide(input)
            setSpeed(16+math.clamp((input.Position.X-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)*234)
        end
        track.InputBegan:Connect(function(i)
            if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true slide(i) end
        end)
        UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then slide(i) end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end
        end)
        page.AncestryChanged:Connect(function(_,p) if not p then setEnabled(false) if screen.Parent then screen:Destroy() end end end)
        setSpeed(16)
    end)

    api.AddCategory("Defense", "DEFENSE", function(page)
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local player = Players.LocalPlayer
        local gui = player:WaitForChild("PlayerGui")
        local old = gui:FindFirstChild("BZHUB_DefenseControls")
        if old then old:Destroy() end
        local screen = Instance.new("ScreenGui")
        screen.Name, screen.ResetOnSpawn, screen.DisplayOrder = "BZHUB_DefenseControls", false, 10042
        screen.Parent = gui
        local panel = Instance.new("Frame")
        panel.Position, panel.Size = UDim2.fromOffset(18,18), UDim2.new(1,-36,0,150)
        panel.BackgroundColor3, panel.BorderSizePixel, panel.Parent = Color3.fromRGB(16,21,32), 0, page
        Instance.new("UICorner",panel).CornerRadius = UDim.new(0,12)
        local function button(name,text,y)
            local b=Instance.new("TextButton")
            b.Name,b.Position,b.Size=name,UDim2.fromOffset(12,y),UDim2.new(1,-24,0,40)
            b.BackgroundColor3,b.BorderSizePixel,b.AutoButtonColor=Color3.fromRGB(34,43,56),0,false
            b.Font,b.TextSize,b.TextColor3,b.Text=Enum.Font.GothamBold,11,Color3.new(1,1,1),text..": OFF"
            b.Parent=panel
            Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
            return b
        end
        local dodge,anti=button("SmartWallDodgeToggle","SMART WALL DODGE",12),button("AntiHitWorld2Toggle","ANTI HIT WORLD 2",60)
        local note=Instance.new("TextLabel")
        note.BackgroundTransparency,note.Position,note.Size=1,UDim2.fromOffset(14,108),UDim2.new(1,-28,0,34)
        note.Font,note.TextSize,note.TextColor3,note.TextWrapped=Enum.Font.Gotham,9,Color3.fromRGB(145,155,170),true
        note.Text="Client-side obstacle avoidance only. It does not disable server damage or game protections."
        note.Parent=panel
        local wallOn,world2On=false,false
        local function paint(b,title,on)
            b.Text=title..": "..(on and "ON" or "OFF")
            b.BackgroundColor3=on and Color3.fromRGB(30,105,82) or Color3.fromRGB(34,43,56)
        end
        dodge.MouseButton1Click:Connect(function() wallOn=not wallOn paint(dodge,"SMART WALL DODGE",wallOn) end)
        anti.MouseButton1Click:Connect(function() world2On=not world2On paint(anti,"ANTI HIT WORLD 2",world2On) end)
        local conn=RunService.Heartbeat:Connect(function()
            if not wallOn and not world2On then return end
            local c=player.Character
            local root=c and c:FindFirstChild("HumanoidRootPart")
            local h=c and c:FindFirstChildOfClass("Humanoid")
            if not root or not h or h.Health<=0 then return end
            local move=h.MoveDirection
            if move.Magnitude<0.05 then return end
            local params=RaycastParams.new()
            params.FilterType=Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances={c}
            local origin=root.Position+Vector3.new(0,1.3,0)
            local right=root.CFrame.RightVector
            local rays={move.Unit, (move.Unit+right*0.85).Unit, (move.Unit-right*0.85).Unit}
            local blocked={false,false,false}
            for i,dir in ipairs(rays) do
                local hit=workspace:Raycast(origin,dir*7,params)
                if hit then
                    local n=string.lower(hit.Instance.Name)
                    local hazard=string.find(n,"hazard") or string.find(n,"lava") or string.find(n,"kill")
                        or string.find(n,"damage") or string.find(n,"spike") or string.find(n,"laser")
                    if wallOn and i==1 and hit.Instance.CanCollide then blocked[i]=true end
                    if world2On and hazard then blocked[i]=true end
                end
            end
            if blocked[1] or blocked[2] or blocked[3] then
                if not blocked[2] then h:Move((move.Unit*0.35+right*0.9).Unit,false)
                elseif not blocked[3] then h:Move((move.Unit*0.35-right*0.9).Unit,false)
                else h:Move(-move.Unit,false) end
            end
        end)
        page.AncestryChanged:Connect(function(_,p) if not p then conn:Disconnect() if screen.Parent then screen:Destroy() end end end)
    end)
end

return GameModule
