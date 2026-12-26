--[[
BANNER + VERIFICATION
    - Part 1: Discord banner at the top of the screen (stays on screen, tap to copy invite)
    - Part 2: 8-step verification window in the center (endless)
]]

---------------------------------------------------------------- PART 1: BANNER
task.spawn(function()
	--[[
		ASTRA SCRIPTS  •  DISCORD BANNER   (mobile + PC)

		Shows an Astra Scripts Discord banner near the top of the screen (with a gap
		above it). Does not run any other script — this is the banner on its own.
		Tap / click the banner to copy your invite link.
	]]

	local Config = {
		Link         = "https://discord.gg/WRWJpA6ja",
		BannerName   = "Astra Scripts",
		BannerTag    = "OFFICIAL",                           -- small tag after the name
		BannerSub    = "JOIN OUR DISCORD TO REPORT ANY SCRIPT BUGS OR ISSUES!",
		BannerLogo   = "rbxassetid://79473796108073",        -- Astra Scripts profile picture
		BannerAccent = Color3.fromRGB(45, 140, 255),
		BannerColor  = Color3.fromRGB(11, 14, 24),           -- dark background colour

		-- banner size in pixels (a different size for PC and for phones/tablets)
		PC     = { Width = 520, Height = 82 },
		Mobile = { Width = 360, Height = 66 },

		BannerStays = true,      -- true = the banner stays on screen for good
		BannerAfterSeconds = 6,  -- only if BannerStays = false: seconds it stays on screen before closing
	}

	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")

	local roots = {}
	if gethui then pcall(function() table.insert(roots, gethui()) end) end
	pcall(function() table.insert(roots, game:GetService("CoreGui")) end)
	pcall(function() table.insert(roots, Players.LocalPlayer:WaitForChild("PlayerGui")) end)

	local gui = Instance.new("ScreenGui")
	gui.Name = "AstraBanner"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 2147483647
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = roots[1] or Players.LocalPlayer:WaitForChild("PlayerGui")

	local touchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

	----------------------------------------------------------------------
	-- banner
	----------------------------------------------------------------------
	local B = { hv = 0, cp = 0, hover = false }
	local white = Color3.new(1, 1, 1)
	local acc = Config.BannerAccent
	local acc2 = acc:Lerp(white, 0.45)
	local greenDot = Color3.fromRGB(70, 230, 140)
	local NSK = NumberSequenceKeypoint.new
	local CSK = ColorSequenceKeypoint.new

	local function corner(p, r)
		local c = Instance.new("UICorner"); c.CornerRadius = r or UDim.new(1, 0); c.Parent = p; return c
	end
	local function accentGrad(p, rot)
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({ CSK(0, acc), CSK(0.5, acc2), CSK(1, acc) })
		g.Rotation = rot or 0
		g.Parent = p
		return g
	end
	local function frame(parent, z)
		local f = Instance.new("Frame")
		f.BackgroundColor3 = white; f.BorderSizePixel = 0; f.ZIndex = z or 1; f.Parent = parent
		return f
	end
	local function label(parent, text, font, color, z)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1; l.Text = text; l.Font = font; l.TextColor3 = color
		l.TextXAlignment = Enum.TextXAlignment.Left; l.TextTruncate = Enum.TextTruncate.AtEnd
		l.ZIndex = z or 1; l.Parent = parent
		return l
	end

	-- root = click + hover area
	local root = Instance.new("TextButton")
	root.AnchorPoint = Vector2.new(0.5, 0)
	root.AutoButtonColor = false
	root.BackgroundTransparency = 1
	root.Text = ""
	root.ZIndex = 1001
	root.Visible = false
	root.Parent = gui
	local punch = Instance.new("UIScale"); punch.Parent = root

	-- soft drop shadow
	local shadow = frame(root, 0)
	shadow.BackgroundColor3 = Color3.new(0, 0, 0)
	shadow.Position = UDim2.new(0, 8, 0, 10)
	shadow.Size = UDim2.new(1, -16, 1, 0)
	shadow.BackgroundTransparency = 1
	corner(shadow, UDim.new(0, 22))
	shadow.Visible = false

	-- colour glow behind
	local glow = frame(root, 1)
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.fromScale(0.5, 0.5)
	glow.Size = UDim2.new(1, 26, 1, 26)
	glow.BackgroundTransparency = 0.85
	corner(glow, UDim.new(0, 26))
	accentGrad(glow, 45)
	glow.Visible = false

	-- body (clips the shine, the light blob and the particles to the rounded corners)
	local body = Instance.new("CanvasGroup")
	body.Size = UDim2.fromScale(1, 1)
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.ZIndex = 2
	body.GroupTransparency = 1
	body.Parent = root
	corner(body, UDim.new(0, 18))

	local bg = frame(body, 1)
	bg.Size = UDim2.fromScale(1, 1)
	local bgGrad = Instance.new("UIGradient")
	bgGrad.Color = ColorSequence.new({
		CSK(0, Config.BannerColor:Lerp(acc, 0.10)),
		CSK(0.5, Config.BannerColor:Lerp(acc, 0.34)),
		CSK(1, Config.BannerColor:Lerp(acc, 0.12)),
	})
	bgGrad.Rotation = 25
	bgGrad.Parent = bg

	-- slow moving light blob
	local blob = frame(body, 2)
	blob.AnchorPoint = Vector2.new(0.5, 0.5)
	blob.BackgroundColor3 = acc
	blob.BackgroundTransparency = 0.82
	corner(blob)

	-- shine that sweeps across
	local shine = frame(body, 5)
	shine.AnchorPoint = Vector2.new(0.5, 0.5)
	shine.Size = UDim2.new(0, 44, 2, 0)
	shine.Rotation = 20
	local shineGrad = Instance.new("UIGradient")
	shineGrad.Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.5, 0.82), NSK(1, 1) })
	shineGrad.Parent = shine

	-- twinkling particles
	local dots = {}
	for i = 1, 9 do
		local d = frame(body, 3)
		local sz = 2 + (i % 3)
		d.Size = UDim2.fromOffset(sz, sz)
		d.AnchorPoint = Vector2.new(0.5, 0.5)
		d.BackgroundColor3 = (i % 2 == 0) and white or acc2
		corner(d)
		dots[i] = { obj = d, x = (i * 0.137) % 1, y = (i * 0.291) % 1, sp = 0.03 + (i % 4) * 0.012, ph = i * 1.7 }
	end

	-- glowing line along the bottom edge
	local line = frame(body, 6)
	line.AnchorPoint = Vector2.new(0, 1)
	line.Position = UDim2.fromScale(0, 1)
	line.Size = UDim2.new(1, 0, 0, 2)
	local lineGrad = Instance.new("UIGradient")
	lineGrad.Color = ColorSequence.new({ CSK(0, acc), CSK(0.5, white), CSK(1, acc) })
	lineGrad.Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.5, 0), NSK(1, 1) })
	lineGrad.Parent = line

	-- animated border (own frame, never clipped)
	local border = Instance.new("Frame")
	border.Size = UDim2.fromScale(1, 1)
	border.BackgroundTransparency = 1
	border.ZIndex = 10
	border.Parent = root
	corner(border, UDim.new(0, 18))
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.8; stroke.Color = white
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = border
	local borderGrad = accentGrad(stroke, 0)
	borderGrad.Transparency = NumberSequence.new({ NSK(0, 0), NSK(0.4, 0.85), NSK(0.6, 0.85), NSK(1, 0) })

	-- profile picture with a spinning ring and an "online" dot
	local avWrap = Instance.new("Frame")
	avWrap.BackgroundTransparency = 1
	avWrap.AnchorPoint = Vector2.new(0, 0.5)
	avWrap.ZIndex = 20
	avWrap.Parent = root
	local ring = Instance.new("Frame")
	ring.Size = UDim2.fromScale(1, 1); ring.BackgroundTransparency = 1; ring.ZIndex = 20; ring.Parent = avWrap
	corner(ring)
	local ringStroke = Instance.new("UIStroke")
	ringStroke.Thickness = 2.2; ringStroke.Color = white
	ringStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ringStroke.Parent = ring
	local ringGrad = accentGrad(ringStroke, 0)
	ringGrad.Transparency = NumberSequence.new({ NSK(0, 0), NSK(0.55, 1), NSK(1, 0) })

	local circle = Instance.new("CanvasGroup")
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.fromScale(0.5, 0.5)
	circle.Size = UDim2.fromScale(0.8, 0.8)
	circle.BackgroundColor3 = Config.BannerColor
	circle.BorderSizePixel = 0
	circle.ZIndex = 21
	circle.Parent = avWrap
	corner(circle)
	local logo = Instance.new("ImageLabel")
	logo.Size = UDim2.fromScale(1, 1); logo.BackgroundTransparency = 1
	logo.Image = Config.BannerLogo; logo.ScaleType = Enum.ScaleType.Crop
	logo.ZIndex = 22; logo.Parent = circle

	local dotPulse = frame(avWrap, 23)
	dotPulse.AnchorPoint = Vector2.new(0.5, 0.5)
	dotPulse.BackgroundColor3 = greenDot
	corner(dotPulse)
	local dotBack = frame(avWrap, 24)
	dotBack.AnchorPoint = Vector2.new(0.5, 0.5)
	dotBack.BackgroundColor3 = Config.BannerColor
	corner(dotBack)
	local dot = frame(avWrap, 25)
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.BackgroundColor3 = greenDot
	corner(dot)

	-- texts
	local title = label(root, Config.BannerName, Enum.Font.GothamBlack, white, 20)
	local titleGrad = Instance.new("UIGradient")
	titleGrad.Color = ColorSequence.new({ CSK(0, white), CSK(0.5, acc2), CSK(1, white) })
	titleGrad.Parent = title

	local chip = frame(root, 20)
	chip.BackgroundColor3 = acc
	chip.BackgroundTransparency = 1
	corner(chip)
	local chipStroke = Instance.new("UIStroke")
	chipStroke.Thickness = 1; chipStroke.Color = acc2; chipStroke.Transparency = 1; chipStroke.Parent = chip
	local chipText = Instance.new("TextLabel")
	chipText.Size = UDim2.fromScale(1, 1); chipText.BackgroundTransparency = 1
	chipText.Font = Enum.Font.GothamBold; chipText.Text = Config.BannerTag
	chipText.TextColor3 = white; chipText.TextTransparency = 1; chipText.ZIndex = 21; chipText.Parent = chip

	local sub = label(root, Config.BannerSub, Enum.Font.GothamMedium, Color3.fromRGB(196, 204, 222), 20)
	sub.TextWrapped = true
	sub.TextTruncate = Enum.TextTruncate.None
	sub.TextYAlignment = Enum.TextYAlignment.Top
	local linkText = Config.Link:gsub("^https?://", "")
	local link = label(root, linkText, Enum.Font.GothamBold, acc2, 20)

	-- join button (clips its own little shine)
	local join = frame(root, 20)
	join.ClipsDescendants = true
	corner(join)
	local joinGrad = accentGrad(join, 0)
	local joinShine = frame(join, 21)
	joinShine.AnchorPoint = Vector2.new(0.5, 0.5)
	joinShine.Size = UDim2.new(0, 16, 2, 0)
	joinShine.Rotation = 20
	local joinShineGrad = Instance.new("UIGradient")
	joinShineGrad.Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.5, 0.55), NSK(1, 1) })
	joinShineGrad.Parent = joinShine
	local joinText = Instance.new("TextLabel")
	joinText.Size = UDim2.fromScale(1, 1); joinText.BackgroundTransparency = 1
	joinText.Font = Enum.Font.GothamBlack; joinText.Text = "JOIN"; joinText.TextColor3 = white
	joinText.ZIndex = 22; joinText.Parent = join

	-- hover (PC)
	root.MouseEnter:Connect(function() B.hover = true end)
	root.MouseLeave:Connect(function() B.hover = false end)

	-- click: copy the invite, press effect, little sparks flying out of the button
	local tick = 0
	root.Activated:Connect(function()
		local fn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
		if fn then pcall(fn, Config.Link) end
		tick = tick + 1
		local mine = tick
		joinText.Text = "COPIED!"
		link.Text = "Link copied to clipboard"
		B.cp = 1
		local c = B.joinCenter or Vector2.new(0, 0)
		for i = 1, 12 do
			local sz = 3 + (i % 3)
			local s = frame(root, 40)
			s.AnchorPoint = Vector2.new(0.5, 0.5)
			s.BackgroundColor3 = (i % 2 == 0) and white or acc2
			s.Size = UDim2.fromOffset(sz, sz)
			s.Position = UDim2.fromOffset(c.X, c.Y)
			corner(s)
			local ang = (i / 12) * math.pi * 2 + (i % 2) * 0.3
			local dist = 26 + (i % 4) * 8
			TweenService:Create(s, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.fromOffset(c.X + math.cos(ang) * dist, c.Y + math.sin(ang) * dist),
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(0, 0),
			}):Play()
			task.delay(0.7, function() s:Destroy() end)
		end
		task.delay(1.8, function()
			if tick == mine then
				joinText.Text = "JOIN"
				link.Text = linkText
			end
		end)
	end)

	-- if the profile picture does not load, try the thumbnail version
	task.spawn(function()
		local waited = 0
		while waited < 3 and not logo.IsLoaded do task.wait(0.25); waited = waited + 0.25 end
		if logo.IsLoaded then return end
		local id = tostring(Config.BannerLogo):match("%d+")
		if id then logo.Image = "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420" end
	end)

	B.shownAt = nil
	function B.update(t, bw, bh)
		local dt = math.clamp(t - (B.last or t), 0, 0.1)
		B.last = t
		local tt = t - B.shownAt
		local p = math.clamp(tt / 0.8, 0, 1)
		local e = 1 + 2.70158 * (p - 1) ^ 3 + 1.70158 * (p - 1) ^ 2 -- drop-in with a small bounce
		local top = math.max(18, gui.AbsoluteSize.Y * 0.05)           -- space above, so it never touches the edge

		-- hover and press easing
		B.hv = B.hv + ((B.hover and 1 or 0) - B.hv) * math.min(dt * 10, 1)
		B.cp = math.max(0, B.cp - dt * 4)

		root.Size = UDim2.fromOffset(bw, bh)
		root.Position = UDim2.new(0.5, 0, 0, top - (1 - e) * (bh + top + 40) - B.hv * 3 + math.sin(t * 1.8) * 1.5 * p)
		punch.Scale = (0.9 + 0.1 * e) * (1 + 0.02 * B.hv) * (1 - 0.05 * B.cp)
		body.GroupTransparency = 1 - math.min(p * 3, 1)
		shadow.BackgroundTransparency = 0.55 + 0.45 * (1 - math.min(p * 2, 1))

		-- moving colours and light
		glow.BackgroundTransparency = 0.85 - 0.07 * B.hv + math.sin(t * 2) * 0.04
		bgGrad.Rotation = 25 + math.sin(t * 0.5) * 25
		borderGrad.Rotation = (t * 60) % 360
		stroke.Thickness = 1.8 + B.hv * 0.8
		ringGrad.Rotation = (t * 180) % 360
		titleGrad.Offset = Vector2.new(math.sin(t * 1.5) * 0.3, 0)
		joinGrad.Offset = Vector2.new(math.sin(t * 1.8) * 0.3, 0)
		lineGrad.Offset = Vector2.new(((t * 0.45) % 2) - 1, 0)
		shine.Position = UDim2.new(0, ((t % 3.4) / 3.4) * (bw + 140) - 70, 0.5, 0)
		blob.Size = UDim2.fromOffset(bh * 2.2, bh * 2.2)
		blob.Position = UDim2.new(0, (0.5 + 0.5 * math.sin(t * 0.55)) * bw, 0.5, math.cos(t * 0.4) * bh * 0.2)
		for _, d in ipairs(dots) do
			d.y = d.y - d.sp * dt
			if d.y < -0.05 then d.y = 1.05 end
			d.obj.Position = UDim2.fromScale(d.x, d.y)
			d.obj.BackgroundTransparency = 0.45 + 0.4 * math.sin(t * 2 + d.ph)
		end

		-- layout (everything scales with the banner height)
		local pad = bh * 0.14
		local av = bh * 0.62
		avWrap.Size = UDim2.fromOffset(av, av)
		avWrap.Position = UDim2.fromOffset(pad, bh / 2)

		local ds = av * 0.24 -- online dot
		local dx, dy = av * 0.82, av * 0.82
		dot.Size = UDim2.fromOffset(ds, ds); dot.Position = UDim2.fromOffset(dx, dy)
		dotBack.Size = UDim2.fromOffset(ds + 4, ds + 4); dotBack.Position = UDim2.fromOffset(dx, dy)
		local pulse = (t % 1.6) / 1.6
		dotPulse.Size = UDim2.fromOffset(ds * (1 + pulse * 1.6), ds * (1 + pulse * 1.6))
		dotPulse.Position = UDim2.fromOffset(dx, dy)
		dotPulse.BackgroundTransparency = 0.3 + pulse * 0.7

		local tx = pad + av + pad * 0.9
		local joinW, joinH = bh * 1.05, bh * 0.42
		local textW = math.max(60, bw - tx - joinW - pad * 2)

		-- staggered fade-in of the texts
		local function tr(delay) return 1 - math.clamp((tt - delay) / 0.4, 0, 1) end

		title.Position = UDim2.fromOffset(tx, bh * 0.09)
		title.Size = UDim2.fromOffset(textW, bh * 0.27)
		title.TextSize = math.max(11, math.floor(bh * 0.25))
		title.TextTransparency = tr(0.15)

		-- small "OFFICIAL" tag right after the name
		local chipH = bh * 0.2
		chipText.TextSize = math.max(7, math.floor(bh * 0.105))
		local chipW = chipText.TextBounds.X + bh * 0.2
		local chipX = tx + title.TextBounds.X + bh * 0.1
		chip.Size = UDim2.fromOffset(chipW, chipH)
		chip.Position = UDim2.fromOffset(chipX, bh * 0.09 + (bh * 0.27 - chipH) / 2)
		chip.Visible = (chipX + chipW) <= (tx + textW)
		chip.BackgroundTransparency = 0.78 + 0.22 * tr(0.5)
		chipStroke.Transparency = 0.5 + 0.5 * tr(0.5)
		chipText.TextTransparency = tr(0.5)

		sub.Position = UDim2.fromOffset(tx, bh * 0.38)
		sub.Size = UDim2.fromOffset(textW, bh * 0.38)
		sub.TextSize = math.max(8, math.floor(bh * 0.15))
		sub.TextTransparency = tr(0.3)

		link.Position = UDim2.fromOffset(tx, bh * 0.78)
		link.Size = UDim2.fromOffset(textW, bh * 0.16)
		link.TextSize = math.max(8, math.floor(bh * 0.135))
		link.TextTransparency = tr(0.45)

		join.Size = UDim2.fromOffset(joinW, joinH)
		join.Position = UDim2.fromOffset(bw - pad - joinW, (bh - joinH) / 2)
		join.BackgroundTransparency = tr(0.35)
		joinText.TextSize = math.max(9, math.floor(bh * 0.19))
		joinText.TextTransparency = tr(0.35)
		joinShine.Position = UDim2.new(0, (((t + 0.8) % 2.6) / 2.6) * (joinW + 40) - 20, 0.5, 0)
		B.joinCenter = Vector2.new(bw - pad - joinW / 2, bh / 2)
	end

	----------------------------------------------------------------------
	-- show the banner (no other script to wait for)
	----------------------------------------------------------------------
	local startedAt = os.clock()
	local goneAt

	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - startedAt
		local vp = gui.AbsoluteSize
		if vp.Y <= 0 then return end

		if B.closed then
			conn:Disconnect(); gui:Destroy()
			return
		end
		if not Config.BannerStays then
			goneAt = goneAt or t
			if t - goneAt > Config.BannerAfterSeconds then
				conn:Disconnect(); gui:Destroy()
				return
			end
		end

		if not B.shownAt then B.shownAt = t end
		root.Visible = true
		local bw, bh
		if touchOnly then
			bw = math.min(Config.Mobile.Width, vp.X - 12)
			bh = Config.Mobile.Height
		else
			bw = math.min(Config.PC.Width, vp.X - 12)
			bh = Config.PC.Height
		end
		local ok = pcall(B.update, t, bw, bh)
		if not ok then warn("[Astra Scripts] banner error") end
	end)
