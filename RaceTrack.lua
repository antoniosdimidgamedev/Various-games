--[[
	RaceTrack: Track generation, checkpoints, and power-ups
	Features:
	- Procedural or hand-crafted track support
	- Checkpoint system for lap counting
	- Power-up spawning
	- Multiple track layouts
]]

local RaceTrack = {}
RaceTrack.__index = RaceTrack

local TrackTypes = {
	CIRCUIT = "Circuit",
	LAP = "Lap",
	ARENA = "Arena",
	DESERT = "Desert",
}

function RaceTrack.new(trackType, config)
	local self = setmetatable({}, RaceTrack)
	self.TrackType = trackType or TrackTypes.CIRCUIT
	self.Config = config or {}
	self.Waypoints = {}
	self.Checkpoints = {}
	self.PowerUps = {}
	self.SpawnPoints = {}
	self.FinishLine = nil
	self.IsActive = false

	return self
end

function RaceTrack:GenerateCircuitTrack(center, radius, segments)
	local waypoints = {}
	for i = 1, segments do
		local angle = (i / segments) * math.pi * 2
		local x = center.X + math.cos(angle) * radius
		local z = center.Z + math.sin(angle) * radius
		local y = center.Y + math.sin(angle * 2) * 10

		local waypoint = Instance.new("Part")
		waypoint.Name = "Waypoint_" .. i
		waypoint.Size = Vector3.new(5, 5, 5)
		waypoint.Position = Vector3.new(x, y, z)
		waypoint.Transparency = 1
		waypoint.Anchored = true
		waypoint.CanCollide = false
		waypoint.Parent = workspace

		table.insert(waypoints, waypoint)
	end

	self.Waypoints = waypoints
	self:CreateCheckpoints(waypoints)
	self:CreateSpawnPoints(center, 8)
	self:CreateFinishLine(waypoints[1].Position)

	return waypoints
end

function RaceTrack:GenerateDesertTrack(pathPoints)
	local waypoints = {}
	for i, point in ipairs(pathPoints) do
		local waypoint = Instance.new("Part")
		waypoint.Name = "Waypoint_" .. i
		waypoint.Size = Vector3.new(5, 5, 5)
		waypoint.Position = point
		waypoint.Transparency = 1
		waypoint.Anchored = true
		waypoint.CanCollide = false
		waypoint.Parent = workspace

		table.insert(waypoints, waypoint)
	end

	self.Waypoints = waypoints
	self:CreateCheckpoints(waypoints)
	self:CreateSpawnPoints(pathPoints[1], 8)
	self:CreateFinishLine(waypoints[1].Position)

	self:AddDesertDecorations()

	return waypoints
end

