--[[
	NEMESIS - Complete Self-Contained Loader
	Single file, zero dependencies, full console logging
	Works in any executor (Delta, mobile, PC)
]]

print('[Nemesis] ========== STARTING LOAD ==========')

-- ========== SERVICES ==========
print('[Nemesis] Getting services...')
local playersService = game:GetService('Players')
local runService = game:GetService('RunService')
local inputService = game:GetService('UserInputService')
local lplr = playersService.LocalPlayer
print('[Nemesis] Services loaded. LocalPlayer: ' .. tostring(lplr and lplr.Name or 'nil'))

-- ========== GUI PARENT DETECTION ==========
print('[Nemesis] Detecting GUI parent...')
local guiParent = nil
local parentName = ""

local coreGui = game:FindFirstChild('CoreGui')
if coreGui then
	guiParent = coreGui
	parentName = 'CoreGui'
	print('[Nemesis] Using CoreGui')
else
	local playerGui = lplr and lplr:FindFirstChildOfClass('PlayerGui')
	if playerGui then
		guiParent = playerGui
		parentName = 'PlayerGui'
		print('[Nemesis] Using PlayerGui')
	else
		guiParent = game
		parentName = 'game'
		print('[Nemesis] Using game (fallback)')
	end
end

-- ========== NOTIFICATION SYSTEM ==========
print('[Nemesis] Setting up notifications...')
local notifications = {}
local notifY = 50

function nemesisCreateNotification(title, text, duration)
	duration = duration or 5
	print('[Nemesis] Notification: ' .. tostring(title) .. ' - ' .. tostring(text))
	
	local n = Instance.new('Frame')
	n.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
	n.BorderSizePixel = 0
	n.Position = UDim2.new(0, 10, 0, notifY)
	n.Size = UDim2.fromOffset(260, 60)
	n.Parent = guiParent
	n.ZIndex = 10
	
	local corner = Instance.new('UICorner')
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = n
	
	local stroke = Instance.new('UIStroke')
	stroke.Color = Color3.fromRGB(60, 60, 70)
	stroke.Transparency = 0.3
	stroke.Parent = n
	
	local tl = Instance.new('TextLabel')
	tl.BackgroundTransparency = 1
	tl.Font = Enum.Font.GothamBold
	tl.Position = UDim2.fromOffset(8, 4)
	tl.Size = UDim2.fromOffset(244, 16)
	tl.Text = title
	tl.TextColor3 = Color3.new(1, 1, 1)
	tl.TextSize = 14
	tl.TextXAlignment = Enum.TextXAlignment.Left
	tl.Parent = n
	
	local bl = Instance.new('TextLabel')
	bl.BackgroundTransparency = 1
	bl.Font = Enum.Font.Gotham
	bl.Position = UDim2.fromOffset(8, 20)
	bl.Size = UDim2.fromOffset(244, 36)
	bl.Text = text or ''
	bl.TextColor3 = Color3.fromRGB(200, 200, 200)
	bl.TextSize = 12
	bl.TextXAlignment = Enum.TextXAlignment.Left
	bl.TextWrapped = true
	bl.Parent = n
	
	notifY = notifY + 70
	table.insert(notifications, {Object = n})
	
	task.delay(duration, function()
		if n and n.Parent then n:Destroy() end
		notifY = 50
		for _, v in ipairs(notifications) do
			if v.Object and v.Object.Parent then
				v.Object.Position = UDim2.new(0, 10, 0, notifY)
				notifY = notifY + 70
			end
		end
		notifications = {}
	end)
end

-- ========== WATERMARK ==========
print('[Nemesis] Creating watermark...')
local wm = Instance.new('TextLabel')
wm.BackgroundTransparency = 1
wm.Position = UDim2.new(0, 10, 0, 10)
wm.Size = UDim2.fromOffset(220, 20)
wm.Font = Enum.Font.GothamBold
wm.Text = 'Nemesis | 0 FPS | ' .. (lplr and lplr.Name or 'User')
wm.TextColor3 = Color3.new(1, 1, 1)
wm.TextSize = 14
wm.TextXAlignment = Enum.TextXAlignment.Left
wm.Parent = guiParent

