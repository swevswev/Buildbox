--Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--Only actions registered here are available to use. The module is held as a reference and
--required on dispatch, so an action can depend on the controller without a require cycle
local ActionRegistry = {
	["Selection"] = ReplicatedStorage.Actions.SelectionAction,
}

return ActionRegistry
