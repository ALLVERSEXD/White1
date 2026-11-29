-- Script: put in ServerScriptService
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NORMAL_SPEED = 16
local FAST_SPEED = 32

local speedEvent = Instance.new("RemoteEvent")
speedEvent.Name = "SetSpeed"
speedEvent.Parent = ReplicatedStorage

-- The server picks the speed, so players cannot send their own number
speedEvent.OnServerEvent:Connect(function(player, fast)
	if type(fast) ~= "boolean" then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = fast and FAST_SPEED or NORMAL_SPEED
	end
end)
