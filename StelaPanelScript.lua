--!nocheck
-- Stela Key System: un solo script de cliente

---------------------------------------------------------------------
-- 1) CONFIGURACION
---------------------------------------------------------------------
local KEY_LENGTH = 32
local COOLDOWN = 1
local INTRO_TIME = 2 -- segundos que tarda en armarse la estrella
local KEY_PAGE_LINK = "" -- link de tu pagina de keys
local DISCORD_LINK = "" -- link de tu servidor de Discord
local REMEMBER_KEY = true -- recuerda la key para no pedirla cada vez
local SKIP_PANEL = false -- true: con una key recordada valida, ni siquiera abre el panel
-- true = funciona en cualquier PC | "HWID" = solo funciona en ese PC
local VALID_KEYS = {
	["AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"] = true,
	-- ["<32 letras o numeros>"] = "<HWID del usuario>",
}

---------------------------------------------------------------------
-- 2) TUS SCRIPTS: despues de la key se ejecuta el del juego detectado
---------------------------------------------------------------------
-- El numero es el PlaceId (el del link del juego) o el GameId (todo el universo)
local GAMES = {
	[4639625707] = {
		name = "War Tycoon",
		run = function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/Stela-lab/stela-wartycoon.9Z/main/StelaPanelScript.lua"))()

			print("[Stela] War Tycoon detectado, key correcta")
		end,
	},
}

-- Se ejecuta si el juego no esta en la lista
local function runUniversal()
	-- PEGA AQUI EL SCRIPT UNIVERSAL (o dejalo vacio)

	print("[Stela] Juego sin script propio. PlaceId: " .. game.PlaceId .. " | GameId: " .. game.GameId)
end

---------------------------------------------------------------------
-- 3) PANEL STELA
---------------------------------------------------------------------
-- setclipboard no existe en Roblox normal; en ese caso devuelve false
local function copyText(text)
	local copy = setclipboard
	return type(copy) == "function" and (pcall(copy, text))
end

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

-- Sampled from logo.png. SHAPE: dot size. TONE: brightness (0-9 star, a-j trail).
local SHAPE = {
	"000000000000000000000000000000000",
	"000000000000000000000000000000585",
	"000000000000000000000000004699940",
	"000000000000000000000000689999500",
	"000000000000000000000489999995000",
	"000000000000000000048999868960000",
	"000000000000000004899996499800000",
	"000000000000000489999800999000000",
	"000000000000007999997009994000000",
	"000000000000599999950099970000000",
	"000000000008999999000899800000000",
	"000000000499999990008999400000000",
	"000000007999999800059998000000000",
	"000000008999998000099990000000000",
	"000000600899990000549970000000000",
	"000000960089900000079900000000000",
	"000004997000000000099700000000000",
	"000005999800058950799400000000000",
	"000006999989999900998000000000000",
	"000006999999999607995000000000000",
	"000008999999999009990000000000000",
	"000799999999997059970000000000000",
	"059999999999994089940000000000000",
	"899999999999998009900000000000000",
	"006999999999999506700000000000000",
	"000048999999999900000000000000000",
	"000000999999999980000000000000000",
	"000000899994467784000000000000000",
	"000000799900000000000000000000000",
	"000000599400000000000000000000000",
	"000000096000000000000000000000000",
	"000000070000000000000000000000000",
	"000000000000000000000000000000000",
}
local TONE = {
	"000000000000000000000000000000000",
	"000000000000000000000000000000ihg",
	"00000000000000000000000000ehijji0",
	"000000000000000000000000gijijjg00",
	"000000000000000000000egiiihiih000",
	"0000000000000000000ghhhhigiig0000",
	"00000000000000000gggghhhfiii00000",
	"000000000000000effgggh00iih000000",
	"00000000000000defgfgg00iiig000000",
	"000000000000fddehgff00hhih0000000",
	"00000000000dddfigf000iiih00000000",
	"000000000dccdgiid000iiihe00000000",
	"00000000dccchjjg000giihe000000000",
	"00000000dcdhjii0000jihf0000000000",
	"000000700dijji0000geied0000000000",
	"0000007600ijj000000ife00000000000",
	"0000046750000000000hdd00000000000",
	"000004666600087970iddc00000000000",
	"000006566677888700fdd000000000000",
	"00000655667777870gcdc000000000000",
	"00000545566677800dcd0000000000000",
	"0004444555667770dccd0000000000000",
	"0323334445566750dcdc0000000000000",
	"32233334445566600cc00000000000000",
	"00323333445556660cd00000000000000",
	"000042333444556600000000000000000",
	"000000333344555650000000000000000",
	"000000333331255564000000000000000",
	"000000323300000000000000000000000",
	"000000222300000000000000000000000",
	"000000023000000000000000000000000",
	"000000020000000000000000000000000",
	"000000000000000000000000000000000",
}
-- Silueta de Discord: opacidad de cada pixel en hexadecimal
local DISCORD = {
	"0000048b200002b8400000",
	"0006dfffcbddbcfffd6000",
	"003ffffffffffffffff300",
	"00bffffffffffffffffb00",
	"04ffffffffffffffffff40",
	"0affffffffffffffffffa0",
	"1ffffffffffffffffffff1",
	"5ffffffffffffffffffff5",
	"8ffffffffffffffffffff8",
	"bffffffffffffffffffffb",
	"dffffffffffffffffffffd",
	"dffffffffffffffffffffd",
	"dffffffffffffffffffffd",
	"dffffdffffffffffdffffd",
	"5efffa57bdffdb75afffe5",
	"019fffa00000000afff910",
	"00028c2000000002c82000",
}
local W, H = 380, 476
local STAR_Y = 108 -- centro de la estrella dentro del hub
local LEFT, CONTENT_W = 28, 324
local BAR_W = 300
local FLIGHT = 0.5 -- lo que tarda cada pieza en llegar a su sitio
local MAX_KEY = 64

