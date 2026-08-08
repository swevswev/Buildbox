--!nonstrict
local module = {}

local pi    = math.pi
local abs   = math.abs
local clamp = math.clamp
local exp   = math.exp
local rad   = math.rad
local sign  = math.sign
local sqrt  = math.sqrt
local tan   = math.tan

local Tween = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Settings = UserSettings()
local GameSettings = Settings.GameSettings

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local mobileButtons = script:WaitForChild("Mobile Buttons")
local mobileFreecamUi = LocalPlayer.PlayerGui:FindFirstChild("Mobile Freecam") or Instance.new("ScreenGui")
mobileFreecamUi.Name = "Mobile Freecam"
mobileFreecamUi.Enabled = false
mobileFreecamUi.Parent = LocalPlayer.PlayerGui
local mobileSlowButton = mobileFreecamUi:FindFirstChild("Slow") or mobileButtons.Slow:Clone()
mobileSlowButton.Parent = mobileFreecamUi
local jumpButtonDown = false
if UserInputService.TouchEnabled then
	local jumpButton = LocalPlayer.PlayerGui:WaitForChild("TouchGui").TouchControlFrame.JumpButton
	jumpButton.MouseButton1Down:Connect(function()
		jumpButtonDown = true
	end)
	jumpButton.MouseButton1Up:Connect(function()
		jumpButtonDown = false
	end)
end

mobileSlowButton.MouseButton1Down:Connect(function()
	mobileSlowButtonPressed = true
end)
mobileSlowButton.MouseButton1Up:Connect(function()
	mobileSlowButtonPressed = false
end)

local PlayerModule = require(LocalPlayer.PlayerScripts.PlayerModule)

local Camera = Workspace.CurrentCamera
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	local newCamera = Workspace.CurrentCamera
	if newCamera then
		Camera = newCamera
	end
end)

local FFlagUserExitFreecamBreaksWithShiftlock
do
	local success, result = pcall(function()
		return UserSettings():IsUserFeatureEnabled("UserExitFreecamBreaksWithShiftlock")
	end)
	FFlagUserExitFreecamBreaksWithShiftlock = success and result
end

local FFlagUserShowGuiHideToggles
do
	local success, result = pcall(function()
		return UserSettings():IsUserFeatureEnabled("UserShowGuiHideToggles")
	end)
	FFlagUserShowGuiHideToggles = success and result
end

------------------------------------------------------------------------

local FREECAM_ENABLED_ATTRIBUTE_NAME = "FreecamEnabled"
local TOGGLE_INPUT_PRIORITY = Enum.ContextActionPriority.Low.Value
local INPUT_PRIORITY = Enum.ContextActionPriority.High.Value

local NAV_GAIN = Vector3.new(1, 1, 1)*64
local PAN_GAIN = Vector2.new(0.75, 1)*1

local PITCH_LIMIT = rad(90)

local VEL_STIFFNESS = 4
local PAN_STIFFNESS = 5

local NAV_GAMEPAD_SPEED  = Vector3.new(.5, .5, .5)
local NAV_KEYBOARD_SPEED = Vector3.new(.5, .5, .5)

------------------------------------------------------------------------

local Spring = {} do
	Spring.__index = Spring

	function Spring.new(freq, pos)
		local self = setmetatable({}, Spring)
		self.f = freq
		self.p = pos
		self.v = pos*0
		return self
	end

	function Spring:Update(dt, goal)
		local f = self.f*2*pi
		local p0 = self.p
		local v0 = self.v

		local offset = goal - p0
		local decay = exp(-f*dt)

		local p1 = goal + (v0*dt - offset*(f*dt + 1))*decay
		local v1 = (f*dt*(offset*f - v0) + v0)*decay

		self.p = p1
		self.v = v1

		return p1
	end

	function Spring:Reset(pos)
		self.p = pos
		self.v = pos*0
	end
end

------------------------------------------------------------------------

local cameraPos = Vector3.new()
local cameraRot = Vector2.new()
local cameraFov = 0

local velSpring = Spring.new(VEL_STIFFNESS, Vector3.new())
local panSpring = Spring.new(PAN_STIFFNESS, Vector2.new())

------------------------------------------------------------------------

