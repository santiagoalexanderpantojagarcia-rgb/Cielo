-- PANTOJA HUB | Móvil (Escaleras Pegadas Sin Huecos + Paso Libre al Cielo + Infierno en Llamas)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local guiParent = (gethui and gethui()) or player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 3)
if not guiParent then return end

local GUI_NAME = "PantojaHubStairsAndGap"
local WORLD_NAME = "PantojaWorldStairsAndGap"

if guiParent:FindFirstChild(GUI_NAME) then
	guiParent[GUI_NAME]:Destroy()
end

local savedLighting = {
	ClockTime = Lighting.ClockTime,
	Brightness = Lighting.Brightness,
	ExposureCompensation = Lighting.ExposureCompensation,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	Ambient = Lighting.Ambient,
	FogColor = Lighting.FogColor,
	FogEnd = Lighting.FogEnd,
}

local function restoreBrookhavenLighting()
	pcall(function()
		Lighting.ClockTime = savedLighting.ClockTime
		Lighting.Brightness = savedLighting.Brightness
		Lighting.ExposureCompensation = savedLighting.ExposureCompensation
		Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
		Lighting.Ambient = savedLighting.Ambient
		Lighting.FogColor = savedLighting.FogColor
		Lighting.FogEnd = savedLighting.FogEnd
	end)
end

local rockSpawnerConn = nil
local lastRockSpawn = 0

local function stopFallingFireRocks()
	if rockSpawnerConn then
		rockSpawnerConn:Disconnect()
		rockSpawnerConn = nil
	end
end

local function clearWorld()
	stopFallingFireRocks()
	restoreBrookhavenLighting()
	local w = workspace:FindFirstChild(WORLD_NAME)
	if w then w:Destroy() end
end

local function getWorld()
	local w = workspace:FindFirstChild(WORLD_NAME)
	if not w then
		w = Instance.new("Folder")
		w.Name = WORLD_NAME
		w.Parent = workspace
	end
	return w
end

local function part(parent, size, cf, color, mat, trans, shape, collide, anchored)
	local p = Instance.new("Part")
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Transparency = trans or 0
	p.Anchored = (anchored ~= false)
	p.CanCollide = (collide ~= false)
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

local function addFlame(parent, sz, heat)
	pcall(function()
		local f = Instance.new("Fire")
		f.Size = sz or 20
		f.Heat = heat or 25
		f.Color = Color3.fromRGB(255, 115, 10)
		f.SecondaryColor = Color3.fromRGB(255, 30, 0)
		f.Parent = parent
	end)
end

local function addLocalSkyLight(parent, brightness, range, color)
	pcall(function()
		local pl = Instance.new("PointLight")
		pl.Brightness = brightness or 5
		pl.Range = range or 60
		pl.Color = color or Color3.fromRGB(255, 245, 210)
		pl.Shadows = false
		pl.Parent = parent
	end)
end

local function getRootPos()
	local c = player.Character
	local hrp = c and c:FindFirstChild("HumanoidRootPart")
	return hrp and hrp.Position or Vector3.new(0, 10, 0)
end

local function tp(pos)
	local c = player.Character
	local hrp = c and c:FindFirstChild("HumanoidRootPart")
	if hrp and pos then
		hrp.CFrame = CFrame.new(pos)
	end
end

local skySpawn, hellSpawn = nil, nil

local function removeSkyStairs()
	local w = workspace:FindFirstChild(WORLD_NAME)
	local skyModel = w and w:FindFirstChild("ParadiseModel")
	local stairs = skyModel and skyModel:FindFirstChild("SkyStairs")
	if stairs then
		stairs:Destroy()
		return true
	end
	return false
end

