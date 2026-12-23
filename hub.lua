local args = ...
args = type(args) == "table" and args or {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15)
if not playerGui then return end

local ICON_ASSET_ID = "rbxassetid://81069588413317"
local device = tostring(args.device or "PC")

for _, n in ipairs({ "Ultra99HubGui", "Ultra99MiniBtn" }) do
	local old = playerGui:FindFirstChild(n)
	if old then pcall(function() old:Destroy() end) end
end

local gui = Instance.new("ScreenGui")
gui.Name = "Ultra99HubGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 80
gui.Parent = playerGui

local scale = Instance.new("UIScale")
scale.Scale = (device == "Mobile") and 0.88 or (device == "Tablet" and 0.95 or 1.0)
scale.Parent = gui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(540, 420)
main.Position = UDim2.new(0.5, -270, 0.5, -210)
main.BackgroundColor3 = Color3.fromRGB(16, 20, 26)
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", main); stroke.Color = Color3.fromRGB(245, 158, 11); stroke.Thickness = 1.5

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 44)
top.BackgroundColor3 = Color3.fromRGB(11, 14, 19)
top.Parent = main
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 12)

local ico = Instance.new("ImageLabel")
ico.Size = UDim2.fromOffset(28, 28); ico.Position = UDim2.fromOffset(10, 8)
ico.Image = ICON_ASSET_ID; ico.ScaleType = Enum.ScaleType.Crop; ico.Parent = top
Instance.new("UICorner", ico).CornerRadius = UDim.new(1, 0)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -120, 1, 0); title.Position = UDim2.fromOffset(46, 0)
title.BackgroundTransparency = 1; title.Text = "ULTRA 99 KILLS  •  " .. device
title.TextColor3 = Color3.fromRGB(255, 255, 255); title.Font = Enum.Font.GothamBold; title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = top

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(28, 28); minBtn.Position = UDim2.new(1, -68, 0.5, -14)
minBtn.BackgroundColor3 = Color3.fromRGB(180, 83, 9); minBtn.Text = "-"; minBtn.TextColor3 = Color3.new(1,1,1)
minBtn.Font = Enum.Font.GothamBold; minBtn.Parent = top; Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(28, 28); closeBtn.Position = UDim2.new(1, -36, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(153, 27, 27); closeBtn.Text = "X"; closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.Font = Enum.Font.GothamBold; closeBtn.Parent = top; Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local mini = Instance.new("ImageButton")
mini.Name = "Ultra99MiniBtn"; mini.Size = UDim2.fromOffset(54, 54); mini.Position = UDim2.new(0, 16, 1, -72)
mini.Image = ICON_ASSET_ID; mini.ScaleType = Enum.ScaleType.Crop; mini.Active = true; mini.Draggable = true; mini.Visible = false; mini.Parent = gui
Instance.new("UICorner", mini).CornerRadius = UDim.new(1, 0)
local mStroke = Instance.new("UIStroke", mini); mStroke.Color = Color3.fromRGB(245, 158, 11); mStroke.Thickness = 2

local body = Instance.new("ScrollingFrame")
body.Size = UDim2.new(1, -20, 1, -56); body.Position = UDim2.fromOffset(10, 50)
body.BackgroundTransparency = 1; body.ScrollBarThickness = 4; body.AutomaticCanvasSize = Enum.AutomaticSize.Y; body.CanvasSize = UDim2.new(0,0,0,0)
body.Parent = main
local list = Instance.new("UIListLayout", body); list.Padding = UDim.new(0, 6)

local loops = {}
local espHighlights = {}
local destroyed = false

local auraRange = 35
local auraFaceTarget = true
local auraAutoEquip = true
local auraOnlyHostiles = true
local auraRingPart = nil

local function setLoop(key, on, delaySec, fn)
	loops[key] = on
	if not on then return end
	task.spawn(function()
		while not destroyed and loops[key] do
			pcall(fn)
			task.wait(delaySec or 0.14)
		end
	end)
end

local function clearESP()
	for _, h in ipairs(espHighlights) do pcall(function() h:Destroy() end) end
	table.clear(espHighlights)
end

local function setAuraRing(on)
	if auraRingPart then pcall(function() auraRingPart:Destroy() end); auraRingPart = nil end
	if not on then return end
	local p = Instance.new("Part")
	p.Name = "Ultra99_AuraRing"
	p.Shape = Enum.PartType.Cylinder
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(245, 158, 11)
	p.Transparency = 0.78
	p.Size = Vector3.new(0.25, auraRange * 2, auraRange * 2)
	p.Parent = workspace
	auraRingPart = p
end

local function isHostileNpc(model)
	local name = model.Name:lower()
	if not auraOnlyHostiles then return true end
	return name:find("wolf", 1, true)
		or name:find("bear", 1, true)
		or name:find("cult", 1, true)
		or name:find("deer", 1, true)
		or name:find("owl", 1, true)
		or name:find("enemy", 1, true)
		or name:find("monster", 1, true)
end

local function getTargetsInRange(rootPos, maxRange)
	local targets = {}
	for _, m in ipairs(workspace:GetDescendants()) do
		if m:IsA("Model") and not Players:GetPlayerFromCharacter(m) then
			local hum = m:FindFirstChildOfClass("Humanoid")
			local hrp = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
			if hum and hrp and hum.Health > 0 and isHostileNpc(m) then
				local dist = (hrp.Position - rootPos).Magnitude
				if dist <= maxRange then
					table.insert(targets, { model = m, hum = hum, hrp = hrp, dist = dist })
				end
			end
		end
	end
	table.sort(targets, function(a, b) return a.dist < b.dist end)
	return targets
end

local function equipBestWeapon()
	local char = player.Character
	local bp = player:FindFirstChildOfClass("Backpack")
	if not char or not bp then return nil end
	local equipped = char:FindFirstChildOfClass("Tool")
	if equipped then return equipped end
	for _, t in ipairs(bp:GetChildren()) do
		if t:IsA("Tool") then
			local n = t.Name:lower()
			if n:find("axe", 1, true) or n:find("spear", 1, true) or n:find("sword", 1, true) or n:find("knife", 1, true) or n:find("bat", 1, true) or n:find("gun", 1, true) or n:find("rifle", 1, true) then
				pcall(function() t.Parent = char end)
				return t
			end
		end
	end
	local firstTool = bp:FindFirstChildOfClass("Tool")
	if firstTool then pcall(function() firstTool.Parent = char end) end
	return firstTool
end

local function fireCombatRemotes(targetModel, targetHrp)
	for _, rem in ipairs(game:GetDescendants()) do
		if rem:IsA("RemoteEvent") then
			local n = rem.Name:lower()
			if n:find("hit", 1, true) or n:find("attack", 1, true) or n:find("damage", 1, true) or n:find("slash", 1, true) then
				pcall(function() rem:FireServer(targetModel) end)
				pcall(function() rem:FireServer(targetHrp) end)
			end
		end
	end
end

local function addSection(txt)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -6, 0, 22); lbl.BackgroundTransparency = 1
	lbl.Text = txt:upper(); lbl.TextColor3 = Color3.fromRGB(251, 191, 36)
	lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = body
