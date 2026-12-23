local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local ICON_ASSET_ID = "rbxassetid://81069588413317"
local REPO_RAW = "https://raw.githubusercontent.com/garitogameslive-ui/ultra99kills/main/"
local BUILD_ID = "ultra99kills-v1"

local HUB_CANDIDATES = {
	"hub.lua",
	"src/99nights/hub.lua",
}

local DEVICE_OPTIONS = {
	{ id = "Mobile", label = "Mobile (Celular)", desc = "Toque rápido + UI compacta" },
	{ id = "Tablet", label = "Tablet", desc = "Tela ampla + controles adaptados" },
	{ id = "PC", label = "PC", desc = "Teclado, mouse e atalho F8" },
	{ id = "VR", label = "VR", desc = "Modo launcher VR (Meta Quest)" },
}

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15)
if not playerGui then return end

local cancelled = false

local function httpGetDetailed(url)
	local ok, body = pcall(function() return game:HttpGet(url, true) end)
	if not ok or type(body) ~= "string" then
		ok, body = pcall(function() return game:HttpGet(url) end)
	end
	if not ok then return nil, "HttpGet erro: " .. tostring(body) end
	if #body < 15 then return nil, "Resposta vazia/curta" end
	body = body:gsub("\r\n", "\n")
	local head = body:sub(1, 220):lower()
	if head:find("<!doctype html", 1, true) or head:find("<html", 1, true) or head:find("404: not found", 1, true) then
		return nil, "404 / HTML no GitHub"
	end
	return body, nil
end

local function fetchRaw(path)
	if cancelled then return nil, "Cancelado" end
	local clean = tostring(path or ""):gsub("^/+", "")
	local bases = {
		REPO_RAW,
		"https://raw.githubusercontent.com/garitogameslive-ui/ultra99kills/refs/heads/main/",
	}
	local lastErr = "Falha ao baixar " .. clean
	for _, base in ipairs(bases) do
		local nonce = tostring(os.clock()):gsub("%.", "") .. "_" .. tostring(math.random(1000, 9999))
		local src, err = httpGetDetailed(base .. clean .. "?cb=" .. nonce)
		if src then return src, nil end
		src, err = httpGetDetailed(base .. clean)
		if src then return src, nil end
		lastErr = clean .. " -> " .. tostring(err)
	end
	return nil, lastErr
end

local function compileSource(src, chunkName)
	local loaderFn = (type(loadstring) == "function" and loadstring) or (type(load) == "function" and load)
	if not loaderFn then return nil, "Executor sem loadstring" end
	local ok, fnOrErr = pcall(loaderFn, src, chunkName)
	if not ok or type(fnOrErr) ~= "function" then return nil, tostring(fnOrErr) end
	return fnOrErr, nil
end

local function autoSuggestDevice()
	local okVR, vrEnabled = pcall(function() return game:GetService("VRService").VREnabled end)
	if okVR and vrEnabled then return "VR" end
	if GuiService:IsTenFootInterface() then return "PC" end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local diag = math.sqrt(vp.X * vp.X + vp.Y * vp.Y)
		return (diag >= 1350 and math.min(vp.X, vp.Y) >= 700) and "Tablet" or "Mobile"
	end
	return "PC"
end