local Input = {} do
	local thumbstickCurve do
		local K_CURVATURE = 2.0
		local K_DEADZONE = 0.15

		local function fCurve(x)
			return (exp(K_CURVATURE*x) - 1)/(exp(K_CURVATURE) - 1)
		end

		local function fDeadzone(x)
			return fCurve((x - K_DEADZONE)/(1 - K_DEADZONE))
		end

		function thumbstickCurve(x)
			return sign(x)*clamp(fDeadzone(abs(x)), 0, 1)
		end
	end

	local gamepad = {
		ButtonL3 = 0,
		ButtonL2 = 0,
		ButtonR2 = 0,
		Thumbstick1 = Vector2.new(),
		Thumbstick2 = Vector2.new(),
	}

	local keyboard = {
		W = 0,
		A = 0,
		S = 0,
		D = 0,
		E = 0,
		Q = 0,
		LeftShift = 0,
		RightShift = 0,
	}

	local mouse = {
		Delta = Vector2.new(),
	}

	local PAN_MOUSE_SPEED    = Vector2.new(1, 1)*(pi/64)
	local PAN_GAMEPAD_SPEED  = Vector2.new(0.6, 0.6)
	local FOV_WHEEL_SPEED    = 1.0
	local FOV_GAMEPAD_SPEED  = 0.25
	local NAV_ADJ_SPEED      = 0.75
	local NAV_SHIFT_MUL      = 0.25

	local navSpeed = 1

	function Input.Vel(dt)

		local kGamepad = Vector3.new(
			thumbstickCurve(gamepad.Thumbstick1.X),
			thumbstickCurve(gamepad.ButtonR2) - thumbstickCurve(gamepad.ButtonL2),
			thumbstickCurve(-gamepad.Thumbstick1.Y)
		)*NAV_GAMEPAD_SPEED

		local kKeyboard = Vector3.new(
			keyboard.D - keyboard.A,
			keyboard.E - keyboard.Q,
			keyboard.S - keyboard.W
		)*NAV_KEYBOARD_SPEED

		local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or gamepad.ButtonL3 > 0 or mobileSlowButtonPressed
		
		local touchInput = Vector3.new()
		if UserInputService.TouchEnabled then
			mobileFreecamUi.Enabled = true
			touchInput = PlayerModule:GetControls():GetMoveVector().Unit*NAV_GAMEPAD_SPEED
			if touchInput ~= touchInput then
				touchInput = Vector3.new()
			end
		else
			mobileFreecamUi.Enabled = false
		end

		return (kGamepad + kKeyboard + touchInput)*(navSpeed*(shift and NAV_SHIFT_MUL or 1))
	end

	function Input.Pan(dt)
		local kGamepad = Vector2.new(
			thumbstickCurve(gamepad.Thumbstick2.Y),
			thumbstickCurve(-gamepad.Thumbstick2.X)
		) * dt * PAN_GAMEPAD_SPEED * 60
		local kMouse = (mouse.Delta * dt * PAN_MOUSE_SPEED * 60) * 6
		mouse.Delta = Vector2.new()
		return (kGamepad + kMouse)
	end

	function Input.VerticalMovement()
		local verticalMovement = 0

		if keyboard.E > 0 or gamepad.ButtonL2 > 0 or jumpButtonDown then
			verticalMovement = 1
		elseif keyboard.Q > 0 or gamepad.ButtonR2 > 0 then
			verticalMovement = -1
		end

		return verticalMovement
	end

	do
		local function Keypress(action, state, input)
			keyboard[input.KeyCode.Name] = state == Enum.UserInputState.Begin and 1 or 0
			return Enum.ContextActionResult.Sink
		end

		local function GpButton(action, state, input)
			gamepad[input.KeyCode.Name] = state == Enum.UserInputState.Begin and 1 or 0
			return Enum.ContextActionResult.Sink
		end

		local function MousePan(action, state, input)
			local delta = input.Delta
			mouse.Delta = Vector2.new(-delta.y, -delta.x)
			return Enum.ContextActionResult.Sink
		end

		local function Thumb(action, state, input)
			gamepad[input.KeyCode.Name] = input.Position
			return Enum.ContextActionResult.Sink
		end

		local function Trigger(action, state, input)
			gamepad[input.KeyCode.Name] = input.Position.z
			return Enum.ContextActionResult.Sink
		end

		local function MouseWheel(action, state, input)
			mouse[input.UserInputType.Name] = -input.Position.z
			return Enum.ContextActionResult.Sink
		end

		local function Zero(t)
			for k, v in pairs(t) do
				t[k] = v*0
			end
		end

		function Input.StartCapture()
			ContextActionService:BindActionAtPriority("FreecamKeyboard", Keypress, false, INPUT_PRIORITY,
				Enum.KeyCode.W,
				Enum.KeyCode.A,
				Enum.KeyCode.S,
				Enum.KeyCode.D,
				Enum.KeyCode.Up, Enum.KeyCode.Down
			)
			ContextActionService:BindActionAtPriority("FreecamMousePan",          MousePan,   false, INPUT_PRIORITY, Enum.UserInputType.MouseMovement,Enum.UserInputType.Touch)
			ContextActionService:BindActionAtPriority("FreecamGamepadButton",     GpButton,   false, INPUT_PRIORITY, Enum.KeyCode.ButtonL3, Enum.KeyCode.ButtonR3)
			ContextActionService:BindActionAtPriority("FreecamGamepadTrigger",    Trigger,    false, INPUT_PRIORITY, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonL2)
			ContextActionService:BindActionAtPriority("FreecamGamepadThumbstick", Thumb,      false, INPUT_PRIORITY, Enum.KeyCode.Thumbstick1, Enum.KeyCode.Thumbstick2)
		end

		function Input.StopCapture()
			navSpeed = 1
			Zero(gamepad)
			Zero(keyboard)
			Zero(mouse)
			ContextActionService:UnbindAction("FreecamKeyboard")
			ContextActionService:UnbindAction("FreecamMousePan")
			ContextActionService:UnbindAction("FreecamMouseWheel")
			ContextActionService:UnbindAction("FreecamGamepadButton")
			ContextActionService:UnbindAction("FreecamGamepadTrigger")
			ContextActionService:UnbindAction("FreecamGamepadThumbstick")
		end
	end
