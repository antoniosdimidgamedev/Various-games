--[[
	GameManager: Main server-side game controller
	Features:
	- Game state management
	- Player handling
	- AI spawning and management
	- Race orchestration
	- Event broadcasting
]]

local GameManager = {}
GameManager.__index = GameManager

local GameStates = {
	LOBBY = "Lobby",
	COUNTDOWN = "Countdown",
	RACING = "Racing",
	FINISHED = "Finished",
}

function GameManager.new()
	local self = setmetatable({}, GameManager)
	self.GameState = GameStates.LOBBY
	self.Players = {}
	self.AIRacers = {}
	self.AIEnemies = {}
	self.NPCs = {}
	self.Track = nil
	self.CombatSystem = nil
	self.VehicleSpawner = nil
	self.WorldMap = nil
	self.SecretUnlock = nil
	self.Leaderboard = nil
	self.RickrollRoom = nil
	self.Config = require(script.Parent.Config)
	self.RaceStartTime = 0
	self.RaceDuration = 0
	self.CountdownTime = 5
	self.CurrentCountdown = 5

	return self
end

function GameManager:Initialize()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local ServerScriptService = game:GetService("ServerScriptService")

	Events = Instance.new("Folder")
	Events.Name = "GameEvents"
	Events.Parent = ReplicatedStorage

	local function createEvent(name)
		local remoteEvent = Instance.new("RemoteEvent")
		remoteEvent.Name = name
		remoteEvent.Parent = Events
		return remoteEvent
	end

	createEvent("PlayerJoined")
	createEvent("PlayerLeft")
	createEvent("RaceStart")
	createEvent("RaceEnd")
	createEvent("CombatHit")
	createEvent("CheckpointReached")
	createEvent("PlayerStateUpdate")
	createEvent("NPCInteract")
	createEvent("PlayerInput")
	createEvent("PlayerBoost")
	createEvent("PlayerFire")
	createEvent("PlayerMine")
	createEvent("OpenVehicleSelect")
	createEvent("SpawnVehicle")
	createEvent("DespawnVehicle")
	createEvent("PlayerRam")
	createEvent("PlayerHorn")
	createEvent("PlayerGrenade")
	createEvent("PlayerRepair")
	createEvent("PlayerShield")
	createEvent("PlayerEMP")
	createEvent("PlayerSwitchWeapon")
	createEvent("SpawnSecretVehicle")
	createEvent("PlayerNuke")

	self:InitializeCombatSystem()
	self:InitializeVehicleSpawner()
	self:InitializeWorldMap()
	self:InitializeSecretUnlock()
	self:InitializeLeaderboard()
	self:InitializeRickrollRoom()
	self:InitializeTrack()
	self:InitializeNPCs()
end

function GameManager:InitializeCombatSystem()
	local CombatSystem = require(script.Parent.CombatSystem)
	self.CombatSystem = CombatSystem.new()
end

function GameManager:InitializeVehicleSpawner()
	local VehicleSpawner = require(script.Parent.VehicleSpawner)
	self.VehicleSpawner = VehicleSpawner.new(self)
	self.VehicleSpawner:Initialize()
end

function GameManager:InitializeWorldMap()
	local WorldMap = require(script.Parent.WorldMap)
	self.WorldMap = WorldMap.new()
	self.WorldMap:BuildWorld()
end

function GameManager:InitializeSecretUnlock()
	local SecretUnlock = require(script.Parent.SecretUnlock)
	self.SecretUnlock = SecretUnlock.new()
	self.SecretUnlock:Initialize(self)
	self:SetupChatDetection()
end

function GameManager:InitializeLeaderboard()
	local Leaderboard = require(script.Parent.Leaderboard)
	self.Leaderboard = Leaderboard.new(self)
	self.Leaderboard:Initialize()
end

function GameManager:InitializeRickrollRoom()
	local RickrollRoom = require(script.Parent.RickrollRoom)
	self.RickrollRoom = RickrollRoom.new(self)
	self.RickrollRoom:Initialize()
end

function GameManager:SetupChatDetection()
	local Players = game:GetService("Players")

	Players.PlayerAdded:Connect(function(player)
		if self.SecretUnlock then
			self.SecretUnlock:LoadPlayerUnlocks(player)
		end
	end)

	Players.Chatted:Connect(function(player, message)
		if self.SecretUnlock and self.SecretUnlock:CheckChatMessage(player, message) then
			print("[GameManager] Secret unlocked by " .. player.Name)
		end

		if self.RickrollRoom and self.RickrollRoom:CheckChatMessage(player, message) then
			print("[GameManager] " .. player.Name .. " got Rickrolled!")
		end
	end)