local C = {
	card = Color3.fromRGB(10, 10, 11),
	line = Color3.fromRGB(38, 38, 42),
	input = Color3.fromRGB(20, 20, 22),
	hover = Color3.fromRGB(29, 29, 32),
	focus = Color3.fromRGB(140, 140, 148),
	white = Color3.fromRGB(244, 244, 246),
	muted = Color3.fromRGB(133, 133, 140),
	dark = Color3.fromRGB(17, 17, 19),
	busy = Color3.fromRGB(35, 35, 38),
	red = Color3.fromRGB(230, 72, 80),
	green = Color3.fromRGB(120, 250, 155),
	greenText = Color3.fromRGB(95, 216, 132),
	blurple = Color3.fromRGB(88, 101, 242),
}
local MEDIUM = Font.fromEnum(Enum.Font.MontserratMedium)
local BOLD = Font.fromEnum(Enum.Font.MontserratBold)
local Style = Enum.EasingStyle
local CENTER = Vector2.new(0.5, 0.5)

local function make(class, props, parent)
	local object = Instance.new(class)
	for name, value in pairs(props) do
		object[name] = value
	end
	object.Parent = parent
	return object
end

local function frame(parent, x, y, w, h, color)
	return make("Frame", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
	}, parent)
end

local function round(parent, radius)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function tween(object, seconds, goal, style, direction)
	local info = TweenInfo.new(seconds, style or Style.Quint, direction or Enum.EasingDirection.Out)
	TweenService:Create(object, info, goal):Play()
end

local function gauss(v)
	return math.exp(-v * v)
end

local function clamp01(v)
	return math.clamp(v, 0, 1)
end

-- Guarda la transparencia de todo un grupo para poder desvanecerlo junto
local function makeFader(root)
	local entries = {}
	local function add(object, property)
		if object[property] < 1 then
			table.insert(entries, { object = object, property = property, base = object[property] })
		end
	end
	local function scan(object)
		if object:IsA("GuiObject") then
			add(object, "BackgroundTransparency")
		end
		if object:IsA("TextLabel") or object:IsA("TextBox") then
			add(object, "TextTransparency")
		end
		if object:IsA("UIStroke") then
			add(object, "Transparency")
		end
	end
	scan(root)
	for _, child in ipairs(root:GetDescendants()) do
		scan(child)
	end
	return function(alpha)
		for _, entry in ipairs(entries) do
			entry.object[entry.property] = 1 - (1 - entry.base) * alpha
		end
	end
end

-- Texto que se desliza y se funde cada vez que cambia
local function makeSwapText(parent, props)
	parent.ClipsDescendants = true
	local current = nil
	return function(text, color)
		local old = current
		if old and old.Text == text then
			old.TextColor3 = color
			return
		end
		local label = make("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromOffset(0, old and 9 or 0),
			Text = text,
			TextColor3 = color,
			TextTransparency = old and 1 or 0,
		})
		for name, value in pairs(props) do
			label[name] = value
		end
		label.Parent = parent
		current = label
		if old then
			tween(label, 0.25, { Position = UDim2.fromOffset(0, 0), TextTransparency = 0 })
			tween(old, 0.2, { Position = UDim2.fromOffset(0, -9), TextTransparency = 1 })
			task.delay(0.26, function()
				old:Destroy()
			end)
		end
	end
end

-- Chispas que salen disparadas
local function emit(parent, x, y, color, sparkCount, radius, seconds)
	local parts = {}
	for i = 1, sparkCount do
		local angle = (i + math.random() * 0.6) / sparkCount * 2 * math.pi
		local reach = radius * (0.35 + math.random() * 0.65)
		local spark = frame(parent, x, y, 4, 4, color)
		spark.AnchorPoint = CENTER
		tween(spark, seconds, {
			Position = UDim2.fromOffset(x + math.cos(angle) * reach, y + math.sin(angle) * reach),
			Size = UDim2.fromOffset(1, 1),
			BackgroundTransparency = 1,
		})
		table.insert(parts, spark)
	end
	task.delay(seconds + 0.05, function()
		for _, part in ipairs(parts) do
			part:Destroy()
		end
	end)
end

local StelaPanel = {}

