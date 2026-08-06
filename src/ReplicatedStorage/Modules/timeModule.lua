local timeModule = {}

-- between 0 and 24
local time = game:GetService("ReplicatedStorage"):WaitForChild("GameTimeValue")


function timeModule.getCurrentTime()
	return time.Value
end

function timeModule.setTime(newTime)
	time.Value = newTime
end


return timeModule