end

function GameManager:InitializeTrack()
	local RaceTrack = require(script.Parent.RaceTrack)
	self.Track = RaceTrack.new("Circuit")

	local center = Vector3.new(0, 50, 0)
	local waypoints = self.Track:GenerateCircuitTrack(center, 200, 32)

	for _, aiRacer in pairs(self.AIRacers) do
		aiRacer:SetWaypoints(waypoints)
	end

	self.Track:SpawnPowerUpsAlongTrack()
end

function GameManager:InitializeNPCs()
	local npcData = {
		{ Id = "Mechanic", Position = Vector3.new(50, 2, 50) },
		{ Id = "Guide", Position = Vector3.new(-50, 2, 50) },
		{ Id = "Champion", Position = Vector3.new(50, 2, -50) },
		{ Id = "Rival", Position = Vector3.new(-50, 2, -50) },
	}

	local SmartNPC = require(script.Parent.SmartNPC)
	local NPCDialogue = require(script.Parent.Config).NPCDialogue

	for _, data in ipairs(npcData) do
		local npcModel = self:CreateNPCModel(data.Id, data.Position)
		local npc = SmartNPC.new(npcModel, data.Id, NPCDialogue)

		npc:AddQuest(NPCDialogue.Quests[1])
		npc:AddQuest(NPCDialogue.Quests[2])

		table.insert(self.NPCs, npc)
	end
end

function GameManager:CreateNPCModel(npcId, position)
	local model = Instance.new("Model")
	model.Name = npcId

	local torso = Instance.new("Part")
	torso.Name = "HumanoidRootPart"
	torso.Size = Vector3.new(2, 3, 1)
	torso.Position = position
	torso.Anchored = true
	torso.CanCollide = true
	torso.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(2, 2, 2)
	head.Position = position + Vector3.new(0, 2.5, 0)
	head.Shape = Enum.PartType.Ball
	head.Anchored = true
	head.Parent = model

	local face = Instance.new("Decal")
	face.Face = Enum.NormalId.Front
	face.Texture = "rbxassetid://7075502365"
	face.Parent = head

	local colors = {
		Mechanic = BrickColor.new("Bright red"),
		Guide = BrickColor.new("Bright blue"),
		Champion = BrickColor.new("Bright yellow"),
		Rival = BrickColor.new("Bright violet"),
	}

	torso.Color = colors[npcId] or BrickColor.new("Medium stone grey")
	head.Color = colors[npcId] or BrickColor.new("Medium stone grey")

	model.PrimaryPart = torso
	model.Parent = workspace

	return model
end

function GameManager:OnPlayerJoined(player)
	if #self.Players >= self.Config.GameConfig.MaxPlayers then
		return false
	end

	self.Players[player] = {
		Player = player,
		Vehicle = nil,
		VehicleController = nil,
		State = "Idle",
		Position = 1,
		Lap = 0,
		HealthPercent = 1,
		Score = 0,
		Ready = false,
	}

	Events:FindFirstChild("PlayerJoined"):FireAllClients(player)
	return true
end

function GameManager:OnPlayerLeft(player)
	if self.Players[player] then
		local playerData = self.Players[player]
		if playerData.Vehicle then
			playerData.Vehicle:Destroy()
		end
		self.Players[player] = nil
	end

	Events:FindFirstChild("PlayerLeft"):FireAllClients(player)
end

function GameManager:SpawnVehicleForPlayer(player, vehicleTypeId)
	if not self.VehicleSpawner then return nil, nil end

	local VehicleController = require(script.Parent.VehicleController)

	local vehicle, vehicleType = self.VehicleSpawner:SpawnVehicle(player, vehicleTypeId)
	local controller = VehicleController.new(vehicle)

	self.Players[player].Vehicle = vehicle
	self.Players[player].VehicleController = controller
	self.Players[player].VehicleType = vehicleType

	local character = player.Character
	if character then
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.Sit = true
			local seat = vehicle:FindFirstChild("Seat")
			if seat then
				humanoid.Sit = seat
			end
		end
	end

	return vehicle, controller
end

