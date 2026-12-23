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
local BUILD_ID = tostring(args.buildId or "ultra99kills-v1")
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
main.Size = UDim2.fromOffset(520, 370)
main.Position = UDim2.new(0.5, -260, 0.5, -185)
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

local function setLoop(key, on, delaySec, fn)
	loops[key] = on
	if not on then return end
	task.spawn(function()
		while not destroyed and loops[key] do
			pcall(fn)
			task.wait(delaySec or 0.35)
		end
	end)
end

local function clearESP()
	for _, h in ipairs(espHighlights) do pcall(function() h:Destroy() end) end
	table.clear(espHighlights)
end

local function addToggle(labelText, cb)
	local cur = false
	local row = Instance.new("Frame"); row.Size = UDim2.new(1, -6, 0, 38); row.BackgroundColor3 = Color3.fromRGB(28, 34, 44); row.Parent = body
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -90, 1, 0); lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1; lbl.Text = labelText; lbl.TextColor3 = Color3.fromRGB(241, 245, 249)
	lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = row
	local btn = Instance.new("TextButton"); btn.Size = UDim2.new(0, 62, 0, 26); btn.Position = UDim2.new(1, -72, 0.5, -13)
	btn.BackgroundColor3 = Color3.fromRGB(71, 85, 105); btn.Text = "OFF"; btn.TextColor3 = Color3.new(1,1,1); btn.Font = Enum.Font.GothamBold; btn.TextSize = 11; btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	btn.MouseButton1Click:Connect(function()
		cur = not cur
		btn.Text = cur and "ON" or "OFF"
		btn.BackgroundColor3 = cur and Color3.fromRGB(217, 119, 6) or Color3.fromRGB(71, 85, 105)
		pcall(cb, cur)
	end)
end

local function addBtn(labelText, btnText, cb)
	local row = Instance.new("Frame"); row.Size = UDim2.new(1, -6, 0, 38); row.BackgroundColor3 = Color3.fromRGB(28, 34, 44); row.Parent = body
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -110, 1, 0); lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1; lbl.Text = labelText; lbl.TextColor3 = Color3.fromRGB(241, 245, 249)
	lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = row
	local btn = Instance.new("TextButton"); btn.Size = UDim2.new(0, 88, 0, 26); btn.Position = UDim2.new(1, -98, 0.5, -13)
	btn.BackgroundColor3 = Color3.fromRGB(180, 83, 9); btn.Text = btnText; btn.TextColor3 = Color3.new(1,1,1); btn.Font = Enum.Font.GothamBold; btn.TextSize = 11; btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	btn.MouseButton1Click:Connect(function() pcall(cb) end)
end

local function findCampfire()
	for _, d in ipairs(workspace:GetDescendants()) do
		local n = d.Name:lower()
		if (d:IsA("BasePart") or d:IsA("Model")) and (n:find("campfire", 1, true) or n:find("fire", 1, true)) then
			if d:IsA("Model") and d.PrimaryPart then return d.PrimaryPart end
			if d:IsA("BasePart") then return d end
		end
	end
	return nil
end

addBtn("TP para a Fogueira", "TP Fogo", function()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local fire = findCampfire()
	if root and fire then root.CFrame = fire.CFrame + Vector3.new(0, 4, 0) end
end)

addToggle("Fullbright (Noite Clara)", function(on)
	Lighting.Brightness = on and 3 or 1
	Lighting.GlobalShadows = not on
	Lighting.Ambient = on and Color3.fromRGB(210, 210, 210) or Color3.new(0, 0, 0)
end)

addToggle("ESP Ameaças / Lobos / Cultistas", function(on)
	clearESP()
	if not on then return end
	setLoop("esp_99", true, 1.5, function()
		clearESP()
		for _, m in ipairs(workspace:GetDescendants()) do
			if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(m) then
				local n = m.Name:lower()
				if n:find("wolf", 1, true) or n:find("bear", 1, true) or n:find("cult", 1, true) or n:find("deer", 1, true) then
					local hl = Instance.new("Highlight")
					hl.Adornee = m; hl.FillColor = Color3.fromRGB(239, 68, 68); hl.FillTransparency = 0.55; hl.Parent = m
					table.insert(espHighlights, hl)
				end
			end
		end
	end)
end)

addToggle("Auto Coletar Recursos Próximos", function(on)
	setLoop("farm_99", on, 0.4, function()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root then return end
		for _, p in ipairs(workspace:GetDescendants()) do
			if p:IsA("ProximityPrompt") and p.Parent and p.Parent:IsA("BasePart") then
				if (p.Parent.Position - root.Position).Magnitude < 28 then
					pcall(function() fireproximityprompt(p) end)
				end
			end
		end
	end)
end)

addToggle("Velocidade Extra (Run)", function(on)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = on and 28 or 16 end
end)

addBtn("Reentrar no Servidor", "Rejoin", function()
	pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player) end)
end)

minBtn.MouseButton1Click:Connect(function() main.Visible = false; mini.Visible = true end)
mini.MouseButton1Click:Connect(function() main.Visible = true; mini.Visible = false end)
closeBtn.MouseButton1Click:Connect(function()
	destroyed = true; table.clear(loops); clearESP(); gui:Destroy()
end)

UserInputService.InputBegan:Connect(function(inp, gp)
	if not gp and inp.KeyCode == Enum.KeyCode.F8 then
		main.Visible = not main.Visible; mini.Visible = not main.Visible
	end
end)