-- Escaleras pegadas sin caídas + hueco/pasillo libre de entrada al cielo + Paraíso con jardín, calles de oro y Dios
local function buildSkyAndParadise()
	restoreBrookhavenLighting()
	local w = getWorld()
	local old = w:FindFirstChild("ParadiseModel")
	if old then old:Destroy() end

	local m = Instance.new("Model")
	m.Name = "ParadiseModel"
	m.Parent = w

	local stairsFolder = Instance.new("Folder")
	stairsFolder.Name = "SkyStairs"
	stairsFolder.Parent = m

	local rootPos = getRootPos()
	local start = rootPos + Vector3.new(0, -1.5, -10)
	local totalSteps = 54
	local stepY = 2.6
	local stepZ = 4.2

	-- Escalones pegados y continuos para subir sin huecos ni caídas
	for i = 0, totalSteps do
		local pPos = start + Vector3.new(0, i * stepY, -i * stepZ)
		local isGold = (i % 4 == 0)
		part(
			stairsFolder,
			Vector3.new(18, 1.4, 5.4),
			CFrame.new(pPos),
			isGold and Color3.fromRGB(255, 215, 55) or Color3.fromRGB(255, 253, 245),
			isGold and Enum.Material.Metal or Enum.Material.Marble
		)
	end

	-- Último escalón conecta directo al nivel de la meseta dejando un hueco/pasillo de entrada libre
	local topStepPos = start + Vector3.new(0, totalSteps * stepY, -totalSteps * stepZ)
	local floorTopY = topStepPos.Y + 0.7
	local center = Vector3.new(topStepPos.X, floorTopY - 2.5, topStepPos.Z - 195)

	-- Suelo del Paraíso con pasillo de entrada abierto (sin paredes ni bloques que cierren el paso)
	local skyFloor = part(m, Vector3.new(380, 5, 380), CFrame.new(center), Color3.fromRGB(255, 250, 232), Enum.Material.Marble)
	addLocalSkyLight(skyFloor, 5, 60, Color3.fromRGB(255, 246, 215))

	-- Rampa/hueco de entrada suave desde el último escalón hacia la calle de oro central
	part(
		m,
		Vector3.new(26, 1.2, 18),
		CFrame.new(topStepPos.X, floorTopY - 0.3, topStepPos.Z - 7) * CFrame.Angles(math.rad(6), 0, 0),
		Color3.fromRGB(255, 210, 45),
		Enum.Material.Metal
	)

	-- Luces locales solo arriba en el cielo (no afectan Brookhaven abajo)
	for _, lOff in ipairs({
		Vector3.new(0, 24, 0),
		Vector3.new(-85, 24, -65),
		Vector3.new(85, 24, -65),
		Vector3.new(-85, 24, 65),
		Vector3.new(85, 24, 65),
	}) do
		local lamp = part(m, Vector3.new(3, 3, 3), CFrame.new(center + lOff), Color3.fromRGB(255, 242, 185), Enum.Material.Neon, 0.35, Enum.PartType.Ball, false)
		addLocalSkyLight(lamp, 6, 60, Color3.fromRGB(255, 245, 205))
	end

	-- Calles de oro amplias y despejadas
	part(m, Vector3.new(28, 0.4, 370), CFrame.new(center + Vector3.new(0, 2.7, 0)), Color3.fromRGB(255, 205, 35), Enum.Material.Metal)
	part(m, Vector3.new(370, 0.4, 28), CFrame.new(center + Vector3.new(0, 2.7, 0)), Color3.fromRGB(255, 205, 35), Enum.Material.Metal)
	part(m, Vector3.new(16, 0.4, 350), CFrame.new(center + Vector3.new(-95, 2.7, 0)), Color3.fromRGB(245, 195, 45), Enum.Material.Metal)
	part(m, Vector3.new(16, 0.4, 350), CFrame.new(center + Vector3.new(95, 2.7, 0)), Color3.fromRGB(245, 195, 45), Enum.Material.Metal)

	-- Jardín del Paraíso
	local gardenSpots = {
		{-55, -55}, {55, -55},
		{-55, 55},  {55, 55},
		{-140, -55},{140, -55},
	}
	for _, gs in ipairs(gardenSpots) do
		local gPos = center + Vector3.new(gs[1], 2.65, gs[2])
		part(m, Vector3.new(54, 0.4, 54), CFrame.new(gPos), Color3.fromRGB(115, 215, 95), Enum.Material.Grass)
		for _, off in ipairs({{-14, -14}, {14, -14}, {-14, 14}, {14, 14}}) do
			local tBase = gPos + Vector3.new(off[1], 0.2, off[2])
			part(m, Vector3.new(2.2, 9, 2.2), CFrame.new(tBase + Vector3.new(0, 4.5, 0)), Color3.fromRGB(135, 90, 50), Enum.Material.Wood)
			part(m, Vector3.new(10, 8.5, 10), CFrame.new(tBase + Vector3.new(0, 10.5, 0)), Color3.fromRGB(125, 225, 100), Enum.Material.SmoothPlastic, 0, Enum.PartType.Ball)
		end
		for fIdx = -2, 2 do
			part(m, Vector3.new(1.5, 1.2, 1.5), CFrame.new(gPos + Vector3.new(fIdx * 6, 0.7, 0)), Color3.fromRGB(255, 230, 90), Enum.Material.Neon, 0, Enum.PartType.Ball)
			part(m, Vector3.new(1.5, 1.2, 1.5), CFrame.new(gPos + Vector3.new(0, 0.7, fIdx * 6)), Color3.fromRGB(255, 150, 195), Enum.Material.Neon, 0, Enum.PartType.Ball)
		end
	end

	-- Edificios dorados
	local bList = {
		{-95, -95, 28, 85, 28}, {95, -95, 28, 98, 28},
		{-95, 95, 26, 75, 26},  {95, 95, 30, 105, 26},
	}
	for _, b in ipairs(bList) do
		local bPos = center + Vector3.new(b[1], 2.5 + b[4] / 2, b[2])
		part(m, Vector3.new(b[3], b[4], b[5]), CFrame.new(bPos), Color3.fromRGB(250, 202, 52), Enum.Material.Metal)
		part(m, Vector3.new(b[3] * 0.72, 10, b[5] * 0.72), CFrame.new(bPos + Vector3.new(0, b[4] / 2 + 5, 0)), Color3.fromRGB(255, 235, 120), Enum.Material.Neon, 0.05, Enum.PartType.Ball)
	end

	-- Dios pequeño con pelo largo, bata, manto y halo
	local g = center + Vector3.new(0, 2.9, -24)
	local godGlow = part(m, Vector3.new(3.4, 0.5, 3.4), CFrame.new(g + Vector3.new(0, 0.25, 0)), Color3.fromRGB(245, 195, 45), Enum.Material.Metal)
	addLocalSkyLight(godGlow, 6, 55, Color3.fromRGB(255, 240, 180))
	part(m, Vector3.new(1.8, 3.0, 1.2), CFrame.new(g + Vector3.new(0, 2.0, 0)), Color3.fromRGB(255, 253, 248))
	part(m, Vector3.new(2.0, 2.4, 1.35), CFrame.new(g + Vector3.new(0, 2.3, 0.1)), Color3.fromRGB(255, 235, 175))
	part(m, Vector3.new(1.1, 1.1, 1.1), CFrame.new(g + Vector3.new(0, 4.05, 0)), Color3.fromRGB(238, 194, 160))
	part(m, Vector3.new(1.25, 1.85, 0.55), CFrame.new(g + Vector3.new(0, 3.6, 0.52)), Color3.fromRGB(245, 238, 215))
	part(m, Vector3.new(2.1, 2.1, 0.22), CFrame.new(g + Vector3.new(0, 4.2, 0.8)) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(255, 225, 85), Enum.Material.Neon, 0.12, Enum.PartType.Cylinder)

	-- Ubicación al inicio de la escalera pegada para que puedas subir sin caerte
	skySpawn = start + Vector3.new(0, 3.5, 0)