local fps, lastTick = 0, tick()
runService.RenderStepped:Connect(function()
	local now = tick()
	fps = math.floor(1 / (now - lastTick))
	lastTick = now
	wm.Text = 'Nemesis | ' .. fps .. ' FPS | ' .. (lplr and lplr.Name or 'User')
end)
print('[Nemesis] Watermark created')

-- ========== MAIN MENU WINDOW ==========
print('[Nemesis] Creating main menu...')
local win = Instance.new('Frame')
win.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
win.BorderSizePixel = 0
win.Position = UDim2.new(0, 50, 0, 100)
win.Size = UDim2.fromOffset(220, 400)
win.Visible = false
win.Parent = guiParent
win.ZIndex = 5

local corner = Instance.new('UICorner')
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = win

local stroke = Instance.new('UIStroke')
stroke.Color = Color3.fromRGB(60, 60, 70)
stroke.Transparency = 0.3
stroke.Parent = win

local title = Instance.new('TextLabel')
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Size = UDim2.new(1, 0, 0, 30)
title.Text = 'Nemesis'
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Position = UDim2.fromOffset(10, 5)
title.Parent = win

local closeBtn = Instance.new('TextButton')
closeBtn.BackgroundTransparency = 1
closeBtn.Position = UDim2.new(1, -25, 0, 5)
closeBtn.Size = UDim2.fromOffset(20, 20)
closeBtn.Text = 'X'
closeBtn.TextColor3 = Color3.fromRGB(0.8, 0.8, 0.8)
closeBtn.TextSize = 14
closeBtn.ZIndex = 6
closeBtn.Parent = win
closeBtn.MouseButton1Click:Connect(function() win.Visible = false end)

-- Dragging (mouse + touch)
local dragging, startPos, winPos = false, nil, nil
win.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		startPos = i.Position
		winPos = win.Position
	end
end)
win.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.TouchMovement) then
		local delta = i.Position - startPos
		win.Position = UDim2.new(winPos.X.Scale, winPos.X.Offset + delta.X, winPos.Y.Scale, winPos.Y.Offset + delta.Y)
	end
end)
inputService.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

print('[Nemesis] Main menu created')

-- ========== MOBILE TOGGLE BUTTON ==========
print('[Nemesis] Creating toggle button...')
local mb = Instance.new('TextButton')
mb.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
mb.BorderSizePixel = 0
mb.Position = UDim2.new(0, 10, 0, 35)
mb.Size = UDim2.fromOffset(30, 30)
mb.Text = 'N'
mb.TextColor3 = Color3.new(1, 1, 1)
mb.TextSize = 14
mb.Font = Enum.Font.GothamBold
mb.Parent = guiParent
mb.ZIndex = 10
local mbCorner = Instance.new('UICorner')
mbCorner.CornerRadius = UDim.new(0, 6)
mbCorner.Parent = mb
mb.MouseButton1Click:Connect(function()
	win.Visible = not win.Visible
	print('[Nemesis] Menu visible: ' .. tostring(win.Visible))
end)

-- ========== TOGGLE KEY (RightShift) ==========
inputService.InputBegan:Connect(function(i)
	if i.KeyCode == Enum.KeyCode.RightShift then
		win.Visible = not win.Visible
		print('[Nemesis] Menu visible: ' .. tostring(win.Visible))
	end
end)

-- ========== CUSTOM CATEGORY BUTTON ==========
print('[Nemesis] Creating Custom category...')
local cat = Instance.new('TextButton')
cat.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
cat.BorderSizePixel = 0
cat.Font = Enum.Font.Gotham
cat.Position = UDim2.new(0, 10, 0, 40)
cat.Size = UDim2.new(1, -20, 0, 40)
cat.Text = '    Custom'
cat.TextColor3 = Color3.fromRGB(0, 170, 255)
cat.TextSize = 14
cat.TextXAlignment = Enum.TextXAlignment.Left
cat.Visible = false
cat.Parent = win
cat.ZIndex = 5
local catCorner = Instance.new('UICorner')
catCorner.CornerRadius = UDim.new(0, 6)
catCorner.Parent = cat

-- ========== CHEAT DETECTOR (Embedded, Universal) ==========
print('[Nemesis] Loading CheatDetector...')
local cheatDetector = {
	Enabled = false,
	DetectFlight = true,
	DetectAimbot = true,
	DetectNoclip = true,
	DetectSpeed = true
}

