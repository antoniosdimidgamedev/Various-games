--[[
	SecretUnlock: Handle secret vehicle unlock system
	Features:
	- Secret phrase detection in chat
	- Unlock rewards tracking
	- Secret vehicle spawning
]]

local SecretUnlock = {}
SecretUnlock.__index = SecretUnlock

local SECRET_PHRASE = "i love antoniosdimi"
local UNLOCKED_PLAYERS_KEY = "UnlockedPlayers"

function SecretUnlock.new()
	local self = setmetatable({}, SecretUnlock)
	self.UnlockedPlayers = {}
	self.UnlockEffects = {}

	return self
end

function SecretUnlock:Initialize(gameManager)
	self.GameManager = gameManager
	self:SetupChatDetection()
end

function SecretUnlock:SetupChatDetection()
	local Players = game:GetService("Players")

	Players.PlayerAdded:Connect(function(player)
		self:LoadPlayerUnlocks(player)
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		self:LoadPlayerUnlocks(player)
	end
end

function SecretUnlock:LoadPlayerUnlocks(player)
	if not self.UnlockedPlayers[player.UserId] then
		self.UnlockedPlayers[player.UserId] = false
	end
end

function SecretUnlock:CheckChatMessage(player, message)
	local lowerMessage = string.lower(message)

	if string.find(lowerMessage, SECRET_PHRASE) then
		if not self.UnlockedPlayers[player.UserId] then
			self:UnlockSecretVehicle(player)
			return true
		else
			self:AlreadyUnlockedMessage(player)
			return true
		end
	end

	return false
end

function SecretUnlock:UnlockSecretVehicle(player)
	self.UnlockedPlayers[player.UserId] = true

	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	print("[SecretUnlock] " .. player.Name .. " unlocked the SECRET VEHICLE!")

	local function broadcastToAll(message, color)
		for _, p in ipairs(Players:GetPlayers()) do
			local playerGui = p:FindFirstChild("PlayerGui")
			if playerGui then
				local notificationGui = Instance.new("ScreenGui")
				notificationGui.Name = "SecretNotification"
				notificationGui.ResetOnSpawn = false
				notificationGui.Parent = playerGui

				local background = Instance.new("Frame")
				background.Name = "Background"
				background.Size = UDim2.new(0, 500, 0, 60)
				background.Position = UDim2.new(0.5, -250, 0.2, 0)
				background.BackgroundColor3 = Color3.fromRGB(40, 30, 20)
				background.BackgroundTransparency = 0.2
				background.Parent = notificationGui

				local corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(0, 10)
				corner.Parent = background

				local glow = Instance.new("UIStroke")
				glow.Color = Color3.fromRGB(255, 215, 0)
				glow.Thickness = 3
				glow.Parent = background

				local label = Instance.new("TextLabel")
				label.Size = UDim2.new(1, 0, 1, 0)
				label.BackgroundTransparency = 1
				label.Text = message
				label.TextColor3 = color or Color3.fromRGB(255, 215, 0)
				label.TextScaled = true
				label.Font = Enum.Font.GothamBold
				label.Parent = background

				local tweenService = game:GetService("TweenService")
				local tween = tweenService:Create(background, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Size = UDim2.new(0, 500, 0, 60),
				})
				tween:Play()

				task.delay(5, function()
					local fade = tweenService:Create(background, TweenInfo.new(0.3), {
						BackgroundTransparency = 1,
					})
					fade:Play()
					fade.Completed:Connect(function()
						if notificationGui and notificationGui.Parent then
							notificationGui:Destroy()
						end
					end)
				end)
			end
		end
	end

	broadcastToAll("[SYSTEM] " .. player.Name .. " has unlocked the LEGENDARY DIMI BEAST! Press B to spawn!", Color3.fromRGB(255, 215, 0))

	local unlockMessage = Instance.new("RemoteEvent")
	unlockMessage.Name = "SecretUnlocked"
	unlockMessage.Parent = ReplicatedStorage
	unlockMessage:FireAllClients(player.Name)

	local function showUnlockEffects(player)
		if not player.Character then return end

		local character = player.Character
		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

		if humanoidRootPart then
			local part = Instance.new("Part")
			part.Name = "UnlockEffect"
			part.Shape = Enum.PartType.Ball
			part.Size = Vector3.new(5, 5, 5)
			part.Position = humanoidRootPart.Position
			part.Anchored = true
			part.CanCollide = false
			part.Material = Enum.Material.Neon
			part.Color = Color3.fromRGB(255, 215, 0)
			part.Transparency = 0.5
			part.Parent = workspace

			local light = Instance.new("PointLight")
			light.Color = Color3.fromRGB(255, 215, 0)
			light.Brightness = 5
			light.Range = 30
			light.Parent = part

			local tweenService = game:GetService("TweenService")

			local expandTween = tweenService:Create(part, TweenInfo.new(1, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
				Size = Vector3.new(50, 50, 50),
				Transparency = 1,
			})
			expandTween:Play()

			expandTween.Completed:Connect(function()
				part:Destroy()
			end)

			local explosion = Instance.new("Explosion")
			explosion.Position = humanoidRootPart.Position
			explosion.BlastRadius = 0
			explosion.BlastPressure = 0
			explosion.Parent = workspace

			for i = 1, 30 do
				local firework = Instance.new("Part")
				firework.Shape = Enum.PartType.Ball
				firework.Size = Vector3.new(1, 1, 1)
				firework.Position = humanoidRootPart.Position + Vector3.new(math.random(-5, 5), math.random(0, 10), math.random(-5, 5))
				firework.Anchored = false
				firework.Material = Enum.Material.Neon
				firework.Color = Color3.fromRGB(math.random(200, 255), math.random(150, 255), math.random(50, 255))
				firework.Parent = workspace

				local bodyVelocity = Instance.new("BodyVelocity")
				bodyVelocity.Velocity = Vector3.new(math.random(-20, 20), math.random(30, 60), math.random(-20, 20))
				bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
				bodyVelocity.Parent = firework

				task.delay(2, function()
					if firework.Parent then
						firework:Destroy()
					end
				end)
			end
		end
	end

	task.spawn(function()
		showUnlockEffects(player)
	end)

	local playerGui = player:FindFirstChild("PlayerGui")
	if playerGui then
		local unlockGui = Instance.new("ScreenGui")
		unlockGui.Name = "SecretUnlockedGui"
		unlockGui.ResetOnSpawn = false
		unlockGui.Parent = playerGui

		local background = Instance.new("Frame")
		background.Name = "Background"
		background.Size = UDim2.new(0.8, 0, 0.3, 0)
		background.Position = UDim2.new(0.1, 0, 0.35, 0)
		background.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
		background.BackgroundTransparency = 0.3
		background.Parent = unlockGui

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = background

		local glow = Instance.new("UIStroke")
		glow.Color = Color3.fromRGB(255, 215, 0)
		glow.Thickness = 3
		glow.Parent = background

		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.Size = UDim2.new(1, 0, 0.4, 0)
		title.BackgroundTransparency = 1
		title.Text = "🔓 SECRET UNLOCKED! 🔓"
		title.TextColor3 = Color3.fromRGB(255, 215, 0)
		title.TextScaled = true
		title.Font = Enum.Font.GothamBlack
		title.Parent = background

		local subtitle = Instance.new("TextLabel")
		subtitle.Name = "Subtitle"
		subtitle.Size = UDim2.new(1, 0, 0.3, 0)
		subtitle.Position = UDim2.new(0, 0, 0.4, 0)
		subtitle.BackgroundTransparency = 1
		subtitle.Text = "You now have access to the legendary DIMI BEAST!"
		subtitle.TextColor3 = Color3.fromRGB(255, 255, 255)
		subtitle.TextScaled = true
		subtitle.Font = Enum.Font.Gotham
		subtitle.Parent = background

		local hint = Instance.new("TextLabel")
		hint.Name = "Hint"
		hint.Size = UDim2.new(1, 0, 0.3, 0)
		hint.Position = UDim2.new(0, 0, 0.7, 0)
		hint.BackgroundTransparency = 1
		hint.Text = "Press B to spawn your SECRET VEHICLE!"
		hint.TextColor3 = Color3.fromRGB(100, 255, 100)
		hint.TextScaled = true
		hint.Font = Enum.Font.GothamBold
		hint.Parent = background

		local tweenService = game:GetService("TweenService")

		local introTween = tweenService:Create(background, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.new(0.8, 0, 0.3, 0),
		})
		introTween:Play()

		task.delay(5, function()
			local fadeTween = tweenService:Create(background, TweenInfo.new(0.5), {
				BackgroundTransparency = 1,
			})
			fadeTween:Play()

			fadeTween.Completed:Connect(function()
				unlockGui:Destroy()
			end)
		end)
	end

	return true
