--[[
	VehicleSpawner: Handles vehicle spawning for players
	Features:
	- Multiple vehicle types
	- Spawn queue management
	- Vehicle customization
	- Spawn effects and feedback
]]

local VehicleSpawner = {}
VehicleSpawner.__index = VehicleSpawner

local VehicleTypes = {
	{
		Id = "Standard",
		Name = "Standard Racer",
		Color = Color3.fromRGB(255, 100, 100),
		Speed = 80,
		Health = 200,
		Armor = 1.0,
		Weapons = { "Ram" },
	},
	{
		Id = "Speedster",
		Name = "Speedster",
		Color = Color3.fromRGB(100, 255, 100),
		Speed = 100,
		Health = 150,
		Armor = 0.8,
		Weapons = { "Ram", "Projectile" },
	},
	{
		Id = "Tank",
		Name = "Heavy Tank",
		Color = Color3.fromRGB(100, 100, 255),
		Speed = 60,
		Health = 300,
		Armor = 1.5,
		Weapons = { "Ram", "Mine" },
	},
	{
		Id = "Balanced",
		Name = "Balanced Fighter",
		Color = Color3.fromRGB(255, 255, 100),
		Speed = 85,
		Health = 220,
		Armor = 1.2,
		Weapons = { "Ram", "Projectile", "Mine" },
	},
	{
		Id = "Aggressive",
		Name = "Aggressive Striker",
		Color = Color3.fromRGB(255, 100, 255),
		Speed = 90,
		Health = 180,
		Armor = 1.0,
		Weapons = { "Projectile", "Mine" },
	},
	{
		Id = "Secret",
		Name = "DIMI BEAST",
		Color = Color3.fromRGB(255, 215, 0),
		Speed = 150,
		Health = 250,
		Armor = 2.0,
		Weapons = { "Ram", "Projectile", "Mine", "Nuke", "Grenade" },
		IsSecret = true,
	},
}

function VehicleSpawner.new(gameManager)
	local self = setmetatable({}, VehicleSpawner)
	self.GameManager = gameManager
	self.SpawnPoints = {}
	self.ActiveVehicles = {}
	self.SpawnQueue = {}
	self.VehicleTypes = VehicleTypes
	self.DefaultSpawnPosition = Vector3.new(0, 50, 0)

	return self
end

function VehicleSpawner:Initialize()
	self:SetupSpawnPoints()
	self:SetupSpawnGUI()
end

function VehicleSpawner:SetupSpawnPoints()
	for i = 1, 8 do
		local angle = ((i - 1) / 8) * math.pi * 2
		local radius = 15
		local x = self.DefaultSpawnPosition.X + math.cos(angle) * radius
		local z = self.DefaultSpawnPosition.Z + math.sin(angle) * radius

		local spawnPoint = Instance.new("Part")
		spawnPoint.Name = "SpawnPoint_" .. i
		spawnPoint.Size = Vector3.new(10, 1, 10)
		spawnPoint.Position = Vector3.new(x, self.DefaultSpawnPosition.Y, z)
		spawnPoint.Color = Color3.fromRGB(50, 150, 50)
		spawnPoint.Material = Enum.Material.Neon
		spawnPoint.Transparency = 0.5
		spawnPoint.Anchored = true
		spawnPoint.CanCollide = true
		spawnPoint.Parent = workspace

		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(50, 255, 50)
		light.Brightness = 0.5
		light.Range = 10
		light.Parent = spawnPoint

		table.insert(self.SpawnPoints, {
			Part = spawnPoint,
			Index = i,
			Occupied = false,
			Position = Vector3.new(x, self.DefaultSpawnPosition.Y, z),
		})
	end
end

function VehicleSpawner:SetupSpawnGUI()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	local guiEvent = Instance.new("RemoteEvent")
	guiEvent.Name = "OpenVehicleSelect"
	guiEvent.Parent = ReplicatedStorage:FindFirstChild("GameEvents")
end

function VehicleSpawner:GetAvailableSpawnPoint()
	for _, spawnPoint in ipairs(self.SpawnPoints) do
		if not spawnPoint.Occupied then
			spawnPoint.Occupied = true
			return spawnPoint.Position, spawnPoint.Index
		end
	end
	return self.DefaultSpawnPosition, 0
end

function VehicleSpawner:ReleaseSpawnPoint(index)
	if index > 0 and index <= #self.SpawnPoints then
		self.SpawnPoints[index].Occupied = false
	end
end

function VehicleSpawner:SpawnVehicle(player, vehicleTypeId)
	vehicleTypeId = vehicleTypeId or "Standard"

	local vehicleType = self:GetVehicleType(vehicleTypeId)
	if not vehicleType then
		vehicleType = self.VehicleTypes[1]
	end

	local spawnPosition, spawnIndex = self:GetAvailableSpawnPoint()
	local vehicle = self:CreateVehicle(spawnPosition, vehicleType)

	self.ActiveVehicles[player] = {
		Vehicle = vehicle,
		Type = vehicleType,
		SpawnIndex = spawnIndex,
		SpawnTime = tick(),
	}

	return vehicle, vehicleType
end

function VehicleSpawner:GetVehicleType(typeId)
	for _, vt in ipairs(self.VehicleTypes) do
		if vt.Id == typeId then
			return vt
		end
	end
	return nil
end

function VehicleSpawner:CreateVehicle(position, vehicleType)
	local model = Instance.new("Model")
	model.Name = "Vehicle_" .. vehicleType.Id .. "_" .. math.random(1000, 9999)

	if vehicleType.Id == "Standard" then
		self:CreateStandardVehicle(model, position, vehicleType)
	elseif vehicleType.Id == "Speedster" then
		self:CreateSpeedsterVehicle(model, position, vehicleType)
	elseif vehicleType.Id == "Tank" then
		self:CreateTankVehicle(model, position, vehicleType)
	elseif vehicleType.Id == "Balanced" then
		self:CreateBalancedVehicle(model, position, vehicleType)
	elseif vehicleType.Id == "Aggressive" then
		self:CreateAggressiveVehicle(model, position, vehicleType)
	elseif vehicleType.Id == "Secret" then
		self:CreateSecretVehicle(model, position, vehicleType)
	else
		self:CreateStandardVehicle(model, position, vehicleType)
	end

	return model
end