local flagged = {}
local camLook, lastPos = {}

local function detectCheat(player, flag)
	if player == lplr then return end -- Don't flag Nemesis user
	local key = player.Name .. ':' .. flag
	if flagged[key] then return end
	flagged[key] = true
	print('[CheatDetector] ' .. player.Name .. ' flagged: ' .. flag)
	nemesisCreateNotification('Cheat Detected', player.Name .. ' flagged: ' .. flag, 30)
	task.delay(30, function() flagged[key] = nil end)
end

runService.Stepped:Connect(function()
	if not cheatDetector.Enabled then return end
	
	for _, p in pairs(playersService:GetPlayers()) do
		if p ~= lplr and p.Character then
			local hrp = p.Character:FindFirstChild('HumanoidRootPart')
			local hum = p.Character:FindFirstChild('Humanoid')
			
			if cheatDetector.DetectFlight and hrp and hum then
				if hrp.AssemblyLinearVelocity.Y > 50 and hum.FloorMaterial == Enum.Material.Air then
					detectCheat(p, 'Flight')
				end
				for _, obj in pairs(hrp:GetChildren()) do
					if obj:IsA('BodyVelocity') or obj:IsA('AlignPosition') or obj:IsA('LinearVelocity') then
						detectCheat(p, 'Flight (BodyMover)')
					end
				end
			end
			
			if cheatDetector.DetectSpeed and hrp and hum then
				if hum.WalkSpeed > 25 then
					detectCheat(p, 'Speed (WalkSpeed)')
				end
				local lp = lastPos[p]
				if lp then
					local d = (hrp.Position - lp).Magnitude
					if d > 20 and d < 1000 then
						detectCheat(p, 'Speed (Teleport)')
					end
				end
				lastPos[p] = hrp.Position
			end
			
			if cheatDetector.DetectNoclip then
				for _, part in pairs(p.Character:GetDescendants()) do
					if part:IsA('BasePart') and not part.CanCollide then
						if part.Name == 'HumanoidRootPart' or part.Name == 'Head' or part.Name == 'Torso' then
							detectCheat(p, 'Noclip')
						end
					end
				end
			end
		end
	end
	
	if cheatDetector.DetectAimbot then
		if lplr.Character then
			local myHRP = lplr.Character:FindFirstChild('HumanoidRootPart')
			if myHRP then
				local camLookVec = workspace.CurrentCamera.CFrame.LookVector
				local camPos = workspace.CurrentCamera.CFrame.Position
				for _, p in pairs(playersService:GetPlayers()) do
					if p ~= lplr and p.Character then
						local tHRP = p.Character:FindFirstChild('HumanoidRootPart')
						if tHRP then
							local toTarget = (tHRP.Position - camPos).Unit
							local dot = camLookVec:Dot(toTarget)
							if dot > 0.98 and (myHRP.Position - tHRP.Position).Magnitude < 100 then
								local last = camLook[p]
								if last and math.abs(last - dot) < 0.001 then
									detectCheat(p, 'Aimbot (Camera lock)')
								end
								camLook[p] = dot
							end
						end
					end
				end
			end
		end
	end
end)

cat.MouseButton1Click:Connect(function()
	cheatDetector.Enabled = not cheatDetector.Enabled
	cat.BackgroundColor3 = cheatDetector.Enabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(35, 35, 40)
	print('[Nemesis] CheatDetector: ' .. tostring(cheatDetector.Enabled))
end)

cat.Visible = true
print('[Nemesis] CheatDetector loaded')

-- ========== COMBAT MODULES (Embedded) ==========
print('[Nemesis] Loading Combat modules...')
local combat = {}
local camera = workspace.CurrentCamera

-- Silent Aim
local silentAim = {Enabled = false, HitChance = 100, TargetPart = 'Head'}
function silentAim:Toggle() self.Enabled = not self.Enabled end