end

function SecretUnlock:AlreadyUnlockedMessage(player)
	local playerGui = player:FindFirstChild("PlayerGui")
	if playerGui then
		local messageGui = Instance.new("ScreenGui")
		messageGui.Name = "AlreadyUnlockedMessage"
		messageGui.ResetOnSpawn = false
		messageGui.Parent = playerGui

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(0, 400, 0, 50)
		label.Position = UDim2.new(0.5, -200, 0.7, 0)
		label.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
		label.BackgroundTransparency = 0.3
		label.Text = "You already unlocked the SECRET VEHICLE! Press B to spawn."
		label.TextColor3 = Color3.fromRGB(255, 215, 0)
		label.TextScaled = true
		label.Font = Enum.Font.Gotham
		label.Parent = messageGui

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = label

		task.delay(3, function()
			messageGui:Destroy()
		end)
	end
end

function SecretUnlock:IsPlayerUnlocked(player)
	return self.UnlockedPlayers[player.UserId] == true
end

function SecretUnlock:SpawnSecretVehicle(player)
	if not self:IsPlayerUnlocked(player) then
		return false
	end

	if self.GameManager and self.GameManager.VehicleSpawner then
		self.GameManager.VehicleSpawner:DespawnVehicle(player)

		local vehicle, vehicleType = self.GameManager.VehicleSpawner:SpawnVehicle(player, "Secret")

		if vehicle and player.Character then
			local character = player.Character
			local humanoid = character:FindFirstChild("Humanoid")
			if humanoid then
				local seat = vehicle:FindFirstChild("Seat")
				if seat then
					humanoid.Sit = true
					humanoid.Sit = seat
				end
			end

			self:ShowSpawnNotification(player)
		end

		return true
	end

	return false
end

function SecretUnlock:ShowSpawnNotification(player)
	local playerGui = player:FindFirstChild("PlayerGui")
	if playerGui then
		local notification = Instance.new("ScreenGui")
		notification.Name = "SecretSpawnNotification"
		notification.ResetOnSpawn = false
		notification.Parent = playerGui

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(0, 400, 0, 60)
		label.Position = UDim2.new(0.5, -200, 0.3, 0)
		label.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
		label.BackgroundTransparency = 0.3
		label.Text = "DIMI BEAST SPAWNED!"
		label.TextColor3 = Color3.fromRGB(255, 215, 0)
		label.TextScaled = true
		label.Font = Enum.Font.GothamBlack
		label.Parent = notification

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = label

		local glow = Instance.new("UIStroke")
		glow.Color = Color3.fromRGB(255, 215, 0)
		glow.Thickness = 2
		glow.Parent = label

		task.delay(3, function()
			notification:Destroy()
		end)
	end
end

return SecretUnlock