end

------------------------------------------------------------------------

local effectOffset = CFrame.new()

local function StepFreecam(dt)
	local vel = velSpring:Update(dt, Input.Vel(dt))
	local pan = panSpring:Update(dt, Input.Pan(dt))

	local rotationSpeedFactor = 0.02

	cameraRot += pan * rotationSpeedFactor
	cameraRot = Vector2.new(clamp(cameraRot.x, -PITCH_LIMIT, PITCH_LIMIT), cameraRot.y % (2 * pi))

	local cameraCFrame = CFrame.new(cameraPos) * CFrame.fromOrientation(cameraRot.x, cameraRot.y, 0)

	local forward = cameraCFrame.LookVector
	local right = cameraCFrame.RightVector
	local up = Vector3.new(0, 1, 0)

	cameraPos += (forward * -vel.Z + right * vel.X) * NAV_GAIN *dt

	cameraPos += up * Input.VerticalMovement() * (NAV_GAIN/3) * dt

	Camera.CFrame = cameraCFrame * effectOffset

	Camera.Focus = CFrame.new(cameraCFrame.Position + forward)
end

local function CheckMouseLockAvailability()
	local devAllowsMouseLock = Players.LocalPlayer.DevEnableMouseLock
	local devMovementModeIsScriptable = Players.LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.Scriptable
	local userHasMouseLockModeEnabled = GameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch
	local userHasClickToMoveEnabled =  GameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove
	local MouseLockAvailable = devAllowsMouseLock and userHasMouseLockModeEnabled and not userHasClickToMoveEnabled and not devMovementModeIsScriptable

	return MouseLockAvailable
end

------------------------------------------------------------------------

local PlayerState = {} do
	local mouseBehavior
	local mouseIconEnabled
	local cameraType
	local cameraFocus
	local cameraCFrame
	local cameraFieldOfView
	local screenGuis = {}
	local coreGuis = {
		Backpack = true,
		Chat = true,
		Health = true,
		PlayerList = true,
	}
	local setCores = {
		BadgesNotificationsActive = true,
		PointsNotificationsActive = true,
	}

	-- Save state and set up for freecam
	function PlayerState.Push()

		cameraFieldOfView = Camera.FieldOfView
		Camera.FieldOfView = 70

		cameraType = Camera.CameraType
		Camera.CameraType = Enum.CameraType.Custom

		cameraCFrame = Camera.CFrame
		cameraFocus = Camera.Focus

		if FFlagUserExitFreecamBreaksWithShiftlock and CheckMouseLockAvailability() then
			mouseBehavior = Enum.MouseBehavior.Default
		else
			mouseBehavior = UserInputService.MouseBehavior
		end
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end

	-- Restore state
	function PlayerState.Pop()
		Camera.FieldOfView = (cameraFieldOfView or Camera.FieldOfView)
		cameraFieldOfView = nil

		Camera.CameraType = (cameraType or Enum.CameraType.Custom)
		cameraType = nil

		Camera.CFrame = (cameraCFrame or Camera.CFrame)
		cameraCFrame = nil

		Camera.Focus = (cameraFocus or Camera.Focus)

		UserInputService.MouseBehavior = (mouseBehavior or Enum.MouseBehavior.Default)
		mouseBehavior = nil
	end
end

local function lerp(a, b, t)
	return a + (b - a) * t
end

local baseFOV = 70
local initialWobbleAmplitude = 7 -- starting amplitude of the wobble effect.
local initialWobbleSpeed = 8 -- starting speed of the wobble effect.
local wobbleDuration = 3 -- how long the wobble effect is.
local dampingFactor = 2 -- the rate that the wobble slows down.
local returningToBaseFOV = false
local startTime = nil

local warpTweenInfo = TweenInfo.new(0.8,Enum.EasingStyle.Sine)

