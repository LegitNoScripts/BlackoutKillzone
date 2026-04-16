-- ============================================================
-- KEY SYSTEM
-- ============================================================
-- Key is hashed so it cant be read directly
local function hashStr(s)
	local h = 0
	for i = 1, #s do
		h = (h * 31 + string.byte(s, i)) % 2147483647
	end
	return h
end
local VALID_HASH = 85663505
local keyFile   = "MeteorClient/key.cfg"

local function checkKey()
	-- Check if key is saved
	local saved = pcall(function()
		if isfile(keyFile) then
			local k = readfile(keyFile)
			if hashStr(k) == VALID_HASH then return true end
		end
	end)

	-- Show key input UI
	local keyGui = Instance.new("ScreenGui")
	keyGui.Name = "MeteorKeySystem"
	keyGui.ResetOnSpawn = false
	keyGui.DisplayOrder = 9999
	keyGui.Parent = game:GetService("CoreGui")

	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(0, 340, 0, 180)
	bg.Position = UDim2.new(0.5, -170, 0.5, -90)
	bg.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
	bg.BorderSizePixel = 0
	bg.Parent = keyGui
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 8)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 50, 50)
	stroke.Thickness = 1.5
	stroke.Parent = bg

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 40)
	title.BackgroundTransparency = 1
	title.Text = "Meteor Client — Key Required"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 16
	title.Parent = bg

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, 0, 0, 20)
	sub.Position = UDim2.new(0, 0, 0, 40)
	sub.BackgroundTransparency = 1
	sub.Text = "Enter your key below"
	sub.TextColor3 = Color3.fromRGB(150, 150, 150)
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 13
	sub.Parent = bg

	local input = Instance.new("TextBox")
	input.Size = UDim2.new(0.85, 0, 0, 36)
	input.Position = UDim2.new(0.075, 0, 0, 72)
	input.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
	input.BorderSizePixel = 0
	input.Text = ""
	input.PlaceholderText = "Enter key..."
	input.TextColor3 = Color3.fromRGB(255, 255, 255)
	input.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
	input.Font = Enum.Font.GothamBold
	input.TextSize = 15
	input.ClearTextOnFocus = true
	input.Parent = bg
	Instance.new("UICorner", input).CornerRadius = UDim.new(0, 6)

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, 0, 0, 20)
	status.Position = UDim2.new(0, 0, 0, 118)
	status.BackgroundTransparency = 1
	status.Text = ""
	status.TextColor3 = Color3.fromRGB(255, 80, 80)
	status.Font = Enum.Font.Gotham
	status.TextSize = 12
	status.Parent = bg

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.85, 0, 0, 32)
	btn.Position = UDim2.new(0.075, 0, 0, 138)
	btn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
	btn.BorderSizePixel = 0
	btn.Text = "Submit"
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 14
	btn.Parent = bg
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	local success = false
	local event = Instance.new("BindableEvent")

	btn.MouseButton1Click:Connect(function()
		if hashStr(input.Text) == VALID_HASH then
			success = true
			pcall(function()
				if not isfolder("MeteorClient") then makefolder("MeteorClient") end
				writefile(keyFile, input.Text)
			end)
			status.TextColor3 = Color3.fromRGB(80, 220, 80)
			status.Text = "Key accepted!"
			task.wait(0.8)
			keyGui:Destroy()
			event:Fire()
		else
			status.Text = "Invalid key!"
			input.Text = ""
		end
	end)

	event.Event:Wait()
	event:Destroy()
	return success
end

-- Check saved key first
local keyValid = false
pcall(function()
	if isfile(keyFile) then
		local k = readfile(keyFile)
		if hashStr(k) == VALID_HASH then keyValid = true end
	end
end)

if not keyValid then
	keyValid = checkKey()
end

if not keyValid then return end

-- ============================================================
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local LocalPlayer      = Players.LocalPlayer
local Camera           = workspace.CurrentCamera

-- ============================================================
-- SETTINGS TABLES
-- ============================================================
local Settings = {
	Enabled     = true,
	WallCheck   = false,
	TeamCheck   = false,
	ShowFOV     = true,
	FOVRadius   = 120,
	MaxRange    = 2500,
	ShotCheck   = false,
	AutoFire    = false,
	AimTarget   = "Head",
	Smoothness  = 100,
	RandTarget  = false,
	HeadChance  = 77,
}

local ESPSettings = {
	Boxes      = false,
	Tracers    = false,
	HealthBars = false,
	ShowDead   = false,
	ShowWeapon = false,
	FullBright = false,
	TeamCheck  = false,
	BoxColor    = Color3.fromRGB(255, 50,  50),
	TracerColor = Color3.fromRGB(255, 50,  50),
	NameColor   = Color3.fromRGB(255, 255, 255),
	DistColor   = Color3.fromRGB(255, 255, 255),
	ShowName    = true,
	ShowDist    = true,
	ShowInfo    = false,
	WeapColor   = Color3.fromRGB(255, 200, 80),
	NPCBoxColor = Color3.fromRGB(255, 140, 0),
	NPCTracColor= Color3.fromRGB(255, 140, 0),
	BagColor    = Color3.fromRGB(0,   255, 200),
	GuardColor    = Color3.fromRGB(255, 80,  80),
	SkeletonColor = Color3.fromRGB(255, 255, 255),
}

local NPCSettings = {
	Enabled    = false,
	WallCheck  = false,
	FOVRadius  = 120,
	MaxRange   = 500,
	Smoothness = 1,
	ESPBoxes   = false,
	ESPTracers = false,
	ESPHealth  = false,
	ESPNames   = false,
	ESPMerchant = false,
	ESPBroker   = false,
	ESPOtherNPC = false,
	ESPGuard    = false,
}

-- ============================================================
-- STATE
-- ============================================================
local isLocked        = false
local lockedTarget    = nil
local m2Held          = false
local wallOccludedFor = 0
local WALL_GRACE      = 0.05

local npcLocked   = false
local npcTarget   = nil
local npcOccluded = 0
local knownNPCs   = {}
local whitelist   = {}

-- ============================================================
-- SAVE / LOAD
-- ============================================================
local SAVE_DIR = "HeadLock/"
local CFG_EXT  = ".cfg"

local function ensureDir()
	pcall(function()
		if not isfolder(SAVE_DIR) then makefolder(SAVE_DIR) end
	end)
end

