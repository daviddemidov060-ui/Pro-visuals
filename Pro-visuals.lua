-- === VISUAL HUB v2: ЧАСТЬ 1 ===

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer
local camera = workspace.CurrentCamera
local guiParent = lp:WaitForChild("PlayerGui")

do
	local g = guiParent:FindFirstChild("VisualHub")
	if g then g:Destroy() end
	for _, o in ipairs(Lighting:GetChildren()) do
		if o.Name == "VH_FX" or o.Name == "VH_User" or o.Name == "VH_Sky" then
			o:Destroy()
		end
	end
	for _, n in ipairs({"VH_Parts", "VH_Snow"}) do
		local o = workspace:FindFirstChild(n)
		if o then o:Destroy() end
	end
end

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function corner(o, r)
	return new("UICorner", {CornerRadius = UDim.new(0, r)}, o)
end
local function tween(o, t, props)
	TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local LIGHT_PROPS = {"ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "ColorShift_Top",
	"ColorShift_Bottom", "FogColor", "FogEnd", "FogStart", "ExposureCompensation"}
local original = {}
for _, k in ipairs(LIGHT_PROPS) do original[k] = Lighting[k] end

local userCC = new("ColorCorrectionEffect", {Name = "VH_User"}, Lighting)

local C = Color3.fromRGB
local PRESETS = {
	{
		name = "Космос", cosmos = true, c1 = C(255, 70, 255), c2 = C(120, 60, 255),
		light = {ClockTime = 0, Brightness = 2, Ambient = C(90, 30, 140), OutdoorAmbient = C(130, 50, 190), FogColor = C(60, 10, 100), FogEnd = 100000},
		atmo = {Density = 0.38, Offset = 0.9, Color = C(200, 70, 255), Decay = C(150, 40, 230), Glare = 0, Haze = 2.2},
		cc = {Saturation = 0.45, Contrast = 0.25, Brightness = 0, TintColor = C(255, 205, 255)},
		bloom = {Intensity = 1.8, Size = 44, Threshold = 0.6}, rays = 0,
	},
	{
		name = "Неон-ночь", c1 = C(255, 0, 200), c2 = C(0, 200, 255),
		light = {ClockTime = 0, Brightness = 2, Ambient = C(40, 0, 80), OutdoorAmbient = C(60, 20, 110), FogColor = C(30, 0, 60), FogEnd = 900},
		atmo = {Density = 0.35, Offset = 0.1, Color = C(180, 60, 255), Decay = C(90, 0, 160), Glare = 0.4, Haze = 1.5},
		cc = {Saturation = 0.5, Contrast = 0.2, Brightness = 0, TintColor = C(255, 200, 255)},
		bloom = {Intensity = 1.2, Size = 40, Threshold = 0.8}, rays = 0.1,
	},
	{
		name = "Закат", c1 = C(255, 120, 60), c2 = C(255, 60, 140),
		light = {ClockTime = 17.8, Brightness = 3, Ambient = C(90, 50, 50), OutdoorAmbient = C(140, 90, 80), ColorShift_Top = C(255, 150, 80)},
		atmo = {Density = 0.3, Offset = 0.2, Color = C(255, 170, 120), Decay = C(255, 110, 70), Glare = 1, Haze = 1.2},
		cc = {Saturation = 0.35, Contrast = 0.1, Brightness = 0, TintColor = C(255, 225, 200)},
		bloom = {Intensity = 0.6, Size = 28, Threshold = 1}, rays = 0.25,
	},
	{
		name = "Киберпанк", c1 = C(0, 255, 220), c2 = C(255, 0, 100),
		light = {ClockTime = 23, Brightness = 1.5, Ambient = C(0, 40, 60), OutdoorAmbient = C(20, 10, 60)},
		atmo = {Density = 0.4, Offset = 0, Color = C(0, 150, 200), Decay = C(255, 0, 90), Glare = 0.3, Haze = 2},
		cc = {Saturation = 0.6, Contrast = 0.3, Brightness = 0, TintColor = C(210, 240, 255)},
		bloom = {Intensity = 1.5, Size = 45, Threshold = 0.7}, rays = 0,
		dof = {FarIntensity = 0.25, FocusDistance = 60, InFocusRadius = 40, NearIntensity = 0},
	},
	{
		name = "Нежный сон", c1 = C(255, 182, 230), c2 = C(180, 200, 255),
		light = {ClockTime = 15, Brightness = 3, Ambient = C(150, 130, 170), OutdoorAmbient = C(190, 170, 210)},
		atmo = {Density = 0.25, Offset = 0.1, Color = C(255, 210, 240), Decay = C(200, 170, 255), Glare = 0.3, Haze = 0.8},
		cc = {Saturation = 0.2, Contrast = -0.05, Brightness = 0.05, TintColor = C(255, 235, 250)},
		bloom = {Intensity = 0.9, Size = 35, Threshold = 0.9}, rays = 0.15,
	},
	{
		name = "Реализм", c1 = C(120, 190, 255), c2 = C(255, 240, 200),
		light = {ClockTime = 14, Brightness = 3, ExposureCompensation = 0.2, Ambient = C(70, 70, 70), OutdoorAmbient = C(120, 120, 120)},
		atmo = {Density = 0.3, Offset = 0.25, Color = C(199, 214, 235), Decay = C(106, 112, 125), Glare = 0.2, Haze = 0.6},
		cc = {Saturation = 0.15, Contrast = 0.15, Brightness = 0, TintColor = C(255, 255, 255)},
		bloom = {Intensity = 0.4, Size = 24, Threshold = 1.8}, rays = 0.2,
		dof = {FarIntensity = 0.1, FocusDistance = 80, InFocusRadius = 60, NearIntensity = 0},
	},
	{
		name = "Зима", c1 = C(180, 230, 255), c2 = C(255, 255, 255),
		light = {ClockTime = 11, Brightness = 2.5, Ambient = C(110, 130, 160), OutdoorAmbient = C(170, 190, 220)},
		atmo = {Density = 0.45, Offset = 0, Color = C(220, 235, 255), Decay = C(180, 210, 240), Glare = 0, Haze = 2},
		cc = {Saturation = -0.15, Contrast = 0.1, Brightness = 0, TintColor = C(220, 240, 255)},
		bloom = {Intensity = 0.5, Size = 30, Threshold = 1.5}, rays = 0.1,
	},
	{
		name = "Кровавая луна", c1 = C(255, 30, 30), c2 = C(90, 0, 0),
		light = {ClockTime = 0, Brightness = 1.5, Ambient = C(60, 0, 0), OutdoorAmbient = C(80, 10, 10), FogColor = C(40, 0, 0), FogEnd = 700},
		atmo = {Density = 0.45, Offset = 0, Color = C(200, 30, 30), Decay = C(120, 0, 0), Glare = 0.2, Haze = 2.2},
		cc = {Saturation = 0.2, Contrast = 0.3, Brightness = 0, TintColor = C(255, 190, 190)},
		bloom = {Intensity = 0.8, Size = 30, Threshold = 0.9}, rays = 0,
	},
	{
		name = "Матрица", c1 = C(0, 255, 90), c2 = C(0, 80, 30),
		light = {ClockTime = 0, Brightness = 1.2, Ambient = C(0, 50, 10), OutdoorAmbient = C(0, 70, 20)},
		atmo = {Density = 0.4, Offset = 0, Color = C(0, 160, 60), Decay = C(0, 90, 30), Glare = 0, Haze = 1.8},
		cc = {Saturation = -0.1, Contrast = 0.35, Brightness = 0, TintColor = C(180, 255, 200)},
		bloom = {Intensity = 1, Size = 30, Threshold = 0.8}, rays = 0,
	},
}

