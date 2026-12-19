
    fuck life.lol  •  PRISON LIFE  •  MOVIL
    aimbot tactil / auto disparo / silent / esp / fly / speed

    >> PON EL ARMA EN "WEAPON" Y TE LA DA AL EJECUTAR
    >> Boton FL abre/cierra el menu
    >> Boton AIM se mantiene pulsado para apuntar y disparar
    >> Boton PL abre la lista de jugadores
    >> MANTEN PULSADO un boton (AIM / FLY / PL / pad) para arrastrarlo
    >> VISUAL > botones: mover / fijar / resetear
============================================================]]

local ok, err = pcall(function()

local WEAPON = "M9"

local CFG = {
	Aimbot = false, TeamCheck = true, FOV = 140, Smooth = 0.3,
	Hitbox = "Head", AimKey = Enum.KeyCode.E,
	FovShow = true, FovThick = 1, FovTeamColor = true, FovDist = true,
	FovX = 0, FovY = 0, FovMove = false, FovPin = false,
	Silent = false, SilentFOV = 170, SilentHitbox = "Head",
	AutoFire = false, AutoFireAim = true, FireRate = 110,
	ESP = true, ESPTeamCheck = false, TeamHud = true,
	Box = true, Skeleton = true, Name = true, Team = true,
	Health = true, Distance = true, Tracer = true,
	Fly = false, FlySpeed = 60, Speed = false, SpeedValue = 45,
	Noclip = false, InfJump = false, Shiftlock = false,
	Potato = false, Fullbright = false, NoFog = false,
	MoveBtns = false, PinBtns = false,
	AimX = -94, AimY = -190,
	FlyX = -94, FlyY = -240,
	PlX = -174, PlY = -190,
	FloatX = -76, FloatY = -116,
	PadX = 16, PadY = -196,
}

local GUNS = {
	M9 = true, ["Remington 870"] = true, ["AK-47"] = true, MP5 = true,
	M4A1 = true, Taser = true, ["M16A2"] = true, ["M1911"] = true,
}

local env = (getgenv and getgenv()) or _G
if env.FuckLife and env.FuckLife.Destroy then pcall(env.FuckLife.Destroy) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RS = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer
if not LP then return end
local PGUI = LP:WaitForChild("PlayerGui")
local TOUCH = UIS.TouchEnabled

local nc = newcclosure or function(f) return f end
local getmt = getrawmetatable or getmetatable
local setro = setreadonly or function() end

local applyFly, applySpeed, applyNoclip, applyInfJump, applyShiftlock
local applyPotato, applyFullbright, applyNoFog
local giveWeapon, refreshPlayers, updateESP, aimStep, movementStep, notify, destroyAll
local setOpen, selectTab

local conns = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	table.insert(conns, c)
	return c
end

local C = {
	panel2 = Color3.fromRGB(24, 24, 28),
	text   = Color3.fromRGB(246, 246, 248),
	dim    = Color3.fromRGB(155, 155, 165),
	accent = Color3.new(1, 1, 1),
}
local FONT = Enum.Font.Gotham
local FONTB = Enum.Font.GothamBold

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in next, props do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function glass(f, radius, strokeT)
	f.BackgroundTransparency = 0.28
	new("UICorner", { CornerRadius = UDim.new(0, radius or 12) }, f)
	new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = strokeT or 0.82 }, f)
	local g = new("UIGradient", { Rotation = 90 }, f)
	g.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 190, 205))
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(1, 0.75),
	})
	return f
end

local function mkLabel(parent, text, size, color, font, tsize)
	return new("TextLabel", {
		Size = UDim2.new(1, 0, 0, size or 18),
		BackgroundTransparency = 1,
		Font = font or FONT, TextSize = tsize or 13,
		TextColor3 = color or C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	}, parent)
end

local function mkButton(parent, text, cb)
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = C.panel2,
		Font = FONT, TextSize = 13, TextColor3 = C.text,
		Text = text, AutoButtonColor = false,
	}, parent)
	glass(b, 9, 0.82)
	b.MouseEnter:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(38, 38, 44) }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = C.panel2 }):Play()
	end)
	b.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
	return b
end

local function mkToggle(parent, label, default, cb)
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, parent)
	mkLabel(row, label, 18, C.text, nil, 13)
	local sw = new("Frame", {
		Size = UDim2.new(0, 40, 0, 21),
		Position = UDim2.new(1, -40, 0.5, -10),
		BackgroundColor3 = C.panel2,
	}, row)
	glass(sw, 10, 0.7)
	local knob = new("Frame", {
		Size = UDim2.new(0, 17, 0, 17),
		Position = UDim2.new(0, 2, 0.5, -8),
		BackgroundColor3 = C.dim,
	}, sw)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

	local state = default
	local function paint()
		TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quart), {
			Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
			BackgroundColor3 = state and C.accent or C.dim,
		}):Play()
	end
	local hit = new("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, row)
	hit.MouseButton1Click:Connect(function()
		state = not state
		paint()
		if cb then pcall(cb, state) end
	end)
	paint()
	return { Set = function(v) state = v; paint() end }
end

local function mkSlider(parent, label, minV, maxV, def, cb)
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1 }, parent)
	mkLabel(row, label, 18, C.text, nil, 13)
	local val = new("TextLabel", {
		Size = UDim2.new(0, 44, 0, 18),
		Position = UDim2.new(1, -44, 0, 0),
		BackgroundTransparency = 1, Font = FONTB, TextSize = 13,
		TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Right,
		Text = tostring(def),
	}, row)
	local track = new("Frame", {
		Size = UDim2.new(1, 0, 0, 5),
		Position = UDim2.new(0, 0, 0, 30),
		BackgroundColor3 = Color3.fromRGB(48, 48, 54),
	}, row)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, track)
	local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.accent }, track)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
	local knob = new("Frame", {
		Size = UDim2.new(0, 14, 0, 14),
		Position = UDim2.new(0, 0, 0.5, -7),
		BackgroundColor3 = C.accent,
	}, track)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

	local value = def
	local function set(v, fire)
		value = math.clamp(math.floor(v + 0.5), minV, maxV)
		local a = (value - minV) / math.max(maxV - minV, 1)
		fill.Size = UDim2.new(a, 0, 1, 0)
		knob.Position = UDim2.new(a, -7, 0.5, -7)
		val.Text = tostring(value)
		if fire and cb then pcall(cb, value) end
	end

	local sf = parent:FindFirstAncestorWhichIsA("ScrollingFrame")
	local dragging = false
	local function upd(i)
		local rel = math.clamp((i.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		set(minV + (maxV - minV) * rel, true)
	end
	local hit = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 30),
		Position = UDim2.new(0, 0, 0, 20),
		BackgroundTransparency = 1, Text = "",
	}, row)
	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			if sf then sf.ScrollingEnabled = false end
			upd(i)
		end
	end)
	bind(UIS.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			upd(i)
		end
	end)
	bind(UIS.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			if sf then sf.ScrollingEnabled = true end
		end
	end)
	set(def, false)
	return { Set = function(v) set(v, true) end }
end

local function mkKey(parent, label, def, cb)
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, parent)
	mkLabel(row, label, 18, C.text, nil, 13)
	local b = new("TextButton", {
		Size = UDim2.new(0, 74, 0, 26),
		Position = UDim2.new(1, -74, 0.5, -13),
		BackgroundColor3 = C.panel2, Font = FONTB, TextSize = 12,
		TextColor3 = C.text, Text = def.Name,
	}, row)
	glass(b, 9, 0.8)
	local listening = false
	b.MouseButton1Click:Connect(function()
		listening = true
		b.Text = "..."
	end)
	bind(UIS.InputBegan, function(i, gp)
		if listening and not gp and i.KeyCode ~= Enum.KeyCode.Unknown then
			listening = false
			b.Text = i.KeyCode.Name
			if cb then pcall(cb, i.KeyCode) end
		end
	end)
	return b