local function encode(t)
	local out = {}
	for k, v in pairs(t) do
		local tv = type(v)
		if tv == "boolean" then
			out[#out+1] = k .. "=" .. (v and "1" or "0")
		elseif tv == "number" then
			out[#out+1] = k .. "=" .. tostring(v)
		elseif tv == "string" then
			out[#out+1] = k .. "=" .. v
		end
	end
	return table.concat(out, ";")
end

local function decode(str, target)
	for pair in (str .. ";"):gmatch("(.-);") do
		local k, v = pair:match("^(.-)=(.+)$")
		if k and v and target[k] ~= nil then
			if type(target[k]) == "boolean" then
				target[k] = (v == "1")
			elseif type(target[k]) == "number" then
				target[k] = tonumber(v) or target[k]
			elseif type(target[k]) == "string" then
				target[k] = v
			end
		end
	end
end

local function listConfigs()
	local files = {}
	pcall(function()
		ensureDir()
		for _, f in ipairs(listfiles(SAVE_DIR)) do
			local name = f:match("([^/\\]+)" .. CFG_EXT .. "$")
			if name then table.insert(files, name) end
		end
	end)
	return files
end

local function saveConfig(name)
	ensureDir()
	local wlList = {}
	for n in pairs(whitelist) do wlList[#wlList+1] = n end
	local blob = encode(Settings) .. "\n"
		.. encode(ESPSettings) .. "\n"
		.. encode(NPCSettings) .. "\n"
		.. table.concat(wlList, ",")
	writefile(SAVE_DIR .. name .. CFG_EXT, blob)
end

local uiRefreshFns = {}

local function loadConfig(name, refreshUI)
	local ok, raw = pcall(readfile, SAVE_DIR .. name .. CFG_EXT)
	if not ok or not raw or raw == "" then return false end
	local lines = {}
	for l in (raw .. "\n"):gmatch("(.-)\n") do lines[#lines+1] = l end
	if lines[1] then decode(lines[1], Settings)    end
	if lines[2] then decode(lines[2], ESPSettings) end
	if lines[3] then decode(lines[3], NPCSettings) end
	if lines[4] and lines[4] ~= "" then
		for n in lines[4]:gmatch("[^,]+") do whitelist[n] = true end
	end
	if refreshUI then
		for _, fn in ipairs(uiRefreshFns) do pcall(fn) end
		pcall(updateFOVCircle)
	end
	return true
end

-- Auto-load "default" on start (only if enabled in settings)
local defaultLoaded = false
local autoLoadEnabled = false -- toggled via UI
pcall(function()
	-- Check if auto-load preference file exists
	local ok, val = pcall(readfile, SAVE_DIR .. "autoload.cfg")
	if ok and val == "1" then autoLoadEnabled = true end
end)
if autoLoadEnabled then
	pcall(function()
		local ok, raw = pcall(readfile, SAVE_DIR .. "default" .. CFG_EXT)
		if ok and raw and raw ~= "" then
			local lines = {}
			for l in (raw .. "\n"):gmatch("(.-)\n") do lines[#lines+1] = l end
			if lines[1] then decode(lines[1], Settings)    end
			if lines[2] then decode(lines[2], ESPSettings) end
			if lines[3] then decode(lines[3], NPCSettings) end
			if lines[4] and lines[4] ~= "" then
				for n in lines[4]:gmatch("[^,]+") do whitelist[n] = true end
			end
			defaultLoaded = true
		end
	end)
end

-- ============================================================
-- TEAM / WALL CHECK HELPERS
-- ============================================================
local function isSameTeam(player)
	local ok, Teams = pcall(function() return game:GetService("Teams") end)
	if not ok or not Teams or not next(Teams:GetTeams()) then return false end
	local myTeam = LocalPlayer.Team
	if not myTeam then return false end
	return player.Team == myTeam
end

local function hasLineOfSight(targetHead, targetChar)
	local excluded = {}
	if LocalPlayer.Character then table.insert(excluded, LocalPlayer.Character) end
	if targetChar then table.insert(excluded, targetChar) end
	local origin = Camera.CFrame.Position
	local targetPos = targetHead.Position
	local currentOrigin = origin
	for _ = 1, 10 do
		local ray = RaycastParams.new()
		ray.FilterDescendantsInstances = excluded
		ray.FilterType = Enum.RaycastFilterType.Exclude
		local result = workspace:Raycast(currentOrigin, targetPos - currentOrigin, ray)
		if not result then return true end
		local part = result.Instance
		if part:IsA("BasePart") and (part.Transparency >= 0.5 or not part.CanCollide) then
			table.insert(excluded, part)
			currentOrigin = result.Position + (targetPos - currentOrigin).Unit * 0.01
		else
			return false
		end
	end
	return true
end

-- ============================================================
-- OVERLAY GUI
-- ============================================================
local overlayGui = Instance.new("ScreenGui")
overlayGui.Name = "HeadLockOverlay"
overlayGui.ResetOnSpawn = false
overlayGui.IgnoreGuiInset = true
overlayGui.DisplayOrder = 999
overlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
overlayGui.Parent = LocalPlayer.PlayerGui

local shotLabel = Instance.new("TextLabel")
shotLabel.Size = UDim2.new(0, 300, 0, 36)
shotLabel.AnchorPoint = Vector2.new(0.5, 0)
shotLabel.Position = UDim2.new(0.5, 0, 0, 12)
shotLabel.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
shotLabel.BackgroundTransparency = 0.3
shotLabel.BorderSizePixel = 0
shotLabel.Text = ""
shotLabel.TextColor3 = Color3.fromRGB(80, 220, 100)
shotLabel.TextSize = 15
shotLabel.Font = Enum.Font.GothamBold
shotLabel.Visible = false
shotLabel.ZIndex = 20
shotLabel.Parent = overlayGui
Instance.new("UICorner", shotLabel).CornerRadius = UDim.new(0, 6)
local shotStroke = Instance.new("UIStroke")
shotStroke.Color = Color3.fromRGB(80, 220, 100)
shotStroke.Thickness = 1
shotStroke.Parent = shotLabel

local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 0
fovCircle.Parent = overlayGui
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke")
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.3
fovStroke.Parent = fovCircle

function updateFOVCircle()
	fovCircle.Size = UDim2.new(0, Settings.FOVRadius * 2, 0, Settings.FOVRadius * 2)
	fovStroke.Color = isLocked and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(255, 255, 255)
	fovStroke.Transparency = isLocked and 0 or 0.3
	fovCircle.Visible = Settings.ShowFOV and Settings.Enabled
end
updateFOVCircle()

local espGui = Instance.new("ScreenGui")
espGui.Name = "ESPGui"
espGui.ResetOnSpawn = false
espGui.IgnoreGuiInset = false
espGui.DisplayOrder = 998
espGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
espGui.Parent = LocalPlayer.PlayerGui

local function makeLine(color, thickness)
	local f = Instance.new("Frame")
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Visible = false
	f.Parent = espGui
	return f
end

local function updateLine(frame, x1, y1, x2, y2, thickness)
	local dx, dy = x2-x1, y2-y1
	local len = math.sqrt(dx*dx + dy*dy)
	if len < 1 then frame.Visible = false return end
	frame.Size = UDim2.new(0, len, 0, thickness)
	frame.Position = UDim2.new(0, (x1+x2)/2, 0, (y1+y2)/2)
	frame.Rotation = math.deg(math.atan2(dy, dx))
	frame.Visible = true
end

-- ============================================================
-- AIMBOT TARGET FINDERS
-- ============================================================
local function isNPC(model)
	if not model:IsA("Model") then return false end
	if not model:FindFirstChildOfClass("Humanoid") then return false end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character == model then return false end
	end
	return true
end

local function getNPCInFOV()
	if not NPCSettings.Enabled then return nil end
	local sc = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
	local nearest, shortest = nil, math.huge
	local camPos = Camera.CFrame.Position
	for model in pairs(knownNPCs) do
		local hum  = model:FindFirstChildOfClass("Humanoid")
		local head = model:FindFirstChild("Head")
		if not hum or hum.Health <= 0 or not head or not model.Parent then continue end
		if (camPos - head.Position).Magnitude > NPCSettings.MaxRange then continue end
		if NPCSettings.WallCheck and not hasLineOfSight(head, model) then continue end
		local sp, on = Camera:WorldToScreenPoint(head.Position)
		if not on then continue end
		if (Vector2.new(sp.X, sp.Y) - sc).Magnitude > NPCSettings.FOVRadius then continue end
		local d = (camPos - head.Position).Magnitude
		if d < shortest then shortest = d; nearest = head end
	end
	return nearest
end

local function getPlayerInFOV()
	if not Settings.Enabled then return nil end
	local char = LocalPlayer.Character
	if not char then return nil end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local sc = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
	local nearest, shortest = nil, math.huge
	for _, player in ipairs(Players:GetPlayers()) do
		if player == LocalPlayer then continue end
		if Settings.TeamCheck and isSameTeam(player) then continue end
		if whitelist[player.Name:lower()] then continue end
		local pc = player.Character
		if not pc then continue end
		local head = pc:FindFirstChild("Head")
		local hum  = pc:FindFirstChildOfClass("Humanoid")
		if not head or not hum or hum.Health <= 0 then continue end
		if (root.Position - head.Position).Magnitude > Settings.MaxRange then continue end
		if Settings.WallCheck and not hasLineOfSight(head, pc) then continue end
		local sp, on = Camera:WorldToScreenPoint(head.Position)
		if not on then continue end
		if (Vector2.new(sp.X, sp.Y) - sc).Magnitude > Settings.FOVRadius then continue end
		local d = (root.Position - head.Position).Magnitude
		if d < shortest then
			shortest = d
			local hrp = pc:FindFirstChild("HumanoidRootPart")
			if Settings.RandTarget then
				nearest = (math.random(1, 100) <= Settings.HeadChance) and head or (hrp or head)
			else
				nearest = (Settings.AimTarget == "Torso" and hrp) or head
			end
		end
	end
	return nearest
end

-- ============================================================
-- M2 INPUT
-- ============================================================
UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then m2Held = true end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton2 then return end
	m2Held = false
	isLocked = false; lockedTarget = nil; wallOccludedFor = 0
	npcLocked = false; npcTarget = nil; npcOccluded = 0
	Camera.CameraType = Enum.CameraType.Custom
	updateFOVCircle()
end)

-- ============================================================
-- MAIN RENDER LOOP
-- ============================================================
RunService.RenderStepped:Connect(function(dt)
	fovCircle.Size = UDim2.new(0, Settings.FOVRadius*2, 0, Settings.FOVRadius*2)
	fovCircle.Visible = Settings.ShowFOV and Settings.Enabled

	if Settings.ShotCheck then
		local cleanTarget = nil
		for _, player in ipairs(Players:GetPlayers()) do
			if player == LocalPlayer then continue end
			if Settings.TeamCheck and isSameTeam(player) then continue end
			local pc = player.Character
			if not pc then continue end
			local head = pc:FindFirstChild("Head")
			local hum  = pc:FindFirstChildOfClass("Humanoid")
			if not head or not hum or hum.Health <= 0 then continue end
			local lr = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if lr and (lr.Position - head.Position).Magnitude > Settings.MaxRange then continue end
			if hasLineOfSight(head, pc) then cleanTarget = player.Name break end
		end
		if cleanTarget then
			shotLabel.Text = "✓  CLEAN SHOT  —  " .. cleanTarget
			shotLabel.TextColor3 = Color3.fromRGB(80,220,100)
			shotStroke.Color = Color3.fromRGB(80,220,100)
		else
			shotLabel.Text = "✗  NO CLEAN SHOT"
			shotLabel.TextColor3 = Color3.fromRGB(220,60,60)
			shotStroke.Color = Color3.fromRGB(220,60,60)
		end
		shotLabel.Visible = true
	else
		shotLabel.Visible = false
	end

	if m2Held and Settings.Enabled then
		if not isLocked then
			local f = getPlayerInFOV()
			if f then lockedTarget = f; isLocked = true; wallOccludedFor = 0; updateFOVCircle() end
		end
		if isLocked and lockedTarget then
			local hum = lockedTarget.Parent and lockedTarget.Parent:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 or not lockedTarget.Parent.Parent then
				local nx = getPlayerInFOV()
				if nx then lockedTarget = nx; wallOccludedFor = 0; updateFOVCircle()
				else isLocked = false; lockedTarget = nil; wallOccludedFor = 0; updateFOVCircle() end
			else
				if Settings.WallCheck then
					local tc = lockedTarget.Parent
					if not tc then isLocked = false; lockedTarget = nil; updateFOVCircle()
					elseif not hasLineOfSight(lockedTarget, tc) then
						wallOccludedFor += dt
						if wallOccludedFor >= WALL_GRACE then
							isLocked = false; lockedTarget = nil; wallOccludedFor = 0
							updateFOVCircle(); Camera.CameraType = Enum.CameraType.Custom
						end
					else wallOccludedFor = 0 end
				end
				if isLocked and lockedTarget then
					local targetCF = CFrame.lookAt(Camera.CFrame.Position, lockedTarget.Position)
					local alpha = math.clamp(Settings.Smoothness / 100, 0.01, 1)
					Camera.CFrame = Camera.CFrame:Lerp(targetCF, alpha)
					if Settings.AutoFire then mouse1click() end
				end
			end
		end
	elseif not m2Held and isLocked then
		isLocked = false; lockedTarget = nil; wallOccludedFor = 0; updateFOVCircle()
	end

	if m2Held and NPCSettings.Enabled and not isLocked then
		if not npcLocked then
			local f = getNPCInFOV()
			if f then npcTarget = f; npcLocked = true; npcOccluded = 0 end
		end
		if npcLocked and npcTarget then
			local hum = npcTarget.Parent and npcTarget.Parent:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 or not npcTarget.Parent.Parent then
				npcLocked = false; npcTarget = getNPCInFOV()
				if npcTarget then npcLocked = true end
			else
				if NPCSettings.WallCheck then
					if not hasLineOfSight(npcTarget, npcTarget.Parent) then
						npcOccluded += dt
						if npcOccluded >= WALL_GRACE then
							npcLocked = false; npcTarget = nil; npcOccluded = 0
							Camera.CameraType = Enum.CameraType.Custom
						end
					else npcOccluded = 0 end
				end
				if npcLocked and npcTarget then
					local cf = CFrame.lookAt(Camera.CFrame.Position, npcTarget.Position)
					if NPCSettings.Smoothness <= 1 then Camera.CFrame = cf
					else Camera.CFrame = Camera.CFrame:Lerp(cf, math.clamp(dt*(20/NPCSettings.Smoothness),0,1)) end
				end
			end
		end
	elseif not m2Held then
		npcLocked = false; npcTarget = nil; npcOccluded = 0
	end
end)

-- ============================================================
-- PLAYER ESP
-- ============================================================
local espObjects   = {}
local cachedHealth = {}

local function hideESP(player)
	local o = espObjects[player]; if not o then return end
	for _, k in ipairs({"hpBg","hpFill","tracer","distLabel","nameLabel","weapLabel"}) do
		if o[k] then o[k].Visible = false end
	end
	if o.box then for _, l in ipairs(o.box) do l.Visible = false end end
end

local function removeESP(player)
	if not espObjects[player] then return end
	hideESP(player)
	local o = espObjects[player]
	for _, k in ipairs({"hpBg","hpFill","tracer","distLabel","nameLabel","weapLabel"}) do
		if o[k] then o[k]:Destroy() end
	end
	if o.box then for _, l in ipairs(o.box) do l:Destroy() end end
	espObjects[player] = nil
end

local function trackHealth(player)
	local function hook(char)
		local hum = char:WaitForChild("Humanoid", 5); if not hum then return end
		cachedHealth[player] = {hp=hum.Health, max=math.max(hum.MaxHealth,1)}
		hum:GetPropertyChangedSignal("Health"):Connect(function()
			if player.Character == char then cachedHealth[player]={hp=hum.Health,max=math.max(hum.MaxHealth,1)} end
		end)
		hum:GetPropertyChangedSignal("MaxHealth"):Connect(function()
			if player.Character == char then cachedHealth[player]={hp=hum.Health,max=math.max(hum.MaxHealth,1)} end
		end)
	end
	if player.Character then task.spawn(hook, player.Character) end
	player.CharacterAdded:Connect(function(c) cachedHealth[player]=nil; task.spawn(hook,c) end)
end

local function initESP(player)
	if espObjects[player] then return end
	local o = {}; espObjects[player] = o
	o.hpBg   = makeLine(Color3.fromRGB(20,20,20), 4)
	o.hpFill = makeLine(Color3.fromRGB(80,220,100), 3)
	o.box = {}
	for i=1,8 do o.box[i] = makeLine(ESPSettings.BoxColor, 2) end
	o.tracer = makeLine(ESPSettings.TracerColor, 1)
	local function lbl(w, ax)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency=1; l.TextColor3=Color3.fromRGB(255,255,255)
		l.TextStrokeTransparency=0.5; l.TextStrokeColor3=Color3.fromRGB(0,0,0)
		l.TextSize=11; l.Font=Enum.Font.GothamBold
		l.Size=UDim2.new(0,w,0,14); l.AnchorPoint=ax
		l.Visible=false; l.ZIndex=5; l.Parent=espGui; return l
	end
	o.nameLabel = lbl(120, Vector2.new(0.5,1)); o.nameLabel.Text = player.Name
	o.infoLabel = lbl(160, Vector2.new(0.5,1))
	o.distLabel = lbl(80,  Vector2.new(0.5,0))
	o.weapLabel = lbl(140, Vector2.new(0.5,0))
	o.weapLabel.TextColor3=ESPSettings.WeapColor; o.weapLabel.TextSize=10; o.weapLabel.Font=Enum.Font.Gotham
end

local function setupPlayer(player)
	trackHealth(player)
	if player.Character then task.spawn(function() task.wait(0.1); initESP(player) end) end
	player.CharacterAdded:Connect(function() removeESP(player); task.wait(0.3); initESP(player) end)
end

for _, p in ipairs(Players:GetPlayers()) do
	if p ~= LocalPlayer then task.spawn(setupPlayer, p) end
end
Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(removeESP)

RunService.Heartbeat:Connect(function()
	for _, player in ipairs(Players:GetPlayers()) do
		if player == LocalPlayer then continue end
		if ESPSettings.TeamCheck and isSameTeam(player) then
			local o = espObjects[player]; if not o then continue end
			for _, k in ipairs({"hpBg","hpFill","tracer","distLabel","nameLabel","weapLabel"}) do
				if o[k] then o[k].Visible=false end
			end
			if o.box then for _,l in ipairs(o.box) do l.Visible=false end end
			continue
		end
		local char = player.Character; local o = espObjects[player]; if not o then continue end
		local head = char and char:FindFirstChild("Head")
		local hrp  = char and char:FindFirstChild("HumanoidRootPart")
		local hum  = char and char:FindFirstChildOfClass("Humanoid")
		local ciw  = char and char.Parent ~= nil
		local alive = ciw and head and hrp and hum and hum.Health > 0

		if not alive then
			if o.hpBg   then o.hpBg.Visible=false   end
			if o.hpFill then o.hpFill.Visible=false  end
			if o.tracer then o.tracer.Visible=false  end
			if o.weapLabel then o.weapLabel.Visible=false end
			if o.box then for _,l in ipairs(o.box) do l.Visible=false end end
			if ESPSettings.ShowDead and ciw and head and hrp then
				local hp, rp
				local ok1=pcall(function() hp=head.Position end)
				local ok2=pcall(function() rp=hrp.Position  end)
				if not ok1 or not ok2 then
					if o.nameLabel then o.nameLabel.Visible=false end
					if o.distLabel then o.distLabel.Visible=false end
					continue
				end
				local ts, onT = Camera:WorldToScreenPoint(hp + Vector3.new(0,0.6,0))
				local bs, onB = Camera:WorldToScreenPoint(rp - Vector3.new(0,3,0))
				if onT and onB then
					if o.nameLabel then
						o.nameLabel.Text="[DEAD] "..player.Name
						o.nameLabel.TextColor3=Color3.fromRGB(150,150,150)
						o.nameLabel.Position=UDim2.new(0,ts.X,0,ts.Y-2)
						o.nameLabel.Visible=true
					end
					if o.distLabel then
						local lr = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
						if lr then
							o.distLabel.Text=math.floor((lr.Position-rp).Magnitude).." studs"
							o.distLabel.Position=UDim2.new(0,ts.X,0,bs.Y+3)
							o.distLabel.Visible=true
						else o.distLabel.Visible=false end
					end
				else
					if o.nameLabel then o.nameLabel.Visible=false end
					if o.distLabel then o.distLabel.Visible=false end
				end
			else
				if o.nameLabel then o.nameLabel.Visible=false end
				if o.distLabel then o.distLabel.Visible=false end
			end
			continue
		end

		if o.nameLabel then
			o.nameLabel.Text = player.Name
			o.nameLabel.TextColor3 = ESPSettings.NameColor
			o.nameLabel.Visible = ESPSettings.ShowName
		end
		if o.infoLabel then o.infoLabel.Visible = false end
		local ts, onT = Camera:WorldToScreenPoint(head.Position + Vector3.new(0,0.6,0))
		local bs, onB = Camera:WorldToScreenPoint(hrp.Position  - Vector3.new(0,3,0))
		if not (onT and onB) then
			for _,k in ipairs({"hpBg","hpFill","tracer","distLabel","nameLabel","weapLabel"}) do
				if o[k] then o[k].Visible=false end
			end
			if o.box then for _,l in ipairs(o.box) do l.Visible=false end end
			continue
		end
		local h=bs.Y-ts.Y; local w=math.abs(h)*0.55; local cx=ts.X
		local L,R,T,B = cx-w/2, cx+w/2, ts.Y, bs.Y
		if o.nameLabel then o.nameLabel.Position=UDim2.new(0,cx,0,T-2); o.nameLabel.Visible=true end
		if o.distLabel then
			local lr = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if lr then
				o.distLabel.Text=math.floor((lr.Position-hrp.Position).Magnitude).." studs"
				o.distLabel.Position=UDim2.new(0,cx,0,B+3); o.distLabel.Visible=true
			else o.distLabel.Visible=false end
		end
		if o.weapLabel then
			if ESPSettings.ShowWeapon then
				local tn=nil
				for _,c in ipairs(char:GetChildren()) do
					if c:IsA("Tool") then tn=c.Name break
					elseif c:IsA("Model") then
						for _,s in ipairs(c:GetChildren()) do if s:IsA("Tool") then tn=s.Name break end end
					end
					if tn then break end
				end
				if tn then o.weapLabel.Text=tn; o.weapLabel.TextColor3=ESPSettings.WeapColor; o.weapLabel.Position=UDim2.new(0,cx,0,B+16); o.weapLabel.Visible=true
				else o.weapLabel.Visible=false end
			else o.weapLabel.Visible=false end
		end
		if o.hpBg and o.hpFill then
			if ESPSettings.HealthBars then
				local hd=cachedHealth[player]
				local hp=hd and hd.hp or hum.Health; local mx=hd and hd.max or hum.MaxHealth
				if mx<=0 then mx=100 end; if not hd then hp=mx end
				local pct=math.clamp(hp/mx,0,1)
				updateLine(o.hpBg,L-5,T,L-5,B,4)
				updateLine(o.hpFill,L-5,B-(B-T)*pct,L-5,B,3)
				o.hpFill.BackgroundColor3=Color3.new(math.clamp(2*(1-pct),0,1),math.clamp(2*pct,0,1),0.1)
			else o.hpBg.Visible=false; o.hpFill.Visible=false end
		end
		if o.box then
			if ESPSettings.Boxes then
				local cw = (R-L)*0.25 -- corner width = 25% of box width
				local ch = (B-T)*0.25 -- corner height = 25% of box height
				for _,bl in ipairs(o.box) do bl.BackgroundColor3 = ESPSettings.BoxColor end
				-- Top-left corner
				updateLine(o.box[1], L,   T,   L+cw, T,   2)
				updateLine(o.box[2], L,   T,   L,    T+ch, 2)
				-- Top-right corner
				updateLine(o.box[3], R,   T,   R-cw, T,   2)
				updateLine(o.box[4], R,   T,   R,    T+ch, 2)
				-- Bottom-left corner
				updateLine(o.box[5], L,   B,   L+cw, B,   2)
				updateLine(o.box[6], L,   B,   L,    B-ch, 2)
				-- Bottom-right corner
				updateLine(o.box[7], R,   B,   R-cw, B,   2)
				updateLine(o.box[8], R,   B,   R,    B-ch, 2)
			else for _,l in ipairs(o.box) do l.Visible=false end end
		end
		if o.tracer then
			if ESPSettings.Tracers then
				local sz=Camera.ViewportSize; o.tracer.BackgroundColor3=ESPSettings.TracerColor; updateLine(o.tracer,sz.X/2,sz.Y,cx,B,1)
			else o.tracer.Visible=false end
		end
	end
end)

-- ============================================================
-- NPC ESP
-- ============================================================
local npcESP = {}

local function initNPCESP(model)
	if npcESP[model] then return end
	local o={}; npcESP[model]=o
	o.box={}; for i=1,8 do o.box[i]=makeLine(ESPSettings.NPCBoxColor,2) end
	o.tracer=makeLine(ESPSettings.NPCTracColor,1)
	o.hpBg=makeLine(Color3.fromRGB(20,20,20),4); o.hpFill=makeLine(Color3.fromRGB(80,220,100),3)
	local l=Instance.new("TextLabel"); l.BackgroundTransparency=1
	l.TextColor3=Color3.fromRGB(255,170,50); l.TextStrokeTransparency=0.5
	l.TextStrokeColor3=Color3.fromRGB(0,0,0); l.TextSize=11; l.Font=Enum.Font.GothamBold
	l.Size=UDim2.new(0,140,0,14); l.AnchorPoint=Vector2.new(0.5,1)
	l.Text=model.Name; l.Visible=false; l.ZIndex=5; l.Parent=espGui; o.nameLabel=l
end

local function hideNPCESP(model)
	local o=npcESP[model]; if not o then return end
	for _,k in ipairs({"hpBg","hpFill","tracer","nameLabel"}) do if o[k] then o[k].Visible=false end end
	if o.box then for _,l in ipairs(o.box) do l.Visible=false end end
end

local function removeNPCESP(model)
	local o=npcESP[model]; if not o then return end
	hideNPCESP(model)
	for _,k in ipairs({"hpBg","hpFill","tracer","nameLabel"}) do if o[k] then o[k]:Destroy() end end
	if o.box then for _,l in ipairs(o.box) do l:Destroy() end end
	npcESP[model]=nil
end

local function trackNPC(model)
	if knownNPCs[model] or not isNPC(model) then return end
	knownNPCs[model]=true; initNPCESP(model)
	model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(workspace) then removeNPCESP(model); knownNPCs[model]=nil end
	end)
end

local function scanNPCs()
	for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("Model") then trackNPC(d) end end
end
scanNPCs()
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("Model") then task.delay(0.5, function() trackNPC(d) end) end
end)

local _npcEspFrame = 0
RunService.Heartbeat:Connect(function()
	_npcEspFrame += 1
	if _npcEspFrame % 2 ~= 0 then return end
	local anyOn = NPCSettings.ESPBoxes or NPCSettings.ESPTracers or NPCSettings.ESPHealth or NPCSettings.ESPNames
		or NPCSettings.ESPMerchant or NPCSettings.ESPBroker
	if not anyOn then for m in pairs(knownNPCs) do hideNPCESP(m) end return end
	for model in pairs(knownNPCs) do
		local mname      = model.Name:lower()
		local isMerchant = mname:find("merchant",   1, true) ~= nil
		local isBroker   = mname:find("broker",     1, true) ~= nil
		local isGuard    = mname:find("guard",      1, true) ~= nil or mname:find("mercenary", 1, true) ~= nil or mname:find("mercinarie", 1, true) ~= nil
		local isSpecial  = isMerchant or isBroker or isGuard
		local filterActive = NPCSettings.ESPMerchant or NPCSettings.ESPBroker or NPCSettings.ESPOtherNPC or NPCSettings.ESPGuard
		local showThis = false
		if filterActive then
			if isMerchant and NPCSettings.ESPMerchant    then showThis = true end
			if isBroker   and NPCSettings.ESPBroker      then showThis = true end
			if isGuard    and NPCSettings.ESPGuard        then showThis = true end
			if not isSpecial and NPCSettings.ESPOtherNPC then showThis = true end
		end
		if not showThis then hideNPCESP(model) continue end
		local o=npcESP[model]; if not o then continue end
		local hum=model:FindFirstChildOfClass("Humanoid")
		local head=model:FindFirstChild("Head") or model:FindFirstChildWhichIsA("BasePart")
		local hrp=model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso") or head
		if not hum or hum.Health<=0 or not head or not hrp or not model.Parent then hideNPCESP(model) continue end
		local ts,onT=Camera:WorldToScreenPoint(head.Position+Vector3.new(0,0.6,0))
		local bs,onB=Camera:WorldToScreenPoint(hrp.Position -Vector3.new(0,3,0))
		if not onT or not onB then hideNPCESP(model) continue end
		local h=bs.Y-ts.Y; local w=math.abs(h)*0.55; local cx=ts.X
		local L,R,T,B=cx-w/2,cx+w/2,ts.Y,bs.Y
		if o.nameLabel then
			if NPCSettings.ESPNames then o.nameLabel.Text=model.Name; o.nameLabel.Position=UDim2.new(0,cx,0,T-2); o.nameLabel.Visible=true
			else o.nameLabel.Visible=false end
		end
		if o.hpBg and o.hpFill then
			if NPCSettings.ESPHealth then
				local pct=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
				updateLine(o.hpBg,L-5,T,L-5,B,4); updateLine(o.hpFill,L-5,B-(B-T)*pct,L-5,B,3)
				o.hpFill.BackgroundColor3=Color3.new(math.clamp(2*(1-pct),0,1),math.clamp(2*pct,0,1),0.1)
			else o.hpBg.Visible=false; o.hpFill.Visible=false end
		end
		if o.box then
			if NPCSettings.ESPBoxes then
				local cw = (R-L)*0.25
				local ch = (B-T)*0.25
				for _,bl in ipairs(o.box) do bl.BackgroundColor3 = ESPSettings.NPCBoxColor end
				updateLine(o.box[1], L,   T,   L+cw, T,   2)
				updateLine(o.box[2], L,   T,   L,    T+ch, 2)
				updateLine(o.box[3], R,   T,   R-cw, T,   2)
				updateLine(o.box[4], R,   T,   R,    T+ch, 2)
				updateLine(o.box[5], L,   B,   L+cw, B,   2)
				updateLine(o.box[6], L,   B,   L,    B-ch, 2)
				updateLine(o.box[7], R,   B,   R-cw, B,   2)
				updateLine(o.box[8], R,   B,   R,    B-ch, 2)
			else for _,l in ipairs(o.box) do l.Visible=false end end
		end
		if o.tracer then
			if NPCSettings.ESPTracers then local sz=Camera.ViewportSize; o.tracer.BackgroundColor3=ESPSettings.NPCTracColor; updateLine(o.tracer,sz.X/2,sz.Y,cx,B,1)
			else o.tracer.Visible=false end
		end
	end
end)

-- ============================================================
-- BOSS TRACKER
-- ============================================================
local BOSS_NAMES = {dozer=true, whisper=true, krokodil=true, krokodilo=true, krokodile=true}

local function isBoss(model)
	if not model:IsA("Model") then return false end
	local name=model.Name:lower()
	if BOSS_NAMES[name] then return true end
	for b in pairs(BOSS_NAMES) do if name:find(b,1,true) then return true end end
	return false
end

local trackedBosses = {}
local bossLabelFns  = {}

local function registerBoss(model)
	if trackedBosses[model] then return end
	trackedBosses[model] = true
	model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(workspace) then
			trackedBosses[model] = nil
			bossLabelFns[model]  = nil
		end
	end)
end

local function scanBosses()
	for _,d in ipairs(workspace:GetDescendants()) do
		if isBoss(d) then registerBoss(d) end
	end
end
scanBosses()
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("Model") then task.delay(0.5,function() if isBoss(d) then registerBoss(d) end end) end
end)


-- ============================================================
-- BAG ESP
-- ============================================================
local BagESPSettings = {
	Enabled       = false,
	ShowName      = true,
	ShowDist      = true,
	Tracers       = false,
	MaxDist       = 500,
	ShowSafe      = true,
	ShowLocker    = true,
	ShowDuffelBag = true,
	ShowCase      = true,
	ShowMilCrate    = true,
	ShowBunkerCrate = true,
	ShowBunkerLocker= true,
	ShowLootBase  = true,
}

-- Lootable names confirmed for Blackout Revival
local BAG_NAMES = {
	duffelbag = true,
	locker    = true,
	safe      = true,
	lootbase  = true,
}

local bagESPObjects = {}
local trackedBags   = {}

local function isBag(obj)
	if not obj:IsA("Model") then return false end
	local name = obj.Name:lower():gsub("%s+",""):gsub("_","")
	if name == "safe"         then return true end
	if name == "locker"       then return true end
	if name == "duffelbag"    then return true end
	if name == "case"         then return true end
	if name == "militarycrate"  then return true end
	if name == "bunkercrate"    then return true end
	if name == "bunkerlocker"   then return true end
	if name == "lootbase"     then return obj.Parent == workspace end
	return false
end

local function shouldShowContainer(obj)
	local name = obj.Name:lower():gsub("%s+",""):gsub("_","")
	if name == "safe"          then return BagESPSettings.ShowSafe end
	if name == "locker"        then return BagESPSettings.ShowLocker end
	if name == "duffelbag"     then return BagESPSettings.ShowDuffelBag end
	if name == "case"          then return BagESPSettings.ShowCase end
	if name == "militarycrate"  then return BagESPSettings.ShowMilCrate end
	if name == "bunkercrate"    then return BagESPSettings.ShowBunkerCrate end
	if name == "bunkerlocker"   then return BagESPSettings.ShowBunkerLocker end
	if name == "lootbase"      then return BagESPSettings.ShowLootBase end
	return true
end

local function initBagESP(obj)
	if bagESPObjects[obj] then return end
	local o = {}; bagESPObjects[obj] = o

	-- Tracer line
	o.tracer = makeLine(ESPSettings.BagColor, 1)

	-- Name label
	local nl = Instance.new("TextLabel")
	nl.BackgroundTransparency = 1
	nl.TextColor3 = Color3.fromRGB(0, 255, 200)
	nl.TextStrokeTransparency = 0.4
	nl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	nl.TextSize = 12
	nl.Font = Enum.Font.GothamBold
	nl.Size = UDim2.new(0, 160, 0, 16)
	nl.AnchorPoint = Vector2.new(0.5, 1)
	nl.Text = obj.Name
	nl.Visible = false
	nl.ZIndex = 5
	nl.Parent = espGui
	o.nameLabel = nl

	-- Distance label
	local dl = Instance.new("TextLabel")
	dl.BackgroundTransparency = 1
	dl.TextColor3 = Color3.fromRGB(200, 255, 255)
	dl.TextStrokeTransparency = 0.4
	dl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	dl.TextSize = 10
	dl.Font = Enum.Font.Gotham
	dl.Size = UDim2.new(0, 100, 0, 14)
	dl.AnchorPoint = Vector2.new(0.5, 0)
	dl.Visible = false
	dl.ZIndex = 5
	dl.Parent = espGui
	o.distLabel = dl
end

local function hideBagESP(obj)
	local o = bagESPObjects[obj]; if not o then return end
	if o.tracer    then o.tracer.Visible    = false end
	if o.nameLabel then o.nameLabel.Visible = false end
	if o.distLabel then o.distLabel.Visible = false end
end

local function removeBagESP(obj)
	local o = bagESPObjects[obj]; if not o then return end
	hideBagESP(obj)
	if o.tracer    then o.tracer:Destroy()    end
	if o.nameLabel then o.nameLabel:Destroy() end
	if o.distLabel then o.distLabel:Destroy() end
	bagESPObjects[obj] = nil
end

local function trackBag(obj)
	if trackedBags[obj] or not isBag(obj) then return end
	trackedBags[obj] = true
	initBagESP(obj)
	obj.AncestryChanged:Connect(function()
		if not obj:IsDescendantOf(workspace) then
			removeBagESP(obj); trackedBags[obj] = nil
		end
	end)
end

local function scanBags()
	for _, d in ipairs(workspace:GetDescendants()) do
		trackBag(d)
	end
end
scanBags()
workspace.DescendantAdded:Connect(function(d)
	task.delay(0.3, function() trackBag(d) end)
end)

local _bagFrame = 0
RunService.Heartbeat:Connect(function()
	_bagFrame += 1
	if _bagFrame % 3 ~= 0 then return end
	if not BagESPSettings.Enabled then
		for obj in pairs(trackedBags) do hideBagESP(obj) end
		return
	end
	local localChar = LocalPlayer.Character
	local localRoot = localChar and localChar:FindFirstChild("HumanoidRootPart")
	for obj in pairs(trackedBags) do
		if not obj or not obj.Parent then
			removeBagESP(obj); trackedBags[obj] = nil; continue
		end
		if not shouldShowContainer(obj) then hideBagESP(obj) continue end
		-- Get position
		local pos
		if obj:IsA("Model") then
			local hrp = obj:FindFirstChild("HumanoidRootPart")
				or obj:FindFirstChildWhichIsA("BasePart")
			if hrp then pos = hrp.Position end
		elseif obj:IsA("BasePart") then
			pos = obj.Position
		end
		if not pos then hideBagESP(obj) continue end

		-- Distance check
		if localRoot and (localRoot.Position - pos).Magnitude > BagESPSettings.MaxDist then
			hideBagESP(obj) continue
		end

		local sp, onScreen = Camera:WorldToScreenPoint(pos + Vector3.new(0, 2, 0))
		if not onScreen then hideBagESP(obj) continue end

		local o = bagESPObjects[obj]; if not o then continue end
		local cx, cy = sp.X, sp.Y
		local sz = Camera.ViewportSize

		-- Name label
		if o.nameLabel then
			if BagESPSettings.ShowName then
				o.nameLabel.Text = obj.Name
				o.nameLabel.TextColor3 = ESPSettings.BagColor
				o.nameLabel.Position = UDim2.new(0, cx, 0, cy - 2)
				o.nameLabel.Visible = true
			else o.nameLabel.Visible = false end
		end

		-- Distance label
		if o.distLabel then
			if BagESPSettings.ShowDist and localRoot then
				local dist = math.floor((localRoot.Position - pos).Magnitude)
				o.distLabel.Text = dist .. " studs"
				o.distLabel.Position = UDim2.new(0, cx, 0, cy + 4)
				o.distLabel.Visible = true
			else o.distLabel.Visible = false end
		end

		-- Tracer
		
	end
end)





-- ============================================================
-- HIT NOTIFY
-- ============================================================
local HitNotifyEnabled = false
local playerHealthCache = {}

-- Cache health every heartbeat, notify if health drops while we are locked on
local _hitFrame = 0
RunService.Heartbeat:Connect(function()
	_hitFrame += 1
	if _hitFrame % 3 ~= 0 then return end
	if not HitNotifyEnabled then return end
	for _, player in ipairs(Players:GetPlayers()) do
		if player == LocalPlayer then continue end
		local char = player.Character
		local hum  = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then playerHealthCache[player] = nil continue end

		local prev = playerHealthCache[player]
		local curr = hum.Health

		if prev and curr < prev and curr > 0 then
			-- Health dropped — check if this player is our locked target
			local isTarget = false
			if lockedTarget then
				local lc = lockedTarget.Parent
				if lc == char then isTarget = true end
			end
			if isTarget then
				local dmg = math.floor(prev - curr)
				Library:Notify({
					Title       = "Hit " .. player.Name,
					Description = "Damage: " .. dmg .. " | HP: " .. math.floor(curr),
					Time        = 2,
				})
			end
		end

		playerHealthCache[player] = curr
	end
end)



-- ============================================================
-- TRIGGERBOT
-- ============================================================
local TriggerbotSettings = {
	Enabled  = false,
	TeamCheck = false,
	Delay    = 0,
}

local triggerbotConn = nil

local function setTriggerbot(enabled)
	if triggerbotConn then triggerbotConn:Disconnect(); triggerbotConn = nil end
	if not enabled then return end
	triggerbotConn = RunService.Heartbeat:Connect(function()
		if not TriggerbotSettings.Enabled then return end
		local char = LocalPlayer.Character
		if not char then return end
		-- Raycast from camera center
		local unitRay = Camera:ScreenPointToRay(
			Camera.ViewportSize.X / 2,
			Camera.ViewportSize.Y / 2
		)
		local rayParams = RaycastParams.new()
		rayParams.FilterDescendantsInstances = {char}
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		local result = workspace:Raycast(unitRay.Origin, unitRay.Direction * 2500, rayParams)
		if not result then return end
		-- Check if we hit a player
		local hit = result.Instance
		local model = hit and hit.Parent
		if not model then return end
		local hum = model:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then return end
		-- Make sure it's a player
		local isPlayer = false
		local hitPlayer = nil
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character == model then
				isPlayer = true
				hitPlayer = p
				break
			end
		end
		if not isPlayer then return end
		if TriggerbotSettings.TeamCheck and isSameTeam(hitPlayer) then return end
		-- Fire
		if TriggerbotSettings.Delay > 0 then task.wait(TriggerbotSettings.Delay / 1000) end
		mouse1click()
	end)
end


-- ============================================================
-- HITBOX EXPANDER
-- ============================================================
local HitboxSettings = {
	Enabled         = false,
	Size            = 10,
	Transparency    = 0.5,
	Head            = true,
	Torso           = true,
	Limbs           = true,
	NPCEnabled      = false,
	NPCSize         = 5,
	NPCTransparency = 0.5,
}

local HEAD_PARTS  = {Head=true}
local TORSO_PARTS = {Torso=true, UpperTorso=true, LowerTorso=true, HumanoidRootPart=false}
local LIMB_PARTS  = {
	LeftArm=true, RightArm=true, LeftLeg=true, RightLeg=true,
	LeftUpperArm=true, RightUpperArm=true, LeftLowerArm=true, RightLowerArm=true,
	LeftHand=true, RightHand=true,
	LeftUpperLeg=true, RightUpperLeg=true, LeftLowerLeg=true, RightLowerLeg=true,
	LeftFoot=true, RightFoot=true,
}

local originalSizes = {}
local originalTransp = {}

local function shouldExpand(part)
	if part.Name == "HumanoidRootPart" then return false end
	if not part:IsA("BasePart") then return false end
	if part.Parent:IsA("Accessory") then return false end
	local name = part.Name
	if HEAD_PARTS[name]  and HitboxSettings.Head  then return true end
	if TORSO_PARTS[name] and HitboxSettings.Torso then return true end
	if LIMB_PARTS[name]  and HitboxSettings.Limbs then return true end
	return false
end

local function expandHitbox(player)
	if player == LocalPlayer then return end
	local char = player.Character
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if shouldExpand(part) then
			if not originalSizes[part]  then originalSizes[part]  = part.Size end
			if not originalTransp[part] then originalTransp[part] = part.Transparency end
			local s = HitboxSettings.Size
			part.Size         = Vector3.new(s, s, s)
			part.Transparency = HitboxSettings.Transparency
		end
	end
end

local function restoreHitbox(player)
	local char = player.Character
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if originalSizes[part]  then part.Size = originalSizes[part]; originalSizes[part] = nil end
			if originalTransp[part] then part.Transparency = originalTransp[part]; originalTransp[part] = nil end
		end
	end
end

local function setHitboxExpander(enabled)
	for _, player in ipairs(Players:GetPlayers()) do
		restoreHitbox(player)
	end
	if enabled then
		for _, player in ipairs(Players:GetPlayers()) do
			expandHitbox(player)
		end
	end
end

-- Keep expanding on character added / heartbeat in case game resets size
local _hbThrottle = 0
RunService.Heartbeat:Connect(function()
	if not HitboxSettings.Enabled then return end
	_hbThrottle += 1
	if _hbThrottle % 3 ~= 0 then return end -- run every 3 frames
	for _, player in ipairs(Players:GetPlayers()) do
		if player == LocalPlayer then continue end
		local char = player.Character
		if not char then continue end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then restoreHitbox(player) continue end
		local s = HitboxSettings.Size
		for _, part in ipairs(char:GetDescendants()) do
			if shouldExpand(part) then
				if part.Size.X ~= s then
					if not originalSizes[part]  then originalSizes[part]  = part.Size end
					if not originalTransp[part] then originalTransp[part] = part.Transparency end
					part.Size = Vector3.new(s,s,s)
					part.Transparency = HitboxSettings.Transparency
				end
			end
		end
	end
end)

Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function()
		task.wait(0.5)
		if HitboxSettings.Enabled then expandHitbox(p) end
	end)