function StelaPanel.open(playerGui, config)
	assert(type(config.onVerify) == "function", "StelaPanel: onVerify is required")
	local keyLength = config.keyLength or 32
	local introTime = math.max(config.introTime or 2, 1)

	-- Estado ---------------------------------------------------------------
	local connections = {}
	local function connect(signal, callback)
		table.insert(connections, signal:Connect(callback))
	end
	local busy, done, closed, ready = false, false, false, false
	local openedAt = os.clock()
	local popAt, sweepAt, errorAt, successAt, launchAt, novaAt =
		math.huge, math.huge, math.huge, math.huge, math.huge, math.huge

	-- Base -----------------------------------------------------------------
	local gui = make("ScreenGui", {
		Name = "StelaPanel",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 100,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local function cover(color, zIndex)
		return make("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = zIndex,
		}, gui)
	end
	local dim = cover(Color3.fromRGB(0, 0, 0), 1)
	local flash = cover(C.white, 3)

	local root = frame(gui, 0, 0, W, H, C.card)
	root.AnchorPoint = CENTER
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.BackgroundTransparency = 1
	root.ZIndex = 2
	local fitScale = make("UIScale", {}, root)
	local function fit()
		local size = gui.AbsoluteSize
		if size.X > 0 and size.Y > 0 then
			fitScale.Scale = math.min(1, (size.X - 24) / W, (size.Y - 24) / H)
		end
	end
	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)

	local card = frame(root, 0, 0, W, H, C.card)
	card.Name = "Card"
	card.AnchorPoint = CENTER
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.ClipsDescendants = true
	card.Active = true
	card.Visible = false
	round(card, 18)
	local cardScale = make("UIScale", { Scale = 0.3 }, card)
	make("UIStroke", { Color = C.line, Thickness = 1.5 }, card)

	-- Luz suave detras de la estrella: cambia a rojo o verde
	local tint = frame(card, 0, 0, W, 210, C.white)
	tint.BackgroundTransparency = 0.93
	round(tint, 18)
	make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 1) }, tint)

	local field = frame(card, W / 2, STAR_Y, 0, 0, C.card)
	field.BackgroundTransparency = 1

	local starLayer = frame(root, W / 2, H / 2, 200, 200, C.card)
	starLayer.AnchorPoint = CENTER
	starLayer.BackgroundTransparency = 1
	starLayer.ZIndex = 2
	local starScale = make("UIScale", { Scale = 1.4 }, starLayer)

	-- Piezas de la estrella (coordenadas relativas a su centro) ------------
	local logo, background = {}, {}
	local function newDot(parent, x, y)
		local dot = frame(parent, x, y, 1, 1, C.white)
		dot.AnchorPoint = CENTER
		dot.BackgroundTransparency = 1
		return dot
	end
	for row, line in ipairs(SHAPE) do
		for col = 1, #line do
			local coverage = tonumber(string.sub(line, col, col)) or 0
			if coverage > 0 then
				local code = string.byte(TONE[row], col)
				local isTrail = code >= 97
				local x, y = (col - 17) * 5.5, (row - 17) * 5.5
				-- 0 = punta inferior de la estrella, 1 = final de la estela
				local order = clamp01((x - y + 176) / 352 * 0.88 + math.random() * 0.12)
				table.insert(logo, {
					frame = newDot(starLayer, 100 + x, 100 + y),
					x = x,
					y = y,
					size = 1.5 + 3.1 * math.sqrt(coverage / 9),
					tone = (isTrail and code - 97 or code - 48) / 9,
					trail = isTrail and (col - row + 32) / 64 or nil,
					order = order,
					delay = order * (introTime - 0.2 - FLIGHT),
					angle = math.random() * 2 * math.pi,
					spread = 130 + math.random() * 170,
					kick = 1100 + math.random() * 1100,
					ox = 0,
					oy = 0,
					vx = 0,
					vy = 0,
				})
			end
		end
	end
	for row = -6, 6 do
		for col = -11, 11 do
			local x, y = col * 16, row * 16
			local free = true
			for _, dot in ipairs(logo) do
				if (dot.x - x) ^ 2 + (dot.y - y) ^ 2 < 64 then
					free = false
					break
				end
			end
			if free then
				table.insert(background, {
					frame = newDot(field, x, y),
					x = x,
					y = y,
					distance = math.sqrt(x * x + y * y),
				})
			end
		end
	end

	-- Contenido ------------------------------------------------------------
	local items = {}
	local function item(x, y, w, h)
		local holder = frame(card, x, y, w, h, C.card)
		holder.BackgroundTransparency = 1
		holder.ZIndex = 2
		table.insert(items, holder)
		return holder
	end
	local function button(parent)
		return make("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 5,
		}, parent)
	end

	-- Brillo que se desliza sobre un texto o un boton
	local function shine(parent, base)
		local soft, bright = Color3.fromRGB(base, base, base), Color3.fromRGB(255, 255, 255)
		return make("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, soft),
				ColorSequenceKeypoint.new(0.35, soft),
				ColorSequenceKeypoint.new(0.5, bright),
				ColorSequenceKeypoint.new(0.65, soft),
				ColorSequenceKeypoint.new(1, soft),
			}),
			Offset = Vector2.new(-1.2, 0),
			Rotation = 20,
		}, parent)
	end

	-- Zona de la estrella: arrastrar para mover el hub
	local hero = make("TextButton", {
		Size = UDim2.fromOffset(W, 206),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, card)

	local titleLabel = make("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		FontFace = BOLD,
		TextSize = 22,
		TextColor3 = C.white,
		Text = config.title or "Stela",
	}, item(LEFT, 210, CONTENT_W, 28))
	local titleShine = shine(titleLabel, 195)

	local defaultHint = config.hint or "Paste your key to continue."
	local hintItem = item(LEFT, 240, CONTENT_W, 20)
	local hintHolder = frame(hintItem, 0, 0, CONTENT_W, 20, C.card)
	hintHolder.BackgroundTransparency = 1
	local setHint = makeSwapText(hintHolder, { FontFace = MEDIUM, TextSize = 13 })
	setHint(defaultHint, C.muted)
	-- Muestra el link seleccionado cuando no se puede copiar solo
	local linkBox = make("TextBox", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		TextEditable = false,
		ClipsDescendants = true,
		FontFace = MEDIUM,
		TextSize = 13,
		TextColor3 = C.white,
		Text = "",
		Visible = false,
	}, hintItem)

	local boxItem = item(LEFT, 276, CONTENT_W, 50)
	local box = make("TextBox", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.input,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		FontFace = MEDIUM,
		TextSize = 13,
		TextColor3 = C.white,
		PlaceholderText = "Your key",
		PlaceholderColor3 = Color3.fromRGB(108, 108, 116),
		Text = "",
	}, boxItem)
	round(box, 12)
	make("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, box)
	local boxStroke = make("UIStroke", {
		Color = C.line,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, box)
	-- Barra que crece desde el centro segun los caracteres escritos
	local bar = frame(boxItem, CONTENT_W / 2, 48, 0, 2, C.white)
	bar.AnchorPoint = CENTER
	bar.ZIndex = 3

	local action = frame(item(LEFT, 340, CONTENT_W, 48), CONTENT_W / 2, 24, CONTENT_W, 48, C.white)
	action.AnchorPoint = CENTER
	round(action, 12)
	local actionScale = make("UIScale", {}, action)
	local actionShine = shine(action, 226)
	local setAction = makeSwapText(action, { FontFace = BOLD, TextSize = 14 })
	setAction("Get key", C.dark)
	local actionButton = button(action)

	local function iconKey(parent)
		local icon = frame(parent, 24, 25, 20, 20, C.card)
		icon.BackgroundTransparency = 1
		icon.Rotation = -45
		local color = Color3.fromRGB(190, 190, 196)
		local ring = frame(icon, 0, 6, 8, 8, color)
		ring.BackgroundTransparency = 1
		round(ring, 4)
		make("UIStroke", { Color = color, Thickness = 2 }, ring)
		frame(icon, 9, 9, 11, 2, color)
		frame(icon, 14, 11, 2, 3, color)
		frame(icon, 18, 11, 2, 3, color)
		return icon
	end
	local function iconChat(parent)
		local icon = frame(parent, 26, 25, 32, 32, C.blurple)
		round(icon, 10)
		-- Une los pixeles iguales de cada fila en una sola tira
		for row, line in ipairs(DISCORD) do
			local col = 1
			while col <= #line do
				local code = string.sub(line, col, col)
				local last = col
				while string.sub(line, last + 1, last + 1) == code do
					last = last + 1
				end
				if code ~= "0" then
					local run = last - col + 1
					local below = DISCORD[row + 1]
					-- Las tiras interiores se solapan para que no se vean cortes
					local inner = code == "f" and below and string.sub(below, col, last) == string.rep("f", run)
					local strip = frame(icon, 4 + col, 7 + row, run, inner and 1.5 or 1, C.white)
					strip.BackgroundTransparency = 1 - tonumber(code, 16) / 15
				end
				col = last + 1
			end
		end
		local function newEye(x)
			local eye = frame(icon, x, 17.3, 4, 4.4, C.blurple)
			eye.AnchorPoint = CENTER
			eye.ZIndex = 2
			round(eye, 2)
			return eye
		end
		newEye(12.35)
		local eye = newEye(19.65)
		local winkToken = 0
		local function wink()
			winkToken = winkToken + 1
			local mine = winkToken
			tween(eye, 0.09, { Size = UDim2.fromOffset(5.2, 1.4) }, Style.Quad)
			task.delay(0.38, function()
				if winkToken == mine then
					tween(eye, 0.22, { Size = UDim2.fromOffset(4, 4.4) }, Style.Back)
				end
			end)
		end
		return icon, wink
	end

	local linkToken = 0
	local function linkTile(x, text, verb, link, makeIcon, accent)
		local tile = frame(item(x, 402, 156, 50), 0, 0, 156, 50, C.input)
		round(tile, 12)
		local stroke = make("UIStroke", { Color = C.line }, tile)
		local icon, wink = makeIcon(tile)
		icon.AnchorPoint = CENTER
		local restAngle = icon.Rotation
		local hoverScale = wink and 1 or 1.15
		local iconX = icon.Position.X.Offset
		local iconScale = make("UIScale", {}, icon)
		local function label(width, color, alignment)
			return make("TextLabel", {
				Position = UDim2.fromOffset(wink and 49 or 40, 0),
				Size = UDim2.fromOffset(width, 50),
				BackgroundTransparency = 1,
				FontFace = MEDIUM,
				TextSize = 13,
				TextColor3 = color,
				TextXAlignment = alignment,
			}, tile)
		end
		label(60, C.muted, Enum.TextXAlignment.Left).Text = text
		local verbLabel = label(wink and 94 or 103, C.white, Enum.TextXAlignment.Right)
		verbLabel.TextSize = 12
		verbLabel.Text = verb

		local hovering, popToken = false, 0
		local function pop()
			popToken = popToken + 1
			local mine = popToken
			emit(tile, 24, 25, accent, 8, 34, 0.55)
			task.spawn(function()
				tween(iconScale, 0.1, { Scale = 1.4 })
				for _, angle in ipairs({ -20, 16, -9 }) do
					tween(icon, 0.08, { Rotation = angle }, Style.Sine)
					task.wait(0.08)
					if popToken ~= mine then
						return
					end
				end
				tween(iconScale, 0.6, { Scale = hovering and hoverScale or 1 }, Style.Elastic)
				tween(icon, 0.4, { Rotation = hovering and 0 or restAngle }, Style.Back)
			end)
		end
		local function reveal()
			linkToken = linkToken + 1
			local mine = linkToken
			local hasLink = link ~= nil and link ~= ""
			if hasLink and copyText(link) then
				verbLabel.Text = "Copied"
				verbLabel.TextColor3 = C.greenText
			elseif hasLink then
				hintHolder.Visible = false
				linkBox.Visible = true
				linkBox.Text = link
				linkBox:CaptureFocus()
				linkBox.SelectionStart = 1
				linkBox.CursorPosition = #link + 1
				verbLabel.Text = "Ctrl+C"
				verbLabel.TextColor3 = C.greenText
			else
				verbLabel.Text = "Not set"
				verbLabel.TextColor3 = C.red
			end
			task.delay(4, function()
				if not gui.Parent then
					return
				end
				verbLabel.Text = verb
				verbLabel.TextColor3 = C.white
				if linkToken == mine then
					linkBox.Visible = false
					hintHolder.Visible = true
				end
			end)
		end

		local hit = button(tile)
		connect(hit.MouseButton1Down, function()
			tween(iconScale, 0.08, { Scale = 0.75 })
		end)
		connect(hit.MouseEnter, function()
			hovering = true
			tween(tile, 0.2, { BackgroundColor3 = C.hover })
			tween(stroke, 0.2, { Color = accent })
			tween(iconScale, 0.25, { Scale = hoverScale }, Style.Back)
			tween(icon, 0.3, { Rotation = 0, Position = UDim2.fromOffset(iconX, 23) }, Style.Back)
			if wink then
				wink()
			end
		end)
		connect(hit.MouseLeave, function()
			hovering = false
			tween(tile, 0.2, { BackgroundColor3 = C.input })
			tween(stroke, 0.2, { Color = C.line })
			tween(iconScale, 0.25, { Scale = 1 })
			tween(icon, 0.3, { Rotation = restAngle, Position = UDim2.fromOffset(iconX, 25) }, Style.Back)
		end)
		connect(hit.Activated, function()
			if ready and not closed then
				pop()
				reveal()
			end
		end)
		return reveal
	end
	local revealKeyLink = linkTile(LEFT, "Key page", "Copy", config.keyLink, iconKey, C.white)
	linkTile(LEFT + 168, "Discord", "Join", config.discordLink, iconChat, C.blurple)

	local closeItem = item(W - 42, 16, 26, 26)
	local crossBars = {}
	for _, angle in ipairs({ 45, -45 }) do
		local cross = frame(closeItem, 13, 13, 14, 2, C.muted)
		cross.AnchorPoint = CENTER
		cross.Rotation = angle
		table.insert(crossBars, cross)
	end
	local closeButton = button(closeItem)

	-- Animacion continua ---------------------------------------------------
	local check, shown, calm = 0, 0, 0
	local function render(dt)
		local t = os.clock()
		local step = math.min(dt, 1 / 30)
		check = check + ((busy and 1 or 0) - check) * (1 - math.exp(-dt * 8))
		if not busy and t - sweepAt > 4.4 then
			sweepAt = t
		end
		local sweep = (t - sweepAt) / 1.3 * 1.4 - 0.2
		local sinceError = t - errorAt
		-- El color recorre la estrella desde la punta hasta la estela
		local function moodAt(order)
			local e = sinceError - order * 0.35
			local red = clamp01(e / 0.18) * (1 - clamp01((e - 1) / 0.8))
			local green = clamp01((t - successAt - order * 0.35) / 0.18)
			return C.white:Lerp(C.red, red):Lerp(C.green, green), math.max(red, green)
		end
		local tintColor, tintMood = moodAt(0.5)
		tint.BackgroundColor3 = tintColor
		tint.BackgroundTransparency = 0.93 - 0.13 * tintMood
		-- La misma luz pasa por la estrella, el titulo y el boton
		local sinceSweep = t - sweepAt
		titleShine.Offset = Vector2.new(clamp01((sinceSweep - 0.45) / 0.8) * 2.4 - 1.2, 0)
		actionShine.Offset = Vector2.new(clamp01((sinceSweep - 0.7) / 0.9) * 2.4 - 1.2, 0)

		-- Brillo que comparten la estrella y los puntos del fondo
		local function glow(x, y)
			return 0.9 * gauss(((x - y + 176) / 352 - sweep) / 0.12)
		end

		calm = calm + ((ready and not closed and 1 or 0) - calm) * (1 - math.exp(-dt * 3))
		local bob = math.sin(t * 1.8) * 2.5 * calm
		local shake = 0
		if sinceError >= 0 and sinceError < 0.8 then
			shake = 7 * math.exp(-sinceError * 6)
		end
		for _, dot in ipairs(logo) do
			local age = t - openedAt - dot.delay
			if age > 0 then
				local color, mood = moodAt(dot.order)
				local flight = clamp01(age / FLIGHT)
				local x, y = dot.x, dot.y
				local leaving = t - launchAt - dot.order * 0.12
				if flight < 1 then
					-- Vuela en espiral hasta encajar
					local left = (1 - flight) ^ 3
					local angle = dot.angle + left * 1.6
					x = x + math.cos(angle) * dot.spread * left
					y = y + math.sin(angle) * dot.spread * left
				else
					if leaving > 0 then
						dot.vx = dot.vx - dot.kick * step
						dot.vy = dot.vy + dot.kick * 0.85 * step
					else
						dot.vx = dot.vx + (-150 * dot.ox - 13 * dot.vx) * step
						dot.vy = dot.vy + (-150 * dot.oy - 13 * dot.vy) * step
					end
					dot.ox = dot.ox + dot.vx * step
					dot.oy = dot.oy + dot.vy * step
					x = x + dot.ox + math.sin(dot.y * 0.16 + t * 45) * shake
					y = y + dot.oy + bob
					if dot.trail then
						-- La estela ondea, mas fuerte cuanto mas lejos de la estrella
						local sway = math.sin(dot.trail * 8 - t * 3) * dot.trail ^ 2 * 2.4 * calm
						x, y = x + sway * 0.65, y + sway * 0.76
					end
					dot.frame.Rotation = math.clamp(dot.ox * 2, -180, 180)
				end
				-- Final con key correcta: tiembla, toma aire e implosiona
				local nova = t - novaAt
				local novaFade = 1
				if nova > 0 then
					local charge = clamp01(nova / 0.35)
					local far = math.sqrt(x * x + y * y)
					-- Lo mas lejano cae primero, asi la estela es tragada por la estrella
					local wait = 0.35 + (1 - clamp01(far / 125)) * 0.22
					local pull = clamp01((nova - wait) / 0.45) ^ 3
					local radius = far * (1 + 0.1 * math.sin(charge * math.pi / 2)) * (1 - pull)
					local angle = math.atan2(y, x) + pull * 2.2
					local tremble = 1.4 * charge * (1 - pull)
					x = math.cos(angle) * radius + math.sin(t * 70 + dot.y) * tremble
					y = math.sin(angle) * radius + math.cos(t * 64 + dot.x) * tremble
					novaFade = 1 - clamp01((pull - 0.92) / 0.08)
				end

				local distance = math.sqrt(dot.x * dot.x + dot.y * dot.y)
				local wave = 0.5 + 0.5 * math.sin(2 * math.pi * (distance / 170 - t * 1.05))
				local g = glow(dot.x, dot.y) * (1 - check) + check * wave * 0.75
				g = g + 1.3 * gauss((age - FLIGHT) / 0.1) -- destello al encajar
				local size = dot.size
				local alpha = 0.4 + 0.56 * dot.tone
				if dot.trail then
					local flow = 0.5 + 0.5 * math.sin(2 * math.pi * (dot.trail * 1.3 - t * 0.45))
					alpha = alpha * (0.74 + 0.34 * flow * flow)
					size = size + flow * 0.3
				end
				alpha = alpha * (1 - check * 0.72 * (1 - wave))
				size = size * (1 - check * 0.3 * (1 - wave))
				size = math.min(size + g * 0.7, 5.1)
				alpha = math.min(1, alpha + g * 0.4 + mood * 0.2)
				alpha = alpha * clamp01(age / 0.15) * (1 - clamp01(leaving / 0.5)) * novaFade

				dot.frame.Position = UDim2.fromOffset(100 + x, 100 + y)
				dot.frame.Size = UDim2.fromOffset(size, size)
				dot.frame.BackgroundColor3 = color
				dot.frame.BackgroundTransparency = 1 - alpha
			end
		end
		if card.Visible then
			for _, dot in ipairs(background) do
				local color, mood = moodAt((dot.x - dot.y + 176) / 352)
				local born = clamp01((t - popAt - dot.distance / 500) / 0.25)
				local wave = 0.5 + 0.5 * math.sin(2 * math.pi * (dot.distance / 170 - t * 1.05))
				local g = glow(dot.x, dot.y) * (1 - check) + check * wave * 0.5
				local size = math.min(1.4 + g * 3, 6)
				local alpha = 0.2 * (1 - 0.6 * clamp01(dot.distance / 200)) + g * 0.4
				dot.frame.Size = UDim2.fromOffset(size, size)
				dot.frame.BackgroundColor3 = color
				dot.frame.BackgroundTransparency = 1 - math.min(1, alpha) * born
			end
		end

		local length = utf8.len(box.Text) or #box.Text
		local target = done and 1 or math.min(1, length / keyLength)
		shown = shown + (target - shown) * (1 - math.exp(-dt * 12))
		local width = shown * BAR_W * (1 - check) + 80 * check
		bar.Visible = width >= 1
		bar.Size = UDim2.fromOffset(width, 2)
		bar.Position = UDim2.fromOffset(CONTENT_W / 2 + math.sin(t * 6) * 110 * check, 48)
	end

	local function restStroke()
		tween(boxStroke, 0.2, {
			Color = box:IsFocused() and C.focus or C.line,
		})
	end
	local function refreshAction()
		if not busy and not done then
			setAction(box.Text == "" and "Get key" or "Unlock", C.dark)
		end
	end
	local function cleanup()
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
	end

	-- Cierre ---------------------------------------------------------------
	local function close()
		if closed then
			return
		end
		closed = true
		-- 1) El contenido cae de abajo hacia arriba
		local leaving = {}
		for i, holder in ipairs(items) do
			table.insert(leaving, {
				holder = holder,
				x = holder.Position.X.Offset,
				y = holder.Position.Y.Offset,
				fade = makeFader(holder),
				delay = (#items - i) * 0.03,
			})
		end
		local started = os.clock()
		local elapsed = 0
		local total = (#items - 1) * 0.03 + 0.22
		while elapsed < total do
			task.wait()
			elapsed = os.clock() - started
			for _, entry in ipairs(leaving) do
				local eased = clamp01((elapsed - entry.delay) / 0.22) ^ 3
				entry.fade(1 - eased)
				entry.holder.Position = UDim2.fromOffset(entry.x, entry.y + 24 * eased)
			end
		end
		-- 2) La estrella absorbe el hub
		tween(starLayer, 0.4, { Position = UDim2.fromOffset(W / 2, H / 2) })
		tween(starScale, 0.4, { Scale = 1.4 }, Style.Back)
		if done then
			-- Aunque el hub se haya arrastrado, el final ocurre en el centro de la pantalla
			tween(root, 0.45, { Position = UDim2.fromScale(0.5, 0.5) })
		end
		tween(cardScale, 0.32, { Scale = 0.05 }, Style.Back, Enum.EasingDirection.In)
		task.wait(0.32)
		card.Visible = false
		if done then
			-- 3a) Key correcta: la estrella implosiona y desaparece
			task.wait(0.1)
			novaAt = os.clock()
			task.wait(0.85)
			tween(dim, 0.45, { BackgroundTransparency = 1 })
			task.wait(0.45)
		else
			-- 3b) Cierre con la X: sale disparada como estrella fugaz
			task.wait(0.35)
			launchAt = os.clock()
			tween(dim, 0.6, { BackgroundTransparency = 1 })
			task.wait(0.7)
		end
		cleanup()
		gui:Destroy()
		if config.onClosed then
			config.onClosed()
		end
	end

	-- Verificacion ---------------------------------------------------------
	local function submit()
		if busy or done or closed or not ready then
			return
		end
		local key = string.match(box.Text, "^%s*(.-)%s*$") or ""
		if key == "" then
			revealKeyLink()
			return
		end
		busy = true
		errorAt = math.huge
		box.TextEditable = false
		box:ReleaseFocus()
		restStroke()
		setAction("Checking", Color3.fromRGB(165, 165, 171))
		tween(action, 0.2, { BackgroundColor3 = C.busy })
		setHint("Checking your key.", C.muted)

		local started = os.clock()
		local ran, accepted, message = pcall(config.onVerify, key)
		task.wait(math.max(0, 0.9 - (os.clock() - started)))
		busy = false
		if closed then
			return
		end
		if not ran then
			warn("[StelaPanel] onVerify failed:", accepted)
			accepted, message = false, "Could not check the key. Try again."
		end

		if accepted == true then
			done = true
			successAt = os.clock()
			emit(root, W / 2, STAR_Y, C.green, 18, 190, 0.7)
			setAction("Unlocked", C.dark)
			tween(action, 0.2, { BackgroundColor3 = C.green })
			setHint(message or "Key accepted.", C.greenText)
			task.wait(1.2)
			close()
			if config.onUnlocked then
				config.onUnlocked()
			end
			return
		end

		errorAt = os.clock()
		box.TextEditable = true
		refreshAction()
		tween(action, 0.2, { BackgroundColor3 = C.white })
		setHint(message or "The provided key is invalid.", C.red)
		restStroke()
		for _, offset in ipairs({ 7, -6, 4, -2, 0 }) do
			tween(boxItem, 0.07, { Position = UDim2.fromOffset(LEFT + offset, 276) }, Style.Sine)
			task.wait(0.07)
		end
	end

	-- Entrada --------------------------------------------------------------
	connect(box:GetPropertyChangedSignal("Text"), function()
		if #box.Text > MAX_KEY then
			box.Text = string.sub(box.Text, 1, MAX_KEY)
			return
		end
		refreshAction()
	end)
	connect(box.Focused, restStroke)
	connect(box.FocusLost, function(enterPressed)
		restStroke()
		if enterPressed then
			submit()
		end
	end)
	connect(actionButton.Activated, submit)
	connect(actionButton.MouseEnter, function()
		tween(actionScale, 0.15, { Scale = 1.015 })
	end)
	connect(actionButton.MouseLeave, function()
		tween(actionScale, 0.15, { Scale = 1 })
	end)
	connect(actionButton.MouseButton1Down, function()
		tween(actionScale, 0.1, { Scale = 0.96 })
	end)
	connect(actionButton.MouseButton1Up, function()
		tween(actionScale, 0.3, { Scale = 1 }, Style.Back)
	end)
	connect(closeButton.Activated, function()
		if ready and not done then
			close()
		end
	end)
	local function paintCross(color)
		return function()
			for _, cross in ipairs(crossBars) do
				tween(cross, 0.15, { BackgroundColor3 = color })
			end
		end
	end
	connect(closeButton.MouseEnter, paintCross(C.white))
	connect(closeButton.MouseLeave, paintCross(C.muted))

	local function isPress(input)
		return input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
	end
	local function toStar(input)
		local offset = Vector2.new(input.Position.X, input.Position.Y) - hero.AbsolutePosition
		return offset / fitScale.Scale - Vector2.new(W / 2, STAR_Y)
	end
	local dragInput, dragFrom, rootFrom = nil, nil, nil
	connect(hero.InputBegan, function(input)
		if isPress(input) and ready and not closed then
			local at = toStar(input)
			dragInput, dragFrom, rootFrom = input, input.Position, root.Position
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if not dragInput or closed then
			return
		end
		local isMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement
		if isMouse or input == dragInput then
			local delta = input.Position - dragFrom
			root.Position = rootFrom + UDim2.fromOffset(delta.X, delta.Y)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragInput = nil
		end
	end)

	-- Apertura -------------------------------------------------------------
	local openers = {}
	for _, holder in ipairs(items) do
		local fade = makeFader(holder)
		fade(0)
		table.insert(openers, {
			holder = holder,
			x = holder.Position.X.Offset,
			y = holder.Position.Y.Offset,
			fade = fade,
		})
	end
	gui.Parent = playerGui
	fit()
	openedAt = os.clock()
	connect(RunService.PreRender, render)
	connect(gui.Destroying, cleanup)
	tween(dim, 0.6, { BackgroundTransparency = 0.35 })
	tween(starScale, introTime - 0.2, { Scale = 1.6 }, Style.Sine)

	task.spawn(function()
		-- 1) La estrella se arma pieza por pieza y se encoge para coger impulso
		task.wait(introTime - 0.18)
		tween(starScale, 0.18, { Scale = 1.2 }, Style.Quad, Enum.EasingDirection.In)
		task.wait(0.18)
		if closed or not gui.Parent then
			return
		end
		-- 2) PUM: destello, onda y el hub sale de la estrella
		popAt = os.clock()
		flash.BackgroundTransparency = 0.8
		tween(flash, 0.45, { BackgroundTransparency = 1 })
		emit(root, W / 2, H / 2, C.white, 26, 360, 0.8)
		card.Visible = true
		tween(cardScale, 0.55, { Scale = 1 }, Style.Back)
		tween(starScale, 0.6, { Scale = 1 }, Style.Back)
		tween(starLayer, 0.6, { Position = UDim2.fromOffset(W / 2, STAR_Y) }, Style.Back)
		task.wait(0.18)
		-- 3) El contenido sube uno a uno
		local started = os.clock()
		local elapsed = 0
		local total = (#openers - 1) * 0.06 + 0.45
		while elapsed < total and not closed do
			task.wait()
			elapsed = os.clock() - started
			for i, opener in ipairs(openers) do
				local progress = clamp01((elapsed - (i - 1) * 0.06) / 0.45)
				local back = 1 + 2.4 * (progress - 1) ^ 3 + 1.4 * (progress - 1) ^ 2
				opener.fade(1 - (1 - progress) ^ 3)
				opener.holder.Position = UDim2.fromOffset(opener.x, opener.y + 30 * (1 - back))
			end
		end
		sweepAt = os.clock()
		ready = true
		-- Key recordada: se escribe y se comprueba sola
		if config.savedKey then
			box.Text = config.savedKey
			task.wait(0.4)
			submit()
		end
	end)

	return { close = close }
