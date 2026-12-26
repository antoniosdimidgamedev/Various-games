--[[
	VehicleController: Handles vehicle physics, movement, and combat
	Features:
	- Physics-based movement with acceleration/braking
	- Steering with drift mechanics
	- Weapon system (Ram, Projectile, Mine)
	- Health and damage handling
	- Boost system
]]

local VehicleController = {}
VehicleController.__index = VehicleController

function VehicleController.new(vehicle)
	local self = setmetatable({}, VehicleController)
	self.Vehicle = vehicle
	self.Driver = nil
	self.MaxSpeed = 80
	self.CurrentSpeed = 0
	self.Acceleration = 0
	self.MaxHealth = 200
	self.CurrentHealth = 200
	self.WeaponCooldown = 0
	self.IsBoosting = false
	self.BoostFuel = 100
	self.IsDestroyed = false
	self.WeaponType = "Ram"
	self.LastCheckpoint = 0
	self.LapCount = 0
	self.Position = 1
	self.InCombat = false
	self.AggroTarget = nil

	local seat = vehicle:FindFirstChild("Seat")
	if seat then
		self.Seat = seat
	end

	local chassis = vehicle:FindFirstChild("Chassis")
	if chassis then
		self.Chassis = chassis
	end

	return self
end

function VehicleController:EquipWeapon(weaponType)
	self.WeaponType = weaponType or "Ram"
end

function VehicleController:Accelerate(deltaTime, inputValue)
	if self.IsDestroyed then return end
	local accelRate = self.IsBoosting and 2.5 or 1.5
	self.CurrentSpeed = math.min(self.CurrentSpeed + inputValue * accelRate * deltaTime * 60, self.MaxSpeed)
end

function VehicleController:Brake(deltaTime, inputValue)
	if self.IsDestroyed then return end
	local decelRate = 3.0
	self.CurrentSpeed = math.max(self.CurrentSpeed - inputValue * decelRate * deltaTime * 60, -self.MaxSpeed * 0.3)
end

function VehicleController:Steer(deltaTime, inputValue)
	if self.IsDestroyed or not self.Chassis then return end
	local steerRate = 2.5
	local targetAngle = inputValue * steerRate * deltaTime
	local currentCFrame = self.Chassis.CFrame
	self.Chassis.CFrame = currentCFrame * CFrame.Angles(0, targetAngle, 0)
end

function VehicleController:ApplyBoost()
	if self.BoostFuel > 20 and not self.IsBoosting then
		self.IsBoosting = true
		self.BoostFuel = self.BoostFuel - 20
		task.delay(2, function()
			self.IsBoosting = false
		end)
	end
end

function VehicleController:RegenerateBoost(deltaTime)
	if not self.IsBoosting and self.BoostFuel < 100 then
		self.BoostFuel = math.min(self.BoostFuel + deltaTime * 10, 100)
	end
end

function VehicleController:FireWeapon(targetPosition)
	if self.WeaponCooldown > 0 or self.IsDestroyed then return end
	if self.WeaponType == "Ram" then
		self:ActivateRam()
		self.WeaponCooldown = 0.3
	elseif self.WeaponType == "Projectile" then
		self:FireProjectile(targetPosition)
		self.WeaponCooldown = 0.5
	elseif self.WeaponType == "Mine" then
		self:DropMine()
		self.WeaponCooldown = 2.0
	end
end

function VehicleController:ActivateRam()
	self.RamActive = true
	task.delay(1.5, function()
		self.RamActive = false
	end)
end

function VehicleController:FireProjectile(targetPosition)
	if not self.Chassis then return end
	local projectile = Instance.new("Part")
	projectile.Name = "Projectile"
	projectile.Size = Vector3.new(1, 1, 2)
	projectile.Shape = Enum.PartType.Cylinder
	projectile.Color = Color3.fromRGB(255, 100, 50)
	projectile.Material = Enum.Material.Neon
	projectile.CanCollide = false
	projectile.Anchored = false
	projectile.Parent = workspace

	local direction = (targetPosition - self.Chassis.Position).Unit
	projectile.CFrame = CFrame.new(self.Chassis.Position) * CFrame.Angles(0, math.atan2(-direction.X, -direction.Z), 0)

	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Velocity = direction * 150
	bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVelocity.Parent = projectile

	local damage = 25
	projectile.Touched:Connect(function(hit)
		if hit:IsDescendantOf(self.Vehicle) then return end
		if hit.Name == "Projectile" then return end
		projectile:Destroy()
	end)

	task.delay(3, function()
		if projectile and projectile.Parent then
			projectile:Destroy()
		end
	end)
end

function VehicleController:DropMine()
	if not self.Chassis then return end
	local mine = Instance.new("Part")
	mine.Name = "Mine"
	mine.Size = Vector3.new(2, 0.5, 2)
	mine.Shape = Enum.PartType.Cylinder
	mine.Color = Color3.fromRGB(255, 0, 0)
	mine.Material = Enum.Material.Neon
	mine.Anchored = true
	mine.CanCollide = true
	mine.Parent = workspace
	mine.CFrame = self.Chassis.CFrame * CFrame.new(0, -1.5, 0)

	task.delay(15, function()
		if mine and mine.Parent then
			mine:Destroy()
		end
	end)
end

function VehicleController:TakeDamage(amount, attacker)
	if self.IsDestroyed then return end
	self.CurrentHealth = self.CurrentHealth - amount
	self.InCombat = true
	self.AggroTarget = attacker

	if self.CurrentHealth <= 0 then
		self:Destroy()
	end
end

function VehicleController:Repair(amount)
	if self.IsDestroyed then return end
	self.CurrentHealth = math.min(self.CurrentHealth + amount, self.MaxHealth)
end

function VehicleController:HealPlayer(amount)
	self.MaxHealth = self.MaxHealth + (amount or 0)
	self.CurrentHealth = self.MaxHealth
end

function VehicleController:Destroy()
	self.IsDestroyed = true
	self.CurrentSpeed = 0

	if self.Vehicle then
		local explosion = Instance.new("Explosion")
		explosion.Position = self.Vehicle.Position
		explosion.BlastRadius = 20
		explosion.BlastPressure = 50000
		explosion.Parent = workspace

		for _, part in pairs(self.Vehicle:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = true
				local bodyVelocity = Instance.new("BodyVelocity")
				bodyVelocity.Velocity = Vector3.new(math.random(-50, 50), math.random(20, 50), math.random(-50, 50))
				bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
				bodyVelocity.Parent = part
			end
		end
	end

	task.delay(5, function()
		if self.Vehicle and self.Vehicle.Parent then
			self.Vehicle:Destroy()
		end
	end)
end

function VehicleController:GetHealthPercent()
	return self.CurrentHealth / self.MaxHealth
end

function VehicleController:GetState()
	return {
		Health = self.CurrentHealth,
		MaxHealth = self.MaxHealth,
		Speed = self.CurrentSpeed,
		Position = self.Position,
		Lap = self.LapCount,
		IsDestroyed = self.IsDestroyed,
		IsBoosting = self.IsBoosting,
		WeaponType = self.WeaponType,
		BoostFuel = self.BoostFuel,
		InCombat = self.InCombat,
	}
end

function VehicleController:Update(deltaTime)
	if self.IsDestroyed then return end
	if self.WeaponCooldown > 0 then
		self.WeaponCooldown = self.WeaponCooldown - deltaTime
	end
	self:RegenerateBoost(deltaTime)

	if self.InCombat and not self.AggroTarget then
		self.InCombat = false
	end
end

return VehicleController