end)



-- NPC Hitbox
local npcOriginalSizes  = {}
local npcOriginalTransp = {}

local function expandNPCHitbox(model)
	local head = model:FindFirstChild("Head")
	if not head then return end
	if not npcOriginalSizes[model] then
		npcOriginalSizes[model]  = head.Size
		npcOriginalTransp[model] = head.Transparency
	end
	local s = HitboxSettings.NPCSize
	head.Size         = Vector3.new(s, s, s)
	head.CanCollide   = false
	head.Transparency = HitboxSettings.NPCTransparency
end

local function restoreNPCHitbox(model)
	local head = model:FindFirstChild("Head")
	if not head then return end
	if npcOriginalSizes[model] then
		head.Size         = npcOriginalSizes[model]
		head.Transparency = npcOriginalTransp[model]
		head.CanCollide   = true
		npcOriginalSizes[model]  = nil
		npcOriginalTransp[model] = nil
	end
end

local _npcHbThrottle = 0
RunService.Heartbeat:Connect(function()
	_npcHbThrottle += 1
	if _npcHbThrottle % 3 ~= 0 then return end
	if not HitboxSettings.NPCEnabled then
		for model in pairs(knownNPCs) do
			if npcOriginalSizes[model] then restoreNPCHitbox(model) end
		end
		return
	end
	for model in pairs(knownNPCs) do
		if not model or not model.Parent then continue end
		local head = model:FindFirstChild("Head")
		if not head then continue end
		local s = HitboxSettings.NPCSize
		if head.Size.X ~= s then expandNPCHitbox(model) end
		head.Transparency = HitboxSettings.NPCTransparency
		head.CanCollide   = false
	end
end)