end

---------------------------------------------------------------------
-- 4) JUEGO, HWID, MEMORIA E INICIO
---------------------------------------------------------------------
local HttpService = game:GetService("HttpService")
local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("StelaPanel") then
	return -- el panel ya esta abierto
end

-- Juego: primero el PlaceId exacto, despues el universo completo
local currentGame = GAMES[game.PlaceId] or GAMES[game.GameId]

-- HWID: identificador de este PC, o nil si el entorno no lo permite
local function readHwid()
	if type(gethwid) == "function" then
		local ok, id = pcall(gethwid)
		if ok and type(id) == "string" and id ~= "" then
			return id
		end
	end
	local ok, id = pcall(function()
		return game:GetService("RbxAnalyticsService"):GetClientId()
	end)
	if ok and type(id) == "string" and id ~= "" then
		return id
	end
	return nil
end
local hwid = readHwid()

-- Memoria: un archivo si se puede; si no, solo dura esta partida
local MEMORY_FILE = "StelaKey.json"
local hasFiles = type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"

local function writeMemory(text)
	if hasFiles then
		local ok, err = pcall(writefile, MEMORY_FILE, text)
		if not ok then
			warn("[Stela] No se pudo guardar la key: " .. tostring(err))
		end
	else
		_G.StelaMemory = text
	end
