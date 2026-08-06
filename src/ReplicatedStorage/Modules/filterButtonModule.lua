local filterButtonModule = {}

function filterButtonModule.init(name)
	game.ReplicatedStorage["Building System"].Display.filter:Fire(name)
end

return filterButtonModule
