local GameModule = {}

function GameModule.Register(api)
    api.AddCategory("Automation", "AUTOMATION", function(page)
        local title = Instance.new("TextLabel")
        title.Name = "AutomationTitle"
        title.BackgroundTransparency = 1
        title.Position = UDim2.fromOffset(18, 16)
        title.Size = UDim2.new(1, -36, 0, 32)
        title.Font = Enum.Font.GothamBold
        title.Text = "AUTOMATION"
        title.TextColor3 = Color3.fromRGB(235, 240, 250)
        title.TextSize = 18
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = page

        local description = Instance.new("TextLabel")
        description.Name = "AutomationDescription"
        description.BackgroundTransparency = 1
        description.Position = UDim2.fromOffset(18, 52)
        description.Size = UDim2.new(1, -36, 0, 24)
        description.Font = Enum.Font.Gotham
        description.Text = "Automation features will be added here."
        description.TextColor3 = Color3.fromRGB(145, 155, 170)
        description.TextSize = 12
        description.TextXAlignment = Enum.TextXAlignment.Left
        description.Parent = page
    end)
end

return GameModule