end)

---------------------------------------------------------------- PART 2: VERIFICATION
--[[
    8-STEP VERIFICATION UI  (same style as the banner)
    ----------------------------------------
    1. I'm not a robot
    2. Memory flash
    3. Order memory
    4. Simon Says
    5. Find the pairs
    6. Shell game
    7. Spot the change
    8. Sliding puzzle

    Endless: after Step 8 it starts again from Step 1, forever.
]]

local TITLE = "VERIFICATION"
local LOOP  = 0

local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS          = game:GetService("UserInputService")

local TOTAL = 8

-- colors
-- same colours as the banner
local ACC    = Color3.fromRGB(45, 140, 255)                 -- accent (banner blue)
local WHITE  = Color3.fromRGB(255, 255, 255)
local ACC2   = ACC:Lerp(WHITE, 0.45)                        -- light accent
local BG     = Color3.fromRGB(11, 14, 24)                   -- banner background
local PANEL  = BG:Lerp(ACC, 0.10)
local TILE   = BG:Lerp(ACC, 0.16)
local STROKE = BG:Lerp(ACC, 0.38)
local HOVER  = BG:Lerp(ACC, 0.75)
local TEXT   = Color3.fromRGB(235, 240, 250)
local SUB    = Color3.fromRGB(160, 172, 198)
local SEL    = ACC2                                         -- selected tile outline
local GREEN  = Color3.fromRGB(60, 220, 130)
local RED    = Color3.fromRGB(255, 75, 95)

local POOL = {"🗡️","🛡️","💎","🔫","💣","👑","🍎","🔑","⚡","🎯","🧪","🪓","🏹","🔥","💰","🧲"}

---------------------------------------------------------------- helpers
local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end
local function corner(o, r) mk("UICorner", {CornerRadius = UDim.new(0, r or 8)}, o) end
local function stroke(o, c, t)
    return mk("UIStroke", {Color = c or STROKE, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
end

local function copy(t) local n = {} for i, v in ipairs(t) do n[i] = v end return n end
local function shuffle(t)
    local a = copy(t)
    for i = #a, 2, -1 do local j = math.random(1, i) a[i], a[j] = a[j], a[i] end
    return a
end
local function pickN(t, n) local s = shuffle(t) local r = {} for i = 1, n do r[i] = s[i] end return r end
local function without(t, ex)
    local r = {}
    for _, v in ipairs(t) do if not table.find(ex, v) then r[#r + 1] = v end end
    return r
end
local function concat(a, b) local r = copy(a) for _, v in ipairs(b) do r[#r + 1] = v end return r end

---------------------------------------------------------------- window
local gui = Instance.new("ScreenGui")
gui.Name = "AstraVerifyUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 1000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local ok = pcall(function()
    gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not ok or not gui.Parent then
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local RunService = game:GetService("RunService")
local function tw(o, t, props, style, dir)
    local x = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    x:Play()
    return x
end

local CSK, NSK = ColorSequenceKeypoint.new, NumberSequenceKeypoint.new
local PROFILE = "rbxassetid://79473796108073" -- Astra Scripts profile picture (same as the banner)
local ringGrads = {}

-- round profile picture with a spinning ring and a green "online" dot (like the banner)
local function profile(parent, x, y, size, z)
    local wrap = mk("Frame", {
        Size = UDim2.fromOffset(size, size), Position = UDim2.fromOffset(x, y),
        BackgroundTransparency = 1, ZIndex = z,
    }, parent)
    local ring = mk("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = z}, wrap)
    corner(ring, 999)
    local rs = mk("UIStroke", {Color = WHITE, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, ring)
    ringGrads[#ringGrads + 1] = mk("UIGradient", {
        Color = ColorSequence.new({CSK(0, ACC), CSK(0.5, ACC2), CSK(1, ACC)}),
        Transparency = NumberSequence.new({NSK(0, 0), NSK(0.55, 1), NSK(1, 0)}),
    }, rs)
    local circle = mk("ImageLabel", {
        Size = UDim2.fromScale(0.8, 0.8), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = BG, BorderSizePixel = 0, Image = PROFILE, ScaleType = Enum.ScaleType.Crop, ZIndex = z + 1,
    }, wrap)
    corner(circle, 999)
    local ds = math.max(5, math.floor(size * 0.24))
    local back = mk("Frame", {
        Size = UDim2.fromOffset(ds + 3, ds + 3), Position = UDim2.fromScale(0.82, 0.82), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = BG, BorderSizePixel = 0, ZIndex = z + 2,
    }, wrap)
    corner(back, 999)
    local d = mk("Frame", {
        Size = UDim2.fromOffset(ds, ds), Position = UDim2.fromScale(0.82, 0.82), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = GREEN, BorderSizePixel = 0, ZIndex = z + 3,
    }, wrap)
    corner(d, 999)
    -- if the picture does not load, try the thumbnail version
    task.spawn(function()
        local waited = 0
        while waited < 3 and not circle.IsLoaded do task.wait(0.25) waited += 0.25 end
        if circle.IsLoaded then return end
        local id = PROFILE:match("%d+")
        if id then circle.Image = "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420" end
    end)
    return wrap
end

-- holder: centers + scales the window and carries the glow behind it
local holder = mk("Frame", {
    Size = UDim2.fromOffset(512, 282), Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
}, gui)
local holderScale = mk("UIScale", {Scale = 0.72}, holder) -- window size (0.72 = small; 1 = full size)

-- soft shadow + colour glow (like the banner)
local shadow = mk("Frame", {
    Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 12), BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 0,
}, holder)
corner(shadow, 22)
shadow.Visible = false
local glow = mk("Frame", {
    Size = UDim2.new(1, 30, 1, 30), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = WHITE, BackgroundTransparency = 0.85, BorderSizePixel = 0, ZIndex = 0,
}, holder)
corner(glow, 28)
glow.Visible = false
mk("UIGradient", {Rotation = 45, Color = ColorSequence.new({CSK(0, ACC), CSK(0.5, ACC2), CSK(1, ACC)})}, glow)

local main = mk("Frame", {
    Size = UDim2.fromOffset(512, 282), Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, BorderSizePixel = 0,
    Active = true, ClipsDescendants = true, ZIndex = 1,
}, holder)
corner(main, 18)
local bgGrad = mk("UIGradient", {
    Rotation = 25,
    Color = ColorSequence.new({
        CSK(0, BG:Lerp(ACC, 0.10)), CSK(0.5, BG:Lerp(ACC, 0.30)), CSK(1, BG:Lerp(ACC, 0.12)),
    }),
}, main)

-- animated accent border (outside the clipped window so it is never cut)
local borderFrame = mk("Frame", {
    Size = UDim2.fromOffset(512, 282), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1, ZIndex = 60,
}, holder)
corner(borderFrame, 18)
local border = mk("UIStroke", {Color = WHITE, Thickness = 1.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, borderFrame)
local borderGrad = mk("UIGradient", {
    Color = ColorSequence.new({CSK(0, ACC), CSK(0.5, ACC2), CSK(1, ACC)}),
    Transparency = NumberSequence.new({NSK(0, 0), NSK(0.4, 0.85), NSK(0.6, 0.85), NSK(1, 0)}),
}, border)

---------------------------------------------------------------- background effects
local fx = mk("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0}, main)

-- faint grid lines
for x = 0, 512, 32 do
    mk("Frame", {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.fromOffset(x, 0), BackgroundColor3 = ACC2,
        BackgroundTransparency = 0.95, BorderSizePixel = 0, ZIndex = 0}, fx)
end
for y = 0, 282, 32 do
    mk("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, y), BackgroundColor3 = ACC2,
        BackgroundTransparency = 0.95, BorderSizePixel = 0, ZIndex = 0}, fx)
end

-- slow moving light blob
local blob = mk("Frame", {
    Size = UDim2.fromOffset(300, 300), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = ACC,
    BackgroundTransparency = 0.86, BorderSizePixel = 0, ZIndex = 0,
}, fx)
corner(blob, 150)

-- shine that sweeps across the whole window
local shine = mk("Frame", {
    Size = UDim2.new(0, 70, 2, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 20,
    BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 40,
}, main)
mk("UIGradient", {Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.88), NSK(1, 1)})}, shine)

-- glowing line along the bottom edge
local bottomLine = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 2), Position = UDim2.fromScale(0, 1), AnchorPoint = Vector2.new(0, 1),
    BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 41,
}, main)
local lineGrad = mk("UIGradient", {
    Color = ColorSequence.new({CSK(0, ACC), CSK(0.5, WHITE), CSK(1, ACC)}),
    Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0), NSK(1, 1)}),
}, bottomLine)