local accent = {PRESETS[1].c1, PRESETS[1].c2}
local accentGradients = {}
local function regAccent(g)
	g.Color = ColorSequence.new(accent[1], accent[2])
	table.insert(accentGradients, g)
end
local function setAccent(c1, c2)
	accent = {c1, c2}
	for _, g in ipairs(accentGradients) do
		g.Color = ColorSequence.new(c1, c2)
	end
end
-- === VISUAL HUB v2: ЧАСТЬ 2 ===

local hiddenAtmos = {}

local function addFx(class, props)
	local o = Instance.new(class)
	o.Name = "VH_FX"
	for k, v in pairs(props) do o[k] = v end
	o.Parent = Lighting
	return o
end

local function clearFX()
	for _, o in ipairs(Lighting:GetChildren()) do
		if o.Name == "VH_FX" then o:Destroy() end
	end
end

local function resetLighting()
	clearFX()
	for k, v in pairs(original) do Lighting[k] = v end
	for _, a in ipairs(hiddenAtmos) do a.Parent = Lighting end
	table.clear(hiddenAtmos)
end

local function applyPreset(p)
	clearFX()
	for k, v in pairs(original) do Lighting[k] = v end
	for k, v in pairs(p.light) do Lighting[k] = v end
	for _, o in ipairs(Lighting:GetChildren()) do
		if o:IsA("Atmosphere") then
			table.insert(hiddenAtmos, o)
			o.Parent = nil
		end
	end
	addFx("Atmosphere", p.atmo)
	addFx("ColorCorrectionEffect", p.cc)
	addFx("BloomEffect", p.bloom)
	if p.rays and p.rays > 0 then
		addFx("SunRaysEffect", {Intensity = p.rays, Spread = 0.8})
	end
	if p.dof then
		addFx("DepthOfFieldEffect", p.dof)
	end
	setAccent(p.c1, p.c2)
