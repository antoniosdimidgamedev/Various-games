--[[
	CombatSystem: Handles all combat mechanics
	Features:
	- Collision detection and damage
	- Projectile management
	- Ram mechanics
	- Mine placement and detection
	- Combat events and feedback
]]

local CombatSystem = {}
CombatSystem.__index = CombatSystem

function CombatSystem.new()
	local self = setmetatable({}, CombatSystem)
	self.ActiveProjectiles = {}
	self.ActiveMines = {}
	self.CombatLog = {}
	self.MaxCombatLog = 50
	self.DamageMultiplier = 1.0
	self.GlobalCooldown = 0

	return self
end

function CombatSystem:RegisterCollision(vehicle1, vehicle2, impactForce)
	if vehicle1 == vehicle2 then return end
	if impactForce < 20 then return end

	local controller1 = self:GetVehicleController(vehicle1)
	local controller2 = self:GetVehicleController(vehicle2)

	if not controller1 or not controller2 then return end

	local ramMultiplier = controller1.RamActive and 2.0 or 1.0
	local baseDamage = 15
	local damage = baseDamage * ramMultiplier * (impactForce / 50)

	local side = self:GetImpactSide(vehicle1, vehicle2)
	if side == "front" then
		damage = damage * 1.5
	elseif side == "side" then
		damage = damage * 1.2
	end

	controller2:TakeDamage(damage, vehicle1)

	if controller1.RamActive then
		controller1.RamActive = false
		self:RegisterHit(vehicle1, vehicle2, "ram", damage)
	end

	return damage
end

function CombatSystem:GetImpactSide(vehicle1, vehicle2)
	local direction = (vehicle2.Position - vehicle1.Position).Unit
	local forward = vehicle1.CFrame.LookVector

	local dot = forward:Dot(direction)
	if dot > 0.3 then
		return "front"
	elseif dot < -0.3 then
		return "back"
	else
		return "side"
	end
end

function CombatSystem:FireProjectile(shooter, targetPosition, weaponType)
	local projectile = Instance.new("Part")
	projectile.Name = "Projectile_" .. weaponType
	projectile.Size = Vector3.new(1, 1, 2)
	projectile.Shape = Enum.PartType.Cylinder
	projectile.Color = self:GetProjectileColor(weaponType)
	projectile.Material = Enum.Material.Neon
	projectile.CanCollide = false
	projectile.Anchored = false
	projectile.Parent = workspace

	local chassis = shooter:FindFirstChild("Chassis") or shooter.PrimaryPart
	if chassis then
		projectile.CFrame = CFrame.new(chassis.Position)
	else
		projectile.CFrame = CFrame.new(shooter.Position)
	end

	local direction = (targetPosition - projectile.Position).Unit
	projectile.CFrame = projectile.CFrame:ToObjectSpace(CFrame.Angles(0, math.atan2(-direction.X, -direction.Z), 0))

	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Velocity = direction * 150
	bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVelocity.Parent = projectile

	local trail = Instance.new("Trail")
	trail.Lifetime = 0.3
	trail.MinLength = 0.5
	trail.Transparency = NumberSequence.new(0.5, 1)
	trail.Color = ColorSequence.new(self:GetProjectileColor(weaponType))
	trail.Parent = projectile

	local projectileData = {
		Projectile = projectile,
		Shooter = shooter,
		WeaponType = weaponType,
		Damage = 25,
		SpawnTime = tick(),
		Trail = trail,
	}

	table.insert(self.ActiveProjectiles, projectileData)

	projectile.Touched:Connect(function(hit)
		self:OnProjectileHit(projectileData, hit)
	end)

	task.delay(3, function()
		self:RemoveProjectile(projectileData)
	end)

	return projectileData
end

function CombatSystem:GetProjectileColor(weaponType)
	local colors = {
		Ram = Color3.fromRGB(255, 100, 50),
		Projectile = Color3.fromRGB(255, 255, 100),
		Plasma = Color3.fromRGB(100, 100, 255),
	}
	return colors[weaponType] or Color3.fromRGB(255, 255, 255)
end

function CombatSystem:OnProjectileHit(projectileData, hit)
	if hit:IsDescendantOf(projectileData.Shooter) then return end
	if projectileData.Hit then return end

	projectileData.Hit = true

	local target = self:GetVehicleFromPart(hit)
	if target then
		local controller = self:GetVehicleController(target)
		if controller then
			controller:TakeDamage(projectileData.Damage, projectileData.Shooter)
			self:RegisterHit(projectileData.Shooter, target, projectileData.WeaponType, projectileData.Damage)
		end
	end

	self:CreateImpactEffect(projectileData.Projectile.Position)
	self:RemoveProjectile(projectileData)
end

function CombatSystem:RemoveProjectile(projectileData)
	projectileData.Projectile:Destroy()
	for i, proj in ipairs(self.ActiveProjectiles) do
		if proj == projectileData then
			table.remove(self.ActiveProjectiles, i)
			break
		end
	end
end

