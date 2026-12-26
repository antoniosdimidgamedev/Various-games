--[[
	Leaderboard: Player stats and ranking system
	Features:
	- Track kills, deaths, wins, races
	- K/D ratio calculation
	- Point system
	- Real-time updates
	- Top players display
	- 3D trophy model
	- Roblox default leaderboard integration
]]

local KillCelebrations = {
	"Get destroyed!",
	"You shall not pass!",
	"Send him to the shadow realm!",
	"GG!",
	"That's how it's done!",
	"Absolute devastation!",
	"Boom! Headshot!",
	"Clean elimination!",
	"Target eliminated!",
	"Smooth!",
	"Flawless victory!",
	"You can't kill what's already dead!",
	"That guy didn't stand a chance!",
	"Professional destruction!",
	"You are unstoppable!",
	"That's what I'm talking about!",
	"Legendary performance!",
	"Godlike!",
	"Unstoppable force!",
	"Too good!",
	"They never saw you coming!",
	"Precision strike!",
	"That's lethal!",
	"You've earned this kill!",
	"Eliminated!",
}

local DeathMemes = {
	"Oops!",
	"rip bozo",
	"GG EZ",
	"That was embarrassing",
	"Get good kid",
	"Skill issue",
	"Imagine dying",
	"L + Ratio + You fell off",
	"Not so fast there!",
	"Boom roasted",
	"Owned!",
	"Skill diff",
	"Imagine being you right now",
	"Copium levels: MAX",
	"You got absolutely destroyed!",
	"Ratio + No thoughts + Brain empty",
	"Touch grass challenge: FAILED",
	"Brought a knife to a gunfight",
	"That hurt didn't it?",
	"Back to the spawn menu!",
	"Better luck next time!",
	"What a throw!",
	"This is why we can't have nice things",
	"Error 404: Skill Not Found",
	"You've been flagged!",
	"Sending thoughts and prayers",
	"Rest in pepperoni",
	"Point to the left!",
	"You just got served!",
	"Wasted!",
	"Imagine not dodging",
	"That's gonna leave a mark",
	"Stay in school folks",
	"Big L right there",
	"No survivor!",
	"Cringe moment fr fr",
	"You've activated my trap card",
	"Trap card activated!",
	"Calculated!",
	"So close yet so far",
	"Try harder next time",
	"Pathetic!",
	"Wow! Just wow!",
	"That was mid",
	"Go touch grass",
	"You are not built for this",
	"Mediocrity at its finest",
	"The floor is lava but you fell in anyway",
	"Built different but broke anyway",
	"Real",
	"Skill issue detected",
	"Cope seethe mald repeat",
}

local Leaderboard = {}
Leaderboard.__index = Leaderboard

function Leaderboard.new(gameManager)
	local self = setmetatable({}, Leaderboard)
	self.GameManager = gameManager
	self.PlayerStats = {}
	self.LeaderboardGui = nil
	self.MaxDisplay = 10
	self.HighestKills = 0
	self.HighestKillsPlayer = nil
	self.TrophyModel = nil

	return self
end

function Leaderboard:Initialize()
	self:SetupRobloxLeaderboard()
	self:CreateLeaderboardGUI()
	self:Create3DTrophy()
end

function Leaderboard:SetupRobloxLeaderboard()
	local Players = game:GetService("Players")
	local LocalPlayer = Players.LocalPlayer

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = LocalPlayer

	local kills = Instance.new("IntValue")
	kills.Name = "Kills"
	kills.Value = 0
	kills.Parent = leaderstats

	local deaths = Instance.new("IntValue")
	deaths.Name = "Deaths"
	deaths.Value = 0
	deaths.Parent = leaderstats

	local wins = Instance.new("IntValue")
	wins.Name = "Wins"
	wins.Value = 0
	wins.Parent = leaderstats

	local score = Instance.new("IntValue")
	score.Name = "Score"
	score.Value = 0
	score.Parent = leaderstats

	local rank = Instance.new("StringValue")
	rank.Name = "Rank"
	rank.Value = "#--"
	rank.Parent = leaderstats

	local kdRatio = Instance.new("StringValue")
	kdRatio.Name = "K/D"
	kdRatio.Value = "0.00"
	kdRatio.Parent = leaderstats
end

