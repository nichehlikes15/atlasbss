const Manager = require("@s/core/manager")
const StateConfig = require("@s/core/config").State
const Items = require("@s/listeners/state").Items
const Player = require("@s/services").LocalPlayer

const Materials = require("@s/features/materials").Run
const AvoidContext = require("@s/tasks/farm/avoid/settings")

local bear_body: BasePart?

Manager.Add("avoidtunnelbear", function(context)
	if not StateConfig.tunnel_bear then
		return true
	end

	const bear = Items.TunnelBear

	if not bear then
		Manager.EnabledTasks.avoidtunnelbear = nil
		bear_body = nil
		return true
	end

	if bear_body and not bear_body.Parent then
		bear_body = nil
	end

	if not bear_body then
		const target = bear:FindFirstChild("Target")
		const body = bear:FindFirstChild("HumanoidRootPart")

		if body and body:IsA("BasePart") and target and target:IsA("ObjectValue") then
			const value = target.Value

			if value and value.Name == Player.Name then
				bear_body = body
			end
		end
	end

	if not bear_body then
		return true
	end

	local Stingers = if StateConfig.stingers then StateConfig.stingers_wl["Tunnel Bear"] else nil
	local StarSaw = if StateConfig.starsaw then StateConfig.starsaw_wl["Tunnel Bear"] else nil

	if Stingers or StarSaw then
		Materials(context, {
			Skip = true,
			Stingers = Stingers,
			StarSaw = StarSaw,
		})
	end

	const avoid = AvoidContext(context)
	avoid[bear_body] = 40

	context.Range = nil
	return true
end, true, { "IgnoreField" })
return nil