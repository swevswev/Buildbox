local propButtonModule = require(game.ReplicatedStorage:WaitForChild("Modules"):WaitForChild("propButtonModule"))

script.Parent.MouseButton1Up:Connect(function()
	propButtonModule.selected(script.Parent:GetAttribute("propName"), script.Parent:GetAttribute("propType"))
end)

