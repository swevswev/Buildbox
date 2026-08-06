local componentProperties = {}

local objectPropertiesModule = require(game.ReplicatedStorage.Modules.objectProperties)

function componentProperties.getComponent(prop, id)
	if prop:GetAttribute("id") == id then return prop end

	local components = prop.components
	for _, component in ipairs(components:GetChildren()) do
		if component:GetAttribute("id") == id then
			return component
		end
		if component.ClassName == "ObjectValue" and component.Value:GetAttribute("id") == id then
			return component.Value
		end
	end
	return nil
end

function componentProperties.getProperty(component, propertyName)
	local success, result = pcall(function()
		return component[propertyName]
	end)

	print("GETTING PROPERTY", component, propertyName, success)

	if success and result ~= nil then
		return result
	end

	local groupName = objectPropertiesModule.getGroupFromCustom(propertyName)


	if groupName == "SurfaceGui" then
		return component.Parent[propertyName]
	elseif groupName == "FontFace" then
		if propertyName == "Font" then
			return component.FontFace.Family
		end

		return component.FontFace[propertyName] 
	end

end

function componentProperties.setProperty(component, propertyName, value)
	if propertyName == "Name" then return end
	
	local success, result = pcall(function()
		return component[propertyName]
	end)

	print(success, result, propertyName, component)

	if success and result ~= nil then
		if propertyName == "Image" or propertyName == "ColorMapContent" or propertyName == "Video" then
			component[propertyName] = "rbxassetid://"..value
		else
			component[propertyName] = value
		end
		return
	end

	local groupName = objectPropertiesModule.getGroupFromCustom(propertyName)

	if groupName == "SurfaceGui" then
		print(groupName, component, propertyName, value)
		component.Parent[propertyName] = value
	elseif groupName == "FontFace" then
		local oldFont = component.FontFace
		local family = oldFont.Family
		local weight = oldFont.Weight
		local style = oldFont.Style

		print(family, weight, style, propertyName, value)

		if propertyName == "Weight" then
			weight = value
		elseif propertyName == "Style" then
			style = value
		else
			family = Font.fromEnum(value).Family
		end

		component.FontFace = Font.new(family, weight, style)
	end
end




return componentProperties
