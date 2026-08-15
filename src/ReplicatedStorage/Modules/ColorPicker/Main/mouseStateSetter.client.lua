local mouseStateModule = require(game.ReplicatedStorage:WaitForChild("Modules"):WaitForChild("mouseStateModule"))

script.Parent.MouseEnter:Connect(function()
	mouseStateModule.setInFrame(true)
end)

script.Parent.MouseLeave:Connect(function()
	mouseStateModule.setInFrame(false)
end)