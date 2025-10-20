--[=[
	Owner: Vooldy
	Version: v.0.0.
	Contact owner if any question, concern or feedback
]=]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Trove = require(ReplicatedStorage.Packages.Trove)
local Knit = require(ReplicatedStorage.Packages.Knit)
local StarterPlayer = game:GetService("StarterPlayer")
local Store = require(StarterPlayer.StarterPlayerScripts.Client.Rodux.Store)

-- Modules
local player = Players.LocalPlayer

-- Controllers
local NotificationController

-- Services
local DataService
local PetsService
local PowerService
local WinsService

-- Cache
local TutorialGUI
local TutorialFrame
local TutorialText
local CountText
local SkipButton

-- Variables
local currentTutorialStep = 0
local CurrentTutorialTarget
local tutorialArrowCount = 0
local tutorialArrows = {} --[id::string = {Part::Instance,CurrentOffset::number}]
local trove = Trove.new()

-- Consts
local ARROW_SPAWN_RATE = 0.25 -- in sec
local ARROW_SPEED = 15
local ARROW_TWEEN_TIME = 0.40
local ARROW_LIFETIME = 2.5
local CHECK_REFRESH_TIME = 1 -- in sec, refresh time before a condition check
local IN_FRAME_POS = UDim2.new(0.5, 0, 0.16, 0)
local OUT_FRAME_POS = UDim2.new(0.5, 0, -0.15, 0)

local TUTORIAL_STEPS = {
	[0] = {
		Text = "Go to training area to earn Powers!",
		ArrowTarget = function()
			local PowerArea = workspace.Area01.TrainingTargets.Target01:FindFirstChild("PowerArea", true).Pivot
			return PowerArea
		end,
		Target = 30,
	},
	[1] = {
		Text = "Shoot to earn Wins!",
		ArrowTarget = function()
			local ShootArea = workspace.Area01:FindFirstChild("ShootArea", true).Pivot
			return ShootArea
		end,
		Target = 5,
	},
	[2] = {
		Text = "Hatch your first pet!",
		ArrowTarget = function()
			local DefaultEgg = workspace.Eggs:FindFirstChild("DefaultEgg", true).DefaultEgg
			return DefaultEgg
		end,
		Target = 1,
	},
	[3] = {
		Text = "Earn enough Wins to unlock new zone!",
		ArrowTarget = function()
			local ZoneGate = workspace.Area01.Gate:FindFirstChild("ArrowPoint", true)
			return ZoneGate
		end,
		Target = 1,
	},
}

--| Tutorial Controller |--
local TutorialController = Knit.CreateController({
	Name = "TutorialController",
})

--| Function |--

-- Skip the current task, the boolean flag disable the success feedback
function TutorialController:_SkipTutorial()
	self:TutorialNextStep(true)
end

-- Create a tutorial frame then cache all useful components
function TutorialController:CreateTutorialFrame(visible: true)
	local PlayerGui = player:WaitForChild("PlayerGui")
	TutorialGUI = Instance.new("ScreenGui")
	TutorialGUI.Parent = PlayerGui
	TutorialGUI.Name = "feedbackGui"
	TutorialGUI.DisplayOrder = 1
	TutorialGUI.ZIndexBehavior = Enum.ZIndexBehavior.Global
	TutorialGUI.IgnoreGuiInset = true
	trove:Add(TutorialGUI)

	local GUIFolder = ReplicatedStorage.Assets.GUIs
	TutorialFrame = GUIFolder:FindFirstChild("TutorialFrame")
	if visible then
		TutorialFrame.Position = IN_FRAME_POS
	else
		TutorialFrame.Position = OUT_FRAME_POS
	end
	TutorialFrame.Parent = TutorialGUI

	TutorialText = TutorialFrame:FindFirstChild("TutorialText")
	TutorialText.Text = TUTORIAL_STEPS[currentTutorialStep].Text

	CountText = TutorialFrame:FindFirstChild("CountText")
	CountText.Text = "0/" .. TUTORIAL_STEPS[currentTutorialStep].Target

	local ButtonFrame = TutorialFrame:FindFirstChild("ButtonFrame")
	SkipButton = ButtonFrame:FindFirstChild("TextButton")
	SkipButton.Activated:Connect(function()
		self:_SkipTutorial()
	end)
end

