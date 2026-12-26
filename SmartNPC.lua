--[[
	SmartNPC: Welcoming NPCs with dialogue, quests, and reactions
	Features:
	- Natural dialogue trees
	- Dynamic greeting based on player state
	- Quest system with tracking
	- Emotional reactions to game events
	- Context-aware responses
]]

local SmartNPC = {}
SmartNPC.__index = SmartNPC

local MoodType = {
	FRIENDLY = "Friendly",
	EXCITED = "Excited",
	WORRIED = "Worried",
	CHALLENGING = "Challenging",
	MOTIVATIONAL = "Motivational",
}

local DialogueResponses = {
	["greeting"] = {
		"Welcome to Turbo Wreckage! Ready to race and battle?",
		"Hey racer! Watch your back out there!",
		"Looking for glory? You've come to the right place!",
		"Ready for some vehicular chaos?",
	},
	["low_health"] = {
		"You look banged up! Quick, grab a repair kit!",
		"Your vehicle is struggling! Find a checkpoint!",
		"Take it easy - you look damaged!",
	},
	["winning"] = {
		"Impressive! You're dominating out there!",
		"First place suits you! Keep it up!",
		"Wow, you're a natural!",
	},
	["losing"] = {
		"Don't give up! Comebacks are possible!",
		"Rough start? No worries, turn it around!",
		"Behind? Time for some aggressive driving!",
	},
	["enemy_nearby"] = {
		"Watch out! Enemy vehicle detected!",
		"Enemy racer approaching - be ready!",
		"Incoming threat! Defend yourself!",
	},
	["quest_complete"] = {
		"Amazing work! Quest complete!",
		"You did it! Great job out there!",
		"Fantastic! That was impressive!",
	},
	["race_start"] = {
		"The race is about to begin! Get ready!",
		"3... 2... 1... GO!",
		"Time to prove yourself! Starting positions!",
	},
}

function SmartNPC.new(npcModel, npcId, dialogueData)
	local self = setmetatable({}, SmartNPC)
	self.Model = npcModel
	self.NPCId = npcId or "General"
	self.DialogueData = dialogueData or {}
	self.CurrentMood = MoodType.FRIENDLY
	self.IsInteracting = false
	self.InteractionRange = 15
	self.Speaker = nil
	self.QuestBoard = {}
	self.ActiveQuests = {}
	self.CompletedQuests = {}
	self.Character = nil
	self.PlayerReputation = {}
	self.TutorialMode = false

	self:InitializeNPC()

	return self
end

