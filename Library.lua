-- [[ mangalhook Кастомное Ядро Библиотеки ]]
local Library = {
    Options = {},
    Toggles = {},
    Registry = {},
    Theme = {
        Main = Color3.fromRGB(12, 12, 12),
        Accent = Color3.fromRGB(255, 145, 250), -- Твой фиолетовый акцент
        Outline = Color3.fromRGB(84, 84, 84),
        Text = Color3.fromRGB(132, 132, 132),
        Font = Enum.Font.Verdana
    },
    ToggleKeybind = Enum.KeyCode.Delete,
    Folder = "mangalhook"
}

local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local targetParent
if gethui then targetParent = gethui()
else
    local success, coreGui = pcall(function() return game:GetService("CoreGui") end)
    targetParent = (success and coreGui) or Players.LocalPlayer:WaitForChild("PlayerGui")
end

function Library:CreateWindow(Config)
    local Window = { Tabs = {}, ActiveTab = nil }
    local Title = Config.Title or "mangalhook"
    
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = Title
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = targetParent
    Window.Gui = ScreenGui

    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 450, 0, 420)
    MainFrame.Position = UDim2.new(0.5, -225, 0.5, -210)
    MainFrame.BackgroundColor3 = Library.Theme.Main
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.Draggable = true
    MainFrame.Parent = ScreenGui

    local UIStroke = Instance.new("UIStroke")
    UIStroke.Color = Library.Theme.Outline
    UIStroke.Thickness = 1.5
    UIStroke.Parent = MainFrame

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, 0, 0, 30)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = Title
    TitleLabel.TextColor3 = Library.Theme.Text
    TitleLabel.Font = Library.Theme.Font
    TitleLabel.TextSize = 14
    TitleLabel.FontWeight = Enum.FontWeight.Bold
    TitleLabel.Parent = MainFrame

    -- Декоративная тонкая полоса под титлом
    local Line = Instance.new("Frame")
    Line.Size = UDim2.new(1, 0, 0, 1)
    Line.Position = UDim2.new(0, 0, 0, 30)
    Line.BackgroundColor3 = Library.Theme.Outline
    Line.BorderSizePixel = 0
    Line.Parent = MainFrame

    local TabContainer = Instance.new("Frame")
    TabContainer.Size = UDim2.new(1, 0, 0, 32)
    TabContainer.Position = UDim2.new(0, 0, 1, -32) -- Вкладки строго снизу
    TabContainer.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
    TabContainer.BorderSizePixel = 0
    TabContainer.Parent = MainFrame
    
    local TabLine = Instance.new("Frame")
    TabLine.Size = UDim2.new(1, 0, 0, 1)
    TabLine.Position = UDim2.new(0, 0, 0, 0)
    TabLine.BackgroundColor3 = Library.Theme.Outline
    TabLine.BorderSizePixel = 0
    TabLine.Parent = TabContainer

    local TabUIListLayout = Instance.new("UIListLayout")
    TabUIListLayout.FillDirection = Enum.FillDirection.Horizontal
    TabUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabUIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    TabUIListLayout.Parent = TabContainer

    local ContentContainer = Instance.new("Frame")
    ContentContainer.Size = UDim2.new(1, -24, 1, -80)
    ContentContainer.Position = UDim2.new(0, 12, 0, 40)
    ContentContainer.BackgroundTransparency = 1
    ContentContainer.Parent = MainFrame

    UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == Library.ToggleKeybind then
            ScreenGui.Enabled = not ScreenGui.Enabled
        end
    end)

    function Window:AddTab(Name)
        local Tab = { Elements = {} }
        
        local TabButton = Instance.new("TextButton")
        TabButton.Size = UDim2.new(0, 70, 1, 0)
        TabButton.BackgroundTransparency = 1
        TabButton.Text = Name:lower()
        TabButton.TextColor3 = Library.Theme.Text
        TabButton.Font = Library.Theme.Font
        TabButton.TextSize = 13
        TabButton.Parent = TabContainer

        local TabContent = Instance.new("ScrollingFrame")
        TabContent.Size = UDim2.new(1, 0, 1, 0)
        TabContent.BackgroundTransparency = 1
        TabContent.ScrollBarThickness = 2
        TabContent.ScrollBarImageColor3 = Library.Theme.Outline
        TabContent.Visible = false
        TabContent.CanvasSize = UDim2.new(0, 0, 0, 0)
        TabContent.Parent = ContentContainer

        local ContentLayout = Instance.new("UIListLayout")
        ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
        ContentLayout.Padding = UDim.new(0, 10)
        ContentLayout.Parent = TabContent
        
        ContentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            TabContent.CanvasSize = UDim2.new(0, 0, 0, ContentLayout.AbsoluteContentSize.Y + 10)
        end)

        if not Window.ActiveTab then
            Window.ActiveTab = Tab
            TabContent.Visible = true
            TabButton.TextColor3 = Library.Theme.Accent
            TabButton.FontWeight = Enum.FontWeight.Bold
        end

        TabButton.MouseButton1Click:Connect(function()
            for _, t in pairs(Window.Tabs) do
                t.Content.Visible = false
                t.Button.TextColor3 = Library.Theme.Text
                t.Button.FontWeight = Enum.FontWeight.Regular
            end
            TabContent.Visible = true
            TabButton.TextColor3 = Library.Theme.Accent
            TabButton.FontWeight = Enum.FontWeight.Bold
        end)

        Tab.Content = TabContent
        Tab.Button = TabButton
        Window.Tabs[Name] = Tab

        -- МЕТОД: ДОБАВИТЬ ТОГЛ
        function Tab:AddToggle(Idx, Config)
            local ToggleInfo = { Value = Config.Default or false, Callback = Config.Callback }
            Library.Toggles[Idx] = ToggleInfo
            Library.Registry[Idx] = ToggleInfo

            local ToggleFrame = Instance.new("TextButton")
            ToggleFrame.Size = UDim2.new(1, 0, 0, 20)
            ToggleFrame.BackgroundTransparency = 1
            ToggleFrame.Text = ""
            ToggleFrame.Parent = TabContent

            local Box = Instance.new("Frame")
            Box.Size = UDim2.new(0, 10, 0, 10)
            Box.Position = UDim2.new(0, 2, 0.5, -5)
            Box.BackgroundColor3 = ToggleInfo.Value and Library.Theme.Accent or Library.Theme.Main
            Box.BorderColor3 = Library.Theme.Outline
            Box.Parent = ToggleFrame

            local Label = Instance.new("TextLabel")
            Label.Size = UDim2.new(1, -25, 1, 0)
            Label.Position = UDim2.new(0, 20, 0, 0)
            Label.BackgroundTransparency = 1
            Label.Text = Config.Text:lower()
            Label.TextColor3 = Library.Theme.Text
            Label.Font = Library.Theme.Font
            Label.TextSize = 13
            Label.TextXAlignment = Enum.TextXAlignment.Left
            Label.Parent = ToggleFrame

            local function UpdateVisual()
                Box.BackgroundColor3 = ToggleInfo.Value and Library.Theme.Accent or Library.Theme.Main
            end

            ToggleFrame.MouseButton1Click:Connect(function()
                ToggleInfo.Value = not ToggleInfo.Value
                UpdateVisual()
                if ToggleInfo.Callback then ToggleInfo.Callback(ToggleInfo.Value) end
            end)

            function ToggleInfo:Set(val)
                ToggleInfo.Value = val
                UpdateVisual()
                if ToggleInfo.Callback then ToggleInfo.Callback(val) end
            end

            -- ВСТРОЕННЫЙ КЕЙПИКЕР (Always / Toggle / Hold)
            function ToggleInfo:AddKeyPicker(KeyIdx, KeyConfig)
                local KeyInfo = { Key = KeyConfig.Default or "None", Mode = KeyConfig.Mode or "Toggle" }
                Library.Options[KeyIdx] = KeyInfo
                Library.Registry[KeyIdx] = KeyInfo

                local KeyButton = Instance.new("TextButton")
                KeyButton.Size = UDim2.new(0, 60, 1, 0)
                KeyButton.Position = UDim2.new(1, -60, 0, 0)
                KeyButton.BackgroundTransparency = 1
                KeyButton.Text = string.format("%s (%s)", KeyInfo.Key:lower(), KeyInfo.Mode:lower())
                KeyButton.TextColor3 = Library.Theme.Outline
                KeyButton.Font = Library.Theme.Font
                KeyButton.TextSize = 11
                KeyButton.TextXAlignment = Enum.TextXAlignment.Right
                KeyButton.Parent = ToggleFrame

                local Binding = false
                KeyButton.MouseButton1Click:Connect(function()
                    Binding = true
                    KeyButton.Text = "..."
                end)

                -- Переключение режимов по Правому Клику Мыши (ПКМ)
                KeyButton.MouseButton2Click:Connect(function()
                    if KeyInfo.Mode == "Toggle" then KeyInfo.Mode = "Hold"
                    elseif KeyInfo.Mode == "Hold" then KeyInfo.Mode = "Always"
                    else KeyInfo.Mode = "Toggle" end
                    KeyButton.Text = string.format("%s (%s)", KeyInfo.Key:lower(), KeyInfo.Mode:lower())
                end)

                UserInputService.InputBegan:Connect(function(input, processed)
                    if processed then return end
                    if Binding and input.UserInputType == Enum.UserInputType.Keyboard then
                        KeyInfo.Key = input.KeyCode.Name
                        KeyButton.Text = string.format("%s (%s)", KeyInfo.Key:lower(), KeyInfo.Mode:lower())
                        Binding = false
                    elseif not Binding and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == KeyInfo.Key then
                        if KeyInfo.Mode == "Toggle" then
                            ToggleInfo:Set(not ToggleInfo.Value)
                        elseif KeyInfo.Mode == "Hold" then
                            ToggleInfo:Set(true)
                        elseif KeyInfo.Mode == "Always" then
                            ToggleInfo:Set(true)
                        end
                    end
                end)

                UserInputService.InputEnded:Connect(function(input)
                    if not Binding and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == KeyInfo.Key then
                        if KeyInfo.Mode == "Hold" then
                            ToggleInfo:Set(false)
                        end
                    end
                end)

                function KeyInfo:Set(newKey, newMode)
                    KeyInfo.Key = newKey or KeyInfo.Key
                    KeyInfo.Mode = newMode or KeyInfo.Mode
                    KeyButton.Text = string.format("%s (%s)", KeyInfo.Key:lower(), KeyInfo.Mode:lower())
                end
                return ToggleInfo
            end
            return ToggleInfo
        end

        -- МЕТОД: ДОБАВИТЬ ПОЛЗУНОК
        function Tab:AddSlider(Idx, Config)
            local SliderInfo = { Value = Config.Default or Config.Min, Min = Config.Min, Max = Config.Max, Callback = Config.Callback }
            Library.Options[Idx] = SliderInfo
            Library.Registry[Idx] = SliderInfo

            local SliderFrame = Instance.new("Frame")
            SliderFrame.Size = UDim2.new(1, 0, 0, 36)
            SliderFrame.BackgroundTransparency = 1
            SliderFrame.Parent = TabContent

            local Label = Instance.new("TextLabel")
            Label.Size = UDim2.new(1, 0, 0, 16)
            Label.BackgroundTransparency = 1
            Label.Text = string.format("%s: %s", Config.Text:lower(), tostring(SliderInfo.Value))
            Label.TextColor3 = Library.Theme.Text
            Label.Font = Library.Theme.Font
            Label.TextSize = 13
            Label.TextXAlignment = Enum.TextXAlignment.Left
            Label.Parent = SliderFrame

            local SliderBar = Instance.new("TextButton")
            SliderBar.Size = UDim2.new(1, -4, 0, 8)
            SliderBar.Position = UDim2.new(0, 2, 0, 20)
            SliderBar.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
            SliderBar.BorderColor3 = Library.Theme.Outline
            SliderBar.Text = ""
            SliderBar.Parent = SliderFrame

            local Fill = Instance.new("Frame")
            Fill.Size = UDim2.new((SliderInfo.Value - Config.Min) / (Config.Max - Config.Min), 0, 1, 0)
            Fill.BackgroundColor3 = Library.Theme.Accent
            Fill.BorderSizePixel = 0
            Fill.Parent = SliderBar

            local function Update(input)
                local pct = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
                local val = math.floor(Config.Min + (Config.Max - Config.Min) * pct)
                SliderInfo.Value = val
                Fill.Size = UDim2.new(pct, 0, 1, 0)
                Label.Text = string.format("%s: %s", Config.Text:lower(), tostring(val))
                if SliderInfo.Callback then SliderInfo.Callback(val) end
            end

            local Dragging = false
            SliderBar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then Dragging = true Update(input) end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then Dragging = false end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then Update(input) end
            end)

            function SliderInfo:Set(val)
                SliderInfo.Value = math.clamp(val, Config.Min, Config.Max)
                local pct = (SliderInfo.Value - Config.Min) / (Config.Max - Config.Min)
                Fill.Size = UDim2.new(pct, 0, 1, 0)
                Label.Text = string.format("%s: %s", Config.Text:lower(), tostring(SliderInfo.Value))
                if SliderInfo.Callback then SliderInfo.Callback(SliderInfo.Value) end
            end
            return SliderInfo
        end

        -- МЕТОД: ДОБАВИТЬ ПОЛНОЦЕННЫЙ ДРОПДАУН
        function Tab:AddDropdown(Idx, Config)
            local DropdownInfo = { Value = Config.Values[Config.Default or 1], Callback = Config.Callback, List = Config.Values }
            Library.Options[Idx] = DropdownInfo
            Library.Registry[Idx] = DropdownInfo

            local DropdownFrame = Instance.new("Frame")
            DropdownFrame.Size = UDim2.new(1, 0, 0, 42)
            DropdownFrame.BackgroundTransparency = 1
            DropdownFrame.Parent = TabContent

            local Label = Instance.new("TextLabel")
            Label.Size = UDim2.new(1, 0, 0, 16)
            Label.BackgroundTransparency = 1
            Label.Text = Config.Text:lower()
            Label.TextColor3 = Library.Theme.Text
            Label.Font = Library.Theme.Font
            Label.TextSize = 13
            Label.TextXAlignment = Enum.TextXAlignment.Left
            Label.Parent = DropdownFrame

            local Trigger = Instance.new("TextButton")
            Trigger.Size = UDim2.new(1, -4, 0, 20)
            Trigger.Position = UDim2.new(0, 2, 0, 18)
            Trigger.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
            Trigger.BorderColor3 = Library.Theme.Outline
            Trigger.Text = tostring(DropdownInfo.Value):lower()
            Trigger.TextColor3 = Library.Theme.Text
            Trigger.Font = Library.Theme.Font
            Trigger.TextSize = 12
            Trigger.Parent = DropdownFrame

            local ListContainer = Instance.new("Frame")
            ListContainer.Size = UDim2.new(1, 0, 0, #Config.Values * 20)
            ListContainer.Position = UDim2.new(0, 0, 1, 2)
            ListContainer.BackgroundColor3 = Library.Theme.Main
            ListContainer.BorderColor3 = Library.Theme.Outline
            ListContainer.Visible = false
            ListContainer.ZIndex = 100
            ListContainer.Parent = Trigger

            local ListLayout = Instance.new("UIListLayout")
            ListLayout.Parent = ListContainer

            for i, val in ipairs(Config.Values) do
                local OptBtn = Instance.new("TextButton")
                OptBtn.Size = UDim2.new(1, 0, 0, 20)
                OptBtn.BackgroundTransparency = 1
                OptBtn.Text = tostring(val):lower()
                OptBtn.TextColor3 = Library.Theme.Text
                OptBtn.Font = Library.Theme.Font
                OptBtn.TextSize = 12
                OptBtn.ZIndex = 101
                OptBtn.Parent = ListContainer

                OptBtn.MouseButton1Click:Connect(function()
                    DropdownInfo.Value = val
                    Trigger.Text = tostring(val):lower()
                    ListContainer.Visible = false
                    if DropdownInfo.Callback then DropdownInfo.Callback(val) end
                end)
            end

            Trigger.MouseButton1Click:Connect(function()
                ListContainer.Visible = not ListContainer.Visible
            end)

            function DropdownInfo:Set(val)
                DropdownInfo.Value = val
                Trigger.Text = tostring(val):lower()
                if DropdownInfo.Callback then DropdownInfo.Callback(val) end
            end
            return DropdownInfo
        end

        -- МЕТОД: ДОБАВИТЬ КНОПКУ (Для конфигов / Unload)
        function Tab:AddButton(Text, Callback)
            local Button = Instance.new("TextButton")
            Button.Size = UDim2.new(1, -4, 0, 24)
            Button.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
            Button.BorderColor3 = Library.Theme.Outline
            Button.Text = Text:lower()
            Button.TextColor3 = Library.Theme.Text
            Button.Font = Library.Theme.Font
            Button.TextSize = 13
            Button.Parent = TabContent
            
            Button.MouseButton1Click:Connect(Callback)
        end

        return Tab
    end

    -- ВСТРОЕННЫЙ МЕНЕДЖЕР КОНФИГОВ (Save / Load)
    function Window:BuildConfigSection(Tab)
        Tab:AddButton("сохранить конфиг", function()
            if not isfolder(Library.Folder) then makefolder(Library.Folder) end
            local data = {}
            for idx, item in pairs(Library.Registry) do
                data[idx] = { Value = item.Value, Mode = item.Mode, Key = item.Key }
            end
            writefile(Library.Folder .. "/config.json", HttpService:JSONEncode(data))
        end)

        Tab:AddButton("загрузить конфиг", function()
            local path = Library.Folder .. "/config.json"
            if isfile(path) then
                local data = HttpService:JSONDecode(readfile(path))
                for idx, saved in pairs(data) do
                    local item = Library.Registry[idx]
                    if item then
                        if saved.Value ~= nil then item:Set(saved.Value) end
                        if saved.Key ~= nil then item:Set(saved.Key, saved.Mode) end
                    end
                end
            end
        end)
    end

    function Library:Unload()
        ScreenGui:Destroy()
    end

    return Window
end

return Library
