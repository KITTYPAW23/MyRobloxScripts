
-- ChiChan Best Script
-- Version 1.0

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "ChiChan"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local menu = Instance.new("Frame")
menu.Size = UDim2.fromOffset(320, 220)
menu.Position = UDim2.fromScale(0.5, 0.5)
menu.AnchorPoint = Vector2.new(0.5, 0.5)
menu.BackgroundColor3 = Color3.fromRGB(255, 182, 213)
menu.Parent = gui

local corners = Instance.new("UICorner")
corners.CornerRadius = UDim.new(0, 15)
corners.Parent = menu

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 0, 50)
title.BackgroundTransparency = 1
title.Text = "ChiChan Best Script ♡"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.Parent = menu

local welcome = Instance.new("TextLabel")
welcome.Size = UDim2.new(1, 0, 0, 60)
welcome.Position = UDim2.fromOffset(0, 70)
welcome.BackgroundTransparency = 1
welcome.Text = "Welcome, " .. player.DisplayName .. "!"
welcome.TextColor3 = Color3.fromRGB(150, 55, 100)
welcome.TextSize = 16
welcome.Font = Enum.Font.Gotham
welcome.Parent = menu

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(35, 35)
close.Position = UDim2.new(1, -42, 0, 7)
close.BackgroundColor3 = Color3.fromRGB(235, 120, 170)
close.Text = "X"
close.TextColor3 = Color3.fromRGB(255, 255, 255)
close.Parent = menu

local closeCorner = Instance.new("UICorner")
closeCorner.Parent = close

close.Activated:Connect(function()
    gui:Destroy()
end)