end

local function mkBox(parent, placeholder, cb)
	local b = new("TextBox", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = C.panel2, Font = FONT, TextSize = 13,
		TextColor3 = C.text, PlaceholderText = placeholder,
		PlaceholderColor3 = C.dim, Text = "", ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
	new("UIPadding", { PaddingLeft = UDim.new(0, 10) }, b)
	glass(b, 9, 0.85)
	b.FocusLost:Connect(function(enter)
		if enter and b.Text ~= "" then
			pcall(cb, b.Text)
			b.Text = ""
		end
	end)
	return b
end

local function mkSection(parent, title)
	local card = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(12, 12, 14),
	}, parent)
	glass(card, 12, 0.86)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9),
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
	}, card)
	new("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, card)
	mkLabel(card, string.upper(title), 18, Color3.new(1, 1, 1), FONTB, 11)
	return card
end

local gui = new("ScreenGui", {
	Name = "FuckLife", ResetOnSpawn = false,
	IgnoreGuiInset = true, DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PGUI)

local blur = new("BlurEffect", { Size = 0, Enabled = true }, Lighting)

--================= overlay de inyeccion =================
local overlay = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(3, 3, 4),
	ZIndex = 60,
}, gui)

local cam0 = Workspace.CurrentCamera
local vs0 = cam0 and cam0.ViewportSize or Vector2.new(1280, 720)
local iw = math.min(440, vs0.X * 0.92)
local ih = math.min(230, vs0.Y * 0.55)

local ibox = new("Frame", {
	Size = UDim2.new(0, iw, 0, ih),
	Position = UDim2.new(0.5, -iw / 2, 0.5, -ih / 2),
	BackgroundColor3 = Color3.fromRGB(9, 9, 11),
	ZIndex = 61,
}, overlay)
glass(ibox, 14, 0.75)

local title = new("TextLabel", {
	Size = UDim2.new(1, -20, 0, 24),
	Position = UDim2.new(0, 12, 0, 12),
	BackgroundTransparency = 1, Font = FONTB, TextSize = 18,
	TextColor3 = Color3.new(1, 1, 1),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "fuck life.lol", ZIndex = 63,
}, ibox)

task.spawn(function()
	while overlay.Parent do
		for i = 1, 3 do
			if not title.Parent then break end
			local ghost = title:Clone()
			ghost.TextTransparency = 0.5 + i * 0.13
			ghost.Position = title.Position + UDim2.new(0, 3 * i, 0, 0)
			ghost.ZIndex = 62
			ghost.Parent = ibox
			TweenService:Create(ghost, TweenInfo.new(0.45), {
				Position = title.Position + UDim2.new(0, 20 * i, 0, 0),
				TextTransparency = 1,
			}):Play()
			task.delay(0.5, function() pcall(function() ghost:Destroy() end) end)
			task.wait(0.09)
		end
		task.wait(0.35)
	end
end)

local console = new("TextLabel", {
	Size = UDim2.new(1, -20, 1, -70),
	Position = UDim2.new(0, 12, 0, 42),
	BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 11,
	TextColor3 = Color3.fromRGB(205, 205, 212),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Text = "", ZIndex = 63,
}, ibox)

local barBg = new("Frame", {
	Size = UDim2.new(1, -20, 0, 4),
	Position = UDim2.new(0, 12, 1, -22),
	BackgroundColor3 = Color3.fromRGB(40, 40, 46),
	ZIndex = 62,
}, ibox)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, barBg)
local bar = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 63 }, barBg)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)

local LOGS = {
	"[fuck life.lol] build movil",
	"[*] detectando ejecutor...",
	"[*] delta / codex / fluxus / arceus ok",
	"[*] inyectando aimbot tactil...",
	"[*] inyectando botones movibles / fijables...",
	"[*] inyectando boton pl...",
	"[*] inyectando fov movible...",
	"[*] inyectando auto disparo...",
	"[*] inyectando silent aim...",
	"[*] inyectando esp por gui...",
	"[*] inyectando fly / speed / noclip...",
	"[*] cargando interfaz liquid glass...",
	"[+] listo. bienvenido.",
}

--================= ventana =================
local win = new("Frame", {
	Size = UDim2.new(0, 600, 0, 430),
	Position = UDim2.new(0.5, -300, 0.5, -215),
	BackgroundColor3 = Color3.fromRGB(8, 8, 10),
	ClipsDescendants = true, Visible = false, ZIndex = 20,
}, gui)
glass(win, 16, 0.7)
win.BackgroundTransparency = 0.14

local uiScale = new("UIScale", { Scale = 1 }, win)
local function applyScale()
	local cam = Workspace.CurrentCamera
	local vs = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local s = math.clamp(math.min(vs.X / 640, vs.Y / 480), 0.55, 1)
	uiScale.Scale = s
	win.Position = UDim2.new(0.5, -300 * s, 0.5, -215 * s)
end
applyScale()

local header = new("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, ZIndex = 21 }, win)

new("TextLabel", {
	Size = UDim2.new(1, -150, 1, 0),
	Position = UDim2.new(0, 16, 0, 0),
	BackgroundTransparency = 1, Font = FONTB, TextSize = 15,
	TextColor3 = Color3.new(1, 1, 1),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "FUCK LIFE.LOL", ZIndex = 22,
}, header)

new("TextLabel", {
	Size = UDim2.new(0, 90, 1, 0),
	Position = UDim2.new(0, 150, 0, 0),
	BackgroundTransparency = 1, Font = FONT, TextSize = 10,
	TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left,
	Text = "movil / v10", ZIndex = 22,
}, header)

local function headBtn(x, txt)
	local b = new("TextButton", {
		Size = UDim2.new(0, 30, 0, 30),
		Position = UDim2.new(1, x, 0.5, -15),
		BackgroundColor3 = C.panel2, Font = FONTB, TextSize = 15,
		TextColor3 = C.text, Text = txt, ZIndex = 22,
	}, header)
	glass(b, 8, 0.8)
	return b
end
local btnMin = headBtn(-74, "-")
local btnClose = headBtn(-38, "x")

local sidebar = new("Frame", {
	Size = UDim2.new(0, 140, 1, -60),
	Position = UDim2.new(0, 8, 0, 52),
	BackgroundColor3 = Color3.fromRGB(11, 11, 13), ZIndex = 21,
}, win)
glass(sidebar, 12, 0.88)
new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, sidebar)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sidebar)

local content = new("Frame", {
	Size = UDim2.new(1, -164, 1, -60),
	Position = UDim2.new(0, 156, 0, 52),
	BackgroundTransparency = 1, ZIndex = 21,
}, win)

--================= toasts =================
local toastHolder = new("Frame", {
	Size = UDim2.new(0, 230, 0, 0),
	Position = UDim2.new(1, -242, 0, 14),
	BackgroundTransparency = 1, ZIndex = 40,
}, gui)
new("UIListLayout", { Padding = UDim.new(0, 6) }, toastHolder)

