--Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--Only controllers registered here are available to use. The module is held as a reference and
--required on first use, so controllers can depend on each other without a require cycle
local ControllerRegistry = {
	["Action"] = ReplicatedStorage.Controllers.ActionController,
	["EditLog"] = ReplicatedStorage.Controllers.EditLogController,
	["TestCommand"] = ReplicatedStorage.Controllers.TestCommandController,
}

return ControllerRegistry
