local Library = {
    Options = {},
    Toggles = {},
    Theme = {
        Main = Color3.fromRGB(12, 12, 12),
        Accent = Color3.fromRGB(255, 145, 250), -- Фиолетовый акцент
        Outline = Color3.fromRGB(84, 84, 84),
        Text = Color3.fromRGB(132, 132, 132),
        Font = Enum.Font.Verdana
    },
    ToggleKeybind = Enum.KeyCode.Delete
}

local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

function Library:CreateWindow(Config)
    local Window = {}
    local Title = Config.Title or "mangalhook"
    
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = Title
    ScreenGui.Parent = CoreGui
    Window.Gui = ScreenGui

    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 500, 0, 350)
    MainFrame.Position = UDim2.new(0.5, -250, 0.5, -175)
    MainFrame.BackgroundColor3 = Library.Theme.Main
    MainFrame.BorderSizePixel = 0
    MainFrame.Parent = ScreenGui

    local UIStroke = Instance.new("UIStroke")
    UIStroke.Color = Library.Theme.Outline
    UIStroke.Thickness = 1
    UIStroke.Parent = MainFrame

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, 0, 0, 25)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = Title
    TitleLabel.TextColor3 = Library.Theme.Accent
    TitleLabel.Font = Library.Theme.Font
    TitleLabel.TextSize = 14
    TitleLabel.FontWeight = Enum.FontWeight.Bold
    TitleLabel.Parent = MainFrame

    local TabContainer = Instance.new("Frame")
    TabContainer.Size = UDim2.new(1, 0, 0, 30)
    TabContainer.Position = UDim2.new(0, 0, 1, -30) -- Вкладки снизу, как на фото
    TabContainer.BackgroundColor3 = Library.Theme.Main
    TabContainer.BorderSizePixel = 1
    TabContainer.BorderColor3 = Library.Theme.Outline
    TabContainer.Parent = MainFrame

    local TabUIListLayout = Instance.new("UIListLayout")
    TabUIListLayout.FillDirection = Enum.FillDirection.Horizontal
    TabUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabUIListLayout.Parent = TabContainer

    local ContentContainer = Instance.new("Frame")
    ContentContainer.Size = UDim2.new(1, -20, 1, -65)
    ContentContainer.Position = UDim2.new(0, 10, 0, 30)
    ContentContainer.BackgroundTransparency = 1
    ContentContainer.Parent = MainFrame

    Window.Tabs = {}
    local FirstTab = true

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if input.KeyCode == Library.ToggleKeybind then
            ScreenGui.Enabled = not ScreenGui.Enabled
        end
    end)

    function Window:AddTab(Name)
        local Tab = {}
        
        local TabButton = Instance.new("TextButton")
        TabButton.Size = UDim2.new(0, 80, 1, 0)
        TabButton.BackgroundColor3 = Library.Theme.Main
        TabButton.Text = Name
        TabButton.TextColor3 = Library.Theme.Text
        TabButton.Font = Library.Theme.Font
        TabButton.TextSize = 14
        TabButton.BorderSizePixel = 0
        TabButton.Parent = TabContainer

        local TabContent = Instance.new("ScrollingFrame")
        TabContent.Size = UDim2.new(1, 0, 1, 0)
        TabContent.BackgroundTransparency = 1
        TabContent.ScrollBarThickness = 2
        TabContent.Visible = FirstTab
        TabContent.Parent = ContentContainer

        local ContentLayout = Instance.new("UIListLayout")
        ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
        ContentLayout.Padding = UDim.new(0, 5)
        ContentLayout.Parent = TabContent

        if FirstTab then
            TabButton.TextColor3 = Library.Theme.Accent
            FirstTab = false
        end

        TabButton.MouseButton1Click:Connect(function()
            for _, t in pairs(Window.Tabs) do
                t.Content.Visible = false
                t.Button.TextColor3 = Library.Theme.Text
            end
            TabContent.Visible = true
            TabButton.TextColor3 = Library.Theme.Accent
        end)

        Tab.Content = TabContent
        Tab.Button = TabButton
        table.insert(Window.Tabs, Tab)

        -- ЭЛЕМЕНТЫ ВНУТРИ ВКЛАДКИ
        function Tab:AddToggle(Idx, Config)
            local ToggleInfo = {Value = Config.Default or false}
            Library.Toggles[Idx] = ToggleInfo

            local ToggleFrame = Instance.new("TextButton")
            ToggleFrame.Size = UDim2.new(1, 0, 0, 20)
            ToggleFrame.BackgroundTransparency = 1
            ToggleFrame.Text = ""
            ToggleFrame.Parent = TabContent

            local Indicator = Instance.new("Frame")
            Indicator.Size = UDim2.new(0, 14, 0, 14)
            Indicator.Position = UDim2.new(0, 0, 0.5, -7)
            Indicator.BackgroundColor3 = ToggleInfo.Value and Library.Theme.Accent or Library.Theme.Main
            Indicator.BorderColor3 = Library.Theme.Outline
            Indicator.Parent = ToggleFrame

            local Label = Instance.new("TextLabel")
            Label.Size = UDim2.new(1, -25, 1, 0)
            Label.Position = UDim2.new(0, 25, 0, 0)
            Label.BackgroundTransparency = 1
            Label.Text = Config.Text
            Label.TextColor3 = Library.Theme.Text
            Label.Font = Library.Theme.Font
            Label.TextSize = 13
            Label.TextXAlignment = Enum.TextXAlignment.Left
            Label.Parent = ToggleFrame

            ToggleFrame.MouseButton1Click:Connect(function()
                ToggleInfo.Value = not ToggleInfo.Value
                Indicator.BackgroundColor3 = ToggleInfo.Value and Library.Theme.Accent or Library.Theme.Main
                if Config.Callback then Config.Callback(ToggleInfo.Value) end
            end)

            function ToggleInfo:AddKeyPicker(KeyIdx, KeyConfig)
                local KeyInfo = {Mode = KeyConfig.Mode or "Toggle", Key = KeyConfig.Default}
                Library.Options[KeyIdx] = KeyInfo

                local KeyLabel = Instance.new("TextButton")
                KeyLabel.Size = UDim2.new(0, 40, 1, 0)
                KeyLabel.Position = UDim2.new(1, -40, 0, 0)
                KeyLabel.BackgroundTransparency = 1
                KeyLabel.Text = KeyInfo.Key == "None" and "None" or KeyInfo.Key
                KeyLabel.TextColor3 = Library.Theme.Text
                KeyLabel.Font = Library.Theme.Font
                KeyLabel.TextSize = 12
                KeyLabel.Parent = ToggleFrame

                local Binding = false
                KeyLabel.MouseButton1Click:Connect(function()
                    Binding = true
                    KeyLabel.Text = "..."
                end)

                -- Смена мода на правый клик (Always/Toggle/Hold)
                KeyLabel.MouseButton2Click:Connect(function()
                    if KeyInfo.Mode == "Toggle" then KeyInfo.Mode = "Hold"
                    elseif KeyInfo.Mode == "Hold" then KeyInfo.Mode = "Always"
                    else KeyInfo.Mode = "Toggle" end
                    -- В реальном интерфейсе здесь нужно показывать UI-подсказку
                end)

                UserInputService.InputBegan:Connect(function(input)
                    if Binding and input.UserInputType == Enum.UserInputType.Keyboard then
                        KeyInfo.Key = input.KeyCode.Name
                        KeyLabel.Text = KeyInfo.Key
                        Binding = false
                    elseif not Binding and input.KeyCode.Name == KeyInfo.Key then
                        if KeyInfo.Mode == "Toggle" then
                            ToggleInfo.Value = not ToggleInfo.Value
                            Indicator.BackgroundColor3 = ToggleInfo.Value and Library.Theme.Accent or Library.Theme.Main
                            if Config.Callback then Config.Callback(ToggleInfo.Value) end
                        elseif KeyInfo.Mode == "Hold" then
                            ToggleInfo.Value = true
                            Indicator.BackgroundColor3 = Library.Theme.Accent
                            if Config.Callback then Config.Callback(true) end
                        end
                    end
                end)

                UserInputService.InputEnded:Connect(function(input)
                    if not Binding and input.KeyCode.Name == KeyInfo.Key and KeyInfo.Mode == "Hold" then
                        ToggleInfo.Value = false
                        Indicator.BackgroundColor3 = Library.Theme.Main
                        if Config.Callback then Config.Callback(false) end
                    end
                end)

                return ToggleInfo
            end

            return ToggleInfo
        end

        function Tab:AddSlider(Idx, Config)
            Library.Options[Idx] = {Value = Config.Default or Config.Min}

            local SliderFrame = Instance.new("Frame")
            SliderFrame.Size = UDim2.new(1, 0, 0, 35)
            SliderFrame.BackgroundTransparency = 1
            SliderFrame.Parent = TabContent

            local Label = Instance.new("TextLabel")
            Label.Size = UDim2.new(1, 0, 0, 15)
            Label.BackgroundTransparency = 1
            Label.Text = Config.Text .. ": " .. tostring(Library.Options[Idx].Value)
            Label.TextColor3 = Library.Theme.Text
            Label.Font = Library.Theme.Font
            Label.TextSize = 13
            Label.TextXAlignment = Enum.TextXAlignment.Left
            Label.Parent = SliderFrame

            local Bar = Instance.new("TextButton")
            Bar.Size = UDim2.new(1, 0, 0, 10)
            Bar.Position = UDim2.new(0, 0, 0, 20)
            Bar.BackgroundColor3 = Library.Theme.Main
            Bar.BorderColor3 = Library.Theme.Outline
            Bar.Text = ""
            Bar.Parent = SliderFrame

            local Fill = Instance.new("Frame")
            Fill.Size = UDim2.new((Library.Options[Idx].Value - Config.Min) / (Config.Max - Config.Min), 0, 1, 0)
            Fill.BackgroundColor3 = Library.Theme.Accent
            Fill.BorderSizePixel = 0
            Fill.Parent = Bar

            local Dragging = false
            local function Update(input)
                local pos = math.clamp((input.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
                local val = Config.Min + (Config.Max - Config.Min) * pos
                val = math.floor(val) -- Простейший Rounding
                
                Fill.Size = UDim2.new(pos, 0, 1, 0)
                Label.Text = Config.Text .. ": " .. tostring(val)
                Library.Options[Idx].Value = val
                if Config.Callback then Config.Callback(val) end
            end

            Bar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then Dragging = true; Update(input) end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then Dragging = false end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then Update(input) end
            end)
        end

        function Tab:AddDropdown(Idx, Config)
            Library.Options[Idx] = {Value = Config.Default}

            local DropFrame = Instance.new("Frame")
            DropFrame.Size = UDim2.new(1, 0, 0, 45)
            DropFrame.BackgroundTransparency = 1
            DropFrame.Parent = TabContent

            local Label = Instance.new("TextLabel")
            Label.Size = UDim2.new(1, 0, 0, 15)
            Label.BackgroundTransparency = 1
            Label.Text = Config.Text
            Label.TextColor3 = Library.Theme.Text
            Label.Font = Library.Theme.Font
            Label.TextSize = 13
            Label.TextXAlignment = Enum.TextXAlignment.Left
            Label.Parent = DropFrame

            local Button = Instance.new("TextButton")
            Button.Size = UDim2.new(1, 0, 0, 20)
            Button.Position = UDim2.new(0, 0, 0, 20)
            Button.BackgroundColor3 = Library.Theme.Main
            Button.BorderColor3 = Library.Theme.Outline
            Button.Text = tostring(Config.Values[Config.Default] or "Выбрать")
            Button.TextColor3 = Library.Theme.Text
            Button.Font = Library.Theme.Font
            Button.TextSize = 13
            Button.Parent = DropFrame
            
            -- В реальном дропдауне здесь создается скролл-фрейм поверх всего UI.
            -- Для базы: смена значения по клику (цикличная)
            local currentIdx = Config.Default
            Button.MouseButton1Click:Connect(function()
                currentIdx = currentIdx + 1
                if currentIdx > #Config.Values then currentIdx = 1 end
                local val = Config.Values[currentIdx]
                Button.Text = val
                Library.Options[Idx].Value = val
                if Config.Callback then Config.Callback(val) end
            end)
        end

        return Tab
    end

    return Window
end

return Library