function VehicleSpawner:CreateStandardVehicle(model, position, vehicleType)
	local chassis = Instance.new("Part")
	chassis.Name = "Chassis"
	chassis.Size = Vector3.new(4, 1.5, 8)
	chassis.Position = position
	chassis.Anchored = false
	chassis.CanCollide = true
	chassis.Material = Enum.Material.Metal
	chassis.Color = vehicleType.Color
	chassis.Parent = model

	local mainBody = Instance.new("Part")
	mainBody.Name = "Body"
	mainBody.Size = Vector3.new(3.5, 2, 6)
	mainBody.CFrame = CFrame.new(position) * CFrame.new(0, 0.75, 0)
	mainBody.Anchored = false
	mainBody.CanCollide = true
	mainBody.Material = Enum.Material.Metal
	mainBody.Color = vehicleType.Color
	mainBody.Parent = model

	local cabin = Instance.new("Part")
	cabin.Name = "Cabin"
	cabin.Size = Vector3.new(3, 1.5, 2.5)
	cabin.CFrame = CFrame.new(position) * CFrame.new(0, 2, 0.5)
	cabin.Anchored = false
	cabin.CanCollide = true
	cabin.Material = Enum.Material.Glass
	cabin.Color = Color3.fromRGB(100, 150, 200)
	cabin.Transparency = 0.5
	cabin.Parent = model

	local frontBumper = Instance.new("Part")
	frontBumper.Name = "FrontBumper"
	frontBumper.Size = Vector3.new(3.8, 0.8, 0.8)
	frontBumper.CFrame = CFrame.new(position) * CFrame.new(0, 0.4, -4.2)
	frontBumper.Anchored = false
	frontBumper.CanCollide = true
	frontBumper.Material = Enum.Material.CorrodedMetal
	frontBumper.Color = Color3.fromRGB(80, 80, 80)
	frontBumper.Parent = model

	local rearBumper = Instance.new("Part")
	rearBumper.Name = "RearBumper"
	rearBumper.Size = Vector3.new(3.8, 0.8, 0.8)
	rearBumper.CFrame = CFrame.new(position) * CFrame.new(0, 0.4, 4.2)
	rearBumper.Anchored = false
	rearBumper.CanCollide = true
	rearBumper.Material = Enum.Material.CorrodedMetal
	rearBumper.Color = Color3.fromRGB(80, 80, 80)
	rearBumper.Parent = model

	local spoiler = Instance.new("Part")
	spoiler.Name = "Spoiler"
	spoiler.Size = Vector3.new(3, 0.3, 0.5)
	spoiler.CFrame = CFrame.new(position) * CFrame.new(0, 2.8, 3)
	spoiler.Anchored = false
	spoiler.Material = Enum.Material.Neon
	spoiler.Color = Color3.fromRGB(255, 255, 255)
	spoiler.Parent = model

	local seat = Instance.new("VehicleSeat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(2, 1, 2)
	seat.CFrame = CFrame.new(position) * CFrame.new(0, 1.5, 0)
	seat.Anchored = false
	seat.CanCollide = false
	seat.Parent = model

	local weaponMount = Instance.new("Part")
	weaponMount.Name = "WeaponMount"
	weaponMount.Size = Vector3.new(2, 0.5, 1)
	weaponMount.CFrame = CFrame.new(position) * CFrame.new(0, 2.3, -3)
	weaponMount.Anchored = false
	weaponMount.Material = Enum.Material.Neon
	weaponMount.Color = Color3.fromRGB(255, 150, 50)
	weaponMount.Parent = model

	self:AddWheels(model, position, 0.8)
	self:AddExhaust(model, position, vehicleType.Color)
	self:WeldVehicle(model, chassis)
end

function VehicleSpawner:CreateSpeedsterVehicle(model, position, vehicleType)
	local chassis = Instance.new("Part")
	chassis.Name = "Chassis"
	chassis.Size = Vector3.new(3.5, 1, 9)
	chassis.Position = position
	chassis.Anchored = false
	chassis.CanCollide = true
	chassis.Material = Enum.Material.Metal
	chassis.Color = vehicleType.Color
	chassis.Parent = model

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(3, 0.8, 7)
	body.CFrame = CFrame.new(position) * CFrame.new(0, 0.9, 0)
	body.Anchored = false
	body.CanCollide = true
	body.Material = Enum.Material.Metal
	body.Color = vehicleType.Color
	body.Parent = model

	local cockpit = Instance.new("Part")
	cockpit.Name = "Cockpit"
	cockpit.Size = Vector3.new(2.5, 1, 3)
	cockpit.CFrame = CFrame.new(position) * CFrame.new(0, 1.8, 0.5)
	cockpit.Anchored = false
	cockpit.CanCollide = true
	cockpit.Material = Enum.Material.Glass
	cockpit.Color = Color3.fromRGB(50, 200, 255)
	cockpit.Transparency = 0.4
	cockpit.Parent = model

	local nose = Instance.new("Part")
	nose.Name = "Nose"
	nose.Size = Vector3.new(2, 0.8, 3)
	nose.CFrame = CFrame.new(position) * CFrame.new(0, 0.7, -5)
	nose.Anchored = false
	nose.CanCollide = true
	nose.Material = Enum.Material.Metal
	nose.Color = vehicleType.Color
	nose.Parent = model

	local airIntake = Instance.new("Part")
	airIntake.Name = "AirIntake"
	airIntake.Size = Vector3.new(1.5, 0.6, 2)
	airIntake.CFrame = CFrame.new(position) * CFrame.new(0, 1.5, -4)
	airIntake.Anchored = false
	airIntake.Material = Enum.Material.Neon
	airIntake.Color = Color3.fromRGB(255, 100, 50)
	airIntake.Parent = model

	local rearWing = Instance.new("Part")
	rearWing.Name = "RearWing"
	rearWing.Size = Vector3.new(4, 0.3, 1)
	rearWing.CFrame = CFrame.new(position) * CFrame.new(0, 2, 3.5)
	rearWing.Anchored = false
	rearWing.Material = Enum.Material.Metal
	rearWing.Color = Color3.fromRGB(50, 50, 50)
	rearWing.Parent = model

	local wingSupport1 = Instance.new("Part")
	wingSupport1.Name = "WingSupport1"
	wingSupport1.Size = Vector3.new(0.3, 1, 0.3)
	wingSupport1.CFrame = CFrame.new(position) * CFrame.new(-1.5, 1.5, 3.5)
	wingSupport1.Anchored = false
	wingSupport1.Material = Enum.Material.Metal
	wingSupport1.Color = Color3.fromRGB(80, 80, 80)
	wingSupport1.Parent = model

	local wingSupport2 = Instance.new("Part")
	wingSupport2.Name = "WingSupport2"
	wingSupport2.Size = Vector3.new(0.3, 1, 0.3)
	wingSupport2.CFrame = CFrame.new(position) * CFrame.new(1.5, 1.5, 3.5)
	wingSupport2.Anchored = false
	wingSupport2.Material = Enum.Material.Metal
	wingSupport2.Color = Color3.fromRGB(80, 80, 80)
	wingSupport2.Parent = model

	local sideSkirt1 = Instance.new("Part")
	sideSkirt1.Name = "SideSkirtLeft"
	sideSkirt1.Size = Vector3.new(0.3, 0.5, 6)
	sideSkirt1.CFrame = CFrame.new(position) * CFrame.new(-1.9, 0.5, 0)
	sideSkirt1.Anchored = false
	sideSkirt1.Material = Enum.Material.CorrodedMetal
	sideSkirt1.Color = Color3.fromRGB(60, 60, 60)
	sideSkirt1.Parent = model

	local sideSkirt2 = Instance.new("Part")
	sideSkirt2.Name = "SideSkirtRight"
	sideSkirt2.Size = Vector3.new(0.3, 0.5, 6)
	sideSkirt2.CFrame = CFrame.new(position) * CFrame.new(1.9, 0.5, 0)
	sideSkirt2.Anchored = false
	sideSkirt2.Material = Enum.Material.CorrodedMetal
	sideSkirt2.Color = Color3.fromRGB(60, 60, 60)
	sideSkirt2.Parent = model

	local seat = Instance.new("VehicleSeat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(2, 1, 2)
	seat.CFrame = CFrame.new(position) * CFrame.new(0, 1.3, 0)
	seat.Anchored = false
	seat.CanCollide = false
	seat.Parent = model

	local weaponMount = Instance.new("Part")
	weaponMount.Name = "WeaponMount"
	weaponMount.Size = Vector3.new(2, 0.5, 1)
	weaponMount.CFrame = CFrame.new(position) * CFrame.new(0, 1.5, -5.5)
	weaponMount.Anchored = false
	weaponMount.Material = Enum.Material.Neon
	weaponMount.Color = Color3.fromRGB(255, 100, 50)
	weaponMount.Parent = model

	self:AddWheels(model, position, 0.9)
	self:AddExhaust(model, position, vehicleType.Color)
	self:WeldVehicle(model, chassis)
end

function VehicleSpawner:CreateTankVehicle(model, position, vehicleType)
	local chassis = Instance.new("Part")
	chassis.Name = "Chassis"
	chassis.Size = Vector3.new(5, 2, 7)
	chassis.Position = position
	chassis.Anchored = false
	chassis.CanCollide = true
	chassis.Material = Enum.Material.CorrodedMetal
	chassis.Color = vehicleType.Color
	chassis.Parent = model

	local hull = Instance.new("Part")
	hull.Name = "Hull"
	hull.Size = Vector3.new(4.5, 1.5, 6)
	hull.CFrame = CFrame.new(position) * CFrame.new(0, 1.25, 0)
	hull.Anchored = false
	hull.CanCollide = true
	hull.Material = Enum.Material.CorrodedMetal
	hull.Color = vehicleType.Color
	hull.Parent = model

	local turret = Instance.new("Part")
	turret.Name = "Turret"
	turret.Size = Vector3.new(3, 1.5, 3)
	turret.CFrame = CFrame.new(position) * CFrame.new(0, 2.5, 0)
	turret.Anchored = false
	turret.CanCollide = true
	turret.Material = Enum.Material.Metal
	turret.Color = Color3.fromRGB(60, 60, 60)
	turret.Parent = model

	local barrel = Instance.new("Part")
	barrel.Name = "Barrel"
	barrel.Size = Vector3.new(0.8, 0.8, 4)
	barrel.CFrame = CFrame.new(position) * CFrame.new(0, 2.5, -3.5)
	barrel.Anchored = false
	barrel.CanCollide = true
	barrel.Material = Enum.Material.Metal
	barrel.Color = Color3.fromRGB(40, 40, 40)
	barrel.Parent = model

	local frontArmor = Instance.new("Part")
	frontArmor.Name = "FrontArmor"
	frontArmor.Size = Vector3.new(5, 2, 0.5)
	frontArmor.CFrame = CFrame.new(position) * CFrame.new(0, 1, -3.5)
	frontArmor.Anchored = false
	frontArmor.CanCollide = true
	frontArmor.Material = Enum.Material.CorrodedMetal
	frontArmor.Color = Color3.fromRGB(50, 50, 50)
	frontArmor.Parent = model

	local track1 = Instance.new("Part")
	track1.Name = "TrackLeft"
	track1.Size = Vector3.new(1, 1.5, 8)
	track1.CFrame = CFrame.new(position) * CFrame.new(-2.5, 0.75, 0)
	track1.Anchored = false
	track1.Material = Enum.Material.Rubber
	track1.Color = Color3.fromRGB(30, 30, 30)
	track1.Parent = model

	local track2 = Instance.new("Part")
	track2.Name = "TrackRight"
	track2.Size = Vector3.new(1, 1.5, 8)
	track2.CFrame = CFrame.new(position) * CFrame.new(2.5, 0.75, 0)
	track2.Anchored = false
	track2.Material = Enum.Material.Rubber
	track2.Color = Color3.fromRGB(30, 30, 30)
	track2.Parent = model

	for i = 1, 8 do
		local trackWheel = Instance.new("Part")
		trackWheel.Name = "TrackWheel_" .. i
		trackWheel.Shape = Enum.PartType.Cylinder
		trackWheel.Size = Vector3.new(1, 1, 1)
		trackWheel.CFrame = CFrame.new(position) * CFrame.new(-2.5, 0.75, -3 + (i - 1) * 0.9) * CFrame.Angles(0, 0, math.rad(90))
		trackWheel.Anchored = false
		trackWheel.Material = Enum.Material.Metal
		trackWheel.Color = Color3.fromRGB(60, 60, 60)
		trackWheel.Parent = model

		local trackWheel2 = Instance.new("Part")
		trackWheel2.Name = "TrackWheel2_" .. i
		trackWheel2.Shape = Enum.PartType.Cylinder
		trackWheel2.Size = Vector3.new(1, 1, 1)
		trackWheel2.CFrame = CFrame.new(position) * CFrame.new(2.5, 0.75, -3 + (i - 1) * 0.9) * CFrame.Angles(0, 0, math.rad(90))
		trackWheel2.Anchored = false
		trackWheel2.Material = Enum.Material.Metal
		trackWheel2.Color = Color3.fromRGB(60, 60, 60)
		trackWheel2.Parent = model
	end

	local exhaust1 = Instance.new("Part")
	exhaust1.Name = "Exhaust1"
	exhaust1.Size = Vector3.new(0.5, 0.5, 1.5)
	exhaust1.CFrame = CFrame.new(position) * CFrame.new(-1.5, 2, 3.5)
	exhaust1.Anchored = false
	exhaust1.Material = Enum.Material.Neon
	exhaust1.Color = Color3.fromRGB(200, 200, 200)
	exhaust1.Parent = model

	local exhaust2 = Instance.new("Part")
	exhaust2.Name = "Exhaust2"
	exhaust2.Size = Vector3.new(0.5, 0.5, 1.5)
	exhaust2.CFrame = CFrame.new(position) * CFrame.new(1.5, 2, 3.5)
	exhaust2.Anchored = false
	exhaust2.Material = Enum.Material.Neon
	exhaust2.Color = Color3.fromRGB(200, 200, 200)
	exhaust2.Parent = model

	local seat = Instance.new("VehicleSeat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(2, 1, 2)
	seat.CFrame = CFrame.new(position) * CFrame.new(0, 2, 1)
	seat.Anchored = false
	seat.CanCollide = false
	seat.Parent = model

	local weaponMount = Instance.new("Part")
	weaponMount.Name = "WeaponMount"
	weaponMount.Size = Vector3.new(2, 0.5, 1)
	weaponMount.CFrame = CFrame.new(position) * CFrame.new(0, 2.5, -6)
	weaponMount.Anchored = false
	weaponMount.Material = Enum.Material.Neon
	weaponMount.Color = Color3.fromRGB(255, 50, 50)
	weaponMount.Parent = model

	self:WeldVehicle(model, chassis)
end

function VehicleSpawner:CreateBalancedVehicle(model, position, vehicleType)
	local chassis = Instance.new("Part")
	chassis.Name = "Chassis"
	chassis.Size = Vector3.new(4, 1.5, 7.5)
	chassis.Position = position
	chassis.Anchored = false
	chassis.CanCollide = true
	chassis.Material = Enum.Material.Metal
	chassis.Color = vehicleType.Color
	chassis.Parent = model

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(3.5, 1.8, 6)
	body.CFrame = CFrame.new(position) * CFrame.new(0, 0.9, 0)
	body.Anchored = false
	body.CanCollide = true
	body.Material = Enum.Material.Metal
	body.Color = vehicleType.Color
	body.Parent = model

	local hood = Instance.new("Part")
	hood.Name = "Hood"
	hood.Size = Vector3.new(3, 0.6, 2.5)
	hood.CFrame = CFrame.new(position) * CFrame.new(0, 2, -2)
	hood.Anchored = false
	hood.CanCollide = true
	hood.Material = Enum.Material.Metal
	hood.Color = vehicleType.Color
	hood.Parent = model

	local cabin = Instance.new("Part")
	cabin.Name = "Cabin"
	cabin.Size = Vector3.new(3, 1.3, 2)
	cabin.CFrame = CFrame.new(position) * CFrame.new(0, 2.3, 0.8)
	cabin.Anchored = false
	cabin.CanCollide = true
	cabin.Material = Enum.Material.Glass
	cabin.Color = Color3.fromRGB(100, 150, 200)
	cabin.Transparency = 0.4
	cabin.Parent = model

	local frontPlate = Instance.new("Part")
	frontPlate.Name = "FrontPlate"
	frontPlate.Size = Vector3.new(3.8, 1.2, 0.5)
	frontPlate.CFrame = CFrame.new(position) * CFrame.new(0, 0.6, -3.8)
	frontPlate.Anchored = false
	frontPlate.CanCollide = true
	frontPlate.Material = Enum.Material.CorrodedMetal
	frontPlate.Color = Color3.fromRGB(80, 80, 80)
	frontPlate.Parent = model

	local sideArmor1 = Instance.new("Part")
	sideArmor1.Name = "SideArmorLeft"
	sideArmor1.Size = Vector3.new(0.3, 1, 5)
	sideArmor1.CFrame = CFrame.new(position) * CFrame.new(-2, 0.5, -0.5)
	sideArmor1.Anchored = false
	sideArmor1.Material = Enum.Material.CorrodedMetal
	sideArmor1.Color = Color3.fromRGB(60, 60, 60)
	sideArmor1.Parent = model

	local sideArmor2 = Instance.new("Part")
	sideArmor2.Name = "SideArmorRight"
	sideArmor2.Size = Vector3.new(0.3, 1, 5)
	sideArmor2.CFrame = CFrame.new(position) * CFrame.new(2, 0.5, -0.5)
	sideArmor2.Anchored = false
	sideArmor2.Material = Enum.Material.CorrodedMetal
	sideArmor2.Color = Color3.fromRGB(60, 60, 60)
	sideArmor2.Parent = model

	local roofRack = Instance.new("Part")
	roofRack.Name = "RoofRack"
	roofRack.Size = Vector3.new(3.2, 0.3, 2)
	roofRack.CFrame = CFrame.new(position) * CFrame.new(0, 3.1, 0.5)
	roofRack.Anchored = false
	roofRack.Material = Enum.Material.Metal
	roofRack.Color = Color3.fromRGB(100, 100, 100)
	roofRack.Parent = model

	local rearBumper = Instance.new("Part")
	rearBumper.Name = "RearBumper"
	rearBumper.Size = Vector3.new(3.8, 0.6, 0.5)
	rearBumper.CFrame = CFrame.new(position) * CFrame.new(0, 0.3, 3.8)
	rearBumper.Anchored = false
	rearBumper.Material = Enum.Material.CorrodedMetal
	rearBumper.Color = Color3.fromRGB(80, 80, 80)
	rearBumper.Parent = model

	local weaponMount = Instance.new("Part")
	weaponMount.Name = "WeaponMount"
	weaponMount.Size = Vector3.new(2, 0.5, 1)
	weaponMount.CFrame = CFrame.new(position) * CFrame.new(0, 2, -3.5)
	weaponMount.Anchored = false
	weaponMount.Material = Enum.Material.Neon
	weaponMount.Color = Color3.fromRGB(255, 150, 50)
	weaponMount.Parent = model

	local seat = Instance.new("VehicleSeat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(2, 1, 2)
	seat.CFrame = CFrame.new(position) * CFrame.new(0, 1.5, 0.5)
	seat.Anchored = false
	seat.CanCollide = false
	seat.Parent = model

	self:AddWheels(model, position, 0.85)
	self:AddExhaust(model, position, vehicleType.Color)
	self:WeldVehicle(model, chassis)
end

function VehicleSpawner:CreateAggressiveVehicle(model, position, vehicleType)
	local chassis = Instance.new("Part")
	chassis.Name = "Chassis"
	chassis.Size = Vector3.new(3.8, 1.2, 8)
	chassis.Position = position
	chassis.Anchored = false
	chassis.CanCollide = true
	chassis.Material = Enum.Material.Metal
	chassis.Color = vehicleType.Color
	chassis.Parent = model

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(3.3, 1, 6.5)
	body.CFrame = CFrame.new(position) * CFrame.new(0, 0.6, 0)
	body.Anchored = false
	body.CanCollide = true
	body.Material = Enum.Material.Metal
	body.Color = vehicleType.Color
	body.Parent = model

	local cockpit = Instance.new("Part")
	cockpit.Name = "Cockpit"
	cockpit.Size = Vector3.new(2.8, 1, 2.5)
	cockpit.CFrame = CFrame.new(position) * CFrame.new(0, 1.5, 1)
	cockpit.Anchored = false
	cockpit.CanCollide = true
	cockpit.Material = Enum.Material.Glass
	cockpit.Color = Color3.fromRGB(200, 50, 50)
	cockpit.Transparency = 0.3
	cockpit.Parent = model

	local frontSpike = Instance.new("Part")
	frontSpike.Name = "FrontSpike"
	frontSpike.Size = Vector3.new(0.5, 0.5, 3)
	frontSpike.CFrame = CFrame.new(position) * CFrame.new(0, 0.6, -5)
	frontSpike.Anchored = false
	frontSpike.Material = Enum.Material.Metal
	frontSpike.Color = Color3.fromRGB(255, 255, 255)
	frontSpike.Parent = model

	local sideBlade1 = Instance.new("Part")
	sideBlade1.Name = "SideBladeLeft"
	sideBlade1.Size = Vector3.new(0.2, 0.3, 5)
	sideBlade1.CFrame = CFrame.new(position) * CFrame.new(-2.1, 0.6, 0)
	sideBlade1.Anchored = false
	sideBlade1.Material = Enum.Material.Neon
	sideBlade1.Color = Color3.fromRGB(255, 50, 50)
	sideBlade1.Parent = model

	local sideBlade2 = Instance.new("Part")
	sideBlade2.Name = "SideBladeRight"
	sideBlade2.Size = Vector3.new(0.2, 0.3, 5)
	sideBlade2.CFrame = CFrame.new(position) * CFrame.new(2.1, 0.6, 0)
	sideBlade2.Anchored = false
	sideBlade2.Material = Enum.Material.Neon
	sideBlade2.Color = Color3.fromRGB(255, 50, 50)
	sideBlade2.Parent = model

	local ramBar = Instance.new("Part")
	ramBar.Name = "RamBar"
	ramBar.Size = Vector3.new(3.5, 0.5, 0.5)
	ramBar.CFrame = CFrame.new(position) * CFrame.new(0, 0.3, -4.3)
	ramBar.Anchored = false
	ramBar.Material = Enum.Material.Metal
	ramBar.Color = Color3.fromRGB(80, 80, 80)
	ramBar.Parent = model

	local rearFins = Instance.new("Part")
	rearFins.Name = "RearFins"
	rearFins.Size = Vector3.new(3, 1.5, 0.3)
	rearFins.CFrame = CFrame.new(position) * CFrame.new(0, 1.2, 4)
	rearFins.Anchored = false
	rearFins.Material = Enum.Material.Neon
	rearFins.Color = Color3.fromRGB(255, 100, 50)
	rearFins.Parent = model

	local engineCover = Instance.new("Part")
	engineCover.Name = "EngineCover"
	engineCover.Size = Vector3.new(2.5, 0.8, 2)
	engineCover.CFrame = CFrame.new(position) * CFrame.new(0, 1.2, -2)
	engineCover.Anchored = false
	engineCover.Material = Enum.Material.CorrodedMetal
	engineCover.Color = Color3.fromRGB(50, 50, 50)
	engineCover.Parent = model

	local weaponMount = Instance.new("Part")
	weaponMount.Name = "WeaponMount"
	weaponMount.Size = Vector3.new(2, 0.5, 1)
	weaponMount.CFrame = CFrame.new(position) * CFrame.new(0, 1.5, -4)
	weaponMount.Anchored = false
	weaponMount.Material = Enum.Material.Neon
	weaponMount.Color = Color3.fromRGB(255, 50, 50)
	weaponMount.Parent = model

	local seat = Instance.new("VehicleSeat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(2, 1, 2)
	seat.CFrame = CFrame.new(position) * CFrame.new(0, 1.3, 0.5)
	seat.Anchored = false
	seat.CanCollide = false
	seat.Parent = model

	self:AddWheels(model, position, 0.85)
	self:AddExhaust(model, position, Color3.fromRGB(255, 50, 50))
	self:WeldVehicle(model, chassis)
end

function VehicleSpawner:CreateSecretVehicle(model, position, vehicleType)
	local chassis = Instance.new("Part")
	chassis.Name = "Chassis"
	chassis.Size = Vector3.new(5, 2, 10)
	chassis.Position = position
	chassis.Anchored = false
	chassis.CanCollide = true
	chassis.Material = Enum.Material.Neon
	chassis.Color = Color3.fromRGB(255, 215, 0)
	chassis.Parent = model

	local mainBody = Instance.new("Part")
	mainBody.Name = "Body"
	mainBody.Size = Vector3.new(4.5, 2, 8)
	mainBody.CFrame = CFrame.new(position) * CFrame.new(0, 1, 0)
	mainBody.Anchored = false
	mainBody.CanCollide = true
	mainBody.Material = Enum.Material.Neon
	mainBody.Color = Color3.fromRGB(255, 215, 0)
	mainBody.Parent = model

	local cockpit = Instance.new("Part")
	cockpit.Name = "Cockpit"
	cockpit.Size = Vector3.new(3.5, 1.5, 3)
	cockpit.CFrame = CFrame.new(position) * CFrame.new(0, 3, 0.5)
	cockpit.Anchored = false
	cockpit.CanCollide = true
	cockpit.Material = Enum.Material.Glass
	cockpit.Color = Color3.fromRGB(0, 255, 255)
	cockpit.Transparency = 0.3
	cockpit.Parent = model

	local nose = Instance.new("Part")
	nose.Name = "Nose"
	nose.Size = Vector3.new(3.5, 1.5, 4)
	nose.CFrame = CFrame.new(position) * CFrame.new(0, 0.75, -6)
	nose.Anchored = false
	nose.CanCollide = true
	nose.Material = Enum.Material.Neon
	nose.Color = Color3.fromRGB(255, 50, 50)
	nose.Parent = model

	local spike = Instance.new("Part")
	spike.Name = "FrontSpike"
	spike.Size = Vector3.new(0.5, 0.5, 5)
	spike.CFrame = CFrame.new(position) * CFrame.new(0, 0.75, -8.5)
	spike.Anchored = false
	spike.Material = Enum.Material.Neon
	spike.Color = Color3.fromRGB(255, 255, 255)
	spike.Parent = model

	local wings = Instance.new("Part")
	wings.Name = "Wings"
	wings.Size = Vector3.new(12, 0.5, 4)
	wings.CFrame = CFrame.new(position) * CFrame.new(0, 1.5, 0)
	wings.Anchored = false
	wings.Material = Enum.Material.Neon
	wings.Color = Color3.fromRGB(255, 215, 0)
	wings.Parent = model

	local wingBladeL = Instance.new("Part")
	wingBladeL.Name = "WingBladeLeft"
	wingBladeL.Size = Vector3.new(0.3, 1, 5)
	wingBladeL.CFrame = CFrame.new(position) * CFrame.new(-6, 1.5, 0)
	wingBladeL.Anchored = false
	wingBladeL.Material = Enum.Material.Neon
	wingBladeL.Color = Color3.fromRGB(255, 50, 50)
	wingBladeL.Parent = model

	local wingBladeR = Instance.new("Part")
	wingBladeR.Name = "WingBladeRight"
	wingBladeR.Size = Vector3.new(0.3, 1, 5)
	wingBladeR.CFrame = CFrame.new(position) * CFrame.new(6, 1.5, 0)
	wingBladeR.Anchored = false
	wingBladeR.Material = Enum.Material.Neon
	wingBladeR.Color = Color3.fromRGB(255, 50, 50)
	wingBladeR.Parent = model

	local rearWing = Instance.new("Part")
	rearWing.Name = "RearWing"
	rearWing.Size = Vector3.new(6, 0.5, 2)
	rearWing.CFrame = CFrame.new(position) * CFrame.new(0, 3.5, 4.5)
	rearWing.Anchored = false
	rearWing.Material = Enum.Material.Neon
	rearWing.Color = Color3.fromRGB(255, 50, 50)
	rearWing.Parent = model

	local turboEngine = Instance.new("Part")
	turboEngine.Name = "TurboEngine"
	turboEngine.Size = Vector3.new(3, 2, 3)
	turboEngine.CFrame = CFrame.new(position) * CFrame.new(0, 1.5, -3)
	turboEngine.Anchored = false
	turboEngine.Material = Enum.Material.Neon
	turboEngine.Color = Color3.fromRGB(100, 100, 255)
	turboEngine.Parent = model

	local thrust = Instance.new("Part")
	thrust.Name = "ThrustLeft"
	thrust.Size = Vector3.new(0.8, 0.8, 4)
	thrust.CFrame = CFrame.new(position) * CFrame.new(-1, 1.5, -4.5)
	thrust.Anchored = false
	thrust.Material = Enum.Material.Neon
	thrust.Color = Color3.fromRGB(255, 100, 50)
	thrust.Parent = model

	local thrust2 = Instance.new("Part")
	thrust2.Name = "ThrustRight"
	thrust2.Size = Vector3.new(0.8, 0.8, 4)
	thrust2.CFrame = CFrame.new(position) * CFrame.new(1, 1.5, -4.5)
	thrust2.Anchored = false
	thrust2.Material = Enum.Material.Neon
	thrust2.Color = Color3.fromRGB(255, 100, 50)
	thrust2.Parent = model

	local thrustLight1 = Instance.new("PointLight")
	thrustLight1.Color = Color3.fromRGB(255, 100, 50)
	thrustLight1.Brightness = 3
	thrustLight1.Range = 15
	thrustLight1.Parent = thrust

	local thrustLight2 = Instance.new("PointLight")
	thrustLight2.Color = Color3.fromRGB(255, 100, 50)
	thrustLight2.Brightness = 3
	thrustLight2.Range = 15
	thrustLight2.Parent = thrust2

	local ramBar = Instance.new("Part")
	ramBar.Name = "RamBar"
	ramBar.Size = Vector3.new(4, 1, 1)
	ramBar.CFrame = CFrame.new(position) * CFrame.new(0, 0.5, -7.5)
	ramBar.Anchored = false
	ramBar.Material = Enum.Material.CorrodedMetal
	ramBar.Color = Color3.fromRGB(100, 100, 100)
	ramBar.Parent = model

	local nukeLauncher = Instance.new("Part")
	nukeLauncher.Name = "NukeLauncher"
	nukeLauncher.Size = Vector3.new(1.5, 1.5, 3)
	nukeLauncher.CFrame = CFrame.new(position) * CFrame.new(0, 2.5, -5)
	nukeLauncher.Anchored = false
	nukeLauncher.Material = Enum.Material.Neon
	nukeLauncher.Color = Color3.fromRGB(255, 0, 0)
	nukeLauncher.Parent = model

	local nukeLauncher2 = Instance.new("Part")
	nukeLauncher2.Name = "NukeLauncher2"
	nukeLauncher2.Size = Vector3.new(1.5, 1.5, 3)
	nukeLauncher2.CFrame = CFrame.new(position) * CFrame.new(-2, 2.5, -5)
	nukeLauncher2.Anchored = false
	nukeLauncher2.Material = Enum.Material.Neon
	nukeLauncher2.Color = Color3.fromRGB(255, 0, 0)
	nukeLauncher2.Parent = model

	local sideArmorL = Instance.new("Part")
	sideArmorL.Name = "SideArmorLeft"
	sideArmorL.Size = Vector3.new(0.5, 1.5, 7)
	sideArmorL.CFrame = CFrame.new(position) * CFrame.new(-2.5, 0.75, 0)
	sideArmorL.Anchored = false
	sideArmorL.Material = Enum.Material.CorrodedMetal
	sideArmorL.Color = Color3.fromRGB(80, 80, 80)
	sideArmorL.Parent = model

	local sideArmorR = Instance.new("Part")
	sideArmorR.Name = "SideArmorRight"
	sideArmorR.Size = Vector3.new(0.5, 1.5, 7)
	sideArmorR.CFrame = CFrame.new(position) * CFrame.new(2.5, 0.75, 0)
	sideArmorR.Anchored = false
	sideArmorR.Material = Enum.Material.CorrodedMetal
	sideArmorR.Color = Color3.fromRGB(80, 80, 80)
	sideArmorR.Parent = model

	local exhaust1 = Instance.new("Part")
	exhaust1.Name = "Exhaust1"
	exhaust1.Size = Vector3.new(0.6, 0.6, 2)
	exhaust1.CFrame = CFrame.new(position) * CFrame.new(-1.5, 0.3, 5)
	exhaust1.Anchored = false
	exhaust1.Material = Enum.Material.Neon
	exhaust1.Color = Color3.fromRGB(255, 215, 0)
	exhaust1.Parent = model

	local exhaust2 = Instance.new("Part")
	exhaust2.Name = "Exhaust2"
	exhaust2.Size = Vector3.new(0.6, 0.6, 2)
	exhaust2.CFrame = CFrame.new(position) * CFrame.new(1.5, 0.3, 5)
	exhaust2.Anchored = false
	exhaust2.Material = Enum.Material.Neon
	exhaust2.Color = Color3.fromRGB(255, 215, 0)
	exhaust2.Parent = model

	local exhaustLight1 = Instance.new("PointLight")
	exhaustLight1.Color = Color3.fromRGB(255, 215, 0)
	exhaustLight1.Brightness = 2
	exhaustLight1.Range = 5
	exhaustLight1.Parent = exhaust1

	local exhaustLight2 = Instance.new("PointLight")
	exhaustLight2.Color = Color3.fromRGB(255, 215, 0)
	exhaustLight2.Brightness = 2
	exhaustLight2.Range = 5
	exhaustLight2.Parent = exhaust2

	local seat = Instance.new("VehicleSeat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(2, 1, 2)
	seat.CFrame = CFrame.new(position) * CFrame.new(0, 1.8, 1)
	seat.Anchored = false
	seat.CanCollide = false
	seat.Parent = model

	local weaponMount = Instance.new("Part")
	weaponMount.Name = "WeaponMount"
	weaponMount.Size = Vector3.new(3, 0.8, 2)
	weaponMount.CFrame = CFrame.new(position) * CFrame.new(0, 1.5, -5)
	weaponMount.Anchored = false
	weaponMount.Material = Enum.Material.Neon
	weaponMount.Color = Color3.fromRGB(255, 0, 0)
	weaponMount.Parent = model

	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = "AuraParticles"
	particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 215, 0))
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0),
	})
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	particleEmitter.Lifetime = NumberRange.new(1, 2)
	particleEmitter.Rate = 100
	particleEmitter.Speed = NumberRange.new(5, 10)
	particleEmitter.SpreadAngle = Vector2.new(360, 360)
	particleEmitter.Parent = chassis

	self:AddSecretWheels(model, position)
	self:WeldVehicle(model, chassis)

	print("[VehicleSpawner] SECRET VEHICLE 'DIMI BEAST' SPAWNED!")
end

function VehicleSpawner:AddSecretWheels(model, position)
	local wheelPositions = {
		{ -2.3, -1, -3 },
		{ 2.3, -1, -3 },
		{ -2.3, -1, 3 },
		{ 2.3, -1, 3 },
	}

	for i, wheelPos in ipairs(wheelPositions) do
		local wheel = Instance.new("Part")
		wheel.Name = "Wheel_" .. i
		wheel.Shape = Enum.PartType.Cylinder
		wheel.Size = Vector3.new(1.2, 1.2, 1.2)
		wheel.CFrame = CFrame.new(position) * CFrame.new(unpack(wheelPos)) * CFrame.Angles(0, 0, math.rad(90))
		wheel.Anchored = false
		wheel.Material = Enum.Material.Neon
		wheel.Color = Color3.fromRGB(255, 215, 0)
		wheel.Parent = model

		local wheelGlow = Instance.new("PointLight")
		wheelGlow.Color = Color3.fromRGB(255, 215, 0)
		wheelGlow.Brightness = 1
		wheelGlow.Range = 5
		wheelGlow.Parent = wheel
	end
end

function VehicleSpawner:AddWheels(model, position, wheelSize)
	local wheelPositions = {
		{ -1.8, -0.75, -2.5 },
		{ 1.8, -0.75, -2.5 },
		{ -1.8, -0.75, 2.5 },
		{ 1.8, -0.75, 2.5 },
	}

	for i, wheelPos in ipairs(wheelPositions) do
		local wheel = Instance.new("Part")
		wheel.Name = "Wheel_" .. i
		wheel.Shape = Enum.PartType.Cylinder
		wheel.Size = Vector3.new(wheelSize, wheelSize, wheelSize)
		wheel.CFrame = CFrame.new(position) * CFrame.new(unpack(wheelPos)) * CFrame.Angles(0, 0, math.rad(90))
		wheel.Anchored = false
		wheel.Material = Enum.Material.Rubber
		wheel.Color = Color3.fromRGB(30, 30, 30)
		wheel.Parent = model
	end
end

function VehicleSpawner:AddExhaust(model, position, accentColor)
	local exhaustPositions = {
		{ -1.2, 0.3, 4 },
		{ 1.2, 0.3, 4 },
	}

	for i, exhaustPos in ipairs(exhaustPositions) do
		local exhaust = Instance.new("Part")
		exhaust.Name = "Exhaust_" .. i
		exhaust.Size = Vector3.new(0.4, 0.4, 1)
		exhaust.CFrame = CFrame.new(position) * CFrame.new(unpack(exhaustPos))
		exhaust.Anchored = false
		exhaust.Material = Enum.Material.Neon
		exhaust.Color = accentColor
		exhaust.Parent = model

		local flameLight = Instance.new("PointLight")
		flameLight.Name = "ExhaustLight"
		flameLight.Color = Color3.fromRGB(255, 100, 50)
		flameLight.Brightness = 0.5
		flameLight.Range = 3
		flameLight.Parent = exhaust
	end
end

function VehicleSpawner:WeldVehicle(model, chassis)
	local parts = model:GetDescendants()
	for _, part in ipairs(parts) do
		if part:IsA("BasePart") and part ~= chassis then
			local weld = Instance.new("Weld")
			weld.Part0 = chassis
			weld.Part1 = part
			weld.C0 = chassis.CFrame:ToObjectSpace(part.CFrame)
			weld.Parent = chassis
		end
	end

	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Name = "BodyVelocity"
	bodyVelocity.Velocity = Vector3.new(0, 0, 0)
	bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVelocity.Parent = chassis

	local bodyGyro = Instance.new("BodyGyro")
	bodyGyro.Name = "BodyGyro"
	bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bodyGyro.P = 1000
	bodyGyro.D = 100
	bodyGyro.Parent = chassis

	local vehicleData = Instance.new("Folder")
	vehicleData.Name = "VehicleData"
	vehicleData.Parent = model

	local typeIdValue = Instance.new("StringValue")
	typeIdValue.Name = "TypeId"
	typeIdValue.Value = model.Name:match("Vehicle_(%w+)")
	typeIdValue.Parent = vehicleData

	local speedValue = Instance.new("NumberValue")
	speedValue.Name = "MaxSpeed"
	speedValue.Value = 80
	speedValue.Parent = vehicleData

	local healthValue = Instance.new("NumberValue")
	healthValue.Name = "MaxHealth"
	healthValue.Value = 200
	healthValue.Parent = vehicleData

	model.PrimaryPart = chassis
	model.Parent = workspace

	self:CreateSpawnEffect(position)
end

function VehicleSpawner:CreateSpawnEffect(position)
	local effect = Instance.new("Part")
	effect.Name = "SpawnEffect"
	effect.Size = Vector3.new(15, 1, 15)
	effect.Position = position - Vector3.new(0, 2, 0)
	effect.Color = Color3.fromRGB(50, 255, 50)
	effect.Material = Enum.Material.Neon
	effect.Transparency = 0.5
	effect.Anchored = true
	effect.CanCollide = false
	effect.Parent = workspace

	local ring = Instance.new("Part")
	ring.Name = "SpawnRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(15, 0.5, 15)
	ring.CFrame = CFrame.new(position - Vector3.new(0, 1, 0)) * CFrame.Angles(math.rad(90), 0, 0)
	ring.Color = Color3.fromRGB(100, 255, 100)
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.7
	ring.Anchored = true
	ring.CanCollide = false
	ring.Parent = workspace

	local tweenService = game:GetService("TweenService")

	task.spawn(function()
		for i = 1, 10 do
			ring.Size = Vector3.new(15 - i, 0.5, 15 - i)
			ring.Transparency = 0.7 + (i * 0.03)
			task.wait(0.1)
		end
		effect:Destroy()
		ring:Destroy()
	end)
end

function VehicleSpawner:DespawnVehicle(player)
	local vehicleData = self.ActiveVehicles[player]
	if vehicleData then
		local spawnIndex = vehicleData.SpawnIndex
		self:ReleaseSpawnPoint(spawnIndex)

		if vehicleData.Vehicle and vehicleData.Vehicle.Parent then
			self:CreateDespawnEffect(vehicleData.Vehicle.Position)
			vehicleData.Vehicle:Destroy()
		end

		self.ActiveVehicles[player] = nil
	end
end

function VehicleSpawner:CreateDespawnEffect(position)
	local effect = Instance.new("Part")
	effect.Name = "DespawnEffect"
	effect.Shape = Enum.PartType.Ball
	effect.Size = Vector3.new(1, 1, 1)
	effect.Position = position
	effect.Color = Color3.fromRGB(255, 50, 50)
	effect.Material = Enum.Material.Neon
	effect.Transparency = 0.5
	effect.Anchored = true
	effect.CanCollide = false
	effect.Parent = workspace

	local tweenService = game:GetService("TweenService")
	local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)

	local tween = tweenService:Create(effect, tweenInfo, {
		Size = Vector3.new(20, 20, 20),
		Transparency = 1,
	})
	tween:Play()

	tween.Completed:Connect(function()
		effect:Destroy()
	end)
