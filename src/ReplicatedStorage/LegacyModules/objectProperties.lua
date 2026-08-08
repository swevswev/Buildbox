local objectProperties = {}

local templates = 
	{
		["BasePart"] = 
		{
			["Appearance"] = 
			{
				["Color"] = "Color3",
				["CastShadow"] = "boolean",
				["Material"] = "Enum.Material",
				["Reflectance"] = "number",
				["Transparency"] = "number"
			},
			["Collision"] =
			{
				["CanCollide"] = "boolean"
			}
		},
		["Light"] =
		{
			["Appearance"] =
			{
				["Brightness"] = "number",
				["Color"] = "Color3",
				["Enabled"] = "boolean",
				["Range"] = "number",
				["Shadows"] = "boolean"
			}
		},
		["SurfaceLight"] =
		{
			["Appearance"] =
			{
				["Angle"] = "number",
				["Brightness"] = "number",
				["Color"] = "Color3",
				["Enabled"] = "boolean",
				["Face"] = "Enum.NormalId",
				["Range"] = "number",
				["Shadows"] = "boolean"
			}
		},
		["TextLabel"] =
		{
			["Data"] = 
			{
				["BackgroundColor3"] = "Color3",
				["BackgroundTransparency"] = "number",
				["BorderColor3"] = "Color3",
				["BorderSizePixel"] = "number",
				["Position"] = "UDim2",
				["Size"] = "UDim2",
				["Visible"] = "boolean"
			},
			["Text"] = 
			{
				["Text"] = "string",
				["TextColor3"] = "Color3",
				["TextScaled"] = "boolean",
				["TextSize"] = "number",
				["TextStrokeColor3"] = "Color3",
				["TextStrokeTransparency"] = "number",
				["TextTransparency"] = "number",
				["TextWrapped"] = "boolean",
				["TextXAlignment"] = "Enum.TextXAlignment",
				["TextYAlignment"] = "Enum.TextYAlignment"
			},
			["Custom"] =
			{
				["FontFace"] = 
				{
					["Font"] = "Enum.Font",
					["Weight"] = "Enum.FontWeight",
					["Style"] = "Enum.FontStyle"
				},
				["SurfaceGui"] =
				{
					["Face"] = "Enum.NormalId"
				}
			}
		},
		["ImageLabel"] =
		{
			["Data"] = 
			{
				["BackgroundColor3"] = "Color3",
				["BackgroundTransparency"] = "number",
				["BorderColor3"] = "Color3",
				["BorderSizePixel"] = "number",
				["Position"] = "UDim2",
				["Size"] = "UDim2",
				["Visible"] = "boolean"
			},
			["Image"] = 
			{
				["Image"] = "string",
				["ImageColor3"] = "Color3",
				["ImageTransparency"] = "number"
			},
			["Custom"] =
			{
				["SurfaceGui"] =
				{
					["Face"] = "Enum.NormalId"
				}
			}
		},
		["Texture"] = 
		{
			["Appearance"] = 
			{
				["Color3"] = "Color3",
				["OffsetStudsU"] = "number",
				["OffsetStudsV"] = "number",
				["StudsPerTileU"] = "number",
				["StudsPerTileV"] = "number",
				["ColorMapContent"] = "string",
				["Transparency"] = "number",
				["Face"] = "Enum.NormalId"
			}
		},
		["ParticleEmitter"] = 
		{
			["Appearance"] = 
			{
				["Color3"] = "Color3",
				["LightEmission"] = "number",
				["LightInfluence"] = "number",
				["Orientation"] = "Enum.ParticleOrientation",
				["Size"] = "number",
				["Squash"] = "number",
				["Texture"] = "string",
				["Transparency"] = "number",
				["ZOffset"] = "number"
			},
			["Emission"] =
			{
				["EmissionDirection"] = "Enum.NormalId",
				["Enabled"] = "boolean",
				["Lifetime"] = "NumberRange",
				["Rate"] = "number",
				["Rotation"] = "NumberRange",
				["RotSpeed"] = "NumberRange",
				["Speed"] = "NumberRange",
				["SpreadAngle"] = "NumberRange"
			},
			["EmitterShape"] = 
			{
				["Shape"] = "Enum.ParticleEmitterShape",
				["ShapeInOut"] = "Enum.ParticleEmitterShapeInOut",
				["ShapeStyle"] = "Enum.ParticleEmitterShapeStyle"
			},
			["Particles"] =
			{
				["Drag"] = "number",
				["LockedToPart"] = "boolean",
				["TimeScale"] = "number"
			}
		},
		["VideoFrame"] = 
		{
			["Data"] = 
			{
				["BackgroundColor3"] = "Color3",
				["BackgroundTransparency"] = "number",
				["BorderColor3"] = "Color3",
				["BorderSizePixel"] = "number",
				["Position"] = "UDim2",
				["Size"] = "UDim2",
				["Visible"] = "boolean"
			},
			["Video"] = 
			{
				["Looped"] = "boolean",
				["Playing"] = "boolean",
				["TimePosition"] = "number",
				["Video"] = "string",
				["Volume"] = "number"
			},
			["Custom"] =
			{
				["SurfaceGui"] =
				{
					["Face"] = "Enum.NormalId"
				}
			}
		}
		
	}