notify = function(msg, bad)
	local t = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = Color3.fromRGB(12, 12, 14),
		BackgroundTransparency = 0.2, Font = FONT, TextSize = 12,
		TextColor3 = bad and Color3.fromRGB(255, 110, 110) or C.text,
		Text = "  " .. tostring(msg),
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 41,
	}, toastHolder)
	glass(t, 8, 0.85)
	task.delay(2.4, function()
		pcall(function()
			TweenService:Create(t, TweenInfo.new(0.25), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
			task.wait(0.3)
			t:Destroy()
		end)
	end)
end

--================= contador de equipos =================
local hud = new("Frame", {
	Size = UDim2.new(0, 250, 0, 30),
	Position = UDim2.new(0.5, -125, 0, 8),
	BackgroundColor3 = Color3.fromRGB(8, 8, 10),
	BackgroundTransparency = 0.25, ZIndex = 38,
}, gui)
glass(hud, 15, 0.8)

local hudLabels = {}
local HUD_TEAMS = {
	{ name = "Guards", col = Color3.fromRGB(90, 150, 255) },
	{ name = "Criminals", col = Color3.fromRGB(255, 120, 40) },
	{ name = "Neutral", col = Color3.fromRGB(235, 235, 235) },
}
for i, t in next, HUD_TEAMS do
	hudLabels[t.name] = new("TextLabel", {
		Size = UDim2.new(1 / 3, -4, 1, 0),
		Position = UDim2.new((i - 1) / 3, 2, 0, 0),
		BackgroundTransparency = 1, Font = FONTB, TextSize = 13,
		TextColor3 = t.col, Text = "0", ZIndex = 39,
	}, hud)
end

local function updateHud()
	local counts = { Guards = 0, Criminals = 0, Neutral = 0 }
	for _, p in next, Players:GetPlayers() do
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			local n = p.Team and p.Team.Name
			if n and counts[n] then counts[n] += 1 end
		end
	end
	for name, label in next, hudLabels do
		label.Text = name .. " " .. tostring(counts[name] or 0)
	end
	hud.Visible = CFG.TeamHud
end

task.spawn(function()
	while gui.Parent do
		pcall(updateHud)
		task.wait(0.6)
	end
end)

--================= pestañas =================
local pages = {}
local tabButtons = {}

selectTab = function(idx)
	for i, p in next, pages do
		p.Visible = (i == idx)
		tabButtons[i].TextColor3 = (i == idx) and C.text or C.dim
		tabButtons[i].BackgroundTransparency = (i == idx) and 0.15 or 0.55
	end
	if idx == 4 and refreshPlayers then pcall(refreshPlayers) end
end

local function mkTab(name)
	local btn = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = C.panel2,
		Font = FONT, TextSize = 12, TextColor3 = C.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "  " .. name, AutoButtonColor = false,
	}, sidebar)
	glass(btn, 9, 0.88)
	btn.BackgroundTransparency = 0.55

	local page = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Color3.new(1, 1, 1),
		ScrollBarImageTransparency = 0.6,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		Visible = false,
	}, content)
	new("UIListLayout", { Padding = UDim.new(0, 9) }, page)

	table.insert(pages, page)
	table.insert(tabButtons, btn)

	btn.MouseButton1Click:Connect(function()
		selectTab(#pages)
	end)
	return page
end

local pAim = mkTab("AIM")
local pVis = mkTab("VISUAL")
local pMov = mkTab("MOVIM")
local pPly = mkTab("PLAYERS")
local pWep = mkTab("ARMAS")
local pSet = mkTab("INFO")

selectTab(1)

local sA = mkSection(pAim, "aimbot")
mkToggle(sA, "activar aimbot", CFG.Aimbot, function(v) CFG.Aimbot = v end)
mkToggle(sA, "team check", CFG.TeamCheck, function(v) CFG.TeamCheck = v end)
mkSlider(sA, "fov", 20, 700, CFG.FOV, function(v) CFG.FOV = v end)
mkSlider(sA, "suavizado", 0.05, 1, CFG.Smooth, function(v) CFG.Smooth = v end)
for _, hp in next, { "Head", "HumanoidRootPart", "UpperTorso" } do
	mkButton(sA, "hitbox: " .. hp, function()
		CFG.Hitbox = hp
		notify("hitbox: " .. hp)
	end)
end

local sFv = mkSection(pAim, "fov visual")
mkToggle(sFv, "mostrar fov", CFG.FovShow, function(v)
	CFG.FovShow = v
	notify(v and "fov visible" or "fov oculto")
end)
mkToggle(sFv, "mover fov (arrastra)", CFG.FovMove, function(v)
	CFG.FovMove = v
	notify(v and "arrastra el circulo" or "fov quieto")
end)
mkToggle(sFv, "fijar fov", CFG.FovPin, function(v)
	CFG.FovPin = v
	notify(v and "fov fijado" or "fov libre")
end)
mkButton(sFv, "centrar fov", function()
	CFG.FovX = 0
	CFG.FovY = 0
	notify("fov centrado")
end)
mkToggle(sFv, "color por equipo", CFG.FovTeamColor, function(v)
	CFG.FovTeamColor = v
	notify(v and "fov por equipo" or "fov negro")
end)
mkToggle(sFv, "distancia en el fov", CFG.FovDist, function(v) CFG.FovDist = v end)
mkSlider(sFv, "grosor del fov", 1, 4, CFG.FovThick, function(v) CFG.FovThick = v end)

local sF = mkSection(pAim, "auto disparo")
mkToggle(sF, "activar auto disparo", CFG.AutoFire, function(v)
	CFG.AutoFire = v
	notify(v and "auto disparo on" or "auto disparo off")
end)
mkToggle(sF, "solo al apuntar", CFG.AutoFireAim, function(v) CFG.AutoFireAim = v end)
mkSlider(sF, "cadencia (ms)", 40, 600, CFG.FireRate, function(v) CFG.FireRate = v end)
mkButton(sF, "equipar arma ahora", function()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local bp = LP:FindFirstChild("Backpack")
	local tool = char and char:FindFirstChildOfClass("Tool")
	if tool then
		notify("ya tienes: " .. tool.Name)
		return
	end
	if not hum or not bp then return end
	for _, t in next, bp:GetChildren() do
		if t:IsA("Tool") and GUNS[t.Name] then
			hum:EquipTool(t)
			notify("equipada: " .. t.Name)
			return
		end
	end
	notify("no hay armas en la mochila", true)
end)

local sS = mkSection(pAim, "silent aim")
mkToggle(sS, "activar silent", CFG.Silent, function(v) CFG.Silent = v end)
mkSlider(sS, "silent fov", 20, 700, CFG.SilentFOV, function(v) CFG.SilentFOV = v end)
for _, hp in next, { "Head", "HumanoidRootPart", "UpperTorso" } do
	mkButton(sS, "silent hitbox: " .. hp, function()
		CFG.SilentHitbox = hp
		notify("silent hitbox: " .. hp)
	end)
end

local sV = mkSection(pVis, "esp")
mkToggle(sV, "activar esp", CFG.ESP, function(v) CFG.ESP = v end)
mkToggle(sV, "team check esp", CFG.ESPTeamCheck, function(v) CFG.ESPTeamCheck = v end)
mkToggle(sV, "caja", CFG.Box, function(v) CFG.Box = v end)
mkToggle(sV, "esqueleto", CFG.Skeleton, function(v) CFG.Skeleton = v end)
mkToggle(sV, "tracer", CFG.Tracer, function(v) CFG.Tracer = v end)
mkToggle(sV, "nombre", CFG.Name, function(v) CFG.Name = v end)
mkToggle(sV, "equipo", CFG.Team, function(v) CFG.Team = v end)
mkToggle(sV, "vida", CFG.Health, function(v) CFG.Health = v end)
mkToggle(sV, "distancia", CFG.Distance, function(v) CFG.Distance = v end)

local sH = mkSection(pVis, "hud")
mkToggle(sH, "contador de equipos arriba", CFG.TeamHud, function(v) CFG.TeamHud = v end)

local sG = mkSection(pVis, "graficos")
mkToggle(sG, "modo potato", CFG.Potato, function(v) applyPotato(v) end)
mkToggle(sG, "fullbright", CFG.Fullbright, function(v) applyFullbright(v) end)
mkToggle(sG, "sin niebla", CFG.NoFog, function(v) applyNoFog(v) end)

local sM = mkSection(pMov, "movimiento")
mkToggle(sM, "fly (boton en pantalla)", CFG.Fly, function(v) applyFly(v) end)
mkSlider(sM, "velocidad de vuelo", 10, 300, CFG.FlySpeed, function(v) CFG.FlySpeed = v end)
mkToggle(sM, "speed hack", CFG.Speed, function(v) applySpeed(v) end)
mkSlider(sM, "walkspeed", 16, 250, CFG.SpeedValue, function(v) CFG.SpeedValue = v end)
mkToggle(sM, "noclip", CFG.Noclip, function(v) applyNoclip(v) end)
mkToggle(sM, "infinite jump", CFG.InfJump, function(v) applyInfJump(v) end)
mkToggle(sM, "shiftlock", CFG.Shiftlock, function(v) applyShiftlock(v) end)

local sP = mkSection(pPly, "jugadores")
local playersList = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, sP)
new("UIListLayout", { Padding = UDim.new(0, 6) }, playersList)
mkButton(sP, "refrescar lista", function() refreshPlayers() end)

