
-- ChiChan Best Script V3.0
-- Keyless Roblox Studio training menu
-- Use this same source in a server Script
-- and a LocalScript in StarterPlayerScripts.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local DEFAULT_ITEMS = {
    "Spiked Kitty Stanli",
    "Slasher claws",
    "Parasol",
    "Apex Blade",
    "1 punches"
}

local function defaults()
    local slots = {}

    for i, name in ipairs(DEFAULT_ITEMS) do
        slots[i] = {
            name = name,
            enabled = true
        }
    end

    return {
        melee = true,
        snow = true,
        taser = true,
        board = true,
        mobile = true,
        detect = true,
        slots = slots,
        expand = false,
        visible = true,
        hitSize = 5,
        transparency = 70,
        speedOn = false,
        speed = 16,
        instant = false
    }
end

local function create(class, parent, props)
    local obj = Instance.new(class)

    for key, value in pairs(props or {}) do
        obj[key] = value
    end

    obj.Parent = parent
    return obj
end

-- Studio practice mode only

if not RunService:IsStudio() then
    return
end

--------------------------------------------------
-- SERVER PRACTICE SYSTEM
--------------------------------------------------

if RunService:IsServer() then

    if RS:FindFirstChild("ChiChanTraining") then
        return
    end

    local remote = create("RemoteEvent", RS, {
        Name = "ChiChanTraining"
    })

    local target = create("Part", workspace, {
        Name = "ChiChanPracticeTarget",
        Size = Vector3.new(3, 5, 3),
        Position = Vector3.new(0, 4, -12),
        Anchored = true,
        CanCollide = false,
        Color = Color3.fromRGB(236, 148, 189)
    })

    local states = {}
    local scores = {}
    local busy = {}
    local lastEquip = {}

    local function giveItems(player)
        local backpack = player:WaitForChild("Backpack")

        local items = {
            "Spiked Kitty Stanli",
            "Slasher claws",
            "Parasol",
            "Apex Blade",
            "1 punches",
            "Golden Snowball Launcher",
            "Snowball Launcher",
            "Love Me Hate Me Taser",
            "Taser Gun",
            "Taser",
            "Practice board"
        }

        for _, name in ipairs(items) do
            if not backpack:FindFirstChild(name) then
                local tool = Instance.new("Tool")
                tool.Name = name
                tool.RequiresHandle = false
                tool.CanBeDropped = false
                tool:SetAttribute("ChiChanPracticeTool", true)
                tool.Parent = backpack
            end
        end
    end

    local function getTool(player, name)
        local backpack = player:FindFirstChild("Backpack")
        local character = player.Character

        local tool = backpack
            and backpack:FindFirstChild(name)

        tool = tool or (
            character
            and character:FindFirstChild(name)
        )

        if tool
            and tool:IsA("Tool")
            and tool:GetAttribute("ChiChanPracticeTool")
        then
            return tool
        end

        return nil
    end

    local function number(value, min, max, default)
        if type(value) ~= "number"
            or value ~= value
            or math.abs(value) == math.huge
        then
            return default
        end

        return math.clamp(value, min, max)
    end

    local function configure(player, data)
        local state = states[player]

        if not state or type(data) ~= "table" then
            return
        end

        for _, key in ipairs({
            "melee", "snow", "taser",
            "board", "mobile", "detect",
            "expand", "visible",
            "speedOn", "instant"
        }) do
            if type(data[key]) == "boolean" then
                state[key] = data[key]
            end
        end

        state.hitSize = number(
            data.hitSize, 5, 90, 5
        )

        state.speed = number(
            data.speed, 16, 100, 16
        )

        state.transparency = number(
            data.transparency, 0, 100, 70
        )

        if type(data.slots) == "table" then
            for i = 1, 5 do
                local slot = data.slots[i]

                if type(slot) == "table" then
                    if type(slot.name) == "string"
                        and #slot.name <= 100
                    then
                        state.slots[i].name = slot.name
                    end

                    if type(slot.enabled) == "boolean" then
                        state.slots[i].enabled = slot.enabled
                    end
                end
            end
        end

        local humanoid = player.Character
            and player.Character:FindFirstChildOfClass(
                "Humanoid"
            )

        if humanoid then
            humanoid.WalkSpeed = state.speedOn
                and state.speed or 16
        end
    end

    local function equip(player, name)
        local tool = getTool(player, name)

        local humanoid = player.Character
            and player.Character:FindFirstChildOfClass(
                "Humanoid"
            )

        if tool and humanoid and humanoid.Health > 0 then
            humanoid:EquipTool(tool)
            lastEquip[player] = os.clock()
            return true
        end

        return false
    end

    local function practiceHit(player, name)
        local state = states[player]

        local root = player.Character
            and player.Character:FindFirstChild(
                "HumanoidRootPart"
            )

        if not root or not state then return end

        local size = state.expand and state.hitSize or 5
        local distance = root.Position - target.Position
        local half = size / 2 + 2

        if math.abs(distance.X) <= half
            and math.abs(distance.Y) <= half
            and math.abs(distance.Z) <= half
        then
            scores[player] = (scores[player] or 0) + 1

            remote:FireClient(
                player,
                "Practice hit: " .. name,
                scores[player]
            )
        else
            remote:FireClient(
                player,
                "Outside practice range",
                scores[player] or 0
            )
        end
    end

    local function cooldown(player)
        local state = states[player]

        if state and not state.instant then
            local remaining = 0.65 -
                (os.clock() - (lastEquip[player] or -math.huge))

            if remaining > 0 then
                task.wait(remaining)
            end
        end
    end

    local function runCombo(player, kind)
        local state = states[player]

        if not state or busy[player] then return end

        if kind ~= "melee"
            and kind ~= "snow"
            and kind ~= "taser"
        then
            return
        end

        if not state[kind] then return end

        busy[player] = true

        local character = player.Character

        local ok, err = pcall(function()
            local items = {}

            if kind == "melee" then
                for i = 1, 5 do
                    if state.slots[i].enabled then
                        table.insert(items, state.slots[i].name)
                    end
                end

            elseif kind == "snow" then
                items = {
                    "Golden Snowball Launcher",
                    "Snowball Launcher"
                }

            elseif kind == "taser" then
                items = {
                    "Love Me Hate Me Taser",
                    "Taser Gun",
                    "Taser"
                }
            end

            local used = {}

            for _, name in ipairs(items) do
                if not state[kind]
                    or player.Character ~= character
                    or player.Parent ~= Players
                then
                    break
                end

                if not used[name] and getTool(player, name) then
                    used[name] = true

                    cooldown(player)

                    if player.Character ~= character
                        or player.Parent ~= Players
                        or not state[kind]
                    then
                        break
                    end

                    if equip(player, name) then
                        practiceHit(player, name)

                        if kind == "taser" then
                            break
                        end
                    end
                end
            end

            if state.board
                and player.Character == character
                and player.Parent == Players
            then
                cooldown(player)

                if player.Character == character
                    and player.Parent == Players
                then
                    equip(player, "Practice board")
                end
            end
        end)

        busy[player] = nil

        if not ok then
            warn(err)
        end
    end

    remote.OnServerEvent:Connect(function(player, action, data)
        if not states[player] then return end

        if action == "settings" then
            configure(player, data)

        elseif action == "combo" and type(data) == "table" then
            configure(player, data.settings)
            runCombo(player, data.kind)

        elseif action == "equip" and type(data) == "table" then
            if type(data.name) ~= "string" then return end
            if busy[player] then return end

            configure(player, data.settings)

            local state = states[player]
            local elapsed = os.clock() -
                (lastEquip[player] or -math.huge)

            if state.instant or elapsed >= 0.65 then
                equip(player, data.name)
            else
                remote:FireClient(
                    player,
                    "Practice cooldown active",
                    scores[player] or 0
                )
            end
        end
    end)

    local function setupPlayer(player)
        states[player] = defaults()
        scores[player] = 0

        player.CharacterAdded:Connect(function(character)
            lastEquip[player] = nil

            task.defer(function()
                giveItems(player)

                local humanoid = character:WaitForChild("Humanoid")

                if states[player] then
                    configure(player, states[player])
                end
            end)
        end)

        if player.Character then
            task.defer(function()
                giveItems(player)
            end)
        end
    end

    Players.PlayerAdded:Connect(setupPlayer)

    for _, player in ipairs(Players:GetPlayers()) do
        setupPlayer(player)
    end

    Players.PlayerRemoving:Connect(function(player)
        states[player] = nil
        scores[player] = nil
        busy[player] = nil
        lastEquip[player] = nil
    end)

    return