-- ============================================================
-- SKELETON ESP
-- ============================================================
local SkeletonESPEnabled = false

-- R6 joints: {part, Motor6D name, child part}
-- We draw lines between the world positions of Motor6D connections
local R6_JOINTS = {
	-- Spine
	{"Head",      "Neck",        "Torso"},
	-- Left arm
	{"Torso",     "Left Shoulder", "Left Arm"},
	{"Left Arm",  "Left Elbow",   "Left Arm"},  -- lower arm approximated
	-- Right arm
	{"Torso",     "Right Shoulder", "Right Arm"},
	{"Right Arm", "Right Elbow",    "Right Arm"},
	-- Left leg
	{"Torso",     "Left Hip",    "Left Leg"},
	{"Left Leg",  "Left Knee",   "Left Leg"},
	-- Right leg
	{"Torso",     "Right Hip",   "Right Leg"},
	{"Right Leg", "Right Knee",  "Right Leg"},
}

-- Simpler: just draw between part positions for R6
local R6_BONES = {
	{"Head",     "Torso"},
	{"Torso",    "Left Arm"},
	{"Left Arm", "Left Leg"},   -- approximates lower arm to hand
	{"Torso",    "Right Arm"},
	{"Right Arm","Right Leg"},
	{"Torso",    "Left Leg"},
	{"Left Leg", "Left Leg"},
	{"Torso",    "Right Leg"},
	{"Right Leg","Right Leg"},
}