-- flash overlay (green / red)
local flash = mk("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = GREEN, BackgroundTransparency = 1,
    BorderSizePixel = 0, ZIndex = 50}, main)
local function flashColor(c)
    flash.BackgroundColor3 = c
    flash.BackgroundTransparency = 0.82
    tw(flash, 0.5, {BackgroundTransparency = 1})
end

---------------------------------------------------------------- top bar
local top = mk("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = ACC, BackgroundTransparency = 0.92,
    BorderSizePixel = 0, Active = true, ZIndex = 2}, main)
local titleTxt = mk("TextLabel", {
    Size = UDim2.fromOffset(200, 34), Position = UDim2.fromOffset(38, 0), BackgroundTransparency = 1,
    Text = TITLE, TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, top)
local titleShine = mk("UIGradient", {
    Color = ColorSequence.new({CSK(0, WHITE), CSK(0.5, ACC2), CSK(1, WHITE)}),
}, titleTxt)
-- shield icon
profile(top, 4, 3, 28, 3)
-- live status
local dot = mk("Frame", {Size = UDim2.fromOffset(7, 7), Position = UDim2.new(1, -80, 0, 14), BackgroundColor3 = GREEN,
    BorderSizePixel = 0, ZIndex = 3}, top)
corner(dot, 4)
local chip = mk("TextLabel", {
    Size = UDim2.fromOffset(58, 18), Position = UDim2.new(1, -66, 0, 8), BackgroundColor3 = ACC,
    BackgroundTransparency = 0.78, Text = "SECURE", TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 10,
    ZIndex = 3,
}, top)
corner(chip, 9)
mk("UIStroke", {Color = ACC2, Thickness = 1, Transparency = 0.5}, chip)
mk("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 34), BackgroundColor3 = STROKE,
    BorderSizePixel = 0, ZIndex = 2}, main)

---------------------------------------------------------------- left info panel
local panel = mk("Frame", {
    Size = UDim2.fromOffset(196, 232), Position = UDim2.fromOffset(8, 42), BackgroundColor3 = PANEL,
    BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 2,
}, main)
corner(panel, 10) stroke(panel)

profile(panel, 8, 8, 44, 3)
local stepLbl = mk("TextLabel", {
    Size = UDim2.fromOffset(128, 14), Position = UDim2.fromOffset(58, 14), BackgroundTransparency = 1,
    Text = "", TextColor3 = SUB, Font = Enum.Font.GothamBold, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, panel)

-- endless loading bar (does not show how many steps there are)
local loadBg = mk("Frame", {
    Size = UDim2.fromOffset(128, 4), Position = UDim2.fromOffset(58, 34),
    BackgroundColor3 = TILE, BorderSizePixel = 0, ZIndex = 3, ClipsDescendants = true,
}, panel)
corner(loadBg, 2)
local loadSeg = mk("Frame", {
    Size = UDim2.fromOffset(50, 4), Position = UDim2.fromOffset(-50, 0),
    BackgroundColor3 = ACC2, BorderSizePixel = 0, ZIndex = 4,
}, loadBg)
corner(loadSeg, 2)
mk("UIGradient", {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
    }),
}, loadSeg)
task.spawn(function()
    while loadBg.Parent do
        loadSeg.Position = UDim2.fromOffset(-50, 0)
        TweenService:Create(loadSeg, TweenInfo.new(1.4, Enum.EasingStyle.Sine), {Position = UDim2.fromOffset(128, 0)}):Play()
        task.wait(1.6)
    end
end)
local function setDots() end

local titleLbl = mk("TextLabel", {
    Size = UDim2.fromOffset(176, 40), Position = UDim2.fromOffset(10, 60), BackgroundTransparency = 1,
    Text = "", TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 17, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 3,
}, panel)
local subLbl = mk("TextLabel", {
    Size = UDim2.fromOffset(176, 76), Position = UDim2.fromOffset(10, 102), BackgroundTransparency = 1,
    Text = "", TextColor3 = SUB, Font = Enum.Font.GothamMedium, TextSize = 12, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 3,
}, panel)
local msgBox = mk("Frame", {
    Size = UDim2.fromOffset(176, 40), Position = UDim2.fromOffset(10, 182), BackgroundColor3 = BG,
    BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3,
}, panel)
corner(msgBox, 8)
local msgStroke = stroke(msgBox)
msgStroke.Transparency = 1
local msg = mk("TextLabel", {
    Size = UDim2.new(1, -12, 1, 0), Position = UDim2.fromOffset(6, 0), BackgroundTransparency = 1,
    Text = "", TextColor3 = SUB, Font = Enum.Font.GothamBold, TextSize = 12, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4,
}, msgBox)

---------------------------------------------------------------- right game area
local content = mk("CanvasGroup", {
    Size = UDim2.fromOffset(280, 220), Position = UDim2.fromOffset(222, 48),
    BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
}, main)
local CONTENT_POS = content.Position

---------------------------------------------------------------- animation loops
do
    local t = 0
    RunService.Heartbeat:Connect(function(dt)
        if not main.Parent then return end
        t += dt
        borderGrad.Rotation = (t * 60) % 360
        for _, g in ipairs(ringGrads) do g.Rotation = (t * 180) % 360 end
        titleShine.Offset = Vector2.new(math.sin(t * 1.5) * 0.3, 0)
        bgGrad.Rotation = 25 + math.sin(t * 0.5) * 25
        glow.BackgroundTransparency = 0.85 + math.sin(t * 2) * 0.04
        lineGrad.Offset = Vector2.new(((t * 0.45) % 2) - 1, 0)
        shine.Position = UDim2.new(0, ((t % 4) / 4) * (512 + 200) - 100, 0.5, 0)
        blob.Position = UDim2.new(0, (0.5 + 0.5 * math.sin(t * 0.55)) * 512, 0.5, math.cos(t * 0.4) * 50)
        holder.Position = UDim2.new(0.5, 0, 0.5, math.sin(t * 1.8) * 1.5)
        dot.BackgroundTransparency = 0.5 + math.sin(t * 4) * 0.5
    end)
end

-- drop-in with a small bounce (like the banner)
holderScale.Scale = 0.5
tw(holderScale, 0.7, {Scale = 0.72}, Enum.EasingStyle.Back)
main.BackgroundTransparency = 1
tw(main, 0.4, {BackgroundTransparency = 0})

task.spawn(function() -- floating particles
    while main.Parent do
        local s = math.random(2, 3)
        local p = mk("Frame", {
            Size = UDim2.fromOffset(s, s), Position = UDim2.fromOffset(math.random(0, 512), 285),
            BackgroundColor3 = (math.random() < 0.5) and WHITE or ACC2, BackgroundTransparency = math.random(30, 60) / 100,
            BorderSizePixel = 0, ZIndex = 1,
        }, fx)
        corner(p, 2)
        local life = math.random(40, 75) / 10
        tw(p, life, {
            Position = UDim2.fromOffset(p.Position.X.Offset + math.random(-30, 30), math.random(-10, 120)),
            BackgroundTransparency = 1,
        }, Enum.EasingStyle.Linear)
        task.delay(life, function() p:Destroy() end)
        task.wait(0.18)
    end
end)

-- window is locked in the center (no dragging)

---------------------------------------------------------------- stage helpers
local token = 0
local function enter()
    content.GroupTransparency = 1
    content.Position = CONTENT_POS + UDim2.fromOffset(16, 0)
    tw(content, 0.3, {GroupTransparency = 0, Position = CONTENT_POS})
end
local function clearContent()
    for _, c in ipairs(content:GetChildren()) do c:Destroy() end
    enter()
end
local function newStage()
    token += 1
    clearContent()
    return token
end
local function wait_(t, my) task.wait(t) return my == token end

local function header(step, title, sub)
    stepLbl.Text = "VERIFYING..."
    setDots(step)
    titleLbl.Text = title
    titleLbl.TextTransparency = 1
    tw(titleLbl, 0.35, {TextTransparency = 0})
    subLbl.Text = sub or ""
    msg.Text = ""
    msgBox.BackgroundTransparency = 1
    msgStroke.Transparency = 1
end
local function setSub(t)
    subLbl.Text = t
    subLbl.TextTransparency = 1
    tw(subLbl, 0.3, {TextTransparency = 0})
end
local function say(t, c)
    msg.Text = t
    msg.TextColor3 = c or SUB
    if t == "" then
        msgBox.BackgroundTransparency = 1
        msgStroke.Transparency = 1
        return
    end
    msgStroke.Color = c or STROKE
    msgBox.BackgroundTransparency = 0.3
    msgStroke.Transparency = 0.3
    msg.TextTransparency = 1
    tw(msg, 0.25, {TextTransparency = 0})
    if c == GREEN or c == RED then flashColor(c) end
end

local function shake()
    local last = 0
    for _, dx in ipairs({-8, 8, -6, 6, -3, 0}) do
        main.Position = main.Position + UDim2.fromOffset(dx - last, 0)
        last = dx
        task.wait(0.035)
    end
end

local function tile(x, y, w, h, text, isButton)
    local o = mk(isButton and "TextButton" or "TextLabel", {
        Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y), BackgroundColor3 = TILE,
        Text = text or "", TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = math.floor(h * 0.5),
        BorderSizePixel = 0,
    }, content)
    corner(o, 8)
    mk("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(205, 205, 205)),
    }, o)
    local st = stroke(o)
    -- pop-in
    local sc = mk("UIScale", {Scale = 0.6}, o)
    tw(sc, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
    if isButton then
        o.AutoButtonColor = false
        o.MouseEnter:Connect(function()
            tw(sc, 0.12, {Scale = 1.06})
            if st.Color == STROKE then st.Color = HOVER end
        end)
        o.MouseLeave:Connect(function()
            tw(sc, 0.12, {Scale = 1})
            if st.Color == HOVER then st.Color = STROKE end
        end)
        o.MouseButton1Down:Connect(function() tw(sc, 0.08, {Scale = 0.92}) end)
        o.MouseButton1Up:Connect(function() tw(sc, 0.12, {Scale = 1}, Enum.EasingStyle.Back) end)
    end
    return o, st
end

local function gridXY(i, cols, size, gap, topY)
    local col = (i - 1) % cols
    local row = math.floor((i - 1) / cols)
    local w = cols * size + (cols - 1) * gap
    local x0 = math.floor((280 - w) / 2)
    return x0 + col * (size + gap), (topY or 0) + row * (size + gap)
end

local function timeBar(y, seconds)
    local bg = mk("Frame", {Size = UDim2.fromOffset(280, 5), Position = UDim2.fromOffset(0, y), BackgroundColor3 = TILE, BorderSizePixel = 0}, content)
    corner(bg, 3)
    local f = mk("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0}, bg)
    corner(f, 3)
    mk("UIGradient", {Color = ColorSequence.new({CSK(0, ACC), CSK(0.5, ACC2), CSK(1, ACC)})}, f)
    tw(f, seconds, {Size = UDim2.new(0, 0, 1, 0)}, Enum.EasingStyle.Linear)
end

local function bigBtn(text, y)
    -- blue gradient background (own frame, so the gradient does not tint the text)
    local box = mk("Frame", {
        Size = UDim2.fromOffset(280, 32), Position = UDim2.fromOffset(0, y), BackgroundColor3 = WHITE,
        BorderSizePixel = 0, ClipsDescendants = true,
    }, content)
    corner(box, 16)
    local g = mk("UIGradient", {Color = ColorSequence.new({CSK(0, ACC), CSK(0.5, ACC2), CSK(1, ACC)})}, box)
    local sh = mk("Frame", {
        Size = UDim2.new(0, 22, 2, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 20,
        BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 2,
    }, box)
    mk("UIGradient", {Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.55), NSK(1, 1)})}, sh)
    -- clickable text on top
    local b = mk("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text, TextColor3 = WHITE,
        Font = Enum.Font.GothamBlack, TextSize = 14, AutoButtonColor = false, ZIndex = 3,
    }, box)
    mk("UIStroke", {Color = Color3.fromRGB(10, 40, 90), Thickness = 1, Transparency = 0.6,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual}, b)
    task.spawn(function()
        local t0 = os.clock()
        while box.Parent do
            local t = os.clock() - t0
            g.Offset = Vector2.new(math.sin(t * 1.8) * 0.3, 0)
            sh.Position = UDim2.new(0, ((t % 2.6) / 2.6) * 320 - 20, 0.5, 0)
            task.wait()
        end
    end)
    local sc = mk("UIScale", {Scale = 1}, box)
    b.MouseButton1Down:Connect(function() tw(sc, 0.08, {Scale = 0.96}) end)
    b.MouseButton1Up:Connect(function() tw(sc, 0.12, {Scale = 1}, Enum.EasingStyle.Back) end)
    return b
end

local function infoLabel(y, text)
    return mk("TextLabel", {
        Size = UDim2.fromOffset(280, 16), Position = UDim2.fromOffset(0, y), BackgroundTransparency = 1,
        Text = text or "", TextColor3 = SUB, Font = Enum.Font.GothamBold, TextSize = 12,
    }, content)
end

local steps = {}
local function go(n) steps[n]() end

local function pass(n, my)
    say("✓ Step complete!", GREEN)
    task.wait(0.9)
    if my == token then go(n + 1) end
end
local function fail(n, my, text)
    say(text, RED)
    shake()
    task.wait(1.8)
    if my == token then steps[n]() end
end