end

--------------------------------------------------
-- CLIENT MENU
--------------------------------------------------

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remote = RS:WaitForChild("ChiChanTraining", 10)

if not remote then
    warn("Install the ChiChan server Script first.")
    return
end

local state = defaults()

local old = playerGui:FindFirstChild("ChiChan")

if old then
    old:Destroy()
end

--------------------------------------------------
-- COLORS
--------------------------------------------------

local PINK = Color3.fromRGB(231, 138, 184)
local LIGHT = Color3.fromRGB(255, 240, 247)
local SOFT = Color3.fromRGB(249, 220, 233)
local DARK = Color3.fromRGB(133, 47, 91)
local WHITE = Color3.fromRGB(255, 255, 255)
local GREY = Color3.fromRGB(190, 177, 185)

local darkMode = false
local rainbow = false
local menuScale = 1

local function background()
    return darkMode
        and Color3.fromRGB(45, 32, 45)
        or LIGHT
end

local function panelColor()
    return darkMode
        and Color3.fromRGB(75, 47, 68)
        or SOFT
end

local function textColor()
    return darkMode
        and Color3.fromRGB(255, 216, 235)
        or DARK
end

local function round(object, radius)
    create("UICorner", object, {
        CornerRadius = UDim.new(0, radius or 10)
    })
