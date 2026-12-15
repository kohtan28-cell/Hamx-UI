-- Hamx UI smoke test (visual-only, Roblox Studio safe)
-- Put this LocalScript in StarterPlayer > StarterPlayerScripts in your own experience.
-- This recreates a dark, code-font UI layout; it does not load any external UI library,
-- use executor APIs, change gameplay, target players, or send remote events.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("HamxUITest")
if oldGui then oldGui:Destroy() end

local ACCENT_DEFAULT = Color3.fromRGB(153, 114, 248)
local BG = Color3.fromRGB(20, 20, 20)
local PANEL = Color3.fromRGB(30, 30, 30)
local BORDER = Color3.fromRGB(60, 60, 60)
local LABEL = Color3.fromRGB(210, 210, 210)
local accent = ACCENT_DEFAULT
local accentTargets = {}

local function registerAccent(instance, property)
    table.insert(accentTargets, {instance, property})
    instance[property] = accent
end

local function setAccent(color)
    accent = color
    for _, entry in ipairs(accentTargets) do
        local instance, property = entry[1], entry[2]
        if instance and instance.Parent then instance[property] = color end
    end
end

local function new(className, properties, parent)
    local instance = Instance.new(className)
    for property, value in pairs(properties or {}) do instance[property] = value end
    instance.Parent = parent
    return instance
end

local gui = new("ScreenGui", {
    Name = "HamxUITest",
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    DisplayOrder = 50,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local window = new("ImageButton", {
    Name = "MainWindow",
    AutoButtonColor = false,
    Active = true,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(500, 600),
    BackgroundColor3 = BG,
    BorderColor3 = Color3.new(0, 0, 0),
    Image = "rbxassetid://2454009026",
    ImageColor3 = Color3.new(0, 0, 0),
    ImageTransparency = 0.72,
    ScaleType = Enum.ScaleType.Tile,
    TileSize = UDim2.fromOffset(180, 180),
    Visible = true,
    ZIndex = 1,
}, gui)

local scale = new("UIScale", {Scale = 1}, window)
local notificationScale
local function resizeToViewport()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local size = camera.ViewportSize
    local factor = math.min(1, math.max(0.45, (size.X - 20) / 500), math.max(0.45, (size.Y - 20) / 600))
    scale.Scale = factor
    window.Position = UDim2.fromScale(0.5, 0.5)
    if notificationScale then notificationScale.Scale = factor end
end
if Workspace.CurrentCamera then
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeToViewport)
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if Workspace.CurrentCamera then
        Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeToViewport)
        resizeToViewport()
    end
end)
resizeToViewport()

local top = new("Frame", {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, 50),
    BackgroundColor3 = PANEL,
    BorderColor3 = Color3.new(0, 0, 0),
    ZIndex = 2,
}, window)

new("ImageLabel", {
    Name = "TopTexture",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Image = "rbxassetid://2454009026",
    ImageColor3 = Color3.new(0, 0, 0),
    ImageTransparency = 0.7,
    ScaleType = Enum.ScaleType.Tile,
    TileSize = UDim2.fromOffset(140, 140),
    ZIndex = 2,
}, top)

new("TextLabel", {
    Name = "Title",
    Position = UDim2.new(0, 6, 0, -1),
    Size = UDim2.new(0, 230, 0, 22),
    BackgroundTransparency = 1,
    Text = "Hamx",
    Font = Enum.Font.Code,
    TextSize = 18,
    TextColor3 = Color3.new(1, 1, 1),
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4,
}, window)

local accentLine = new("Frame", {
    Name = "AccentLine",
    Position = UDim2.new(0, 0, 0, 24),
    Size = UDim2.new(1, 0, 0, 1),
    BorderSizePixel = 0,
    ZIndex = 4,
}, window)
registerAccent(accentLine, "BackgroundColor3")

local closeButton = new("TextButton", {
    Name = "Close",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -6, 0, 3),
    Size = UDim2.fromOffset(24, 19),
    BackgroundTransparency = 1,
    Text = "×",
    Font = Enum.Font.Code,
    TextSize = 21,
    TextColor3 = Color3.fromRGB(220, 220, 220),
    ZIndex = 5,
}, window)