---------------------------------------------------------------- STEP 1: not a robot
steps[1] = function()
    local my = newStage()
    header(1, "Human Check", "Tick the box to continue.")
    local box = mk("Frame", {Size = UDim2.fromOffset(240, 64), Position = UDim2.fromOffset(20, 60), BackgroundColor3 = PANEL}, content)
    corner(box, 10) stroke(box)
    local cb = mk("TextButton", {
        Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(16, 19), BackgroundColor3 = TILE,
        Text = "", TextColor3 = GREEN, Font = Enum.Font.GothamBold, TextSize = 18, AutoButtonColor = false,
    }, box)
    corner(cb, 6) stroke(cb, HOVER)
    mk("TextLabel", {
        Size = UDim2.fromOffset(160, 26), Position = UDim2.fromOffset(54, 19), BackgroundTransparency = 1,
        Text = "I'm not a robot", TextColor3 = TEXT, Font = Enum.Font.Gotham, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, box)
    local used = false
    cb.MouseButton1Click:Connect(function()
        if used then return end
        used = true
        cb.TextColor3 = SUB
        cb.TextSize = 12
        local dots = {".", "..", "..."}
        for i = 1, 7 do
            cb.Text = dots[(i - 1) % 3 + 1]
            if not wait_(0.22, my) then return end
        end
        cb.TextSize = 18
        cb.TextColor3 = GREEN
        cb.Text = "✓"
        say("✓ Verified human", GREEN)
        if wait_(0.8, my) then go(2) end
    end)
end

---------------------------------------------------------------- STEP 2: memory flash
steps[2] = function()
    local my = newStage()
    header(2, "Memory Flash", "Memorize the 3 items. They will disappear!")
    local answer = pickN(POOL, 3)
    for i, e in ipairs(answer) do
        local x = gridXY(i, 3, 64, 14, 0)
        local t, st = tile(x, 40, 64, 64, e)
        st.Color = SEL
    end
    timeBar(124, 3)
    if not wait_(3, my) then return end

    clearContent()
    setSub("Select the 3 items you saw.")
    local choices = shuffle(concat(answer, pickN(without(POOL, answer), 6)))
    local picked, count, done, btns = {}, 0, false, {}
    local verify = bigBtn("Verify (0/3)", 188)
    for i, e in ipairs(choices) do
        local x, y = gridXY(i, 3, 56, 8, 0)
        local b, st = tile(x, y, 56, 56, e, true)
        btns[e] = st
        b.MouseButton1Click:Connect(function()
            if done then return end
            if picked[e] then
                picked[e] = nil count -= 1 st.Color = STROKE st.Thickness = 1
            elseif count < 3 then
                picked[e] = true count += 1 st.Color = SEL st.Thickness = 2
            end
            verify.Text = ("Verify (%d/3)"):format(count)
        end)
    end
    verify.MouseButton1Click:Connect(function()
        if done or count < 3 then return end
        done = true
        local win = true
        for e in pairs(picked) do if not table.find(answer, e) then win = false end end
        for e, st in pairs(btns) do
            if table.find(answer, e) then st.Color = GREEN st.Thickness = 2
            elseif picked[e] then st.Color = RED st.Thickness = 2 end
        end
        if win then pass(2, my) else fail(2, my, "✗ Wrong items! New items coming...") end
    end)
end

---------------------------------------------------------------- STEP 3: order memory
steps[3] = function()
    local my = newStage()
    header(3, "Order Memory", "Watch the order. Remember it!")
    local answer = pickN(POOL, 4)
    local big, bst = tile(100, 30, 80, 80, "")
    bst.Color = SEL
    local cnt = infoLabel(122, "")
    for i, e in ipairs(answer) do
        big.Text = e
        cnt.Text = i .. " / 4"
        if not wait_(0.9, my) then return end
        big.Text = ""
        if not wait_(0.25, my) then return end
    end

    clearContent()
    setSub("Click the items in the SAME order.")
    local choices = shuffle(concat(answer, pickN(without(POOL, answer), 5)))
    local idx, done, used = 1, false, {}
    for i, e in ipairs(choices) do
        local x, y = gridXY(i, 3, 60, 10, 10)
        local b, st = tile(x, y, 60, 60, e, true)
        b.MouseButton1Click:Connect(function()
            if done or used[e] then return end
            if e == answer[idx] then
                used[e] = true
                st.Color = GREEN st.Thickness = 2
                mk("TextLabel", {
                    Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 2), BackgroundTransparency = 1,
                    Text = tostring(idx), TextColor3 = GREEN, Font = Enum.Font.GothamBlack, TextSize = 11,
                }, b)
                idx += 1
                if idx > 4 then done = true pass(3, my) end
            else
                done = true
                st.Color = RED st.Thickness = 2
                fail(3, my, "✗ Wrong order! Restarting with new items...")
            end
        end)
    end
end

---------------------------------------------------------------- STEP 4: Simon Says
steps[4] = function()
    local my = newStage()
    header(4, "Simon Says", "Watch the pattern, then repeat it.")
    local cols = {
        {Color3.fromRGB(90, 20, 30),  Color3.fromRGB(255, 70, 90)},
        {Color3.fromRGB(20, 80, 45),  Color3.fromRGB(60, 230, 130)},
        {Color3.fromRGB(20, 45, 100), Color3.fromRGB(80, 150, 255)},
        {Color3.fromRGB(95, 80, 15),  Color3.fromRGB(255, 215, 60)},
    }
    local tiles = {}
    for i = 1, 4 do
        local x, y = gridXY(i, 2, 92, 10, 8)
        local b = mk("TextButton", {
            Size = UDim2.fromOffset(92, 92), Position = UDim2.fromOffset(x, y), BackgroundColor3 = cols[i][1],
            Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        }, content)
        corner(b, 12)
        tiles[i] = b
    end
    local lengths = {3, 5, 7}
    local round, seq, pos, accepting = 1, {}, 1, false

    local function flash(i, t)
        tiles[i].BackgroundColor3 = cols[i][2]
        task.wait(t)
        tiles[i].BackgroundColor3 = cols[i][1]
    end

    local function playRound()
        accepting = false
        setSub(("Round %d / 3 – watch the pattern (%d)"):format(round, lengths[round]))
        seq = {}
        for k = 1, lengths[round] do seq[k] = math.random(1, 4) end
        if not wait_(0.8, my) then return end
        for _, i in ipairs(seq) do
            if my ~= token then return end
            flash(i, 0.4)
            if not wait_(0.2, my) then return end
        end
        pos, accepting = 1, true
        setSub(("Round %d / 3 – your turn!"):format(round))
    end

    for i = 1, 4 do
        tiles[i].MouseButton1Click:Connect(function()
            if not accepting then return end
            task.spawn(flash, i, 0.15)
            if i == seq[pos] then
                pos += 1
                if pos > #seq then
                    accepting = false
                    if round == 3 then pass(4, my) return end
                    round += 1
                    say("✓ Good! Next round...", GREEN)
                    task.wait(0.8)
                    if my == token then say("") playRound() end
                end
            else
                accepting = false
                round = 1
                say("✗ Wrong! Back to round 1...", RED)
                shake()
                task.wait(1.5)
                if my == token then say("") playRound() end
            end
        end)
    end
    task.spawn(playRound)
end

---------------------------------------------------------------- STEP 5: find the pairs
steps[5] = function()
    local my = newStage()
    header(5, "Find the Pairs", "Match all 6 pairs. 45 seconds · 18 moves max.")
    local items = pickN(POOL, 6)
    local deck = shuffle(concat(items, items))
    local first, lock, matched, moves, over, timeLeft = nil, false, 0, 0, false, 45
    local info = infoLabel(186, "")
    local function update() info.Text = ("Time: %ds    Moves: %d / 18"):format(timeLeft, moves) end
    update()
    local function endFail(t)
        if over then return end
        over = true
        fail(5, my, t)
    end
    for i, e in ipairs(deck) do
        local x, y = gridXY(i, 4, 52, 8, 0)
        local b, st = tile(x, y, 52, 52, "", true)
        local c = {b = b, st = st, e = e, open = false, done = false}
        b.MouseButton1Click:Connect(function()
            if over or lock or c.open or c.done then return end
            c.open = true
            b.Text = e
            b.BackgroundColor3 = PANEL
            if not first then first = c return end
            moves += 1
            update()
            local a = first
            first = nil
            if a.e == c.e then
                a.done, c.done = true, true
                a.st.Color, c.st.Color = GREEN, GREEN
                matched += 1
                if matched == 6 then over = true pass(5, my) return end
            else
                lock = true
                task.wait(0.6)
                if my ~= token then return end
                a.open, c.open = false, false
                a.b.Text, c.b.Text = "", ""
                a.b.BackgroundColor3, c.b.BackgroundColor3 = TILE, TILE
                lock = false
            end
            if moves >= 18 and matched < 6 then endFail("✗ Out of moves! Reshuffling...") end
        end)
    end
    task.spawn(function()
        while timeLeft > 0 do
            task.wait(1)
            if my ~= token or over then return end
            timeLeft -= 1
            update()
        end
        if not over and matched < 6 then endFail("✗ Time's up! Restarting...") end
    end)
end

---------------------------------------------------------------- STEP 6: shell game
steps[6] = function()
    local my = newStage()
    header(6, "Shell Game", "Watch the ball. Then find it.")
    local shellLbl = infoLabel(0, "")
    local holderBox = mk("Frame", {Size = UDim2.fromOffset(280, 110), Position = UDim2.fromOffset(0, 24), BackgroundTransparency = 1}, content)
    local cups, ballIdx = {}, 1
    for i = 1, 3 do
        local x = 20 + (i - 1) * 84
        local cup = mk("TextButton", {
            Size = UDim2.fromOffset(72, 72), Position = UDim2.fromOffset(x, 20), BackgroundColor3 = TILE,
            Text = "🥤", TextColor3 = TEXT, Font = Enum.Font.GothamBlack, TextSize = 34, AutoButtonColor = false,
            BorderSizePixel = 0,
        }, holderBox)
        corner(cup, 10) stroke(cup)
        cups[i] = cup
    end
    local ball = mk("Frame", {
        Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(46, 84), BackgroundColor3 = GREEN,
        BorderSizePixel = 0, ZIndex = 5,
    }, holderBox)
    corner(ball, 10)
    local function placeBall(i)
        ballIdx = i
        local x = 20 + (i - 1) * 84 + 26
        tw(ball, 0.3, {Position = UDim2.fromOffset(x, 84)})
    end
    placeBall(1)
    shellLbl.Text = "Watch the ball..."
    task.wait(0.8)
    for r = 1, 4 do
        if my ~= token then return end
        local a = math.random(1, 3)
        local b = math.random(1, 3)
        while b == a do b = math.random(1, 3) end
        local posA, posB = cups[a].Position, cups[b].Position
        local ballNow = ballIdx
        tw(cups[a], 0.35, {Position = posB})
        tw(cups[b], 0.35, {Position = posA})
        task.wait(0.4)
        if ballNow == a then ballIdx = b elseif ballNow == b then ballIdx = a end
    end
    ball.Visible = false
    shellLbl.Text = "Click the cup with the ball!"
    local done = false
    for i = 1, 3 do
        cups[i].MouseButton1Click:Connect(function()
            if done then return end
            done = true
            if i == ballIdx then
                cups[i].BackgroundColor3 = GREEN
                pass(6, my)
            else
                cups[i].BackgroundColor3 = RED
                fail(6, my, "✗ Wrong cup! Restarting...")
            end
        end)
    end
end

---------------------------------------------------------------- STEP 7: spot the change
steps[7] = function()
    local my = newStage()
    header(7, "Spot the Change", "One item changed. Find it!")
    local items = pickN(POOL, 6)
    local changedIdx = math.random(1, 6)
    local changedTo = pickN(without(POOL, items), 1)[1]
    local orig = copy(items)
    local cur = copy(items)
    cur[changedIdx] = changedTo
    local function show(list, interactive)
        local btns = {}
        for i, e in ipairs(list) do
            local x, y = gridXY(i, 3, 60, 10, 10)
            local b, st = tile(x, y, 60, 60, e, interactive)
            btns[i] = {b = b, st = st}
        end
        return btns
    end
    local btns1 = show(orig, false)
    timeBar(122, 2)
    if not wait_(2.5, my) then return end
    clearContent()
    setSub("Click the item that changed!")
    local btns2 = show(cur, true)
    local done = false
    for i, o in ipairs(btns2) do
        o.b.MouseButton1Click:Connect(function()
            if done then return end
            done = true
            if i == changedIdx then
                o.st.Color = GREEN o.st.Thickness = 2
                pass(7, my)
            else
                o.st.Color = RED o.st.Thickness = 2
                btns2[changedIdx].st.Color = GREEN btns2[changedIdx].st.Thickness = 2
                fail(7, my, "✗ Wrong item! Restarting...")
            end
        end)
    end
end

---------------------------------------------------------------- STEP 8: sliding puzzle
steps[8] = function()
    local my = newStage()
    header(8, "Sliding Puzzle", "Arrange the numbers 1–8 in order.")
    local size = 3
    local board = {1, 2, 3, 4, 5, 6, 7, 8, 0}
    for i = #board, 2, -1 do
        local j = math.random(1, i)
        board[i], board[j] = board[j], board[i]
    end
    local tilesMap = {}
    local function render()
        for _, v in pairs(tilesMap) do v:Destroy() end
        tilesMap = {}
        for idx, val in ipairs(board) do
            local col = (idx - 1) % size
            local row = math.floor((idx - 1) / size)
            if val ~= 0 then
                local x = col * 60 + 40
                local y = row * 60 + 10
                local b, st = tile(x, y, 54, 54, tostring(val), true)
                tilesMap[idx] = b
                b.MouseButton1Click:Connect(function()
                    local emptyIdx
                    for k, v in ipairs(board) do if v == 0 then emptyIdx = k break end end
                    local adj = (math.abs(idx - emptyIdx) == 1 and math.floor((idx - 1) / size) == math.floor((emptyIdx - 1) / size))
                        or (math.abs(idx - emptyIdx) == size)
                    if adj then
                        board[idx], board[emptyIdx] = board[emptyIdx], board[idx]
                        render()
                        local solved = true
                        for k = 1, 8 do if board[k] ~= k then solved = false break end end
                        if solved then pass(8, my) end
                    end
                end)
            end
        end
    end
    render()
    in--[[
    BANNER + VERIFICATION
    - Part 1: Discord banner at the top of the screen (stays on screen, tap to copy invite)
    - Part 2: 8-step verification window in the center (endless)
]]

