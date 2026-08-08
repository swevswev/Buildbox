local BoundaryDetectionController = {}

local PointBoundaries = {
    ["Enum.PartType.Block"] = 
    {
        CFrame.new(-part.Size.X/2,part.Size.Y/2,-part.Size.Z/2),
        CFrame.new(part.Size.X/2,-part.Size.Y/2,-part.Size.Z/2),
        CFrame.new(part.Size.X/2,part.Size.Y/2,part.Size.Z/2),
        CFrame.new(-part.Size.X/2,-part.Size.Y/2,part.Size.Z/2)
    },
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
}

type BoundaryCheckData = {
    Part: BasePart,
    Hitbox: BasePart
}

local ShapeBoundaryChecks = {
    ["Enum.PartType.Ball"] = function(data: BoundaryCheckData)
        local pointCFrameLocalToHitbox = hitbox.CFrame:ToObjectSpace(part.CFrame)
		if math.abs(pointCFrameLocalToHitbox.X) > hitbox.Size.X/2 - part.Size.X/2 or math.abs(pointCFrameLocalToHitbox.Z) > hitbox.Size.Z/2 - part.Size.Z/2 or math.abs(pointCFrameLocalToHitbox.Y) > hitbox.Size.Y/2 - part.Size.Y/2 then
			return false
		end
		return true
    end,
    ["Enum.PartType.Cylinder"] = function(data: BoundaryCheckData) --By RoBoPoJu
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
    end,
}

--Recieves a BoundaryCheckData, returns true if the part is in the hitbox, false otherwise
function BoundaryDetectionController:IsPartInHitbox(data: BoundaryCheckData)
    if not PointBoundaries[data.Part.Shape] then
        if not ShapeBoundaryChecks[data.Part.Shape] then
            print("No boundary check for part shape: " .. data.Part)
            return false
        end

        return ShapeBoundaryChecks[data.Part.Shape](data)
    end

    local pointsToCheckInBounds = PointBoundaries[data.Part.Shape]
    local hitbox = data.Hitbox
    local part = data.Part

    for j, pointCFrameLocalToPart in pointsToCheckInBounds do
        local pointCFrameLocalToHitbox = hitbox.CFrame:ToObjectSpace(part.CFrame:ToWorldSpace(pointCFrameLocalToPart))
        if math.abs(pointCFrameLocalToHitbox.X) > hitbox.Size.X/2 or math.abs(pointCFrameLocalToHitbox.Z) > hitbox.Size.Z/2 or math.abs(pointCFrameLocalToHitbox.Y) > hitbox.Size.Y/2 then
            return false
        end
    end

    return true
end

--Recieves either a single BoundaryCheckData or a table of BoundaryCheckData, returns true if all parts are in the hitbox, false otherwise
function BoundaryDetectionController:CheckBoundary(data: BoundaryCheckData | {data: BoundaryCheckData})
    if typeof(data) == "table" then
        for _, checkData in data do
            if not self:IsPartInHitbox(checkData) then
                return false
            end
        end
        return true
    end

    return self:IsPartInHitbox(data)
end



return BoundaryDetectionController