function Leaderboard:UpdateRobloxLeaderboard(player, stats)
	if not player:IsA("Player") then return end

	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then return end

	local kills = leaderstats:FindFirstChild("Kills")
	local deaths = leaderstats:FindFirstChild("Deaths")
	local wins = leaderstats:FindFirstChild("Wins")
	local score = leaderstats:FindFirstChild("Score")
	local rank = leaderstats:FindFirstChild("Rank")
	local kdRatio = leaderstats:FindFirstChild("K/D")

	if kills then kills.Value = stats.Kills end
	if deaths then deaths.Value = stats.Deaths end
	if wins then wins.Value = stats.Wins end
	if score then score.Value = stats.Score end

	if rank then
		local sorted = self:GetSortedLeaderboard()
		for i, s in ipairs(sorted) do
			if s.Player == player then
				rank.Value = "#" .. i
				break
			end
		end
	end

	if kdRatio then
		local ratio = stats.Deaths > 0 and stats.Kills / stats.Deaths or stats.Kills
		kdRatio.Value = string.format("%.2f", ratio)
	end
end

function Leaderboard:CreateLeaderboardGUI()
	local Players = game:GetService("Players")

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "LeaderboardGui"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local container = Instance.new("Frame")
	container.Name = "Container"
	container.Size = UDim2.new(0, 250, 0, 350)
	container.Position = UDim2.new(0.5, -125, 0.5, -175)
	container.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	container.BackgroundTransparency = 0.2
	container.Visible = true
	container.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = container

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(100, 100, 150)
	stroke.Thickness = 2
	stroke.Parent = container

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, 0, 0, 40)
	title.BackgroundTransparency = 1
	title.Text = "🏆 LEADERBOARD 🏆"
	title.TextColor3 = Color3.fromRGB(255, 215, 0)
	title.TextScaled = true
	title.Font = Enum.Font.GothamBlack
	title.Parent = container

	local headers = Instance.new("Frame")
	headers.Name = "Headers"
	headers.Size = UDim2.new(1, -20, 0, 25)
	headers.Position = UDim2.new(0, 10, 0, 40)
	headers.BackgroundTransparency = 1
	headers.Parent = container

	local rankLabel = Instance.new("TextLabel")
	rankLabel.Name = "RankLabel"
	rankLabel.Size = UDim2.new(0, 30, 1, 0)
	rankLabel.BackgroundTransparency = 1
	rankLabel.Text = "#"
	rankLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
	rankLabel.TextSize = 11
	rankLabel.Font = Enum.Font.GothamBold
	rankLabel.Parent = headers

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "NameLabel"
	nameLabel.Size = UDim2.new(0, 80, 1, 0)
	nameLabel.Position = UDim2.new(0, 30, 0, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = "Player"
	nameLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
	nameLabel.TextSize = 11
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Parent = headers

	local killsLabel = Instance.new("TextLabel")
	killsLabel.Name = "KillsLabel"
	killsLabel.Size = UDim2.new(0, 40, 1, 0)
	killsLabel.Position = UDim2.new(0, 110, 0, 0)
	killsLabel.BackgroundTransparency = 1
	killsLabel.Text = "K"
	killsLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
	killsLabel.TextSize = 11
	killsLabel.Font = Enum.Font.GothamBold
	killsLabel.Parent = headers

	local deathsLabel = Instance.new("TextLabel")
	deathsLabel.Name = "DeathsLabel"
	deathsLabel.Size = UDim2.new(0, 40, 1, 0)
	deathsLabel.Position = UDim2.new(0, 150, 0, 0)
	deathsLabel.BackgroundTransparency = 1
	deathsLabel.Text = "D"
	deathsLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
	deathsLabel.TextSize = 11
	deathsLabel.Font = Enum.Font.GothamBold
	deathsLabel.Parent = headers

	local scoreLabel = Instance.new("TextLabel")
	scoreLabel.Name = "ScoreLabel"
	scoreLabel.Size = UDim2.new(0, 50, 1, 0)
	scoreLabel.Position = UDim2.new(0, 190, 0, 0)
	scoreLabel.BackgroundTransparency = 1
	scoreLabel.Text = "Score"
	scoreLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
	scoreLabel.TextSize = 11
	scoreLabel.Font = Enum.Font.GothamBold
	scoreLabel.Parent = headers

	local scrollFrame = Instance.new("ScrollingFrame")
	scrollFrame.Name = "ScrollFrame"
	scrollFrame.Size = UDim2.new(1, -20, 1, -70)
	scrollFrame.Position = UDim2.new(0, 10, 0, 65)
	scrollFrame.BackgroundTransparency = 1
	scrollFrame.ScrollBarThickness = 5
	scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 150)
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 300)
	scrollFrame.Parent = container

	local listLayout = Instance.new("UIListLayout")
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Vadding = UDim.new(0, 2)
	listLayout.Parent = scrollFrame

	local closeButton = Instance.new("TextButton")
	closeButton.Name = "CloseButton"
	closeButton.Size = UDim2.new(0, 30, 0, 30)
	closeButton.Position = UDim2.new(1, -35, 0, 5)
	closeButton.BackgroundColor3 = Color3.fromRGB(80, 40, 40)
	closeButton.Text = "X"
	closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeButton.TextSize = 14
	closeButton.Font = Enum.Font.GothamBold
	closeButton.Parent = container

	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 5)
	closeCorner.Parent = closeButton

	closeButton.MouseButton1Click:Connect(function()
		container.Visible = false
	end)

	local openButton = Instance.new("TextButton")
	openButton.Name = "OpenButton"
	openButton.Size = UDim2.new(0, 50, 0, 30)
	openButton.Position = UDim2.new(1, -60, 0, 200)
	openButton.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
	openButton.Text = "LB"
	openButton.TextColor3 = Color3.fromRGB(255, 215, 0)
	openButton.TextSize = 14
	openButton.Font = Enum.Font.GothamBold
	openButton.Parent = screenGui

	local openCorner = Instance.new("UICorner")
	openCorner.CornerRadius = UDim.new(0, 5)
	openCorner.Parent = openButton

	openButton.MouseButton1Click:Connect(function()
		container.Visible = not container.Visible
	end)

	self.Gui = {
		ScreenGui = screenGui,
		Container = container,
		ScrollFrame = scrollFrame,
		OpenButton = openButton,
	}

	self:UpdateDisplay()