local sW = mkSection(pWep, "dar arma")
for _, w in next, { "M9", "Remington 870", "AK-47", "MP5", "M4A1", "Taser", "Handcuffs", "Keycard", "Bat", "Knife" } do
	mkButton(sW, w, function() giveWeapon(w) end)
end
mkBox(sW, "escribe un arma y enter...", function(t) giveWeapon(t) end)

local sI = mkSection(pSet, "script")
mkLabel(sI, "fuck life.lol", 18, Color3.new(1, 1, 1), FONTB, 14)
mkLabel(sI, "prison life / movil", 18, C.dim, nil, 12)
mkLabel(sI, "AIM: mantener pulsado (apunta + dispara)", 18, C.dim, nil, 12)
mkLabel(sI, "manten pulsado un boton para moverlo", 18, C.dim, nil, 12)
mkButton(sI, "rejoin", function()
	game:GetService("TeleportService"):Teleport(game.PlaceId, LP)
end)
mkButton(sI, "cerrar script", function() destroyAll() end)

--================= botones en pantalla =================
local mobile = { w = false, a = false, s = false, d = false, up = false, down = false }

local pad = new("Frame", {
	Size = UDim2.new(0, 168, 0, 168),
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, CFG.PadX, 1, CFG.PadY),
	BackgroundTransparency = 1, Visible = false, ZIndex = 30,
}, gui)

local padGrab = new("Frame", {
	Size = UDim2.new(0, 28, 0, 28),
	Position = UDim2.new(0, -8, 0, -32),
	BackgroundColor3 = Color3.fromRGB(10, 10, 12),
	Visible = false, ZIndex = 32,
}, pad)
glass(padGrab, 14, 0.6)
new("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1, Font = FONTB, TextSize = 11,
	TextColor3 = C.dim, Text = "::",
}, padGrab)

local function padBtn(pos, txt, key)
	local b = new("TextButton", {
		Size = UDim2.new(0, 50, 0, 50),
		Position = pos, BackgroundColor3 = Color3.fromRGB(12, 12, 14),
		Font = FONTB, TextSize = 15, TextColor3 = C.text,
		Text = txt, ZIndex = 31,
	}, pad)
	glass(b, 25, 0.75)
	b.MouseButton1Down:Connect(function()
		if CFG.MoveBtns then return end
		mobile[key] = true
	end)
	b.MouseButton1Up:Connect(function() mobile[key] = false end)
	b.MouseLeave:Connect(function() mobile[key] = false end)
	return b
end
padBtn(UDim2.new(0, 59, 0, 59), "W", "w")
padBtn(UDim2.new(0, 59, 0, 118), "S", "s")
padBtn(UDim2.new(0, 0, 0, 118), "A", "a")
padBtn(UDim2.new(0, 118, 0, 118), "D", "d")
padBtn(UDim2.new(0, 59, 0, 0), "^", "up")
padBtn(UDim2.new(0, 118, 0, 59), "v", "down")

local mobileAim = false

local aimBtn = new("TextButton", {
	Size = UDim2.new(0, 74, 0, 74),
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, CFG.AimX, 1, CFG.AimY),
	BackgroundColor3 = Color3.fromRGB(10, 10, 12),
	Font = FONTB, TextSize = 14, TextColor3 = Color3.new(1, 1, 1),
	Text = "AIM", ZIndex = 36, Visible = TOUCH,
}, gui)
glass(aimBtn, 37, 0.65)
aimBtn.BackgroundTransparency = 0.15

local function aimRelease()
	mobileAim = false
	TweenService:Create(aimBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(10, 10, 12), TextColor3 = Color3.new(1, 1, 1) }):Play()
end

aimBtn.MouseButton1Down:Connect(function()
	if CFG.MoveBtns then return end
	mobileAim = true
	TweenService:Create(aimBtn, TweenInfo.new(0.1), { BackgroundColor3 = Color3.new(1, 1, 1), TextColor3 = Color3.fromRGB(8, 8, 10) }):Play()
end)
aimBtn.MouseButton1Up:Connect(aimRelease)
aimBtn.MouseLeave:Connect(aimRelease)

local flyBtn = new("TextButton", {
	Size = UDim2.new(0, 74, 0, 40),
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, CFG.FlyX, 1, CFG.FlyY),
	BackgroundColor3 = Color3.fromRGB(10, 10, 12),
	Font = FONTB, TextSize = 12, TextColor3 = Color3.new(1, 1, 1),
	Text = "FLY", ZIndex = 36, Visible = TOUCH,
}, gui)
glass(flyBtn, 12, 0.65)
flyBtn.BackgroundTransparency = 0.15

local plBtn = new("TextButton", {
	Size = UDim2.new(0, 74, 0, 40),
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, CFG.PlX, 1, CFG.PlY),
	BackgroundColor3 = Color3.fromRGB(10, 10, 12),
	Font = FONTB, TextSize = 12, TextColor3 = Color3.new(1, 1, 1),
	Text = "PL", ZIndex = 36, Visible = TOUCH,
}, gui)
glass(plBtn, 12, 0.65)
plBtn.BackgroundTransparency = 0.15

local float = new("TextButton", {
	Size = UDim2.new(0, 56, 0, 56),
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, CFG.FloatX, 1, CFG.FloatY),
	BackgroundColor3 = Color3.fromRGB(10, 10, 12),
	Font = FONTB, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
	Text = "FL", ZIndex = 37,
}, gui)
glass(float, 28, 0.7)
float.BackgroundTransparency = 0.15

--================= mover / fijar botones =================
local dragTargets = {
	{ obj = aimBtn, ax = "Aim" },
	{ obj = flyBtn, ax = "Fly" },
	{ obj = plBtn, ax = "Pl" },
	{ obj = float, ax = "Float" },
	{ obj = padGrab, ax = "Pad" },
	{ obj = pad, ax = "Pad" },
}

