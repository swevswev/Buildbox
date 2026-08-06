local UiStrokeScript = {}

local BASE = 1920

function UiStrokeScript.new(stroke)
	local uiStroke = stroke
	local initialStrokeThickness = uiStroke.Thickness
	local camera = game:GetService("Workspace").CurrentCamera

	local function updateStrokeThickness()
		uiStroke.Thickness = initialStrokeThickness * camera.ViewportSize.X / BASE
	end

	camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateStrokeThickness)
	updateStrokeThickness()
end

return UiStrokeScript
