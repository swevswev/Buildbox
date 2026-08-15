--[[
🎨 Color Picker Module by Brambes230605
📅 December 17th, 2024

📚 More info and documentation: https://devforum.roblox.com/t/2772473

-- || Constructor || --
ColorPickerModule.new(): colorPicker
	Constructor to create a new ColorPicker object.

--|| Events ||--
ColorPicker.Opened
	Fires when the color picker is opened.

ColorPicker.Closed
	Fires when the color picker is closed.
	Parameters:
		- canceled (boolean): returns true if the colorpicker was closed using the cancel button or the :Cancel() method.

ColorPicker.Changed
	Fires when the color selection changes.
	Parameters:
		- updatedColor (Color3): The color it was changed to.

--|| Methods ||--
ColorPicker:Start()
	Opens the color picker.
	
ColorPicker:Cancel()
	Closes the color picker.
	
ColorPicker:SetColor(color: Color3)
	Sets the color of the color picker.
	
ColorPicker:GetColor(): Color3
	Returns the current color of the color picker
	
ColorPicker:Destroy()
	Destroys the color picker.
]]

export type ColorPicker = {
	currentColor: Color3,
	active: boolean,
	Opened: RBXScriptSignal,
	Closed: RBXScriptSignal,
	Changed: RBXScriptSignal,
	SetColor: (self: ColorPicker, color: Color3) -> (),
	GetColor: (self: ColorPicker) -> Color3,
	Start: (self: ColorPicker) -> (),
	Cancel: (self: ColorPicker) -> (),
	Destroy: (self: ColorPicker) -> (),
}

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ColorPicker"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

print("POOPY!")

function updateColor(self, arg1: Color3 | number, arg2: number?, arg3: number?)
	
	if typeof(arg1) == "Color3" then
		self.hue, self.sat, self.val = arg1:ToHSV()
		self.currentColor = arg1
	elseif arg1 and arg2 and arg3 then
		self.hue = arg1 :: number
		self.sat = arg2 --or 0
		self.val = arg3 --or 0
		self.currentColor = Color3.fromHSV(self.hue, self.sat, self.val)
	end

	if self.components and self.count > 0 then
		for component, _ in pairs(self.components) do
			if component.ClassName == "Model" then
				for _, subcomponent in ipairs(component:GetChildren()) do
					subcomponent[self.propertyName] = self.currentColor
				end
			else
				component[self.propertyName] = self.currentColor
			end
		end
	end
	
	self.previewColor.BackgroundColor3 = self.currentColor
	
	local function updateTextBoxNumber(textBox: TextBox, value: number | string, multiplier: number?)
		local text: string
		if typeof(value) == "number" and multiplier then
			text = tostring(math.round(value * multiplier))
		else
			text = value :: string
		end
		textBox.Text = text
		textBox.PlaceholderText = text
	end

	updateTextBoxNumber(self.textBoxNumber.Hue, self.hue, 359)
	updateTextBoxNumber(self.textBoxNumber.Saturation, self.sat, 255)
	updateTextBoxNumber(self.textBoxNumber.Value, self.val, 255)

	updateTextBoxNumber(self.textBoxNumber.Red, self.currentColor.R, 255)
	updateTextBoxNumber(self.textBoxNumber.Green, self.currentColor.G, 255)
	updateTextBoxNumber(self.textBoxNumber.Blue, self.currentColor.B, 255)
	
	local hex = self.currentColor:ToHex()
	updateTextBoxNumber(self.textBoxNumber.HTML, hex)
	
	self.valUiGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromHSV(self.hue, self.sat, 1))
	})
	self.valueCursor.Position = UDim2.fromScale(0, 1 - self.val)
	self.colorCursor.Position = UDim2.fromScale(1 - self.hue, 1 - self.sat)
	
	self._Changed:Fire(self.currentColor)
end


local function cancelColorPicker(self)
	
	self.frame.Visible = false
	self.active = false
	
	self.currentColor = self.startColor
	if self.count > 0 then
		for component, _ in ipairs(self.components) do
			if component.ClassName == "Model" then
				for _, subcomponent in ipairs(component:GetChildren()) do
					subcomponent.Color = self.currentColor
				end
			else
				component.Color = self.currentColor
			end
		end
	end
	
	updateColor(self, self.startColor)
	self._Changed:Fire(self.startColor)
	self._Closed:Fire(true)
	self.startColor = nil
end