local function applyBtnPositions()
	aimBtn.Position = UDim2.new(1, CFG.AimX, 1, CFG.AimY)
	flyBtn.Position = UDim2.new(1, CFG.FlyX, 1, CFG.FlyY)
	plBtn.Position = UDim2.new(1, CFG.PlX, 1, CFG.PlY)
	float.Position = UDim2.new(1, CFG.FloatX, 1, CFG.FloatY)
	pad.Position = UDim2.new(0, CFG.PadX, 1, CFG.PadY)
end

local btnDrag, btnStart, btnBase, btnKey = false, nil, nil, nil
local btnMoved = 0
local suppressUntil = 0
local holdToken = 0
local pointerDown = false

local function beginBtnDrag(t, i)
	if btnDrag then return end
	btnDrag = true
	btnStart = i.Position
	btnKey = t.ax
	btnBase = Vector2.new(CFG[t.ax .. "X"], CFG[t.ax .. "Y"])
	btnMoved = 0
	mobileAim = false
end

bind(UIS.InputBegan, function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		pointerDown = true
	end
end)

for _, t in next, dragTargets do
	t.obj.InputBegan:Connect(function(i)
		if CFG.PinBtns then return end
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		if CFG.MoveBtns then
			beginBtnDrag(t, i)
			return
		end
		holdToken += 1
		local tok = holdToken
		task.delay(0.3, function()
			if tok ~= holdToken or not pointerDown or btnDrag then return end
			beginBtnDrag(t, i)
			notify("arrastrando")
		end)
	end)
end

bind(UIS.InputChanged, function(i)
	if not btnDrag then return end
	if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
		local d = i.Position - btnStart
		btnMoved = math.max(btnMoved, d.Magnitude)
		CFG[btnKey .. "X"] = btnBase.X + d.X
		CFG[btnKey .. "Y"] = btnBase.Y + d.Y
		applyBtnPositions()
	end
end)
bind(UIS.InputEnded, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		pointerDown = false
		if btnDrag and btnMoved > 6 then suppressUntil = os.clock() + 0.35 end
		btnDrag = false
	end
end)

local function paintBtns()
	for _, t in next, dragTargets do
		local st = t.obj:FindFirstChildOfClass("UIStroke")
		if st then
			if CFG.PinBtns then
				st.Transparency = 0.25
			elseif CFG.MoveBtns then
				st.Transparency = 0.05
			else
				st.Transparency = 0.65
			end
		end
	end
	padGrab.Visible = CFG.MoveBtns and not CFG.PinBtns
end

local sB = mkSection(pVis, "botones")
mkToggle(sB, "mover botones", CFG.MoveBtns, function(v)
	CFG.MoveBtns = v
	paintBtns()
	if v then
		notify(CFG.PinBtns and "modo mover (fijado: quita fijar)" or "arrastra los botones")
	end
end)
mkToggle(sB, "fijar botones", CFG.PinBtns, function(v)
	CFG.PinBtns = v
	btnDrag = false
	paintBtns()
	notify(v and "botones fijados" or "botones libres")
end)
mkButton(sB, "resetear posiciones", function()
	CFG.AimX, CFG.AimY = -94, -190
	CFG.FlyX, CFG.FlyY = -94, -240
	CFG.PlX, CFG.PlY = -174, -190
	CFG.FloatX, CFG.FloatY = -76, -116
	CFG.PadX, CFG.PadY = 16, -196
	applyBtnPositions()
	notify("posiciones reseteadas")
end)

--================= circulo del fov =================
local fovGui = new("Frame", {
	Size = UDim2.fromOffset(280, 280),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 5,
}, gui)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, fovGui)
local fovStroke = new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Transparency = 0.1 }, fovGui)

local fovGrab = new("Frame", {
	Size = UDim2.fromOffset(12, 12),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundColor3 = Color3.new(1, 1, 1),
	Visible = false,
	ZIndex = 7,
}, fovGui)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, fovGrab)
new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1 }, fovGrab)

local fovDistLabel = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 16),
	Position = UDim2.new(0, 0, 1, -24),
	BackgroundTransparency = 1, Font = FONTB, TextSize = 14,
	TextColor3 = Color3.new(1, 1, 1),
	Text = "", Visible = false, ZIndex = 7,
}, fovGui)
new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Transparency = 0.2 }, fovDistLabel)

local fovHit = new("TextButton", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1, Text = "",
	Visible = false, ZIndex = 6,
}, fovGui)

local fovDrag, fovStartPos, fovBase
fovHit.InputBegan:Connect(function(i)
	if CFG.FovPin then return end
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		fovDrag = true
		fovStartPos = i.Position
		fovBase = Vector2.new(CFG.FovX, CFG.FovY)
	end
end)
bind(UIS.InputChanged, function(i)
	if not fovDrag then return end
	if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
		local d = i.Position - fovStartPos
		CFG.FovX = fovBase.X + d.X
		CFG.FovY = fovBase.Y + d.Y
	end
end)
bind(UIS.InputEnded, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		fovDrag = false
	end
end)

--================= arrastrar ventana =================
local dragging, dragStart, startPos
header.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = i.Position
		startPos = win.Position
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
bind(UIS.InputChanged, function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dragStart
		local s = uiScale.Scale
		win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X / s, startPos.Y.Scale, startPos.Y.Offset + d.Y / s)
	end
end)

local minimized = false
btnMin.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		TweenService:Create(win, TweenInfo.new(0.28, Enum.EasingStyle.Quart), { Size = UDim2.new(0, 600, 0, 48) }):Play()
		sidebar.Visible = false
		content.Visible = false
		btnMin.Text = "+"
	else
		TweenService:Create(win, TweenInfo.new(0.28, Enum.EasingStyle.Quart), { Size = UDim2.new(0, 600, 0, 430) }):Play()
		sidebar.Visible = true
		content.Visible = true
		btnMin.Text = "-"
	end
end)
btnClose.MouseButton1Click:Connect(function() destroyAll() end)

setOpen = function(open)
	if open then
		applyScale()
		win.Visible = true
		win.Size = UDim2.new(0, 560, 0, 390)
		TweenService:Create(win, TweenInfo.new(0.3, Enum.EasingStyle.Quart), { Size = UDim2.new(0, 600, 0, 430) }):Play()
		TweenService:Create(blur, TweenInfo.new(0.3), { Size = 10 }):Play()
		float.Text = "x"
	else
		TweenService:Create(blur, TweenInfo.new(0.3), { Size = 0 }):Play()
		float.Text = "FL"
		win.Visible = false
	end
end

float.MouseButton1Click:Connect(function()
	if CFG.MoveBtns or os.clock() < suppressUntil then return end
	setOpen(not win.Visible)
end)

plBtn.MouseButton1Click:Connect(function()
	if CFG.MoveBtns or os.clock() < suppressUntil then return end
	selectTab(4)
	setOpen(true)
	notify("jugadores")
end)

flyBtn.MouseButton1Click:Connect(function()
	if CFG.MoveBtns or os.clock() < suppressUntil then return end
	applyFly(not CFG.Fly)
	if CFG.Fly then
		flyBtn.BackgroundColor3 = Color3.new(1, 1, 1)
		flyBtn.TextColor3 = Color3.fromRGB(8, 8, 10)
	else
		flyBtn.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
		flyBtn.TextColor3 = Color3.new(1, 1, 1)
	end
end)

bind(UIS.InputBegan, function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.RightShift then setOpen(not win.Visible) end
end)

--================= equipos =================
local function teamColor(plr)
	local n = plr.Team and plr.Team.Name or ""
	if n == "Guards" then return Color3.fromRGB(90, 150, 255) end
	if n == "Criminals" then return Color3.fromRGB(255, 120, 40) end
	return Color3.fromRGB(235, 235, 235)
