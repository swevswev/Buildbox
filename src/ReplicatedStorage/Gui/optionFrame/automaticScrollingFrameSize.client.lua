local xSize = script.Parent.Size.X.Scale
local ySize = script.Parent.AbsoluteSize.Y

if ySize > script.Parent.UIListLayout.AbsoluteContentSize.Y then
	script.Parent.Size = UDim2.new(xSize,0,0, script.Parent.UIListLayout.AbsoluteContentSize.Y)
else
	script.Parent.Size = UDim2.new(xSize,0,0, ySize)
	script.Parent.CanvasSize = UDim2.new(0,0,0, script.Parent.UIListLayout.AbsoluteContentSize.Y)
end


script.Parent.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()

	if ySize > script.Parent.UIListLayout.AbsoluteContentSize.Y then
		script.Parent.Size = UDim2.new(xSize,0,0, script.Parent.UIListLayout.AbsoluteContentSize.Y)
	else
		script.Parent.Size = UDim2.new(xSize,0,0, ySize)
		script.Parent.CanvasSize = UDim2.new(0,0,0, script.Parent.UIListLayout.AbsoluteContentSize.Y)
	end
end)
	