end

local function padding(parent, amount)
    create("UIPadding", parent, {
        PaddingTop = UDim.new(0, amount),
        PaddingBottom = UDim.new(0, amount),
        PaddingLeft = UDim.new(0, amount),
        PaddingRight = UDim.new(0, amount)
    })
end

local function layout(parent, gap)
    create("UIListLayout", parent, {
        Padding = UDim.new(0, gap or 7),
        SortOrder = Enum.SortOrder.LayoutOrder
    })
end

--------------------------------------------------
-- MAIN GUI
--------------------------------------------------

local gui = create("ScreenGui", playerGui, {
    Name = "ChiChan",
    ResetOnSpawn = false,
    DisplayOrder = 20
})

local menu = create("Frame", gui, {
    Size = UDim2.fromOffset(460, 400),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = LIGHT,
    BorderSizePixel = 0,
    ClipsDescendants = true
})

round(menu, 15)

local scale = create("UIScale", menu, {
    Scale = 1
})

local header = create("Frame", menu, {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = PINK,
    BorderSizePixel = 0,
    Active = true
})

local title = create("TextLabel", header, {
    Size = UDim2.new(1, -50, 1, 0),
    BackgroundTransparency = 1,
    Text = "ChiChan Best Script ♡",
    TextColor3 = WHITE,
    TextSize = 19,
    Font = Enum.Font.GothamBold
})

local minimize = create("TextButton", header, {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -40, 0, 8),
    BackgroundColor3 = LIGHT,
    Text = "-",
    TextColor3 = DARK,
    TextSize = 22
})

round(minimize, 8)

local body = create("Frame", menu, {
    Position = UDim2.fromOffset(0, 48),
    Size = UDim2.new(1, 0, 1, -48),
    BackgroundTransparency = 1
})