---------------------------------------------------------------- PART 1: BANNER
task.spawn(function()
	--[[
		ASTRA SCRIPTS  •  DISCORD BANNER   (mobile + PC)

		Shows an Astra Scripts Discord banner near the top of the screen (with a gap
		above it). Does not run any other script — this is the banner on its own.
		Tap / click the banner to copy your invite link.
	]]

	local Config = {
		Link         = "https://discord.gg/WRWJpA6ja",
		BannerName   = "Astra Scripts",
		BannerTag    = "OFFICIAL",                           -- small tag after the name
		BannerSub    = "JOIN OUR DISCORD TO REPORT ANY SCRIPT BUGS OR ISSUES!",
		BannerLogo   = "rbxassetid://79473796108073",        -- Astra Scripts profile picture
		BannerAccent = Color3.fromRGB(45, 140, 255),
		BannerColor  = Color3.fromRGB(11, 14, 24),           -- dark background colour

		-- banner size in pixels (a different size for PC and for phones/tablets)
		PC     = { Width = 520, Height = 82 },
		Mobile = { Width = 360, Height = 66 },

		BannerStays = true,      -- true = the banner stays on screen for good
		BannerAfterSeconds = 6,  -- only if BannerStays = false: seconds it stays on screen before closing
	}

	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")

	local roots = {}
	if gethui then pcall(function() table.insert(roots, gethui()) end) end
	pcall(function() table.insert(roots, game:GetService("CoreGui")) end)
	pcall(function() table.insert(roots, Players.LocalPlayer:WaitForChild("PlayerGui")) end)

	local gui = Instance.new("ScreenGui")
	gui.Name = "AstraBanner"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 2147483647
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = roots[1] or Players.LocalPlayer:WaitForChild("PlayerGui")

	local touchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

	----------------------------------------------------------------------
	-- banner
	----------------------------------------------------------------------
	local B = { hv = 0, cp = 0, hover = false }
	local white = Color3.new(1, 1, 1)
	local acc = Config.BannerAccent
	local acc2 = acc:Lerp(white, 0.45)
	local greenDot = Color3.fromRGB(70, 230, 140)
	local NSK = NumberSequenceKeypoint.new
	local CSK = ColorSequenceKeypoint.new

	local function corner(p, r)
		local c = Instance.new("UICorner"); c.CornerRadius = r or UDim.new(1, 0); c.Parent = p; return c
	end
	local function accentGrad(p, rot)
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({ CSK(0, acc), CSK(0.5, acc2), CSK(1, acc) })
		g.Rotation = rot or 0
		g.Parent = p
		return g
	end
	local function frame(parent, z)
		local f = Instance.new("Frame")
		f.BackgroundColor3 = white; f.BorderSizePixel = 0; f.ZIndex = z or 1; f.Parent = parent
		return f
	end
	local function label(parent, text, font, color, z)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1; l.Text = text; l.Font = font; l.TextColor3 = color
		l.TextXAlignment = Enum.TextXAlignment.Left; l.TextTruncate = Enum.TextTruncate.AtEnd
		l.ZIndex = z or 1; l.Parent = parent
		return l
	end

	-- root = click + hover area
	local root = Instance.new("TextButton")
	root.AnchorPoint = Vector2.new(0.5, 0)
	root.AutoButtonColor = false
	root.BackgroundTransparency = 1
	root.Text = ""
	root.ZIndex = 1001
	root.Visible = false
	root.Parent = gui
	local punch = Instance.new("UIScale"); punch.Parent = root

	-- soft drop shadow
	local shadow = frame(root, 0)
	shadow.BackgroundColor3 = Color3.new(0, 0, 0)
	shadow.Position = UDim2.new(0, 8, 0, 10)
	shadow.Size = UDim2.new(1, -16, 1, 0)
	shadow.BackgroundTransparency = 1
	corner(shadow, UDim.new(0, 22))
	shadow.Visible = false

	-- colour glow behind
	local glow = frame(root, 1)
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.fromScale(0.5, 0.5)
	glow.Size = UDim2.new(1, 26, 1, 26)
	glow.BackgroundTransparency = 0.85
	corner(glow, UDim.new(0, 26))
	accentGrad(glow, 45)
	glow.Visible = false

	-- body (clips the shine, the light blob and the particles to the rounded corners)
	local body = Instance.new("CanvasGroup")
	body.Size = UDim2.fromScale(1, 1)
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.ZIndex = 2
	body.GroupTransparency = 1
	body.Parent = root
	corner(body, UDim.new(0, 18))

	local bg = frame(body, 1)
	bg.Size = UDim2.fromScale(1, 1)
	local bgGrad = Instance.new("UIGradient")
	bgGrad.Color = ColorSequence.new({
		CSK(0, Config.BannerColor:Lerp(acc, 0.10)),
		CSK(0.5, Config.BannerColor:Lerp(acc, 0.34)),
		CSK(1, Config.BannerColor:Lerp(acc, 0.12)),
	})
	bgGrad.Rotation = 25
	bgGrad.Parent = bg

	-- slow moving light blob
	local blob = frame(body, 2)
	blob.AnchorPoint = Vector2.new(0.5, 0.5)
	blob.BackgroundColor3 = acc
	blob.BackgroundTransparency = 0.82
	corner(blob)

	-- shine that sweeps across
	local shine = frame(body, 5)
	shine.AnchorPoint = Vector2.new(0.5, 0.5)
	shine.Size = UDim2.new(0, 44, 2, 0)
	shine.Rotation = 20
	local shineGrad = Instance.new("UIGradient")
	shineGrad.Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.5, 0.82), NSK(1, 1) })
	shineGrad.Parent = shine

	-- twinkling particles
	local dots = {}
	for i = 1, 9 do
		local d = frame(body, 3)
		local sz = 2 + (i % 3)
		d.Size = UDim2.fromOffset(sz, sz)
		d.AnchorPoint = Vector2.new(0.5, 0.5)
		d.BackgroundColor3 = (i % 2 == 0) and white or acc2
		corner(d)
		dots[i] = { obj = d, x = (i * 0.137) % 1, y = (i * 0.291) % 1, sp = 0.03 + (i % 4) * 0.012, ph = i * 1.7 }
	end

	-- glowing line along the bottom edge
	local line = frame(body, 6)
	line.AnchorPoint = Vector2.new(0, 1)
	line.Position = UDim2.fromScale(0, 1)
	line.Size = UDim2.new(1, 0, 0, 2)
	local lineGrad = Instance.new("UIGradient")
	lineGrad.Color = ColorSequence.new({ CSK(0, acc), CSK(0.5, white), CSK(1, acc) })
	lineGrad.Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.5, 0), NSK(1, 1) })
	lineGrad.Parent = line

	-- animated border (own frame, never clipped)
	local border = Instance.new("Frame")
	border.Size = UDim2.fromScale(1, 1)
	border.BackgroundTransparency = 1
	border.ZIndex = 10
	border.Parent = root
	corner(border, UDim.new(0, 18))
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.8; stroke.Color = white
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = border
	local borderGrad = accentGrad(stroke, 0)
	borderGrad.Transparency = NumberSequence.new({ NSK(0, 0), NSK(0.4, 0.85), NSK(0.6, 0.85), NSK(1, 0) })

	-- profile picture with a spinning ring and an "online" dot
	local avWrap = Instance.new("Frame")
	avWrap.BackgroundTransparency = 1
	avWrap.AnchorPoint = Vector2.new(0, 0.5)
	avWrap.ZIndex = 20
	avWrap.Parent = root
	local ring = Instance.new("Frame")
	ring.Size = UDim2.fromScale(1, 1); ring.BackgroundTransparency = 1; ring.ZIndex = 20; ring.Parent = avWrap
	corner(ring)
	local ringStroke = Instance.new("UIStroke")
	ringStroke.Thickness = 2.2; ringStroke.Color = white
	ringStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ringStroke.Parent = ring
	local ringGrad = accentGrad(ringStroke, 0)
	ringGrad.Transparency = NumberSequence.new({ NSK(0, 0), NSK(0.55, 1), NSK(1, 0) })

	local circle = Instance.new("CanvasGroup")
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.fromScale(0.5, 0.5)
	circle.Size = UDim2.fromScale(0.8, 0.8)
	circle.BackgroundColor3 = Config.BannerColor
	circle.BorderSizePixel = 0
	circle.ZIndex = 21
	circle.Parent = avWrap
	corner(circle)
	local logo = Instance.new("ImageLabel")
	logo.Size = UDim2.fromScale(1, 1); logo.BackgroundTransparency = 1
	logo.Image = Config.BannerLogo; logo.ScaleType = Enum.ScaleType.Crop
	logo.ZIndex = 22; logo.Parent = circle

	local dotPulse = frame(avWrap, 23)
	dotPulse.AnchorPoint = Vector2.new(0.5, 0.5)
	dotPulse.BackgroundColor3 = greenDot
	corner(dotPulse)
	local dotBack = frame(avWrap, 24)
	dotBack.AnchorPoint = Vector2.new(0.5, 0.5)
	dotBack.BackgroundColor3 = Config.BannerColor
	corner(dotBack)
	local dot = frame(avWrap, 25)
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.BackgroundColor3 = greenDot
	corner(dot)

	-- texts
	local title = label(root, Config.BannerName, Enum.Font.GothamBlack, white, 20)
	local titleGrad = Instance.new("UIGradient")
	titleGrad.Color = ColorSequence.new({ CSK(0, white), CSK(0.5, acc2), CSK(1, white) })
	titleGrad.Parent = title

	local chip = frame(root, 20)
	chip.BackgroundColor3 = acc
	chip.BackgroundTransparency = 1
	corner(chip)
	local chipStroke = Instance.new("UIStroke")
	chipStroke.Thickness = 1; chipStroke.Color = acc2; chipStroke.Transparency = 1; chipStroke.Parent = chip
	local chipText = Instance.new("TextLabel")
	chipText.Size = UDim2.fromScale(1, 1); chipText.BackgroundTransparency = 1
	chipText.Font = Enum.Font.GothamBold; chipText.Text = Config.BannerTag
	chipText.TextColor3 = white; chipText.TextTransparency = 1; chipText.ZIndex = 21; chipText.Parent = chip

	local sub = label(root, Config.BannerSub, Enum.Font.GothamMedium, Color3.fromRGB(196, 204, 222), 20)
	sub.TextWrapped = true
	sub.TextTruncate = Enum.TextTruncate.None
	sub.TextYAlignment = Enum.TextYAlignment.Top
	local linkText = Config.Link:gsub("^https?://", "")
	local link = label(root, linkText, Enum.Font.GothamBold, acc2, 20)

	-- join button (clips its own little shine)
	local join = frame(root, 20)
	join.ClipsDescendants = true
	corner(join)
	local joinGrad = accentGrad(join, 0)
	local joinShine = frame(join, 21)
	joinShine.AnchorPoint = Vector2.new(0.5, 0.5)
	joinShine.Size = UDim2.new(0, 16, 2, 0)
	joinShine.Rotation = 20
	local joinShineGrad = Instance.new("UIGradient")
	joinShineGrad.Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.5, 0.55), NSK(1, 1) })
	joinShineGrad.Parent = joinShine
	local joinText = Instance.new("TextLabel")
	joinText.Size = UDim2.fromScale(1, 1); joinText.BackgroundTransparency = 1
	joinText.Font = Enum.Font.GothamBlack; joinText.Text = "JOIN"; joinText.TextColor3 = white
	joinText.ZIndex = 22; joinText.Parent = join

	-- hover (PC)
	root.MouseEnter:Connect(function() B.hover = true end)
	root.MouseLeave:Connect(function() B.hover = false end)

	-- click: copy the invite, press effect, little sparks flying out of the button
	local tick = 0
	root.Activated:Connect(function()
		local fn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
		if fn then pcall(fn, Config.Link) end
		tick = tick + 1
		local mine = tick
		joinText.Text = "COPIED!"
		link.Text = "Link copied to clipboard"
		B.cp = 1
		local c = B.joinCenter or Vector2.new(0, 0)
		for i = 1, 12 do
			local sz = 3 + (i % 3)
			local s = frame(root, 40)
			s.AnchorPoint = Vector2.new(0.5, 0.5)
			s.BackgroundColor3 = (i % 2 == 0) and white or acc2
			s.Size = UDim2.fromOffset(sz, sz)
			s.Position = UDim2.fromOffset(c.X, c.Y)
			corner(s)
			local ang = (i / 12) * math.pi * 2 + (i % 2) * 0.3
			local dist = 26 + (i % 4) * 8
			TweenService:Create(s, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.fromOffset(c.X + math.cos(ang) * dist, c.Y + math.sin(ang) * dist),
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(0, 0),
			}):Play()
			task.delay(0.7, function() s:Destroy() end)
		end
		task.delay(1.8, function()
			if tick == mine then
				joinText.Text = "JOIN"
				link.Text = linkText
			end
		end)
	end)

	-- if the profile picture does not load, try the thumbnail version
	task.spawn(function()
		local waited = 0
		while waited < 3 and not logo.IsLoaded do task.wait(0.25); waited = waited + 0.25 end
		if logo.IsLoaded then return end
		local id = tostring(Config.BannerLogo):match("%d+")
		if id then logo.Image = "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420" end
	end)

	B.shownAt = nil
	function B.update(t, bw, bh)
		local dt = math.clamp(t - (B.last or t), 0, 0.1)
		B.last = t
		local tt = t - B.shownAt
		local p = math.clamp(tt / 0.8, 0, 1)
		local e = 1 + 2.70158 * (p - 1) ^ 3 + 1.70158 * (p - 1) ^ 2 -- drop-in with a small bounce
		local top = math.max(18, gui.AbsoluteSize.Y * 0.05)           -- space above, so it never touches the edge

		-- hover and press easing
		B.hv = B.hv + ((B.hover and 1 or 0) - B.hv) * math.min(dt * 10, 1)
		B.cp = math.max(0, B.cp - dt * 4)

		root.Size = UDim2.fromOffset(bw, bh)
		root.Position = UDim2.new(0.5, 0, 0, top - (1 - e) * (bh + top + 40) - B.hv * 3 + math.sin(t * 1.8) * 1.5 * p)
		punch.Scale = (0.9 + 0.1 * e) * (1 + 0.02 * B.hv) * (1 - 0.05 * B.cp)
		body.GroupTransparency = 1 - math.min(p * 3, 1)
		shadow.BackgroundTransparency = 0.55 + 0.45 * (1 - math.min(p * 2, 1))

		-- moving colours and light
		glow.BackgroundTransparency = 0.85 - 0.07 * B.hv + math.sin(t * 2) * 0.04
		bgGrad.Rotation = 25 + math.sin(t * 0.5) * 25
		borderGrad.Rotation = (t * 60) % 360
		stroke.Thickness = 1.8 + B.hv * 0.8
		ringGrad.Rotation = (t * 180) % 360
		titleGrad.Offset = Vector2.new(math.sin(t * 1.5) * 0.3, 0)
		joinGrad.Offset = Vector2.new(math.sin(t * 1.8) * 0.3, 0)
		lineGrad.Offset = Vector2.new(((t * 0.45) % 2) - 1, 0)
		shine.Position = UDim2.new(0, ((t % 3.4) / 3.4) * (bw + 140) - 70, 0.5, 0)
		blob.Size = UDim2.fromOffset(bh * 2.2, bh * 2.2)
		blob.Position = UDim2.new(0, (0.5 + 0.5 * math.sin(t * 0.55)) * bw, 0.5, math.cos(t * 0.4) * bh * 0.2)
		for _, d in ipairs(dots) do
			d.y = d.y - d.sp * dt
			if d.y < -0.05 then d.y = 1.05 end
			d.obj.Position = UDim2.fromScale(d.x, d.y)
			d.obj.BackgroundTransparency = 0.45 + 0.4 * math.sin(t * 2 + d.ph)
		end

		-- layout (everything scales with the banner height)
		local pad = bh * 0.14
		local av = bh * 0.62
		avWrap.Size = UDim2.fromOffset(av, av)
		avWrap.Position = UDim2.fromOffset(pad, bh / 2)

		local ds = av * 0.24 -- online dot
		local dx, dy = av * 0.82, av * 0.82
		dot.Size = UDim2.fromOffset(ds, ds); dot.Position = UDim2.fromOffset(dx, dy)
		dotBack.Size = UDim2.fromOffset(ds + 4, ds + 4); dotBack.Position = UDim2.fromOffset(dx, dy)
		local pulse = (t % 1.6) / 1.6
		dotPulse.Size = UDim2.fromOffset(ds * (1 + pulse * 1.6), ds * (1 + pulse * 1.6))
		dotPulse.Position = UDim2.fromOffset(dx, dy)
		dotPulse.BackgroundTransparency = 0.3 + pulse * 0.7

		local tx = pad + av + pad * 0.9
		local joinW, joinH = bh * 1.05, bh * 0.42
		local textW = math.max(60, bw - tx - joinW - pad * 2)

		-- staggered fade-in of the texts
		local function tr(delay) return 1 - math.clamp((tt - delay) / 0.4, 0, 1) end

		title.Position = UDim2.fromOffset(tx, bh * 0.09)
		title.Size = UDim2.fromOffset(textW, bh * 0.27)
		title.TextSize = math.max(11, math.floor(bh * 0.25))
		title.TextTransparency = tr(0.15)

		-- small "OFFICIAL" tag right after the name
		local chipH = bh * 0.2
		chipText.TextSize = math.max(7, math.floor(bh * 0.105))
		local chipW = chipText.TextBounds.X + bh * 0.2
		local chipX = tx + title.TextBounds.X + bh * 0.1
		chip.Size = UDim2.fromOffset(chipW, chipH)
		chip.Position = UDim2.fromOffset(chipX, bh * 0.09 + (bh * 0.27 - chipH) / 2)
		chip.Visible = (chipX + chipW) <= (tx + textW)
		chip.BackgroundTransparency = 0.78 + 0.22 * tr(0.5)
		chipStroke.Transparency = 0.5 + 0.5 * tr(0.5)
		chipText.TextTransparency = tr(0.5)

		sub.Position = UDim2.fromOffset(tx, bh * 0.38)
		sub.Size = UDim2.fromOffset(textW, bh * 0.38)
		sub.TextSize = math.max(8, math.floor(bh * 0.15))
		sub.TextTransparency = tr(0.3)

		link.Position = UDim2.fromOffset(tx, bh * 0.78)
		link.Size = UDim2.fromOffset(textW, bh * 0.16)
		link.TextSize = math.max(8, math.floor(bh * 0.135))
		link.TextTransparency = tr(0.45)

		join.Size = UDim2.fromOffset(joinW, joinH)
		join.Position = UDim2.fromOffset(bw - pad - joinW, (bh - joinH) / 2)
		join.BackgroundTransparency = tr(0.35)
		joinText.TextSize = math.max(9, math.floor(bh * 0.19))
		joinText.TextTransparency = tr(0.35)
		joinShine.Position = UDim2.new(0, (((t + 0.8) % 2.6) / 2.6) * (joinW + 40) - 20, 0.5, 0)
		B.joinCenter = Vector2.new(bw - pad - joinW / 2, bh / 2)
	end

	----------------------------------------------------------------------
	-- show the banner (no other script to wait for)
	----------------------------------------------------------------------
	local startedAt = os.clock()
	local goneAt

	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - startedAt
		local vp = gui.AbsoluteSize
		if vp.Y <= 0 then return end

		if B.closed then
			conn:Disconnect(); gui:Destroy()
			return
		end
		if not Config.BannerStays then
			goneAt = goneAt or t
			if t - goneAt > Config.BannerAfterSeconds then
				conn:Disconnect(); gui:Destroy()
				return
			end
		end

		if not B.shownAt then B.shownAt = t end
		root.Visible = true
		local bw, bh
		if touchOnly then
			bw = math.min(Config.Mobile.Width, vp.X - 12)
			bh = Config.Mobile.Height
		else
			bw = math.min(Config.PC.Width, vp.X - 12)
			bh = Config.PC.Height
		end
		local ok = pcall(B.update, t, bw, bh)
		if not ok then warn("[Astra Scripts] banner error") end
	end)