local tabHolder = new("Frame", {
    Name = "Tabs",
    Position = UDim2.new(0, 5, 0, 21),
    Size = UDim2.new(1, -35, 0, 29),
    BackgroundTransparency = 1,
    ZIndex = 4,
}, window)
local tabHighlight = new("Frame", {
    Name = "TabHighlight",
    Position = UDim2.new(0, 0, 1, -2),
    Size = UDim2.new(0, 0, 0, 2),
    BorderSizePixel = 0,
    ZIndex = 6,
}, tabHolder)
registerAccent(tabHighlight, "BackgroundColor3")

local columnHolder = new("Frame", {
    Name = "ColumnHolder",
    Position = UDim2.new(0, 5, 0, 55),
    Size = UDim2.new(1, -10, 1, -60),
    BackgroundTransparency = 1,
    ZIndex = 2,
}, window)

local tooltip = new("TextLabel", {
    Name = "Tooltip",
    Visible = false,
    BackgroundColor3 = PANEL,
    BorderColor3 = Color3.new(0, 0, 0),
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.Code,
    TextSize = 15,
    Text = "",
    ZIndex = 20,
    Size = UDim2.new(0, 180, 0, 24),
}, gui)

local reopen = new("TextButton", {
    Name = "Reopen",
    Visible = false,
    Position = UDim2.fromOffset(12, 72),
    Size = UDim2.fromOffset(130, 32),
    BackgroundColor3 = PANEL,
    BorderColor3 = Color3.new(0, 0, 0),
    Text = "Open Hamx UI",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.Code,
    TextSize = 14,
    ZIndex = 10,
}, gui)

local notificationOrder = 0
local notificationHolder = new("Frame", {
    Name = "Notifications",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -6, 0, 6),
    Size = UDim2.new(0, 300, 1, -12),
    BackgroundTransparency = 1,
    ZIndex = 30,
}, gui)
notificationScale = new("UIScale", {Scale = 1}, notificationHolder)
notificationScale.Scale = scale.Scale
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Vertical,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Top,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 6),
}, notificationHolder)

local function notify(titleText, messageText, duration)
    notificationOrder += 1
    titleText = tostring(titleText or "Hamx")
    messageText = tostring(messageText or "Notification")
    duration = math.max(0.5, tonumber(duration) or 5)

    local titleHeight = math.max(18, TextService:GetTextSize(titleText, 15, Enum.Font.Code, Vector2.new(276, 1000)).Y)
    local messageHeight = math.max(18, TextService:GetTextSize(messageText, 14, Enum.Font.Code, Vector2.new(276, 1000)).Y)
    local cardHeight = 8 + titleHeight + 4 + messageHeight + 8 + 7

    local toastArea = new("Frame", {
        Name = "Notification_" .. notificationOrder,
        LayoutOrder = notificationOrder,
        Size = UDim2.new(1, 0, 0, cardHeight),
        BackgroundTransparency = 1,
        ZIndex = 31,
    }, notificationHolder)
    local toast = new("Frame", {
        Name = "Card",
        Position = UDim2.new(1, 8, 0, 0),
        Size = UDim2.new(1, 0, 0, cardHeight),
        BackgroundColor3 = Color3.fromRGB(25, 25, 25),
        BorderSizePixel = 0,
        ZIndex = 32,
    }, toastArea)
    new("UICorner", {CornerRadius = UDim.new(0, 4)}, toast)
    new("UIStroke", {Color = Color3.fromRGB(40, 40, 40), Thickness = 1}, toast)
    new("TextLabel", {
        Name = "Title",
        Position = UDim2.new(0, 8, 0, 8),
        Size = UDim2.new(1, -16, 0, titleHeight),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 15,
        Font = Enum.Font.Code,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        ZIndex = 33,
    }, toast)
    new("TextLabel", {
        Name = "Message",
        Position = UDim2.new(0, 8, 0, 8 + titleHeight + 4),
        Size = UDim2.new(1, -16, 0, messageHeight),
        BackgroundTransparency = 1,
        Text = messageText,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 14,
        Font = Enum.Font.Code,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 33,
    }, toast)
    local timerHolder = new("Frame", {
        Name = "TimerHolder",
        Position = UDim2.new(0, 8, 1, -11),
        Size = UDim2.new(1, -16, 0, 7),
        BackgroundTransparency = 1,
        ZIndex = 33,
    }, toast)
    local timerBar = new("Frame", {
        Position = UDim2.new(0, 0, 0, 3),
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = Color3.fromRGB(15, 15, 15),
        BorderColor3 = Color3.fromRGB(40, 40, 40),
        BorderSizePixel = 1,
        ZIndex = 33,
    }, timerHolder)
    local timerFill = new("Frame", {
        Name = "TimerFill",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
        ZIndex = 34,
    }, timerBar)
    registerAccent(timerFill, "BackgroundColor3")

    TweenService:Create(toast, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0),
    }):Play()
    TweenService:Create(timerFill, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
        Size = UDim2.fromScale(0, 1),
    }):Play()

    task.delay(duration, function()
        if not toastArea.Parent then return end
        TweenService:Create(toast, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.new(1, 8, 0, 0),
        }):Play()
        task.wait(0.3)
        if toastArea.Parent then toastArea:Destroy() end
    end)
    print("[Hamx] " .. titleText .. ": " .. messageText)