local sidebar = create("ScrollingFrame", body, {
    Size = UDim2.new(0, 100, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 2
})

padding(sidebar, 6)
layout(sidebar, 5)

local content = create("ScrollingFrame", body, {
    Position = UDim2.fromOffset(105, 0),
    Size = UDim2.new(1, -110, 1, -28),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
    ScrollBarThickness = 4
})

local statusLabel = create("TextLabel", body, {
    Position = UDim2.new(0, 108, 1, -26),
    Size = UDim2.new(1, -115, 0, 22),
    BackgroundTransparency = 1,
    Text = "Practice mode ♡",
    TextSize = 11,
    TextColor3 = DARK,
    Font = Enum.Font.Gotham
})

--------------------------------------------------
-- UI COMPONENTS
--------------------------------------------------

local function label(parent, text, height, bold)
    return create("TextLabel", parent, {
        Size = UDim2.new(1, 0, 0, height or 28),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = textColor(),
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = bold
            and Enum.Font.GothamBold
            or Enum.Font.Gotham
    })
end

local function button(parent, text, callback)
    local b = create("TextButton", parent, {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = PINK,
        TextColor3 = WHITE,
        Text = text,
        TextWrapped = true,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0
    })

    round(b, 8)
    b.Activated:Connect(callback)

    return b
end

local function card(parent)
    local frame = create("Frame", parent, {
        Size = UDim2.new(1, -4, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = panelColor(),
        BorderSizePixel = 0
    })

    round(frame, 10)
    padding(frame, 8)
    layout(frame, 6)

    return frame
end

local render
local updateBox
local updateMobile

local activeTab = "Home"
local pending = false

local function sync()
    if pending then return end

    pending = true

    task.delay(0.1, function()
        pending = false

        if gui.Parent then
            remote:FireServer("settings", state)
        end
    end)
end

local function toggle(parent, text, get, set)
    local row = create("Frame", parent, {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1
    })

    local name = label(row, text, 32, true)
    name.Size = UDim2.new(1, -60, 0, 32)

    local track = create("TextButton", row, {
        Size = UDim2.fromOffset(46, 24),
        Position = UDim2.new(1, -47, 0, 4),
        BackgroundColor3 = GREY,
        Text = "",
        BorderSizePixel = 0
    })

    round(track, 12)

    local knob = create("Frame", track, {
        Size = UDim2.fromOffset(18, 18),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0
    })

    round(knob, 9)

    local function paint()
        track.BackgroundColor3 = get() and PINK or GREY

        knob.Position = UDim2.fromOffset(
            get() and 25 or 3,
            3
        )
    end

    paint()

    track.Activated:Connect(function()
        set(not get())
        paint()
    end)
end

local function setting(parent, key, name)
    toggle(parent, name, function()
        return state[key]
    end, function(value)
        state[key] = value

        sync()
        updateBox()
        updateMobile()

        if key == "detect" then
            task.defer(render)
        end
    end)
end

--------------------------------------------------
-- SLIDERS
--------------------------------------------------

local sliderDrag

local function slider(parent, name, min, max, key)
    local row = create("Frame", parent, {
        Size = UDim2.new(1, 0, 0, 65),
        BackgroundTransparency = 1
    })

    local info = label(row, "", 25, true)

    local track = create("TextButton", row, {
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.fromOffset(0, 33),
        BackgroundColor3 = GREY,
        BorderSizePixel = 0,
        Text = ""
    })

    round(track, 7)

    local fill = create("Frame", track, {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = PINK,
        BorderSizePixel = 0
    })

    round(fill, 7)

    local knob = create("Frame", track, {
        Size = UDim2.fromOffset(19, 19),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = PINK,
        BorderSizePixel = 0
    })

    round(knob, 10)

    local function paint()
        local ratio = (state[key] - min) / (max - min)

        info.Text = name .. ": " .. state[key]
        fill.Size = UDim2.fromScale(ratio, 1)
        knob.Position = UDim2.fromScale(ratio, 0.5)
    end

    local function move(x)
        if not track.Parent then return end

        local ratio = math.clamp(
            (x - track.AbsolutePosition.X) /
            math.max(track.AbsoluteSize.X, 1),
            0,
            1
        )

        state[key] = math.floor(
            min + (max - min) * ratio + 0.5
        )

        paint()
        sync()
        updateBox()
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1
        then
            sliderDrag = {
                input = input,
                callback = move
            }

            move(input.Position.X)
        end
    end)

    paint()
end

--------------------------------------------------
-- PRACTICE HITBOX
--------------------------------------------------

local target = workspace:WaitForChild(
    "ChiChanPracticeTarget",
    10
)

local box

if target then
    box = create("BoxHandleAdornment", workspace, {
        Name = "ChiChanPracticeBox",
        Adornee = target,
        AlwaysOnTop = true,
        Color3 = PINK,
        ZIndex = 2
    })
end

updateBox = function()
    if not box then return end

    local size = state.expand and state.hitSize or 5

    box.Size = Vector3.new(size, size, size)
    box.Transparency = state.transparency / 100
    box.Visible = state.visible
end

--------------------------------------------------
-- PRACTICE INVENTORY DETECTION
--------------------------------------------------

local function inventory()
    local items = {}
    local seen = {}

    local containers = {
        player:FindFirstChild("Backpack") or player,
        player.Character or player
    }

    for _, folder in ipairs(containers) do
        for _, tool in ipairs(folder:GetChildren()) do
            if tool:IsA("Tool")
                and tool:GetAttribute("ChiChanPracticeTool")
                and not seen[tool.Name]
            then
                seen[tool.Name] = true
                table.insert(items, tool.Name)
            end
        end
    end

    table.sort(items)

    return items
end

--------------------------------------------------
-- DROPDOWNS
--------------------------------------------------

local openDropdown

local function dropdown(parent, current, options, callback)
    local holder = create("Frame", parent, {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1
    })

    layout(holder, 5)

    button(holder, current .. "  ▾", function()
        if openDropdown and openDropdown.Parent then
            if openDropdown.Parent == holder then
                openDropdown:Destroy()
                openDropdown = nil
                return
            end

            openDropdown:Destroy()
        end

        local optionsFrame = card(holder)
        openDropdown = optionsFrame

        local values = type(options) == "function"
            and options() or options

        for _, name in ipairs(values) do
            button(optionsFrame, name, function()
                callback(name)
                render()
            end)
        end
    end)
end

--------------------------------------------------
-- COMBO BUTTONS
--------------------------------------------------

local function combo(kind)
    if state[kind] then
        remote:FireServer("combo", {
            kind = kind,
            settings = state
        })
    end
end

local mobile = create("Frame", gui, {
    Size = UDim2.fromOffset(100, 125),
    Position = UDim2.new(1, -110, 0.55, 0),
    BackgroundTransparency = 1
})

layout(mobile, 5)

local mobileButtons = {
    taser = button(mobile, "Taser ♡", function()
        combo("taser")
    end),

    snow = button(mobile, "Snow ♡", function()
        combo("snow")
    end),

    melee = button(mobile, "Melee ♡", function()
        combo("melee")
    end)
}

updateMobile = function()
    mobile.Visible = state.mobile

    for kind, b in pairs(mobileButtons) do
        b.Visible = state[kind]
    end
end

--------------------------------------------------
-- PROTECTION SIMULATION
--------------------------------------------------

local protection = {
    antiScam = true,
    confirm = true,
    swap = true,
    purchase = true,
    links = true
}

local tradeOpen = false
local tradeReviewed = false
local tradeChanged = false
local protectionMessage = ""
local equipChoice = DEFAULT_ITEMS[1]

--------------------------------------------------
-- MENU TABS
--------------------------------------------------

render = function()
    sliderDrag = nil
    openDropdown = nil

    content:ClearAllChildren()

    padding(content, 8)
    layout(content, 8)

    menu.BackgroundColor3 = background()
    statusLabel.TextColor3 = textColor()

    label(content, activeTab .. " ♡", 30, true)

    if activeTab == "Home" then

        local c = card(content)

        label(c, "Welcome, " .. player.DisplayName .. "!", 35, true)
        label(c, "ChiChan Best Script V3.0", 30)
        label(c, "Keyless • Made by ChiChan", 30)
        label(c, "Original Studio practice mode.", 40)

    elseif activeTab == "Player" then

        local c = card(content)

        label(c, "Username: " .. player.Name, 30)

        setting(c, "speedOn", "Walk Speed")
        slider(c, "Speed", 16, 100, "speed")

        button(c, "Reset speed", function()
            state.speedOn = false
            state.speed = 16
            sync()
            render()
        end)

    elseif activeTab == "Hitbox" then

        local c = card(content)

        setting(c, "expand", "Hitbox expansion")
        setting(c, "visible", "Show hitbox")

        slider(c, "Hitbox size", 5, 90, "hitSize")
        slider(c, "Transparency", 0, 100, "transparency")

        button(c, "Reset hitbox", function()
            state.expand = false
            state.visible = true
            state.hitSize = 5
            state.transparency = 70

            sync()
            updateBox()
            render()
        end)

        label(c, "Applies only to the practice target.", 40)

    elseif activeTab == "Combo 1" then

        local c = card(content)

        setting(c, "melee", "Melee combo")
        setting(c, "snow", "Snowball combo")
        setting(c, "taser", "Taser combo")
        setting(c, "board", "Re-equip practice board")
        setting(c, "mobile", "Show mobile buttons")
        setting(c, "detect", "Auto inventory detection")

        label(content, "Customize melee items ♡", 30, true)

        if state.detect then
            label(
                content,
                #inventory() .. " practice items detected",
                25
            )
        end

        for i = 1, 5 do
            local slot = state.slots[i]
            local slotCard = card(content)

            toggle(
                slotCard,
                "Weapon slot " .. i,
                function()
                    return slot.enabled
                end,
                function(value)
                    slot.enabled = value
                    sync()
                end
            )

            dropdown(slotCard, slot.name, function()
                local names = {}

                local source = state.detect
                    and inventory()
                    or DEFAULT_ITEMS

                for _, name in ipairs(source) do
                    if name ~= "Practice board" then
                        table.insert(names, name)
                    end
                end

                table.insert(names, "Custom item...")

                return names
            end, function(value)
                if value == "Custom item..." then
                    slot.custom = true
                else
                    slot.name = value
                    slot.custom = false
                end

                sync()
            end)

            if slot.custom then
                local input = create("TextBox", slotCard, {
                    Size = UDim2.new(1, 0, 0, 35),
                    Text = slot.name,
                    PlaceholderText = "Enter item name",
                    TextSize = 13,
                    TextColor3 = textColor(),
                    BackgroundColor3 = background(),
                    ClearTextOnFocus = false
                })

                round(input, 8)

                input.FocusLost:Connect(function()
                    slot.name = string.sub(input.Text, 1, 100)
                    sync()
                end)
            end
        end

        button(content, "Reset default items", function()
            for i = 1, 5 do
                state.slots[i] = {
                    name = DEFAULT_ITEMS[i],
                    enabled = true
                }
            end

            sync()
            render()
        end)

    elseif activeTab == "Inventory" then

        local c = card(content)

        setting(c, "instant", "No Inventory Cooldown")

        dropdown(c, equipChoice, inventory, function(value)
            equipChoice = value
        end)

        button(c, "Equip practice item", function()
            remote:FireServer("equip", {
                name = equipChoice,
                settings = state
            })
        end)

        label(c, "Adjusts the practice inventory timer only.", 40)

    elseif activeTab == "Protection" then

        local c = card(content)

        label(c, "Protection simulation", 28, true)

        local options = {
            {"antiScam", "Anti Scam"},
            {"confirm", "Trade Confirmation"},
            {"swap", "Trade Swap Detection"},
            {"purchase", "Anti Accidental Purchase"},
            {"links", "Suspicious Link Warning"}
        }

        for _, option in ipairs(options) do
            local key = option[1]

            toggle(c, option[2], function()
                return protection[key]
            end, function(value)
                protection[key] = value
            end)
        end

        button(c, "Simulate a trade", function()
            tradeOpen = true
            tradeReviewed = false
            tradeChanged = false
            protectionMessage = "Review the simulated offer."
            render()
        end)

        if tradeOpen then

            label(c, tradeChanged
                and "Offer: Practice token"
                or "Offer: Practice launcher", 35)

            button(c, "Simulate item swap", function()
                tradeChanged = true
                tradeReviewed = false

                protectionMessage =
                    (protection.swap or protection.antiScam)
                    and "Warning! The offer changed."
                    or "Offer updated."

                render()
            end)

            button(c, "Review offer", function()
                tradeReviewed = true
                protectionMessage = "Offer reviewed."
                render()
            end)

            button(c, "Accept simulated trade", function()
                if protection.confirm and not tradeReviewed then
                    protectionMessage = "Review the offer first."
                else
                    tradeOpen = false
                    protectionMessage = "Simulation complete."
                end

                render()
            end)

            button(c, "Cancel trade", function()
                tradeOpen = false
                protectionMessage = "Trade canceled."
                render()
            end)
        end

        button(c, "Test purchase warning", function()
            protectionMessage = protection.purchase
                and "Warning: Review purchases before confirming."
                or "Purchase warning disabled."

            render()
        end)

        button(c, "Test link warning", function()
            protectionMessage = protection.links
                and "Warning: Never enter credentials on unknown sites."
                or "Link warning disabled."

            render()
        end)

        label(c, protectionMessage, 55, true)
        label(c, "No real trades or purchases are performed.", 40)

    elseif activeTab == "Visuals" then

        local c = card(content)

        toggle(c, "Rainbow title", function()
            return rainbow
        end, function(value)
            rainbow = value
        end)

    elseif activeTab == "Settings" then

        local c = card(content)

        toggle(c, "Dark mode", function()
            return darkMode
        end, function(value)
            darkMode = value
            task.defer(render)
        end)

        button(c, "Increase menu size", function()
            menuScale = math.min(menuScale + 0.05, 1.25)
            scale.Scale = menuScale
        end)

        button(c, "Decrease menu size", function()
            menuScale = math.max(menuScale - 0.05, 0.75)
            scale.Scale = menuScale
        end)

        button(c, "Center menu", function()
            menu.Position = UDim2.fromScale(0.5, 0.5)
        end)

        button(c, "Restore default settings", function()
            state = defaults()

            darkMode = false
            rainbow = false
            menuScale = 1
            scale.Scale = 1

            sync()
            updateBox()
            updateMobile()
            render()
        end)
    end
end

--------------------------------------------------
-- SIDEBAR
--------------------------------------------------

for _, name in ipairs({
    "Home",
    "Player",
    "Hitbox",
    "Combo 1",
    "Inventory",
    "Protection",
    "Visuals",
    "Settings"
}) do
    button(sidebar, name, function()
        activeTab = name
        content.CanvasPosition = Vector2.zero
        render()
    end)
end

--------------------------------------------------
-- MINIMIZE MENU
--------------------------------------------------

local minimized = false

minimize.Activated:Connect(function()
    minimized = not minimized

    body.Visible = not minimized

    menu.Size = minimized
        and UDim2.fromOffset(460, 48)
        or UDim2.fromOffset(460, 400)

    minimize.Text = minimized and "+" or "-"
end)

--------------------------------------------------
-- TOUCHSCREEN DRAGGING
--------------------------------------------------

local dragging = false
local dragInput
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1
    then
        dragging = true
        dragInput = input
        dragStart = input.Position
        startPosition = menu.Position
    end
end)