end

function Leaderboard:RegisterPlayer(player)
	if not self.PlayerStats[player.UserId] then
		self.PlayerStats[player.UserId] = {
			Player = player,
			Name = player.Name,
			Kills = 0,
			Deaths = 0,
			Wins = 0,
			Races = 0,
			Score = 0,
			SecretUnlocked = false,
		}
	end
	return self.PlayerStats[player.UserId]
end

function Leaderboard:AddKill(player)
	local stats = self:RegisterPlayer(player)
	stats.Kills = stats.Kills + 1
	stats.Score = stats.Score + 100
	self:UpdateDisplay()
	self:UpdateRobloxLeaderboard(player, stats)
	self:BroadcastUpdate(player.Name .. " got a KILL! +100 points")
	self:ShowKillCelebration(player)

	local previousLeader = self.HighestKillsPlayer

	if stats.Kills > self.HighestKills then
		self.HighestKills = stats.Kills
		self.HighestKillsPlayer = player

		if previousLeader and previousLeader ~= player then
			self:BroadcastHighestKills(player, stats.Kills)
		elseif not previousLeader then
			self:BroadcastHighestKills(player, stats.Kills)
		end
	end
end

function Leaderboard:ShowKillCelebration(player)
	local playerGui = player:FindFirstChild("PlayerGui")
	if not playerGui then return end

	local meme = KillCelebrations[math.random(1, #KillCelebrations)]

	local notificationGui = Instance.new("ScreenGui")
	notificationGui.Name = "KillCelebrationNotification"
	notificationGui.ResetOnSpawn = false
	notificationGui.Parent = playerGui

	local background = Instance.new("Frame")
	background.Name = "Background"
	background.Size = UDim2.new(0, 350, 0, 70)
	background.Position = UDim2.new(0.5, -175, 0.35, 0)
	background.BackgroundColor3 = Color3.fromRGB(30, 50, 30)
	background.BackgroundTransparency = 0.2
	background.Parent = notificationGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = background

	local glow = Instance.new("UIStroke")
	glow.Color = Color3.fromRGB(100, 255, 100)
	glow.Thickness = 3
	glow.Parent = background

	local skullLabel = Instance.new("TextLabel")
	skullLabel.Size = UDim2.new(0.2, 0, 0.4, 0)
	skullLabel.Position = UDim2.new(0, 10, 0.1, 0)
	skullLabel.BackgroundTransparency = 1
	skullLabel.Text = "💀"
	skullLabel.TextScaled = true
	skullLabel.Font = Enum.Font.GothamBold
	skullLabel.Parent = background

	local killLabel = Instance.new("TextLabel")
	killLabel.Size = UDim2.new(0.7, -20, 0.4, 0)
	killLabel.Position = UDim2.new(0.2, 0, 0.1, 0)
	killLabel.BackgroundTransparency = 1
	killLabel.Text = "KILL CONFIRMED!"
	killLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
	killLabel.TextScaled = true
	killLabel.Font = Enum.Font.GothamBold
	killLabel.Parent = background

	local memeLabel = Instance.new("TextLabel")
	memeLabel.Size = UDim2.new(1, -20, 0.4, 0)
	memeLabel.Position = UDim2.new(0, 10, 0.55, 0)
	memeLabel.BackgroundTransparency = 1
	memeLabel.Text = meme
	memeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	memeLabel.TextScaled = true
	memeLabel.Font = Enum.Font.Gotham
	memeLabel.Parent = background

	local tweenService = game:GetService("TweenService")
	local tween = tweenService:Create(background, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 350, 0, 70),
	})
	tween:Play()

	task.delay(3, function()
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

function Leaderboard:BroadcastHighestKills(player, killCount)
	local Players = game:GetService("Players")

	for _, p in ipairs(Players:GetPlayers()) do
		local playerGui = p:FindFirstChild("PlayerGui")
		if playerGui then
			local notificationGui = Instance.new("ScreenGui")
			notificationGui.Name = "HighestKillsNotification"
			notificationGui.ResetOnSpawn = false
			notificationGui.Parent = playerGui

			local background = Instance.new("Frame")
			background.Name = "Background"
			background.Size = UDim2.new(0, 450, 0, 100)
			background.Position = UDim2.new(0.5, -225, 0.3, 0)
			background.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
			background.BackgroundTransparency = 0.2
			background.Parent = notificationGui

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 12)
			corner.Parent = background

			local glow = Instance.new("UIStroke")
			glow.Color = Color3.fromRGB(255, 215, 0)
			glow.Thickness = 4
			glow.Parent = background

			local trophyLabel = Instance.new("TextLabel")
			trophyLabel.Size = UDim2.new(1, 0, 0.4, 0)
			trophyLabel.Position = UDim2.new(0, 0, 0, 5)
			trophyLabel.BackgroundTransparency = 1
			trophyLabel.Text = "🏆 NEW KILL LEADER! 🏆"
			trophyLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
			trophyLabel.TextScaled = true
			trophyLabel.Font = Enum.Font.GothamBlack
			trophyLabel.Parent = background

			local nameLabel = Instance.new("TextLabel")
			nameLabel.Size = UDim2.new(1, 0, 0.3, 0)
			nameLabel.Position = UDim2.new(0, 0, 0.4, 0)
			nameLabel.BackgroundTransparency = 1
			nameLabel.Text = player.Name
			nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			nameLabel.TextScaled = true
			nameLabel.Font = Enum.Font.GothamBold
			nameLabel.Parent = background

			local killsLabel = Instance.new("TextLabel")
			killsLabel.Size = UDim2.new(1, 0, 0.3, 0)
			killsLabel.Position = UDim2.new(0, 0, 0.7, 0)
			killsLabel.BackgroundTransparency = 1
			killsLabel.Text = "with " .. killCount .. " KILLS!"
			killsLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
			killsLabel.TextScaled = true
			killsLabel.Font = Enum.Font.GothamBold
			killsLabel.Parent = background

			local tweenService = game:GetService("TweenService")
			local tween = tweenService:Create(background, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, 450, 0, 100),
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

	print("[Leaderboard] " .. player.Name .. " is now the KILL LEADER with " .. killCount .. " kills!")

	self:Update3DTrophy(player, killCount)
