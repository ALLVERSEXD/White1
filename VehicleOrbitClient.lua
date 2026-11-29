-- VehicleOrbitClient (LocalScript) -> put in StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("VehicleOrbitRemote")

local gui = Instance.new("ScreenGui")
gui.Name = "VehicleOrbitGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(240, 280)
frame.Position = UDim2.new(0, 12, 0.5, -140)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.Parent = gui

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = frame

local order = 0
local function make(className, text)
	order += 1
	local item = Instance.new(className)
	item.LayoutOrder = order
	item.Size = UDim2.new(1, -16, 0, 32)
	item.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
	item.TextColor3 = Color3.new(1, 1, 1)
	item.Font = Enum.Font.GothamMedium
	item.TextSize = 14
	item.Text = text
	item.Parent = frame
	return item
end

local function makeInput(placeholder, text)
	local box = make("TextBox", text)
	box.PlaceholderText = placeholder
	box.ClearTextOnFocus = false
	return box
end

make("TextLabel", "Vehicle Orbit")
local targetBox = makeInput("Target player name", "")
local speedBox = makeInput("Speed (1-999)", "90")
local radiusBox = makeInput("Radius (1-99)", "15")
local startButton = make("TextButton", "Start Orbit")
local stopButton = make("TextButton", "Stop Orbit")
local allowButton = make("TextButton", "Allow Orbit On Me: OFF")
local status = make("TextLabel", "")
status.TextWrapped = true
status.TextSize = 12

local function readNumber(box, min, max, default)
	local value = tonumber(box.Text) or default
	value = math.clamp(math.floor(value), min, max)
	box.Text = tostring(value)
	return value
end

local function readSettings()
	return readNumber(speedBox, 1, 999, 90), readNumber(radiusBox, 1, 99, 15)
end

startButton.Activated:Connect(function()
	local speed, radius = readSettings()
	local target = targetBox.Text ~= "" and targetBox.Text or player.Name
	remote:FireServer("start", target, speed, radius)
end)

stopButton.Activated:Connect(function()
	remote:FireServer("stop")
end)

local function update()
	remote:FireServer("update", readSettings())
end
speedBox.FocusLost:Connect(update)
radiusBox.FocusLost:Connect(update)

local allowed = false
allowButton.Activated:Connect(function()
	allowed = not allowed
	allowButton.Text = "Allow Orbit On Me: " .. (allowed and "ON" or "OFF")
	remote:FireServer("allow", allowed)
end)

remote.OnClientEvent:Connect(function(message)
	status.Text = tostring(message)
end)
