script.Parent.MouseEnter:Connect(function()
	script.Parent.rename.Visible = true
	script.Parent.Parent.BackgroundTransparency = .8
end)

script.Parent.MouseLeave:Connect(function()
	script.Parent.rename.Visible = false
	script.Parent.Parent.BackgroundTransparency = 1
end)