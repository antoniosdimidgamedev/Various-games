--[[
	AIRacingOpponent: AI-controlled racing vehicles
	Features:
	- Waypoint-based pathfinding
	- Dynamic racing line optimization
	- Rubber-banding difficulty system
	- Combat decision making
]]

local AIRacingOpponent = {}
AIRacingOpponent.__index = AIRacingOpponent

function AIRacingOpponent.new(vehicle, config)
	local self = setmetatable({}, AIRacingOpponent)
	self.Vehicle = vehicle
	self.Config = config or {
		Aggression = 0.7,
		Speed = 1.0,
		AimAccuracy = 0.75,
		Name = "AI Racer " .. math.random(1, 999),
	}
	self.Waypoints = {}
	self.CurrentWaypointIndex = 1
	self.MaxSpeed = 80 * self.Config.Speed
	self.CurrentSpeed = 0
	self.SteerOffset = 0
	self.RacePosition = 1
	self.LapCount = 0
	self.LastCheckpointTime = tick()
	self.IsDestroyed = false
	self.TargetVehicle = nil
	self.DistanceToTarget = math.huge
	self.Controller = nil

	return self
end

function AIRacingOpponent:SetWaypoints(waypoints)
	self.Waypoints = waypoints
end

function AIRacingOpponent:Update(deltaTime)
	if self.IsDestroyed or not self.Controller then return end
	self:FollowWaypoints(deltaTime)
	self:HandleCombat(deltaTime)
end

function AIRacingOpponent:FollowWaypoints(deltaTime)
	if #self.Waypoints == 0 then return end
	local currentWaypoint = self.Waypoints[self.CurrentWaypointIndex]
	if not currentWaypoint then return end

	local vehiclePosition = self.Vehicle.Position
	local distanceToWaypoint = (currentWaypoint.Position - vehiclePosition).Magnitude

	if distanceToWaypoint < 15 then
		self.CurrentWaypointIndex = self.CurrentWaypointIndex + 1
		if self.CurrentWaypointIndex > #self.Waypoints then
			self.CurrentWaypointIndex = 1
			self.LapCount = self.LapCount + 1
		end
		self.LastCheckpointTime = tick()
	end

	local direction = (currentWaypoint.Position - vehiclePosition).Unit
	local targetCFrame = CFrame.lookAt(vehiclePosition, vehiclePosition + direction)
	local currentCFrame = self.Vehicle.PrimaryPart and self.Vehicle.PrimaryPart.CFrame or self.Vehicle:GetBoundingBox()
	local angle = currentCFrame:ToObjectSpace(targetCFrame)
	local steerInput = math.clamp(angle.Y / 45, -1, 1)

	if self.Controller and not self.Controller.IsDestroyed then
		self.Controller:Accelerate(deltaTime, 1)
		self.Controller:Steer(deltaTime, steerInput + self.SteerOffset)
	end

	local speedFactor = 1 - (math.abs(angle.Y) / 90) * 0.5
	self.CurrentSpeed = self.MaxSpeed * speedFactor
end

function AIRacingOpponent:HandleCombat(deltaTime)
	if not self.Config or self.Config.Aggression < 0.3 then return end

	local nearestEnemy = self:FindNearestEnemy()
	if nearestEnemy then
		self.TargetVehicle = nearestEnemy
		self.DistanceToTarget = (nearestEnemy.Vehicle.Position - self.Vehicle.Position).Magnitude

		if self.DistanceToTarget < 50 and self.Controller then
			local canAttack = math.random() < self.Config.Aggression
			if canAttack then
				self:AttackTarget(nearestEnemy)
			end
		end
	end
end

function AIRacingOpponent:FindNearestEnemy()
	local nearest = nil
	local nearestDist = math.huge

	for _, player in pairs(game.Players:GetPlayers()) do
		if player.Character and player.Character:FindFirstChild("Vehicle") then
			local dist = (player.Character.Vehicle.Position - self.Vehicle.Position).Magnitude
			if dist < nearestDist and dist < 150 then
				nearestDist = dist
				nearest = { Vehicle = player.Character.Vehicle, Player = player }
			end
		end
	end

	return nearest
end

function AIRacingOpponent:AttackTarget(target)
	if not self.Controller or self.Controller.IsDestroyed then return end
	self.Controller:FireWeapon(target.Vehicle.Position)
end

function AIRacingOpponent:CalculateRubberBanding(playerPosition, racePosition)
	if not self.Controller or self.Controller.IsDestroyed then return end

	local distanceToPlayer = (self.Vehicle.Position - playerPosition).Magnitude
	local positionDiff = self.RacePosition - racePosition

	if positionDiff < -2 and distanceToPlayer > 100 then
		self.MaxSpeed = self.MaxSpeed * 1.1
	elseif positionDiff > 2 and distanceToPlayer < 50 then
		self.MaxSpeed = self.MaxSpeed * 0.95
	end
end

function AIRacingOpponent:EvaluateDifficulty(playerSkill)
	local skillLevel = playerSkill or 0.5
	if skillLevel < 0.3 then
		self.Config.Aggression = 0.4
		self.Config.Speed = 0.75
		self.Config.AimAccuracy = 0.5
	elseif skillLevel < 0.6 then
		self.Config.Aggression = 0.65
		self.Config.Speed = 1.0
		self.Config.AimAccuracy = 0.7
	else
		self.Config.Aggression = 0.85
		self.Config.Speed = 1.2
		self.Config.AimAccuracy = 0.9
	end
end

function AIRacingOpponent:UpdateRacePosition(allRacers)
	local position = 1
	for _, racer in pairs(allRacers) do
		if racer ~= self then
			local selfProgress = self.LapCount * 1000 + self.CurrentWaypointIndex
			local racerProgress = racer.LapCount * 1000 + racer.CurrentWaypointIndex
			if racerProgress > selfProgress or
				(racerProgress == selfProgress and (racer.Vehicle.Position - self.Vehicle.Position).Magnitude < 5) then
				position = position + 1
			end
		end
	end
	self.RacePosition = position
end

return AIRacingOpponent