end

local function isEnemy(plr)
	if not plr.Team or not LP.Team then return true end
	return plr.Team ~= LP.Team
end

--================= esp por gui =================
local espList = {}
local SKEL_SEGS = 12

local function seg(parent, z)
	return new("Frame", {
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(1, 1),
		Visible = false,
		ZIndex = z or 4,
	}, parent)
end

local function makeESP(plr)
	if espList[plr] then return end
	local o = {}
	o.box = new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(1, 1),
		Visible = false, ZIndex = 4,
	}, gui)
	o.boxStroke = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1 }, o.box)

	o.tracer = seg(gui, 3)
	o.skel = {}
	for i = 1, SKEL_SEGS do o.skel[i] = seg(gui, 4) end

	o.name = new("TextLabel", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1),
		Font = FONTB, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromOffset(140, 15), Visible = false, ZIndex = 5,
	}, gui)
	new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1 }, o.name)

	o.team = new("TextLabel", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1),
		Font = FONT, TextSize = 11, TextColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromOffset(140, 13), Visible = false, ZIndex = 5,
	}, gui)
	new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1 }, o.team)

	o.dist = new("TextLabel", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
		Font = FONT, TextSize = 12, TextColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromOffset(90, 14), Visible = false, ZIndex = 5,
	}, gui)
	new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1 }, o.dist)

	o.hpBg = new("Frame", {
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0),
		Size = UDim2.fromOffset(2, 1), Visible = false, ZIndex = 5,
	}, gui)
	o.hp = new("Frame", {
		BackgroundColor3 = Color3.fromRGB(90, 255, 120),
		BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1),
		Size = UDim2.fromOffset(2, 1), Visible = false, ZIndex = 6,
	}, gui)

	espList[plr] = o
end

local function clearESP(plr)
	local o = espList[plr]
	if not o then return end
	for k, v in next, o do
		if k == "skel" then
			for _, s in next, v do pcall(function() s:Destroy() end) end
		else
			pcall(function() v:Destroy() end)
		end
	end
	espList[plr] = nil
end

local function hideAll(o)
	o.box.Visible = false
	o.name.Visible = false
	o.team.Visible = false
	o.dist.Visible = false
	o.hp.Visible = false
	o.hpBg.Visible = false
	o.tracer.Visible = false
	for _, s in next, o.skel do s.Visible = false end
end

local function drawSeg(frame, a, b, col)
	local d = b - a
	local len = d.Magnitude
	if len < 1 then
		frame.Visible = false
		return
	end
	local mid = (a + b) / 2
	frame.Visible = true
	frame.Position = UDim2.fromOffset(mid.X, mid.Y)
	frame.Size = UDim2.fromOffset(len, 1)
	frame.Rotation = math.deg(math.atan2(d.Y, d.X))
	frame.BackgroundColor3 = col
end

local function drawSkeleton(o, char, cam, col)
	for _, s in next, o.skel do s.Visible = false end
	if not CFG.Skeleton then return end

	local joints = {}
	local function j(a, b)
		if a and b then table.insert(joints, { a, b }) end
	end
	local head = char:FindFirstChild("Head")

	if char:FindFirstChild("UpperTorso") then
		local ut = char:FindFirstChild("UpperTorso")
		local lt = char:FindFirstChild("LowerTorso")
		local lu, ll, lh = char:FindFirstChild("LeftUpperArm"), char:FindFirstChild("LeftLowerArm"), char:FindFirstChild("LeftHand")
		local ru, rl, rh = char:FindFirstChild("RightUpperArm"), char:FindFirstChild("RightLowerArm"), char:FindFirstChild("RightHand")
		local tul, tll, tf = char:FindFirstChild("LeftUpperLeg"), char:FindFirstChild("LeftLowerLeg"), char:FindFirstChild("LeftFoot")
		local trl, trr, trf = char:FindFirstChild("RightUpperLeg"), char:FindFirstChild("RightLowerLeg"), char:FindFirstChild("RightFoot")
		j(head, ut) j(ut, lt)
		j(ut, lu) j(lu, ll) j(ll, lh)
		j(ut, ru) j(ru, rl) j(rl, rh)
		j(lt, tul) j(tul, tll) j(tll, tf)
		j(lt, trl) j(trl, trr) j(trr, trf)
	else
		local torso = char:FindFirstChild("Torso")
		j(head, torso)
		j(torso, char:FindFirstChild("Left Arm"))
		j(torso, char:FindFirstChild("Right Arm"))
		j(torso, char:FindFirstChild("Left Leg"))
		j(torso, char:FindFirstChild("Right Leg"))
	end

	for i = 1, math.min(#joints, #o.skel) do
		local pa, ok1 = cam:WorldToViewportPoint(joints[i][1].Position)
		local pb, ok2 = cam:WorldToViewportPoint(joints[i][2].Position)
		if ok1 and ok2 then
			drawSeg(o.skel[i], Vector2.new(pa.X, pa.Y), Vector2.new(pb.X, pb.Y), col)
		end
	end
end

updateESP = function()
	local cam = Workspace.CurrentCamera
	if not cam then return end
	local vs = cam.ViewportSize

	for plr, o in next, espList do
		pcall(function()
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local head = char and char:FindFirstChild("Head")
			local valid = CFG.ESP and plr ~= LP and hum and hrp and head
				and hum.Health > 0 and (not CFG.ESPTeamCheck or isEnemy(plr))
			if not valid then hideAll(o) return end

			local top, onTop = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.6, 0))
			local bottom, onBottom = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
			if not onTop and not onBottom then hideAll(o) return end

			local col = teamColor(plr)
			local h = math.max(bottom.Y - top.Y, 8)
			local w = h * 0.55
			local left = top.X - w / 2

			o.box.Visible = CFG.Box
			o.box.Position = UDim2.fromOffset(top.X, top.Y)
			o.box.Size = UDim2.fromOffset(w, h)
			o.boxStroke.Color = col

			drawSkeleton(o, char, cam, col)

			o.name.Visible = CFG.Name
			o.name.Text = plr.Name
			o.name.TextColor3 = col
			o.name.Position = UDim2.fromOffset(top.X, top.Y - 1)

			o.team.Visible = CFG.Team
			o.team.Text = plr.Team and plr.Team.Name or "?"
			o.team.TextColor3 = col
			o.team.Position = UDim2.fromOffset(top.X, top.Y - 15)

			o.dist.Visible = CFG.Distance
			o.dist.Text = math.floor((cam.CFrame.Position - hrp.Position).Magnitude) .. "m"
			o.dist.TextColor3 = col
			o.dist.Position = UDim2.fromOffset(top.X, top.Y + h + 2)

			local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
			o.hpBg.Visible = CFG.Health
			o.hpBg.Position = UDim2.fromOffset(left - 6, top.Y)
			o.hpBg.Size = UDim2.fromOffset(2, h)
			o.hp.Visible = CFG.Health
			o.hp.BackgroundColor3 = Color3.fromRGB(90, 255, 120):Lerp(Color3.fromRGB(255, 70, 70), 1 - ratio)
			o.hp.Position = UDim2.fromOffset(left - 6, top.Y + h)
			o.hp.Size = UDim2.fromOffset(2, math.max(h * ratio, 1))

			o.tracer.Visible = CFG.Tracer
			drawSeg(o.tracer, Vector2.new(vs.X / 2, vs.Y), Vector2.new(bottom.X, bottom.Y), col)
		end)
	end
end