local connections = {}

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(connections, connection)
end

connect(UIS.InputChanged, function(input)
    if sliderDrag then
        if input == sliderDrag.input
            or (
                sliderDrag.input.UserInputType
                    == Enum.UserInputType.MouseButton1
                and input.UserInputType
                    == Enum.UserInputType.MouseMovement
            )
        then
            sliderDrag.callback(input.Position.X)
        end
    end

    if dragging and dragInput then
        if input == dragInput
            or (
                dragInput.UserInputType
                    == Enum.UserInputType.MouseButton1
                and input.UserInputType
                    == Enum.UserInputType.MouseMovement
            )
        then
            local delta = input.Position - dragStart

            menu.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end
end)

connect(UIS.InputEnded, function(input)
    if input == dragInput then
        dragging = false
        dragInput = nil
    end

    if sliderDrag and input == sliderDrag.input then
        sliderDrag = nil
    end
end)

--------------------------------------------------
-- CONTROLLER SUPPORT
--------------------------------------------------

connect(UIS.InputBegan, function(input, processed)
    if processed or UIS:GetFocusedTextBox() then
        return
    end

    if input.KeyCode == Enum.KeyCode.DPadRight then
        combo("melee")

    elseif input.KeyCode == Enum.KeyCode.ButtonY then
        combo("snow")

    elseif input.KeyCode == Enum.KeyCode.DPadLeft then
        combo("taser")
    end
end)