-- Proper R6 bone list connecting all body parts like the screenshot
local BONES = {
	-- Head to torso
	{"Head",      "Torso"},
	-- Torso to arms
	{"Torso",     "Left Arm"},
	{"Torso",     "Right Arm"},
	-- Arms to lower (approximate hand position using part end)
	{"Left Arm",  "Left Arm"},
	{"Right Arm", "Right Arm"},
	-- Torso to legs
	{"Torso",     "Left Leg"},
	{"Torso",     "Right Leg"},
	-- Legs to feet
	{"Left Leg",  "Left Leg"},
	{"Right Leg", "Right Leg"},
}

-- Get the top and bottom world position of a part
local function getPartTop(char, name)
	local p = char:FindFirstChild(name)
	if not p then return nil end
	return p.CFrame * Vector3.new(0, p.Size.Y/2, 0)
end

local function getPartBottom(char, name)
	local p = char:FindFirstChild(name)
	if not p then return nil end
	return p.CFrame * Vector3.new(0, -p.Size.Y/2, 0)
end

local function getPartPos(char, name)
	local p = char:FindFirstChild(name)
	return p and p.Position or nil
end

-- Final bone list using top/bottom of parts for proper joint positions
local FINAL_BONES = {
	-- Head bottom to torso top (neck)
	{"HeadBot",    "TorsoTop"},
	-- Torso top to shoulder joints
	{"TorsoTopL",  "LArmTop"},
	{"TorsoTopR",  "RArmTop"},
	-- Arm top to arm bottom (upper arm)
	{"LArmTop",    "LArmBot"},
	{"RArmTop",    "RArmBot"},
	-- Torso bottom to hip joints
	{"TorsoBot",   "LLegTop"},
	{"TorsoBot",   "RLegTop"},
	-- Leg top to leg bottom
	{"LLegTop",    "LLegBot"},
	{"RLegTop",    "RLegBot"},
}

local skeletonLines = {}

local function initSkeleton(player)
	if skeletonLines[player] then return end
	skeletonLines[player] = {}
	for i = 1, 11 do
		local line = makeLine(ESPSettings.SkeletonColor, 1)
		table.insert(skeletonLines[player], line)
	end
end

local function removeSkeleton(player)
	if not skeletonLines[player] then return end
	for _, line in ipairs(skeletonLines[player]) do
		pcall(function() line:Destroy() end)
	end
	skeletonLines[player] = nil
end

local function hideSkeleton(player)
	if not skeletonLines[player] then return end
	for _, line in ipairs(skeletonLines[player]) do
		line.Visible = false
	end
end

local function getSkelPoints(char)
	local head     = char:FindFirstChild("Head")
	local torso    = char:FindFirstChild("Torso")
	local larm     = char:FindFirstChild("Left Arm")
	local rarm     = char:FindFirstChild("Right Arm")
	local lleg     = char:FindFirstChild("Left Leg")
	local rleg     = char:FindFirstChild("Right Leg")
	if not (head and torso) then return nil end

	local function bot(p) return p and (p.CFrame * CFrame.new(0,-p.Size.Y/2,0)).Position end
	local function top(p) return p and (p.CFrame * CFrame.new(0, p.Size.Y/2,0)).Position end
	local function mid(p) return p and p.Position end

	-- Shoulder offsets from torso top
	local torsoTopL = torso and (torso.CFrame * CFrame.new(-torso.Size.X/2, torso.Size.Y/2, 0)).Position
	local torsoTopR = torso and (torso.CFrame * CFrame.new( torso.Size.X/2, torso.Size.Y/2, 0)).Position

	return {
		{bot(head),    top(torso)},   -- neck
		{top(torso),   bot(torso)},   -- spine (torso body)
		{top(head),    bot(head)},    -- head height line (approximates head)
		{torsoTopL,    top(larm)},    -- left shoulder
		{torsoTopR,    top(rarm)},    -- right shoulder
		{top(larm),    bot(larm)},    -- left upper arm
		{top(rarm),    bot(rarm)},    -- right upper arm
		{bot(torso),   top(lleg)},    -- left hip
		{bot(torso),   top(rleg)},    -- right hip
		{top(lleg),    bot(lleg)},    -- left leg
		{top(rleg),    bot(rleg)},    -- right leg
	}
end

local _skelFrame = 0
RunService.Heartbeat:Connect(function()
	_skelFrame += 1
	for _, player in ipairs(Players:GetPlayers()) do
		if player == LocalPlayer then continue end
		if not SkeletonESPEnabled then hideSkeleton(player) continue end
		if ESPSettings.TeamCheck and isSameTeam(player) then hideSkeleton(player) continue end

		local char = player.Character
		if not char then hideSkeleton(player) continue end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then hideSkeleton(player); removeSkeleton(player) continue end

		initSkeleton(player)
		local lines = skeletonLines[player]
		local points = getSkelPoints(char)
		if not points then hideSkeleton(player) continue end

		for i, pair in ipairs(points) do
			local line = lines[i]
			if not line then continue end
			line.BackgroundColor3 = ESPSettings.SkeletonColor
			local p1, p2 = pair[1], pair[2]
			if p1 and p2 then
				local sp1, on1 = Camera:WorldToScreenPoint(p1)
				local sp2, on2 = Camera:WorldToScreenPoint(p2)
				if on1 and on2 then
					updateLine(line, sp1.X, sp1.Y, sp2.X, sp2.Y, 1)
				else
					line.Visible = false
				end
			else
				line.Visible = false
			end
		end
	end
end)

-- ============================================================
-- NO RECOIL
-- ============================================================
local NoRecoilEnabled = false
local m1Held = false
local lockedPitch = nil
local lockedYaw   = nil
local MOUSE_SENS  = 0.00366
local lastCFForSens = nil

-- Measure real sensitivity when not shooting
RunService.RenderStepped:Connect(function()
	if m1Held then lastCFForSens = nil return end
	local mouseDelta = UserInputService:GetMouseDelta()
	local cf = Camera.CFrame
	if lastCFForSens and (math.abs(mouseDelta.X) > 2 or math.abs(mouseDelta.Y) > 2) then
		local _, lastY, _ = lastCFForSens:ToEulerAnglesYXZ()
		local _, curY,  _ = cf:ToEulerAnglesYXZ()
		local camDeltaY = curY - lastY
		if math.abs(mouseDelta.X) > 2 and math.abs(camDeltaY) > 0.0001 then
			local measured = math.abs(camDeltaY / mouseDelta.X)
			if measured > 0.001 and measured < 0.05 then
				MOUSE_SENS = measured
			end
		end
	end
	lastCFForSens = cf
end)

UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		m1Held = true
		local p, y, r = Camera.CFrame:ToEulerAnglesYXZ()
		lockedPitch = p
		lockedYaw   = y
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		m1Held = false
		lockedPitch = nil
		lockedYaw   = nil
	end
end)

RunService.RenderStepped:Connect(function()
	if not NoRecoilEnabled or not m1Held or not lockedPitch then return end
	local mouseDelta = UserInputService:GetMouseDelta()
	lockedPitch = lockedPitch + (-mouseDelta.Y * MOUSE_SENS)
	lockedYaw   = lockedYaw   + (-mouseDelta.X * MOUSE_SENS)
	local cf = Camera.CFrame
	Camera.CFrame = CFrame.new(cf.Position) * CFrame.fromEulerAnglesYXZ(lockedPitch, lockedYaw, 0)
end)

-- ============================================================
-- NO CAMERA SHAKE
-- ============================================================
local NoShakeEnabled = false

-- Block CamShake remote after UI loads
task.delay(5, function()
	pcall(function()
		local camShake = game:GetService("ReplicatedStorage"):WaitForChild("Events"):WaitForChild("Player"):WaitForChild("CamShake")
		local camShake2 = game:GetService("ReplicatedStorage"):WaitForChild("Events"):WaitForChild("Player"):WaitForChild("CameraShake")
		
		-- Override OnClientEvent to block shake when enabled
		camShake.OnClientEvent:Connect(function()
			-- Do nothing - shake blocked
		end)
		camShake2.OnClientEvent:Connect(function()
			-- Do nothing - shake blocked  
		end)
		print("[Meteor] Camera shake blocked")
	end)
end)

RunService.RenderStepped:Connect(function()
	if not NoShakeEnabled then return end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.CameraOffset = Vector3.zero end
end)


-- ============================================================
-- GUN CHAMS
-- ============================================================
local GunChamsEnabled = false
local GunChamsColor = Color3.fromRGB(255, 200, 0)
local gunChams = {} -- gunChams[player] = highlight

local function addGunChams(player)
	if player == LocalPlayer then return end
	local char = player.Character
	if not char then return end
	-- Find any held tool/weapon model
	local foundPart = nil
	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart"
		   and obj.Name ~= "Head" and obj.Name ~= "Torso"
		   and obj.Name ~= "Left Arm" and obj.Name ~= "Right Arm"
		   and obj.Name ~= "Left Leg" and obj.Name ~= "Right Leg"
		   and not obj.Parent:IsA("Accessory") then
			foundPart = obj.Parent
			break
		end
	end
	if foundPart then
		if not gunChams[player] then
			local h = Instance.new("SelectionBox")
			h.Color3             = GunChamsColor
			h.LineThickness      = 0.04
			h.SurfaceTransparency = 0.3
			h.SurfaceColor3      = GunChamsColor
			h.Adornee            = char -- highlight whole character holding weapon
			h.Parent             = char
			gunChams[player]     = h
		end
		return
	end
	if gunChams[player] then
		pcall(function() gunChams[player]:Destroy() end)
		gunChams[player] = nil
	end
end

local function removeGunChams(player)
	if gunChams[player] then
		pcall(function() gunChams[player]:Destroy() end)
		gunChams[player] = nil
	end
end

local _gunChamsFrame = 0
RunService.Heartbeat:Connect(function()
	_gunChamsFrame += 1
	if _gunChamsFrame % 5 ~= 0 then return end
	if not GunChamsEnabled then
		for player in pairs(gunChams) do removeGunChams(player) end
		return
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if player == LocalPlayer then continue end
		addGunChams(player)
		if gunChams[player] then
			gunChams[player].Color3        = GunChamsColor
			gunChams[player].SurfaceColor3 = GunChamsColor
		end
	end
end)






-- ============================================================
-- SILENT AIM
-- ============================================================
local SilentAimSettings = {
	Enabled    = false,
	NPCEnabled = false,
	WallCheck  = false,
	AimPart    = "Head",
	FOVRadius  = 120,
}

local silentAimTarget = nil

