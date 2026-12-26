--[[
	Turbo Wreckage - Main Server Script
	Initialize and manage the game

	Place this script in ServerScriptService
]]

local GameManager = require(script.Parent.GameManager)

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local gameManager = GameManager.new()
gameManager:Initialize()

local function onPlayerAdded(player)
	print("[Turbo Wreckage] Player joined: " .. player.Name)

	local joined = gameManager:OnPlayerJoined(player)
	if joined then
		print("[Turbo Wreckage] Vehicle spawner ready for: " .. player.Name)
	end

	if #gameManager.Players >= 1 and gameManager.GameState == "Lobby" then
		gameManager:SpawnAIRacers()
		gameManager:SpawnAIEnemies()
		gameManager:StartCountdown()
	end
end

local function onPlayerRemoving(player)
	print("[Turbo Wreckage] Player left: " .. player.Name)
	if gameManager.VehicleSpawner then
		gameManager.VehicleSpawner:DespawnVehicle(player)
	end
	gameManager:OnPlayerLeft(player)
end

local function setupNetworking()
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Teams = game:GetService("Teams")

	local Teams = Teams or Instance.new("Teams")
	local function broadcastToAll(message)
		for _, player in ipairs(Players:GetPlayers()) do
			local playerGui = player:FindFirstChild("PlayerGui")
			if playerGui then
				local notificationGui = Instance.new("ScreenGui")
				notificationGui.Name = "SystemNotification"
				notificationGui.ResetOnSpawn = false
				notificationGui.Parent = playerGui

				local label = Instance.new("TextLabel")
				label.Size = UDim2.new(0, 500, 0, 50)
				label.Position = UDim2.new(0.5, -250, 0.1, 0)
				label.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
				label.BackgroundTransparency = 0.3
				label.Text = message
				label.TextColor3 = Color3.fromRGB(255, 215, 0)
				label.TextScaled = true
				label.Font = Enum.Font.GothamBold
				label.Parent = notificationGui

				local corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(0, 8)
				corner.Parent = label

				local glow = Instance.new("UIStroke")
				glow.Color = Color3.fromRGB(255, 215, 0)
				glow.Thickness = 2
				glow.Parent = label

				task.delay(5, function()
					if notificationGui and notificationGui.Parent then
						notificationGui:Destroy()
					end
				end)
			end
		end
	end

	print("[SYSTEM] " .. "Turbo Wreckage server initialized!")
	broadcastToAll("[SYSTEM] Turbo Wreckage server started! Good luck racers!")

	local Events = ReplicatedStorage:WaitForChild("GameEvents")

	local spawnVehicleEvent = Events:WaitForChild("SpawnVehicle")
	spawnVehicleEvent.OnServerEvent:Connect(function(player, vehicleTypeId)
		if gameManager.Players[player] then
			gameManager:SpawnVehicleForPlayer(player, vehicleTypeId)
			print("[Turbo Wreckage] Vehicle spawned for: " .. player.Name .. " (Type: " .. (vehicleTypeId or "Standard") .. ")")
		end
	end)

	local despawnVehicleEvent = Events:WaitForChild("DespawnVehicle")
	despawnVehicleEvent.OnServerEvent:Connect(function(player)
		if gameManager.VehicleSpawner then
			gameManager.VehicleSpawner:DespawnVehicle(player)
		end
	end)

	local spawnSecretVehicleEvent = Events:WaitForChild("SpawnSecretVehicle")
	spawnSecretVehicleEvent.OnServerEvent:Connect(function(player)
		if gameManager.SecretUnlock and gameManager.SecretUnlock:IsPlayerUnlocked(player) then
			gameManager.SecretUnlock:SpawnSecretVehicle(player)
			print("[Turbo Wreckage] SECRET VEHICLE spawned for: " .. player.Name)
	 else
			print("[Turbo Wreckage] " .. player.Name .. " tried to spawn secret vehicle but hasn't unlocked it!")
		end
	end)

	local inputEvent = Events:WaitForChild("PlayerInput")
	inputEvent.OnServerEvent:Connect(function(player, throttle, steer)
	end)

	local boostEvent = Events:WaitForChild("PlayerBoost")
	boostEvent.OnServerEvent:Connect(function(player)
		local playerData = gameManager.Players[player]
		if playerData and playerData.VehicleController then
			playerData.VehicleController:ApplyBoost()
		end
	end)

	local fireEvent = Events:WaitForChild("PlayerFire")
	fireEvent.OnServerEvent:Connect(function(player, targetPosition)
		local playerData = gameManager.Players[player]
		if playerData and playerData.VehicleController then
			playerData.VehicleController:FireWeapon(targetPosition or Vector3.new(0, 0, 0))
			print("[Turbo Wreckage] Player " .. player.Name .. " fired at " .. tostring(targetPosition))
		end
	end)

	local ramEvent = Events:WaitForChild("PlayerRam")
	ramEvent.OnServerEvent:Connect(function(player)
		local playerData = gameManager.Players[player]
		if playerData and playerData.VehicleController then
			playerData.VehicleController:ActivateRam()
			print("[Turbo Wreckage] Player " .. player.Name .. " activated RAM!")
		end
	end)

	local mineEvent = Events:WaitForChild("PlayerMine")
	mineEvent.OnServerEvent:Connect(function(player)
		local playerData = gameManager.Players[player]
		if playerData and playerData.VehicleController then
			playerData.VehicleController:DropMine()
			print("[Turbo Wreckage] Player " .. player.Name .. " dropped a mine!")
		end
	end)

	local hornEvent = Events:WaitForChild("PlayerHorn")
	hornEvent.OnServerEvent:Connect(function(player)
		print("[Turbo Wreckage] Player " .. player.Name .. " honked!")
	end)

	local grenadeEvent = Events:WaitForChild("PlayerGrenade")
	grenadeEvent.OnServerEvent:Connect(function(player)
		local playerData = gameManager.Players[player]
		if playerData and playerData.VehicleController then
			if gameManager.CombatSystem then
				local chassis = playerData.Vehicle:FindFirstChild("Chassis")
				if chassis then
					gameManager.CombatSystem:PlaceMine(playerData.Vehicle, chassis.Position + chassis.CFrame.LookVector * 10)
				end
			end
			print("[Turbo Wreckage] Player " .. player.Name .. " dropped a grenade!")
		end
	end)

	local repairEvent = Events:WaitForChild("PlayerRepair")
	repairEvent.OnServerEvent:Connect(function(player)
		local playerData = gameManager.Players[player]
		if playerData and playerData.VehicleController then
			playerData.VehicleController:Repair(50)
			print("[Turbo Wreckage] Player " .. player.Name .. " repaired vehicle!")
		end
	end)

	local shieldEvent = Events:WaitForChild("PlayerShield")
	shieldEvent.OnServerEvent:Connect(function(player)
		print("[Turbo Wreckage] Player " .. player.Name .. " activated shield!")
	end)

	local empEvent = Events:WaitForChild("PlayerEMP")
	empEvent.OnServerEvent:Connect(function(player)
		print("[Turbo Wreckage] Player " .. player.Name .. " activated EMP!")
	end)

	local switchWeaponEvent = Events:WaitForChild("PlayerSwitchWeapon")
	switchWeaponEvent.OnServerEvent:Connect(function(player, weaponType)
		local playerData = gameManager.Players[player]
		if playerData and playerData.VehicleController then
			playerData.VehicleController:EquipWeapon(weaponType)
			print("[Turbo Wreckage] Player " .. player.Name .. " switched to " .. weaponType)
		end
	end)

	local nukeEvent = Events:WaitForChild("PlayerNuke")
	nukeEvent.OnServerEvent:Connect(function(player, targetPosition)
		local playerData = gameManager.Players[player]
		if playerData and playerData.Vehicle then
			local vehicleData = playerData.Vehicle:FindFirstChild("VehicleData")
			if vehicleData then
				local typeId = vehicleData:FindFirstChild("TypeId")
				if typeId and typeId.Value == "Secret" then
					if targetPosition then
						gameManager:LaunchNuke(player, targetPosition)
						print("[Turbo Wreckage] NUKE LAUNCHED by " .. player.Name .. " at " .. tostring(targetPosition))
				 end
			 end
			end
		end
	end)
