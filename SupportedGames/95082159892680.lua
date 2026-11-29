-- BZHUB Automation module revision 32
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
            UDim2.fromOffset(12, 27), UDim2.new(1, -145, 0, 17), 10, mutedColor, false)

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

        local speedValue = makeLabel(speedRow, "SpeedValue", "1.0x",
            UDim2.new(1, -66, 0, 52), UDim2.fromOffset(54, 25), 11, accent, true)
        speedValue.TextXAlignment = Enum.TextXAlignment.Right

        local modeRow = make("Frame", {
            Name = "MovementModeRow",
            Position = UDim2.fromOffset(0, 96),
            Size = UDim2.new(1, -138, 0, 88),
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
        local speedMultiplier = 1
        local selectedWorld = nil
        local draggingSlider = false
        local speedConnection = nil
        local mouse = player:GetMouse()
        local previousMouseIcon = mouse.Icon
        local sliderHovering = false
        local originalSpeeds = {}

        local function setSpeed(value)
            speedMultiplier = math.clamp(value, 1, 10)
            local alpha = (speedMultiplier - 1) / 9
            local info = TweenInfo.new(0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            TweenService:Create(sliderFill, info, {
                Size = UDim2.new(alpha, 0, 1, 0)
            }):Play()
            TweenService:Create(sliderKnob, info, {
                Position = UDim2.new(alpha, 0, 0.5, 0)
            }):Play()
            speedValue.Text = string.format("%.1fx", speedMultiplier)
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
                if not farmEnabled or teleportEnabled then return end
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

        local modeAnimationId = 0
        local speedRowScale = make("UIScale", {Scale = 1}, speedRow)
        local teleportRowScale = make("UIScale", {Scale = 1}, modeRow)

        -- Both controls keep their own row: Speed Boost starts at the top,
        -- while Auto Teleport waits directly underneath it.
        local function updateMode()
            modeAnimationId += 1
            local animationId = modeAnimationId
            local duration = 0.38
            local info = TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)

            local function fadeRow(row, transparency)
                for _, child in ipairs(row:GetDescendants()) do
                    if child:IsA("TextLabel") or child:IsA("TextButton") then
                        TweenService:Create(child, info, {TextTransparency = transparency}):Play()
                    elseif child:IsA("Frame") then
                        TweenService:Create(child, info, {BackgroundTransparency = transparency}):Play()
                    end
                end
            end

            if teleportEnabled then
                -- Teleport rises from the lower slot into Speed Boost's slot.
                modeRow.Visible = true
                modeRow.Position = UDim2.fromOffset(0, 96)
                teleportRowScale.Scale = 0.88
                speedRow.Visible = true
                speedRow.Position = UDim2.fromOffset(0, 0)
                speedRowScale.Scale = 1

                TweenService:Create(modeRow, info, {Position = UDim2.fromOffset(0, 0)}):Play()
                TweenService:Create(teleportRowScale, info, {Scale = 1}):Play()
                TweenService:Create(speedRow, info, {
                    Position = UDim2.fromOffset(0, -18),
                    BackgroundTransparency = 1
                }):Play()
                TweenService:Create(speedRowScale, info, {Scale = 0.82}):Play()
                fadeRow(speedRow, 1)

                task.delay(duration, function()
                    if modeAnimationId == animationId then
                        speedRow.Visible = false
                        speedRow.Position = UDim2.fromOffset(0, 0)
                        speedRow.BackgroundTransparency = 0
                        speedRowScale.Scale = 1
                        for _, child in ipairs(speedRow:GetDescendants()) do
                            if child:IsA("TextLabel") or child:IsA("TextButton") then child.TextTransparency = 0 end
                            if child:IsA("Frame") then child.BackgroundTransparency = 0 end
                        end
                    end
                end)
            else
                -- Teleport returns to the lower slot as Speed Boost reappears above.
                speedRow.Visible = true
                speedRow.Position = UDim2.fromOffset(0, -18)
                speedRowScale.Scale = 0.82
                speedRow.BackgroundTransparency = 1
                fadeRow(speedRow, 1)

                TweenService:Create(speedRow, info, {
                    Position = UDim2.fromOffset(0, 0),
                    BackgroundTransparency = 0
                }):Play()
                TweenService:Create(speedRowScale, info, {Scale = 1}):Play()
                TweenService:Create(modeRow, info, {Position = UDim2.fromOffset(0, 96)}):Play()
                TweenService:Create(teleportRowScale, info, {Scale = 0.88}):Play()

                task.delay(duration, function()
                    if modeAnimationId == animationId then
                        modeRow.Position = UDim2.fromOffset(0, 96)
                        teleportRowScale.Scale = 1
                    end
                end)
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

            if farmEnabled then
                if teleportEnabled then
                    stopSpeedBoost()
                    status.Text = "Auto Teleport mode selected."
                else
                    startSpeedBoost()
                    status.Text = "Speed Boost mode selected."
                end
            end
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
            animateOptions(not enabled)

            if enabled then
                status.Text = teleportEnabled and "Auto Teleport mode selected." or "Speed Boost mode selected."
                updateMode()
            else
                stopSpeedBoost()
                setPickerVisible(false)
                status.Text = "Farm is disabled."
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
            setSpeed(1 + alpha * 9)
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

        setSpeed(1)
        options.Visible = true
        options.Position = UDim2.fromOffset(14, 68)
        modeRow.Visible = true
        card.Size = UDim2.new(1, -36, 0, 280)

        page.AncestryChanged:Connect(function(_, parent)
            if not parent then
                stopSpeedBoost()
                mouse.Icon = previousMouseIcon
                if pickerFollowConnection then pickerFollowConnection:Disconnect() end
                if pickerGui and pickerGui.Parent then pickerGui:Destroy() end
            end
        end)
    end)
end

return GameModule