RunService.Heartbeat:Connect(function()
	if not SilentAimSettings.Enabled then silentAimTarget = nil return end
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then silentAimTarget = nil return end
	local nearest, shortest = nil, math.huge
	local sc = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)

	-- Check players
	for _, player in ipairs(Players:GetPlayers()) do
		if player == LocalPlayer then continue end
		local pc  = player.Character
		if not pc then continue end
		local part = pc:FindFirstChild(SilentAimSettings.AimPart) or pc:FindFirstChild("Head")
		local hum  = pc:FindFirstChildOfClass("Humanoid")
		if not part or not hum or hum.Health <= 0 then continue end
		if SilentAimSettings.WallCheck and not hasLineOfSight(part, pc) then continue end
		local sp, onScreen = Camera:WorldToScreenPoint(part.Position)
		if not onScreen then continue end
		if (Vector2.new(sp.X, sp.Y) - sc).Magnitude > SilentAimSettings.FOVRadius then continue end
		local dist = (root.Position - part.Position).Magnitude
		if dist < shortest then shortest = dist; nearest = part end
	end

	-- Check NPCs
	if SilentAimSettings.NPCEnabled then
		for model in pairs(knownNPCs) do
			if not model or not model.Parent then continue end
			local part = model:FindFirstChild("Head")
			local hum  = model:FindFirstChildOfClass("Humanoid")
			if not part or not hum or hum.Health <= 0 then continue end
			if SilentAimSettings.WallCheck and not hasLineOfSight(part, model) then continue end
			local sp, onScreen = Camera:WorldToScreenPoint(part.Position)
			if not onScreen then continue end
			if (Vector2.new(sp.X, sp.Y) - sc).Magnitude > SilentAimSettings.FOVRadius then continue end
			local dist = (root.Position - part.Position).Magnitude
			if dist < shortest then shortest = dist; nearest = part end
		end
	end

	silentAimTarget = nearest
end)

-- Hook Shoot remote to redirect bullet to target
task.delay(5, function()
	pcall(function()
		local shootRemote = game:GetService("ReplicatedStorage"):WaitForChild("GunStorage"):WaitForChild("Events"):WaitForChild("Shoot")
		local mt = getrawmetatable(game)
		local old = mt.__namecall
		setreadonly(mt, false)
		mt.__namecall = function(self, ...)
			local method = getnamecallmethod()
			if SilentAimSettings.Enabled and silentAimTarget and method == "FireServer" and self == shootRemote then
				local args = {...}
				for i, v in ipairs(args) do
					if typeof(v) == "Vector3" then
						args[i] = silentAimTarget.Position
					elseif typeof(v) == "CFrame" then
						args[i] = CFrame.new(silentAimTarget.Position)
					elseif typeof(v) == "Instance" then
						args[i] = silentAimTarget
					end
				end
				return old(self, table.unpack(args))
			end
			return old(self, ...)
		end
		setreadonly(mt, true)
		print("[Meteor] Silent aim ready")
	end)
end)


-- ============================================================
-- MISC
-- ============================================================
local InfStaminaEnabled = false
local AutoLockpickEnabled = false

-- Inf Stamina
RunService.Heartbeat:Connect(function()
	if not InfStaminaEnabled then return end
	local char = LocalPlayer.Character
	if not char then return end
	-- Find stamina value in character or player
	local stamina = char:FindFirstChild("Stamina") or LocalPlayer:FindFirstChild("Stamina")
	if stamina and stamina:IsA("NumberValue") or stamina and stamina:IsA("IntValue") then
		stamina.Value = 100
	end
	-- Also check attributes
	if char:GetAttribute("Stamina") then
		char:SetAttribute("Stamina", 100)
	end
	if LocalPlayer:GetAttribute("Stamina") then
		LocalPlayer:SetAttribute("Stamina", 100)
	end
end)

-- Auto Lockpick - spam MinigameResult to auto complete
local function tryAutoLockpick()
	pcall(function()
		local minigameResult = game:GetService("ReplicatedStorage").Events.Loot.MinigameResult
		minigameResult:FireServer(true) -- true = success
	end)
end

RunService.Heartbeat:Connect(function()
	if not AutoLockpickEnabled then return end
	-- Check if lockpick minigame is open by looking for the GUI
	for _, gui in ipairs(LocalPlayer.PlayerGui:GetChildren()) do
		for _, desc in ipairs(gui:GetDescendants()) do
			if desc:IsA("TextLabel") and desc.Text:upper():find("LOCKPICK") then
				tryAutoLockpick()
				return
			end
		end
	end
end)

-- ============================================================
-- OBSIDIAN UI
-- ============================================================
local repo         = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library      = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()

local Toggles = Library.Toggles
local Options  = Library.Options


local Window = Library:CreateWindow({
	Title           = "Meteor Client",
	Footer          = "Blackout Revival",
	ToggleKeybind   = Enum.KeyCode.RightShift,
	Center          = true,
	AutoShow        = true,
	ShowCustomCursor = true,
})

-- ── MAIN TAB ───────────────────────────────────────────────
local MainTab   = Window:AddTab("Main",     "crosshair")
local AimbotBox = MainTab:AddLeftGroupbox("Meteor Client")
local ConfigBox = MainTab:AddRightGroupbox("Settings")

AimbotBox:AddToggle("hl_enabled",   {Text = "Enabled",       Default = Settings.Enabled})
AimbotBox:AddToggle("hl_wall",      {Text = "Wall Check",    Default = Settings.WallCheck})
AimbotBox:AddToggle("hl_team",      {Text = "Team Check",    Default = Settings.TeamCheck})
AimbotBox:AddToggle("hl_showfov",   {Text = "Show FOV",      Default = Settings.ShowFOV})
AimbotBox:AddToggle("hl_shotcheck", {Text = "Shot Check",    Default = Settings.ShotCheck})
AimbotBox:AddToggle("hl_autofire",  {Text = "Auto Fire",     Default = Settings.AutoFire})
AimbotBox:AddToggle("hl_rand",      {Text = "Random Target", Default = Settings.RandTarget})
AimbotBox:AddDropdown("hl_aimtarget", {Text = "Aim Target", Values = {"Head","Torso"}, Default = Settings.AimTarget})


ConfigBox:AddToggle("hl_norecoil", {Text = "No Recoil"})
ConfigBox:AddToggle("hl_noshake",    {Text = "No Camera Shake"})
ConfigBox:AddToggle("hl_nokick",     {Text = "No Camera Kick"})
Toggles.hl_norecoil:OnChanged(function(v) NoRecoilEnabled = v end)
Toggles.hl_noshake:OnChanged(function(v)  NoShakeEnabled  = v end)
Toggles.hl_nokick:OnChanged(function(v)   NoCameraKick   = v end)

ConfigBox:AddSlider("hl_headchance", {Text = "Head Chance %", Default = Settings.HeadChance, Min = 0,  Max = 100,  Suffix = "%"})
ConfigBox:AddSlider("hl_smooth",     {Text = "Lock-On Speed",  Default = Settings.Smoothness, Min = 1,  Max = 100})
ConfigBox:AddSlider("hl_fovradius",  {Text = "FOV Radius",     Default = Settings.FOVRadius,  Min = 40, Max = 300,  Suffix = "px"})
ConfigBox:AddSlider("hl_range",      {Text = "Max Range",      Default = Settings.MaxRange,   Min = 50, Max = 2500, Suffix = " studs"})

Toggles.hl_enabled:OnChanged(function(v)
	Settings.Enabled = v
	if not v then
		isLocked = false; lockedTarget = nil; wallOccludedFor = 0
		Camera.CameraType = Enum.CameraType.Custom
	end
	updateFOVCircle()
end)
Toggles.hl_wall:OnChanged(function(v)       Settings.WallCheck  = v end)
Toggles.hl_team:OnChanged(function(v)       Settings.TeamCheck  = v end)
Toggles.hl_showfov:OnChanged(function(v)    Settings.ShowFOV    = v; updateFOVCircle() end)
Toggles.hl_shotcheck:OnChanged(function(v)  Settings.ShotCheck  = v end)
Toggles.hl_autofire:OnChanged(function(v)   Settings.AutoFire   = v end)
Toggles.hl_rand:OnChanged(function(v)       Settings.RandTarget = v; isLocked = false; lockedTarget = nil end)
Options.hl_aimtarget:OnChanged(function(v)  if v then Settings.AimTarget = v; isLocked = false; lockedTarget = nil end end)

local SilentBox = MainTab:AddRightGroupbox("Silent Aim")
SilentBox:AddToggle("sa_enabled",     {Text = "Enabled (Players)"})
SilentBox:AddToggle("sa_npc_enabled", {Text = "Enabled (NPCs)"})
SilentBox:AddToggle("sa_wall",        {Text = "Wall Check"})
SilentBox:AddDropdown("sa_part",      {Text = "Aim Part", Values = {"Head","UpperTorso","HumanoidRootPart"}, Default = "Head"})
SilentBox:AddSlider("sa_fov",         {Text = "FOV Radius", Default = 120, Min = 10, Max = 500, Suffix = "px"})
Toggles.sa_enabled:OnChanged(function(v)     SilentAimSettings.Enabled    = v end)
Toggles.sa_npc_enabled:OnChanged(function(v) SilentAimSettings.NPCEnabled = v end)
Toggles.sa_wall:OnChanged(function(v)        SilentAimSettings.WallCheck  = v end)
Options.sa_part:OnChanged(function(v)        if v then SilentAimSettings.AimPart = v end end)
Options.sa_fov:OnChanged(function(v)         SilentAimSettings.FOVRadius  = v end)

-- Kill Aura
local KillAuraBox = MainTab:AddRightGroupbox("Kill Aura")
KillAuraBox:AddToggle("ka_enabled",     {Text = "Enabled (Players)"})
KillAuraBox:AddToggle("ka_npc_enabled",  {Text = "Enabled (NPCs)"})
KillAuraBox:AddSlider("ka_range",        {Text = "Range", Default = 10, Min = 1, Max = 50, Suffix = " studs"})
KillAuraBox:AddSlider("ka_delay",        {Text = "Delay", Default = 2,  Min = 1, Max = 20})

Toggles.ka_enabled:OnChanged(function(v)
	KillAuraSettings.Enabled = v
	setKillAura(v or KillAuraSettings.NPCEnabled)
end)
Toggles.ka_npc_enabled:OnChanged(function(v)
	KillAuraSettings.NPCEnabled = v
	setKillAura(KillAuraSettings.Enabled or v)
end)
Options.ka_range:OnChanged(function(v) KillAuraSettings.Range = v end)
Options.ka_delay:OnChanged(function(v) KillAuraSettings.Delay = v / 10 end)



Toggles.sa_enabled:OnChanged(function(v) SilentAimSettings.Enabled   = v end)
Toggles.sa_wall:OnChanged(function(v)    SilentAimSettings.WallCheck = v end)
Options.sa_part:OnChanged(function(v)    if v then SilentAimSettings.AimPart = v end end)

-- Hitbox Expander
local HitboxBox = MainTab:AddLeftGroupbox("Hitbox Expander")
HitboxBox:AddToggle("hb_enabled", {Text = "Enabled"})
HitboxBox:AddToggle("hb_head",    {Text = "Head",   Default = true})
HitboxBox:AddToggle("hb_torso",   {Text = "Torso",  Default = true})
HitboxBox:AddToggle("hb_limbs",   {Text = "Limbs",  Default = true})
HitboxBox:AddSlider("hb_size",    {Text = "Hitbox Size",    Default = 10,  Min = 1,   Max = 50,  Suffix = " studs"})
HitboxBox:AddSlider("hb_transp",  {Text = "Transparency",   Default = 5,   Min = 1,   Max = 10})

Toggles.hb_enabled:OnChanged(function(v)
	HitboxSettings.Enabled = v
	setHitboxExpander(v)
end)
Toggles.hb_head:OnChanged(function(v)
	HitboxSettings.Head = v
	if HitboxSettings.Enabled then setHitboxExpander(true) end
end)
Toggles.hb_torso:OnChanged(function(v)
	HitboxSettings.Torso = v
	if HitboxSettings.Enabled then setHitboxExpander(true) end
end)
Toggles.hb_limbs:OnChanged(function(v)
	HitboxSettings.Limbs = v
	if HitboxSettings.Enabled then setHitboxExpander(true) end
end)
Options.hb_size:OnChanged(function(v)
	HitboxSettings.Size = v
	if HitboxSettings.Enabled then setHitboxExpander(true) end
end)
Options.hb_transp:OnChanged(function(v)
	HitboxSettings.Transparency = v / 10
	if HitboxSettings.Enabled then setHitboxExpander(true) end
end)



-- Triggerbot
local TriggerBox = MainTab:AddRightGroupbox("Triggerbot")
TriggerBox:AddToggle("tb_enabled",   {Text = "Enabled"})
TriggerBox:AddToggle("tb_teamcheck", {Text = "Team Check"})
TriggerBox:AddSlider("tb_delay",     {Text = "Delay", Default = 0, Min = 0, Max = 500, Suffix = "ms"})

Toggles.tb_enabled:OnChanged(function(v)
	TriggerbotSettings.Enabled = v
	setTriggerbot(v)
end)
Toggles.tb_teamcheck:OnChanged(function(v) TriggerbotSettings.TeamCheck = v end)
Options.tb_delay:OnChanged(function(v)     TriggerbotSettings.Delay    = v end)

Options.hl_headchance:OnChanged(function(v) Settings.HeadChance = v end)
Options.hl_smooth:OnChanged(function(v)     Settings.Smoothness = v end)
Options.hl_fovradius:OnChanged(function(v)  Settings.FOVRadius  = v; updateFOVCircle() end)
Options.hl_range:OnChanged(function(v)      Settings.MaxRange   = v end)