function getClosestTarget()
	local closest, dist = nil, math.huge
	for _, p in pairs(playersService:GetPlayers()) do
		if p ~= lplr and p.Character and p.Character:FindFirstChild('HumanoidRootPart') then
			local mag = (lplr.Character and lplr.Character:FindFirstChild('HumanoidRootPart') and 
				(lplr.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude or math.huge)
			if mag < dist then dist = mag; closest = p end
		end
	end
	return closest
end

runService.Stepped:Connect(function()
	if silentAim.Enabled then
		for _, p in pairs(playersService:GetPlayers()) do
			if p ~= lplr and p.Character then
				local hrp = p.Character:FindFirstChild('HumanoidRootPart')
				local head = p.Character:FindFirstChild('Head')
				if hrp then hrp.Size = Vector3.new(silentAim.HitChance/20, silentAim.HitChance/20, silentAim.HitChance/20) end
				if head then head.Size = Vector3.new(silentAim.HitChance/20, silentAim.HitChance/20, silentAim.HitChance/20) end
			end
		end
	end
end)

-- Aimbot
local aimbot = {Enabled = false, Smoothness = 0.1, TargetPart = 'Head'}
function aimbot:Toggle() self.Enabled = not self.Enabled end

runService.RenderStepped:Connect(function()
	if aimbot.Enabled then
		local target = getClosestTarget()
		if target and target.Character and target.Character:FindFirstChild(aimbot.TargetPart) then
			local targetPos = target.Character[aimbot.TargetPart].Position
			local camPos = camera.CFrame.Position
			local lookAt = CFrame.lookAt(camPos, targetPos)
			camera.CFrame = camera.CFrame:Lerp(lookAt, aimbot.Smoothness)
		end
	end
end)

combat.SilentAim = silentAim
combat.Aimbot = aimbot
combat.HitboxExpander = {Enabled = false, Size = 5}
print('[Nemesis] Combat modules loaded')

-- ========== MOVEMENT MODULES (Embedded) ==========
print('[Nemesis] Loading Movement modules...')
local movement = {}

local speed = {Enabled = false, Velocity = 50}
function speed:Toggle() self.Enabled = not self.Enabled end

runService.Stepped:Connect(function()
	if speed.Enabled and lplr.Character and lplr.Character:FindFirstChild('HumanoidRootPart') then
		local hrp = lplr.Character.HumanoidRootPart
		local moveDir = lplr.Character:FindFirstChild('Humanoid') and lplr.Character.Humanoid.MoveDirection or Vector3.new()
		if moveDir.Magnitude > 0 then
			hrp.CFrame = hrp.CFrame * CFrame.new(moveDir.X * speed.Velocity * 0.05, 0, moveDir.Z * speed.Velocity * 0.05)
		end
	end
end)

local fly = {Enabled = false, Velocity = 50}
local bodyVelocity = nil
function fly:Toggle()
	self.Enabled = not self.Enabled
	if self.Enabled and lplr.Character and lplr.Character:FindFirstChild('HumanoidRootPart') then
		bodyVelocity = Instance.new('BodyVelocity')
		bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
		bodyVelocity.Velocity = Vector3.new(0, 0, 0)
		bodyVelocity.Parent = lplr.Character.HumanoidRootPart
	elseif not self.Enabled and bodyVelocity then
		bodyVelocity:Destroy(); bodyVelocity = nil
	end
end

runService.Stepped:Connect(function()
	if fly.Enabled and bodyVelocity and lplr.Character and lplr.Character:FindFirstChild('HumanoidRootPart') then
		local hrp = lplr.Character.HumanoidRootPart
		local moveDir = lplr.Character.Humanoid.MoveDirection
		local cam = workspace.CurrentCamera
		local vel = (cam.CFrame.LookVector * moveDir.Z + cam.CFrame.RightVector * moveDir.X) * fly.Velocity
		bodyVelocity.Velocity = vel
	end
end)

local noclip = {Enabled = false}
function noclip:Toggle() self.Enabled = not self.Enabled end

runService.Stepped:Connect(function()
	if noclip.Enabled and lplr.Character then
		for _, part in pairs(lplr.Character:GetDescendants()) do
			if part:IsA('BasePart') then part.CanCollide = false end
		end
	end
end)

movement.Speed = speed
movement.Fly = fly
movement.Noclip = noclip
print('[Nemesis] Movement modules loaded')

-- ========== VISUAL MODULES (Embedded) ==========
print('[Nemesis] Loading Visual modules...')
local visual = {}
local esp = {Enabled = false, Box = true, Name = true, Health = true}
local espDrawings = {}

function esp:Toggle()
	self.Enabled = not self.Enabled
	if not self.Enabled then
		for _, drawings in pairs(espDrawings) do
			for _, d in pairs(drawings) do d:Remove() end
		end
		espDrawings = {}
	end
end

runService.RenderStepped:Connect(function()
	if not esp.Enabled then return end
	for _, p in pairs(playersService:GetPlayers()) do
		if p ~= lplr and p.Character and p.Character:FindFirstChild('HumanoidRootPart') and p.Character:FindFirstChild('Humanoid') then
			local rootPart = p.Character.HumanoidRootPart
			local humanoid = p.Character.Humanoid
			local position, onScreen = camera:WorldToViewportPoint(rootPart.Position)
			
			if not espDrawings[p] then
				local box = Drawing.new('Square')
				box.Thickness = 2; box.Color = Color3.fromRGB(255,255,255); box.Filled = false; box.Visible = false
				local name = Drawing.new('Text')
				name.Size = 14; name.Color = Color3.fromRGB(255,255,255); name.Center = true; name.Outline = true; name.Visible = false
				local health = Drawing.new('Text')
				health.Size = 14; health.Color = Color3.fromRGB(0,255,0); health.Center = true; health.Outline = true; health.Visible = false
				espDrawings[p] = {Box = box, Name = name, Health = health}
			end
			
			local d = espDrawings[p]
			if onScreen then
				local size = math.clamp(1 / position.Z, 0.1, 1) * 500
				if esp.Box then
					d.Box.Size = Vector2.new(size, size * 1.6)
					d.Box.Position = Vector2.new(position.X - size / 2, position.Y - size / 2)
					d.Box.Visible = true
				else d.Box.Visible = false end
				if esp.Name then
					d.Name.Text = p.Name
					d.Name.Position = Vector2.new(position.X, position.Y - size / 2 - 20)
					d.Name.Visible = true
				else d.Name.Visible = false end
				if esp.Health then
					d.Health.Text = math.floor(humanoid.Health) .. '/' .. math.floor(humanoid.MaxHealth)
					d.Health.Position = Vector2.new(position.X, position.Y + size / 2 + 10)
					d.Health.Visible = true
				else d.Health.Visible = false end
			else
				d.Box.Visible = false; d.Name.Visible = false; d.Health.Visible = false
			end
		end
	end
end)

visual.ESP = esp
print('[Nemesis] Visual modules loaded')

-- ========== MODULE SYSTEM ==========
local nemesis = {
	Modules = {
		Combat = combat,
		Movement = movement,
		Visual = visual,
		CheatDetector = cheatDetector
	},
	Categories = {},
	Settings = {},
	Loaded = true,
	GUIColor = {Hue = 0, Sat = 1, Val = 1, Rainbow = false},
	RainbowMode = {Value = 'Gradient'}
}

nemesis.Categories.Custom = {Name = 'Custom', Object = cat, Modules = {}}
nemesis.Categories.Combat = {Name = 'Combat', Object = nil, Modules = combat}
nemesis.Categories.Movement = {Name = 'Movement', Object = nil, Modules = movement}
nemesis.Categories.Visual = {Name = 'Visual', Object = nil, Modules = visual}

function nemesis:CreateNotification(title, text, duration, type)
	nemesisCreateNotification(title, text, duration or 5)
end

function nemesis:Load() self.Loaded = true end
function nemesis:Save() end
function nemesis:Clean(connection) end
function nemesis:Uninject()
	win:Destroy(); wm:Destroy(); mb:Destroy()
end
function nemesis:Remove(name) end
function nemesis:LoadOptions(module, data) end
function nemesis:SaveOptions(module) return {} end
function nemesis:TextColor(hue, sat, val) return Color3.fromHSV(hue, sat, val) end
function nemesis:Color() return 0 end

shared.nemesis = nemesis

print('[Nemesis] ========== LOAD COMPLETE ==========')
print('[Nemesis] Press RightShift or tap N button to open menu')
print('[Nemesis] Watermark at top-left')
print('[Nemesis] Custom tab has CheatDetector')

nemesisCreateNotification('Nemesis', 'Loaded successfully. Press RightShift or tap N button.', 5)

return nemesis