bind(Players.PlayerAdded, function(p)
	task.delay(1, function() pcall(makeESP, p) end)
end)
bind(Players.PlayerRemoving, function(p) clearESP(p) end)

--================= aimbot =================
local silentTarget
local lockTarget

local function fovCenter()
	local cam = Workspace.CurrentCamera
	local vs = cam and cam.ViewportSize or Vector2.new(1280, 720)
	return Vector2.new(vs.X / 2 + CFG.FovX, vs.Y / 2 + CFG.FovY)
end

local function getBest(maxFov)
	local cam = Workspace.CurrentCamera
	if not cam then return nil end
	local center = fovCenter()
	local best, bestD = nil, math.huge
	for _, plr in next, Players:GetPlayers() do
		if plr ~= LP and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
			if hum and hrp and hum.Health > 0 and (not CFG.TeamCheck or isEnemy(plr)) then
				local pos, on = cam:WorldToViewportPoint(hrp.Position)
				if on then
					local d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
					if d <= maxFov and d < bestD then best, bestD = plr, d end
				end
			end
		end
	end
	return best
end

aimStep = function()
	local cam = Workspace.CurrentCamera
	if not cam then return end

	silentTarget = CFG.Silent and getBest(CFG.SilentFOV) or nil

	lockTarget = nil
	local aiming = CFG.Aimbot and (mobileAim or (not TOUCH and UIS:IsKeyDown(CFG.AimKey)))
	if aiming then
		local t = getBest(CFG.FOV)
		if t and t.Character then
			lockTarget = t
			local part = t.Character:FindFirstChild(CFG.Hitbox) or t.Character:FindFirstChild("HumanoidRootPart")
			if part then
				cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, part.Position), math.clamp(CFG.Smooth, 0.02, 1))
			end
		end
	end

	local radius = CFG.Silent and CFG.SilentFOV or CFG.FOV

	fovGui.Visible = CFG.FovShow and (CFG.Aimbot or CFG.Silent)
	if fovGui.Visible then
		fovGui.Position = UDim2.new(0.5, CFG.FovX, 0.5, CFG.FovY)
		fovGui.Size = UDim2.fromOffset(radius * 2, radius * 2)
		fovStroke.Thickness = CFG.FovThick
		if CFG.FovTeamColor then
			fovStroke.Color = teamColor(lockTarget or LP)
		else
			fovStroke.Color = Color3.new(0, 0, 0)
		end
		fovHit.Visible = CFG.FovMove and not CFG.FovPin
		fovGrab.Visible = fovHit.Visible
	end

	local t = lockTarget or silentTarget
	local hrp = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
	if CFG.FovDist and fovGui.Visible and t and hrp then
		fovDistLabel.Visible = true
		fovDistLabel.Text = math.floor((cam.CFrame.Position - hrp.Position).Magnitude) .. " m"
		fovDistLabel.TextColor3 = teamColor(t)
	else
		fovDistLabel.Visible = false
	end

	if not fovGui.Visible then
		fovHit.Visible = false
		fovGrab.Visible = false
	end
end

pcall(function()
	local mt = getmt(game)
	local old = mt.__index
	setro(mt, false)
	mt.__index = nc(function(self, key)
		if key == "Hit" and CFG.Silent and silentTarget then
			local char = silentTarget.Character
			local part = char and char:FindFirstChild(CFG.SilentHitbox)
			if part then return CFrame.new(part.Position) end
		end
		return old(self, key)
	end)
	setro(mt, true)
end)

--================= auto disparo =================
local lastFire = 0

local function findGun()
	local char = LP.Character
	if not char then return nil end
	local equipped = char:FindFirstChildOfClass("Tool")
	if equipped and GUNS[equipped.Name] then return equipped end
	local bp = LP:FindFirstChild("Backpack")
	if not bp then return equipped end
	local fallback = equipped
	for _, t in next, bp:GetChildren() do
		if t:IsA("Tool") then
			if GUNS[t.Name] then
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum then pcall(function() hum:EquipTool(t) end) end
				return t
			end
			if not fallback then fallback = t end
		end
	end
	return fallback
end

local function autoFire()
	if not CFG.AutoFire then return end
	local aiming = mobileAim or (not TOUCH and UIS:IsKeyDown(CFG.AimKey))
	if CFG.AutoFireAim and not aiming then return end

	local t = silentTarget
	if not t and CFG.Aimbot then t = getBest(CFG.FOV) end
	if not t then return end

	local now = os.clock()
	if now - lastFire < CFG.FireRate / 1000 then return end

	local tool = findGun()
	if not tool then return end

	local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if hum and tool.Parent ~= LP.Character then
		pcall(function() hum:EquipTool(tool) end)
	end

	lastFire = now
	pcall(function() tool:Activate() end)
end

--================= fly =================
local flyBV, flyBG

applyFly = function(on)
	CFG.Fly = on
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyBG then flyBG:Destroy() flyBG = nil end

	if on and hrp then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then hum.PlatformStand = true end
		flyBV = Instance.new("BodyVelocity")
		flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		flyBV.Velocity = Vector3.new(0, 0, 0)
		flyBV.Parent = hrp
		flyBG = Instance.new("BodyGyro")
		flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		flyBG.P = 10000
		flyBG.D = 500
		flyBG.CFrame = hrp.CFrame
		flyBG.Parent = hrp
		pad.Visible = true
		notify("fly on")
	else
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then hum.PlatformStand = false end
		end
		pad.Visible = false
	end
end

applySpeed = function(on) CFG.Speed = on end

applyNoclip = function(on)
	CFG.Noclip = on
	if not on and LP.Character then
		for _, d in next, LP.Character:GetDescendants() do
			if d:IsA("BasePart") then d.CanCollide = true end
		end
	end
end

applyInfJump = function(on) CFG.InfJump = on end

applyShiftlock = function(on)
	CFG.Shiftlock = on
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local cam = Workspace.CurrentCamera
	if on then
		UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
		if not TOUCH then UIS.MouseIconEnabled = false end
		if cam then cam.CameraType = Enum.CameraType.Custom end
		if hum then
			hum.CameraOffset = Vector3.new(0, 1.5, 0)
			hum.AutoRotate = false
		end
	else
		UIS.MouseBehavior = Enum.MouseBehavior.Default
		if not TOUCH then UIS.MouseIconEnabled = true end
		if hum then
			hum.CameraOffset = Vector3.new(0, 0, 0)
			hum.AutoRotate = true
		end
	end
end