-- Continuously spawn tutorial arrows and store them in a library
function TutorialController:CreateTutorialArrows()
	while task.wait(ARROW_SPAWN_RATE) do
		if currentTutorialStep > #TUTORIAL_STEPS then
			break
		end
		local MeshFolder = ReplicatedStorage.Assets.Mesh
		local ArrowPart = MeshFolder:FindFirstChild("Arrow"):Clone()
		trove:Add(ArrowPart)
		local humanoidRootPart = player.Character.HumanoidRootPart
		ArrowPart.Parent = humanoidRootPart
		ArrowPart.CFrame = CFrame.new(humanoidRootPart.CFrame.Position)
		-- tween in
		local tween = self:TweenPart(ArrowPart, Vector3.new(0, 0, 0), Vector3.new(4, 0.1, 4))
		trove:Add(tween)
		tween:Play()
		-- store the arrow
		tutorialArrows[tostring(tutorialArrowCount)] = {}
		tutorialArrows[tostring(tutorialArrowCount)].Part = ArrowPart -- string dictionnary to avoid list increment issue
		tutorialArrows[tostring(tutorialArrowCount)].CurrentOffset = 0
		tutorialArrowCount += 1
		task.delay(ARROW_LIFETIME - ARROW_TWEEN_TIME, function() -- tween out
			local tween = self:TweenPart(ArrowPart, Vector3.new(4, 0.1, 4), Vector3.new(0, 0, 0))
			trove:Add(tween)
			tween:Play()
		end)
		-- self-destruct
		task.delay(ARROW_LIFETIME, function()
			tutorialArrows[tostring(tutorialArrowCount)] = nil
			ArrowPart:Destroy()
		end)
	end
end

-- return a tween from StartSize to EndSize
function TutorialController:TweenPart(part: Instance, startSize: Vector3, endSize: Vector3)
	part.Size = startSize
	local tweenGoal = { Size = endSize }
	local tweenInfo = TweenInfo.new(ARROW_TWEEN_TIME, Enum.EasingStyle.Linear)
	local tween = TweenService:Create(part, tweenInfo, tweenGoal)
	return tween
end

-- Update arrow Pos Cframe at renderStep.
function TutorialController:UpdateArrowsPos()
	trove:Add(RunService.RenderStepped:Connect(function(deltaTime)
		if player.Character ~= nil then
			local humanoidRootPart = player.Character.HumanoidRootPart -- will later be stepped outside heartbeat
			for index, arrowTable in tutorialArrows do
				arrowTable.CurrentOffset += ARROW_SPEED * deltaTime -- add local offset
				if humanoidRootPart and CurrentTutorialTarget then
					local startCFrame =
						CFrame.new(humanoidRootPart.CFrame.Position, CurrentTutorialTarget.CFrame.Position)
					local LookVector = startCFrame.LookVector
					arrowTable.Part.CFrame = CFrame.new(
						startCFrame.Position + LookVector * arrowTable.CurrentOffset,
						CurrentTutorialTarget.CFrame.Position
					)
					-- Distance check to remove arrow if reached target
					local arrowDistance = (arrowTable.Part.CFrame.Position - humanoidRootPart.CFrame.Position).Magnitude
					local targetDistance = (CurrentTutorialTarget.CFrame.Position - humanoidRootPart.CFrame.Position).Magnitude
					if arrowDistance > targetDistance then
						tutorialArrows[index] = nil
						arrowTable.Part:Destroy()
					end
				elseif humanoidRootPart then -- if no actual target
					arrowTable.Part.CFrame = CFrame.new(Vector3.new(0, 0, 0))
				end
			end
		end
	end))
end

-- Set a new tutorial target for the arrows
function TutorialController:UpdateTutorialTarget()
	local success, warnMessage = pcall(function()
		CurrentTutorialTarget = TUTORIAL_STEPS[currentTutorialStep].ArrowTarget()
	end)
	if not success then
		warn("Tutorial target not found : " .. warnMessage)
	end
end

-- return a tween from start pos to end pos
function TutorialController:TweenFrame(frame: Frame, startPos: UDim2, endPos: UDim2)
	frame.Position = startPos
	local tweenGoal = { Position = endPos }
	local tweenInfo = TweenInfo.new(ARROW_TWEEN_TIME, Enum.EasingStyle.Sine)
	local tween = TweenService:Create(frame, tweenInfo, tweenGoal)
	return tween
end

-- Start a loop to check the next tutorial condition, then tween the frame in if met
function TutorialController:KeepCheckingCondition()
	local success, warnMessage = pcall(function()
		while TUTORIAL_STEPS[currentTutorialStep].Condition() == false do
			task.wait(CHECK_REFRESH_TIME)
		end
	end)
	if not success then
		print("Error while performing tutorial condition check : " .. warnMessage)
	end
	self:TweenFrameIn()
end