end

local State = {trail = false, glow = false, aura = false, rainbow = false, snow = false}
local charObjs = {}
local trailObj, glowObj, auraObj = nil, nil, nil

local function clearChar()
	for _, o in ipairs(charObjs) do
		pcall(function() o:Destroy() end)
	end
	table.clear(charObjs)
	trailObj, glowObj, auraObj = nil, nil, nil
end

local function buildChar()
	clearChar()
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	if State.trail then
		local a0 = new("Attachment", {Position = Vector3.new(0, 1, 0)}, hrp)
		local a1 = new("Attachment", {Position = Vector3.new(0, -1, 0)}, hrp)
		trailObj = new("Trail", {
			Attachment0 = a0, Attachment1 = a1, Lifetime = 0.7, LightEmission = 1,
			Color = ColorSequence.new(accent[1], accent[2]),
			Transparency = NumberSequence.new(0, 1),
		}, hrp)
		table.insert(charObjs, a0)
		table.insert(charObjs, a1)
		table.insert(charObjs, trailObj)
	end
	if State.glow then
		glowObj = new("Highlight", {
			FillColor = accent[1], OutlineColor = accent[2],
			FillTransparency = 0.65, OutlineTransparency = 0,
		}, char)
		table.insert(charObjs, glowObj)
	end
	if State.aura then
		auraObj = new("ParticleEmitter", {
			Texture = "rbxasset://textures/particles/sparkles_main.dll",
			Rate = 40, Lifetime = NumberRange.new(1, 2), Speed = NumberRange.new(1, 3),
			SpreadAngle = Vector2.new(180, 180), LightEmission = 1,
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
			Color = ColorSequence.new(accent[1], accent[2]),
		}, hrp)
		table.insert(charObjs, auraObj)
	end
end

lp.CharacterAdded:Connect(function()
	task.wait(0.5)
	buildChar()
end)

RunService.Heartbeat:Connect(function()
	if not State.rainbow then return end
	local h = (tick() % 5) / 5
	local c1 = Color3.fromHSV(h, 1, 1)
	local c2 = Color3.fromHSV((h + 0.3) % 1, 1, 1)
	if trailObj then trailObj.Color = ColorSequence.new(c1, c2) end
	if glowObj then
		glowObj.FillColor = c1
		glowObj.OutlineColor = c2
	end
	if auraObj then auraObj.Color = ColorSequence.new(c1, c2) end
end)

local snowPart = new("Part", {
	Name = "VH_Snow", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
	Transparency = 1, Size = Vector3.new(80, 1, 80),
}, nil)
local snowEmitter = new("ParticleEmitter", {
	Texture = "rbxasset://textures/particles/sparkles_main.dll", Rate = 0,
	Lifetime = NumberRange.new(6, 8), Speed = NumberRange.new(8, 14),
	EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(10, 10),
	Size = NumberSequence.new(0.35), LightEmission = 0.6,
	Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0.1), NumberSequenceKeypoint.new(1, 1)}),
	Acceleration = Vector3.new(2, 0, 0),
}, snowPart)

RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	if State.snow and cam then
		snowPart.Parent = workspace
		snowPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, 35, 0))
	end
end)

local function setSnow(on)
	State.snow = on
	snowEmitter.Rate = on and 250 or 0
	if not on then snowPart.Parent = nil end