function SmartNPC:InitializeNPC()
	local head = self.Model:FindFirstChild("Head")
	if head then
		local billboardGui = Instance.new("BillboardGui")
		billboardGui.Name = "NameTag"
		billboardGui.Size = UDim2.new(0, 100, 0, 30)
		billboardGui.StudsOffset = Vector3.new(0, 3, 0)
		billboardGui.AlwaysOnTop = true
		billboardGui.Parent = head

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Name = "NameLabel"
		nameLabel.Size = UDim2.new(1, 0, 1, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = self:GetNPCDisplayName()
		nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLabel.TextStrokeTransparency = 0
		nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		nameLabel.TextSize = 14
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.Parent = billboardGui

		local highlight = Instance.new("PointLight")
		highlight.Color = Color3.fromRGB(100, 200, 255)
		highlight.Brightness = 0.5
		highlight.Range = 8
		highlight.Parent = head
	end

	local interactionPart = self.Model:FindFirstChild("HumanoidRootPart") or self.Model:FindFirstChild("Torso")
	if interactionPart then
		local clickDetector = Instance.new("ClickDetector")
		clickDetector.MaxActivationDistance = 10
		clickDetector.Parent = interactionPart

		clickDetector.MouseClick:Connect(function(player)
			self:OnPlayerInteract(player)
		end)
	end
end

function SmartNPC:GetNPCDisplayName()
	local names = {
		Mechanic = "Rusty the Mechanic",
		Guide = "Sage the Guide",
		Champion = "Speed Champion",
		Rival = "The Rival",
		Fan = "Big Fan",
	}
	return names[self.NPCId] or "NPC"
end

function SmartNPC:OnPlayerInteract(player)
	self.IsInteracting = true
	self.CurrentPlayer = player

	if not self.Speaker or not self.Speaker.Parent then
		self:CreateSpeaker()
	end

	local greeting = self:GenerateGreeting(player)
	self:DisplayDialogue(greeting)

	if self.TutorialMode then
		self:ShowTutorialDialogue(player)
	end

	local quests = self:GetAvailableQuests(player)
	if #quests > 0 then
		self:DisplayQuestOffer(quests[1])
	end

	task.delay(0.5, function()
		self.IsInteracting = false
	end)
end

function SmartNPC:CreateSpeaker()
	local speaker = Instance.new("Part")
	speaker.Name = "Speaker"
	speaker.Size = Vector3.new(2, 1, 1)
	speaker.Transparency = 1
	speaker.CanCollide = false
	speaker.Anchored = true
	speaker.Parent = self.Model

	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://5360251720"
	sound.Volume = 0.5
	sound.Parent = speaker

	self.Speaker = speaker
end

function SmartNPC:DisplayDialogue(text)
	if self.Speaker then
		local billboardGui = self.Speaker:FindFirstChild("DialogueDisplay")
		if not billboardGui then
			billboardGui = Instance.new("BillboardGui")
			billboardGui.Name = "DialogueDisplay"
			billboardGui.Size = UDim2.new(0, 200, 0, 60)
			billboardGui.StudsOffset = Vector3.new(0, 4, 0)
			billboardGui.AlwaysOnTop = true
			billboardGui.Parent = self.Speaker

			local frame = Instance.new("Frame")
			frame.Name = "Background"
			frame.Size = UDim2.new(1, 0, 1, 0)
			frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
			frame.BackgroundTransparency = 0.3
			frame.BorderSizeIndicator = false
			frame.Parent = billboardGui

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 8)
			corner.Parent = frame

			local textLabel = Instance.new("TextLabel")
			textLabel.Name = "Text"
			textLabel.Size = UDim2.new(0.9, 0, 0.9, 0)
			textLabel.Position = UDim2.new(0.05, 0, 0.05, 0)
			textLabel.BackgroundTransparency = 1
			textLabel.Text = ""
			textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			textLabel.TextSize = 14
			textLabel.Font = Enum.Font.Gotham
			textLabel.TextWrapped = true
			textLabel.TextXAlignment = Enum.TextXAlignment.Center
			textLabel.Parent = frame
		end

		local textLabel = self.Speaker.DialogueDisplay.Background.Text
		textLabel.Text = ""
		self:TypewriterEffect(textLabel, text, 0.03)
	end
end

function SmartNPC:TypewriterEffect(textLabel, text, speed)
	textLabel.Text = ""
	for i = 1, #text do
		textLabel.Text = string.sub(text, 1, i)
		task.wait(speed)
	end
end

