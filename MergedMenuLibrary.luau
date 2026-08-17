-- MergedMenuLibrary.luau
-- Reusable Luau UI library for Settings, Farm and Quest panels.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Library = {}
Library.__index = Library

Library.Theme = {
    Background = Color3.fromRGB(12, 16, 15),
    Panel = Color3.fromRGB(24, 27, 26),
    Panel2 = Color3.fromRGB(32, 35, 34),
    Text = Color3.fromRGB(235, 235, 235),
    SubText = Color3.fromRGB(145, 145, 145),
    Accent = Color3.fromRGB(198, 224, 48),
    Stroke = Color3.fromRGB(60, 60, 60)
}

local function make(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function round(object, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, object)
end

local function outline(object, color)
    make("UIStroke", {Color = color or Library.Theme.Stroke, Thickness = 1},
         object)
end

local function text(parent, value, size, color)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Size = size or UDim2.new(1, 0, 0, 22),
        Text = value,
        TextColor3 = color or Library.Theme.Text,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, parent)
end

function Library.new(options)
    options = options or {}

    local self = setmetatable({}, Library)
    self.Values = options.Values or {}
    self.Theme = options.Theme or Library.Theme
    self.Toggles = {}
    self.Pages = {}

    local player = Players.LocalPlayer
    local parent = options.Parent or player:WaitForChild("PlayerGui")

    self.Gui = make("ScreenGui", {
        Name = options.Name or "MergedMenu",
        ResetOnSpawn = false,
        IgnoreGuiInset = true
    }, parent)

    self.Main = make("Frame", {
        BackgroundColor3 = self.Theme.Background,
        Size = options.Size or UDim2.fromOffset(760, 500),
        Position = UDim2.new(0.5, -380, 0.5, -250)
    }, self.Gui)
    round(self.Main, 14)
    outline(self.Main)

    self.Sidebar = make("Frame", {
        BackgroundColor3 = self.Theme.Panel,
        Size = UDim2.new(0, 72, 1, 0)
    }, self.Main)
    round(self.Sidebar, 14)

    local logo =
        text(self.Sidebar, options.Logo or "??", UDim2.new(1, 0, 0, 55))
    logo.TextSize = 28
    logo.TextXAlignment = Enum.TextXAlignment.Center

    self.PageButtons = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -12, 1, -70),
        Position = UDim2.fromOffset(6, 62)
    }, self.Sidebar)
    make("UIListLayout", {
        Padding = UDim.new(0, 6),
        HorizontalAlignment = Enum.HorizontalAlignment.Center
    }, self.PageButtons)

    self.Content = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -104, 1, -28),
        Position = UDim2.fromOffset(80, 12)
    }, self.Main)

    local title = text(self.Content, options.Title or "Merged Farm Menu",
                       UDim2.new(1, 0, 0, 30))
    title.TextSize = 17
    title.Font = Enum.Font.GothamBold

    self.PageContent = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, -38),
        Position = UDim2.fromOffset(0, 38)
    }, self.Content)

    self:_makeDraggable()
    return self
end

function Library:_makeDraggable()
    local dragging = false
    local dragStart
    local startPosition

    self.Main.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPosition = self.Main.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            self.Main.Position = UDim2.new(startPosition.X.Scale,
                                           startPosition.X.Offset + delta.X,
                                           startPosition.Y.Scale,
                                           startPosition.Y.Offset + delta.Y)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

function Library:AddPage(name, icon)
    local page = {}
    page.Library = self
    page.Name = name
    page.Frame = make("ScrollingFrame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 3,
        Visible = #self.Pages == 0
    }, self.PageContent)

    page.Layout = make("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page.Frame)

    page.Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(
        function()
            page.Frame.CanvasSize = UDim2.fromOffset(0, page.Layout
                                                         .AbsoluteContentSize.Y +
                                                         12)
        end)

    local button = make("TextButton", {
        BackgroundColor3 = #self.Pages == 0 and self.Theme.Accent or
            self.Theme.Panel2,
        Size = UDim2.fromOffset(48, 38),
        Text = icon or string.sub(name, 1, 1),
        TextColor3 = self.Theme.Text,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, self.PageButtons)
    round(button, 8)

    button.MouseButton1Click:Connect(function()
        for _, item in ipairs(self.Pages) do
            item.Frame.Visible = item == page
            item.Button.BackgroundColor3 =
                item == page and self.Theme.Accent or self.Theme.Panel2
        end
    end)

    page.Button = button
    table.insert(self.Pages, page)
    return page
end

function Library:AddSection(page, name)
    local section = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        Size = UDim2.new(1, -4, 0, 30)
    }, page.Frame)
    round(section, 7)

    local title = text(section, name:upper(), UDim2.new(1, -20, 1, 0),
                       self.Theme.SubText)
    title.Position = UDim2.fromOffset(10, 0)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 11

    return section
end