end

local pages = {}
local activePage
local activeTabButton
local tabOffset = 0

local function switchPage(page, tabButton)
    for _, item in ipairs(pages) do item.Root.Visible = item == page end
    if activeTabButton then activeTabButton.TextColor3 = Color3.new(1, 1, 1) end
    activePage = page
    activeTabButton = tabButton
    tabButton.TextColor3 = accent
    tabHighlight.Position = UDim2.new(0, tabButton.Position.X.Offset, 1, -2)
    tabHighlight.Size = UDim2.new(0, tabButton.AbsoluteSize.X, 0, 2)
end

local function createPage(name)
    local measured = TextService:GetTextSize(name, 15, Enum.Font.Code, Vector2.new(1000, 24)).X + 10
    local button = new("TextButton", {
        Name = name .. "Tab",
        Position = UDim2.new(0, tabOffset, 0, 0),
        Size = UDim2.new(0, measured, 0, 28),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 15,
        Font = Enum.Font.Code,
        TextWrapped = true,
        ClipsDescendants = true,
        ZIndex = 5,
    }, tabHolder)
    tabOffset += measured

    local root = new("Frame", {
        Name = name .. "Page",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 2,
    }, columnHolder)

    local page = {Root = root, Columns = {}, Button = button}
    table.insert(pages, page)
    button.Activated:Connect(function() switchPage(page, button) end)
    return page
end

local function createColumn(page, index)
    local column = new("ScrollingFrame", {
        Name = "Column" .. index,
        Position = UDim2.new(0, 6 + ((index - 1) * 239), 0, 2),
        Size = UDim2.new(0, 233, 1, -4),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarImageColor3 = Color3.new(0, 0, 0),
        ScrollBarThickness = 4,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ZIndex = 2,
    }, page.Root)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 2),
    }, column)
    new("UIListLayout", {
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 12),
    }, column)
    table.insert(page.Columns, column)
    return column
end

