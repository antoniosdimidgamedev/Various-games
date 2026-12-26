--[[
	AICombatEnemy: Aggressive AI enemies that attack players
	Features:
	- Homing/pursuit behavior
	- Weapon accuracy with difficulty scaling
	- Tactical positioning
	- Special attack patterns
]]

local AICombatEnemy = {}
AICombatEnemy.__index = AICombatEnemy

local EnemyStates = {
	IDLE = "Idle",
	PATROL = "Patrol",
	CHASE = "Chase",
	ATTACK = "Attack",
	EVADE = "Evade",
	RETREAT = "Retreat",
}

function AICombatEnemy.new(vehicle, difficulty)
	local self = setmetatable({}, AICombatEnemy)
	self.Vehicle = vehicle
	self.Difficulty = difficulty or "Medium"
	self.State = EnemyStates.PATROL
	self.Controller = nil
	self.Target = nil
	self.TargetLockTime = 0
	self.AttackCooldown = 0
	self.PreferredDistance = 30
	self.SightRange = 150
	self.WeaponReady = true
	self.IsDestroyed = false
	self.PatrolPoints = {}
	self.CurrentPatrolIndex = 1
	self.Health = 150
	self.MaxHealth = 150

	self:LoadDifficultySettings()

	return self
end

function AICombatEnemy:LoadDifficultySettings()
	if self.Difficulty == "Easy" then
		self.Settings = {
			Aggression = 0.5,
			Speed = 0.8,
			AimAccuracy = 0.6,
			Health = 100,
			AttackRange = 40,
			DecisionSpeed = 0.5,
		}
	elseif self.Difficulty == "Hard" then
		self.Settings = {
			Aggression = 0.9,
			Speed = 1.2,
			AimAccuracy = 0.9,
			Health = 200,
			AttackRange = 60,
			DecisionSpeed = 0.2,
		}
	else
		self.Settings = {
			Aggression = 0.7,
			Speed = 1.0,
			AimAccuracy = 0.75,
			Health = 150,
			AttackRange = 50,
			DecisionSpeed = 0.3,
		}
	end
	self.MaxHealth = self.Settings.Health
	self.Health = self.MaxHealth
end

function AICombatEnemy:SetPatrolPoints(points)
	self.PatrolPoints = points
end

function AICombatEnemy:Update(deltaTime)
	if self.IsDestroyed then return end

	self.AttackCooldown = math.max(0, self.AttackCooldown - deltaTime)

	self:SearchForTarget()

	if self.Target then
		self:UpdateCombatState(deltaTime)
	else
		self:Patrol(deltaTime)
	end

	self:ExecuteState(deltaTime)
end

function AICombatEnemy:SearchForTarget()
	local nearest = nil
	local nearestDist = self.SightRange

	for _, player in pairs(game.Players:GetPlayers()) do
		if player.Character and player.Character:FindFirstChild("Vehicle") then
			local dist = (player.Character.Vehicle.Position - self.Vehicle.Position).Magnitude
			if dist < nearestDist then
				nearestDist = dist
				nearest = player
			end
		end
	end

	if nearest then
		self.Target = nearest.Character.Vehicle
		self.TargetLockTime = tick()
	end
end

function AICombatEnemy:UpdateCombatState(deltaTime)
	if not self.Target or not self.Target.Parent then
		self.Target = nil
		self.State = EnemyStates.PATROL
		return
	end

	local distanceToTarget = (self.Target.Position - self.Vehicle.Position).Magnitude

	if distanceToTarget < self.Settings.AttackRange then
		self.State = EnemyStates.ATTACK
	elseif distanceToTarget < self.SightRange * 0.6 then
		self.State = EnemyStates.CHASE
	elseif self.Health < self.MaxHealth * 0.3 then
		self.State = EnemyStates.RETREAT
	else
		self.State = EnemyStates.CHASE
	end
end