local function connectEvents(self)
	
	local function Update()
		local absoluteColorPos: Vector2 = self.colorButton.AbsolutePosition
		local absoluteColorSize: Vector2 = self.colorButton.AbsoluteSize
		self.min_x = absoluteColorPos.X
		self.max_x = absoluteColorPos.X + absoluteColorSize.X
		self.min_y = absoluteColorPos.Y + GuiService.TopbarInset.Height
		self.max_y = absoluteColorPos.Y + absoluteColorSize.Y + GuiService.TopbarInset.Height
	end

	self.colorButton:GetPropertyChangedSignal("AbsolutePosition"):Connect(Update)
	self.colorButton:GetPropertyChangedSignal("AbsoluteSize"):Connect(Update)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(Update)

	self.colorButton.MouseButton1Down:Connect(function()

		while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and self.active do
			
			local mousePos = UserInputService:GetMouseLocation()

			local percent_x = 1 - math.clamp((mousePos.X - self.min_x) / (self.max_x - self.min_x), 0, 1)
			local percent_y = 1 - math.clamp((mousePos.Y - self.min_y) / (self.max_y - self.min_y), 0, 1)
			
			self.hue = percent_x
			self.sat = percent_y
			
			updateColor(self, self.hue, self.sat, self.val)
			task.wait()
		end
	end)
	
	local function dragValue()
		while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and self.active do
			
			local mousePos = UserInputService:GetMouseLocation()
			
			local percent = 1 - math.clamp((mousePos.Y - self.min_y) / (self.max_y - self.min_y), 0, 1)
			self.val = percent
			
			updateColor(self, self.hue, self.sat, self.val)
			task.wait()
		end
	end

	self.valueButton.MouseButton1Down:Connect(dragValue)
	self.valueCursor.TextButton.MouseButton1Down:Connect(dragValue)

	self.okButton.Activated:Connect(function()
		self.frame.Visible = false
		self.active = false
		self._Closed:Fire(false)
		game.ReplicatedStorage["Customization System"].update:Fire(self.propertyFrame, "Color3", self.currentColor)
	end)
	
	self.saveButton.Activated:Connect(function()
		table.insert(self.savedColors, 1, tostring(self.currentColor))
		table.remove(self.savedColors, #self.savedColors)
		
		print(self.savedColors)
		
		for i, color in ipairs(self.savedColors) do
			local color3Color = Color3.new(1,1,1)
			if color and color ~= "" then
				color3Color = stringToColor3(color)
			end
			local button = self.savedColorsFrame[i]
			print(button)
			
			button.BackgroundColor3 = color3Color
		end
		
		game.ReplicatedStorage["Customization System"].updateSavedColors:FireServer(self.savedColors)
	end)
	
	self.cancelButton.Activated:Connect(function()
		cancelColorPicker(self)
	end)
	
	local function ProcessText(enterPressed: boolean, number: string): number?
		local newNumber = tonumber(number)
		if not newNumber then
			updateColor(self, self.currentColor)
			return nil
		end
		return newNumber
	end
	
	self.textBoxNumber.Red.FocusLost:Connect(function(enterPressed: boolean)
		local r = ProcessText(enterPressed, self.textBoxNumber.Red.Text)
		if not r then return end
		r = math.clamp(r, 0, 255) / 255
		local g, b = self.currentColor.G, self.currentColor.B
		updateColor(self, Color3.new(r, g, b))
	end)
	
	self.textBoxNumber.Green.FocusLost:Connect(function(enterPressed: boolean)
		local g = ProcessText(enterPressed, self.textBoxNumber.Green.Text)
		if not g then return end
		g = math.clamp(g, 0, 255) / 255
		local r, b = self.currentColor.R, self.currentColor.B
		updateColor(self, Color3.new(r, g, b))
	end)
	
	self.textBoxNumber.Blue.FocusLost:Connect(function(enterPressed: boolean)
		local b = ProcessText(enterPressed, self.textBoxNumber.Blue.Text)
		if not b then return end
		b = math.clamp(b, 0, 255) / 255
		local r, g = self.currentColor.R, self.currentColor.G
		updateColor(self, Color3.new(r, g, b))
	end)
	
	self.textBoxNumber.Hue.FocusLost:Connect(function(enterPressed: boolean)
		local hue = ProcessText(enterPressed, self.textBoxNumber.Hue.Text)
		if not hue then return end
		self.hue = math.clamp(hue, 0, 359) / 359
		updateColor(self, self.hue, self.sat, self.val)
	end)
	
	self.textBoxNumber.Saturation.FocusLost:Connect(function(enterPressed: boolean)
		local sat = ProcessText(enterPressed, self.textBoxNumber.Saturation.Text)
		if not sat then return end
		self.sat = math.clamp(sat, 0, 255) / 255
		updateColor(self, self.hue, self.sat, self.val)
	end)
	
	self.textBoxNumber.Value.FocusLost:Connect(function(enterPressed: boolean)
		local val = ProcessText(enterPressed, self.textBoxNumber.Value.Text)
		if not val then return end
		self.val = math.clamp(val, 0, 255) / 255
		updateColor(self, self.hue, self.sat, self.val)
	end)
	
	self.textBoxNumber.HTML.FocusLost:Connect(function()
		local success, result = pcall(function()
			return Color3.fromHex(string.gsub(self.textBoxNumber.HTML.Text, "#", ""))
		end)
		if success then
			updateColor(self, result)
		else
			updateColor(self, self.currentColor)
		end
	end)
end

local ColorPicker = {}
ColorPicker.__index = ColorPicker

local draggableModule = require(game.ReplicatedStorage.Modules.DraggableObject)

function stringToColor3(color)
	local Split = string.split(tostring(color, ","))
	return Color3.new(Split[1], Split[2], Split[3])
end

function ColorPicker.new(colors): ColorPicker
	local self = setmetatable({}, ColorPicker)
	
	
	self.startColor = nil
	self.components = nil
	self.propertyFrame = nil
	self.propertyName = nil
	
	self.currentColor = Color3.new(1, 1, 1)
	self.active = false
	
	self._Opened = Instance.new("BindableEvent")
	self._Closed = Instance.new("BindableEvent")
	self._Changed = Instance.new("BindableEvent")
	
	self.Opened = self._Opened.Event
	self.Closed = self._Closed.Event
	self.Changed = self._Changed.Event
	
	self.hue, self.sat, self.val = self.currentColor:ToHSV()
	
	self.frame = script.Main:Clone()
	
	local draggableObj = draggableModule.new(self.frame)
	draggableObj:Enable()
	
	self.frame.Name = tostring(#screenGui:GetChildren()+1)
	self.frame.Parent = screenGui
	self.sliders = self.frame.Sliders
	self.numeric = self.frame.Numeric
	
	self.previewColor = self.numeric.Preview
	self.okButton = self.numeric.Ok
	self.saveButton = self.numeric.Save
	self.cancelButton = self.numeric.Cancel
	self.textBoxNumber = self.numeric.TextBox
	self.colorButton = self.sliders.Color.Button
	self.colorCursor = self.sliders.Color.White.Cursor
	self.valueButton = self.sliders.Value.Button
	self.valueCursor = self.sliders.Value.Cursor
	self.valUiGradient = self.sliders.Value.UIGradient
	
	
	updateColor(self, self.currentColor)
	
	print("update color works", colors)
	
	self.savedColorsFrame = self.frame.savedColors
	self.savedColors = colors
	
	for i, color in ipairs(colors) do
		local color3Color = Color3.new(1,1,1)
		if color and color ~= "" then
			color3Color = stringToColor3(color)
		end
		local button = self.savedColorsFrame[i]
		button.BackgroundColor3 = color3Color
		
		button.Activated:Connect(function()
			local col = self.savedColors[i]
			if col and col ~= "" then
				self:SetColor(stringToColor3(self.savedColors[i]))
			end
		end)
	end
	
	connectEvents(self)
	
	return self
end

function ColorPicker:SetColor(color: Color3)
	if not color then
		error("Argument 1 missing or nil", 2)
	elseif color and typeof(color) ~= "Color3" then
		error("Color3 expected got " .. typeof(color), 2)
	elseif color then
		self.hue, self.sat, self.val = color:ToHSV()
		updateColor(self, self.hue, self.sat, self.val)
	end
end

function ColorPicker:GetColor()
	return self.currentColor
end

function getProperty(component, propertyName)
	print(component, propertyName)
	if component.ClassName == "Model" then
		return component:GetChildren()[1][propertyName]
	else
		return component[propertyName]
	end
end

function ColorPicker:Start(componentList, frame, propertyName, count)
	if self.active then return end
	
	self.components = componentList
	print(self.components)
	
	self.propertyFrame = frame
	self.propertyName = propertyName
	self.startColor = Color3.new(1,1,1)
	self.count = count
	
	if self.count > 0 then
		local k,v = next(componentList)
		
		self.startColor = getProperty(k, propertyName)
	end
	
	self.hue, self.sat, self.val = self.startColor:ToHSV()
	updateColor(self, self.hue, self.sat, self.val)
	
	
	self.frame.Visible = true
	self.active = true
	self._Opened:Fire()
end

function ColorPicker:Cancel()
	if not self.active then return end
	cancelColorPicker(self)
end

function ColorPicker:Destroy()
	self.active = false
	self._Changed:Destroy()
	self._Opened:Destroy()
	self._Closed:Destroy()
	self.frame:Destroy()
	setmetatable(self, nil)
end

return ColorPicker
