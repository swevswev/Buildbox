--Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--Modules
local ActionRegistry = require(ReplicatedStorage.Registries.ActionRegistry)
local EditLogController = require(ReplicatedStorage.Controllers.EditLogController)
local EditLogTypeRegistry = require(ReplicatedStorage.Registries.EditLogTypeRegistry)

--Types
type Entry = EditLogTypeRegistry.Entry

--Vars
local loadedActions = {}

local ActionController = {}

--Requires a registered action the first time it runs and caches it from then on
local function resolve(name: string)
	if loadedActions[name] then
		return loadedActions[name]
	end

	local moduleScript = ActionRegistry[name]
	if not moduleScript then
		return nil
	end

	local action = require(moduleScript) :: any
	loadedActions[name] = action

	return action
end

--Builds the context handed to every action, which grows as more controllers land
local function buildContext()
	return
	{
		player = Players.LocalPlayer,
	}
end

--Returns the name of every registered action, sorted
function ActionController.getNames(): {string}
	local names = {}

	for name in pairs(ActionRegistry) do
		table.insert(names, name)
	end

	table.sort(names)

	return names
end

--Runs a registered action by name and logs the effects it reports
function ActionController.run(name: string, params: {any}?): (boolean, Entry?)
	local action = resolve(name)
	if not action then
		warn("ActionController: nothing registered as " .. name)
		return false, nil
	end

	local effects = action.execute(buildContext(), params or {})
	if not effects then
		return true, nil
	end

	return true, EditLogController.add(name, effects)
end

return ActionController