end

function Leaderboard:AddDeath(player)
	local stats = self:RegisterPlayer(player)
	stats.Deaths = stats.Deaths + 1
	stats.Score = stats.Score - 25
	self:UpdateDisplay()
	self:UpdateRobloxLeaderboard(player, stats)
	self:ShowDeathMeme(player)
end

function Leaderboard:ShowDeathMeme(player)
	local Players = game:GetService("Players")

	local meme = DeathMemes[math.random(1, #DeathMemes)]

	for _, p in ipairs(Players:GetPlayers()) do
		local playerGui = p:FindFirstChild("PlayerGui")
		if playerGui then
			local notificationGui = Instance.new("ScreenGui")
			notificationGui.Name = "DeathMemeNotification"
			notificationGui.ResetOnSpawn = false
			notificationGui.Parent = playerGui

			local background = Instance.new("Frame")
			background.Name = "Background"
			background.Size = UDim2.new(0, 400, 0, 80)
			background.Position = UDim2.new(0.5, -200, 0.45, 0)
			background.BackgroundColor3 = Color3.fromRGB(50, 30, 30)
			background.BackgroundTransparency = 0.2
			background.Parent = notificationGui

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 10)
			corner.Parent = background

			local glow = Instance.new("UIStroke")
			glow.Color = Color3.fromRGB(255, 100, 100)
			glow.Thickness = 3
			glow.Parent = background

			local skullLabel = Instance.new("TextLabel")
			skullLabel.Size = UDim2.new(0.3, 0, 0.35, 0)
			skullLabel.Position = UDim2.new(0, 10, 0.1, 0)
			skullLabel.BackgroundTransparency = 1
			skullLabel.Text = "💀"
			skullLabel.TextScaled = true
			skullLabel.Font = Enum.Font.GothamBold
			skullLabel.Parent = background

			local nameLabel = Instance.new("TextLabel")
			nameLabel.Size = UDim2.new(0.6, -20, 0.35, 0)
			nameLabel.Position = UDim2.new(0.3, 0, 0.1, 0)
			nameLabel.BackgroundTransparency = 1
			nameLabel.Text = player.Name .. " died!"
			nameLabel.TextColor3 = Color3.fromRGB(255, 150, 150)
			nameLabel.TextScaled = true
			nameLabel.Font = Enum.Font.GothamBold
			nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
			nameLabel.Parent = background

			local memeLabel = Instance.new("TextLabel")
			memeLabel.Size = UDim2.new(1, -20, 0.45, 0)
			memeLabel.Position = UDim2.new(0, 10, 0.5, 0)
			memeLabel.BackgroundTransparency = 1
			memeLabel.Text = meme
			memeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			memeLabel.TextScaled = true
			memeLabel.Font = Enum.Font.Gotham
			memeLabel.Parent = background

			local tweenService = game:GetService("TweenService")
			local tween = tweenService:Create(background, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, 400, 0, 80),
			})
			tween:Play()

			task.delay(3, function()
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

	print("[Leaderboard] " .. player.Name .. " died: " .. meme)
end

function Leaderboard:AddWin(player)
	local stats = self:RegisterPlayer(player)
	stats.Wins = stats.Wins + 1
	stats.Score = stats.Score + 500
	self:UpdateDisplay()
	self:BroadcastUpdate(player.Name .. " WON THE RACE! +500 points")
end

function Leaderboard:AddRace(player)
	local stats = self:RegisterPlayer(player)
	stats.Races = stats.Races + 1
	stats.Score = stats.Score + 10
	self:UpdateDisplay()
end

function Leaderboard:GetKDRatio(player)
	local stats = self.PlayerStats[player.UserId]
	if not stats then return 0 end
	if stats.Deaths == 0 then return stats.Kills end
	return math.floor((stats.Kills / stats.Deaths) * 100) / 100
end

function Leaderboard:GetSortedLeaderboard()
	local sorted = {}

	for userId, stats in pairs(self.PlayerStats) do
		table.insert(sorted, stats)
	end

	table.sort(sorted, function(a, b)
		if a.Score ~= b.Score then
			return a.Score > b.Score
		elseif a.Kills ~= b.Kills then
			return a.Kills > b.Kills
		else
			return a.Deaths < b.Deaths
		end
	end)

	return sorted
end

function Leaderboard:UpdateDisplay()
	if not self.Gui or not self.Gui.ScrollFrame then return end

	for _, child in ipairs(self.Gui.ScrollFrame:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	local sorted = self:GetSortedLeaderboard()

	for rank, stats in ipairs(sorted) do
		if rank > self.MaxDisplay then break end

		local row = Instance.new("Frame")
		row.Name = "Player_" .. rank
		row.Size = UDim2.new(1, 0, 0, 28)
		row.BackgroundColor3 = self:GetRowColor(rank)
		row.BackgroundTransparency = 0.3
		row.LayoutOrder = rank
		row.Parent = self.Gui.ScrollFrame

		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 4)
		rowCorner.Parent = row

		local rankLabel = Instance.new("TextLabel")
		rankLabel.Size = UDim2.new(0, 30, 1, 0)
		rankLabel.BackgroundTransparency = 1
		rankLabel.Text = "#" .. rank
		rankLabel.TextColor3 = self:GetRankColor(rank)
		rankLabel.TextSize = 12
		rankLabel.Font = Enum.Font.GothamBold
		rankLabel.Parent = row

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(0, 80, 1, 0)
		nameLabel.Position = UDim2.new(0, 30, 0, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = stats.Name
		nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLabel.TextSize = 11
		nameLabel.Font = Enum.Font.Gotham
		nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
		nameLabel.Parent = row

		local killsLabel = Instance.new("TextLabel")
		killsLabel.Size = UDim2.new(0, 40, 1, 0)
		killsLabel.Position = UDim2.new(0, 110, 0, 0)
		killsLabel.BackgroundTransparency = 1
		killsLabel.Text = tostring(stats.Kills)
		killsLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
		killsLabel.TextSize = 12
		killsLabel.Font = Enum.Font.GothamBold
		killsLabel.Parent = row

		local deathsLabel = Instance.new("TextLabel")
		deathsLabel.Size = UDim2.new(0, 40, 1, 0)
		deathsLabel.Position = UDim2.new(0, 150, 0, 0)
		deathsLabel.BackgroundTransparency = 1
		deathsLabel.Text = tostring(stats.Deaths)
		deathsLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
		deathsLabel.TextSize = 12
		deathsLabel.Font = Enum.Font.GothamBold
		deathsLabel.Parent = row

		local scoreLabel = Instance.new("TextLabel")
		scoreLabel.Size = UDim2.new(0, 50, 1, 0)
		scoreLabel.Position = UDim2.new(0, 190, 0, 0)
		scoreLabel.BackgroundTransparency = 1
		scoreLabel.Text = self:FormatScore(stats.Score)
		scoreLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
		scoreLabel.TextSize = 12
		scoreLabel.Font = Enum.Font.GothamBold
		scoreLabel.Parent = row
	end
end

function Leaderboard:GetRowColor(rank)
	if rank == 1 then
		return Color3.fromRGB(255, 200, 50)
	elseif rank == 2 then
		return Color3.fromRGB(200, 200, 220)
	elseif rank == 3 then
		return Color3.fromRGB(200, 150, 100)
	else
		return Color3.fromRGB(50, 50, 70)
	end
end

function Leaderboard:GetRankColor(rank)
	if rank == 1 then
		return Color3.fromRGB(255, 215, 0)
	elseif rank == 2 then
		return Color3.fromRGB(200, 200, 220)
	elseif rank == 3 then
		return Color3.fromRGB(200, 150, 100)
	else
		return Color3.fromRGB(150, 150, 150)
	end
end

function Leaderboard:FormatScore(score)
	if score >= 10000 then
		return string.format("%.1fK", score / 1000)
	elseif score >= 1000 then
		return string.format("%.1fK", score / 1000)
	else
		return tostring(score)
	end
end

function Leaderboard:BroadcastUpdate(message)
	local Players = game:GetService("Players")

	for _, player in ipairs(Players:GetPlayers()) do
		local playerGui = player:FindFirstChild("PlayerGui")
		if playerGui then
			local notificationGui = Instance.new("ScreenGui")
			notificationGui.Name = "LeaderboardNotification"
			notificationGui.ResetOnSpawn = false
			notificationGui.Parent = playerGui

			local label = Instance.new("TextLabel")
			label.Size = UDim2.new(0, 400, 0, 40)
			label.Position = UDim2.new(0.5, -200, 0.85, 0)
			label.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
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
			glow.Color = Color3.fromRGB(100, 100, 150)
			glow.Thickness = 1
			glow.Parent = label

			task.delay(3, function()
				if notificationGui and notificationGui.Parent then
					notificationGui:Destroy()
				end
			end)
		end
	end
end

function Leaderboard:ShowKillNotification(killerName, victimName)
	local Players = game:GetService("Players")
	local localPlayer = Players.LocalPlayer

	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	if playerGui then
		local notificationGui = Instance.new("ScreenGui")
		notificationGui.Name = "KillNotification"
		notificationGui.ResetOnSpawn = false
		notificationGui.Parent = playerGui

		local container = Instance.new("Frame")
		container.Name = "Container"
		container.Size = UDim2.new(0, 300, 0, 60)
		container.Position = UDim2.new(0.5, -150, 0.4, 0)
		container.BackgroundTransparency = 1
		container.Parent = notificationGui

		local killerLabel = Instance.new("TextLabel")
		killerLabel.Size = UDim2.new(0.45, 0, 1, 0)
		killerLabel.Position = UDim2.new(0, 0, 0, 0)
		killerLabel.BackgroundTransparency = 1
		killerLabel.Text = killerName
		killerLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
		killerLabel.TextScaled = true
		killerLabel.Font = Enum.Font.GothamBold
		killerLabel.TextXAlignment = Enum.TextXAlignment.Right
		killerLabel.Parent = container

		local slashLabel = Instance.new("TextLabel")
		slashLabel.Size = UDim2.new(0.1, 0, 1, 0)
		slashLabel.Position = UDim2.new(0.45, 0, 0, 0)
		slashLabel.BackgroundTransparency = 1
		slashLabel.Text = " / "
		slashLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		slashLabel.TextScaled = true
		slashLabel.Font = Enum.Font.GothamBold
		slashLabel.Parent = container

		local victimLabel = Instance.new("TextLabel")
		victimLabel.Size = UDim2.new(0.45, 0, 1, 0)
		victimLabel.Position = UDim2.new(0.55, 0, 0, 0)
		victimLabel.BackgroundTransparency = 1
		victimLabel.Text = victimName
		victimLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
		victimLabel.TextScaled = true
		victimLabel.Font = Enum.Font.GothamBold
		victimLabel.TextXAlignment = Enum.TextXAlignment.Left
		victimLabel.Parent = container

		task.delay(2, function()
			if notificationGui and notificationGui.Parent then
				notificationGui:Destroy()
			end
		end)
	end
end

function Leaderboard:GetPlayerStats(player)
	return self.PlayerStats[player.UserId]
end

function Leaderboard:Create3DTrophy()
	local trophyModel = Instance.new("Model")
	trophyModel.Name = "KillLeaderTrophy"

	local base = Instance.new("Part")
	base.Name = "Base"
	base.Shape = Enum.PartType.Cylinder
	base.Size = Vector3.new(5, 1, 5)
	base.Position = Vector3.new(0, 51, 0)
	base.Anchored = true
	base.Material = Enum.Material.Metal
	base.Color = Color3.fromRGB(100, 100, 120)
	base.Parent = trophyModel

	local pole = Instance.new("Part")
	pole.Name = "Pole"
	pole.Shape = Enum.PartType.Cylinder
	pole.Size = Vector3.new(1, 5, 1)
	pole.Position = Vector3.new(0, 53.5, 0)
	pole.Anchored = true
	pole.Material = Enum.Material.Metal
	pole.Color = Color3.fromRGB(150, 150, 170)
	pole.Parent = trophyModel

	local cup = Instance.new("Part")
	cup.Name = "Cup"
	cup.Shape = Enum.PartType.Cylinder
	cup.Size = Vector3.new(4, 4, 4)
	cup.Position = Vector3.new(0, 58, 0)
	cup.Anchored = true
	cup.Material = Enum.Material.Neon
	cup.Color = Color3.fromRGB(255, 215, 0)
	cup.Parent = trophyModel

	local handle1 = Instance.new("Part")
	handle1.Name = "Handle1"
	handle1.Shape = Enum.PartType.Cylinder
	handle1.Size = Vector3.new(0.5, 2, 0.5)
	handle1.CFrame = CFrame.new(0, 58, 2) * CFrame.Angles(math.rad(90), 0, math.rad(45))
	handle1.Anchored = true
	handle1.Material = Enum.Material.Metal
	handle1.Color = Color3.fromRGB(200, 180, 100)
	handle1.Parent = trophyModel

	local handle2 = Instance.new("Part")
	handle2.Name = "Handle2"
	handle2.Shape = Enum.PartType.Cylinder
	handle2.Size = Vector3.new(0.5, 2, 0.5)
	handle2.CFrame = CFrame.new(0, 58, -2) * CFrame.Angles(math.rad(90), 0, math.rad(-45))
	handle2.Anchored = true
	handle2.Material = Enum.Material.Metal
	handle2.Color = Color3.fromRGB(200, 180, 100)
	handle2.Parent = trophyModel

	local star = Instance.new("Part")
	star.Name = "Star"
	star.Shape = Enum.PartType.Ball
	star.Size = Vector3.new(1.5, 1.5, 1.5)
	star.Position = Vector3.new(0, 61.5, 0)
	star.Anchored = true
	star.Material = Enum.Material.Neon
	star.Color = Color3.fromRGB(255, 255, 200)
	star.Parent = trophyModel

	local crown = Instance.new("Part")
	crown.Name = "Crown"
	crown.Size = Vector3.new(2, 2, 2)
	crown.CFrame = CFrame.new(0, 63, 0) * CFrame.Angles(0, math.rad(45), 0)
	crown.Anchored = true
	crown.Material = Enum.Material.Neon
	crown.Color = Color3.fromRGB(255, 215, 0)
	crown.Parent = trophyModel

	local namePlate = Instance.new("Part")
	namePlate.Name = "NamePlate"
	namePlate.Size = Vector3.new(4, 2, 0.2)
	namePlate.Position = Vector3.new(0, 52, 2.5)
	namePlate.Anchored = true
	namePlate.Material = Enum.Material.Neon
	namePlate.Color = Color3.fromRGB(80, 80, 100)
	namePlate.Parent = trophyModel

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "NameDisplay"
	billboardGui.Size = UDim2.new(4, 0, 2, 0)
	billboardGui.StudsOffset = Vector3.new(0, 0, 1)
	billboardGui.Parent = namePlate

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "NameLabel"
	nameLabel.Size = UDim2.new(1, 0, 1, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = "NO KILL LEADER"
	nameLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
	nameLabel.TextScaled = true
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Parent = billboardGui

	local killsDisplay = Instance.new("BillboardGui")
	killsDisplay.Name = "KillsDisplay"
	killsDisplay.Size = UDim2.new(4, 0, 1, 0)
	killsDisplay.StudsOffset = Vector3.new(0, 1, 1)
	killsDisplay.Parent = namePlate

	local killsLabel = Instance.new("TextLabel")
	killsLabel.Name = "KillsLabel"
	killsLabel.Size = UDim2.new(1, 0, 1, 0)
	killsLabel.BackgroundTransparency = 1
	killsLabel.Text = "0 Kills"
	killsLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
	killsLabel.TextScaled = true
	killsLabel.Font = Enum.Font.Gotham
	killsLabel.Parent = killsDisplay

	local glow = Instance.new("PointLight")
	glow.Name = "Glow"
	glow.Color = Color3.fromRGB(255, 215, 0)
	glow.Brightness = 3
	glow.Range = 20
	glow.Parent = cup

	trophyModel.Parent = workspace

	self.TrophyModel = trophyModel

	return trophyModel
end

function Leaderboard:Update3DTrophy(player, killCount)
	if not self.TrophyModel then return end

	local namePlate = self.TrophyModel:FindFirstChild("NamePlate")
	if namePlate then
		local nameDisplay = namePlate:FindFirstChild("NameDisplay")
		if nameDisplay then
			local nameLabel = nameDisplay:FindFirstChild("NameLabel")
			if nameLabel then
				nameLabel.Text = player.Name
			end
		end

		local killsDisplay = namePlate:FindFirstChild("KillsDisplay")
		if killsDisplay then
			local killsLabel = killsDisplay:FindFirstChild("KillsLabel")
			if killsLabel then
				killsLabel.Text = killCount .. " Kills"
			end
		end
	end

	local cup = self.TrophyModel:FindFirstChild("Cup")
	if cup then
		local glow = cup:FindFirstChild("Glow")
		if glow then
			glow.Brightness = 5
			glow.Range = 30
		end
	end

	local Players = game:GetService("Players")
	for _, p in ipairs(Players:GetPlayers()) do
		local playerGui = p:FindFirstChild("PlayerGui")
		if playerGui then
			local effect = Instance.new("Part")
			effect.Name = "TrophyUpdateEffect"
			effect.Shape = Enum.PartType.Ball
			effect.Size = Vector3.new(5, 5, 5)
			effect.Position = Vector3.new(0, 60, 0)
			effect.Anchored = true
			effect.CanCollide = false
			effect.Material = Enum.Material.Neon
			effect.Color = Color3.fromRGB(255, 215, 0)
			effect.Transparency = 0.5
			effect.Parent = workspace

			local tweenService = game:GetService("TweenService")
			local tween = tweenService:Create(effect, TweenInfo.new(0.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
				Size = Vector3.new(20, 20, 20),
				Transparency = 1,
			})
			tween:Play()

			tween.Completed:Connect(function()
				effect:Destroy()
			end)
		end
	end
end

function Leaderboard:Destroy()
	if self.Gui and self.Gui.ScreenGui then
		self.Gui.ScreenGui:Destroy()
	end
	if self.TrophyModel then
		self.TrophyModel:Destroy()
	end
end

return Leaderboard
