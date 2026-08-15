--this is what i think a mouse in ascii looks like: --( _  _ ')>

local mouseStateModule = {}

local inFrame = false

function mouseStateModule.checkInFrame()
	return inFrame
end

function mouseStateModule.setInFrame(state)
	inFrame = state
end


return mouseStateModule