-- ── VISUALS TAB ────────────────────────────────────────────
local VisualsTab   = Window:AddTab("Visuals",   "eye")
local PlayerESPBox = VisualsTab:AddLeftGroupbox("Player ESP")
local VisualBox    = VisualsTab:AddRightGroupbox("Visual")
local NPCESPBox    = VisualsTab:AddLeftGroupbox("NPC ESP")
local NPCFilterBox = VisualsTab:AddRightGroupbox("NPC Filter")

local espBoxToggle    = PlayerESPBox:AddToggle("esp_boxes",   {Text = "Boxes"})
local espTracerToggle = PlayerESPBox:AddToggle("esp_tracers", {Text = "Tracers"})
PlayerESPBox:AddToggle("esp_hp",       {Text = "Health Bars"})
PlayerESPBox:AddToggle("esp_dead",     {Text = "Show Dead"})
PlayerESPBox:AddToggle("esp_showname", {Text = "Show Name",     Default = true})
PlayerESPBox:AddToggle("esp_showdist", {Text = "Show Distance", Default = true})
PlayerESPBox:AddToggle("esp_info",     {Text = "Player Info (Faction/Level)"})
local espWeapToggle   = PlayerESPBox:AddToggle("esp_weapon",  {Text = "Show Weapon"})

espBoxToggle:AddColorPicker("esp_box_color", {
	Default = ESPSettings.BoxColor,
	Title   = "Box Color",
	Callback = function(c) ESPSettings.BoxColor = c end
})
espTracerToggle:AddColorPicker("esp_tracer_color", {
	Default = ESPSettings.TracerColor,
	Title   = "Tracer Color",
	Callback = function(c) ESPSettings.TracerColor = c end
})
espWeapToggle:AddColorPicker("esp_weap_color", {
	Default = ESPSettings.WeapColor,
	Title   = "Weapon Color",
	Callback = function(c) ESPSettings.WeapColor = c end
})

local skelToggle = PlayerESPBox:AddToggle("esp_skeleton", {Text = "Skeleton ESP"})
skelToggle:AddColorPicker("esp_skel_color", {
	Default  = ESPSettings.SkeletonColor,
	Title    = "Skeleton Color",
	Callback = function(c) ESPSettings.SkeletonColor = c end
})
Toggles.esp_skeleton:OnChanged(function(v) SkeletonESPEnabled = v end)

local chamsToggle = PlayerESPBox:AddToggle("esp_chams", {Text = "Chams"})
chamsToggle:AddColorPicker("esp_chams_color", {
	Default  = ChamsColor,
	Title    = "Chams Color",
	Callback = function(c) ChamsColor = c end
})
Toggles.esp_chams:OnChanged(function(v)
	ChamsEnabled = v
	setChams(v)
end)

local gunChamsToggle = PlayerESPBox:AddToggle("esp_gunchams", {Text = "Gun Chams"})
gunChamsToggle:AddColorPicker("esp_gunchams_color", {
	Default  = GunChamsColor,
	Title    = "Gun Chams Color",
	Callback = function(c) GunChamsColor = c end
})
Toggles.esp_gunchams:OnChanged(function(v) GunChamsEnabled = v end)
VisualBox:AddToggle("esp_team",       {Text = "Team Check"})
VisualBox:AddToggle("esp_fb",         {Text = "Full Bright"})
local npcBoxToggle    = NPCESPBox:AddToggle("npc_boxes",   {Text = "NPC Boxes"})
local npcTracerToggle = NPCESPBox:AddToggle("npc_tracers", {Text = "NPC Tracers"})
NPCESPBox:AddToggle("npc_health",  {Text = "NPC Health"})
NPCESPBox:AddToggle("npc_names",   {Text = "NPC Names"})

npcBoxToggle:AddColorPicker("npc_box_color", {
	Default = ESPSettings.NPCBoxColor,
	Title   = "NPC Box Color",
	Callback = function(c) ESPSettings.NPCBoxColor = c end
})
npcTracerToggle:AddColorPicker("npc_trac_color", {
	Default = ESPSettings.NPCTracColor,
	Title   = "NPC Tracer Color",
	Callback = function(c) ESPSettings.NPCTracColor = c end
})
NPCFilterBox:AddToggle("npc_merchant",{Text = "Merchant ESP"})
NPCFilterBox:AddToggle("npc_broker",  {Text = "Broker ESP"})
local guardToggle = NPCFilterBox:AddToggle("npc_guard", {Text = "Guard ESP"})
guardToggle:AddColorPicker("guard_color", {
	Default = ESPSettings.GuardColor,
	Title   = "Guard Color",
	Callback = function(c) ESPSettings.GuardColor = c end
})
NPCFilterBox:AddToggle("npc_other",   {Text = "Other NPCs"})

-- Bag ESP
local BagESPBox = VisualsTab:AddLeftGroupbox("Container ESP")
BagESPBox:AddToggle("bag_enabled",  {Text = "Enabled"})
BagESPBox:AddToggle("bag_name",     {Text = "Show Name",     Default = true})
BagESPBox:AddToggle("bag_dist",     {Text = "Show Distance", Default = true})
BagESPBox:AddToggle("bag_tracers",   {Text = "Tracers",        Default = false})
BagESPBox:AddSlider("bag_maxdist",   {Text = "Max Distance",   Default = 500, Min = 50, Max = 1000, Suffix = " studs"})
BagESPBox:AddLabel("── Containers ──")
BagESPBox:AddToggle("bag_safe",      {Text = "Safe",           Default = true})
BagESPBox:AddToggle("bag_locker",    {Text = "Locker",         Default = true})
BagESPBox:AddToggle("bag_duffel",    {Text = "Duffel Bag",     Default = true})
BagESPBox:AddToggle("bag_case",      {Text = "Case",           Default = true})
BagESPBox:AddToggle("bag_milcrate",     {Text = "Military Crate",  Default = true})
BagESPBox:AddToggle("bag_bunkercrate",  {Text = "Bunker Crate",    Default = true})
BagESPBox:AddToggle("bag_bunkerlocker", {Text = "Bunker Locker",   Default = true})
BagESPBox:AddToggle("bag_lootbase",  {Text = "Dropped (LootBase)", Default = true})
BagESPBox:AddToggle("bag_lootitems", {Text = "Show Loot Items"})

Toggles.bag_enabled:OnChanged(function(v)  BagESPSettings.Enabled       = v end)
Toggles.bag_name:OnChanged(function(v)     BagESPSettings.ShowName      = v end)
Toggles.bag_dist:OnChanged(function(v)     BagESPSettings.ShowDist      = v end)
Toggles.bag_tracers:OnChanged(function(v)  BagESPSettings.Tracers       = v end)
Options.bag_maxdist:OnChanged(function(v)  BagESPSettings.MaxDist       = v end)
Toggles.bag_safe:OnChanged(function(v)     BagESPSettings.ShowSafe      = v end)
Toggles.bag_locker:OnChanged(function(v)   BagESPSettings.ShowLocker    = v end)
Toggles.bag_duffel:OnChanged(function(v)   BagESPSettings.ShowDuffelBag = v end)
Toggles.bag_case:OnChanged(function(v)     BagESPSettings.ShowCase      = v end)
Toggles.bag_milcrate:OnChanged(function(v)     BagESPSettings.ShowMilCrate     = v end)
Toggles.bag_bunkercrate:OnChanged(function(v)  BagESPSettings.ShowBunkerCrate  = v end)
Toggles.bag_bunkerlocker:OnChanged(function(v) BagESPSettings.ShowBunkerLocker = v end)
Toggles.bag_lootbase:OnChanged(function(v) BagESPSettings.ShowLootBase = v end)
Toggles.bag_lootitems:OnChanged(function(v) LootESPEnabled = v end)

Toggles.esp_boxes:OnChanged(function(v)    ESPSettings.Boxes      = v end)
Toggles.esp_tracers:OnChanged(function(v)  ESPSettings.Tracers    = v end)
Toggles.esp_hp:OnChanged(function(v)       ESPSettings.HealthBars = v end)
Toggles.esp_dead:OnChanged(function(v)     ESPSettings.ShowDead   = v end)
Toggles.esp_showname:OnChanged(function(v) ESPSettings.ShowName  = v end)
Toggles.esp_showdist:OnChanged(function(v) ESPSettings.ShowDist  = v end)
Toggles.esp_info:OnChanged(function(v)     ESPSettings.ShowInfo  = v end)
Toggles.esp_weapon:OnChanged(function(v)   ESPSettings.ShowWeapon = v end)
Toggles.esp_team:OnChanged(function(v)     ESPSettings.TeamCheck  = v end)
Toggles.esp_fb:OnChanged(function(v)
	ESPSettings.FullBright = v
	local L = game:GetService("Lighting")
	if v then
		L.Brightness=10; L.ClockTime=14; L.FogEnd=100000; L.GlobalShadows=false
		L.Ambient=Color3.fromRGB(255,255,255); L.OutdoorAmbient=Color3.fromRGB(255,255,255)
	else
		L.Brightness=1; L.ClockTime=14; L.FogEnd=100000; L.GlobalShadows=true
		L.Ambient=Color3.fromRGB(70,70,70); L.OutdoorAmbient=Color3.fromRGB(128,128,128)
	end
end)

-- No Fog (IY style)
local oldFogEnd, oldFogStart, oldFogColor
local function setNoFog(enabled)
	local L = game:GetService("Lighting")
	if enabled then
		oldFogEnd   = L.FogEnd
		oldFogStart = L.FogStart
		oldFogColor = L.FogColor
		L.FogEnd    = 100000
		L.FogStart  = 100000
	else
		L.FogEnd    = oldFogEnd   or 100000
		L.FogStart  = oldFogStart or 0
		L.FogColor  = oldFogColor or Color3.fromRGB(192, 192, 192)
	end
end

VisualBox:AddToggle("esp_nofog",      {Text = "No Fog"})
VisualBox:AddToggle("esp_hitnotify", {Text = "Hit Notify"})

Toggles.esp_nofog:OnChanged(function(v)      setNoFog(v) end)
Toggles.esp_hitnotify:OnChanged(function(v) HitNotifyEnabled = v end)


Toggles.npc_boxes:OnChanged(function(v)     NPCSettings.ESPBoxes    = v end)
Toggles.npc_tracers:OnChanged(function(v)   NPCSettings.ESPTracers  = v end)
Toggles.npc_health:OnChanged(function(v)    NPCSettings.ESPHealth   = v end)
Toggles.npc_names:OnChanged(function(v)     NPCSettings.ESPNames    = v end)
Toggles.npc_merchant:OnChanged(function(v)  NPCSettings.ESPMerchant = v end)
Toggles.npc_broker:OnChanged(function(v)    NPCSettings.ESPBroker   = v end)
Toggles.npc_guard:OnChanged(function(v)    NPCSettings.ESPGuard    = v end)
Toggles.npc_other:OnChanged(function(v)     NPCSettings.ESPOtherNPC = v end)

-- ── AI AIMBOT TAB ──────────────────────────────────────────
local AITab     = Window:AddTab("AI Aimbot", "bot")
local NPCBotBox = AITab:AddLeftGroupbox("NPC Bot")
local BossBox   = AITab:AddRightGroupbox("Boss Tracker")

NPCBotBox:AddToggle("npc_enabled", {Text = "Enabled",    Default = NPCSettings.Enabled})
NPCBotBox:AddToggle("npc_wall",    {Text = "Wall Check", Default = NPCSettings.WallCheck})
NPCBotBox:AddSlider("npc_fov",     {Text = "FOV Radius", Default = NPCSettings.FOVRadius,  Min = 40, Max = 300,  Suffix = "px"})
NPCBotBox:AddSlider("npc_range",   {Text = "Max Range",  Default = NPCSettings.MaxRange,   Min = 50, Max = 2000, Suffix = " studs"})
NPCBotBox:AddSlider("npc_smooth",  {Text = "Smoothness", Default = NPCSettings.Smoothness, Min = 1,  Max = 20})

Toggles.npc_enabled:OnChanged(function(v)
	NPCSettings.Enabled = v
	if not v then
		npcLocked = false; npcTarget = nil; npcOccluded = 0
		Camera.CameraType = Enum.CameraType.Custom
	end
end)
Toggles.npc_wall:OnChanged(function(v)    NPCSettings.WallCheck = v end)
Options.npc_fov:OnChanged(function(v)     NPCSettings.FOVRadius  = v end)
Options.npc_range:OnChanged(function(v)   NPCSettings.MaxRange   = v end)
Options.npc_smooth:OnChanged(function(v)  NPCSettings.Smoothness = v end)

BossBox:AddButton("Refresh Bosses", function() scanBosses() end)

local NPCHitboxBox = AITab:AddLeftGroupbox("NPC Hitbox")
NPCHitboxBox:AddToggle("hb_npc_enabled", {Text = "Enabled"})
NPCHitboxBox:AddSlider("hb_npc_size",    {Text = "Head Size",    Default = 5,  Min = 1, Max = 50, Suffix = " studs"})
NPCHitboxBox:AddSlider("hb_npc_transp",  {Text = "Transparency", Default = 5,  Min = 0, Max = 10})

Toggles.hb_npc_enabled:OnChanged(function(v) HitboxSettings.NPCEnabled      = v end)
Options.hb_npc_size:OnChanged(function(v)    HitboxSettings.NPCSize         = v end)
Options.hb_npc_transp:OnChanged(function(v)  HitboxSettings.NPCTransparency = v / 10 end)