end
-- === VISUAL HUB v2: ЧАСТЬ 3 (космос, кольца, крылья) ===

local partsFolder = new("Folder", {Name = "VH_Parts"}, workspace)
local hiddenSkies = {}
local skyObj, planet, planetRing = nil, nil, nil
local wingParts = {}
local ringList = {}
local toggleSetters = {}

local function partProps(extra)
	local p = {Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false}
	for k, v in pairs(extra) do p[k] = v end
	return p
end

local function setSky(on)
	if skyObj then
		skyObj:Destroy()
		skyObj = nil
	end
	if planet then
		planet:Destroy()
		planet = nil
	end
	if planetRing then
		planetRing:Destroy()
		planetRing = nil
	end
	if on then
		for _, o in ipairs(Lighting:GetChildren()) do
			if o:IsA("Sky") then
				table.insert(hiddenSkies, o)
				o.Parent = nil
			end
		end
		skyObj = new("Sky", {
			Name = "VH_Sky",
			SkyboxBk = "", SkyboxDn = "", SkyboxFt = "", SkyboxLf = "", SkyboxRt = "", SkyboxUp = "",
			StarCount = 5000, SunAngularSize = 0, MoonAngularSize = 0, CelestialBodiesShown = true,
		}, Lighting)
		planet = new("Part", partProps({
			Name = "VH_Planet", Shape = Enum.PartType.Ball, Size = Vector3.new(260, 260, 260),
			Material = Enum.Material.Neon, Color = C(170, 60, 255),
		}), partsFolder)
		planetRing = new("Part", partProps({
			Name = "VH_PlanetRing", Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 520, 520),
			Material = Enum.Material.Neon, Color = C(255, 120, 255), Transparency = 0.6,
		}), partsFolder)
	else
		for _, s in ipairs(hiddenSkies) do s.Parent = Lighting end
		table.clear(hiddenSkies)
	end
end

local function setRings(on)
	for _, r in ipairs(ringList) do r.part:Destroy() end
	table.clear(ringList)
	if not on then return end
	local defs = {{7, 1}, {10, -1.4}, {13, 0.8}}
	for idx, d in ipairs(defs) do
		local part = new("Part", partProps({
			Name = "VH_Ring", Size = Vector3.new(d[1], 0.05, d[1]), Transparency = 1,
		}), partsFolder)
		local sg = new("SurfaceGui", {
			Face = Enum.NormalId.Top, CanvasSize = Vector2.new(512, 512),
			LightInfluence = 0, Brightness = 2,
		}, part)
		local fr = new("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1}, sg)
		new("UICorner", {CornerRadius = UDim.new(0.5, 0)}, fr)
		local st = new("UIStroke", {Thickness = 14, Color = C(255, 255, 255)}, fr)
		local gr = new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.22, 0),
				NumberSequenceKeypoint.new(0.25, 1), NumberSequenceKeypoint.new(0.5, 1),
				NumberSequenceKeypoint.new(0.52, 0), NumberSequenceKeypoint.new(0.72, 0),
				NumberSequenceKeypoint.new(0.75, 1), NumberSequenceKeypoint.new(1, 1),
			}),
		}, st)
		table.insert(ringList, {part = part, grad = gr, speed = d[2], idx = idx})
	end
end