function SmartNPC:GenerateGreeting(player)
	local gameState = self:GetPlayerGameState(player)

	if gameState.InCombat then
		return DialogueResponses["enemy_nearby"][math.random(1, #DialogueResponses["enemy_nearby"])]
	elseif gameState.HealthPercent < 0.3 then
		return DialogueResponses["low_health"][math.random(1, #DialogueResponses["low_health"])]
	elseif gameState.Position == 1 then
		return DialogueResponses["winning"][math.random(1, #DialogueResponses["winning"])]
	elseif gameState.Position > 3 then
		return DialogueResponses["losing"][math.random(1, #DialogueResponses["losing"])]
	else
		return DialogueResponses["greeting"][math.random(1, #DialogueResponses["greeting"])]
	end
end

function SmartNPC:GetPlayerGameState(player)
	return {
		HealthPercent = player.PlayerData and player.PlayerData.HealthPercent or 1,
		Position = player.PlayerData and player.PlayerData.Position or 1,
		Lap = player.PlayerData and player.PlayerData.Lap or 0,
		InCombat = player.PlayerData and player.PlayerData.InCombat or false,
	}
end

function SmartNPC:ReactToGameEvent(eventType, player)
	local reactionText = ""

	if eventType == "player_hit" then
		self.CurrentMood = MoodType.WORRIED
		reactionText = "Ouch! That looked painful!"
	elseif eventType == "player_score" then
		self.CurrentMood = MoodType.EXCITED
		reactionText = "Nice shot! You're doing great!"
	elseif eventType == "player_destroyed" then
		self.CurrentMood = MoodType.WORRIED
		reactionText = "Take it easy! Grab a repair!"
	elseif eventType == "race_finish" then
		self.CurrentMood = MoodType.MOTIVATIONAL
		if player.PlayerData.Position <= 3 then
			reactionText = "Incredible! Top performance!"
		else
			reactionText = "Good effort! Try again!"
		end
	end

	if reactionText ~= "" and not self.IsInteracting then
		self:DisplayDialogue(reactionText)
	end
end

function SmartNPC:AddQuest(questData)
	table.insert(self.QuestBoard, {
		Id = questData.Id or "quest_" .. #self.QuestBoard + 1,
		Name = questData.Name or "New Quest",
		Description = questData.Description or "Complete this task",
		Target = questData.Target or 1,
		Progress = 0,
		Reward = questData.Reward or 100,
		Completed = false,
	})
end

function SmartNPC:GetAvailableQuests(player)
	local available = {}
	for _, quest in pairs(self.QuestBoard) do
		if not self:HasQuestCompleted(quest.Id, player) and not self:HasQuestActive(quest.Id, player) then
			table.insert(available, quest)
		end
	end
	return available
end

function SmartNPC:HasQuestCompleted(questId, player)
	local key = self:GetQuestKey(questId, player)
	return self.CompletedQuests[key] == true
end

function SmartNPC:HasQuestActive(questId, player)
	for _, active in pairs(self.ActiveQuests) do
		if active.QuestId == questId then
			return true
		end
	end
	return false
end

function SmartNPC:GetQuestKey(questId, player)
	return player.UserId .. "_" .. questId
end

function SmartNPC:AcceptQuest(questId, player)
	local quest = nil
	for _, q in pairs(self.QuestBoard) do
		if q.Id == questId then
			quest = q
			break
		end
	end

	if quest then
		table.insert(self.ActiveQuests, {
			QuestId = questId,
			QuestData = quest,
			Player = player,
			StartTime = tick(),
		})
		self:DisplayDialogue("Quest accepted: " .. quest.Name .. "! Good luck!")
	end
end

function SmartNPC:UpdateQuestProgress(questId, player, progress)
	for i, active in pairs(self.ActiveQuests) do
		if active.QuestId == questId and active.Player == player then
			active.QuestData.Progress = progress
			if progress >= active.QuestData.Target then
				self:CompleteQuest(active)
			end
			break
		end
	end
end

function SmartNPC:CompleteQuest(questData)
	questData.QuestData.Completed = true
	local key = self:GetQuestKey(questData.QuestId, questData.Player)
	self.CompletedQuests[key] = true

	self:DisplayDialogue(DialogueResponses["quest_complete"][math.random(1, #DialogueResponses["quest_complete"])])
	self:ReactToGameEvent("player_score", questData.Player)

	for i, active in pairs(self.ActiveQuests) do
		if active == questData then
			table.remove(self.ActiveQuests, i)
			break
		end
	end
end

function SmartNPC:DisplayQuestOffer(quest)
	local text = "Quest: " .. quest.Name .. "\n" .. quest.Description .. "\nReward: " .. quest.Reward .. " coins"
	self:DisplayDialogue(text)
end

function SmartNPC:ShowTutorialDialogue(player)
	local tutorials = {
		"WASD to move, SPACE for boost!",
		"Click to fire your weapon!",
		"Collect power-ups on the track!",
		"Complete laps to win the race!",
	}
	for _, tip in pairs(tutorials) do
		self:DisplayDialogue(tip)
		task.wait(3)
	end
end

function SmartNPC:Update(deltaTime)
	if not self.Model or not self.Model.Parent then return end

	for _, activeQuest in pairs(self.ActiveQuests) do
		local player = activeQuest.Player
		if not player or not player.Parent then
			self:RemoveExpiredQuest(activeQuest)
		end
	end

	if not self.IsInteracting and self.Speaker then
		local speakerGui = self.Speaker:FindFirstChild("DialogueDisplay")
		if speakerGui then
			speakerGui.Enabled = false
		end
	end
end

return SmartNPC