end

-- Infierno SIN sonido, con LAVA, LLAMAS en todo lado y ROCAS DE FUEGO cayendo
local function buildPortalAndFieryHell()
	stopFallingFireRocks()
	restoreBrookhavenLighting()
	local w = getWorld()
	local old = w:FindFirstChild("HellModel")
	if old then old:Destroy() end

	local m = Instance.new("Model")
	m.Name = "HellModel"
	m.Parent = w

	local pPos = getRootPos() + Vector3.new(14, 4, -8)
	part(m, Vector3.new(2, 14, 2.5), CFrame.new(pPos + Vector3.new(-5.5, 4, 0)), Color3.fromRGB(32, 10, 10), Enum.Material.Basalt)
	part(m, Vector3.new(2, 14, 2.5), CFrame.new(pPos + Vector3.new(5.5, 4, 0)), Color3.fromRGB(32, 10, 10), Enum.Material.Basalt)
	part(m, Vector3.new(13, 2, 2.5), CFrame.new(pPos + Vector3.new(0, 11, 0)), Color3.fromRGB(32, 10, 10), Enum.Material.Basalt)
	part(m, Vector3.new(13, 2, 2.5), CFrame.new(pPos + Vector3.new(0, -3, 0)), Color3.fromRGB(32, 10, 10), Enum.Material.Basalt)
	local core = part(m, Vector3.new(9, 12, 0.8), CFrame.new(pPos + Vector3.new(0, 4, 0)), Color3.fromRGB(230, 30, 10), Enum.Material.Neon, 0.2)
	addFlame(core, 18, 25)

	local hCenter = Vector3.new(1400, -140, 1400)
	part(m, Vector3.new(340, 6, 340), CFrame.new(hCenter), Color3.fromRGB(24, 12, 12), Enum.Material.Basalt)

	local lava1 = part(m, Vector3.new(330, 1.6, 48), CFrame.new(hCenter + Vector3.new(0, 3.4, -55)), Color3.fromRGB(255, 80, 0), Enum.Material.Neon)
	addFlame(lava1, 22, 25)
	local lava2 = part(m, Vector3.new(48, 1.6, 330), CFrame.new(hCenter + Vector3.new(-70, 3.4, 0)), Color3.fromRGB(255, 70, 0), Enum.Material.Neon)
	addFlame(lava2, 22, 25)
	local lava3 = part(m, Vector3.new(330, 1.6, 42), CFrame.new(hCenter + Vector3.new(0, 3.4, 80)), Color3.fromRGB(255, 85, 0), Enum.Material.Neon)
	addFlame(lava3, 22, 25)

	for gx = -150, 150, 10 do
		for gz = -150, 150, 10 do
			local fSpot = part(
				m,
				Vector3.new(6.5, 2.2, 6.5),
				CFrame.new(hCenter + Vector3.new(gx, 4.1, gz)),
				Color3.fromRGB(255, 85, 10),
				Enum.Material.Neon,
				0.2,
				nil,
				false
			)
			addFlame(fSpot, 24, 25)
		end
	end

	for _, off in ipairs({{-50, 3, 50}, {50, 3, 50}, {-50, 3, -25}, {50, 3, -25}, {0, 3, -115}, {-115, 3, 0}, {115, 3, 0}}) do
		local baseP = hCenter + Vector3.new(off[1], off[2], off[3])
		part(m, Vector3.new(8, 24, 8), CFrame.new(baseP + Vector3.new(0, 12, 0)), Color3.fromRGB(20, 11, 11), Enum.Material.Basalt)
		local topFlame = part(m, Vector3.new(10, 2.5, 10), CFrame.new(baseP + Vector3.new(0, 24.8, 0)), Color3.fromRGB(255, 90, 0), Enum.Material.Neon, 0.1, nil, false)
		addFlame(topFlame, 25, 25)
	end

	local d = hCenter + Vector3.new(0, 3, -20)
	local red = Color3.fromRGB(185, 18, 18)
	local dRed = Color3.fromRGB(125, 10, 10)
	part(m, Vector3.new(10, 2, 10), CFrame.new(d + Vector3.new(0, 1, 0)), Color3.fromRGB(35, 12, 12), Enum.Material.Basalt)
	part(m, Vector3.new(2.2, 7.5, 2.2), CFrame.new(d + Vector3.new(-2.2, 5.8, 0)), red)
	part(m, Vector3.new(2.2, 7.5, 2.2), CFrame.new(d + Vector3.new(2.2, 5.8, 0)), red)
	part(m, Vector3.new(7.2, 9.8, 4.4), CFrame.new(d + Vector3.new(0, 14.2, 0)), red)
	part(m, Vector3.new(3.5, 3.5, 3.5), CFrame.new(d + Vector3.new(0, 21.0, 0)), red)
	part(m, Vector3.new(0.85, 0.5, 0.4), CFrame.new(d + Vector3.new(-0.85, 21.2, -1.7)), Color3.fromRGB(255, 195, 0), Enum.Material.Neon)
	part(m, Vector3.new(0.85, 0.5, 0.4), CFrame.new(d + Vector3.new(0.85, 21.2, -1.7)), Color3.fromRGB(255, 195, 0), Enum.Material.Neon)
	part(m, Vector3.new(1.15, 4.8, 1.15), CFrame.new(d + Vector3.new(-2.4, 24.0, 0)) * CFrame.Angles(0, 0, math.rad(30)), Color3.fromRGB(25, 18, 18))
	part(m, Vector3.new(1.15, 4.8, 1.15), CFrame.new(d + Vector3.new(2.4, 24.0, 0)) * CFrame.Angles(0, 0, math.rad(-30)), Color3.fromRGB(25, 18, 18))
	part(m, Vector3.new(1.1, 1.1, 8.5), CFrame.new(d + Vector3.new(0, 11.5, 5.5)) * CFrame.Angles(math.rad(-20), 0, 0), dRed)
	part(m, Vector3.new(0.65, 18, 0.65), CFrame.new(d + Vector3.new(6.8, 12, -1.6)), Color3.fromRGB(255, 85, 0), Enum.Material.Metal)
	part(m, Vector3.new(4.8, 0.7, 0.7), CFrame.new(d + Vector3.new(6.8, 20.8, -1.6)), Color3.fromRGB(255, 85, 0), Enum.Material.Metal)

	hellSpawn = hCenter + Vector3.new(0, 6, 30)

	rockSpawnerConn = RunService.Heartbeat:Connect(function()
		if not m.Parent then
			stopFallingFireRocks()
			return
		end
		local now = os.clock()
		if now - lastRockSpawn >= 0.22 then
			lastRockSpawn = now
			local rx = math.random(-140, 140)
			local rz = math.random(-140, 140)
			local rSize = math.random(5, 10)
			local rock = part(
				m,
				Vector3.new(rSize, rSize, rSize),
				CFrame.new(hCenter + Vector3.new(rx, 85, rz)) * CFrame.Angles(math.random(), math.random(), math.random()),
				Color3.fromRGB(55, 22, 16),
				Enum.Material.Slate,
				0,
				nil,
				false,
				false
			)
			addFlame(rock, rSize * 2.4, 25)
			task.delay(3.2, function()
				if rock and rock.Parent then
					rock:Destroy()
				end
			end)
		end
	end)

	local busy = false
	core.Touched:Connect(function(hit)
		if busy then return end
		local c = player.Character
		if c and hit:IsDescendantOf(c) then
			busy = true
			tp(hellSpawn)
			task.delay(1.5, function() busy = false end)
		end
	end)