-- Tween the frame out, change the text, then check the tutorial condition. Tween back the frame if no condition.
function TutorialController:TweenFrameOut()
	local tween = self:TweenFrame(TutorialFrame, IN_FRAME_POS, OUT_FRAME_POS)
	trove:Add(tween)
	tween:Play()
	tween.Completed:Connect(function()
		TutorialText.Text = TUTORIAL_STEPS[currentTutorialStep].Text
		CountText.Text = "0/" .. TUTORIAL_STEPS[currentTutorialStep].Target
		if
			TUTORIAL_STEPS[currentTutorialStep].Condition
			and TUTORIAL_STEPS[currentTutorialStep].Condition() == false
		then -- If condition not
			CurrentTutorialTarget = nil
			task.defer(function()
				self:KeepCheckingCondition()
			end)
		else -- Else continue
			self:TweenFrameIn()
		end
	end)
end

-- Tween the frame back in visible range.
function TutorialController:TweenFrameIn()
	local tween = self:TweenFrame(TutorialFrame, OUT_FRAME_POS, IN_FRAME_POS)
	self:UpdateTutorialTarget()
	tween:Play()
end

-- Skip to the next tutorial step, and end it if last step. Feedback Success prompt can be disable by input.
function TutorialController:TutorialNextStep(skipped: boolean)
	currentTutorialStep += 1
	-- DataService:TutorialProgressed(currentTutorialStep)
	if currentTutorialStep == #TUTORIAL_STEPS + 1 then -- If tutorial ended
		if not skipped then
			NotificationController:Notify({ tag = "Tutorial", text = "You finished the tutorial!", type = "SUCCESS" })
		end
		self:EndTutorial()
		return
	end
	if not skipped then
		NotificationController:Notify({ tag = "Tutorial", text = "You completed a tutorial step!", type = "SUCCESS" })
	end
	self:TweenFrameOut()
end

-- End the tutorial by setting the last step and cleaning everything
function TutorialController:EndTutorial()
	DataService:TutorialFinished(true)
	trove:Destroy()
	for index, arrowTable in tutorialArrows do
		if arrowTable.Part then
			arrowTable.Part:Destroy()
		end
	end
end

--| Knit Startup |--
function TutorialController:KnitInit()
	DataService = Knit.GetService("DataService")
	PetsService = Knit.GetService("PetsService")
	PowerService = Knit.GetService("PowerService")
	WinsService = Knit.GetService("WinsService")
	NotificationController = Knit.GetController("NotificationController")

	DataService:GetData(player):andThen(function(playerData)
		if not playerData.TutorialComplete then
			local success, warnMessage = pcall(function()
				-- Creating, caching and updating arrows
				task.defer(function()
					self:CreateTutorialArrows()
				end)
				self:UpdateArrowsPos()
				if -- IF REQUIRE A CONDITION
					TUTORIAL_STEPS[currentTutorialStep].Condition
					and TUTORIAL_STEPS[currentTutorialStep].Condition() == false
				then
					self:CreateTutorialFrame(false)
					CurrentTutorialTarget = nil
					task.defer(function()
						self:KeepCheckingCondition()
					end)
				else -- ELSE NO CONDITION
					self:CreateTutorialFrame(true)
					self:UpdateTutorialTarget()
				end
			end)
			if not success then
				warn("Error while tutorial loading : " .. warnMessage)
			end

			-- Connect Tutorial Signals
			PowerService.PowerUpdated:Connect(function()
				if currentTutorialStep == 0 then
					DataService:GetData(player):andThen(function(playerData)
						CountText.Text = playerData.Money2 .. "/" .. TUTORIAL_STEPS[currentTutorialStep].Target

						if playerData.Money2 >= TUTORIAL_STEPS[currentTutorialStep].Target then
							self:TutorialNextStep(false)
						end
					end)
				end
			end)

			WinsService.WinsUpdated:Connect(function()
				if currentTutorialStep == 1 then
					DataService:GetData(player):andThen(function(playerData)
						CountText.Text = playerData.Wins .. "/" .. TUTORIAL_STEPS[currentTutorialStep].Target

						if playerData.Wins >= TUTORIAL_STEPS[currentTutorialStep].Target then
							self:TutorialNextStep(false)
						end
					end)
				end
			end)

			PetsService.PetsUpdated:Connect(function()
				if currentTutorialStep == 2 then
					self:TutorialNextStep(false)
				end
			end)

			DataService.AreasUpdated:Connect(function()
				if currentTutorialStep == 3 then
					self:TutorialNextStep(false)
				end
			end)
		end
	end)
end

return TutorialController
