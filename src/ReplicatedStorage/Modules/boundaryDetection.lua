local boundaryDetection = {}

local RunService = game:GetService("RunService")
local props = {}
local plr = game.Players.LocalPlayer
local displayPoints = false
local running = false

local box
local points

--Checks if all points on shape are inside hitbox part
function inBounds(part, hitbox, pointsToCheckInBounds)
	if part.ClassName ~= "Part" then
		pointsToCheckInBounds = {
			CFrame.new(-part.Size.X/2,part.Size.Y/2,-part.Size.Z/2),
			CFrame.new(part.Size.X/2,-part.Size.Y/2,-part.Size.Z/2),
			CFrame.new(part.Size.X/2,part.Size.Y/2,part.Size.Z/2),
			CFrame.new(-part.Size.X/2,-part.Size.Y/2,part.Size.Z/2)
		}
	elseif part.Shape == Enum.PartType.Ball then
		local pointCFrameLocalToHitbox = hitbox.CFrame:ToObjectSpace(part.CFrame)
		if math.abs(pointCFrameLocalToHitbox.X) > hitbox.Size.X/2 - part.Size.X/2 or math.abs(pointCFrameLocalToHitbox.Z) > hitbox.Size.Z/2 - part.Size.Z/2 or math.abs(pointCFrameLocalToHitbox.Y) > hitbox.Size.Y/2 - part.Size.Y/2 then
			return false
		end
		return true
	elseif part.Shape == Enum.PartType.Cylinder then
		--RoBoPoJu
		for _, axis: Enum.Axis in Enum.Axis:GetEnumItems() do
			local blockFaceNormalInBlockSpace: Vector3 = Vector3.FromAxis(axis)
			local blockFaceNormalInWorldSpace: Vector3 = hitbox.CFrame.Rotation * blockFaceNormalInBlockSpace

			--== coordinates when the block face normal is used as a positive axis vector ==--
			local blockCenterCoord: number = hitbox.Position:Dot(blockFaceNormalInWorldSpace)
			local cylinderCenterCoord: number = part.Position:Dot(blockFaceNormalInWorldSpace)

			--== sizes in the direction of the block face normal ==--
			-- block
			local blockSize: number = hitbox.Size:Dot(blockFaceNormalInBlockSpace)
			-- cylinder
			-- cosineAbs and sineAbs are the absolute values of the cosine and sine of
			-- the angle between the cylinder circular face normal and the block face normal.
			local cylinderCircularFaceNormalInWorldSpace: Vector3 = part.CFrame.RightVector
			local cosineAbs: number = math.abs(cylinderCircularFaceNormalInWorldSpace:Dot(blockFaceNormalInWorldSpace))
			local sineAbs: number = math.sqrt(1 - cosineAbs * cosineAbs)
			local cylinderLength: number, cylinderDiameter: number = part.Size.X, math.min(part.Size.Y, part.Size.Z)
			local cylinderSize: number = cylinderLength * cosineAbs + cylinderDiameter * sineAbs

			--== Checks ==--
			local outsideOnNegativeAxisSide: boolean = cylinderCenterCoord - .5 * cylinderSize < blockCenterCoord - .5 * blockSize
			local outsideOnPositiveAxisSide: boolean = cylinderCenterCoord + .5 * cylinderSize > blockCenterCoord + .5 * blockSize
			if outsideOnNegativeAxisSide or outsideOnPositiveAxisSide then
				return false
			end
		end
		return true
	end
	
		for j, pointCFrameLocalToPart in pointsToCheckInBounds do
			local pointCFrameLocalToHitbox = hitbox.CFrame:ToObjectSpace(part.CFrame:ToWorldSpace(pointCFrameLocalToPart))
			if math.abs(pointCFrameLocalToHitbox.X) > hitbox.Size.X/2 or math.abs(pointCFrameLocalToHitbox.Z) > hitbox.Size.Z/2 or math.abs(pointCFrameLocalToHitbox.Y) > hitbox.Size.Y/2 then
				return false
			end
		end

	return true
end

--Changes part color based on if its in bounds
function displayInBounds()
	for _, prop in ipairs(props) do
		local part
		if prop.ClassName == "Model" then
			part = prop.hitbox
		else
			part = prop
		end

		if inBounds(part, box, points[part]) then
			part.BrickColor = BrickColor.new("Lime green")
		else
			part.BrickColor = BrickColor.new("Really red")
		end
	end
end