end

-- Arrastrar táctil
local function dragify(frame, handle)
	handle = handle or frame
	local active = false
	local startIn, startPos = nil, nil

	handle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			active = true
			startIn = inp.Position
			startPos = frame.Position
			inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then active = false end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(inp)
		if active and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = inp.Position - startIn
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

-- UI rápida PANTOJA
local sg = Instance.new("ScreenGui")
sg.Name = GUI_NAME
sg.ResetOnSpawn = false
sg.DisplayOrder = 999
sg.Parent = guiParent

local ball = Instance.new("TextButton")
ball.Size = UDim2.new(0, 56, 0, 56)
ball.Position = UDim2.new(0.08, 0, 0.25, 0)
ball.BackgroundColor3 = Color3.fromRGB(25, 27, 38)
ball.Text = "P"
ball.TextColor3 = Color3.fromRGB(255, 215, 70)
ball.Font = Enum.Font.GothamBold
ball.TextSize = 24
ball.Visible = false
ball.Parent = sg
Instance.new("UICorner", ball).CornerRadius = UDim.new(1, 0)
dragify(ball, ball)

local win = Instance.new("Frame")
win.Size = UDim2.new(0, 295, 0, 325)
win.Position = UDim2.new(0.5, -147, 0.5, -162)
win.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
win.BorderSizePixel = 0
win.Parent = sg
Instance.new("UICorner", win).CornerRadius = UDim.new(0, 12)

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 38)
bar.BackgroundColor3 = Color3.fromRGB(32, 35, 48)
bar.BorderSizePixel = 0
bar.Parent = win
Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 12)
dragify(win, bar)

