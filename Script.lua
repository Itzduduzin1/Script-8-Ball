local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local renderConnection

local function iniciarTrajectoryViz(trajViz)
	if renderConnection then
		renderConnection:Disconnect()
	end

	local poolId = tostring(player:GetAttribute("PoolId"))
	local pool = workspace.Pools:FindFirstChild(poolId)

	if not pool then
		warn("Mesa não encontrada:", poolId)
		return
	end

	local hitboxes = {}

	for _, obj in ipairs(pool:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Name == "Hitbox" then
			table.insert(hitboxes, obj)
		end
	end

	local original = trajViz:WaitForChild("TrajHitLine")

	local linha1 = Instance.new("Part")
	linha1.Name = "Linha1"
	linha1.Anchored = true
	linha1.CanCollide = false
	linha1.Material = Enum.Material.Neon
	linha1.Color = Color3.new(1,1,1)
	linha1.Size = Vector3.new(18, 0.04, 0.04)
	linha1.Parent = trajViz

	local linha2 = Instance.new("Part")
	linha2.Name = "Linha2"
	linha2.Anchored = true
	linha2.CanCollide = false
	linha2.Material = Enum.Material.Neon
	linha2.Color = Color3.new(1,0,0)
	linha2.Size = Vector3.new(8, 0.04, 0.04)
	linha2.Parent = trajViz

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = hitboxes

	renderConnection = RunService.RenderStepped:Connect(function()
		if not trajViz.Parent or not original.Parent then
			renderConnection:Disconnect()
			return
		end

		local offset = (linha1.Size.X - original.Size.X) / 2

		linha1.CFrame = original.CFrame * CFrame.new(offset, 0, 0)

		local dir = linha1.CFrame.RightVector
		local ponta = linha1.Position + dir * (linha1.Size.X / 2)

		local result = workspace:Raycast(
			ponta,
			dir * 100,
			params
		)

		if result then
			local reflected =
				dir - 2 * dir:Dot(result.Normal) * result.Normal

			linha2.CFrame =
				CFrame.lookAt(
					result.Position,
					result.Position + reflected
				) * CFrame.new(linha2.Size.X / 2, 0, 0)

			linha2.Transparency = 0
		else
			linha2.Transparency = 1
		end
	end)
end

-- Se já existir
local atual = workspace:FindFirstChild("TrajectoryViz")
if atual then
	iniciarTrajectoryViz(atual)
end

-- Quando recriar
workspace.ChildAdded:Connect(function(child)
	if child.Name == "TrajectoryViz" then
		task.wait(0.2)
		iniciarTrajectoryViz(child)
	end
end)