bind(UIS.JumpRequest, function()
	if not CFG.InfJump then return end
	local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

--================= potato =================
local potatoStore = {}
local potatoOn = false
local POTATO = {
	Texture = true, Decal = true, ParticleEmitter = true, Trail = true,
	Beam = true, Sparkles = true, SurfaceAppearance = true,
}

applyPotato = function(on)
	CFG.Potato = on
	if on then
		if potatoOn then return end
		potatoOn = true
		potatoStore.light = {
			amb = Lighting.Ambient, out = Lighting.OutdoorAmbient,
			bright = Lighting.Brightness, shadows = Lighting.GlobalShadows,
		}
		Lighting.GlobalShadows = false
		Lighting.Brightness = 1
		pcall(function() settings().Rendering.QualityLevel = 1 end)
		pcall(function() Workspace.Terrain.Decoration = false end)
		for _, d in next, Workspace:GetDescendants() do
			if POTATO[d.ClassName] then
				table.insert(potatoStore, { obj = d, parent = d.Parent })
				d.Parent = nil
			end
		end
	else
		if not potatoOn then return end
		potatoOn = false
		local l = potatoStore.light
		if l then
			Lighting.Ambient = l.amb
			Lighting.OutdoorAmbient = l.out
			Lighting.Brightness = l.bright
			Lighting.GlobalShadows = l.shadows
		end
		pcall(function() settings().Rendering.QualityLevel = 3 end)
		pcall(function() Workspace.Terrain.Decoration = true end)
		for i = 1, #potatoStore do
			local e = potatoStore[i]
			if e and e.obj and e.parent then pcall(function() e.obj.Parent = e.parent end) end
			potatoStore[i] = nil
		end
	end
end

local fbStore
applyFullbright = function(on)
	CFG.Fullbright = on
	if on then
		if not fbStore then fbStore = { amb = Lighting.Ambient, out = Lighting.OutdoorAmbient, bright = Lighting.Brightness } end
		Lighting.Ambient = Color3.new(1, 1, 1)
		Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
		Lighting.Brightness = 3
	elseif fbStore then
		Lighting.Ambient = fbStore.amb
		Lighting.OutdoorAmbient = fbStore.out
		Lighting.Brightness = fbStore.bright
		fbStore = nil
	end
end

local fogStore
applyNoFog = function(on)
	CFG.NoFog = on
	if on then
		if not fogStore then fogStore = { s = Lighting.FogStart, e = Lighting.FogEnd } end
		Lighting.FogStart = 1e6
		Lighting.FogEnd = 1e6
	elseif fogStore then
		Lighting.FogStart = fogStore.s
		Lighting.FogEnd = fogStore.e
		fogStore = nil
	end
end

--================= armas =================
giveWeapon = function(name)
	if type(name) ~= "string" or name == "" then return end
	local remotes = RS:FindFirstChild("Remotes")
	local remote = remotes and remotes:FindFirstChild("giveTool")
	if not remote then
		notify("giveTool no encontrado", true)
		return
	end
	if remote:IsA("RemoteEvent") then
		pcall(function() remote:FireServer(name) end)
	elseif remote:IsA("RemoteFunction") then
		pcall(function() remote:InvokeServer(name) end)
	end
	notify("arma: " .. name)
end

refreshPlayers = function()
	for _, c in next, playersList:GetChildren() do
		if c:IsA("TextButton") then c:Destroy() end
	end
	for _, plr in next, Players:GetPlayers() do
		if plr ~= LP then
			local label = (plr.Team and ("[" .. plr.Team.Name .. "] ") or "") .. plr.Name
			local b = mkButton(playersList, label, function()
				local char = plr.Character
				local myChar = LP.Character
				if char and myChar then
					local hrp = char:FindFirstChild("HumanoidRootPart")
					local myHrp = myChar:FindFirstChild("HumanoidRootPart")
					if hrp and myHrp then
						myHrp.CFrame = hrp.CFrame * CFrame.new(0, 0, 3)
						notify("tp a " .. plr.Name)
					end
				end
			end)
			b.TextXAlignment = Enum.TextXAlignment.Left
		end
	end
end
bind(Players.PlayerAdded, function() task.delay(0.4, function() pcall(refreshPlayers) end) end)
bind(Players.PlayerRemoving, function() task.delay(0.2, function() pcall(refreshPlayers) end) end)

--================= loop =================
movementStep = function()
	local char = LP.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")

	if CFG.Speed and hum then hum.WalkSpeed = CFG.SpeedValue end

	if CFG.Noclip then
		for _, d in next, char:GetDescendants() do
			if d:IsA("BasePart") and d.CanCollide then d.CanCollide = false end
		end
	end

	if CFG.Fly and flyBV and flyBG then
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hrp then applyFly(false) return end
		local cam = Workspace.CurrentCamera
		local dir = Vector3.new(0, 0, 0)
		if UIS:IsKeyDown(Enum.KeyCode.W) or mobile.w then dir += cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) or mobile.s then dir -= cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) or mobile.d then dir += cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) or mobile.a then dir -= cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.Space) or mobile.up then dir += Vector3.new(0, 1, 0) end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or mobile.down then dir -= Vector3.new(0, 1, 0) end
		flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * CFG.FlySpeed or Vector3.new(0, 0, 0)
		flyBG.CFrame = cam.CFrame
	end
end

bind(RunService.RenderStepped, function()
	pcall(aimStep)
	pcall(autoFire)
	pcall(updateESP)
	pcall(movementStep)
end)

bind(UIS:GetPropertyChangedSignal("TouchEnabled"), function()
	TOUCH = UIS.TouchEnabled
	aimBtn.Visible = TOUCH
	flyBtn.Visible = TOUCH
	plBtn.Visible = TOUCH
end)

if Workspace.CurrentCamera then
	table.insert(conns, Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		pcall(applyScale)
		pcall(applyBtnPositions)
	end))
end

--================= cierre =================
destroyAll = function()
	if env.FuckLife then env.FuckLife = nil end
	for _, c in next, conns do pcall(function() c:Disconnect() end) end
	pcall(function() if CFG.Fly then applyFly(false) end end)
	pcall(function() if CFG.Noclip then applyNoclip(false) end end)
	pcall(function() if CFG.Shiftlock then applyShiftlock(false) end end)
	pcall(function() if CFG.Potato then applyPotato(false) end end)
	pcall(function() if CFG.Fullbright then applyFullbright(false) end end)
	pcall(function() if CFG.NoFog then applyNoFog(false) end end)
	for plr in next, espList do clearESP(plr) end
	pcall(function() blur:Destroy() end)
	pcall(function() gui:Destroy() end)
end

env.FuckLife = { Destroy = destroyAll }

--================= secuencia de inyeccion =================
task.spawn(function()
	for i, line in next, LOGS do
		console.Text = console.Text .. line .. "\n"
		TweenService:Create(bar, TweenInfo.new(0.13), { Size = UDim2.new(i / #LOGS, 0, 1, 0) }):Play()
		TweenService:Create(blur, TweenInfo.new(0.15), { Size = 14 }):Play()
		task.wait(0.16)
	end
	TweenService:Create(blur, TweenInfo.new(0.35), { Size = 0 }):Play()
	task.wait(0.4)

	for _, d in next, overlay:GetDescendants() do
		if d:IsA("TextLabel") then
			TweenService:Create(d, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
		elseif d:IsA("Frame") then
			TweenService:Create(d, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
		elseif d:IsA("UIStroke") then
			TweenService:Create(d, TweenInfo.new(0.3), { Transparency = 1 }):Play()
		end
	end
	TweenService:Create(overlay, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
	task.wait(0.45)
	overlay:Destroy()

	for _, plr in next, Players:GetPlayers() do
		if plr ~= LP then pcall(makeESP, plr) end
	end

	setOpen(true)
	pcall(function() giveWeapon(WEAPON) end)
	notify("fuck life.lol cargado")
end)

end)

if not ok then
	warn("[fuck life.lol] " .. tostring(err))
	pcall(function()
		local pg = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not pg then return end
		local g = Instance.new("ScreenGui")
		g.Name = "FuckLifeError"
		g.Parent = pg
		local f = Instance.new("TextLabel")
		f.Size = UDim2.new(0, 300, 0, 90)
		f.Position = UDim2.new(0.5, -150, 0, 20)
		f.BackgroundColor3 = Color3.new(0, 0, 0)
		f.BackgroundTransparency = 0.2
		f.TextColor3 = Color3.fromRGB(255, 110, 110)
		f.Font = Enum.Font.Code
		f.TextSize = 11
		f.TextWrapped = true
		f.Text = "fuck life.lol error:\n" .. tostring(err)
		f.Parent = g
	end)
end
]==], "fucklife")()