end)

---------------------------------------------------------------- PART 2: VERIFICATION
--[[
    8-STEP VERIFICATION UI  (same style as the banner)
    ----------------------------------------
    1. I'm not a robot
    2. Memory flash
    3. Order memory
    4. Simon Says
    5. Find the pairs
    6. Shell game
    7. Spot the change
    8. Sliding puzzle

    Endless: after Step 8 it starts again from Step 1, forever.
]]

local TITLE = "VERIFICATION"
local LOOP  = 0

local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS          = game:GetService("UserInputService")

local TOTAL = 8

-- colors
-- same colours as the banner
local ACC    = Color3.fromRGB(45, 140, 255)                 -- accent (banner blue)
local WHITE  = Color3.fromRGB(255, 255, 255)
local ACC2   = ACC:Lerp(WHITE, 0.45)                        -- light accent
local BG     = Color3.fromRGB(11, 14, 24)                   -- banner background
local PANEL  = BG:Lerp(ACC, 0.10)
local TILE   = BG:Lerp(ACC, 0.16)
local STROKE = BG:Lerp(ACC, 0.38)
local HOVER  = BG:Lerp(ACC, 0.75)
local TEXT   = Color3.fromRGB(235, 240, 250)
local SUB    = Color3.fromRGB(160, 172, 198)
local SEL    = ACC2                                         -- selected tile outline
local GREEN  = Color3.fromRGB(60, 220, 130)
local RED    = Color3.fromRGB(255, 75, 95)

local POOL = {"🗡️","🛡️","💎","🔫","💣","👑","🍎","🔑","⚡","🎯","🧪","🪓","🏹","🔥","💰","🧲"}

---------------------------------------------------------------- helpers
local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end
local function corner(o, r) mk("UICorner", {CornerRadius = UDim.new(0, r or 8)}, o) end
local function stroke(o, c, t)
    return mk("UIStroke", {Color = c or STROKE, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
end

local function copy(t) local n = {} for i, v in ipairs(t) do n[i] = v end return n end
local function shuffle(t)
    local a = copy(t)
    for i = #a, 2, -1 do local j = math.random(1, i) a[i], a[j] = a[j], a[i] end
    return a
end
local function pickN(t, n) local s = shuffle(t) local r = {} for i = 1, n do r[i] = s[i] end return r end
local function without(t, ex)
    local r = {}
    for _, v in ipairs(t) do if not table.find(ex, v) then r[#r + 1] = v end end
    return r
end
local function concat(a, b) local r = copy(a) for _, v in ipairs(b) do r[#r + 1] = v end return r end

---------------------------------------------------------------- window
local gui = Instance.new("ScreenGui")
gui.Name = "AstraVerifyUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 1000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local ok = pcall(function()
    gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not ok or not gui.Parent then
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local RunService = game:GetService("RunService")
local function tw(o, t, props, style, dir)
    local x = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    x:Play()
    return x
end

local CSK, NSK = ColorSequenceKeypoint.new, NumberSequenceKeypoint.new
local PROFILE = "rbxassetid://79473796108073" -- Astra Scripts profile picture (same as the banner)
local ringGrads = {}

-- round profile picture with a spinning ring and a green "online" dot (like the banner)
local function profile(parent, x, y, size, z)
    local wrap = mk("Frame", {
        Size = UDim2.fromOffset(size, size), Position = UDim2.fromOffset(x, y),
        BackgroundTransparency = 1, ZIndex = z,
    }, parent)
    local ring = mk("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = z}, wrap)
    corner(ring, 999)
    local rs = mk("UIStroke", {Color = WHITE, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, ring)
    ringGrads[#ringGrads + 1] = mk("UIGradient", {
        Color = ColorSequence.new({CSK(0, ACC), CSK(0.5, ACC2), CSK(1, ACC)}),
        Transparency = NumberSequence.new({NSK(0, 0), NSK(0.55, 1), NSK(1, 0)}),
    }, rs)
    local circle = mk("ImageLabel", {
        Size = UDim2.fromScale(0.8, 0.8), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = BG, BorderSizePixel = 0, Image = PROFILE, ScaleType = Enum.ScaleType.Crop, ZIndex = z + 1,
    }, wrap)
    corner(circle, 999)
    local ds = math.max(5, math.floor(size * 0.24))
    local back = mk("Frame", {
        Size = UDim2.fromOffset(ds + 3, ds + 3), Position = UDim2.fromScale(0.82, 0.82), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = BG, BorderSizePixel = 0, ZIndex = z + 2,
    }, wrap)
    corner(back, 999)
    local d = mk("Frame", {
        Size = UDim2.fromOffset(ds, ds), Position = UDim2.fromScale(0.82, 0.82), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = GREEN, BorderSizePixel = 0, ZIndex = z + 3,
    }, wrap)
    corner(d, 999)
    -- if the picture does not load, try the thumbnail version
    task.spawn(function()
        local waited = 0
        while waited < 3 and not circle.IsLoaded do task.wait(0.25) waited += 0.25 end
        if circle.IsLoaded then return end
        local id = PROFILE:match("%d+")
        if id then circle.Image = "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420" end
    end)
    return wrap
end

-- holder: centers + scales the window and carries the glow behind it
local holder = mk("Frame", {
    Size = UDim2.fromOffset(512, 282), Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
}, gui)
local holderScale = mk("UIScale", {Scale = 0.72}, holder) -- window size (0.72 = small; 1 = full size)

-- soft shadow + colour glow (like the banner)
local shadow = mk("Frame", {
    Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 12), BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 0,
}, holder)
corner(shadow, 22)
shadow.Visible = false
local glow = mk("Frame", {
    Size = UDim2.new(1, 30, 1, 30), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = WHITE, BackgroundTransparency = 0.85, BorderSizePixel = 0, ZIndex = 0,
}, holder)
corner(glow, 28)
glow.Visible = false
mk("UIGradient", {Rotation = 45, Color = ColorSequence.new({CSK(0, ACC), CSK(0.5, ACC2), CSK(1, ACC)})}, glow)

local main = mk("Frame", {
    Size = UDim2.fromOffset(512, 282), Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, BorderSizePixel = 0,
    Active = true, ClipsDescendants = true, ZIndex = 1,
}, holder)
corner(main, 18)
local bgGrad = mk("UIGradient", {
    Rotation = 25,
    Color = ColorSequence.new({
        CSK(0, BG:Lerp(ACC, 0.10)), CSK(0.5, BG:Lerp(ACC, 0.30)), CSK(1, BG:Lerp(ACC, 0.12)),
    }),
}, main)

-- animated accent border (outside the clipped window so it is never cut)
local borderFrame = mk("Frame", {
    Size = UDim2.fromOffset(512, 282), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1, ZIndex = 60,
}, holder)
corner(borderFrame, 18)
local border = mk("UIStroke", {Color = WHITE, Thickness = 1.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, borderFrame)
local borderGrad = mk("UIGradient", {
    Color = ColorSequence.new({CSK(0, ACC), CSK(0.5, ACC2), CSK(1, ACC)}),
    Transparency = NumberSequence.new({NSK(0, 0), NSK(0.4, 0.85), NSK(0.6, 0.85), NSK(1, 0)}),
}, border)

---------------------------------------------------------------- background effects
local fx = mk("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0}, main)

-- faint grid lines
for x = 0, 512, 32 do
    mk("Frame", {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.fromOffset(x, 0), BackgroundColor3 = ACC2,
        BackgroundTransparency = 0.95, BorderSizePixel = 0, ZIndex = 0}, fx)
end
for y = 0, 282, 32 do
    mk("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, y), BackgroundColor3 = ACC2,
        BackgroundTransparency = 0.95, BorderSizePixel = 0, ZIndex = 0}, fx)
end

-- slow moving light blob
local blob = mk("Frame", {
    Size = UDim2.fromOffset(300, 300), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = ACC,
    BackgroundTransparency = 0.86, BorderSizePixel = 0, ZIndex = 0,
}, fx)
corner(blob, 150)

-- shine that sweeps across the whole window
local shine = mk("Frame", {
    Size = UDim2.new(0, 70, 2, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 20,
    BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 40,
}, main)
mk("UIGradient", {Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.88), NSK(1, 1)})}, shine)

-- glowing line along the bottom edge
local bottomLine = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 2), Position = UDim2.fromScale(0, 1), AnchorPoint = Vector2.new(0, 1),
    BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 41,
}, main)
local lineGrad = mk("UIGradient", {
    Color = ColorSequence.new({CSK(0, ACC), CSK(0.5, WHITE), CSK(1, ACC)}),
    Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0), NSK(1, 1)}),
}, bottomLine)