end

local function addToggle(labelText, initial, cb)
	local cur = initial or false
	local row = Instance.new("Frame"); row.Size = UDim2.new(1, -6, 0, 38); row.BackgroundColor3 = Color3.fromRGB(28, 34, 44); row.Parent = body
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -90, 1, 0); lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1; lbl.Text = labelText; lbl.TextColor3 = Color3.fromRGB(241, 245, 249)
	lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = row
	local btn = Instance.new("TextButton"); btn.Size = UDim2.new(0, 62, 0, 26); btn.Position = UDim2.new(1, -72, 0.5, -13)
	btn.TextColor3 = Color3.new(1,1,1); btn.Font = Enum.Font.GothamBold; btn.TextSize = 11; btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	local function paint()
		btn.Text = cur and "ON" or "OFF"
		btn.BackgroundColor3 = cur and Color3.fromRGB(217, 119, 6) or Color3.fromRGB(71, 85, 105)
	end
	paint()
	btn.MouseButton1Click:Connect(function() cur = not cur; paint(); pcall(cb, cur) end)
end

local function addBtn(labelText, btnText, cb)
	local row = Instance.new("Frame"); row.Size = UDim2.new(1, -6, 0, 38); row.BackgroundColor3 = Color3.fromRGB(28, 34, 44); row.Parent = body
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -116, 1, 0); lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1; lbl.Text = labelText; lbl.TextColor3 = Color3.fromRGB(241, 245, 249)
	lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = row
	local btn = Instance.new("TextButton"); btn.Size = UDim2.new(0, 96, 0, 26); btn.Position = UDim2.new(1, -106, 0.5, -13)
	btn.BackgroundColor3 = Color3.fromRGB(180, 83, 9); btn.Text = btnText; btn.TextColor3 = Color3.new(1,1,1); btn.Font = Enum.Font.GothamBold; btn.TextSize = 11; btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	btn.MouseButton1Click:Connect(function() pcall(cb) end)
	return btn
end

