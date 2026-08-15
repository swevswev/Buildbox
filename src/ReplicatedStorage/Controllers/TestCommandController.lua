--Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

--Modules
local ActionController = require(ReplicatedStorage.Controllers.ActionController)
local EditLogController = require(ReplicatedStorage.Controllers.EditLogController)

--Vars
local started = false
local generalChannel

local TestCommandController = {}

--Shows a line in the local chat window, seen by nobody else
local function reply(message: string)
	if generalChannel then
		generalChannel:DisplaySystemMessage(message)
	else
		print(message)
	end
end

--Turns a chat argument into a number or a boolean when it reads like one
local function coerce(argument: string): any
	if argument == "true" then
		return true
	elseif argument == "false" then
		return false
	end

	return tonumber(argument) or argument
end

--Splits the text following a command into coerced arguments
local function parseArguments(text: string): {any}
	local arguments = {}

	for word in string.gmatch(text, "%S+") do
		table.insert(arguments, coerce(word))
	end

	return arguments
end

--Matches what was typed against a registered action name, ignoring case
local function findActionName(typed: string): string?
	for _, name in ipairs(ActionController.getNames()) do
		if string.lower(name) == string.lower(typed) then
			return name
		end
	end

	return nil
end

--Every command the chat accepts, keyed by the alias typed to reach it
local commands =
{
	["/help"] =
	{
		["description"] = "Lists every command and every registered action",
		["run"] = function()
			reply("Commands:")

			for alias, command in pairs(commands) do
				reply("  " .. alias .. " - " .. command.description)
			end

			local names = ActionController.getNames()
			if #names == 0 then
				reply("No actions are registered")
			else
				reply("Actions: " .. table.concat(names, ", "))
			end
		end,
	},

	["/run"] =
	{
		["description"] = "Runs an action by name, for example /run Selection 5 true",
		["run"] = function(arguments: {any})
			local typed = arguments[1]
			if not typed then
				reply("Usage: /run <action> [params]")
				return
			end

			local name = findActionName(tostring(typed))
			if not name then
				reply("No action named " .. tostring(typed) .. ", try /help")
				return
			end

			local params = table.move(arguments, 2, #arguments, 1, {})
			local ok, entry = ActionController.run(name, params)

			if not ok then
				reply("Failed to run " .. name)
			elseif entry then
				reply("Ran " .. name .. ", logged " .. #entry.effects .. " effects as " .. entry.status)
			else
				reply("Ran " .. name .. ", nothing logged")
			end
		end,
	},

	["/log"] =
	{
		["description"] = "Prints the edit log, oldest first",
		["run"] = function()
			local entries = EditLogController.get()
			if #entries == 0 then
				reply("The edit log is empty")
				return
			end

			for i, entry in ipairs(entries) do
				reply(i .. ". " .. entry.action .. " (" .. entry.status .. ", " .. #entry.effects .. " effects)")
			end
		end,
	},

	["/clearlog"] =
	{
		["description"] = "Empties the edit log",
		["run"] = function()
			EditLogController.clear()
			reply("Edit log cleared")
		end,
	},
}

--Creates the chat commands, safe to call more than once
function TestCommandController.init()
	if started then
		return
	end
	started = true

	generalChannel = TextChatService:WaitForChild("TextChannels"):WaitForChild("RBXGeneral")

	for alias, command in pairs(commands) do
		local chatCommand = Instance.new("TextChatCommand")
		chatCommand.Name = alias
		chatCommand.PrimaryAlias = alias

		chatCommand.Triggered:Connect(function(_, unfilteredText: string)
			command.run(parseArguments(string.sub(unfilteredText, #alias + 1)))
		end)

		chatCommand.Parent = TextChatService
	end
end

return TestCommandController