end

function gameManager:LaunchNuke(player, targetPosition)
	local explosion = Instance.new("Explosion")
	explosion.Position = targetPosition
	explosion.BlastRadius = 100
	explosion.BlastPressure = 1000000
	explosion.DestroyJointRadiusPercent = 100
	explosion.Parent = workspace

	local screenShake = Instance.new("RemoteEvent")
	screenShake.Name = "ScreenShake"
	screenShake.Parent = ReplicatedStorage:WaitForChild("GameEvents")

	for _, p in ipairs(gameManager.Players) do
		local playerObj = p.Player or p
		if playerObj and playerObj:IsA("Player") then
			screenShake:FireClient(playerObj, true)
		end
	end

	task.delay(0.5, function()
		screenShake:Destroy()
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(function()
		onPlayerAdded(player)
	end)
end

setupNetworking()

local updateConnection = nil
updateConnection = RunService.Heartbeat:Connect(function(deltaTime)
	local success, err = pcall(function()
		gameManager:Update(deltaTime)
	end)

	if not success then
		warn("[Turbo Wreckage] Update error: " .. tostring(err))
	end
end)

print("[Turbo Wreckage] Server initialized successfully!")
print("[Turbo Wreckage] Game: " .. gameManager.Config.GameConfig.GameName)
print("[Turbo Wreckage] Max Players: " .. gameManager.Config.GameConfig.MaxPlayers)
print("[Turbo Wreckage] AI Racers: " .. gameManager.Config.GameConfig.AICount)
print("[Turbo Wreckage] AI Enemies: " .. gameManager.Config.GameConfig.EnemyCount)
