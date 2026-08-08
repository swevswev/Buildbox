local building = {}
	
local values = 
{
	["MAXPROPS"] = 500,
	["MAXPROPSPREMIUM"] = 700,
	["AUTOSAVETIMER"] = 10, --minutes
	["MAXAUTOSAVES"] = 5
}
	
function building.get(property)
	return values[property]
end

return building