local lblTitle = Instance.new("TextLabel")
lblTitle.Size = UDim2.new(1, -48, 1, 0)
lblTitle.Position = UDim2.new(0, 12, 0, 0)
lblTitle.BackgroundTransparency = 1
lblTitle.Text = "PANTOJA HUB"
lblTitle.TextColor3 = Color3.fromRGB(255, 220, 90)
lblTitle.TextXAlignment = Enum.TextXAlignment.Left
lblTitle.Font = Enum.Font.GothamBold
lblTitle.TextSize = 14
lblTitle.Parent = bar

local btnMin = Instance.new("TextButton")
btnMin.Size = UDim2.new(0, 30, 0, 30)
btnMin.Position = UDim2.new(1, -35, 0.5, -15)
btnMin.BackgroundColor3 = Color3.fromRGB(220, 60, 80)
btnMin.Text = "-"
btnMin.TextColor3 = Color3.fromRGB(255, 255, 255)
btnMin.Font = Enum.Font.GothamBold
btnMin.TextSize = 18
btnMin.Parent = bar
Instance.new("UICorner", btnMin).CornerRadius = UDim.new(0, 8)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -20, 1, -48)
body.Position = UDim2.new(0, 10, 0, 44)
body.BackgroundTransparency = 1
body.Parent = win

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = body