local function createSection(column, titleText)
    local section = new("Frame", {
        Name = titleText:gsub("%s+", "") .. "Section",
        Size = UDim2.new(1, -4, 0, 16),
        BackgroundColor3 = PANEL,
        BorderColor3 = Color3.new(0, 0, 0),
        ClipsDescendants = false,
        ZIndex = 2,
    }, column)
    local contentY = 8
    local order = #column:GetChildren()

    new("Frame", {
        Name = "InnerBorder",
        Position = UDim2.new(0, 1, 0, 1),
        Size = UDim2.new(1, -2, 1, -2),
        BackgroundTransparency = 1,
        BorderColor3 = BORDER,
        ZIndex = 2,
    }, section)
    local topLine = new("Frame", {
        Name = "AccentTopLine",
        Size = UDim2.new(1, 0, 0, 1),
        BorderSizePixel = 0,
        ZIndex = 3,
    }, section)
    registerAccent(topLine, "BackgroundColor3")

    local titleWidth = TextService:GetTextSize(titleText, 15, Enum.Font.Code, Vector2.new(1000, 20)).X + 12
    new("TextLabel", {
        Name = "SectionTitle",
        Position = UDim2.new(0, 12, 0, -8),
        Size = UDim2.new(0, titleWidth, 0, 17),
        BackgroundColor3 = PANEL,
        BorderSizePixel = 0,
        Text = titleText,
        TextSize = 15,
        Font = Enum.Font.Code,
        TextColor3 = Color3.new(1, 1, 1),
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, section)

    local function row(height, name)
        local item = new("Frame", {
            Name = name or "Option",
            Position = UDim2.new(0, 0, 0, contentY),
            Size = UDim2.new(1, 0, 0, height),
            BackgroundTransparency = 1,
            ZIndex = 3,
        }, section)
        contentY += height + 2
        section.Size = UDim2.new(1, -4, 0, contentY + 4)
        return item
    end

    local function textLabel(parent, text, pos, size, fontSize)
        return new("TextLabel", {
            Position = pos,
            Size = size,
            BackgroundTransparency = 1,
            Text = text,
            TextSize = fontSize or 15,
            Font = Enum.Font.Code,
            TextColor3 = LABEL,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 4,
        }, parent)
    end

    local function addDivider(text)
        local item = row(18, "Divider")
        new("Frame", {
            Position = UDim2.new(0, 12, 0.5, 0),
            Size = UDim2.new(1, -24, 0, 1),
            BackgroundColor3 = BORDER,
            BorderColor3 = Color3.new(0, 0, 0),
            ZIndex = 3,
        }, item)
        if text and text ~= "" then
            local width = TextService:GetTextSize(text, 15, Enum.Font.Code, Vector2.new(1000, 20)).X + 12
            new("TextLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = UDim2.new(0, width, 0, 20),
                BackgroundColor3 = PANEL,
                BorderSizePixel = 0,
                Text = text,
                TextColor3 = Color3.new(1, 1, 1),
                TextSize = 15,
                Font = Enum.Font.Code,
                ZIndex = 4,
            }, item)
        end
    end

    local function addLabel(text)
        local item = row(24, "Label")
        textLabel(item, text, UDim2.new(0, 6, 0, 0), UDim2.new(1, -12, 1, 0), 15)
    end

    local function addToggle(text, initial)
        local item = row(20, "Toggle")
        local enabled = initial == true
        local box = new("Frame", {
            Position = UDim2.new(0, 6, 0, 4),
            Size = UDim2.fromOffset(12, 12),
            BackgroundColor3 = accent,
            BorderColor3 = Color3.new(0, 0, 0),
            ZIndex = 4,
        }, item)
        registerAccent(box, "BackgroundColor3")
        local overlay = new("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.fromRGB(50, 50, 50),
            BackgroundTransparency = enabled and 1 or 0,
            BorderColor3 = Color3.new(0, 0, 0),
            Text = "✓",
            TextColor3 = Color3.new(0, 0, 0),
            TextSize = 11,
            Font = Enum.Font.Code,
            ZIndex = 5,
        }, box)
        textLabel(item, text, UDim2.new(0, 24, 0, 0), UDim2.new(1, -30, 1, 0), 15)
        local click = new("TextButton", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 6,
        }, item)
        click.Activated:Connect(function()
            enabled = not enabled
            overlay.BackgroundTransparency = enabled and 1 or 0
            print("[Hamx UI] " .. text .. " = " .. tostring(enabled))
        end)
    end

    local function addButton(text, callback)
        local item = row(28, "ButtonRow")
        local button = new("TextButton", {
            Position = UDim2.new(0, 6, 0, 1),
            Size = UDim2.new(1, -12, 0, 24),
            BackgroundColor3 = Color3.fromRGB(38, 38, 38),
            BorderColor3 = Color3.new(0, 0, 0),
            Text = text,
            TextColor3 = LABEL,
            TextSize = 15,
            Font = Enum.Font.Code,
            AutoButtonColor = true,
            ZIndex = 4,
        }, item)
        new("UIStroke", {Color = BORDER, Thickness = 1}, button)
        button.Activated:Connect(callback or function() print("[Hamx UI] Button callback fired") end)
    end

    local function addSlider(text, minimum, maximum, initial)
        local item = row(36, "Slider")
        local value = initial or minimum
        local label = textLabel(item, text, UDim2.new(0, 6, 0, 0), UDim2.new(0.65, -6, 0, 18), 14)
        local valueLabel = textLabel(item, tostring(math.floor(value + 0.5)) .. "/" .. tostring(math.floor(maximum + 0.5)), UDim2.new(0.65, 0, 0, 0), UDim2.new(0.35, -6, 0, 18), 14)
        valueLabel.TextXAlignment = Enum.TextXAlignment.Right
        local track = new("TextButton", {
            Position = UDim2.new(0, 6, 0, 20),
            Size = UDim2.new(1, -12, 0, 12),
            BackgroundColor3 = Color3.fromRGB(50, 50, 50),
            BorderColor3 = Color3.new(0, 0, 0),
            Text = "",
            AutoButtonColor = false,
            ZIndex = 4,
        }, item)
        local fill = new("Frame", {
            Size = UDim2.new(math.clamp((value - minimum) / (maximum - minimum), 0, 1), 0, 1, 0),
            BackgroundColor3 = accent,
            BorderSizePixel = 0,
            ZIndex = 5,
        }, track)
        registerAccent(fill, "BackgroundColor3")
        local dragging = false
        local function update(input)
            local ratio = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            value = minimum + ratio * (maximum - minimum)
            local rounded = math.floor(value + 0.5)
            fill.Size = UDim2.new(ratio, 0, 1, 0)
            valueLabel.Text = tostring(rounded) .. "/" .. tostring(math.floor(maximum + 0.5))
            print("[Hamx UI] " .. text .. " = " .. tostring(rounded))
        end
        track.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                update(input)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then update(input) end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end)
    end

    local function addList(text, values, initial)
        local item = row(32, "List")
        textLabel(item, text, UDim2.new(0, 6, 0, 0), UDim2.new(0.42, -4, 1, 0), 14)
        local index = table.find(values, initial) or 1
        local button = new("TextButton", {
            Position = UDim2.new(0.43, 0, 0, 3),
            Size = UDim2.new(0.57, -8, 0, 24),
            BackgroundColor3 = Color3.fromRGB(50, 50, 50),
            BorderColor3 = Color3.new(0, 0, 0),
            Text = tostring(values[index]) .. "  v",
            TextColor3 = LABEL,
            TextSize = 14,
            Font = Enum.Font.Code,
            AutoButtonColor = false,
            ZIndex = 4,
        }, item)
        button.Activated:Connect(function()
            index = index % #values + 1
            button.Text = tostring(values[index]) .. "  v"
            print("[Hamx UI] " .. text .. " = " .. tostring(values[index]))
        end)
    end

    local function addBox(text, defaultText)
        local item = row(34, "Box")
        textLabel(item, text, UDim2.new(0, 6, 0, 0), UDim2.new(0.38, -4, 1, 0), 14)
        local box = new("TextBox", {
            Position = UDim2.new(0.39, 0, 0, 3),
            Size = UDim2.new(0.61, -8, 0, 26),
            BackgroundColor3 = Color3.fromRGB(50, 50, 50),
            BorderColor3 = Color3.new(0, 0, 0),
            Text = defaultText or "",
            PlaceholderText = "Enter text",
            TextColor3 = LABEL,
            PlaceholderColor3 = Color3.fromRGB(140, 140, 140),
            TextSize = 14,
            Font = Enum.Font.Code,
            ClearTextOnFocus = false,
            ZIndex = 4,
        }, item)
        box.FocusLost:Connect(function(enterPressed)
            if enterPressed then print("[Hamx UI] " .. text .. " = " .. box.Text) end
        end)
    end

    local function addColor(text)
        local item = row(24, "Color")
        textLabel(item, text, UDim2.new(0, 6, 0, 0), UDim2.new(1, -36, 1, 0), 14)
        local swatch = new("TextButton", {
            Position = UDim2.new(1, -26, 0, 4),
            Size = UDim2.fromOffset(16, 16),
            BackgroundColor3 = accent,
            BorderColor3 = Color3.new(0, 0, 0),
            Text = "",
            ZIndex = 4,
        }, item)
        swatch.Activated:Connect(function()
            local colors = {
                Color3.fromRGB(153, 114, 248),
                Color3.fromRGB(80, 170, 235),
                Color3.fromRGB(235, 105, 125),
                Color3.fromRGB(100, 205, 145),
            }
            local nextColor = 1
            for i, color in ipairs(colors) do if color == accent then nextColor = i % #colors + 1 break end end
            setAccent(colors[nextColor])
            swatch.BackgroundColor3 = accent
            print("[Hamx UI] Accent color changed")
        end)
    end

    return {
        AddDivider = addDivider,
        AddLabel = addLabel,
        AddToggle = addToggle,
        AddButton = addButton,
        AddSlider = addSlider,
        AddList = addList,
        AddBox = addBox,
        AddColor = addColor,
    }
