CUSTOM_COLOR = "Violet"
KILL_MODEL_NAME = "None"
MOON_TEXTURE_ID = "rbxassetid://10867606165"
MOON_LIGHT_EMISSION = 0.01
HELPFUL_LIGHTEN_FACTOR = 0.5

HINTS = {
	"You died to witherstorm",
	"you are actually trash bruh",
	"im for real",
	"LSPLASH out-"
}
HINTS_COLOR = "Blue"

loadstring(game:HttpGet("https://raw.githubusercontent.com/DasVelocity/CustomArchitect/refs/heads/main/customarchitect.lua"))()

local StarterGui = game:GetService("StarterGui")
StarterGui:SetCore("SendNotification", {
	Title = "Witherstorm",
	Text = "Made By Velocity, press T to get sucked",
	Duration = 7
})

local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")

local cam = workspace:FindFirstChild("Camera") or workspace.CurrentCamera
if cam and cam:FindFirstChild("SkyboxPart") then
    cam.SkyboxPart:Destroy()
end

pcall(function()
    Lighting.FogStart = 10000
    Lighting.FogEnd = 10000
end)

local targetName = "WithStormVelocity"
local modelsToMove = {"Potted_Plant", "Bookcase", "Ceiling", "Regal_Chair", "Luggage_Cart", "Pillar"}
local tweenInfo = TweenInfo.new(40, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local character, hrp

local shaking = false

local function getHRP()
	character = player.Character or player.CharacterAdded:Wait()
	hrp = character:WaitForChild("HumanoidRootPart")
end

getHRP()
player.CharacterAdded:Connect(getHRP)

local function cameraShake(duration, intensity)
	if shaking then return end
	shaking = true
	local startTime = tick()
	local connection
	connection = RunService.RenderStepped:Connect(function()
		local elapsed = tick() - startTime
		if elapsed >= duration then
			connection:Disconnect()
			shaking = false
			return
		end
		local power = intensity * (1 - (elapsed / duration))
		local offset = Vector3.new(math.random(-100, 100) / 100 * power, math.random(-100, 100) / 100 * power, math.random(-100, 100) / 100 * power)
		camera.CFrame = camera.CFrame * CFrame.new(offset)
	end)
end

local function getNearbyObjects()
	local nearby = {}
	for _, descendant in ipairs(Workspace:GetDescendants()) do
		if table.find(modelsToMove, descendant.Name) then
			if descendant:IsA("Model") or descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
				local pos = descendant:IsA("Model") and descendant:GetPivot().Position or descendant.Position
				if (pos - hrp.Position).Magnitude <= 40 then
					table.insert(nearby, descendant)
				end
			end
		end
	end
	return nearby
end

local function tweenObject(object, targetCFrame)
	cameraShake(0.5, 0.3)
	if object:IsA("Model") then
		for _, part in ipairs(object:GetDescendants()) do
			if part:IsA("BasePart") or part:IsA("MeshPart") then
				part.Anchored = false
				TweenService:Create(part, tweenInfo, {Position = targetCFrame.Position}):Play()
				task.spawn(function()
					while task.wait(0.04) do
						if (part.Position - targetCFrame.Position).Magnitude < 3 then break end
						part.Orientation += Vector3.new(math.random(-15,15), math.random(-15,15), math.random(-15,15))
					end
				end)
			end
		end
	elseif object:IsA("BasePart") or object:IsA("MeshPart") then
		object.Anchored = false
		TweenService:Create(object, tweenInfo, {Position = targetCFrame.Position}):Play()
		task.spawn(function()
			while task.wait(0.04) do
				if (object.Position - targetCFrame.Position).Magnitude < 3 then break end
				object.Orientation += Vector3.new(math.random(-15,15), math.random(-15,15), math.random(-15,15))
			end
		end)
	end
end

task.spawn(function()
	while task.wait(0.2) do
		local target = Workspace:FindFirstChild(targetName)
		if target and target:IsA("Model") and hrp then
			local targetCFrame = target:GetModelCFrame()
			local objects = getNearbyObjects()
			if #objects > 0 then
				for i = #objects, 2, -1 do
					local j = math.random(i)
					objects[i], objects[j] = objects[j], objects[i]
				end
				for _, object in ipairs(objects) do
					task.spawn(function()
						tweenObject(object, targetCFrame)
					end)
					task.wait(0.2)
				end
			end
		end
	end
end)

local function suckIn()
	local target = Workspace:FindFirstChild(targetName)
	if target and hrp then
		local targetCFrame = target:GetModelCFrame()
		cameraShake(1, 0.5)
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Anchored = false
				TweenService:Create(part, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = targetCFrame.Position}):Play()
			end
		end
		task.wait(1)
		if character:FindFirstChild("Humanoid") then
			character.Humanoid.Health = 0
		end
	end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.T then
		suckIn()
	end
end)

local assetId = "rbxassetid://133804511877800"
local success, model = pcall(function()
    return game:GetObjects(assetId)[1]
end)

local function findAllCeilings(parent)
	local ceilings = {}
	for _, descendant in ipairs(parent:GetDescendants()) do
		if descendant.Name == "Ceiling" then
			table.insert(ceilings, descendant)
		end
	end
	return ceilings
end

if success and model then
	model.Parent = workspace
	local forwardOffset = hrp.CFrame.LookVector * 5
	local verticalOffset = Vector3.new(200, 600, -1300)
	local targetCFrame = hrp.CFrame + forwardOffset + verticalOffset
	local modelCFrame = model:GetModelCFrame()
	local moveOffset = targetCFrame.Position - modelCFrame.Position
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CFrame = part.CFrame + moveOffset
		end
	end
	local ceilings = findAllCeilings(workspace)
	for _, ceiling in ipairs(ceilings) do
		ceiling.Parent = model
	end
	local moveThings = model:FindFirstChild("MoveThings", true)
	if moveThings then
		RunService.Heartbeat:Connect(function(deltaTime)
			for _, part in ipairs(moveThings:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CFrame = part.CFrame * CFrame.Angles(0, math.rad(20) * deltaTime, 0)
				end
			end
		end)
	end
	local heads = {"hey1", "hey2", "hey3"}
	local headParts = {}
	for _, name in ipairs(heads) do
		local head = model:FindFirstChild(name, true)
		if head and head:IsA("BasePart") then
			table.insert(headParts, head)
		end
	end
	if #headParts > 0 then
		RunService.Heartbeat:Connect(function(deltaTime)
			for _, head in ipairs(headParts) do
				local angleY = math.sin(tick() * math.random(1, 3)) * math.rad(15)
				local angleX = math.sin(tick() * math.random(2, 4)) * math.rad(10)
				head.CFrame = head.CFrame * CFrame.Angles(angleX * deltaTime, angleY * deltaTime, 0)
			end
		end)
	end
end

if UserInputService.TouchEnabled then
	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Parent = PlayerGui

	local TextButton = Instance.new("TextButton")
	TextButton.Size = UDim2.new(0, 80, 0, 30) 
	TextButton.Position = UDim2.new(1, -90, 0.5, -15)
	TextButton.AnchorPoint = Vector2.new(0, 0.5) 
	TextButton.Text = "suck me"
	TextButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	TextButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	TextButton.Parent = ScreenGui

	TextButton.MouseButton1Click:Connect(function()
	end)
end