-- Splash inicial: "made by" (branco) -> "giselecorreglian" (roxo)
local function showSplash()
	local old = playerGui:FindFirstChild("Ultra99Splash")
	if old then pcall(function() old:Destroy() end) end

	local gui = Instance.new("ScreenGui")
	gui.Name = "Ultra99Splash"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 1000
	gui.Parent = playerGui

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(10, 12, 16)
	bg.BorderSizePixel = 0
	bg.Parent = gui

	local madeBy = Instance.new("TextLabel")
	madeBy.Size = UDim2.new(1, 0, 0, 34)
	madeBy.Position = UDim2.new(0, 0, 0.5, -36)
	madeBy.BackgroundTransparency = 1
	madeBy.Text = "made by"
	madeBy.TextColor3 = Color3.fromRGB(255, 255, 255)
	madeBy.TextTransparency = 1
	madeBy.Font = Enum.Font.GothamBold
	madeBy.TextSize = 26
	madeBy.Parent = bg

	local author = Instance.new("TextLabel")
	author.Size = UDim2.new(1, 0, 0, 40)
	author.Position = UDim2.new(0, 0, 0.5, 10)
	author.BackgroundTransparency = 1
	author.Text = "giselecorreglian"
	author.TextColor3 = Color3.fromRGB(185, 105, 255)
	author.TextTransparency = 1
	author.Font = Enum.Font.GothamBold
	author.TextSize = 30
	author.Parent = bg

	TweenService:Create(madeBy, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 0,
		Position = UDim2.new(0, 0, 0.5, -42),
	}):Play()
	task.wait(0.6)

	TweenService:Create(author, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 0,
		Position = UDim2.new(0, 0, 0.5, 0),
	}):Play()
	task.wait(1.2)

	TweenService:Create(madeBy, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
	TweenService:Create(author, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
	local fadeBg = TweenService:Create(bg, TweenInfo.new(0.3), { BackgroundTransparency = 1 })
	fadeBg:Play()
	fadeBg.Completed:Wait()
	if gui.Parent then pcall(function() gui:Destroy() end) end
end

showSplash()

-- Tela de loading com headbop puro
local loadGui = Instance.new("ScreenGui")
loadGui.Name = "Ultra99Loading"
loadGui.ResetOnSpawn = false
loadGui.IgnoreGuiInset = true
loadGui.DisplayOrder = 999
loadGui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(410, 172)
panel.Position = UDim2.new(0.5, -205, 0.5, -86)
panel.BackgroundColor3 = Color3.fromRGB(16, 20, 26)
panel.BorderSizePixel = 0
panel.Parent = loadGui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke", panel)
stroke.Color = Color3.fromRGB(245, 158, 11)
stroke.Thickness = 1.5

local iconX, iconY = 16, 20
local icon = Instance.new("ImageLabel")
icon.Size = UDim2.fromOffset(68, 68)
icon.Position = UDim2.fromOffset(iconX, iconY)
icon.BackgroundColor3 = Color3.fromRGB(32, 38, 48)
icon.Image = ICON_ASSET_ID
icon.ScaleType = Enum.ScaleType.Crop
icon.Parent = panel
Instance.new("UICorner", icon).CornerRadius = UDim.new(1, 0)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -112, 0, 24)
title.Position = UDim2.fromOffset(96, 16)
title.BackgroundTransparency = 1
title.Text = "ULTRA 99 KILLS"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local credit = Instance.new("TextLabel")
credit.Size = UDim2.new(1, -112, 0, 18)
credit.Position = UDim2.fromOffset(96, 40)
credit.BackgroundTransparency = 1
credit.Text = "made by giselecorreglian"
credit.TextColor3 = Color3.fromRGB(196, 181, 253)
credit.Font = Enum.Font.GothamSemibold
credit.TextSize = 12
credit.TextXAlignment = Enum.TextXAlignment.Left
credit.Parent = panel

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -112, 0, 34)
statusLbl.Position = UDim2.fromOffset(96, 62)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "Procurando hub de 99 Noites..."
statusLbl.TextColor3 = Color3.fromRGB(226, 232, 240)
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.TextWrapped = true
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Parent = panel

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(1, -32, 0, 10)
barBg.Position = UDim2.new(0, 16, 1, -28)
barBg.BackgroundColor3 = Color3.fromRGB(32, 38, 48)
barBg.BorderSizePixel = 0
barBg.Parent = panel
Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0.1, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
barFill.BorderSizePixel = 0
barFill.Parent = barBg
Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

local bopActive = true
local bopClock = 0
local bopConn = RunService.RenderStepped:Connect(function(dt)
	if not bopActive or not icon.Parent then return end
	bopClock += math.min(dt, 0.05) * 7.5
	icon.Rotation = math.sin(bopClock * 0.5) * 5.0
	icon.Position = UDim2.fromOffset(iconX, iconY + math.abs(math.sin(bopClock)) * -4.0)
end)