-- flash overlay (green / red)
local flash = mk("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = GREEN, BackgroundTransparency = 1,
    BorderSizePixel = 0, ZIndex = 50}, main)
local function flashColor(c)
    flash.BackgroundColor3 = c
    flash.BackgroundTransparency = 0.82
    tw(flash, 0.5, {BackgroundTransparency = 1})
end

---------------------------------------------------------------- top bar
local top = mk("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = ACC, BackgroundTransparency = 0.92,
    BorderSizePixel = 0, Active = true, ZIndex = 2}, main)
local titleTxt = mk("TextLabel", {
    Size = UDim2.fromOffset(200, 34), Position = UDim2.fromOffset(38, 0), BackgroundTransparency = 1,
    Text = TITLE, TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, top)
local titleShine = mk("UIGradient", {
    Color = ColorSequence.new({CSK(0, WHITE), CSK(0.5, ACC2), CSK(1, WHITE)}),
}, titleTxt)
-- shield icon
profile(top, 4, 3, 28, 3)
-- live status
local dot = mk("Frame", {Size = UDim2.fromOffset(7, 7), Position = UDim2.new(1, -80, 0, 14), BackgroundColor3 = GREEN,
    BorderSizePixel = 0, ZIndex = 3}, top)
corner(dot, 4)
local chip = mk("TextLabel", {
    Size = UDim2.fromOffset(58, 18), Position = UDim2.new(1, -66, 0, 8), BackgroundColor3 = ACC,
    BackgroundTransparency = 0.78, Text = "SECURE", TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 10,
    ZIndex = 3,
}, top)
corner(chip, 9)
mk("UIStroke", {Color = ACC2, Thickness = 1, Transparency = 0.5}, chip)
mk("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 34), BackgroundColor3 = STROKE,
    BorderSizePixel = 0, ZIndex = 2}, main)

---------------------------------------------------------------- left info panel
local panel = mk("Frame", {
    Size = UDim2.fromOffset(196, 232), Position = UDim2.fromOffset(8, 42), BackgroundColor3 = PANEL,
    BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 2,
}, main)
corner(panel, 10) stroke(panel)

profile(panel, 8, 8, 44, 3)
local stepLbl = mk("TextLabel", {
    Size = UDim2.fromOffset(128, 14), Position = UDim2.fromOffset(58, 14), BackgroundTransparency = 1,
    Text = "", TextColor3 = SUB, Font = Enum.Font.GothamBold, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, panel)

-- endless loading bar (does not show how many steps there are)
local loadBg = mk("Frame", {
    Size = UDim2.fromOffset(128, 4), Position = UDim2.fromOffset(58, 34),
    BackgroundColor3 = TILE, BorderSizePixel = 0, ZIndex = 3, ClipsDescendants = true,
}, panel)
corner(loadBg, 2)
local loadSeg = mk("Frame", {
    Size = UDim2.fromOffset(50, 4), Position = UDim2.fromOffset(-50, 0),
    BackgroundColor3 = ACC2, BorderSizePixel = 0, ZIndex = 4,
}, loadBg)
corner(loadSeg, 2)
mk("UIGradient", {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
    }),
}, loadSeg)
task.spawn(function()
    while loadBg.Parent do
        loadSeg.Position = UDim2.fromOffset(-50, 0)
        TweenService:Create(loadSeg, TweenInfo.new(1.4, Enum.EasingStyle.Sine), {Position = UDim2.fromOffset(128, 0)}):Play()
        task.wait(1.6)
    end
end)
local function setDots() end

local titleLbl = mk("TextLabel", {
    Size = UDim2.fromOffset(176, 40), Position = UDim2.fromOffset(10, 60), BackgroundTransparency = 1,
    Text = "", TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 17, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 3,
}, panel)
local subLbl = mk("TextLabel", {
    Size = UDim2.fromOffset(176, 76), Position = UDim2.fromOffset(10, 102), BackgroundTransparency = 1,
    Text = "", TextColor3 = SUB, Font = Enum.Font.GothamMedium, TextSize = 12, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 3,
}, panel)
local msgBox = mk("Frame", {
    Size = UDim2.fromOffset(176, 40), Position = UDim2.fromOffset(10, 182), BackgroundColor3 = BG,
    BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3,
}, panel)
corner(msgBox, 8)
local msgStroke = stroke(msgBox)
msgStroke.Transparency = 1
local msg = mk("TextLabel", {
    Size = UDim2.new(1, -12, 1, 0), Position = UDim2.fromOffset(6, 0), BackgroundTransparency = 1,
    Text = "", TextColor3 = SUB, Font = Enum.Font.GothamBold, TextSize = 12, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4,
}, msgBox)

---------------------------------------------------------------- right game area
local content = mk("CanvasGroup", {
    Size = UDim2.fromOffset(280, 220), Position = UDim2.fromOffset(222, 48),
    BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
}, main)
local CONTENT_POS = content.Position

---------------------------------------------------------------- animation loops
do
    local t = 0
    RunService.Heartbeat:Connect(function(dt)
        if not main.Parent then return end
        t += dt
        borderGrad.Rotation = (t * 60) % 360
        for _, g in ipairs(ringGrads) do g.Rotation = (t * 180) % 360 end
        titleShine.Offset = Vector2.new(math.sin(t * 1.5) * 0.3, 0)
        bgGrad.Rotation = 25 + math.sin(t * 0.5) * 25
        glow.BackgroundTransparency = 0.85 + math.sin(t * 2) * 0.04
        lineGrad.Offset = Vector2.new(((t * 0.45) % 2) - 1, 0)
        shine.Position = UDim2.new(0, ((t % 4) / 4) * (512 + 200) - 100, 0.5, 0)
        blob.Position = UDim2.new(0, (0.5 + 0.5 * math.sin(t * 0.55)) * 512, 0.5, math.cos(t * 0.4) * 50)
        holder.Position = UDim2.new(0.5, 0, 0.5, math.sin(t * 1.8) * 1.5)
        dot.BackgroundTransparency = 0.5 + math.sin(t * 4) * 0.5
    end)
end

-- drop-in with a small bounce (like the banner)
holderScale.Scale = 0.5
tw(holderScale, 0.7, {Scale = 0.72}, Enum.EasingStyle.Back)
main.BackgroundTransparency = 1
tw(main, 0.4, {BackgroundTransparency = 0})

task.spawn(function() -- floating particles
    while main.Parent do
        local s = math.random(2, 3)
        local p = mk("Frame", {
            Size = UDim2.fromOffset(s, s), Position = UDim2.fromOffset(math.random(0, 512), 285),
            BackgroundColor3 = (math.random() < 0.5) and WHITE or ACC2, BackgroundTransparency = math.random(30, 60) / 100,
            BorderSizePixel = 0, ZIndex = 1,
        }, fx)
        corner(p, 2)
        local life = math.random(40, 75) / 10
        tw(p, life, {
            Position = UDim2.fromOffset(p.Position.X.Offset + math.random(-30, 30), math.random(-10, 120)),
            BackgroundTransparency = 1,
        }, Enum.EasingStyle.Linear)
        task.delay(life, function() p:Destroy() end)
        task.wait(0.18)
    end
end)

-- window is locked in the center (no dragging)

---------------------------------------------------------------- stage helpers
local token = 0
local function enter()
    content.GroupTransparency = 1
    content.Position = CONTENT_POS + UDim2.fromOffset(16, 0)
    tw(content, 0.3, {GroupTransparency = 0, Position = CONTENT_POS})
end
local function clearContent()
    for _, c in ipairs(content:GetChildren()) do c:Destroy() end
    enter()
end
local function newStage()
    token += 1
    clearContent()
    return token
end
local function wait_(t, my) task.wait(t) return my == token end

local function header(step, title, sub)
    stepLbl.Text = "VERIFYING..."
    setDots(step)
    titleLbl.Text = title
    titleLbl.TextTransparency = 1
    tw(titleLbl, 0.35, {TextTransparency = 0})
    subLbl.Text = sub or ""
    msg.Text = ""
    msgBox.BackgroundTransparency = 1
    msgStroke.Transparency = 1
end
local function setSub(t)
    subLbl.Text = t
    subLbl.TextTransparency = 1
    tw(subLbl, 0.3, {TextTransparency = 0})
end
local function say(t, c)
    msg.Text = t
    msg.TextColor3 = c or SUB
    if t == "" then
        msgBox.BackgroundTransparency = 1
        msgStroke.Transparency = 1
        return
    end
    msgStroke.Color = c or STROKE
    msgBox.BackgroundTransparency = 0.3
    msgStroke.Transparency = 0.3
    msg.TextTransparency = 1
    tw(msg, 0.25, {TextTransparency = 0})
    if c == GREEN or c == RED then flashColor(c) end
end

local function shake()
    local last = 0
    for _, dx in ipairs({-8, 8, -6, 6, -3, 0}) do
        main.Position = main.Position + UDim2.fromOffset(dx - last, 0)
        last = dx
        task.wait(0.035)
    end
end

local function tile(x, y, w, h, text, isButton)
    local o = mk(isButton and "TextButton" or "TextLabel", {
        Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y), BackgroundColor3 = TILE,
        Text = text or "", TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = math.floor(h * 0.5),
        BorderSizePixel = 0,
    }, content)
    corner(o, 8)
    mk("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(205, 205, 205)),
    }, o)
    local st = stroke(o)
    -- pop-in
    local sc = mk("UIScale", {Scale = 0.6}, o)
    tw(sc, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
    if isButton then
        o.AutoButtonColor = false
        o.MouseEnter:Connect(function()
            tw(sc, 0.12, {Scale = 1.06})
            if st.Color == STROKE then st.Color = HOVER end
        end)
        o.MouseLeave:Connect(function()
            tw(sc, 0.12, {Scale = 1})
            if st.Color == HOVER then st.Color = STROKE end
        end)
        o.MouseButton1Down:Connect(function() tw(sc, 0.08, {Scale = 0.92}) end)
        o.MouseButton1Up:Connect(function() tw(sc, 0.12, {Scale = 1}, Enum.EasingStyle.Back) end)
    end
    return o, st
end

local function gridXY(i, cols, size, gap, topY)
    local col = (i - 1) % cols
    local row = math.floor((i - 1) / cols)
    local w = cols * size + (cols - 1) * gap
    local x0 = math.floor((280 - w) / 2)
    return x0 + col * (size + gap), (topY or 0) + row * (size + gap)
end

local function timeBar(y, seconds)
    local bg = mk("Frame", {Size = UDim2.fromOffset(280, 5), Position = UDim2.fromOffset(0, y), BackgroundColor3 = TILE, BorderSizePixel = 0}, content)
    corner(bg, 3)
    local f = mk("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0}, bg)
    corner(f, 3)
    mk("UIGradient", {Color = ColorSequence.new({CSK(0, ACC), CSK(0.5, ACC2), CSK(1, ACC)})}, f)
    tw(f, seconds, {Size = UDim2.new(0, 0, 1, 0)}, Enum.EasingStyle.Linear)
end

local function bigBtn(text, y)
    -- blue gradient background (own frame, so the gradient does not tint the text)
    local box = mk("Frame", {
        Size = UDim2.fromOffset(280, 32), Position = UDim2.fromOffset(0, y), BackgroundColor3 = WHITE,
        BorderSizePixel = 0, ClipsDescendants = true,
    }, content)
    corner(box, 16)
    local g = mk("UIGradient", {Color = ColorSequence.new({CSK(0, ACC), CSK(0.5, ACC2), CSK(1, ACC)})}, box)
    local sh = mk("Frame", {
        Size = UDim2.new(0, 22, 2, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 20,
        BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 2,
    }, box)
    mk("UIGradient", {Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.55), NSK(1, 1)})}, sh)
    -- clickable text on top
    local b = mk("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text, TextColor3 = WHITE,
        Font = Enum.Font.GothamBlack, TextSize = 14, AutoButtonColor = false, ZIndex = 3,
    }, box)
    mk("UIStroke", {Color = Color3.fromRGB(10, 40, 90), Thickness = 1, Transparency = 0.6,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual}, b)
    task.spawn(function()
        local t0 = os.clock()
        while box.Parent do
            local t = os.clock() - t0
            g.Offset = Vector2.new(math.sin(t * 1.8) * 0.3, 0)
            sh.Position = UDim2.new(0, ((t % 2.6) / 2.6) * 320 - 20, 0.5, 0)
            task.wait()
        end
    end)
    local sc = mk("UIScale", {Scale = 1}, box)
    b.MouseButton1Down:Connect(function() tw(sc, 0.08, {Scale = 0.96}) end)
    b.MouseButton1Up:Connect(function() tw(sc, 0.12, {Scale = 1}, Enum.EasingStyle.Back) end)
    return b
end

local function infoLabel(y, text)
    return mk("TextLabel", {
        Size = UDim2.fromOffset(280, 16), Position = UDim2.fromOffset(0, y), BackgroundTransparency = 1,
        Text = text or "", TextColor3 = SUB, Font = Enum.Font.GothamBold, TextSize = 12,
    }, content)
end

local steps = {}
local function go(n) steps[n]() end

local function pass(n, my)
    say("✓ Step complete!", GREEN)
    task.wait(0.9)
    if my == token then go(n + 1) end
end
local function fail(n, my, text)
    say(text, RED)
    shake()
    task.wait(1.8)
    if my == token then steps[n]() end
end