end

function VehicleSpawner:GetVehicleTypes()
	return self.VehicleTypes
end

function VehicleSpawner:GetPlayerVehicle(player)
	local vehicleData = self.ActiveVehicles[player]
	return vehicleData and vehicleData.Vehicle or nil
end

function VehicleSpawner:GetVehicleStats(vehicle)
	if not vehicle then return nil end

	local vehicleData = vehicle:FindFirstChild("VehicleData")
	if not vehicleData then return nil end

	return {
		TypeId = vehicleData:FindFirstChild("TypeId") and vehicleData.TypeId.Value or "Unknown",
		MaxSpeed = vehicleData:FindFirstChild("MaxSpeed") and vehicleData.MaxSpeed.Value or 80,
		MaxHealth = vehicleData:FindFirstChild("MaxHealth") and vehicleData.MaxHealth.Value or 200,
		Armor = vehicleData:FindFirstChild("Armor") and vehicleData.Armor.Value or 1.0,
		Weapons = vehicleData:FindFirstChild("Weapons") and vehicleData.Weapons.Value or "Ram",
	}
end

function VehicleSpawner:RespawnVehicle(player)
	local currentVehicle = self:GetPlayerVehicle(player)
	if currentVehicle then
		self:DespawnVehicle(player)
	end

	local vehicle, vehicleType = self:SpawnVehicle(player, "Standard")
	return vehicle, vehicleType
end

function VehicleSpawner:Update(deltaTime)
	for player, vehicleData in pairs(self.ActiveVehicles) do
		if not vehicleData.Vehicle or not vehicleData.Vehicle.Parent then
			self.ActiveVehicles[player] = nil
		end
	end
end

return VehicleSpawner