addSection("Kill Aura • 99 Noites")
addToggle("Kill Aura (Ativo)", false, function(on)
	setAuraRing(on)
	setLoop("kill_aura", on, 0.12, function()
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then return end

		if auraRingPart and auraRingPart.Parent then
			auraRingPart.Size = Vector3.new(0.25, auraRange * 2, auraRange * 2)
			auraRingPart.CFrame = CFrame.new(root.Position.X, root.Position.Y - 2.8, root.Position.Z) * CFrame.Angles(0, 0, math.rad(90))
		end

		local targets = getTargetsInRange(root.Position, auraRange)
		local mainTarget = targets[1]
		if not mainTarget then return end

		if auraFaceTarget then
			local lookAt = Vector3.new(mainTarget.hrp.Position.X, root.Position.Y, mainTarget.hrp.Position.Z)
			root.CFrame = CFrame.lookAt(root.Position, lookAt)
		end

		local tool = auraAutoEquip and equipBestWeapon() or char:FindFirstChildOfClass("Tool")
		if tool and tool:IsA("Tool") then
			pcall(function() tool:Activate() end)
		end

		fireCombatRemotes(mainTarget.model, mainTarget.hrp)
	end)
end)

local rangeBtn
rangeBtn = addBtn("Alcance da Aura", tostring(auraRange) .. " studs", function()
	local presets = { 20, 35, 55, 80, 120 }
	local nextVal = presets[1]
	for i, v in ipairs(presets) do
		if v == auraRange then nextVal = presets[(i % #presets) + 1]; break end
	end
	auraRange = nextVal
	rangeBtn.Text = tostring(auraRange) .. " studs"
end)

addToggle("Virar Automático pro Alvo", true, function(on) auraFaceTarget = on end)
addToggle("Auto Equipar Arma/Machado", true, function(on) auraAutoEquip = on end)
addToggle("Filtrar Apenas Hostis (Lobos/Cultistas)", true, function(on) auraOnlyHostiles = on end)

addSection("Sobrevivência & Fogueira")
addBtn("TP para a Fogueira", "TP Fogo", function()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	for _, d in ipairs(workspace:GetDescendants()) do
		local n = d.Name:lower()
		if (d:IsA("BasePart") or d:IsA("Model")) and (n:find("campfire", 1, true) or n:find("fire", 1, true)) then
			local p = d:IsA("Model") and d.PrimaryPart or (d:IsA("BasePart") and d or nil)
			if root and p then root.CFrame = p.CFrame + Vector3.new(0, 4, 0); break end
		end
	end
end)

addToggle("Auto Coletar Recursos Próximos", false, function(on)
	setLoop("farm_99", on, 0.35, function()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root then return end
		for _, p in ipairs(workspace:GetDescendants()) do
			if p:IsA("ProximityPrompt") and p.Parent and p.Parent:IsA("BasePart") then
				if (p.Parent.Position - root.Position).Magnitude < 30 then
					pcall(function() fireproximityprompt(p) end)
				end
			end
		end
	end)
end)

addToggle("Fullbright (Noite Clara)", false, function(on)
	Lighting.Brightness = on and 3 or 1
	Lighting.GlobalShadows = not on
	Lighting.Ambient = on and Color3.fromRGB(210, 210, 210) or Color3.new(0, 0, 0)
end)

addToggle("ESP Ameaças / Lobos / Cultistas", false, function(on)
	clearESP()
	if not on then return end
	setLoop("esp_99", true, 1.5, function()
		clearESP()
		for _, m in ipairs(workspace:GetDescendants()) do
			if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(m) and isHostileNpc(m) then
				local hl = Instance.new("Highlight")
				hl.Adornee = m; hl.FillColor = Color3.fromRGB(239, 68, 68); hl.FillTransparency = 0.55; hl.Parent = m
				table.insert(espHighlights, hl)
			end
		end
	end)
end)

addToggle("Velocidade Extra (Run)", false, function(on)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = on and 28 or 16 end
end)

addBtn("Reentrar no Servidor", "Rejoin", function()
	pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player) end)
end)

minBtn.MouseButton1Click:Connect(function() main.Visible = false; mini.Visible = true end)
mini.MouseButton1Click:Connect(function() main.Visible = true; mini.Visible = false end)
closeBtn.MouseButton1Click:Connect(function()
	destroyed = true; table.clear(loops); clearESP(); setAuraRing(false); gui:Destroy()
end)

UserInputService.InputBegan:Connect(function(inp, gp)
	if not gp and inp.KeyCode == Enum.KeyCode.F8 then
		main.Visible = not main.Visible; mini.Visible = not main.Visible
	end
end)