end

local function saveKey(key)
	if REMEMBER_KEY then
		writeMemory(HttpService:JSONEncode({ key = key, hwid = hwid or "" }))
	end
end

local function loadKey()
	if not REMEMBER_KEY then
		return nil
	end
	local text = _G.StelaMemory
	if hasFiles then
		local ok, content = pcall(function()
			return isfile(MEMORY_FILE) and readfile(MEMORY_FILE) or nil
		end)
		text = ok and content or nil
	end
	if type(text) ~= "string" or text == "" then
		return nil
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(text)
	end)
	-- Si el archivo viene de otro PC, no sirve
	if ok and type(data) == "table" and type(data.key) == "string" and data.hwid == (hwid or "") then
		return data.key
	end
	return nil
end

local function checkKey(key)
	if #key ~= KEY_LENGTH or string.find(key, "%W") then
		return false, "The provided key is in an invalid format."
	end
	local owner = VALID_KEYS[key]
	if not owner then
		return false, "The provided key is invalid."
	end
	if type(owner) == "string" then
		if not hwid then
			return false, "Could not read your device ID."
		end
		if string.lower(owner) ~= string.lower(hwid) then
			print("[Stela] HWID de este PC: " .. hwid)
			if copyText(hwid) then
				return false, "Key locked to another device. HWID copied."
			end
			return false, "Key locked to another device."
		end
	end
	return true, "Key accepted. Loading " .. (currentGame and currentGame.name or "Stela") .. "."
end

local lastAttempt = -math.huge
local savedKey = loadKey()
local function verifyKey(key)
	local now = os.clock()
	if now - lastAttempt < COOLDOWN then
		return false, "Too many attempts. Wait a moment."
	end
	lastAttempt = now
	local ok, message = checkKey(key)
	if ok then
		saveKey(key)
	elseif key == savedKey then
		savedKey = nil
		writeMemory("") -- la key recordada ya no vale
	end
	return ok, message
end

local function runGame()
	local ok, err = xpcall(currentGame and currentGame.run or runUniversal, debug.traceback)
	if not ok then
		warn("[Stela] Error en tu script: " .. tostring(err))
	end
end

if SKIP_PANEL and savedKey and checkKey(savedKey) then
	runGame()
	return
end

StelaPanel.open(playerGui, {
	hint = currentGame and (currentGame.name .. " detected. Paste your key.") or "Paste your key to continue.",
	keyLink = KEY_PAGE_LINK,
	discordLink = DISCORD_LINK,
	savedKey = savedKey,
	onVerify = verifyKey,
	keyLength = KEY_LENGTH,
	introTime = INTRO_TIME,
	onUnlocked = runGame,
})
