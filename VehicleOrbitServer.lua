-- VehicleOrbitServer (Script) -> put in ServerScriptService
-- For your own game. Each vehicle is a Model in workspace.Vehicles with:
--   * a PrimaryPart
--   * a number attribute "OwnerUserId" set to the owner's UserId

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local remote = Instance.new("RemoteEvent")
remote.Name = "VehicleOrbitRemote"
remote.Parent = ReplicatedStorage

local HEIGHT = 3
local orbits = {} -- [owner] = orbit data
local lastRequest = {}

local function clampNumber(value, min, max)
	if type(value) ~= "number" or value ~= value then
		return nil
	end
	return math.clamp(value, min, max)
end

local function findVehicle(player)
	local folder = workspace:FindFirstChild("Vehicles")
	if not folder then
		return nil
	end
	for _, model in ipairs(folder:GetChildren()) do
		if model:IsA("Model") and model.PrimaryPart and model:GetAttribute("OwnerUserId") == player.UserId then
			return model
		end
	end
	return nil
end

local function findTarget(text)
	if type(text) ~= "string" or text == "" or #text > 40 then
		return nil
	end
	text = text:lower()
	local match, count = nil, 0
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Name:lower() == text then
			return player
		end
		if player.Name:lower():sub(1, #text) == text then
			match, count = player, count + 1
		end
	end
	return count == 1 and match or nil
end

local function getRoot(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		return character:FindFirstChild("HumanoidRootPart")
	end
	return nil
end

local function stopOrbit(owner, message)
	local orbit = orbits[owner]
	if not orbit then
		return
	end
	orbits[owner] = nil
	if orbit.vehicle.Parent then
		orbit.vehicle:PivotTo(orbit.startPivot)
		for object, saved in pairs(orbit.saved) do
			if object.Parent then
				for property, value in pairs(saved) do
					object[property] = value
				end
				if object:IsA("BasePart") then
					object.AssemblyLinearVelocity = Vector3.zero
					object.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end
	end
	if owner.Parent and message then
		remote:FireClient(owner, message)
	end
end

local function startOrbit(owner, target, speed, radius)
	stopOrbit(owner)
	local vehicle = findVehicle(owner)
	if not vehicle then
		return "You don't have a vehicle."
	end
	for _, object in ipairs(vehicle:GetDescendants()) do
		if (object:IsA("Seat") or object:IsA("VehicleSeat")) and object.Occupant then
			return "Everyone must get out of the vehicle first."
		end
	end
	local saved = {}
	local startPivot = vehicle:GetPivot()
	for _, object in ipairs(vehicle:GetDescendants()) do
		if object:IsA("BasePart") then
			saved[object] = {
				Anchored = object.Anchored,
				CanCollide = object.CanCollide,
				CanTouch = object.CanTouch,
			}
			object.Anchored = true
			object.CanCollide = false -- can't push or fling anyone
			object.CanTouch = false
			if object:IsA("Seat") or object:IsA("VehicleSeat") then
				saved[object].Disabled = object.Disabled
				object.Disabled = true
			end
		end
	end
	orbits[owner] = {
		vehicle = vehicle, target = target, speed = speed, radius = radius,
		angle = 0, saved = saved, startPivot = startPivot,
	}
	return "Orbiting " .. target.Name
end

remote.OnServerEvent:Connect(function(player, action, a, b, c)
	if action == "allow" then
		player:SetAttribute("AllowOrbit", a == true)
		return
	end
	if action == "stop" then
		stopOrbit(player, "Orbit stopped.")
		return
	end
	if action == "update" then
		local orbit = orbits[player]
		local speed, radius = clampNumber(a, 1, 999), clampNumber(b, 1, 99)
		if orbit and speed and radius then
			orbit.speed, orbit.radius = speed, radius
		end
		return
	end
	if action ~= "start" then
		return
	end
	if os.clock() - (lastRequest[player] or 0) < 0.5 then
		return
	end
	lastRequest[player] = os.clock()

	local target = findTarget(a)
	local speed, radius = clampNumber(b, 1, 999), clampNumber(c, 1, 99)
	if not target or not speed or not radius then
		remote:FireClient(player, "Player not found or invalid values.")
		return
	end
	if target ~= player and target:GetAttribute("AllowOrbit") ~= true then
		remote:FireClient(player, target.Name .. " hasn't turned on Allow Orbit.")
		return
	end
	if not getRoot(target) then
		remote:FireClient(player, "That player isn't spawned.")
		return
	end
	remote:FireClient(player, startOrbit(player, target, speed, radius))
end)

RunService.Heartbeat:Connect(function(dt)
	for owner, orbit in pairs(orbits) do
		local root = getRoot(orbit.target)
		local allowed = orbit.target == owner or orbit.target:GetAttribute("AllowOrbit") == true
		if not root or not allowed or not orbit.vehicle.Parent or not orbit.vehicle.PrimaryPart then
			stopOrbit(owner, "Orbit ended.")
		else
			-- speed is in degrees per second
			orbit.angle = (orbit.angle + math.rad(orbit.speed) * dt) % (math.pi * 2)
			local offset = Vector3.new(math.cos(orbit.angle) * orbit.radius, HEIGHT, math.sin(orbit.angle) * orbit.radius)
			local position = root.Position + offset
			local forward = Vector3.new(-math.sin(orbit.angle), 0, math.cos(orbit.angle))
			orbit.vehicle:PivotTo(CFrame.lookAt(position, position + forward))
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	stopOrbit(player)
	lastRequest[player] = nil
end)