local function onCamStart()
	
	local cameraGui = LocalPlayer.PlayerGui:FindFirstChild("FreeCam Warp Ui") or Instance.new("ScreenGui")
	cameraGui.Name = 'FreeCam Warp Ui'
	cameraGui.Parent = LocalPlayer.PlayerGui
	
	local screenBlur = game.Lighting:FindFirstChild("FreeCam Warp Blur") or Instance.new("BlurEffect")
	screenBlur.Name = 'FreeCam Warp Blur'
	screenBlur.Size = 8
	screenBlur.Enabled = true
	screenBlur.Parent = game.Lighting
	
	local imageFrame = Instance.new("ImageLabel")
	imageFrame.Image = "rbxassetid://128873538665462"
	imageFrame.AnchorPoint = Vector2.new(0.5,0.5)
	imageFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	imageFrame.BackgroundTransparency = 1
	imageFrame.Size = UDim2.new(0.6, 0, 0.6, 0)
	imageFrame.ImageTransparency = 0.82
	imageFrame.Visible = true
	imageFrame.Parent = cameraGui
	
	Tween:Create(imageFrame,warpTweenInfo,{Size = UDim2.new(4,0,4,0)}):Play()
	Tween:Create(imageFrame,warpTweenInfo,{ImageTransparency = 1}):Play()
	Tween:Create(screenBlur,warpTweenInfo,{Size = 0}):Play()
	
	task.delay(warpTweenInfo.Time,function()
		if imageFrame then
			imageFrame:Destroy()
		end
	end)
	
	startTime = tick()
end

RunService.RenderStepped:Connect(function(deltaTime)
	if startTime == nil then return end
	local elapsed = tick() - startTime
	if elapsed < wobbleDuration then
		local wobbleAmplitude = initialWobbleAmplitude * math.exp(-elapsed / dampingFactor)
		local wobbleSpeed = initialWobbleSpeed * math.exp(-elapsed / dampingFactor)
		local wobble = math.sin(elapsed * wobbleSpeed) * wobbleAmplitude
		Camera.FieldOfView = baseFOV + wobble
	else
		if not returningToBaseFOV then
			returningToBaseFOV = true
		end
		Camera.FieldOfView = lerp(Camera.FieldOfView, baseFOV, deltaTime*0.1*60)
		if Camera.FieldOfView >= baseFOV-0.3 then startTime = nil end
	end
end)

--[[
	Allows the player to freeroam with their camera. <br> <strong>DisablePush: </strong> Prevents the push function from calling, may fix issues with camera rotating weirdly when starting the function. <br> <strong>DisableEffects: </strong> option to not display the onscreen effects when entering freecam.
]]
function module:StartFreecam(DisablePush:boolean?,DisableEffects:boolean?)
	
	if FFlagUserShowGuiHideToggles then
		script:SetAttribute(FREECAM_ENABLED_ATTRIBUTE_NAME, true)
	end

	local cameraCFrame = Camera.CFrame
	cameraRot = Vector2.new(cameraCFrame:toEulerAnglesYXZ())
	cameraPos = cameraCFrame.p
	cameraFov = Camera.FieldOfView
	
	LocalPlayer.Character.PrimaryPart.Anchored = true

	velSpring:Reset(Vector3.new())
	panSpring:Reset(Vector2.new())
	
	if not DisablePush then
		PlayerState.Push()
	end
	RunService:BindToRenderStep("Freecam", Enum.RenderPriority.Camera.Value, StepFreecam)
	Input.StartCapture()
	
	if not DisableEffects then
		onCamStart()
	end
end

--[[
	Disabled the freeroam and brings the camera back to the character. <br> <strong>DisablePop: </strong> Prevents the pop function from calling, Doesnt do much.. but the option is here.
]]
function module:StopFreecam(DisablePop:boolean?)
	if FFlagUserShowGuiHideToggles then
		script:SetAttribute(FREECAM_ENABLED_ATTRIBUTE_NAME, false)
	end
	
	LocalPlayer.Character.PrimaryPart.Anchored = false
	mobileSlowButtonPressed = false
	mobileFreecamUi.Enabled = false
	jumpButtonDown = false

	Input.StopCapture()
	RunService:UnbindFromRenderStep("Freecam")
	if not DisablePop then
		PlayerState.Pop()
	end
end

--[[
	Changes how fast the camera moves (not rotation). <br> <strong>Speed: </strong> The number at how fast the camera moves, or leave blank/nil to reset back to the default.
]]
function module:SetFreeCamSpeed(Speed:number?|nil)
	if Speed then
		NAV_GAMEPAD_SPEED  = Vector3.new(Speed, Speed, Speed)
		NAV_KEYBOARD_SPEED = Vector3.new(Speed, Speed, Speed)
	else
		NAV_GAMEPAD_SPEED  = Vector3.new(1, 1, 1)
		NAV_KEYBOARD_SPEED = Vector3.new(1, 1, 1)
	end
end

------------------------------------------------------------------------

return module