end

local testPage = createPage("UI Test")
local testLeft = createColumn(testPage, 1)
local testRight = createColumn(testPage, 2)
local left = createSection(testLeft, "Controls")
left.AddDivider("Widgets")
left.AddToggle("Demo toggle", false)
left.AddSlider("Demo slider", 0, 100, 35)
left.AddList("Demo list", {"Alpha", "Bravo", "Charlie"}, "Alpha")
left.AddBox("Text input", "hello")
left.AddColor("Accent color")
left.AddButton("Show notification", function()
    notify("Hamx", "The notification test succeeded.", 4)
end)

local right = createSection(testRight, "Layout Test")
right.AddDivider("Second column")
right.AddLabel("Hamx UI-style Code font and spacing")
right.AddToggle("Second toggle", true)
right.AddSlider("Second slider", 1, 10, 5)
right.AddList("Material", {"Flat", "Neon", "Smooth"}, "Flat")
right.AddButton("Callback test")
right.AddDivider("Keybind")
right.AddLabel("Press K to test the local key callback")

local settingsPage = createPage("Settings")
local settingsLeft = createColumn(settingsPage, 1)
local settingsRight = createColumn(settingsPage, 2)
local appearance = createSection(settingsLeft, "Menu")
appearance.AddDivider("Appearance")
appearance.AddColor("Accent color")
appearance.AddList("Background", {"Floral", "Flowers", "Circles", "Hearts"}, "Floral")
appearance.AddSlider("Tile size", 50, 500, 180)
appearance.AddButton("Reset accent", function()
    setAccent(ACCENT_DEFAULT)
    print("[Hamx UI] Accent reset")
end)
local info = createSection(settingsRight, "About")
info.AddDivider("Safe UI demo")
info.AddLabel("Visual-only Studio LocalScript")
info.AddLabel("No executor APIs are used")
info.AddLabel("No gameplay or remote actions")

local function showWindow()
    window.Visible = true
    reopen.Visible = false
end
closeButton.Activated:Connect(function()
    window.Visible = false
    reopen.Visible = true
end)
reopen.Activated:Connect(showWindow)

local dragging = false
local dragStart
local startPosition
 top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = window.Position
    end
end)
top.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        window.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.K then
        notify("Hamx", "This is the K-key notification test.", 3)
    end
end)

switchPage(testPage, testPage.Button)
task.delay(0.8, function()
    notify("Hamx started", "The UI and notification system are ready.", 4)
end)
print("[Hamx] UI started")
