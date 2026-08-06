local propButtonModule = {}
	
function propButtonModule.selected(propName, propType)
	game.ReplicatedStorage["Building System"].Placement.togglePlacement:Fire(propName, propType)
end
	
return propButtonModule