task.spawn(function()
	while true do
		task.wait(2)
		local localChar = LocalPlayer.Character
		local localRoot = localChar and localChar:FindFirstChild("HumanoidRootPart")
		for model in pairs(trackedBosses) do
			local hum   = model:FindFirstChildOfClass("Humanoid")
			local hrp   = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChildWhichIsA("BasePart")
			local alive = hum and hum.Health > 0
			local dist  = ""
			if localRoot and hrp and model.Parent then
				dist = " - " .. math.floor((localRoot.Position - hrp.Position).Magnitude) .. " studs"
			end
			print((alive and "[ALIVE]" or "[DEAD]") .. " " .. model.Name .. dist)
		end
	end
end)

-- ── WHITELIST TAB ──────────────────────────────────────────
local WLTab = Window:AddTab("Whitelist", "shield")
local WLBox = WLTab:AddLeftGroupbox("Whitelisted Players")

WLBox:AddInput("wl_add", {Text = "Add Player", Placeholder = "Username"})
Options.wl_add:OnChanged(function(v)
	local name = v:lower():match("^%s*(.-)%s*$")
	if name == "" or whitelist[name] then return end
	whitelist[name] = true
end)
WLBox:AddButton("Clear Whitelist", function() whitelist = {} end)

-- ── MOVEMENT TAB ───────────────────────────────────────────
local MoveTab = Window:AddTab("Movement", "zap")
local MoveBox = MoveTab:AddLeftGroupbox("Features")
local TPBox   = MoveTab:AddRightGroupbox("TP Walk & Spin")

-- Infinite Jump
local infJumpConn = nil
local function setInfJump(enabled)
	if infJumpConn then infJumpConn:Disconnect(); infJumpConn = nil end
	if enabled then
		infJumpConn = UserInputService.JumpRequest:Connect(function()
			local char = LocalPlayer.Character
			local hum  = char and char:FindFirstChildOfClass("Humanoid")
			if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
	end
end
MoveBox:AddToggle("mv_infjump", {Text = "Infinite Jump"})
Toggles.mv_infjump:OnChanged(function(v) setInfJump(v) end)

-- Noclip (IY style)
local noclipConn = nil
local function setNoclip(enabled)
	if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
	if not enabled then
		local char = LocalPlayer.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = part.Name ~= "HumanoidRootPart"
				end
			end
		end
		return
	end
	noclipConn = RunService.Stepped:Connect(function()
		local char = LocalPlayer.Character
		if not char then return end
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end)
end

MoveBox:AddToggle("mv_noclip", {Text = "Noclip"})
Toggles.mv_noclip:OnChanged(function(v) setNoclip(v) end)



-- VFly (Infinite Yield style)
local flyEnabled=false; local flySpeed=50; local flyConn=nil; local flyBodyVel=nil; local flyBodyGyro=nil
local function setFly(enabled)
	flyEnabled = enabled
	local char=LocalPlayer.Character
	local hrp =char and char:FindFirstChild("HumanoidRootPart")
	local hum =char and char:FindFirstChildOfClass("Humanoid")
	if flyConn     then flyConn:Disconnect();  flyConn=nil     end
	if flyBodyVel  then flyBodyVel:Destroy();  flyBodyVel=nil  end
	if flyBodyGyro then flyBodyGyro:Destroy(); flyBodyGyro=nil end
	if not enabled or not hrp or not hum then
		if hum then hum.PlatformStand=false end
		return
	end
	hum.PlatformStand = true

	-- IY uses these exact settings
	flyBodyGyro = Instance.new("BodyGyro")
	flyBodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9) * math.huge
	flyBodyGyro.P = 9e4
	flyBodyGyro.CFrame = hrp.CFrame
	flyBodyGyro.Parent = hrp

	flyBodyVel = Instance.new("BodyVelocity")
	flyBodyVel.Velocity = Vector3.new(0, 0.1, 0) -- small upward nudge like IY to prevent falling
	flyBodyVel.MaxForce = Vector3.new(1, 1, 1) * math.huge
	flyBodyVel.Parent = hrp

	flyConn = RunService.RenderStepped:Connect(function()
		local c  = LocalPlayer.Character
		local r  = c and c:FindFirstChild("HumanoidRootPart")
		if not r or not flyEnabled then return end

		-- IY uses CoordinateFrame and toEulerAnglesXYZ for gyro
		local cf = Camera.CFrame
		local x, y, z = cf:ToEulerAnglesXYZ()
		flyBodyGyro.CFrame = CFrame.Angles(x, y, z)

		local dir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cf.LookVector  end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cf.LookVector  end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cf.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cf.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space)     then dir += Vector3.new(0,1,0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0,1,0) end

		if dir.Magnitude > 0 then
			flyBodyVel.Velocity = dir.Unit * flySpeed
		else
			flyBodyVel.Velocity = Vector3.new(0, 0.1, 0) -- hover in place like IY
		end
	end)
end
MoveBox:AddToggle("mv_fly",     {Text = "Fly"})
MoveBox:AddSlider("mv_flyspeed",{Text = "Fly Speed", Default = 50, Min = 10, Max = 500})
Toggles.mv_fly:OnChanged(function(v)
	setFly(v)
	if v then
		LocalPlayer.CharacterAdded:Connect(function()
			task.wait(0.5)
			if flyEnabled then setFly(true) end
		end)
	end
end)
Options.mv_flyspeed:OnChanged(function(v)
	flySpeed = v
	if flyBodyVel then flyBodyVel.Velocity = Vector3.new(0,0.1,0) end
end)

-- TP Walk
local tpWalkEnabled=false; local tpWalkConn=nil; local tpWalkDist=0.1
local function setTPWalk(enabled)
	tpWalkEnabled=enabled
	if tpWalkConn then tpWalkConn:Disconnect(); tpWalkConn=nil end
	if not enabled then return end
	tpWalkConn=RunService.Stepped:Connect(function()
		if not tpWalkEnabled then return end
		local char=LocalPlayer.Character; local hrp=char and char:FindFirstChild("HumanoidRootPart")
		local hum=char and char:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then return end
		if hum.MoveDirection.Magnitude > 0 then
			hrp.CFrame = hrp.CFrame + hum.MoveDirection * tpWalkDist
		end
	end)
end
TPBox:AddToggle("mv_tpwalk", {Text = "TP Walk"})
TPBox:AddSlider("mv_tpdist", {Text = "TP Walk Distance", Default = 1, Min = 1, Max = 50})
Toggles.mv_tpwalk:OnChanged(function(v) setTPWalk(v) end)
Options.mv_tpdist:OnChanged(function(v) tpWalkDist=v/10 end)

-- Spinbot
local spinEnabled=false; local spinSpeed=10; local spinBAV=nil
local function setSpinbot(enabled)
	spinEnabled=enabled
	if spinBAV then spinBAV:Destroy(); spinBAV=nil end
	if not enabled then return end
	local char=LocalPlayer.Character; local hrp=char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	spinBAV=Instance.new("BodyAngularVelocity")
	spinBAV.AngularVelocity=Vector3.new(0,spinSpeed*10,0)
	spinBAV.MaxTorque=Vector3.new(0,math.huge,0)
	spinBAV.P=math.huge; spinBAV.Parent=hrp
	LocalPlayer.CharacterAdded:Connect(function(c)
		task.wait(0.3)
		if spinEnabled then
			local newHrp=c:WaitForChild("HumanoidRootPart")
			if spinBAV then spinBAV:Destroy() end
			spinBAV=Instance.new("BodyAngularVelocity")
			spinBAV.AngularVelocity=Vector3.new(0,spinSpeed*10,0)
			spinBAV.MaxTorque=Vector3.new(0,math.huge,0)
			spinBAV.P=math.huge; spinBAV.Parent=newHrp
		end
	end)
end
TPBox:AddToggle("mv_spin",    {Text = "Anti Aim"})
TPBox:AddToggle("mv_lookup",  {Text = "Look Up"})
MoveBox:AddToggle("mv_bhop",      {Text = "Bunny Hop"})
MoveBox:AddToggle("mv_nojumpcd",  {Text = "No Jump Cooldown"})
MoveBox:AddToggle("mv_airstrafe", {Text = "Air Strafe"})
MoveBox:AddSlider("mv_airspeed",  {Text = "Air Strafe Speed", Default = 3, Min = 1, Max = 50, Suffix = ""})
TPBox:AddSlider("mv_spinspeed", {Text = "Anti Aim Speed", Default = 10, Min = 1, Max = 100})
Toggles.mv_spin:OnChanged(function(v) setSpinbot(v) end)
Options.mv_spinspeed:OnChanged(function(v)
	spinSpeed=v; if spinBAV then spinBAV.AngularVelocity=Vector3.new(0,spinSpeed*10,0) end
end)

-- Look Up
local lookUpConn = nil
local function setLookUp(enabled)
	if lookUpConn then lookUpConn:Disconnect(); lookUpConn = nil end
	if not enabled then
		-- Restore neck to default
		local char = LocalPlayer.Character
		local torso = char and (char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
		local neck = torso and torso:FindFirstChild("Neck")
		if neck then
			neck.C0 = CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(90), 0, math.rad(180))
		end
		return
	end
	lookUpConn = RunService.Heartbeat:Connect(function()
		local char = LocalPlayer.Character
		local torso = char and (char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
		local neck = torso and torso:FindFirstChild("Neck")
		if not neck then return end
		-- Force neck to look straight up
		neck.C0 = CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(0), 0, math.rad(180))
	end)
end
Toggles.mv_lookup:OnChanged(function(v)    setLookUp(v) end)
Toggles.mv_bhop:OnChanged(function(v)      BhopEnabled = v; setBhop(v) end)
Toggles.mv_nojumpcd:OnChanged(function(v)  NoJumpCDEnabled = v; setNoJumpCD(v) end)
Toggles.mv_airstrafe:OnChanged(function(v) AirStrafeEnabled = v; setAirStrafe(v) end)
Options.mv_airspeed:OnChanged(function(v)  AirStrafeSpeed = v end)

-- ── MISC TAB ──────────────────────────────────────────────
local MiscTab    = Window:AddTab("Misc", "star")
local MiscBox    = MiscTab:AddLeftGroupbox("Misc")

MiscBox:AddToggle("misc_infstamina",    {Text = "Inf Stamina"})
MiscBox:AddToggle("misc_autolockpick",  {Text = "Auto Lockpick"})

Toggles.misc_infstamina:OnChanged(function(v)   InfStaminaEnabled    = v end)
Toggles.misc_autolockpick:OnChanged(function(v) AutoLockpickEnabled  = v end)

-- ── SETTINGS TAB ───────────────────────────────────────────
local SettingsTab = Window:AddTab("Settings", "settings")
local CfgBox      = SettingsTab:AddLeftGroupbox("Config")
local MenuBox     = SettingsTab:AddRightGroupbox("Menu")

local configName = "default"
CfgBox:AddToggle("cfg_autoload", {Text = "Auto-Load Default Config", Default = autoLoadEnabled})
Toggles.cfg_autoload:OnChanged(function(v)
	autoLoadEnabled = v
	pcall(function()
		ensureDir()
		writefile(SAVE_DIR .. "autoload.cfg", v and "1" or "0")
	end)
end)

CfgBox:AddInput("cfg_name", {Text = "Config Name", Default = "default", Placeholder = "default"})
Options.cfg_name:OnChanged(function(v)
	configName=v:match("^%s*(.-)%s*$"); if configName=="" then configName="default" end
end)
CfgBox:AddButton("Save Config", function()
	local ok,err=pcall(saveConfig,configName)
	if ok then Library:Notify("Saved: "..configName, 3) else Library:Notify("Failed!", 3) end
end)
CfgBox:AddButton("Load Config", function()
	local ok,res=pcall(loadConfig,configName,false)
	if ok and res then Library:Notify("Loaded: "..configName, 3) else Library:Notify("Not found!", 3) end
end)

ThemeManager:SetLibrary(Library)
ThemeManager:SetFolder("Meteor Client")
ThemeManager:ApplyToGroupbox(MenuBox)

MenuBox:AddButton("Unload Script", function()
	if infJumpConn then infJumpConn:Disconnect() end
	if noclipConn  then noclipConn:Disconnect()  end
	if spinBAV     then spinBAV:Destroy()        end
	if flyConn     then flyConn:Disconnect()     end
	if tpWalkConn  then tpWalkConn:Disconnect()  end
	if flyBodyVel  then flyBodyVel:Destroy()     end
	if flyBodyGyro then flyBodyGyro:Destroy()    end
	local char=LocalPlayer.Character; local hum=char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand=false end
	pcall(function() overlayGui:Destroy() end)
	pcall(function() espGui:Destroy() end)
	for _,p in ipairs(Players:GetPlayers()) do pcall(removeESP,p) end
	for m in pairs(knownNPCs) do pcall(removeNPCESP,m) end
	Library:Unload()
	print("[Meteor] Unloaded")
end)

Library:Notify("HeadLock loaded! Hold M2 to aim.", 5)
if defaultLoaded then
	Library:Notify({
		Title       = "Config Loaded",
		Description = "Default config applied successfully!",
		Time        = 4,
	})
end
