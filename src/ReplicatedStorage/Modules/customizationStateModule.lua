local customizationStateModule = {}

local selectedProps = {}
local selectedPropsCount = 0
local selectedComponents = {}
local selectedComponentsCount = 0

-- Explorer row click toggles off in localCustomization; if that script runs before customizeGuiHandler, consume prevents re-adding selection the same frame
local pendingExplorerToggleOffById = {}

function customizationStateModule.markExplorerComponentToggleOff(compIdStr)
	if compIdStr then
		pendingExplorerToggleOffById[tostring(compIdStr)] = true
	end
end

function customizationStateModule.clearExplorerComponentToggleOff(compIdStr)
	if compIdStr then
		pendingExplorerToggleOffById[tostring(compIdStr)] = nil
	end
end

function customizationStateModule.consumeExplorerComponentToggleOff(compIdStr)
	if not compIdStr then
		return false
	end
	local k = tostring(compIdStr)
	if pendingExplorerToggleOffById[k] then
		pendingExplorerToggleOffById[k] = nil
		return true
	end
	return false
end

local function getComponents(prop)
	local components = {}
	for i, v in ipairs(prop.components:GetChildren()) do
		components[v] = true
	end
end

function customizationStateModule.getAllSelectedProps()
	return selectedProps
end

function customizationStateModule.getAllSelectedComponents()
	return selectedComponents
end

function customizationStateModule.propIsSelected(prop)
	if not prop then return end

	return selectedProps[prop]
end

function customizationStateModule.addSelectedProp(prop)
	if not prop then return end
	if selectedProps[prop] then
		return
	end

	selectedProps[prop] = {}
	selectedProps[prop]["count"] = 0
	selectedProps[prop]["active"] = true
	selectedPropsCount += 1
end

function customizationStateModule.addSelectedComponent(comp, prop)
	if not comp or not prop then return end
	selectedComponents[comp] = prop
	selectedProps[prop]["count"] += 1
	selectedComponentsCount += 1
end

function customizationStateModule.setPropActive(prop, bool)
	selectedProps[prop]["active"] = bool
end

function customizationStateModule.getPropActive(prop)
	if not prop then return end

	return selectedProps[prop]["active"]
end

-- When the last selected component on a prop is removed, drop the prop from selectedProps (count sync)
function customizationStateModule.detachPropIfNoSelectedComponents(prop)
	if not prop or not selectedProps[prop] then
		return
	end
	for _, p in pairs(selectedComponents) do
		if p == prop then
			return
		end
	end
	selectedProps[prop] = nil
	selectedPropsCount -= 1
end

function customizationStateModule.removeSelectedComponent(comp)
	if not comp then return end

	local prop = selectedComponents[comp]
	if not prop then return end

	selectedComponents[comp] = nil
	selectedComponentsCount -= 1
	if selectedProps[prop] and type(selectedProps[prop]["count"]) == "number" then
		selectedProps[prop]["count"] -= 1
	end
end

function customizationStateModule.removeSelectedProp(prop)
	if not prop then return end

	local toRemove = {}
	for comp, p in pairs(selectedComponents) do
		if p == prop then
			table.insert(toRemove, comp)
		end
	end
	for _, comp in ipairs(toRemove) do
		selectedComponents[comp] = nil
		selectedComponentsCount -= 1
	end

	if selectedProps[prop] then
		selectedProps[prop] = nil
		selectedPropsCount -= 1
	end
end

function customizationStateModule.getSelectedPropsCount()
	return selectedPropsCount
end

function customizationStateModule.getSelectedComponentsCount()
	return selectedComponentsCount
end

function customizationStateModule.clearSelectedProps()
	selectedProps = {}
	selectedComponents = {}
	selectedPropsCount = 0
	selectedComponentsCount = 0
end

return customizationStateModule