function RaceTrack:CreateCheckpoints(waypoints)
	local checkpointInterval = math.floor(#waypoints / 4)
	for i = 1, #waypoints, checkpointInterval do
		local waypoint = waypoints[i]
		local nextWaypoint = waypoints[(i % #waypoints) + 1]

		local direction = (nextWaypoint.Position - waypoint.Position).Unit
		local perpendicular = direction:Cross(Vector3.new(0, 1, 0)).Unit

		local checkpoint = Instance.new("Part")
		checkpoint.Name = "Checkpoint_" .. i
		checkpoint.Size = Vector3.new(20, 15, 1)
		checkpoint.Position = waypoint.Position + Vector3.new(0, 7, 0)
		checkpoint.CFrame = CFrame.new(checkpoint.Position) * CFrame.Angles(0, math.atan2(-direction.X, -direction.Z), 0)
		checkpoint.Color = Color3.fromRGB(0, 255, 100)
		checkpoint.Material = Enum.Material.Neon
		checkpoint.Transparency = 0.5
		checkpoint.Anchored = true
		checkpoint.CanCollide = false
		checkpoint.Parent = workspace

		local detection = Instance.new("BoolValue")
		detection.Name = "DetectionZone"
		detection.Value = false
		detection.Parent = checkpoint

		table.insert(self.Checkpoints, {
			Part = checkpoint,
			Index = i,
			TriggeredBy = {},
		})
	end
end

function RaceTrack:CreateSpawnPoints(startPosition, count)
	for i = 1, count do
		local angle = ((i - 1) / count) * math.pi * 2
		local offset = Vector3.new(math.cos(angle) * 10, 2, math.sin(angle) * 10)

		local spawnPoint = Instance.new("SpawnLocation")
		spawnPoint.Name = "Spawn_" .. i
		spawnPoint.Size = Vector3.new(8, 1, 12)
		spawnPoint.Position = startPosition + offset
		spawnPoint.Color = Color3.fromRGB(100, 100, 100)
		spawnPoint.Material = Enum.Material.Metal
		spawnPoint.Anchored = true
		spawnPoint.CanCollide = true
		spawnPoint.Neutral = false
		spawnPoint.Parent = workspace

		table.insert(self.SpawnPoints, {
			Part = spawnPoint,
			Index = i,
			Occupied = false,
		})
	end
end

function RaceTrack:CreateFinishLine(position)
	local finishLine = Instance.new("Part")
	finishLine.Name = "FinishLine"
	finishLine.Size = Vector3.new(30, 10, 2)
	finishLine.Position = position + Vector3.new(0, 5, 0)
	finishLine.Color = Color3.fromRGB(255, 215, 0)
	finishLine.Material = Enum.Material.Neon
	finishLine.Anchored = true
	finishLine.CanCollide = false
	finishLine.Parent = workspace

	local decal = Instance.new("Decal")
	decal.Face = Enum.NormalId.Front
	decal.Texture = "rbxassetid://6023426925"
	decal.Parent = finishLine

	self.FinishLine = finishLine
end

function RaceTrack:SpawnPowerUp(position, powerUpType)
	local powerUp = Instance.new("Part")
	powerUp.Name = "PowerUp_" .. powerUpType
	powerUp.Size = Vector3.new(3, 3, 3)
	powerUp.Shape = Enum.PartType.Ball
	powerUp.Position = position
	powerUp.Color = self:GetPowerUpColor(powerUpType)
	powerUp.Material = Enum.Material.Neon
	powerUp.Anchored = true
	powerUp.CanCollide = false
	powerUp.Parent = workspace

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Size = UDim2.new(2, 0, 2, 0)
	billboardGui.StudsOffset = Vector3.new(0, 3, 0)
	billboardGui.Parent = powerUp

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = self:GetPowerUpIcon(powerUpType)
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextSize = 20
	label.Font = Enum.Font.GothamBold
	label.Parent = billboardGui

	local spinScript = Instance.new("Script")
	spinScript.Source = [[
		while true do
			script.Parent.Rotation = script.Parent.Rotation + Vector3.new(0, 5, 0)
			task.wait()
		end
	]]
	spinScript.Parent = powerUp

	local hoverScript = Instance.new("Script")
	hoverScript.Source = [[
		local startY = script.Parent.Position.Y
		while true do
			for i = 0, 1, 0.05 do
				script.Parent.Position = Vector3.new(script.Parent.Position.X, startY + math.sin(i * math.pi * 2) * 2, script.Parent.Position.Z)
				task.wait()
			end
		end
	]]
	hoverScript.Parent = powerUp

	table.insert(self.PowerUps, {
		Part = powerUp,
		Type = powerUpType,
		Position = position,
		SpawnTime = tick(),
		RespawnDelay = 30,
	})

	return powerUp
end

function RaceTrack:GetPowerUpColor(powerUpType)
	local colors = {
		Health = Color3.fromRGB(0, 255, 100),
		Weapon = Color3.fromRGB(255, 100, 50),
		Shield = Color3.fromRGB(100, 100, 255),
		Boost = Color3.fromRGB(255, 255, 100),
		Mine = Color3.fromRGB(255, 0, 0),
	}
	return colors[powerUpType] or Color3.fromRGB(255, 255, 255)
end

function RaceTrack:GetPowerUpIcon(powerUpType)
	local icons = {
		Health = "+",
		Weapon = "!",
		Shield = "O",
		Boost = "^",
		Mine = "*",
	}
	return icons[powerUpType] or "?"
end

function RaceTrack:SpawnPowerUpsAlongTrack()
	if #self.Waypoints == 0 then return end

	for i, waypoint in ipairs(self.Waypoints) do
		if i % 5 == 0 then
			local powerUpType = self:GetRandomPowerUpType()
			local offset = Vector3.new(math.random(-5, 5), 2, math.random(-5, 5))
			self:SpawnPowerUp(waypoint.Position + offset, powerUpType)
		end
	end
end

function RaceTrack:GetRandomPowerUpType()
	local types = { "Health", "Weapon", "Shield", "Boost", "Mine" }
	local weights = { 30, 25, 20, 15, 10 }

	local total = 0
	for _, weight in ipairs(weights) do
		total = total + weight
	end

	local roll = math.random(1, total)
	local cumulative = 0
	for i, weight in ipairs(weights) do
		cumulative = cumulative + weight
		if roll <= cumulative then
			return types[i]
		end
	end

	return types[1]
end

function RaceTrack:AddDesertDecorations()
	local decorationTypes = {
		"Rock",
		"Cactus",
		"Ruin",
	}

	for i, waypoint in ipairs(self.Waypoints) do
		if i % 8 == 0 then
			local decoration = Instance.new("Part")
			decoration.Name = decorationTypes[math.random(1, #decorationTypes)] .. "_" .. i
			decoration.Size = Vector3.new(math.random(3, 8), math.random(3, 15), math.random(3, 8))
			decoration.Position = waypoint.Position + Vector3.new(math.random(-30, 30), decoration.Size.Y / 2, math.random(-30, 30))
			decoration.Color = Color3.fromRGB(139, 90, 43)
			decoration.Material = Enum.Material.Slate
			decoration.Anchored = true
			decoration.Parent = workspace
		end
	end
end

function RaceTrack:CheckCheckpoint(player)
	for _, checkpoint in pairs(self.Checkpoints) do
		local dist = (checkpoint.Part.Position - player.Vehicle.Position).Magnitude
		if dist < 15 and not checkpoint.TriggeredBy[player] then
			checkpoint.TriggeredBy[player] = true
			return {
				Checkpoint = checkpoint,
				Player = player,
				IsFinishLine = checkpoint.Index == 1 and self:AllCheckpointsTriggered(player, checkpoint),
			}
		end
	end
	return nil
end

function RaceTrack:AllCheckpointsTriggered(player, currentCheckpoint)
	for _, checkpoint in pairs(self.Checkpoints) do
		if not checkpoint.TriggeredBy[player] then
			return false
		end
	end
	return true
end

function RaceTrack:ResetCheckpoints(player)
	for _, checkpoint in pairs(self.Checkpoints) do
		checkpoint.TriggeredBy[player] = nil
	end
end

function RaceTrack:CollectPowerUp(player, powerUp)
	for i, pu in ipairs(self.PowerUps) do
		if pu.Part == powerUp then
			local collected = false

			if pu.Type == "Health" then
				player.VehicleController:Repair(50)
				collected = true
			elseif pu.Type == "Weapon" then
				player.VehicleController:EquipWeapon("Projectile")
				collected = true
			elseif pu.Type == "Shield" then
				player.ShieldActive = true
				task.delay(10, function()
					player.ShieldActive = false
				end)
				collected = true
			elseif pu.Type == "Boost" then
				player.VehicleController:ApplyBoost()
				collected = true
			elseif pu.Type == "Mine" then
				player.VehicleController:EquipWeapon("Mine")
				collected = true
			end

			if collected then
				pu.Part:Destroy()
				table.remove(self.PowerUps, i)

				task.delay(pu.RespawnDelay, function()
					self:SpawnPowerUp(pu.Position, pu.Type)
				end)
			end

			return collected
		end
	end
	return false
end

function RaceTrack:GetNextSpawnPoint()
	for _, spawnPoint in pairs(self.SpawnPoints) do
		if not spawnPoint.Occupied then
			spawnPoint.Occupied = true
			return spawnPoint.Part.Position
		end
	end
	return self.SpawnPoints[1].Part.Position
end

function RaceTrack:ReleaseSpawnPoint(index)
	if self.SpawnPoints[index] then
		self.SpawnPoints[index].Occupied = false
	end
end

return RaceTrack