--------------------------------------------------
-- STATUS AND ANIMATION
--------------------------------------------------

connect(remote.OnClientEvent, function(message, score)
    statusLabel.Text = message .. " | Hits: " .. tostring(score)
end)

connect(RunService.RenderStepped, function()
    title.TextColor3 = rainbow
        and Color3.fromHSV((os.clock() % 5) / 5, 0.7, 1)
        or WHITE
end)

gui.Destroying:Connect(function()
    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end

    if box then
        box:Destroy()
    end
end)

--------------------------------------------------
-- INITIALIZE CHICHAN
--------------------------------------------------

render()
updateBox()
updateMobile()
sync()

-- Made with love by ChiChan ♡

--------------------------------------------------
-- CHICHAN CUTE THEME 🎀
--------------------------------------------------

title.Text = "🎀 ChiChan Best Script ♡"

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(
        0, Color3.fromRGB(246, 175, 211)
    ),
    ColorSequenceKeypoint.new(
        1, Color3.fromRGB(219, 112, 165)
    )
})
gradient.Rotation = 20
gradient.Parent = header

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(244, 160, 200)
outline.Thickness = 2
outline.Transparency = 0.15
outline.Parent = menu

-- Floating bow button

local bow = Instance.new("TextButton")
bow.Name = "ChiChanBow"
bow.Size = UDim2.fromOffset(50, 50)
bow.Position = UDim2.fromOffset(15, 85)
bow.BackgroundColor3 = Color3.fromRGB(249, 175, 212)
bow.Text = "🎀"
bow.TextSize = 25
bow.TextColor3 = Color3.new(1, 1, 1)
bow.Parent = gui

local bowCorner = Instance.new("UICorner")
bowCorner.CornerRadius = UDim.new(1, 0)
bowCorner.Parent = bow

local bowOutline = Instance.new("UIStroke")
bowOutline.Color = Color3.fromRGB(255, 225, 240)
bowOutline.Thickness = 2
bowOutline.Parent = bow

bow.Activated:Connect(function()
    menu.Visible = not menu.Visible
end)

-- Cute sidebar labels

for _, object in ipairs(sidebar:GetChildren()) do
    if object:IsA("TextButton") then
        object.Text = "♡ " .. object.Text
    end
end

-- End of cute theme ♡