---------------------------------------------------------------- STEP 1: not a robot
steps[1] = function()
    local my = newStage()
    header(1, "Human Check", "Tick the box to continue.")
    local box = mk("Frame", {Size = UDim2.fromOffset(240, 64), Position = UDim2.fromOffset(20, 60), BackgroundColor3 = PANEL}, content)
    corner(box, 10) stroke(box)
    local cb = mk("TextButton", {
        Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(16, 19), BackgroundColor3 = TILE,
        Text = "", TextColor3 = GREEN, Font = Enum.Font.GothamBold, TextSize = 18, AutoButtonColor = false,
    }, box)
    corner(cb, 6) stroke(cb, HOVER)
    mk("TextLabel", {
        Size = UDim2.fromOffset(160, 26), Position = UDim2.fromOffset(54, 19), BackgroundTransparency = 1,
        Text = "I'm not a robot", TextColor3 = TEXT, Font = Enum.Font.Gotham, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, box)
    local used = false
    cb.MouseButton1Click:Connect(function()
        if used then return end
        used = true
        cb.TextColor3 = SUB
        cb.TextSize = 12
        local dots = {".", "..", "..."}
        for i = 1, 7 do
            cb.Text = dots[(i - 1) % 3 + 1]
            if not wait_(0.22, my) then return end
        end
        cb.TextSize = 18
        cb.TextColor3 = GREEN
        cb.Text = "✓"
        say("✓ Verified human", GREEN)
        if wait_(0.8, my) then go(2) end
    end)
end

---------------------------------------------------------------- STEP 2: memory flash
steps[2] = function()
    local my = newStage()
    header(2, "Memory Flash", "Memorize the 3 items. They will disappear!")
    local answer = pickN(POOL, 3)
    for i, e in ipairs(answer) do
        local x = gridXY(i, 3, 64, 14, 0)
        local t, st = tile(x, 40, 64, 64, e)
        st.Color = SEL
    end
    timeBar(124, 3)
    if not wait_(3, my) then return end

    clearContent()
    setSub("Select the 3 items you saw.")
    local choices = shuffle(concat(answer, pickN(without(POOL, answer), 6)))
    local picked, count, done, btns = {}, 0, false, {}
    local verify = bigBtn("Verify (0/3)", 188)
    for i, e in ipairs(choices) do
        local x, y = gridXY(i, 3, 56, 8, 0)
        local b, st = tile(x, y, 56, 56, e, true)
        btns[e] = st
        b.MouseButton1Click:Connect(function()
            if done then return end
            if picked[e] then
                picked[e] = nil count -= 1 st.Color = STROKE st.Thickness = 1
            elseif count < 3 then
                picked[e] = true count += 1 st.Color = SEL st.Thickness = 2
            end
            verify.Text = ("Verify (%d/3)"):format(count)
        end)
    end
    verify.MouseButton1Click:Connect(function()
        if done or count < 3 then return end
        done = true
        local win = true
        for e in pairs(picked) do if not table.find(answer, e) then win = false end end
        for e, st in pairs(btns) do
            if table.find(answer, e) then st.Color = GREEN st.Thickness = 2
            elseif picked[e] then st.Color = RED st.Thickness = 2 end
        end
        if win then pass(2, my) else fail(2, my, "✗ Wrong items! New items coming...") end
    end)
end

---------------------------------------------------------------- STEP 3: order memory
steps[3] = function()
    local my = newStage()
    header(3, "Order Memory", "Watch the order. Remember it!")
    local answer = pickN(POOL, 4)
    local big, bst = tile(100, 30, 80, 80, "")
    bst.Color = SEL
    local cnt = infoLabel(122, "")
    for i, e in ipairs(answer) do
        big.Text = e
        cnt.Text = i .. " / 4"
        if not wait_(0.9, my) then return end
        big.Text = ""
        if not wait_(0.25, my) then return end
    end

    clearContent()
    setSub("Click the items in the SAME order.")
    local choices = shuffle(concat(answer, pickN(without(POOL, answer), 5)))
    local idx, done, used = 1, false, {}
    for i, e in ipairs(choices) do
        local x, y = gridXY(i, 3, 60, 10, 10)
        local b, st = tile(x, y, 60, 60, e, true)
        b.MouseButton1Click:Connect(function()
            if done or used[e] then return end
            if e == answer[idx] then
                used[e] = true
                st.Color = GREEN st.Thickness = 2
                mk("TextLabel", {
                    Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 2), BackgroundTransparency = 1,
                    Text = tostring(idx), TextColor3 = GREEN, Font = Enum.Font.GothamBlack, TextSize = 11,
                }, b)
                idx += 1
                if idx > 4 then done = true pass(3, my) end
            else
                done = true
                st.Color = RED st.Thickness = 2
                fail(3, my, "✗ Wrong order! Restarting with new items...")
            end
        end)
    end
end

---------------------------------------------------------------- STEP 4: Simon Says
steps[4] = function()
    local my = newStage()
    header(4, "Simon Says", "Watch the pattern, then repeat it.")
    local cols = {
        {Color3.fromRGB(90, 20, 30),  Color3.fromRGB(255, 70, 90)},
        {Color3.fromRGB(20, 80, 45),  Color3.fromRGB(60, 230, 130)},
        {Color3.fromRGB(20, 45, 100), Color3.fromRGB(80, 150, 255)},
        {Color3.fromRGB(95, 80, 15),  Color3.fromRGB(255, 215, 60)},
    }
    local tiles = {}
    for i = 1, 4 do
        local x, y = gridXY(i, 2, 92, 10, 8)
        local b = mk("TextButton", {
            Size = UDim2.fromOffset(92, 92), Position = UDim2.fromOffset(x, y), BackgroundColor3 = cols[i][1],
            Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        }, content)
        corner(b, 12)
        tiles[i] = b
    end
    local lengths = {3, 5, 7}
    local round, seq, pos, accepting = 1, {}, 1, false

    local function flash(i, t)
        tiles[i].BackgroundColor3 = cols[i][2]
        task.wait(t)
        tiles[i].BackgroundColor3 = cols[i][1]
    end

    local function playRound()
        accepting = false
        setSub(("Round %d / 3 – watch the pattern (%d)"):format(round, lengths[round]))
        seq = {}
        for k = 1, lengths[round] do seq[k] = math.random(1, 4) end
        if not wait_(0.8, my) then return end
        for _, i in ipairs(seq) do
            if my ~= token then return end
            flash(i, 0.4)
            if not wait_(0.2, my) then return end
        end
        pos, accepting = 1, true
        setSub(("Round %d / 3 – your turn!"):format(round))
    end

    for i = 1, 4 do
        tiles[i].MouseButton1Click:Connect(function()
            if not accepting then return end
            task.spawn(flash, i, 0.15)
            if i == seq[pos] then
                pos += 1
                if pos > #seq then
                    accepting = false
                    if round == 3 then pass(4, my) return end
                    round += 1
                    say("✓ Good! Next round...", GREEN)
                    task.wait(0.8)
                    if my == token then say("") playRound() end
                end
            else
                accepting = false
                round = 1
                say("✗ Wrong! Back to round 1...", RED)
                shake()
                task.wait(1.5)
                if my == token then say("") playRound() end
            end
        end)
    end
    task.spawn(playRound)
end

---------------------------------------------------------------- STEP 5: find the pairs
steps[5] = function()
    local my = newStage()
    header(5, "Find the Pairs", "Match all 6 pairs. 45 seconds · 18 moves max.")
    local items = pickN(POOL, 6)
    local deck = shuffle(concat(items, items))
    local first, lock, matched, moves, over, timeLeft = nil, false, 0, 0, false, 45
    local info = infoLabel(186, "")
    local function update() info.Text = ("Time: %ds    Moves: %d / 18"):format(timeLeft, moves) end
    update()
    local function endFail(t)
        if over then return end
        over = true
        fail(5, my, t)
    end
    for i, e in ipairs(deck) do
        local x, y = gridXY(i, 4, 52, 8, 0)
        local b, st = tile(x, y, 52, 52, "", true)
        local c = {b = b, st = st, e = e, open = false, done = false}
        b.MouseButton1Click:Connect(function()
            if over or lock or c.open or c.done then return end
            c.open = true
            b.Text = e
            b.BackgroundColor3 = PANEL
            if not first then first = c return end
            moves += 1
            update()
            local a = first
            first = nil
            if a.e == c.e then
                a.done, c.done = true, true
                a.st.Color, c.st.Color = GREEN, GREEN
                matched += 1
                if matched == 6 then over = true pass(5, my) return end
            else
                lock = true
                task.wait(0.6)
                if my ~= token then return end
                a.open, c.open = false, false
                a.b.Text, c.b.Text = "", ""
                a.b.BackgroundColor3, c.b.BackgroundColor3 = TILE, TILE
                lock = false
            end
            if moves >= 18 and matched < 6 then endFail("✗ Out of moves! Reshuffling...") end
        end)
    end
    task.spawn(function()
        while timeLeft > 0 do
            task.wait(1)
            if my ~= token or over then return end
            timeLeft -= 1
            update()
        end
        if not over and matched < 6 then endFail("✗ Time's up! Restarting...") end
    end)
end

---------------------------------------------------------------- STEP 6: shell game
steps[6] = function()
    local my = newStage()
    header(6, "Shell Game", "Watch the ball. Then find it.")
    local shellLbl = infoLabel(0, "")
    local holderBox = mk("Frame", {Size = UDim2.fromOffset(280, 110), Position = UDim2.fromOffset(0, 24), BackgroundTransparency = 1}, content)
    local cups, ballIdx = {}, 1
    for i = 1, 3 do
        local x = 20 + (i - 1) * 84
        local cup = mk("TextButton", {
            Size = UDim2.fromOffset(72, 72), Position = UDim2.fromOffset(x, 20), BackgroundColor3 = TILE,
            Text = "🥤", TextColor3 = TEXT, Font = Enum.Font.GothamBlack, TextSize = 34, AutoButtonColor = false,
            BorderSizePixel = 0,
        }, holderBox)
        corner(cup, 10) stroke(cup)
        cups[i] = cup
    end
    local ball = mk("Frame", {
        Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(46, 84), BackgroundColor3 = GREEN,
        BorderSizePixel = 0, ZIndex = 5,
    }, holderBox)
    corner(ball, 10)
    local function placeBall(i)
        ballIdx = i
        local x = 20 + (i - 1) * 84 + 26
        tw(ball, 0.3, {Position = UDim2.fromOffset(x, 84)})
    end
    placeBall(1)
    shellLbl.Text = "Watch the ball..."
    task.wait(0.8)
    for r = 1, 4 do
        if my ~= token then return end
        local a = math.random(1, 3)
        local b = math.random(1, 3)
        while b == a do b = math.random(1, 3) end
        local posA, posB = cups[a].Position, cups[b].Position
        local ballNow = ballIdx
        tw(cups[a], 0.35, {Position = posB})
        tw(cups[b], 0.35, {Position = posA})
        task.wait(0.4)
        if ballNow == a then ballIdx = b elseif ballNow == b then ballIdx = a end
    end
    ball.Visible = false
    shellLbl.Text = "Click the cup with the ball!"
    local done = false
    for i = 1, 3 do
        cups[i].MouseButton1Click:Connect(function()
            if done then return end
            done = true
            if i == ballIdx then
                cups[i].BackgroundColor3 = GREEN
                pass(6, my)
            else
                cups[i].BackgroundColor3 = RED
                fail(6, my, "✗ Wrong cup! Restarting...")
            end
        end)
    end
end

---------------------------------------------------------------- STEP 7: spot the change
steps[7] = function()
    local my = newStage()
    header(7, "Spot the Change", "One item changed. Find it!")
    local items = pickN(POOL, 6)
    local changedIdx = math.random(1, 6)
    local changedTo = pickN(without(POOL, items), 1)[1]
    local orig = copy(items)
    local cur = copy(items)
    cur[changedIdx] = changedTo
    local function show(list, interactive)
        local btns = {}
        for i, e in ipairs(list) do
            local x, y = gridXY(i, 3, 60, 10, 10)
            local b, st = tile(x, y, 60, 60, e, interactive)
            btns[i] = {b = b, st = st}
        end
        return btns
    end
    local btns1 = show(orig, false)
    timeBar(122, 2)
    if not wait_(2.5, my) then return end
    clearContent()
    setSub("Click the item that changed!")
    local btns2 = show(cur, true)
    local done = false
    for i, o in ipairs(btns2) do
        o.b.MouseButton1Click:Connect(function()
            if done then return end
            done = true
            if i == changedIdx then
                o.st.Color = GREEN o.st.Thickness = 2
                pass(7, my)
            else
                o.st.Color = RED o.st.Thickness = 2
                btns2[changedIdx].st.Color = GREEN btns2[changedIdx].st.Thickness = 2
                fail(7, my, "✗ Wrong item! Restarting...")
            end
        end)
    end
end

---------------------------------------------------------------- STEP 8: sliding puzzle
steps[8] = function()
    local my = newStage()
    header(8, "Sliding Puzzle", "Arrange the numbers 1–8 in order.")
    local size = 3
    local board = {1, 2, 3, 4, 5, 6, 7, 8, 0}
    for i = #board, 2, -1 do
        local j = math.random(1, i)
        board[i], board[j] = board[j], board[i]
    end
    local tilesMap = {}
    local function render()
        for _, v in pairs(tilesMap) do v:Destroy() end
        tilesMap = {}
        for idx, val in ipairs(board) do
            local col = (idx - 1) % size
            local row = math.floor((idx - 1) / size)
            if val ~= 0 then
                local x = col * 60 + 40
                local y = row * 60 + 10
                local b, st = tile(x, y, 54, 54, tostring(val), true)
                tilesMap[idx] = b
                b.MouseButton1Click:Connect(function()
                    local emptyIdx
                    for k, v in ipairs(board) do if v == 0 then emptyIdx = k break end end
                    local adj = (math.abs(idx - emptyIdx) == 1 and math.floor((idx - 1) / size) == math.floor((emptyIdx - 1) / size))
                        or (math.abs(idx - emptyIdx) == size)
                    if adj then
                        board[idx], board[emptyIdx] = board[emptyIdx], board[idx]
                        render()
                        local solved = true
                        for k = 1, 8 do if board[k] ~= k then solved = false break end end
                        if solved then pass(8, my) end
                    end
                end)
            end
        end
    end
    render()
    infoLabel(196, "Click a tile next to the empty space.")
end

---------------------------------------------------------------- endless loop
local function startLoop()
    LOOP += 1
    go(1)
end
startLoop()