function Library:AddToggle(page, options)
    local key = options.Key or options.Name
    local row = make("Frame", {
        BackgroundColor3 = self.Theme.Panel,
        Size = UDim2.new(1, -4, 0, 52)
    }, page.Frame)

    local title = text(row, options.Name, UDim2.new(1, -70, 0, 22))
    title.Position = UDim2.fromOffset(12, 5)

    local subtitle = text(row, options.Description or options.Name,
                          UDim2.new(1, -70, 0, 18), self.Theme.SubText)
    subtitle.Position = UDim2.fromOffset(12, 27)
    subtitle.TextSize = 11

    local button = make("TextButton", {
        BackgroundColor3 = self.Values[key] and self.Theme.Accent or
            self.Theme.Panel2,
        Size = UDim2.fromOffset(38, 20),
        Position = UDim2.new(1, -52, 0.5, -10),
        Text = "",
        AutoButtonColor = false
    }, row)
    round(button, 10)

    local knob = make("Frame", {
        BackgroundColor3 = Color3.fromRGB(245, 245, 245),
        Size = UDim2.fromOffset(14, 14)
    }, button)
    round(knob, 10)

    local function refresh(value)
        self.Values[key] = value
        button.BackgroundColor3 = value and self.Theme.Accent or
                                      self.Theme.Panel2
        knob.Position = value and UDim2.new(1, -17, 0.5, -7) or
                            UDim2.fromOffset(3, 3)
        if options.Callback then options.Callback(value, self.Values) end
    end

    button.MouseButton1Click:Connect(
        function() refresh(not self.Values[key]) end)

    refresh(self.Values[key] == true)
    self.Toggles[key] = refresh
    return row
end

function Library:AddDropdown(page, options)
    local key = options.Key or options.Name
    local row = make("Frame", {
        BackgroundColor3 = self.Theme.Panel,
        Size = UDim2.new(1, -4, 0, 58)
    }, page.Frame)

    local title = text(row, options.Name, UDim2.new(0.55, 0, 1, 0))
    title.Position = UDim2.fromOffset(12, 0)

    local button = make("TextButton", {
        BackgroundColor3 = self.Theme.Panel2,
        Size = UDim2.fromOffset(145, 28),
        Position = UDim2.new(1, -157, 0.5, -14),
        Text = tostring(self.Values[key] or options.Values[1]),
        TextColor3 = self.Theme.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        AutoButtonColor = false
    }, row)
    round(button, 8)

    local index = table.find(options.Values, self.Values[key]) or 1
    button.MouseButton1Click:Connect(function()
        index = index % #options.Values + 1
        self.Values[key] = options.Values[index]
        button.Text = tostring(self.Values[key])
        if options.Callback then
            options.Callback(self.Values[key], self.Values)
        end
    end)

    return row
end

function Library:AddSlider(page, options)
    local key = options.Key or options.Name
    local minValue = options.Min or 1
    local maxValue = options.Max or 100

    local frame = make("Frame", {
        BackgroundColor3 = self.Theme.Panel,
        Size = UDim2.new(1, -4, 0, 68)
    }, page.Frame)

    local title = text(frame, options.Name, UDim2.new(1, -70, 0, 22))
    title.Position = UDim2.fromOffset(12, 7)

    local value = tonumber(self.Values[key]) or options.Default or minValue
    local valueLabel = text(frame, tostring(value), UDim2.fromOffset(55, 22))
    valueLabel.Position = UDim2.new(1, -67, 0, 7)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Center

    local bar = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        Size = UDim2.new(1, -24, 0, 5),
        Position = UDim2.fromOffset(12, 48)
    }, frame)
    round(bar, 5)

    local fill = make("Frame", {
        BackgroundColor3 = self.Theme.Accent,
        Size = UDim2.new((value - minValue) / (maxValue - minValue), 0, 1, 0)
    }, bar)
    round(fill, 5)

    local dragging = false
    local function setValue(x)
        local percent = math.clamp((x - bar.AbsolutePosition.X) /
                                       bar.AbsoluteSize.X, 0, 1)
        value = math.floor(minValue + (maxValue - minValue) * percent)
        self.Values[key] = value
        valueLabel.Text = tostring(value)
        fill.Size = UDim2.new(percent, 0, 1, 0)
        if options.Callback then options.Callback(value, self.Values) end
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            setValue(input.Position.X)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            setValue(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    self.Values[key] = value
    return frame
end

function Library:AddButton(page, options)
    options = options or {}

    local button = make("TextButton", {
        BackgroundColor3 = options.Color or self.Theme.Panel2,
        Size = UDim2.new(1, -4, 0, options.Height or 38),
        Text = options.Name or "Button",
        TextColor3 = self.Theme.Text,
        TextSize = options.TextSize or 13,
        Font = Enum.Font.GothamSemibold,
        AutoButtonColor = false
    }, page.Frame)
    round(button, options.Radius or 8)
    outline(button, options.StrokeColor or self.Theme.Stroke)

    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = options.HoverColor or self.Theme.Accent
    end)

    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = options.Color or self.Theme.Panel2
    end)

    button.MouseButton1Click:Connect(function()
        if options.Callback then options.Callback(self.Values) end
    end)

    return button
end

function Library:AddLabel(page, value, options)
    options = options or {}
    local item = text(page.Frame, value,
                      UDim2.new(1, -4, 0, options.Height or 24),
                      options.Color or self.Theme.SubText)
    item.TextSize = options.TextSize or 12
    item.Font = options.Font or Enum.Font.Gotham
    item.TextXAlignment = options.Align or Enum.TextXAlignment.Left
    return item
end

function Library:AddTab(name, icon) return self:AddPage(name, icon) end

function Library:SetValue(key, value)
    self.Values[key] = value
    if self.Toggles[key] then self.Toggles[key](value) end
end

function Library:GetValue(key) return self.Values[key] end

function Library:Destroy() if self.Gui then self.Gui:Destroy() end end

return Library
