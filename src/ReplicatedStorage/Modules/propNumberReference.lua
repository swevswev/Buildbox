local propNumberReference = {}

local Props = game.ReplicatedStorage.Props
local referenceTable =
	{
		[1] = Props.Block,
		[2] = Props.Ball,
		[3] = Props.CornerWedge,
		[4] = Props.Cylinder,
		[5] = Props.Wedge,
		[6] = Props.CAT
	}

local nameToIndex = {}
for index, prop in pairs(referenceTable) do
	nameToIndex[prop.Name] = index
end


function propNumberReference.getPropFromNumber(num)
	return referenceTable[num]
end

function propNumberReference.getNumberFromProp(name)
	return nameToIndex[name]
end

return propNumberReference
