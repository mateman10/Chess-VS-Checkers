--[[
	TweenUtil — Chess VS Checkers!
	TweenService-ის მოკლე დამხმარეები.
]]

local TweenService = game:GetService("TweenService")

local TweenUtil = {}

function TweenUtil.Tween(instance: Instance, time: number, props, style: Enum.EasingStyle?, direction: Enum.EasingDirection?, delay: number?)
	local info = TweenInfo.new(time, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out, 0, false, delay or 0)
	local tween = TweenService:Create(instance, info, props)
	tween:Play()
	return tween
end

function TweenUtil.Pop(instance: GuiObject, scaleObject: UIScale?, from: number?, to: number?, time: number?)
	local scale = scaleObject or instance:FindFirstChildOfClass("UIScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Parent = instance
	end
	scale.Scale = from or 0.6
	return TweenUtil.Tween(scale, time or 0.35, { Scale = to or 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

function TweenUtil.Loop(instance: Instance, time: number, props, style: Enum.EasingStyle?)
	local info = TweenInfo.new(time, style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local tween = TweenService:Create(instance, info, props)
	tween:Play()
	return tween
end

function TweenUtil.ModelTo(model: Model, target: CFrame, time: number, style: Enum.EasingStyle?)
	local value = Instance.new("CFrameValue")
	value.Value = model:GetPivot()
	local conn = value.Changed:Connect(function(cf)
		model:PivotTo(cf)
	end)
	local tween = TweenUtil.Tween(value, time, { Value = target }, style)
	tween.Completed:Once(function()
		conn:Disconnect()
		value:Destroy()
	end)
	return tween
end

return TweenUtil
