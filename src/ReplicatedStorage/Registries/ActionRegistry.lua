--Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--Only actions registered here are available to use
local ActionRegistry = {
	["Selection"] = require(ReplicatedStorage.Actions.SelectionAction),
}

return ActionRegistry