local customMap =
	{
		["Face"] = "SurfaceGui",
		["Font"] = "FontFace",
		["Weight"] = "FontFace",
		["Style"] = "FontFace"
	}
local properties = 
	{
		["Part"] = templates["BasePart"],
		["MeshPart"] = templates["BasePart"],
		["UnionOperation"] = templates["BasePart"],
		["IntersectOperation"] = templates["BasePart"],
		["PointLight"] = templates["Light"],
		["SpotLight"] = templates["SurfaceLight"],
		["SurfaceLight"] = templates["SurfaceLight"],
		["TextLabel"] = templates["TextLabel"],
		["ImageLabel"] = templates["ImageLabel"],
		["Texture"] = templates["Texture"],
		["ParticleEmitter"] = templates["ParticleEmitter"],
		["Seat"] = templates["BasePart"],
		["VideoFrame"] = templates["VideoFrame"]
	}

local propertyGuis = game.ReplicatedStorage:WaitForChild("Gui"):WaitForChild("propertyGuis")
local frames = 
	{
		["number"] = propertyGuis.number,
		["boolean"] = propertyGuis.boolean,
		["Color3"] = propertyGuis.Color3,
		["UDim2"] = propertyGuis.UDim2,
		["string"] = propertyGuis.string,
		["NumberRange"] = propertyGuis.NumberRange,
		["Enum.Material"] = propertyGuis.Material,
		["Enum.NormalId"] = propertyGuis.dropDown,
		["Enum.FontWeight"] = propertyGuis.dropDown,
		["Enum.Font"] = propertyGuis.dropDown,
		["Enum.Text"] = propertyGuis.string,
		["Enum.TextXAlignment"] = propertyGuis.dropDown,
		["Enum.TextYAlignment"] = propertyGuis.dropDown,
		["Enum.FontStyle"] = propertyGuis.dropDown,
		["Enum.ParticleEmitterShapeStyle"] = propertyGuis.dropDown,
		["Enum.ParticleEmitterShapeInOut"] = propertyGuis.dropDown,
		["Enum.ParticleEmitterShape"] = propertyGuis.dropDown,
		["Enum.ParticleOrientation"] = propertyGuis.dropDown
	}

local insertableComponents =
	{
		"PointLight",
		"SpotLight",
		"SurfaceLight",
		"TextLabel",
		"ImageLabel",
		"Texture",
		"ParticleEmitter",
		"VideoFrame"
	}


local numRanges = 
	{
		["Transparency"] = {0,1},
		["Reflectance"] = {0,1},
		["Brightness"] = {0,40},
		["Range"] = {0, 60},
		["Angle"] = {0, 180},
		["TextSize"] = {1,100},
		["TextStrokeTransparency"] = {0,1},
		["TextTransparency"] = {0,1},
	}

function objectProperties.getProperties(className)
	return properties[className]
end

function objectProperties.getFrameFromReturnType(returnType)
	return frames[returnType]
end

function objectProperties.getInsertableComponents()
	return insertableComponents
end

function objectProperties.getNumberRange(propertyName)
	return numRanges[propertyName]
end

function objectProperties.getGroupFromCustom(customName)
	return customMap[customName]
end

function objectProperties.checkPropertyExists(className, propertyName)
	print(className, propertyName)
	
	if not properties[className] then return false end
	
	for group, groupTable in pairs(properties[className]) do
		for property,_ in pairs(groupTable) do
			return property == propertyName
		end
	end
	return false
end

function objectProperties.checkMatchingProperties(className1, className2)
	local properties1 = properties[className1]
	local properties2 = properties[className2]
	
	if properties1 == properties2 then
		return true
	end
	
	return false
end

return objectProperties