local function mkBtn(order, txt, col)
	local b = Instance.new("TextButton")
	b.LayoutOrder = order
	b.Size = UDim2.new(1, 0, 0, 42)
	b.BackgroundColor3 = col
	b.Text = txt
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Parent = body
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
	return b
end

local bSky = mkBtn(1, "Cielo (Paraíso + Jardín + Oro)", Color3.fromRGB(215, 165, 25))
local bRemoveStairs = mkBtn(2, "Quitar Escaleras del Cielo", Color3.fromRGB(165, 130, 20))
local bPortal = mkBtn(3, "Poner Portal (Llamas en Todo Lado)", Color3.fromRGB(185, 35, 25))
local bBoth = mkBtn(4, "Los Dos (Paraíso + Portal)", Color3.fromRGB(110, 65, 190))

local info = Instance.new("TextLabel")
info.LayoutOrder = 5
info.Size = UDim2.new(1, 0, 0, 40)
info.BackgroundTransparency = 1
info.Text = "Listo. Toca '-' para hacer bolita 'P'."
info.TextColor3 = Color3.fromRGB(185, 195, 215)
info.TextWrapped = true
info.Font = Enum.Font.Gotham
info.TextSize = 11
info.Parent = body

bSky.MouseButton1Click:Connect(function()
	stopFallingFireRocks()
	clearWorld()
	buildSkyAndParadise()
	if skySpawn then tp(skySpawn) end
	info.Text = "Escaleras pegadas y paso libre al cielo listos."
end)

bRemoveStairs.MouseButton1Click:Connect(function()
	local removed = removeSkyStairs()
	info.Text = removed and "Escaleras quitadas; el Paraíso sigue arriba." or "No había escaleras creadas para quitar."
end)

bPortal.MouseButton1Click:Connect(function()
	clearWorld()
	buildPortalAndFieryHell()
	info.Text = "Portal puesto. Infierno cubierto de llamas en todo lado."
end)

bBoth.MouseButton1Click:Connect(function()
	clearWorld()
	buildSkyAndParadise()
	buildPortalAndFieryHell()
	info.Text = "Paraíso y Portal listos."
end)

btnMin.MouseButton1Click:Connect(function()
	win.Visible = false
	ball.Position = win.Position
	ball.Visible = true
end)

ball.MouseButton1Click:Connect(function()
	ball.Visible = false
	win.Visible = true
end)
