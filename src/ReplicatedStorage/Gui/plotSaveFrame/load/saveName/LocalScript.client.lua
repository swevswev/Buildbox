local renameButton = script.Parent.Parent:WaitForChild("rename")
renameButton.Position = UDim2.new(0,script.Parent.AbsolutePosition.X - (1.1 * script.Parent.AbsoluteSize.X) + script.Parent.TextBounds.X , script.Parent.Position.Y.Scale, 0)

script.Parent:GetPropertyChangedSignal("Text"):Connect(function()
	local absolutePosition = script.Parent.AbsolutePosition
	local absoluteSize = script.Parent.AbsoluteSize
	local renameButton = script.Parent.Parent.rename
	renameButton.Position = UDim2.new(0,absolutePosition.X - (1.1 * script.Parent.AbsoluteSize.X) + script.Parent.TextBounds.X , script.Parent.Position.Y.Scale, 0)
end)