--Points for all part shapes
function getPoints(part)
	local partPoints =
		{
			["Enum.PartType.Block"] = 
			{
				CFrame.new(-part.Size.X/2,part.Size.Y/2,-part.Size.Z/2),
				CFrame.new(part.Size.X/2,-part.Size.Y/2,-part.Size.Z/2),
				CFrame.new(part.Size.X/2,part.Size.Y/2,part.Size.Z/2),
				CFrame.new(-part.Size.X/2,-part.Size.Y/2,part.Size.Z/2)
			},
			["Enum.PartType.Ball"] = 
			{},
			["Enum.PartType.Wedge"] = 
			{
				CFrame.new(part.Size.X/2,-part.Size.Y/2,part.Size.Z/2),
				CFrame.new(-part.Size.X/2,-part.Size.Y/2,part.Size.Z/2),
				CFrame.new(part.Size.X/2,-part.Size.Y/2,-part.Size.Z/2),
				CFrame.new(-part.Size.X/2,-part.Size.Y/2,-part.Size.Z/2),
				CFrame.new(-part.Size.X/2,part.Size.Y/2,part.Size.Z/2),
				CFrame.new(part.Size.X/2,part.Size.Y/2,part.Size.Z/2)
			},
			["Enum.PartType.CornerWedge"] =
			{
				CFrame.new(part.Size.X/2,-part.Size.Y/2,part.Size.Z/2),
				CFrame.new(-part.Size.X/2,-part.Size.Y/2,part.Size.Z/2),
				CFrame.new(part.Size.X/2,-part.Size.Y/2,-part.Size.Z/2),
				CFrame.new(-part.Size.X/2,-part.Size.Y/2,-part.Size.Z/2),
				CFrame.new(part.Size.X/2,part.Size.Y/2,-part.Size.Z/2)
			},
			--Replace with better cylinder check later maybe
			["Enum.PartType.Cylinder"] = 
			{},
		}
	if part.ClassName == "Part" then
		return partPoints[tostring(part.Shape)]
	else
		return {}
	end
end

--Initalizes values for checking
local function fillValues(p, hbox, display)
	print(p, hbox, display)
	
	props = p
	box = hbox
	local pointsToCheckInBounds = {}
	
	for _, prop in ipairs(p) do
		local part
		if prop.ClassName == "Model" then
			part = prop.hitbox
		else
			part = prop
		end

		if display then
			part:SetAttribute("boundaryColor", part.Color)
		end
		
		pointsToCheckInBounds[part] = getPoints(part)
	end
	points = pointsToCheckInBounds
	
	print(points)
end

--Start active boundary checking
function boundaryDetection.start(p, hbox,display, dontUpdateColor)
	local color = true
	if dontUpdateColor then
		color = false
	end
	
	if type(p) == "table" then
		fillValues(p, hbox, color)
	else
		fillValues({p}, hbox, color)
	end

	if display then
		displayPoints = true
	else
		displayPoints = false
	end

	print(displayPoints, points)

	if running  == false then
		RunService:BindToRenderStep("displayInBounds", 100, displayInBounds)
		running = true
	end

end

--Update part used for checking
function boundaryDetection.updateProp(prop, hbox, display)
	print("updated")
	
	RunService:UnbindFromRenderStep("displayInBounds")
	running = false
	boundaryDetection.start(prop, hbox, display, true)
end


--Get current boundary check
function boundaryDetection.getResult(p, hbox)
	local checkTable
	
	if type(p) == "table" then
		checkTable = p
	else
		checkTable = {p}
	end
	
	local inBound = true
	for _, prop in ipairs(checkTable) do
		local part
		if prop.ClassName == "Model" then
			part = prop.hitbox
		else 
			part = prop
		end
		if not inBounds(part, hbox, getPoints(part)) then
			inBound = false
			break
		end
	end
	
	return inBound
	
end

--Show if currently in bounds
function boundaryDetection.check(prop, hbox)
	fillValues(prop, hbox, true)
	displayInBounds()
end

--Stop active checking
function boundaryDetection.stop()
	if running then
		RunService:UnbindFromRenderStep("displayInBounds")
		for _, prop in ipairs(props) do
			
			print(props)
			
			local part
			if prop.ClassName == "Model" then
				part = prop.hitbox
			else
				part = prop
			end
			print(part)
			
			if part:GetAttribute("boundaryColor") then
				part.Color = part:GetAttribute("boundaryColor")
			end
			
			part:SetAttribute("boundaryColor", nil)
		end
		running = false
	end
end

return boundaryDetection