local function setWings(on)
	for _, w in ipairs(wingParts) do w.part:Destroy() end
	table.clear(wingParts)
	if not on then return end
	local lens = {2.6, 3.6, 4.6, 5.4, 4.8, 3.8, 2.8}
	for side = -1, 1, 2 do
		for i, len in ipairs(lens) do
			local part = new("Part", partProps({
				Name = "VH_Feather", Size = Vector3.new(0.55, len, 0.06),
				Material = Enum.Material.Neon, Transparency = 0.2,
			}), partsFolder)
			table.insert(wingParts, {part = part, side = side, i = i, len = len, n = #lens})
		end
	end
end

RunService.RenderStepped:Connect(function()
	local t = tick()
	local cam = workspace.CurrentCamera
	if planet and planetRing and cam then
		local pos = cam.CFrame.Position + Vector3.new(700, 380, -900)
		planet.CFrame = CFrame.new(pos)
		planetRing.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(18), 0, math.rad(90))
	end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	for _, r in ipairs(ringList) do
		r.part.CFrame = CFrame.new(hrp.Position - Vector3.new(0, 2.9 - r.idx * 0.03, 0))
		r.grad.Rotation = (t * r.speed * 90) % 360
	end

	local flap = math.rad(22 + 10 * math.sin(t * 2.5))
	for _, w in ipairs(wingParts) do
		local s = w.side
		local a = math.rad(15 + (w.i - 1) * (95 / (w.n - 1)) + 3 * math.sin(t * 3 + w.i))
		local base = hrp.CFrame * CFrame.new(s * 0.5, 0.6, 0.6) * CFrame.Angles(math.rad(-12), -s * flap, 0)
		w.part.CFrame = base * CFrame.Angles(0, 0, -s * a) * CFrame.new(0, w.len / 2, 0)
		w.part.Color = accent[1]:Lerp(accent[2], (w.i - 1) / (w.n - 1))
	end
end)
-- === VISUAL HUB v2: ЧАСТЬ 4 (окно, вкладки, карточки) ===

local gui = new("ScreenGui", {
	Name = "VisualHub", ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true,
}, guiParent)

local main = new("Frame", {
	Name = "Main", Size = UDim2.new(0, 520, 0, 330), Position = UDim2.new(0.5, -260, 0.5, -165),
	BackgroundColor3 = C(14, 14, 24), BorderSizePixel = 0, Active = true,
}, gui)
corner(main, 16)
new("UIGradient", {Color = ColorSequence.new(C(24, 20, 42), C(10, 10, 18)), Rotation = 60}, main)
new("UIScale", {Scale = math.clamp(camera.ViewportSize.X / 720, 0.6, 1)}, main)

local mainStroke = new("UIStroke", {Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = C(255, 255, 255)}, main)
local strokeGrad = new("UIGradient", {}, mainStroke)
regAccent(strokeGrad)
RunService.RenderStepped:Connect(function()
	strokeGrad.Rotation = (tick() * 60) % 360
end)

local header = new("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1}, main)
local title = new("TextLabel", {
	Text = "✦  VISUAL HUB", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = C(255, 255, 255),
	BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0, 0), Size = UDim2.new(0.6, 0, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
}, header)
regAccent(new("UIGradient", {}, title))

local closeBtn = new("TextButton", {
	Text = "✕", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C(255, 255, 255),
	BackgroundColor3 = C(255, 255, 255), BackgroundTransparency = 0.9,
	Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, -42, 0, 8), AutoButtonColor = false,
}, header)
corner(closeBtn, 10)

local function makeDraggable(handle, target)
	local dragging = false
	local startPos, startInput
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startInput = i.Position
			startPos = target.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startInput
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end
makeDraggable(header, main)

local sidebar = new("Frame", {
	Size = UDim2.new(0, 120, 1, -62), Position = UDim2.new(0, 12, 0, 50), BackgroundTransparency = 1,
}, main)
new("UIListLayout", {Padding = UDim.new(0, 8)}, sidebar)

local content = new("Frame", {
	Size = UDim2.new(1, -154, 1, -62), Position = UDim2.new(0, 142, 0, 50),
	BackgroundTransparency = 1, ClipsDescendants = true,
}, main)

local pages = {}
local tabs = {}

local function makePage(name)
	local sf = new("ScrollingFrame", {
		Name = name, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(), Visible = false,
	}, content)
	new("UIPadding", {PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 6)}, sf)
	pages[name] = sf
	return sf
end

local function selectTab(name)
	for n, pg in pairs(pages) do pg.Visible = (n == name) end
	for n, t in pairs(tabs) do
		local active = (n == name)
		tween(t.btn, 0.2, {BackgroundTransparency = active and 0 or 0.92})
		t.grad.Enabled = active
		t.btn.TextColor3 = active and C(255, 255, 255) or C(170, 170, 190)
	end
end

local function makeTab(name, icon)
	local b = new("TextButton", {
		Text = icon .. "  " .. name, Font = Enum.Font.GothamMedium, TextSize = 14,
		TextColor3 = C(170, 170, 190), BackgroundColor3 = C(255, 255, 255), BackgroundTransparency = 0.92,
		Size = UDim2.new(1, 0, 0, 38), AutoButtonColor = false, TextXAlignment = Enum.TextXAlignment.Left,
	}, sidebar)
	corner(b, 10)
	new("UIPadding", {PaddingLeft = UDim.new(0, 12)}, b)
	local g = new("UIGradient", {Enabled = false}, b)
	regAccent(g)
	tabs[name] = {btn = b, grad = g}
	b.MouseButton1Click:Connect(function() selectTab(name) end)
