-- BZHUB Automation module revision 44
local GameModule = {}

function GameModule.Register(api)
    api.AddCategory("Automation", "AUTOMATION", function(page)
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local TweenService = game:GetService("TweenService")
        local UserInputService = game:GetService("UserInputService")
        local player = Players.LocalPlayer
        local playerGui = player:WaitForChild("PlayerGui")

        -- KillBall is never modified by this client module.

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
            make("UIStroke", {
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

        local header = makeLabel(page, "AutomationTitle", "AUTO FARM WINS",
            UDim2.fromOffset(18, 14), UDim2.new(1, -36, 0, 30), 18, textColor, true)
        local subtitle = makeLabel(page, "AutomationDescription",
            "Configure your farming preferences and movement options.",
            UDim2.fromOffset(18, 45), UDim2.new(1, -36, 0, 22), 12, mutedColor, false)

        local card = make("Frame", {
            Name = "AutoFarmCard",
            Position = UDim2.fromOffset(18, 82),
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

        local options = make("Frame", {
            Name = "FarmOptions",
            Position = UDim2.fromOffset(14, 68),
            Size = UDim2.new(1, -28, 0, 222),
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
        makeLabel(speedRow, "SpeedBoostHint", "Movement multiplier",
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

        local modeRow = make("Frame", {
            Name = "MovementModeRow",
            Position = UDim2.fromOffset(0, 96),
            Size = UDim2.new(1, 0, 0, 88),
            Visible = true,
            BackgroundColor3 = Color3.fromRGB(29, 37, 52),
            BorderSizePixel = 0
        }, options)
        corner(modeRow, 9)

        makeLabel(modeRow, "AutoTeleportTitle", "AUTO TELEPORT",
            UDim2.fromOffset(12, 0), UDim2.new(1, -75, 1, 0), 12, textColor, true)

        local autoTeleportTrack = make("Frame", {
            Name = "AutoTeleportSwitch",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(48, 25),
            BackgroundColor3 = Color3.fromRGB(72, 83, 105),
            BorderSizePixel = 0
        }, modeRow)
        corner(autoTeleportTrack, 13)

        local autoTeleportKnob = make("Frame", {
            Name = "SwitchKnob",
            Position = UDim2.fromOffset(3, 3),
            Size = UDim2.fromOffset(19, 19),
            BackgroundColor3 = Color3.fromRGB(240, 244, 250),
            BorderSizePixel = 0
        }, autoTeleportTrack)
        corner(autoTeleportKnob, 12)

        local autoTeleportButton = make("TextButton", {
            Name = "AutoTeleportToggle",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 5
        }, autoTeleportTrack)

        local status = makeLabel(options, "FarmStatus", "Farm is disabled.",
            UDim2.fromOffset(3, 190), UDim2.new(1, -6, 0, 22), 10, mutedColor, false)

        local farmEnabled = false
        local teleportEnabled = false
        local speedMultiplier = 5
        local selectedWorld = nil
        local draggingSlider = false
        local speedConnection = nil
        local mouse = player:GetMouse()
        local previousMouseIcon = mouse.Icon
        local sliderHovering = false
        local originalSpeeds = {}
        local normalWalking = false

        local function setSpeed(value)
            speedMultiplier = math.clamp(value, 5, 30)
            local alpha = (speedMultiplier - 5) / 25
            local info = TweenInfo.new(0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            TweenService:Create(sliderFill, info, {
                Size = UDim2.new(alpha, 0, 1, 0)
            }):Play()
            TweenService:Create(sliderKnob, info, {
                Position = UDim2.new(alpha, 0, 0.5, 0)
            }):Play()
            speedValue.Text = string.format("%.0fx", speedMultiplier)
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

        local function stopSpeedBoost()
            if speedConnection then
                speedConnection:Disconnect()
                speedConnection = nil
            end
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if humanoid and originalSpeeds[humanoid] then
                humanoid.WalkSpeed = originalSpeeds[humanoid]
            end
        end

        local function startSpeedBoost()
            if speedConnection then speedConnection:Disconnect() end
            speedConnection = RunService.Heartbeat:Connect(function()
                if not farmEnabled or teleportEnabled or normalWalking then return end
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    if not originalSpeeds[humanoid] then
                        originalSpeeds[humanoid] = humanoid.WalkSpeed
                    end
                    humanoid.WalkSpeed = originalSpeeds[humanoid] * speedMultiplier
                end
            end)
        end

        -- Win targets confirmed from the game's Explorer hierarchy.
        -- Only the six verified World 1 gates are enabled; unknown gates are not guessed.
        local WIN_TARGETS = {
            ["1"] = {path = {"Structure", "Stage2", "WinBlock1"}, reward = 1},
            ["3"] = {path = {"Structure", "Stage3", "WinBlock2"}, reward = 3},
            ["10"] = {path = {"Structure", "Stage4", "WinBlock3"}, reward = 10},
            ["20"] = {path = {"Structure", "Stage5", "WinBlock4"}, reward = 20},
            ["50"] = {path = {"Structure", "Stage6", "WinBlock5"}, reward = 50},
            ["100"] = {path = {"Structure", "Stage7", "WinBlock6"}, reward = 100},
        }

        local farmMovementToken = 0
        local farmMovementTween
        local automationRunning = false
        local lastObservedWins = nil

        -- Report each named gate once per crossing. Re-entering the same gate
        -- after leaving it produces a new message.
        task.spawn(function()
            local gateInside = setmetatable({}, {__mode = "k"})
            while player.Parent do
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                local structure = workspace:FindFirstChild("Structure")

                if root and structure then
                    for _, gate in ipairs(structure:GetDescendants()) do
                        local gateName = string.lower(gate.Name)
                        local isGate = string.find(gateName, "transparentwall", 1, true)
                            or string.find(gateName, "safezone", 1, true)
                            or string.find(gateName, "gate", 1, true)

                        if isGate and (gate:IsA("BasePart") or gate:IsA("Model")) then
                            local boxCFrame, boxSize
                            local ok = pcall(function()
                                if gate:IsA("BasePart") then
                                    boxCFrame, boxSize = gate.CFrame, gate.Size
                                else
                                    boxCFrame, boxSize = gate:GetBoundingBox()
                                end
                            end)

                            if ok and boxCFrame and boxSize then
                                local localPosition = boxCFrame:PointToObjectSpace(root.Position)
                                local inside = math.abs(localPosition.X) <= boxSize.X / 2 + 1.5
                                    and math.abs(localPosition.Y) <= boxSize.Y / 2 + 3
                                    and math.abs(localPosition.Z) <= boxSize.Z / 2 + 1.5

                                if inside and not gateInside[gate] then
                                    gateInside[gate] = true
                                    print("[BZHUB] Gate Passed: " .. gate:GetFullName())
                                elseif not inside then
                                    gateInside[gate] = nil
                                end
                            end
                        end
                    end
                end
                task.wait(0.12)
            end
        end)

        local function getWinTarget(path)
            local current = workspace
            for _, name in ipairs(path) do
                current = current and current:FindFirstChild(name)
            end
            if current and current:IsA("BasePart") then
                return current
            end
            return nil
        end

        local function getSelectedTarget()
            local winText = selectedWorld and string.match(selectedWorld, "Win:%s*([%w%.]+)")
            local config = winText and WIN_TARGETS[winText]
            if not config then return nil end
            return getWinTarget(config.path), config
        end

        local function getWinsValue()
            local leaderstats = player:FindFirstChild("leaderstats")
            local wins = leaderstats and leaderstats:FindFirstChild("Wins")
            if wins and (wins:IsA("IntValue") or wins:IsA("NumberValue")) then
                return wins
            end
            return nil
        end

        local function getObjectPosition(object)
            if not object then return nil end
            if object:IsA("BasePart") then return object.Position end
            if object:IsA("Model") then
                local ok, pivot = pcall(function() return object:GetPivot() end)
                if ok then return pivot.Position end
                if object.PrimaryPart then return object.PrimaryPart.Position end
            end
            local part = object:FindFirstChildWhichIsA("BasePart", true)
            return part and part.Position or nil
        end

        local function getNearbyBossPositions()
            local positions = {}
            local npcFolder = workspace:FindFirstChild("NPC & Piege")
            if not npcFolder then return positions end

            local ballerinaZone = npcFolder:FindFirstChild("Zone1")
            local ballerina = ballerinaZone and ballerinaZone:FindFirstChild("BallerinaChocolita")
            local ballerinaPosition = getObjectPosition(ballerina)
            if ballerinaPosition then
                table.insert(positions, {name = "Ballerina", position = ballerinaPosition})
            end

            local tsunamiFolder = npcFolder:FindFirstChild("Tsunami1")
            local tsunami = tsunamiFolder and tsunamiFolder:FindFirstChild("Tsunami")
            local tsunamiPosition = getObjectPosition(tsunami)
            if tsunamiPosition then
                table.insert(positions, {name = "Tsunami", position = tsunamiPosition})
            end
            return positions
        end

        local function getTsunamiCountdown()
            local npcFolder = workspace:FindFirstChild("NPC & Piege")
            local tsunamiFolder = npcFolder and npcFolder:FindFirstChild("Tsunami1")
            local timerPart = tsunamiFolder and tsunamiFolder:FindFirstChild("TimerPart")
            if not timerPart then return nil end

            for _, object in ipairs(timerPart:GetDescendants()) do
                if object:IsA("TextLabel") or object:IsA("TextButton") then
                    local value = string.match(object.Text, "(%d+:%d%d)")
                    if value then
                        local minutes, seconds = string.match(value, "^(%d+):(%d%d)$")
                        return tonumber(minutes) * 60 + tonumber(seconds)
                    end
                    local numeric = tonumber(string.match(object.Text, "%d+"))
                    if numeric then return numeric end
                end
            end
            return nil
        end

        local function stopFarmMovement()
            farmMovementToken += 1
            automationRunning = false
            if farmMovementTween then
                pcall(function() farmMovementTween:Cancel() end)
                farmMovementTween = nil
            end
        end

        local function moveRootTo(root, destination, duration, token)
            if farmMovementToken ~= token or not root or not root.Parent then
                return false
            end
            local distance = (root.Position - destination.Position).Magnitude
            local tweenInfo = TweenInfo.new(
                math.max(0.18, duration or (distance / (24 * speedMultiplier))),
                Enum.EasingStyle.Linear,
                Enum.EasingDirection.Out
            )
            local movement = TweenService:Create(root, tweenInfo, {CFrame = destination})
            farmMovementTween = movement
            movement:Play()
            local state = movement.Completed:Wait()
            if farmMovementTween == movement then farmMovementTween = nil end
            return farmMovementToken == token and state == Enum.PlaybackState.Completed
        end

        local function touchWinBlock(root, target)
            if not root or not root.Parent or not target or not target.Parent then return end
            local character = root.Parent

            -- Move into the actual trigger volume rather than hovering above it.
            pcall(function()
                root.CFrame = target.CFrame
            end)

            if type(firetouchinterest) == "function" then
                for _, part in ipairs(character:GetDescendants()) do
                    if part:IsA("BasePart") and part ~= target then
                        pcall(function()
                            firetouchinterest(part, target, 0)
                        end)
                    end
                end
                task.wait(0.12)
                for _, part in ipairs(character:GetDescendants()) do
                    if part:IsA("BasePart") and part ~= target then
                        pcall(function()
                            firetouchinterest(part, target, 1)
                        end)
                    end
                end
            end
        end

        local function walkNormallyTo(root, destination, token)
            if not root or not root.Parent then return false end
            local character = root.Parent
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if not humanoid then return false end

            local previousSpeed = humanoid.WalkSpeed
            normalWalking = true
            humanoid.WalkSpeed = originalSpeeds[humanoid] or 16
            local goal = destination.Position
            humanoid:MoveTo(goal)

            local deadline = os.clock() + math.max(5, (goal - root.Position).Magnitude / 10 + 5)
            local reached = false
            while farmMovementToken == token and (farmEnabled or teleportEnabled)
                and humanoid.Parent and root.Parent and os.clock() < deadline do
                if (root.Position - goal).Magnitude <= 3.5 then
                    reached = true
                    break
                end
                task.wait(0.1)
            end

            normalWalking = false
            if humanoid.Parent then
                humanoid.WalkSpeed = previousSpeed
            end
            return reached and farmMovementToken == token
        end

        local function getPathWaypoints(startPosition, endPosition)
            local PathfindingService = game:GetService("PathfindingService")
            local path = PathfindingService:CreatePath({
                AgentRadius = 2,
                AgentHeight = 5,
                AgentCanJump = false,
                WaypointSpacing = 5
            })
            local ok = pcall(function()
                path:ComputeAsync(startPosition, endPosition)
            end)
            if not ok or path.Status ~= Enum.PathStatus.Success then
                return nil
            end
            return path:GetWaypoints()
        end

        local function getStage2GateRoute(rootPosition, targetPosition)
            local structure = workspace:FindFirstChild("Structure")
            local stage2 = structure and structure:FindFirstChild("Stage2")
            local wallFolder = stage2 and stage2:FindFirstChild("Mur & Sol")
            local wallChildren = wallFolder and wallFolder:GetChildren()
            local overheadPart = wallChildren and wallChildren[10]
            local stage1 = structure and structure:FindFirstChild("Stage1")
            local exitGate = stage1 and stage1:FindFirstChild("TransparentWallSafeZone1", true)
            if not overheadPart or not overheadPart:IsA("BasePart")
                or not exitGate or not exitGate:IsA("BasePart") then
                warn("[BZHUB] Stage 2 route unavailable: Mur & Sol child 10 or exit gate missing.")
                return nil
            end

            -- Travel above the Stage 2 wall geometry, then descend only after
            -- the Safe Zone gate has been crossed.
            local overheadPoint = overheadPart.Position + Vector3.new(0, 10, 0)
            local gateAbove = exitGate.Position + Vector3.new(0, 10, 0)
            local gateBelow = exitGate.Position + Vector3.new(0, 3, 0)
            return {overheadPoint, gateAbove, gateBelow}, exitGate
        end

        local function moveStage2Noclip(root, route, targetPosition, token)
            if not root or not root.Parent or type(route) ~= "table" then return false end
            local character = root.Parent
            local savedCollision = {}
            local function applyNoclip()
                for _, part in ipairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        if savedCollision[part] == nil then
                            savedCollision[part] = part.CanCollide
                        end
                        part.CanCollide = false
                    end
                end
            end
            applyNoclip()
            local noclipConnection = RunService.Stepped:Connect(applyNoclip)
            local reached = true

            for _, waypoint in ipairs(route) do
                if farmMovementToken ~= token or not (farmEnabled or teleportEnabled)
                    or not root.Parent then
                    reached = false
                    break
                end

                local destination = CFrame.new(waypoint, targetPosition)
                -- Fly smoothly above the Stage 2 obstacles at a fixed travel rate.
                local distance = (root.Position - waypoint).Magnitude
                if not moveRootTo(root, destination, math.max(0.25, distance / 55), token) then
                    reached = false
                    break
                end
            end

            if noclipConnection then noclipConnection:Disconnect() end
            for part, canCollide in pairs(savedCollision) do
                if part and part.Parent then
                    pcall(function() part.CanCollide = canCollide end)
                end
            end
            return reached and farmMovementToken == token
        end

        local function getSafeApproach(targetPosition)
            local bosses = getNearbyBossPositions()
            local closestBoss, closestDistance
            for _, boss in ipairs(bosses) do
                local distance = (targetPosition - boss.position).Magnitude
                if not closestDistance or distance < closestDistance then
                    closestBoss, closestDistance = boss, distance
                end
            end

            if closestBoss and closestDistance < 140 then
                local away = targetPosition - closestBoss.position
                if away.Magnitude < 0.01 then away = Vector3.new(1, 0, 0) end
                local clearance = closestBoss.name == "KillBall" and 48 or 32
                return targetPosition + away.Unit * clearance, closestBoss.name
            end
            return targetPosition, nil
        end

        -- Stage 2 entrance-to-safe-zone route uses PathfindingService.
        -- Stage 3 route remains separate.
        -- Build a route around the outside perimeter of workspace.Structure.Stage3.
        -- This deliberately allows leaving the Stage 3 boundary to bypass KillBall.
        local function getStage3SideRoute(rootPosition, targetPosition)
            local structure = workspace:FindFirstChild("Structure")
            local stage3 = structure and structure:FindFirstChild("Stage3")
            if not stage3 then return nil end

            local ok, boxCFrame, boxSize = pcall(function()
                if stage3:IsA("BasePart") then
                    return stage3.CFrame, stage3.Size
                elseif stage3:IsA("Model") then
                    return stage3:GetBoundingBox()
                end
            end)
            if not ok or not boxCFrame or not boxSize then return nil end

            local halfX, halfZ = boxSize.X / 2, boxSize.Z / 2
            local minX, maxX = boxCFrame.Position.X - halfX, boxCFrame.Position.X + halfX
            local minZ, maxZ = boxCFrame.Position.Z - halfZ, boxCFrame.Position.Z + halfZ
            local margin = 22
            local outerMinX, outerMaxX = minX - margin, maxX + margin
            local outerMinZ, outerMaxZ = minZ - margin, maxZ + margin

            local function clamp(value, low, high)
                return math.max(low, math.min(high, value))
            end

            local function nearestSide(position)
                local distances = {
                    {side = "Left", distance = math.abs(position.X - minX)},
                    {side = "Right", distance = math.abs(maxX - position.X)},
                    {side = "Front", distance = math.abs(position.Z - minZ)},
                    {side = "Back", distance = math.abs(maxZ - position.Z)}
                }
                table.sort(distances, function(a, b) return a.distance < b.distance end)
                return distances[1].side
            end

            local function sidePoint(side, position, y)
                if side == "Left" then
                    return Vector3.new(outerMinX, y, clamp(position.Z, outerMinZ, outerMaxZ))
                elseif side == "Right" then
                    return Vector3.new(outerMaxX, y, clamp(position.Z, outerMinZ, outerMaxZ))
                elseif side == "Front" then
                    return Vector3.new(clamp(position.X, outerMinX, outerMaxX), y, outerMinZ)
                end
                return Vector3.new(clamp(position.X, outerMinX, outerMaxX), y, outerMaxZ)
            end

            local rootInside = rootPosition.X > minX and rootPosition.X < maxX
                and rootPosition.Z > minZ and rootPosition.Z < maxZ
            local exitSide = nearestSide(rootPosition)
            local targetSide = nearestSide(targetPosition)
            local y = targetPosition.Y + 12
            local points = {}

            if rootInside then
                table.insert(points, sidePoint(exitSide, rootPosition, math.max(rootPosition.Y, y)))
            end

            local exitPosition = rootInside and points[#points] or rootPosition
            local targetOutside = sidePoint(targetSide, targetPosition, y)

            -- Walk the expanded rectangle perimeter through its corners.
            local corners = {
                {name = "FL", p = Vector3.new(outerMinX, y, outerMinZ), sides = {Left = true, Front = true}},
                {name = "FR", p = Vector3.new(outerMaxX, y, outerMinZ), sides = {Right = true, Front = true}},
                {name = "BR", p = Vector3.new(outerMaxX, y, outerMaxZ), sides = {Right = true, Back = true}},
                {name = "BL", p = Vector3.new(outerMinX, y, outerMaxZ), sides = {Left = true, Back = true}}
            }
            local startSide = rootInside and exitSide or nearestSide(exitPosition)
            local startCorner, targetCorner, bestCost
            for _, a in ipairs(corners) do
                if a.sides[startSide] then
                    for _, b in ipairs(corners) do
                        if b.sides[targetSide] then
                            local cost = (exitPosition - a.p).Magnitude
                                + (a.p - b.p).Magnitude + (b.p - targetOutside).Magnitude
                            if not bestCost or cost < bestCost then
                                startCorner, targetCorner, bestCost = a, b, cost
                            end
                        end
                    end
                end
            end

            if startCorner then
                if (exitPosition - startCorner.p).Magnitude > 2 then
                    table.insert(points, startCorner.p)
                end
                local startIndex, targetIndex
                for index, corner in ipairs(corners) do
                    if corner == startCorner then startIndex = index end
                    if corner == targetCorner then targetIndex = index end
                end
                if startIndex and targetIndex and startIndex ~= targetIndex then
                    local clockwiseDistance, counterDistance = 0, 0
                    local index = startIndex
                    while index ~= targetIndex do
                        local nextIndex = index % #corners + 1
                        clockwiseDistance += (corners[index].p - corners[nextIndex].p).Magnitude
                        index = nextIndex
                    end
                    index = startIndex
                    while index ~= targetIndex do
                        local previousIndex = (index - 2) % #corners + 1
                        counterDistance += (corners[index].p - corners[previousIndex].p).Magnitude
                        index = previousIndex
                    end
                    local direction = clockwiseDistance <= counterDistance and 1 or -1
                    index = startIndex
                    while index ~= targetIndex do
                        index = direction == 1 and (index % #corners + 1) or ((index - 2) % #corners + 1)
                        table.insert(points, corners[index].p)
                    end
                end
            end
            table.insert(points, targetOutside)
            table.insert(points, Vector3.new(targetPosition.X, y, targetPosition.Z))
            return points
        end
        local function startFarmMovement()
            if automationRunning then return end
            stopFarmMovement()
            automationRunning = true
            local token = farmMovementToken

            task.spawn(function()
                while (farmEnabled or teleportEnabled) and farmMovementToken == token do
                    local target, targetConfig = getSelectedTarget()
                    if not selectedWorld then
                        status.Text = "Select a win target first."
                        task.wait(0.35)
                    elseif not target then
                        status.Text = targetConfig and "Waiting for selected win block..." or "This win target is not configured yet."
                        task.wait(0.5)
                    else
                        local character = player.Character
                        local root = character and character:FindFirstChild("HumanoidRootPart")
                        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                        local wins = getWinsValue()
                        if wins then
                            if lastObservedWins == nil then
                                lastObservedWins = wins.Value
                            elseif wins.Value > lastObservedWins then
                                local gained = wins.Value - lastObservedWins
                                lastObservedWins = wins.Value
                                status.Text = "+" .. tostring(gained) .. " manual/extra Wins detected."
                                task.wait(1.1)
                            elseif wins.Value < lastObservedWins then
                                lastObservedWins = wins.Value
                            end
                        end

                        if not root or not humanoid or humanoid.Health <= 0 or not wins then
                            status.Text = not wins and "Waiting for leaderstats.Wins..." or "Waiting for character..."
                            task.wait(0.35)
                        else
                            local tsunamiCountdown = getTsunamiCountdown()
                            if targetConfig.reward == 100 and tsunamiCountdown and tsunamiCountdown <= 4 then
                                status.Text = "Tsunami approaching — waiting for a safe window..."
                                task.wait(0.5)
                            else
                                local beforeWins = wins.Value
                                local targetPosition = target.Position + Vector3.new(0, target.Size.Y / 2 + 2.5, 0)
                                local isStage3 = targetConfig.reward == 3
                                local safePosition, nearbyBoss = getSafeApproach(targetPosition)
                                local stagingPosition = safePosition + Vector3.new(0, 13, 0)
                                local stagingCFrame = CFrame.new(stagingPosition, targetPosition)
                                local landingCFrame = CFrame.new(targetPosition, targetPosition + root.CFrame.LookVector)

                                local isStage2 = targetConfig.reward == 1 or targetConfig.reward == 3
                                local stage2Route, stage2ExitGate
                                if isStage2 then
                                    stage2Route, stage2ExitGate = getStage2GateRoute(root.Position, targetPosition)
                                end
                                local stage3Route = isStage3 and getStage3SideRoute(
                                    stage2ExitGate and (stage2ExitGate.Position + Vector3.new(0, 3, 0)) or root.Position,
                                    targetPosition
                                ) or nil

                                if isStage2 and stage2Route then
                                    status.Text = "Stage 2: noclip route above the wall, then descending at the Safe Zone..."
                                elseif isStage3 then
                                    status.Text = "Stage 3: routing around the outer edge..."
                                elseif nearbyBoss then
                                    status.Text = "Avoiding " .. nearbyBoss .. "..."
                                else
                                    status.Text = (teleportEnabled and "Teleporting to " or "Moving to ")
                                        .. "+" .. tostring(targetConfig.reward) .. " Win block..."
                                end

                                local reached = false
                                if teleportEnabled then
                                    if isStage2 and stage2Route then
                                        reached = moveStage2Noclip(root, stage2Route, targetPosition, token)
                                        if reached and farmMovementToken == token and (farmEnabled or teleportEnabled) then
                                            print("[BZHUB] Gate Passed: " .. stage2ExitGate:GetFullName())
                                            if stage3Route then
                                                for _, waypoint in ipairs(stage3Route) do
                                                    if not walkNormallyTo(root, CFrame.new(waypoint, targetPosition), token) then
                                                        reached = false
                                                        break
                                                    end
                                                end
                                            end
                                            if farmMovementToken == token and (farmEnabled or teleportEnabled) then
                                                reached = walkNormallyTo(root, landingCFrame, token)
                                            end
                                        end
                                    elseif isStage3 and stage3Route then
                                        for _, waypoint in ipairs(stage3Route) do
                                            if farmMovementToken ~= token or not (farmEnabled or teleportEnabled) then break end
                                            root.CFrame = CFrame.new(waypoint, targetPosition)
                                            task.wait(0.08)
                                        end
                                        if farmMovementToken == token and (farmEnabled or teleportEnabled) then
                                            root.CFrame = landingCFrame
                                            reached = true
                                        end
                                    else
                                        root.CFrame = stagingCFrame
                                        task.wait(0.12)
                                        if farmMovementToken == token and (farmEnabled or teleportEnabled) then
                                            root.CFrame = landingCFrame
                                            reached = true
                                        end
                                    end
                                else
                                    if isStage2 and stage2Route then
                                        reached = moveStage2Noclip(root, stage2Route, targetPosition, token)
                                        if reached then
                                            print("[BZHUB] Gate Passed: " .. stage2ExitGate:GetFullName())
                                            if stage3Route then
                                                for _, waypoint in ipairs(stage3Route) do
                                                    if not walkNormallyTo(root, CFrame.new(waypoint, targetPosition), token) then
                                                        reached = false
                                                        break
                                                    end
                                                end
                                            end
                                        end
                                        if reached then
                                            reached = walkNormallyTo(root, landingCFrame, token)
                                        end
                                    elseif isStage3 and stage3Route then
                                        reached = true
                                        for _, waypoint in ipairs(stage3Route) do
                                            if not moveRootTo(root, CFrame.new(waypoint, targetPosition),
                                                math.max(0.25, (root.Position - waypoint).Magnitude / (24 * speedMultiplier)), token) then
                                                reached = false
                                                break
                                            end
                                        end
                                        if reached then
                                            reached = moveRootTo(root, landingCFrame, 0.35, token)
                                        end
                                    else
                                        local distance = (root.Position - stagingCFrame.Position).Magnitude
                                        local travelTime = math.max(0.22, distance / (24 * speedMultiplier))
                                        reached = moveRootTo(root, stagingCFrame, travelTime, token)
                                        if reached then
                                            reached = moveRootTo(root, landingCFrame, 0.25, token)
                                        end
                                    end
                                end

                                if reached and farmMovementToken == token then
                                    -- Wait for a bounded time only. Wins gained manually are also detected.
                                    status.Text = "At +" .. tostring(targetConfig.reward) .. " block — checking Win..."
                                    local waitStarted = os.clock()
                                    local winTimeout = 8
                                    while farmMovementToken == token and (farmEnabled or teleportEnabled)
                                        and wins.Parent and wins.Value <= beforeWins
                                        and os.clock() - waitStarted < winTimeout do
                                        if root and root.Parent and target.Parent then
                                            touchWinBlock(root, target)
                                        end
                                        task.wait(0.35)
                                    end

                                    if wins.Parent and wins.Value > beforeWins then
                                        status.Text = "+" .. tostring(wins.Value - beforeWins) .. " Wins detected. Resetting character..."
                                        local oldCharacter = player.Character
                                        local oldHumanoid = oldCharacter and oldCharacter:FindFirstChildOfClass("Humanoid")
                                        if oldHumanoid and oldHumanoid.Health > 0 then
                                            pcall(function() oldHumanoid.Health = 0 end)
                                        end
                                        local respawnedCharacter = nil
                                        local respawnDeadline = os.clock() + 12
                                        while farmMovementToken == token and (farmEnabled or teleportEnabled)
                                            and os.clock() < respawnDeadline do
                                            if player.Character and player.Character ~= oldCharacter
                                                and player.Character:FindFirstChild("HumanoidRootPart") then
                                                respawnedCharacter = player.Character
                                                break
                                            end
                                            task.wait(0.1)
                                        end
                                        if respawnedCharacter then
                                            status.Text = "Respawned — waiting 3 seconds before next run..."
                                            task.wait(3)
                                        else
                                            status.Text = "Respawn not detected — retrying after a short wait..."
                                            task.wait(1)
                                        end
                                    elseif farmMovementToken == token and (farmEnabled or teleportEnabled) then
                                        status.Text = "Win not detected — retrying target..."
                                        task.wait(0.6)
                                    end
                                else
                                    task.wait(0.25)
                                end
                            end
                        end
                    end
                end
                if farmMovementToken == token then
                    automationRunning = false
                end
            end)
        end

        local function syncAutomation()
            if farmEnabled or teleportEnabled then
                if farmEnabled and not teleportEnabled then
                    startSpeedBoost()
                else
                    stopSpeedBoost()
                end
                startFarmMovement()
            else
                stopFarmMovement()
                stopSpeedBoost()
            end
        end

        local modeAnimationId = 0
        local speedRowScale = make("UIScale", {Scale = 1}, speedRow)
        local teleportRowScale = make("UIScale", {Scale = 1}, modeRow)

        -- The two rows exchange fixed slots. The teleport row starts below
        -- Speed Boost and slides into its exact position when enabled.
        speedRow.Position = UDim2.fromOffset(0, 0)
        modeRow.Position = UDim2.fromOffset(0, 96)
        modeRow.Size = UDim2.new(1, 0, 0, 88)
        speedRow.Visible = true
        modeRow.Visible = true

        local function updateMode()
            modeAnimationId += 1
            local animationId = modeAnimationId
            local duration = 0.32
            local info = TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

            if teleportEnabled then
                -- Remove Speed Boost from the top slot, then move Teleport up.
                speedRow.Visible = false
                speedRow.Position = UDim2.fromOffset(0, 0)
                speedRowScale.Scale = 1

                modeRow.Visible = true
                modeRow.Position = UDim2.fromOffset(0, 96)
                modeRow.Size = UDim2.new(1, 0, 0, 88)
                teleportRowScale.Scale = 1
                TweenService:Create(modeRow, info, {
                    Position = UDim2.fromOffset(0, 0),
                    Size = speedRow.Size
                }):Play()
                TweenService:Create(teleportRowScale, info, {Scale = 1}):Play()
            else
                -- Teleport slides back down while Speed Boost returns above it.
                speedRow.Visible = true
                speedRow.Position = UDim2.fromOffset(0, -12)
                speedRowScale.Scale = 0.9
                TweenService:Create(speedRow, info, {
                    Position = UDim2.fromOffset(0, 0)
                }):Play()
                TweenService:Create(speedRowScale, info, {Scale = 1}):Play()

                TweenService:Create(modeRow, info, {
                    Position = UDim2.fromOffset(0, 96),
                    Size = UDim2.new(1, 0, 0, 88)
                }):Play()
                TweenService:Create(teleportRowScale, info, {Scale = 1}):Play()
            end

            status.Position = UDim2.fromOffset(3, 190)
            TweenService:Create(autoTeleportTrack,
                TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    BackgroundColor3 = teleportEnabled and Color3.fromRGB(35, 170, 125) or Color3.fromRGB(72, 83, 105)
                }):Play()
            TweenService:Create(autoTeleportKnob,
                TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    Position = teleportEnabled and UDim2.fromOffset(26, 3) or UDim2.fromOffset(3, 3)
                }):Play()

            syncAutomation()

            task.delay(duration, function()
                if modeAnimationId ~= animationId then return end
                speedRow.Position = UDim2.fromOffset(0, 0)
                speedRowScale.Scale = 1
                modeRow.Position = UDim2.fromOffset(0, teleportEnabled and 0 or 96)
                modeRow.Size = teleportEnabled and speedRow.Size or UDim2.new(1, 0, 0, 88)
                teleportRowScale.Scale = 1
            end)
        end

        autoTeleportButton.MouseButton1Click:Connect(function()
            if not options.Visible then return end
            teleportEnabled = not teleportEnabled
            updateMode()
        end)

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
                Size = UDim2.new(1, -36, 0, show and 280 or 70)
            })
            table.insert(optionTweens, cardTween)
            cardTween:Play()

            local positionTween = TweenService:Create(options, info, {
                Position = show and UDim2.fromOffset(14, 68) or UDim2.fromOffset(14, 38)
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
                status.Text = teleportEnabled and "Auto Teleport mode active." or "Airborne win route active."
            else
                status.Text = teleportEnabled and "Auto Teleport is running independently." or "Automation is disabled."
                if not teleportEnabled then
                    setPickerVisible(false)
                end
            end
            syncAutomation()
        end

        mainToggle.MouseButton1Click:Connect(function()
            setFarmEnabled(not farmEnabled)
        end)

        local function updateSlider(input)
            local alpha = math.clamp(
                (input.Position.X - sliderTrack.AbsolutePosition.X) / sliderTrack.AbsoluteSize.X,
                0, 1
            )
            setSpeed(5 + alpha * 25)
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

        setSpeed(5)
        options.Visible = true
        options.Position = UDim2.fromOffset(14, 68)
        modeRow.Visible = true
        card.Size = UDim2.new(1, -36, 0, 280)

        page.AncestryChanged:Connect(function(_, parent)
            if not parent then
                stopFarmMovement()
                stopSpeedBoost()
                if killBallRemovalConnection then
                    killBallRemovalConnection:Disconnect()
                    killBallRemovalConnection = nil
                end
                mouse.Icon = previousMouseIcon
                if pickerFollowConnection then pickerFollowConnection:Disconnect() end
                if pickerGui and pickerGui.Parent then pickerGui:Destroy() end
            end
        end)
    end)
end

return GameModule
