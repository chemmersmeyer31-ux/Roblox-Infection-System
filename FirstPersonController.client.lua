-- FIRST PERSON CONTROLLER
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.
-- Press V to toggle between first person and third person.
-- Press LeftAlt to toggle between a locked mouse and an unlocked mouse.
-- The small dot replaces the normal Roblox mouse icon in both camera modes.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local TOGGLE_KEY = Enum.KeyCode.LeftAlt
local CAMERA_TOGGLE_KEY = Enum.KeyCode.V
local DOT_SIZE = 5

local isFirstPerson = true

local function applyCameraMode()
	if isFirstPerson then
		player.CameraMode = Enum.CameraMode.LockFirstPerson
		player.CameraMinZoomDistance = 0.5
		player.CameraMaxZoomDistance = 0.5
	else
		player.CameraMode = Enum.CameraMode.Classic
		player.CameraMinZoomDistance = 5
		player.CameraMaxZoomDistance = 12
	end
end

applyCameraMode()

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

local characterParts = {}
local characterConnection

local function makeBodyVisible(character)
	characterParts = {}

	if characterConnection then
		characterConnection:Disconnect()
		characterConnection = nil
	end

	local function registerPart(instance)
		if not instance:IsA("BasePart") then
			return
		end

		table.insert(characterParts, instance)
	end

	for _, descendant in ipairs(character:GetDescendants()) do
		registerPart(descendant)
	end

	characterConnection = character.DescendantAdded:Connect(registerPart)
end

-- Roblox's default first-person camera can change LocalTransparencyModifier
-- during its camera update. Apply our visibility settings immediately after it.
RunService:BindToRenderStep(
	"KeepFirstPersonBodyVisible",
	Enum.RenderPriority.Camera.Value + 1,
	function()
		for index = #characterParts, 1, -1 do
			local part = characterParts[index]

			if not part.Parent then
				table.remove(characterParts, index)
			elseif isFirstPerson and (part.Name == "Head" or part.Parent:IsA("Accessory")) then
				part.LocalTransparencyModifier = 1
			else
				part.LocalTransparencyModifier = 0
			end
		end
	end
)

local function onCharacterAdded(character)
	mouseUnlocked = false
	isFirstPerson = true
	applyCameraMode()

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
	elseif input.KeyCode == CAMERA_TOGGLE_KEY then
		isFirstPerson = not isFirstPerson
		applyCameraMode()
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