function AICombatEnemy:Patrol(deltaTime)
	if #self.PatrolPoints == 0 then return end

	local currentPatrol = self.PatrolPoints[self.CurrentPatrolIndex]
	if not currentPatrol then return end

	local dist = (currentPatrol.Position - self.Vehicle.Position).Magnitude
	if dist < 10 then
		self.CurrentPatrolIndex = (self.CurrentPatrolIndex % #self.PatrolPoints) + 1
	end

	self:MoveTowards(currentPatrol.Position, deltaTime, 0.5)
end

function AICombatEnemy:ExecuteState(deltaTime)
	if self.State == EnemyStates.CHASE then
		self:Chase(deltaTime)
	elseif self.State == EnemyStates.ATTACK then
		self:Attack(deltaTime)
	elseif self.State == EnemyStates.RETREAT then
		self:Retreat(deltaTime)
	elseif self.State == EnemyStates.EVADE then
		self:Evade(deltaTime)
	end
end

function AICombatEnemy:Chase(deltaTime)
	if not self.Target then return end
	self:MoveTowards(self.Target.Position, deltaTime, 1.0)
end

function AICombatEnemy:Attack(deltaTime)
	if not self.Target or not self.Controller then return end

	local targetPosition = self.Target.Position
	local leadPosition = self:CalculateLeadPosition(targetPosition)

	if self.AttackCooldown <= 0 then
		self.Controller:FireWeapon(leadPosition)
		self.AttackCooldown = 1.0 / self.Settings.Aggression
	end

	local strafeDirection = math.random() > 0.5 and 1 or -1
	local offset = Vector3.new(strafeDirection * 10, 0, 0)
	self:MoveTowards(targetPosition + offset, deltaTime, 0.7)
end

function AICombatEnemy:Retreat(deltaTime)
	if not self.Target then
		self.State = EnemyStates.PATROL
		return
	end

	local retreatDirection = (self.Vehicle.Position - self.Target.Position).Unit
	local retreatPoint = self.Vehicle.Position + retreatDirection * 50
	self:MoveTowards(retreatPoint, deltaTime, 1.2)
end

function AICombatEnemy:Evade(deltaTime)
	if not self.Target then return end

	local evadeAngle = math.rad(math.random(-60, 60))
	local rightVector = self.Vehicle.CFrame.RightVector
	local evadeOffset = rightVector * math.tan(evadeAngle) * 20
	local evadePoint = self.Vehicle.Position + evadeOffset + self.Vehicle.CFrame.LookVector * 30

	self:MoveTowards(evadePoint, deltaTime, 1.5)
end

function AICombatEnemy:CalculateLeadPosition(targetPosition)
	if not self.Target or not self.Settings then return targetPosition end

	local distance = (targetPosition - self.Vehicle.Position).Magnitude
	local travelTime = distance / 150
	local targetVelocity = self.Target.AssemblyLinearVelocity
	local leadPosition = targetPosition + targetVelocity * travelTime * self.Settings.AimAccuracy

	return leadPosition
end

function AICombatEnemy:MoveTowards(targetPosition, deltaTime, speedMultiplier)
	if not self.Controller or self.Controller.IsDestroyed then return end

	local direction = (targetPosition - self.Vehicle.Position).Unit
	local targetAngle = math.atan2(-direction.X, -direction.Z)
	local currentAngle = self.Vehicle.PrimaryPart and self.Vehicle.PrimaryPart.Orientation.Y or 0
	local angleDiff = targetAngle - currentAngle

	while angleDiff > 180 do angleDiff = angleDiff - 360 end
	while angleDiff < -180 do angleDiff = angleDiff + 360 end

	local steerInput = math.clamp(angleDiff / 90, -1, 1)
	local speed = speedMultiplier * self.Settings.Speed

	self.Controller:Accelerate(deltaTime, speed)
	self.Controller:Steer(deltaTime, steerInput)
end

function AICombatEnemy:TakeDamage(amount)
	self.Health = self.Health - amount
	if self.Health <= 0 then
		self:Destroy()
	end
end

function AICombatEnemy:Destroy()
	self.IsDestroyed = true
	if self.Controller then
		self.Controller:Destroy()
	end
end

function AICombatEnemy:GetState()
	return {
		State = self.State,
		Health = self.Health,
		MaxHealth = self.MaxHealth,
		Difficulty = self.Difficulty,
		HasTarget = self.Target ~= nil,
	}
end

return AICombatEnemy
