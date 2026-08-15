--Services
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--Modules
local EditLogTypeRegistry = require(ReplicatedStorage.Registries.EditLogTypeRegistry)
local EditLogConfig = require(ReplicatedStorage.Configs.EditLogConfig)

--Types
type Effect = EditLogTypeRegistry.Effect
type Entry = EditLogTypeRegistry.Entry
type EntryStatus = EditLogTypeRegistry.EntryStatus

--Vars
--Read from the declaration directly until ConfigStore exists to observe changes
local maxEntries = EditLogConfig.MaxEntries.default

--Oldest first, so the log reads in the order the build happened
local log: {Entry} = {}

local EditLogController = {}

--Finds where an entry sits in the log
local function indexOf(actionId: string): number?
	for i, entry in ipairs(log) do
		if entry.actionId == actionId then
			return i
		end
	end

	return nil
end

--Checks every effect can be inverted, warning about the first one that cannot
local function isInvertible(action: string, effects: {Effect}): boolean
	for _, effect in ipairs(effects) do
		if not EditLogTypeRegistry[effect.kind] then
			warn("EditLog: refused " .. action .. " because effect kind " .. tostring(effect.kind) .. " has no inverse")
			return false
		end
	end

	return true
end

--Adds an entry to the log, returning it, or nil when one of its effects cannot be inverted
function EditLogController.add(action: string, effects: {Effect}, status: EntryStatus?): Entry?
	if not isInvertible(action, effects) then
		return nil
	end

	local entry: Entry =
	{
		action = action,
		actionId = HttpService:GenerateGUID(false),
		status = status or "local",
		timestamp = os.clock(),
		effects = effects,
	}

	table.insert(log, entry)

	if #log > maxEntries then
		table.remove(log, 1)
	end

	return entry
end

--Removes an entry by id, returning it when it was found
function EditLogController.remove(actionId: string): Entry?
	local index = indexOf(actionId)
	if not index then
		return nil
	end

	local entry = log[index]
	table.remove(log, index)

	return entry
end

--Empties the log
function EditLogController.clear()
	table.clear(log)
end

--Returns a copy of the log, oldest first
function EditLogController.get(): {Entry}
	return table.clone(log)
end

--Flips an entry status, used when the server acknowledges or rejects an action
function EditLogController.setStatus(actionId: string, status: EntryStatus): boolean
	local index = indexOf(actionId)
	if not index then
		return false
	end

	log[index].status = status

	return true
end

return EditLogController