function GameManager:CreateVehicle(position)
	local model = Instance.new("Model")
	model.Name = "Vehicle_" .. math.random(1, 9999)

	local chassis = Instance.new("Part")
	chassis.Name = "Chassis"
	chassis.Size = Vector3.new(4, 1.5, 8)
	chassis.Position = position
	chassis.Anchored = false
	chassis.CanCollide = true
	chassis.Material = Enum.Material.Metal
	chassis.Parent = model

	local front = Instance.new("Part")
	front.Name = "Front"
	front.Size = Vector3.new(3, 1, 2)
	front.CFrame = CFrame.new(position) * CFrame.new(0, 0, -4)
	front.Anchored = false
	front.CanCollide = true
	front.Material = Enum.Material.Metal
	front.Parent = model

	local rear = Instance.new("Part")
	rear.Name = "Rear"
	rear.Size = Vector3.new(3, 1, 2)
	rear.CFrame = CFrame.new(position) * CFrame.new(0, 0, 4)
	rear.Anchored = false
	rear.CanCollide = true
	rear.Material = Enum.Material.Metal
	rear.Parent = model

	local seat = Instance.new("VehicleSeat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(2, 1, 2)
	seat.CFrame = CFrame.new(position) * CFrame.new(0, 1.5, 0)
	seat.Anchored = false
	seat.CanCollide = false
	seat.Parent = model

	local weapon1 = Instance.new("Part")
	weapon1.Name = "WeaponLeft"
	weapon1.Size = Vector3.new(0.5, 0.5, 3)
	weapon1.CFrame = CFrame.new(position) * CFrame.new(-2.5, 0, -3)
	weapon1.Anchored = false
	weapon1.CanCollide = false
	weapon1.Material = Enum.Material.Neon
	weapon1.BrickColor = BrickColor.new("Bright orange")
	weapon1.Parent = model

	local weapon2 = Instance.new("Part")
	weapon2.Name = "WeaponRight"
	weapon2.Size = Vector3.new(0.5, 0.5, 3)
	weapon2.CFrame = CFrame.new(position) * CFrame.new(2.5, 0, -3)
	weapon2.Anchored = false
	weapon2.CanCollide = false
	weapon2.Material = Enum.Material.Neon
	weapon2.BrickColor = BrickColor.new("Bright orange")
	weapon2.Parent = model

	local colors = {
		Color3.fromRGB(255, 100, 100),
		Color3.fromRGB(100, 255, 100),
		Color3.fromRGB(100, 100, 255),
		Color3.fromRGB(255, 255, 100),
		Color3.fromRGB(255, 100, 255),
		Color3.fromRGB(100, 255, 255),
	}

	chassis.Color = colors[math.random(1, #colors)]

	local weld1 = Instance.new("Weld")
	weld1.Part0 = chassis
	weld1.Part1 = front
	weld1.C0 = CFrame.new(0, 0, -4)
	weld1.Parent = chassis

	local weld2 = Instance.new("Weld")
	weld2.Part0 = chassis
	weld2.Part1 = rear
	weld2.C0 = CFrame.new(0, 0, 4)
	weld2.Parent = chassis

	local weldSeat = Instance.new("Weld")
	weldSeat.Part0 = chassis
	weldSeat.Part1 = seat
	weldSeat.C0 = CFrame.new(0, 1.5, 0)
	weldSeat.Parent = chassis

	local weldWeapon1 = Instance.new("Weld")
	weldWeapon1.Part0 = chassis
	weldWeapon1.Part1 = weapon1
	weldWeapon1.C0 = CFrame.new(-2.5, 0, -3)
	weldWeapon1.Parent = chassis

	local weldWeapon2 = Instance.new("Weld")
	weldWeapon2.Part0 = chassis
	weldWeapon2.Part1 = weapon2
	weldWeapon2.C0 = CFrame.new(2.5, 0, -3)
	weldWeapon2.Parent = chassis

	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Velocity = Vector3.new(0, 0, 0)
	bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVelocity.Parent = chassis

	local bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bodyGyro.P = 1000
	bodyGyro.D = 100
	bodyGyro.Parent = chassis

	model.PrimaryPart = chassis
	model.Parent = workspace

	return model
end

function GameManager:SpawnAIRacers()
	local AIRacingOpponent = require(script.Parent.AIRacingOpponent)
	local DifficultySettings = require(script.Parent.Config).DifficultySettings

	local difficulties = { "Easy", "Medium", "Hard" }
	local spawnPosition = self.Track:GetNextSpawnPoint()

	for i = 1, self.Config.GameConfig.AICount do
		local difficulty = difficulties[math.random(1, 2)]
		local config = DifficultySettings[difficulty]

		local vehicle = self:CreateVehicle(spawnPosition + Vector3.new(math.random(-10, 10), 2, math.random(-10, 10)))

		local aiRacer = AIRacingOpponent.new(vehicle, config)

		if self.Track.Waypoints and #self.Track.Waypoints > 0 then
			aiRacer:SetWaypoints(self.Track.Waypoints)
		end

		aiRacer.Controller = self.Players[game.Players:GetPlayers()[1]] and self.Players[game.Players:GetPlayers()[1]].VehicleController or nil

		table.insert(self.AIRacers, aiRacer)
	end
end

function GameManager:SpawnAIEnemies()
	local AICombatEnemy = require(script.Parent.AICombatEnemy)

	for i = 1, self.Config.GameConfig.EnemyCount do
		local difficulty = i == 1 and "Hard" or (i == 2 and "Medium" or "Easy")
		local spawnPos = self.Track:GetNextSpawnPoint()

		local vehicle = self:CreateVehicle(spawnPos + Vector3.new(math.random(-20, 20), 5, math.random(-20, 20)))

		local enemy = AICombatEnemy.new(vehicle, difficulty)
		enemy.Controller = self.CombatSystem:GetVehicleController(vehicle)

		table.insert(self.AIEnemies, enemy)
	end
end

function GameManager:StartCountdown()
	if self.GameState ~= GameStates.LOBBY then return end

	self.GameState = GameStates.COUNTDOWN
	self.CurrentCountdown = self.CountdownTime

	Events:FindFirstChild("RaceStart"):FireAllClients(self.CurrentCountdown)

	task.spawn(function()
		while self.CurrentCountdown > 0 do
			self.CurrentCountdown = self.CurrentCountdown - 1
			Events:FindFirstChild("RaceStart"):FireAllClients(self.CurrentCountdown)
			task.wait(1)
		end

		self:StartRace()
	end)
end

function GameManager:StartRace()
	self.GameState = GameStates.RACING
	self.RaceStartTime = tick()

	for _, playerData in pairs(self.Players) do
		playerData.State = "Racing"
		playerData.Lap = 0
		playerData.Position = 1
	end

	for _, aiRacer in pairs(self.AIRacers) do
		aiRacer.LapCount = 0
		aiRacer.RacePosition = 1
	end

	Events:FindFirstChild("RaceStart"):FireAllClients(0)
end

function GameManager:EndRace(winner)
	self.GameState = GameStates.FINISHED
	self.RaceDuration = tick() - self.RaceStartTime

	local results = self:GetRaceResults()
	Events:FindFirstChild("RaceEnd"):FireAllClients(winner, results)

	task.delay(10, function()
		self:ResetGame()
	end)
end

function GameManager:GetRaceResults()
	local results = {}

	for player, data in pairs(self.Players) do
		table.insert(results, {
			Player = player,
			Position = data.Position,
			Score = data.Score,
		})
	end

	for _, aiRacer in pairs(self.AIRacers) do
		table.insert(results, {
			Player = nil,
			Name = aiRacer.Config.Name,
			Position = aiRacer.RacePosition,
			Score = 0,
		})
	end

	table.sort(results, function(a, b)
		return a.Position < b.Position
	end)

	return results
end

function GameManager:ResetGame()
	for player, _ in pairs(self.Players) do
		if self.VehicleSpawner then
			self.VehicleSpawner:DespawnVehicle(player)
		end
		self.Players[player].Vehicle = nil
		self.Players[player].VehicleController = nil
		self.Players[player].State = "Idle"
		self.Players[player].Position = 1
		self.Players[player].Lap = 0
	end

	for _, aiRacer in pairs(self.AIRacers) do
		if aiRacer.Vehicle then
			aiRacer.Vehicle:Destroy()
		end
	end
	self.AIRacers = {}

	for _, enemy in pairs(self.AIEnemies) do
		if enemy.Vehicle then
			enemy.Vehicle:Destroy()
		end
	end
	self.AIEnemies = {}

	if self.Track then
		self.Track:ResetCheckpoints(nil)
	end

	self.GameState = GameStates.LOBBY
end

function GameManager:Update(deltaTime)
	if self.GameState == GameStates.RACING then
		self:UpdateRacing(deltaTime)
	elseif self.GameState == GameStates.COUNTDOWN then
		self:UpdateCountdown(deltaTime)
	end

	if self.CombatSystem then
		self.CombatSystem:Update(deltaTime)
	end

	if self.VehicleSpawner then
		self.VehicleSpawner:Update(deltaTime)
	end

	if self.WorldMap then

	end

	for _, npc in pairs(self.NPCs) do
		npc:Update(deltaTime)
	end
end

function GameManager:UpdateRacing(deltaTime)
	for player, playerData in pairs(self.Players) do
		if playerData.VehicleController then
			playerData.VehicleController:Update(deltaTime)

			local checkpoint = self.Track:CheckCheckpoint(playerData)
			if checkpoint then
				self:OnCheckpointReached(player, checkpoint)
			end

			playerData.HealthPercent = playerData.VehicleController:GetHealthPercent()
		end
	end

	for _, aiRacer in pairs(self.AIRacers) do
		aiRacer:Update(deltaTime)
	end

	for _, enemy in pairs(self.AIEnemies) do
		enemy:Update(deltaTime)
	end

	self:UpdateRacePositions()

	local allRacers = {}
	for player, _ in pairs(self.Players) do
		table.insert(allRacers, player)
	end
	for _, aiRacer in ipairs(self.AIRacers) do
		table.insert(allRacers, aiRacer)
	end

	for _, aiRacer in pairs(self.AIRacers) do
		if aiRacer.LapCount >= self.Config.GameConfig.RaceLaps then
			self:EndRace(nil)
			return
		end
	end

	for player, playerData in pairs(self.Players) do
		if playerData.Lap >= self.Config.GameConfig.RaceLaps then
			self:EndRace(player)
			return
		end
	end
end

function GameManager:UpdateCountdown(deltaTime)
end

function GameManager:OnCheckpointReached(player, checkpoint)
	local playerData = self.Players[player]
	if not playerData then return end

	if checkpoint.IsFinishLine then
		playerData.Lap = playerData.Lap + 1
		self.Track:ResetCheckpoints(player)

		Events:FindFirstChild("CheckpointReached"):FireClient(player, {
			Checkpoint = checkpoint.Checkpoint.Index,
			IsFinishLine = true,
			Lap = playerData.Lap,
		})
	else
		Events:FindFirstChild("CheckpointReached"):FireClient(player, {
			Checkpoint = checkpoint.Checkpoint.Index,
			IsFinishLine = false,
			Lap = playerData.Lap,
		})
	end
end

function GameManager:UpdateRacePositions()
	local racers = {}

	for player, data in pairs(self.Players) do
		if data.Vehicle and data.State == "Racing" then
			table.insert(racers, {
				Type = "Player",
				Data = data,
				Vehicle = data.Vehicle,
				Lap = data.Lap,
				Progress = data.Lap * 1000 + self:GetVehicleProgress(data.Vehicle),
			})
		end
	end

	for _, aiRacer in pairs(self.AIRacers) do
		if aiRacer.Vehicle and not aiRacer.IsDestroyed then
			table.insert(racers, {
				Type = "AIRacer",
				Data = aiRacer,
				Vehicle = aiRacer.Vehicle,
				Lap = aiRacer.LapCount,
				Progress = aiRacer.LapCount * 1000 + aiRacer.CurrentWaypointIndex,
			})
		end
	end

	table.sort(racers, function(a, b)
		return a.Progress > b.Progress
	end)

	for i, racer in ipairs(racers) do
		if racer.Type == "Player" then
			self.Players[racer.Data.Player].Position = i
		elseif racer.Type == "AIRacer" then
			racer.Data.RacePosition = i
		end
	end
end

function GameManager:GetVehicleProgress(vehicle)
	local nearestWaypoint = 1
	local minDist = math.huge

	if self.Track.Waypoints then
		for i, waypoint in ipairs(self.Track.Waypoints) do
			local dist = (vehicle.Position - waypoint.Position).Magnitude
			if dist < minDist then
				minDist = dist
				nearestWaypoint = i
			end
		end
	end

	return nearestWaypoint
end

function GameManager:GetState()
	local playerCount = 0
	for _ in pairs(self.Players) do
		playerCount = playerCount + 1
	end

	return {
		GameState = self.GameState,
		PlayerCount = playerCount,
		RaceDuration = self.RaceDuration,
		Countdown = self.CurrentCountdown,
	}
end

return GameManager