end

makeTab("Пресеты", "🎨")
makeTab("Эффекты", "✨")
makeTab("Настройки", "⚙")

local pPresets = makePage("Пресеты")
new("UIGridLayout", {
	CellSize = UDim2.new(0.5, -6, 0, 78), CellPadding = UDim2.new(0, 10, 0, 10),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, pPresets)

local cards = {}
local function makeCard(name, c1, c2, order, onClick)
	local btn = new("TextButton", {
		Text = "", BackgroundColor3 = C(255, 255, 255), AutoButtonColor = false, LayoutOrder = order,
	}, pPresets)
	corner(btn, 14)
	new("UIGradient", {Color = ColorSequence.new(c1, c2), Rotation = 35}, btn)
	local st = new("UIStroke", {Color = C(255, 255, 255), Thickness = 2.5, Transparency = 1}, btn)
	local shade = new("Frame", {
		Size = UDim2.new(1, 0, 0.5, 0), Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = C(0, 0, 0), BorderSizePixel = 0,
	}, btn)
	corner(shade, 14)
	new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new(1, 0.35)}, shade)
	new("TextLabel", {
		Text = name, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C(255, 255, 255),
		BackgroundTransparency = 1, Size = UDim2.new(1, -16, 0, 24), Position = UDim2.new(0, 10, 1, -28),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, btn)
	btn.MouseButton1Click:Connect(onClick)
	cards[name] = st
	return btn
end

local function highlightCard(name)
	for n, st in pairs(cards) do
		tween(st, 0.2, {Transparency = (n == name) and 0 or 1})
	end
end

for i, p in ipairs(PRESETS) do
	makeCard(p.name, p.c1, p.c2, i, function()
		applyPreset(p)
		highlightCard(p.name)
		if p.cosmos then
			toggleSetters.sky(true)
			toggleSetters.rings(true)
			toggleSetters.wings(true)
		else
			toggleSetters.sky(false)
		end
		buildChar()
	end)
end
makeCard("Сбросить", C(70, 70, 90), C(30, 30, 45), 100, function()
	resetLighting()
	highlightCard("")
	toggleSetters.sky(false)
end)
-- === VISUAL HUB v2: ЧАСТЬ 5 (переключатели, ползунки, запуск) ===

local function makeRow(page, order, height)
	local r = new("Frame", {
		Size = UDim2.new(1, 0, 0, height or 42), BackgroundColor3 = C(255, 255, 255),
		BackgroundTransparency = 0.94, LayoutOrder = order,
	}, page)
	corner(r, 12)
	return r
end

local function makeToggle(page, order, text, default, callback)
	local r = makeRow(page, order)
	new("TextLabel", {
		Text = text, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = C(230, 230, 245),
		BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(1, -80, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, r)
	local sw = new("TextButton", {
		Text = "", Size = UDim2.new(0, 44, 0, 24), Position = UDim2.new(1, -58, 0.5, -12),
		BackgroundColor3 = C(70, 70, 90), AutoButtonColor = false,
	}, r)
	corner(sw, 12)
	local knob = new("Frame", {
		Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(0, 3, 0.5, -9), BackgroundColor3 = C(255, 255, 255),
	}, sw)
	corner(knob, 9)
	local on = default
	local function render()
		tween(knob, 0.18, {Position = on and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)})
		tween(sw, 0.18, {BackgroundColor3 = on and accent[1] or C(70, 70, 90)})
	end
	render()
	sw.MouseButton1Click:Connect(function()
		on = not on
		render()
		callback(on)
	end)
	return function(v)
		on = v
		render()
		callback(v)
	end
end

local function makeSlider(page, order, text, min, max, default, decimals, callback)
	local r = makeRow(page, order, 56)
	new("TextLabel", {
		Text = text, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = C(230, 230, 245),
		BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 6), Size = UDim2.new(0.6, 0, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, r)
	local val = new("TextLabel", {
		Text = tostring(default), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C(255, 255, 255),
		BackgroundTransparency = 1, Position = UDim2.new(0.6, 0, 0, 6), Size = UDim2.new(0.4, -14, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, r)
	local bar = new("Frame", {
		Size = UDim2.new(1, -28, 0, 6), Position = UDim2.new(0, 14, 0, 38),
		BackgroundColor3 = C(60, 60, 80), BorderSizePixel = 0,
	}, r)
	corner(bar, 3)
	local fill = new("Frame", {
		Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
		BackgroundColor3 = C(255, 255, 255), BorderSizePixel = 0,
	}, bar)
	corner(fill, 3)
	regAccent(new("UIGradient", {}, fill))
	local knob = new("Frame", {
		Size = UDim2.new(0, 14, 0, 14), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = C(255, 255, 255),
	}, fill)
	corner(knob, 7)

	local dragging = false
	local function setFromX(x)
		local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		local v = min + (max - min) * rel
		local m = 10 ^ decimals
		v = math.floor(v * m + 0.5) / m
		fill.Size = UDim2.new(rel, 0, 1, 0)
		val.Text = tostring(v)
		callback(v)
	end
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFromX(i.Position.X)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			setFromX(i.Position.X)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local pFx = makePage("Эффекты")
new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, pFx)

makeToggle(pFx, 1, "Светящийся след", false, function(v)
	State.trail = v
	buildChar()
end)
makeToggle(pFx, 2, "Подсветка персонажа", false, function(v)
	State.glow = v
	buildChar()
end)
makeToggle(pFx, 3, "Аура из частиц", false, function(v)
	State.aura = v
	buildChar()
end)
makeToggle(pFx, 4, "Радужные цвета", false, function(v)
	State.rainbow = v
	if not v then buildChar() end
end)
makeToggle(pFx, 5, "Снег / частицы в воздухе", false, setSnow)
toggleSetters.sky = makeToggle(pFx, 6, "Космос: небо, звёзды, планета", false, setSky)
toggleSetters.rings = makeToggle(pFx, 7, "Кольца вокруг персонажа", false, setRings)
toggleSetters.wings = makeToggle(pFx, 8, "Неоновые крылья", false, setWings)

local pSet = makePage("Настройки")
new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, pSet)

makeSlider(pSet, 1, "Время суток", 0, 24, math.floor(Lighting.ClockTime * 10) / 10, 1, function(v) Lighting.ClockTime = v end)
makeSlider(pSet, 2, "Яркость", 0, 6, math.floor(Lighting.Brightness * 10) / 10, 1, function(v) Lighting.Brightness = v end)
makeSlider(pSet, 3, "Насыщенность", -1, 2, 0, 2, function(v) userCC.Saturation = v end)
makeSlider(pSet, 4, "Контраст", -1, 1, 0, 2, function(v) userCC.Contrast = v end)
makeSlider(pSet, 5, "Поле зрения (FOV)", 40, 120, math.floor(camera.FieldOfView), 0, function(v) camera.FieldOfView = v end)

new("TextLabel", {
	Text = "RightShift или кнопка ✦ — скрыть/показать панель",
	Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C(140, 140, 165), BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 99,
}, pSet)

local fab = new("TextButton", {
	Text = "✦", Font = Enum.Font.GothamBold, TextSize = 22, TextColor3 = C(255, 255, 255),
	BackgroundColor3 = C(255, 255, 255), Size = UDim2.new(0, 46, 0, 46), Position = UDim2.new(0, 14, 0.5, -23),
	AutoButtonColor = false, Visible = false, ZIndex = 5,
}, gui)
corner(fab, 23)
regAccent(new("UIGradient", {Rotation = 45}, fab))
makeDraggable(fab, fab)

local function setOpen(open)
	main.Visible = open
	fab.Visible = not open
end
closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)
fab.MouseButton1Click:Connect(function() setOpen(true) end)
UIS.InputBegan:Connect(function(i, gp)
	if not gp and i.KeyCode == Enum.KeyCode.RightShift then
		setOpen(not main.Visible)
	end
end)

-- Запуск: сразу включаем Космос
selectTab("Пресеты")
applyPreset(PRESETS[1])
highlightCard(PRESETS[1].name)
toggleSetters.sky(true)
toggleSetters.rings(true)
toggleSetters.wings(true)

pcall(function()
	game:GetService("StarterGui"):SetCore("SendNotification", {
		Title = "Visual Hub", Text = "Загружено! Кнопка ✦ откроет панель.", Duration = 5,
	})
end)
