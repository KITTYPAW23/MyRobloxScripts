
-- ChiChan Best Script V2.0
-- Made with love by ChiChan
-- LocalScript for your own Roblox experience

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("ChiChan")
if old then old:Destroy() end

local pink = Color3.fromRGB(236, 148, 189)
local light = Color3.fromRGB(255, 240, 247)
local dark = Color3.fromRGB(150, 55, 100)
local white = Color3.fromRGB(255, 255, 255)

local function create(class, parent, properties)
    local object = Instance.new(class)
    for key, value in pairs(properties) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function round(object, radius)
    create("UICorner", object, {
        CornerRadius = UDim.new(0, radius)
    })
end

local gui = create("ScreenGui", playerGui, {
    Name = "ChiChan",
    ResetOnSpawn = false
})

local menu = create("Frame", gui, {
    Size = UDim2.fromOffset(360, 280),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = light,
    ClipsDescendants = true
})
round(menu, 15)

local header = create("Frame", menu, {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = pink,
    BorderSizePixel = 0,
    Active = true
})

local title = create("TextLabel", header, {
    Size = UDim2.new(1, -55, 1, 0),
    BackgroundTransparency = 1,
    Text = "ChiChan Best Script ♡",
    TextColor3 = white,
    TextSize = 19,
    Font = Enum.Font.GothamBold
})

local minimize = create("TextButton", header, {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -40, 0, 8),
    BackgroundColor3 = light,
    Text = "-",
    TextSize = 22,
    TextColor3 = dark
})
round(minimize, 8)

local body = create("Frame", menu, {
    Position = UDim2.fromOffset(0, 48),
    Size = UDim2.new(1, 0, 1, -48),
    BackgroundTransparency = 1
})

local sidebar = create("Frame", body, {
    Size = UDim2.new(0, 100, 1, 0),
    BackgroundTransparency = 1
})

local content = create("Frame", body, {
    Position = UDim2.fromOffset(110, 10),
    Size = UDim2.new(1, -120, 1, -20),
    BackgroundTransparency = 1
})

local function label(text, y, size)
    return create("TextLabel", content, {
        Size = UDim2.new(1, 0, 0, 32),
        Position = UDim2.fromOffset(0, y),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = dark,
        TextSize = size or 13,
        TextWrapped = true,
        Font = Enum.Font.Gotham
    })
end

local function button(text, y, callback)
    local b = create("TextButton", content, {
        Size = UDim2.new(1, 0, 0, 35),
        Position = UDim2.fromOffset(0, y),
        BackgroundColor3 = pink,
        Text = text,
        TextColor3 = white,
        TextSize = 14,
        Font = Enum.Font.GothamBold
    })
    round(b, 8)
    b.Activated:Connect(callback)
    return b
end

local darkMode = false
local rainbow = false
local scale = create("UIScale", menu, {
    Scale = 1
})

local function openTab(tab)
    content:ClearAllChildren()

    if tab == "Home" then
        label("Welcome, " .. player.DisplayName .. "!", 0, 16)
        label("Thank you for using ChiChan ♡", 40)
        label("Version: 2.0", 85)
        label("Developer: ChiChan", 120)

    elseif tab == "Player" then
        label("Player Information", 0, 17)
        label("Name: " .. player.DisplayName, 40)
        label("Username: " .. player.Name, 80)
        label("User ID: " .. player.UserId, 120)

    elseif tab == "Visuals" then
        label("Visual Settings", 0, 17)

        local toggle
        toggle = button(
            "Rainbow Title: " .. (rainbow and "ON" or "OFF"),
            45,
            function()
                rainbow = not rainbow
                toggle.Text = "Rainbow Title: "
                    .. (rainbow and "ON" or "OFF")
            end
        )

    elseif tab == "Settings" then
        label("Menu Settings", 0, 17)

        button("Toggle Dark Mode", 40, function()
            darkMode = not darkMode
            menu.BackgroundColor3 = darkMode
                and Color3.fromRGB(65, 40, 55)
                or light
        end)

        button("Increase Menu Size", 85, function()
            scale.Scale = math.min(scale.Scale + 0.05, 1.25)
        end)

        button("Decrease Menu Size", 130, function()
            scale.Scale = math.max(scale.Scale - 0.05, 0.75)
        end)
    end
end

for i, name in ipairs({
    "Home", "Player", "Visuals", "Settings"
}) do
    local tab = create("TextButton", sidebar, {
        Size = UDim2.fromOffset(88, 36),
        Position = UDim2.fromOffset(6, 8 + (i-1)*44),
        BackgroundColor3 = pink,
        Text = name,
        TextColor3 = white,
        TextSize = 14,
        Font = Enum.Font.GothamBold
    })
    round(tab, 8)

    tab.Activated:Connect(function()
        openTab(name)
    end)
end

local minimized = false

minimize.Activated:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    menu.Size = minimized
        and UDim2.fromOffset(360, 48)
        or UDim2.fromOffset(360, 280)
    minimize.Text = minimized and "+" or "-"
end)

-- Touch and mouse dragging

local dragging = false
local dragStart
local startPosition
local dragInput

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = menu.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

local dragConnection = UIS.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        menu.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

gui.Destroying:Connect(function()
    dragConnection:Disconnect()
end)

-- Rainbow title animation

task.spawn(function()
    while gui.Parent do
        if rainbow then
            title.TextColor3 = Color3.fromHSV(
                (os.clock() % 5) / 5, 0.7, 1
            )
        else
            title.TextColor3 = white
        end
        task.wait(0.05)
    end
end)

openTab("Home")