function CombatSystem:PlaceMine(owner, position)
	local mine = Instance.new("Part")
	mine.Name = "Mine"
	mine.Size = Vector3.new(2, 0.5, 2)
	mine.Shape = Enum.PartType.Cylinder
	mine.Color = Color3.fromRGB(255, 50, 50)
	mine.Material = Enum.Material.Neon
	mine.Anchored = true
	mine.CanCollide = true
	mine.Parent = workspace
	mine.CFrame = CFrame.new(position) * CFrame.Angles(math.rad(90), 0, 0)

	local detectionRadius = Instance.new("Part")
	detectionRadius.Name = "DetectionZone"
	detectionRadius.Size = Vector3.new(10, 10, 1)
	detectionRadius.Shape = Enum.PartType.Ball
	detectionRadius.Color = Color3.fromRGB(255, 0, 0)
	detectionRadius.Material = Enum.Material.ForceField
	detectionRadius.Transparency = 1
	detectionRadius.Anchored = true
	detectionRadius.CanCollide = false
	detectionRadius.Parent = mine

	local mineData = {
		Mine = mine,
		DetectionZone = detectionRadius,
		Owner = owner,
		Damage = 50,
		SpawnTime = tick(),
		Lifetime = 30,
		Armed = false,
	}

	task.delay(2, function()
		mineData.Armed = true
	end)

	detectionRadius.Touched:Connect(function(hit)
		if mineData.Armed then
			local target = self:GetVehicleFromPart(hit)
			if target and not target:IsDescendantOf(mineData.Owner) then
				self:DetonateMine(mineData)
			end
		end
	end)

	task.delay(mineData.Lifetime, function()
		if mine.Parent then
			self:RemoveMine(mineData)
		end
	end)

	table.insert(self.ActiveMines, mineData)

	return mineData
end

function CombatSystem:DetonateMine(mineData)
	if not mineData.Mine or not mineData.Mine.Parent then return end

	local explosion = Instance.new("Explosion")
	explosion.Position = mineData.Mine.Position
	explosion.BlastRadius = 20
	explosion.BlastPressure = 50000
	explosion.DestroyJointRadiusPercent = 100
	explosion.Parent = workspace

	for _, obj in pairs(workspace:GetDescendants()) do
		if obj:IsA("VehicleSeat") or obj:IsA("Seat") then
			local dist = (obj.Position - mineData.Mine.Position).Magnitude
			if dist < 20 then
				local occupant = obj.Parent
				if occupant then
					local controller = self:GetVehicleController(occupant)
					if controller then
						controller:TakeDamage(mineData.Damage, mineData.Owner)
						self:RegisterHit(mineData.Owner, occupant, "mine", mineData.Damage)
					end
				end
			end
		end
	end

	self:CreateImpactEffect(mineData.Mine.Position)
	self:RemoveMine(mineData)
end

function CombatSystem:RemoveMine(mineData)
	if mineData.Mine and mineData.Mine.Parent then
		mineData.Mine:Destroy()
	end
	for i, mine in ipairs(self.ActiveMines) do
		if mine == mineData then
			table.remove(self.ActiveMines, i)
			break
		end
	end
end

function CombatSystem:CreateImpactEffect(position)
	local effect = Instance.new("Part")
	effect.Name = "ImpactEffect"
	effect.Size = Vector3.new(5, 5, 5)
	effect.Shape = Enum.PartType.Ball
	effect.Position = position
	effect.Color = Color3.fromRGB(255, 150, 50)
	effect.Material = Enum.Material.Neon
	effect.Transparency = 0.5
	effect.Anchored = true
	effect.CanCollide = false
	effect.Parent = workspace

	local tweenService = game:GetService("TweenService")
	local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tween = tweenService:Create(effect, tweenInfo, {
		Size = Vector3.new(0, 0, 0),
		Transparency = 1
	})
	tween:Play()

	tween.Completed:Connect(function()
		effect:Destroy()
	end)
end

function CombatSystem:RegisterHit(attacker, target, weaponType, damage)
	local hitEvent = {
		Attacker = attacker,
		Target = target,
		WeaponType = weaponType,
		Damage = damage,
		Timestamp = tick(),
	}

	table.insert(self.CombatLog, hitEvent)
	if #self.CombatLog > self.MaxCombatLog then
		table.remove(self.CombatLog, 1)
	end

	Events:Fire("CombatHit", hitEvent)
end

function CombatSystem:GetVehicleFromPart(part)
	local model = part:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChild("Chassis") then
		return model
	end
	return nil
end

function CombatSystem:GetVehicleController(vehicle)
	local player = self:GetPlayerFromVehicle(vehicle)
	if player and player.VehicleController then
		return player.VehicleController
	end
	return nil
end

function CombatSystem:GetPlayerFromVehicle(vehicle)
	for _, player in pairs(game.Players:GetPlayers()) do
		if player.Character == vehicle or player.Character:FindFirstChild(vehicle.Name) then
			return player
		end
	end
	return nil
end

function CombatSystem:Update(deltaTime)
	for i = #self.ActiveMines, 1, -1, -1 do
		local mine = self.ActiveMines[i]
		if not mine.Mine or not mine.Mine.Parent then
			table.remove(self.ActiveMines, i)
		end
	end

	for i = #self.ActiveProjectiles, 1, -1, -1 do
		local proj = self.ActiveProjectiles[i]
		if not proj.Projectile or not proj.Projectile.Parent then
			table.remove(self.ActiveProjectiles, i)
		end
	end

	for i = #self.CombatLog, 1, -1, -1 do
		local event = self.CombatLog[i]
		if tick() - event.Timestamp > 10 then
			table.remove(self.CombatLog, i)
		end
	end
end

function CombatSystem:GetCombatStats()
	local stats = {
		TotalHits = #self.CombatLog,
		Projectiles = #self.ActiveProjectiles,
		Mines = #self.ActiveMines,
		RecentHits = {},
	}

	local recentTime = tick() - 10
	for _, event in ipairs(self.CombatLog) do
		if event.Timestamp > recentTime then
			table.insert(stats.RecentHits, event)
		end
	end

	return stats
end

return CombatSystem