local function setProgress(ratio, msg)
	barFill.Size = UDim2.new(math.clamp(ratio, 0, 1), 0, 1, 0)
	if msg then statusLbl.Text = msg end
end

local function closeLoading()
	bopActive = false
	if bopConn then pcall(function() bopConn:Disconnect() end); bopConn = nil end
	if loadGui.Parent then pcall(function() loadGui:Destroy() end) end
end

local hubSrc, usedPath, lastErr = nil, nil, "hub.lua não encontrado"
for i, path in ipairs(HUB_CANDIDATES) do
	if cancelled then return end
	setProgress(0.2 + i * 0.2, "Baixando " .. path .. "...")
	local src, err = fetchRaw(path)
	if src then hubSrc = src; usedPath = path; break end
	lastErr = err or lastErr
end

if not hubSrc then
	bopActive = false
	if bopConn then pcall(function() bopConn:Disconnect() end) end
	barFill.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
	statusLbl.TextColor3 = Color3.fromRGB(252, 165, 165)
	setProgress(1, "Erro: " .. tostring(lastErr))
	warn("[ultra99kills] " .. tostring(lastErr))
	return
end

setProgress(0.85, "Compilando " .. usedPath .. "...")
local hubFn, compErr = compileSource(hubSrc, "@" .. usedPath)
if not hubFn then
	barFill.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
	setProgress(1, "Sintaxe: " .. tostring(compErr))
	return
end

setProgress(1, "Pronto!")
task.wait(0.15)
closeLoading()

-- Seletor de dispositivo
local suggested = autoSuggestDevice()
local pickerGui = Instance.new("ScreenGui")
pickerGui.Name = "Ultra99DevicePicker"
pickerGui.ResetOnSpawn = false
pickerGui.IgnoreGuiInset = true
pickerGui.DisplayOrder = 999
pickerGui.Parent = playerGui

local box = Instance.new("Frame")
box.Size = UDim2.fromOffset(400, 290)
box.Position = UDim2.new(0.5, -200, 0.5, -145)
box.BackgroundColor3 = Color3.fromRGB(16, 20, 26)
box.BorderSizePixel = 0
box.Parent = pickerGui
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 14)

local pTitle = Instance.new("TextLabel")
pTitle.Size = UDim2.new(1, -24, 0, 28)
pTitle.Position = UDim2.fromOffset(12, 12)
pTitle.BackgroundTransparency = 1
pTitle.Text = "Selecione o dispositivo • Sugestão: " .. suggested
pTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
pTitle.Font = Enum.Font.GothamBold
pTitle.TextSize = 15
pTitle.TextXAlignment = Enum.TextXAlignment.Left
pTitle.Parent = box

local grid = Instance.new("Frame")
grid.Size = UDim2.new(1, -24, 1, -56)
grid.Position = UDim2.fromOffset(12, 46)
grid.BackgroundTransparency = 1
grid.Parent = box

local layout = Instance.new("UIGridLayout")
layout.CellSize = UDim2.new(0.5, -6, 0.5, -6)
layout.CellPadding = UDim2.fromOffset(12, 12)
layout.Parent = grid

local chosen, done = nil, false
for _, opt in ipairs(DEVICE_OPTIONS) do
	local btn = Instance.new("TextButton")
	btn.BackgroundColor3 = (opt.id == suggested) and Color3.fromRGB(120, 53, 15) or Color3.fromRGB(28, 34, 44)
	btn.Text = opt.label .. "\n" .. opt.desc
	btn.TextColor3 = Color3.fromRGB(248, 250, 252)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.TextWrapped = true
	btn.Parent = grid
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
	btn.MouseButton1Click:Connect(function() chosen = opt.id; done = true end)
end

while not done and pickerGui.Parent do task.wait(0.05) end
if pickerGui.Parent then pcall(function() pickerGui:Destroy() end) end
if not chosen then return end

local ok, runErr = pcall(hubFn, {
	repoRaw = REPO_RAW,
	buildId = BUILD_ID,
	fetchRaw = fetchRaw,
	device = chosen,
	isVR = (chosen == "VR"),
})
if not ok then warn("[ultra99kills] Runtime: " .. tostring(runErr)) end
