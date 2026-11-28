-- FIRST PERSON CONTROLLER
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.
-- Current behavior: first person is always forced (there is no lobby yet).
-- Press LeftAlt to toggle between a locked mouse and an unlocked mouse.
-- The small dot replaces the normal Roblox mouse icon in both modes.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local TOGGLE_KEY = Enum.KeyCode.LeftAlt
local DOT_SIZE = 5

-- Keep the camera in first person for the current prototype.
player.CameraMode = Enum.CameraMode.LockFirstPerson
player.CameraMinZoomDistance = 0.5
player.CameraMaxZoomDistance = 0.5

local mouseUnlocked = false

-- Build a minimal custom dot cursor.
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CustomDotCursor"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 1000
screenGui.Parent = player:WaitForChild("PlayerGui")

local dot = Instance.new("Frame")
dot.Name = "Dot"
dot.Size = UDim2.fromOffset(DOT_SIZE, DOT_SIZE)
dot.AnchorPoint = Vector2.new(0.5, 0.5)
dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
dot.BorderSizePixel = 0
dot.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = dot

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(20, 20, 20)
outline.Thickness = 1
outline.Parent = dot

local function applyMouseMode()
	UserInputService.MouseIconEnabled = false

	if mouseUnlocked then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	else
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	end
end

local function makeBodyVisible(character)
	local function updatePart(instance)
		if not instance:IsA("BasePart") then
			return
		end

		-- Keep the head hidden locally so the camera does not sit inside it.
		-- The torso, arms, and legs remain visible for the parasite animations.
		if instance.Name == "Head" then
			instance.LocalTransparencyModifier = 1
		elseif instance.Parent and instance.Parent:IsA("Accessory") then
			-- Avoid hats/accessories filling the first-person camera.
			instance.LocalTransparencyModifier = 1
		else
			instance.LocalTransparencyModifier = 0
		end
	end

	for _, descendant in ipairs(character:GetDescendants()) do
		updatePart(descendant)
	end

	character.DescendantAdded:Connect(function(descendant)
		updatePart(descendant)
	end)
end

local function onCharacterAdded(character)
	mouseUnlocked = false
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	player.CameraMinZoomDistance = 0.5
	player.CameraMaxZoomDistance = 0.5

	makeBodyVisible(character)
	applyMouseMode()
end

if player.Character then
	onCharacterAdded(player.Character)
end

player.CharacterAdded:Connect(onCharacterAdded)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end

	if input.KeyCode == TOGGLE_KEY then
		mouseUnlocked = not mouseUnlocked
		applyMouseMode()
	end
end)

-- Keep the custom dot centered while locked, and make it follow the pointer
-- while unlocked. GetMouseLocation accounts for the Roblox GUI inset because
-- this ScreenGui ignores the inset.
RunService.RenderStepped:Connect(function()
	if mouseUnlocked then
		local mousePosition = UserInputService:GetMouseLocation()
		dot.Position = UDim2.fromOffset(mousePosition.X, mousePosition.Y)
	else
		dot.Position = UDim2.fromScale(0.5, 0.5)
	end
end)

applyMouseMode()
