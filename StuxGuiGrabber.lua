-- Stux GUI Grabber
-- Copies any GUI of the game as a Lua script (Instance.new + properties).
-- Pick a GUI from the list or tap an element on screen, then Copy or Save.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local cloneref = cloneref or function(o) return o end
local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

-- Executor functions (each one is optional)
local writefile_ = writefile
local makefolder_ = makefolder
local isfolder_ = isfolder
local setclipboard_ = setclipboard or toclipboard
local gethui_ = gethui

local OUT_DIR = "StuxGuiGrabber"
local OUT_FILES = OUT_DIR .. "/output"

-- GUIs that belong to Stux (never listed or grabbed)
local ignored = {}

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/kryon67/Stux/refs/heads/main/StuxLib.lua"))()
local Theme = Library.Theme

local before = {}
local function listRoots()
	local roots = { PlayerGui, CoreGui }
	if gethui_ then pcall(function() table.insert(roots, gethui_()) end) end
	return roots
end
for _, r in ipairs(listRoots()) do
	pcall(function() for _, g in ipairs(r:GetChildren()) do before[g] = true end end)
end

local Window = Library:CreateWindow({
	Title = "Stux GUI Grabber",
	Version = "v1.0",
	Subtitle = "Copy any GUI as a script",
	ShowButton = true,
	ConfigFile = "StuxGuiGrabber_Config.json",
	NotifyPosition = "BottomRight",
})

-- Every GUI created while the window opened belongs to Stux: never list it
for _, r in ipairs(listRoots()) do
	pcall(function()
		for _, g in ipairs(r:GetChildren()) do
			if not before[g] then ignored[g] = true end
		end
	end)
end

local function notify(title, text, kind)
	pcall(function() Window:Notify({ Title = title, Content = text, Type = kind or "info", Duration = 4 }) end)
end

---------------------------------------------------------------------
-- Property tables (class -> base + own properties)
---------------------------------------------------------------------
local TEXT_PROPS = { "Font", "LineHeight", "MaxVisibleGraphemes", "RichText", "Text", "TextColor3",
	"TextScaled", "TextSize", "TextStrokeColor3", "TextStrokeTransparency", "TextTransparency",
	"TextTruncate", "TextWrapped", "TextXAlignment", "TextYAlignment" }
local IMAGE_PROPS = { "Image", "ImageColor3", "ImageRectOffset", "ImageRectSize", "ImageTransparency",
	"ResampleMode", "ScaleType", "SliceCenter", "SliceScale", "TileSize" }

local CLASSES = {
	Instance = { props = {} },
	LayerCollector = { base = "Instance", props = { "Enabled", "ResetOnSpawn", "DisplayOrder", "IgnoreGuiInset", "ZIndexBehavior" } },
	ScreenGui = { base = "LayerCollector", props = {} },
	BillboardGui = { base = "LayerCollector", props = { "Active", "Adornee", "AlwaysOnTop", "Brightness", "ClipsDescendants",
		"DistanceLowerLimit", "DistanceUpperLimit", "ExtentsOffset", "LightInfluence", "MaxDistance", "Size", "SizeOffset", "StudsOffset" } },
	SurfaceGui = { base = "LayerCollector", props = { "Active", "Adornee", "AlwaysOnTop", "Brightness", "CanvasSize",
		"ClipsDescendants", "Face", "LightInfluence", "MaxDistance", "PixelsPerStud", "SizingMode", "ZOffset" } },
	GuiObject = { base = "Instance", props = { "Active", "AnchorPoint", "AutomaticSize", "BackgroundColor3",
		"BackgroundTransparency", "BorderColor3", "BorderMode", "BorderSizePixel", "ClipsDescendants", "Interactable",
		"LayoutOrder", "Position", "Rotation", "Selectable", "Size", "SizeConstraint", "Visible", "ZIndex" } },
	GuiButton = { base = "GuiObject", props = { "AutoButtonColor", "Modal", "Selected", "Style" } },
	Frame = { base = "GuiObject", props = { "Style" } },
	CanvasGroup = { base = "GuiObject", props = { "GroupColor3", "GroupTransparency" } },
	ScrollingFrame = { base = "GuiObject", props = { "AutomaticCanvasSize", "BottomImage", "CanvasPosition", "CanvasSize",
		"ElasticBehavior", "HorizontalScrollBarInset", "MidImage", "ScrollBarImageColor3", "ScrollBarImageTransparency",
		"ScrollBarThickness", "ScrollingDirection", "ScrollingEnabled", "TopImage", "VerticalScrollBarInset",
		"VerticalScrollBarPosition" } },
	ViewportFrame = { base = "GuiObject", props = { "Ambient", "ImageColor3", "ImageTransparency", "LightColor", "LightDirection" } },
	VideoFrame = { base = "GuiObject", props = { "Looped", "Playing", "TimePosition", "Video", "Volume" } },
	TextLabel = { base = "GuiObject", props = TEXT_PROPS },
	TextButton = { base = "GuiButton", props = TEXT_PROPS },
	TextBox = { base = "GuiObject", props = { "ClearTextOnFocus", "MultiLine", "PlaceholderColor3", "PlaceholderText",
		"ShowNativeInput", "TextEditable", table.unpack(TEXT_PROPS) } },
	ImageLabel = { base = "GuiObject", props = IMAGE_PROPS },
	ImageButton = { base = "GuiButton", props = { "HoverImage", "PressedImage", table.unpack(IMAGE_PROPS) } },
	UICorner = { base = "Instance", props = { "CornerRadius" } },
	UIPadding = { base = "Instance", props = { "PaddingBottom", "PaddingLeft", "PaddingRight", "PaddingTop" } },
	UIScale = { base = "Instance", props = { "Scale" } },
	UIStroke = { base = "Instance", props = { "ApplyStrokeMode", "Color", "Enabled", "LineJoinMode", "Thickness", "Transparency" } },
	UIGradient = { base = "Instance", props = { "Color", "Enabled", "Offset", "Rotation", "Transparency" } },
	UIFlexItem = { base = "Instance", props = { "FlexMode", "GrowRatio", "ItemLineAlignment", "ShrinkRatio" } },
	UIListLayout = { base = "Instance", props = { "FillDirection", "HorizontalAlignment", "HorizontalFlex", "ItemLineAlignment",
		"Padding", "SortOrder", "VerticalAlignment", "VerticalFlex", "Wraps" } },
	UIGridLayout = { base = "Instance", props = { "CellPadding", "CellSize", "FillDirection", "FillDirectionMaxCells",
		"HorizontalAlignment", "SortOrder", "StartCorner", "VerticalAlignment" } },
	UITableLayout = { base = "Instance", props = { "FillDirection", "FillEmptySpaceColumns", "FillEmptySpaceRows",
		"HorizontalAlignment", "MajorAxis", "Padding", "SortOrder", "VerticalAlignment" } },
	UIPageLayout = { base = "Instance", props = { "Animated", "Circular", "EasingDirection", "EasingStyle", "FillDirection",
		"GamepadInputEnabled", "HorizontalAlignment", "Padding", "ScrollWheelInputEnabled", "SortOrder",
		"TouchInputEnabled", "TweenTime", "VerticalAlignment" } },
	UIAspectRatioConstraint = { base = "Instance", props = { "AspectRatio", "AspectType", "DominantAxis" } },
	UISizeConstraint = { base = "Instance", props = { "MaxSize", "MinSize" } },
	UITextSizeConstraint = { base = "Instance", props = { "MaxTextSize", "MinTextSize" } },
	Folder = { base = "Instance", props = {} },
	Configuration = { base = "Instance", props = {} },
	StringValue = { base = "Instance", props = { "Value" } },
	IntValue = { base = "Instance", props = { "Value" } },
	NumberValue = { base = "Instance", props = { "Value" } },
	BoolValue = { base = "Instance", props = { "Value" } },
	ObjectValue = { base = "Instance", props = { "Value" } },
	Color3Value = { base = "Instance", props = { "Value" } },
	Vector3Value = { base = "Instance", props = { "Value" } },
	CFrameValue = { base = "Instance", props = { "Value" } },
	BrickColorValue = { base = "Instance", props = { "Value" } },
}

-- Full property list of a class (own properties plus every base class)
local propCache = {}
local function propsOf(class)
	if propCache[class] then return propCache[class] end
	local out, seen = {}, {}
	local c = CLASSES[class]
	local chain = {}
	while c do
		table.insert(chain, 1, c)
		c = c.base and CLASSES[c.base]
	end
	for _, link in ipairs(chain) do
		for _, p in ipairs(link.props) do
			if not seen[p] then seen[p] = true table.insert(out, p) end
		end
	end
	propCache[class] = out
	return out
end

---------------------------------------------------------------------
-- Value -> Lua source
---------------------------------------------------------------------
local function num(n)
	if n ~= n then return "0/0" end
	if n == math.huge then return "math.huge" end
	if n == -math.huge then return "-math.huge" end
	if n % 1 == 0 and math.abs(n) < 1e15 then return string.format("%d", n) end
	for _, f in ipairs({ "%.4g", "%.7g", "%.10g", "%.17g" }) do
		local s = string.format(f, n)
		if tonumber(s) == n then return s end
	end
	return string.format("%.17g", n)
end

local ESC = { ["\\"] = "\\\\", ["\""] = "\\\"", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }
local function str(s)
	return "\"" .. s:gsub("[%c\\\"]", function(c) return ESC[c] or string.format("\\%d", string.byte(c)) end) .. "\""
end

local function color(c)
	local r, g, b = c.R * 255, c.G * 255, c.B * 255
	local rr, gg, bb = math.floor(r + 0.5), math.floor(g + 0.5), math.floor(b + 0.5)
	if math.abs(r - rr) < 0.001 and math.abs(g - gg) < 0.001 and math.abs(b - bb) < 0.001 then
		return string.format("Color3.fromRGB(%d, %d, %d)", rr, gg, bb)
	end
	return string.format("Color3.new(%s, %s, %s)", num(c.R), num(c.G), num(c.B))
end

-- game path of an instance outside the grabbed tree (nil when it has no path)
local function pathOf(inst)
	if inst == game then return "game" end
	if inst == workspace then return "workspace" end
	local chain, cur = {}, inst
	while cur and cur ~= game do
		table.insert(chain, 1, cur)
		cur = cur.Parent
	end
	if cur ~= game or #chain == 0 then return nil end
	local s, from
	if chain[1] == Players and chain[2] == LP then
		s, from = "game:GetService(\"Players\").LocalPlayer", 3
	else
		s, from = string.format("game:GetService(%s)", str(chain[1].ClassName)), 2
	end
	for i = from, #chain do
		s ..= string.format(":FindFirstChild(%s)", str(chain[i].Name))
	end
	return s
end

local function value(v, refName)
	local t = typeof(v)
	if t == "string" then return str(v) end
	if t == "number" then return num(v) end
	if t == "boolean" then return tostring(v) end
	if t == "nil" then return "nil" end
	if t == "EnumItem" then return "Enum." .. tostring(v.EnumType) .. "." .. v.Name end
	if t == "Color3" then return color(v) end
	if t == "UDim" then return string.format("UDim.new(%s, %s)", num(v.Scale), num(v.Offset)) end
	if t == "UDim2" then
		return string.format("UDim2.new(%s, %s, %s, %s)", num(v.X.Scale), num(v.X.Offset), num(v.Y.Scale), num(v.Y.Offset))
	end
	if t == "Vector2" then return string.format("Vector2.new(%s, %s)", num(v.X), num(v.Y)) end
	if t == "Vector3" then return string.format("Vector3.new(%s, %s, %s)", num(v.X), num(v.Y), num(v.Z)) end
	if t == "Rect" then
		return string.format("Rect.new(%s, %s, %s, %s)", num(v.Min.X), num(v.Min.Y), num(v.Max.X), num(v.Max.Y))
	end
	if t == "NumberRange" then return string.format("NumberRange.new(%s, %s)", num(v.Min), num(v.Max)) end
	if t == "BrickColor" then return string.format("BrickColor.new(%s)", str(v.Name)) end
	if t == "CFrame" then
		local parts = { v:GetComponents() }
		for i, n in ipairs(parts) do parts[i] = num(n) end
		return "CFrame.new(" .. table.concat(parts, ", ") .. ")"
	end
	if t == "Font" then
		return string.format("Font.new(%s, Enum.FontWeight.%s, Enum.FontStyle.%s)", str(v.Family), v.Weight.Name, v.Style.Name)
	end
	if t == "ColorSequence" then
		local k = {}
		for _, p in ipairs(v.Keypoints) do
			k[#k + 1] = string.format("ColorSequenceKeypoint.new(%s, %s)", num(p.Time), color(p.Value))
		end
		return "ColorSequence.new({" .. table.concat(k, ", ") .. "})"
	end
	if t == "NumberSequence" then
		local k = {}
		for _, p in ipairs(v.Keypoints) do
			k[#k + 1] = string.format("NumberSequenceKeypoint.new(%s, %s, %s)", num(p.Time), num(p.Value), num(p.Envelope))
		end
		return "NumberSequence.new({" .. table.concat(k, ", ") .. "})"
	end
	if t == "Instance" then
		local name = refName and refName(v)
		if name then return name end
		return pathOf(v) or ("nil --[[ " .. v.ClassName .. " outside tree ]]")
	end
	return "nil --[[ unsupported " .. t .. " ]]"
end

---------------------------------------------------------------------
-- Tree walk + code generation
---------------------------------------------------------------------
local RESERVED = {}
for w in ("and break do else elseif end false for function if in local nil not or repeat return then true until while continue export type game workspace script self _G shared Enum Instance Color3 UDim UDim2 Vector2 Vector3"):gmatch("%S+") do
	RESERVED[w] = true
end

local function varName(raw, used)
	local n = raw:gsub("[^%w_]", "")
	if n == "" then n = "Object" end
	if n:match("^%d") then n = "_" .. n end
	if RESERVED[n] then n ..= "_" end
	n = n:sub(1, 48)
	local base, i = n, 1
	while used[n] do
		i += 1
		n = base .. "_" .. i
	end
	used[n] = true
	return n
end

local LOCAL_LIMIT = 170 -- above this the script uses a table (Luau local limit is 200)
local defaults = {}
local function defaultOf(class)
	local d = defaults[class]
	if d ~= nil then return d or nil end
	local ok, inst = pcall(Instance.new, class)
	defaults[class] = ok and inst or false
	return ok and inst or nil
end

local function isGuiLike(i)
	if i:IsA("GuiObject") or i:IsA("LayerCollector") then return true end
	local ok, r = pcall(function() return i:IsA("UIBase") end)
	return ok and r
end

-- Collect root + descendants (yields now and then so the game never freezes)
local function collect(root, includeNonGui, onTick)
	local list, skipped = {}, 0
	local nextYield = os.clock() + 0.01
	local function visit(inst)
		if os.clock() > nextYield then
			task.wait()
			nextYield = os.clock() + 0.01
			if onTick then onTick(#list) end
		end
		local ok, class = pcall(function() return inst.ClassName end)
		if not ok then skipped += 1 return end
		if inst ~= root then
			if not includeNonGui and not isGuiLike(inst) then skipped += 1 return end
			if not defaultOf(class) then skipped += 1 return end
		end
		list[#list + 1] = inst
		local okc, kids = pcall(function() return inst:GetChildren() end)
		if okc then for _, k in ipairs(kids) do visit(k) end end
	end
	visit(root)
	return list, skipped
end

local MOUNT = {
	PlayerGui = "game:GetService(\"Players\").LocalPlayer:WaitForChild(\"PlayerGui\")",
	CoreGui = "game:GetService(\"CoreGui\")",
	gethui = "(gethui and gethui() or game:GetService(\"CoreGui\"))",
}

local function generate(root, opt, onProgress)
	local started = os.clock()
	local comments = opt.comments and not opt.minify
	local list, skipped = collect(root, opt.nonGui, function(n) if onProgress then onProgress("Reading", n, 0) end end)
	local total = #list
	local useLocals = total <= LOCAL_LIMIT
	local names, used = {}, {}
	for i, inst in ipairs(list) do
		if opt.minify then
			names[inst] = "v" .. i
			used["v" .. i] = true
		else
			names[inst] = varName(inst.Name ~= "" and inst.Name or inst.ClassName, used)
		end
	end
	local function ref(inst)
		local n = names[inst]
		if not n then return nil end
		return useLocals and n or ("G." .. n)
	end

	local out, deferred = {}, {}
	local function add(s) out[#out + 1] = s end
	local function gap() if not opt.minify then out[#out + 1] = "" end end
	local stats = { instances = total, properties = 0, attributes = 0, skipped = skipped }

	if comments then
		add("--[[")
		add(string.format("    %s  (%s)", root.Name, root.ClassName))
		add(string.format("    Grabbed with Stux GUI Grabber on %s", os.date("%Y-%m-%d %H:%M:%S")))
		add(string.format("    %d instance%s%s", total, total == 1 and "" or "s", skipped > 0 and (", " .. skipped .. " skipped") or ""))
		add("]]")
		add("")
	end
	if not useLocals then
		add("local G = {}")
		gap()
	end

	local needHost = not root:IsA("LayerCollector")
	local nextYield = os.clock() + 0.01
	local decl = useLocals and "local " or ""

	for i, inst in ipairs(list) do
		if os.clock() > nextYield then
			task.wait()
			nextYield = os.clock() + 0.01
			if onProgress then onProgress("Writing", i, total) end
		end
		local class = inst.ClassName
		local v = ref(inst)
		if comments then add(string.format("-- %s (%s)", names[inst], class)) end
		add(string.format("%s%s = Instance.new(%s)", decl, v, str(class)))
		local def = defaultOf(class)
		if inst.Name ~= class then
			add(string.format("%s.Name = %s", v, str(inst.Name)))
			stats.properties += 1
		end
		-- Font: a custom FontFace shows up as Font.Unknown
		local customFont = false
		if def then
			local okA, a = pcall(function() return inst.Font end)
			customFont = okA and a == Enum.Font.Unknown
		end
		for _, p in ipairs(propsOf(class)) do
			if not (p == "Font" and customFont) then
				local ok1, cur = pcall(function() return inst[p] end)
				local ok2, base = pcall(function() return def and def[p] end)
				if ok1 and ok2 and cur ~= base then
					if typeof(cur) == "Instance" and names[cur] then
						deferred[#deferred + 1] = string.format("%s.%s = %s", v, p, ref(cur))
					else
						add(string.format("%s.%s = %s", v, p, value(cur, ref)))
					end
					stats.properties += 1
				end
			end
		end
		if customFont then
			local ok, face = pcall(function() return inst.FontFace end)
			if ok then
				add(string.format("%s.FontFace = %s", v, value(face)))
				stats.properties += 1
			end
		end
		if opt.attributes then
			local ok, attrs = pcall(function() return inst:GetAttributes() end)
			if ok and attrs then
				local keys = {}
				for k in pairs(attrs) do keys[#keys + 1] = k end
				table.sort(keys)
				for _, k in ipairs(keys) do
					add(string.format("%s:SetAttribute(%s, %s)", v, str(k), value(attrs[k], ref)))
					stats.attributes += 1
				end
			end
		end
		if inst == root then
			if needHost then
				gap()
				add("local _host = Instance.new(\"ScreenGui\")")
				add("_host.Name = " .. str(root.Name .. "_Host"))
				add("_host.ResetOnSpawn = false")
				add("_host.ZIndexBehavior = Enum.ZIndexBehavior.Sibling")
				add(string.format("%s.Parent = _host", v))
			end
		else
			add(string.format("%s.Parent = %s", v, ref(inst.Parent)))
		end
		gap()
	end

	if #deferred > 0 then
		if comments then add("-- references between instances") end
		for _, line in ipairs(deferred) do add(line) end
		gap()
	end
	if comments then add("-- mount") end
	local target = MOUNT[opt.mount] or MOUNT.PlayerGui
	if needHost then
		add("_host.Parent = " .. target)
	else
		add(string.format("%s.Parent = %s", ref(root), target))
	end
	gap()
	add("return " .. (needHost and "_host" or ref(root)))

	local code = table.concat(out, "\n")
	if opt.minify then code = code:gsub("\n\n+", "\n") end
	stats.elapsed = os.clock() - started
	stats.bytes = #code
	return code, stats
end

---------------------------------------------------------------------
-- Scan, highlight, picker
---------------------------------------------------------------------
local function descendantCount(inst)
	local ok, n = pcall(function() return #inst:GetDescendants() end)
	return ok and n or 0
end

local function isOwn(g)
	local ok, order = pcall(function() return g.DisplayOrder end)
	return ok and order >= 2000000
end

local scanOpt = { core = true, starter = true }
local function scanGuis()
	local found, seen = {}, {}
	local function from(root, label)
		if not root then return end
		local ok, kids = pcall(function() return root:GetChildren() end)
		if not ok then return end
		for _, g in ipairs(kids) do
			local okc, isLayer = pcall(function() return g:IsA("LayerCollector") end)
			if okc and isLayer and not seen[g] and not ignored[g] and not isOwn(g) then
				seen[g] = true
				found[#found + 1] = { gui = g, name = g.Name, class = g.ClassName, source = label, count = descendantCount(g) }
			end
		end
	end
	from(PlayerGui, "PlayerGui")
	if scanOpt.core then
		from(CoreGui, "CoreGui")
		if gethui_ then pcall(function() from(gethui_(), "Hidden") end) end
	end
	if scanOpt.starter then from(StarterGui, "StarterGui") end
	table.sort(found, function(a, b)
		if a.source ~= b.source then return a.source < b.source end
		return a.name:lower() < b.name:lower()
	end)
	return found
end

-- Overlay used by the highlight and the picker (never listed, never grabbed)
local overlay = Instance.new("ScreenGui")
overlay.Name = "StuxGrabberOverlay"
overlay.ResetOnSpawn = false
overlay.IgnoreGuiInset = true
overlay.DisplayOrder = 999997
overlay.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
do
	local ok = pcall(function()
		if protect_gui then protect_gui(overlay) end
		if syn and syn.protect_gui then syn.protect_gui(overlay) end
		overlay.Parent = gethui_ and gethui_() or CoreGui
	end)
	if not ok or not overlay.Parent then overlay.Parent = PlayerGui end
end
ignored[overlay] = true

local highlight = { target = nil, boxes = {}, conn = nil }
local MAX_BOXES = 400

local function clearHighlight()
	if highlight.conn then highlight.conn:Disconnect() highlight.conn = nil end
	for _, b in pairs(highlight.boxes) do pcall(function() b:Destroy() end) end
	highlight.boxes = {}
	highlight.target = nil
end

local function setHighlight(target)
	clearHighlight()
	if not target then return end
	highlight.target = target
	local objs = {}
	if target:IsA("GuiObject") then objs[1] = target end
	for _, d in ipairs(target:GetDescendants()) do
		if #objs >= MAX_BOXES then break end
		if d:IsA("GuiObject") then objs[#objs + 1] = d end
	end
	for _, o in ipairs(objs) do
		local f = Instance.new("Frame")
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		local s = Instance.new("UIStroke")
		s.Color = Theme.Accent
		s.Thickness = 1
		s.Transparency = 0.35
		s.Parent = f
		f.Parent = overlay
		highlight.boxes[o] = f
	end
	local function update()
		for o, f in pairs(highlight.boxes) do
			if o.Parent then
				local p, sz = o.AbsolutePosition, o.AbsoluteSize
				f.Position = UDim2.fromOffset(p.X, p.Y)
				f.Size = UDim2.fromOffset(sz.X, sz.Y)
				f.Visible = o.Visible and sz.X > 0 and sz.Y > 0
			else
				f.Visible = false
			end
		end
	end
	update()
	highlight.conn = RunService.RenderStepped:Connect(update)
end

-- Picker: next tap/click selects the GUI element under it
local picker = { active = false }
local pickBox = Instance.new("Frame")
pickBox.Name = "PickBox"
pickBox.BackgroundColor3 = Theme.Accent
pickBox.BackgroundTransparency = 0.85
pickBox.BorderSizePixel = 0
pickBox.Visible = false
pickBox.Parent = overlay
do
	local s = Instance.new("UIStroke")
	s.Color = Theme.Accent
	s.Thickness = 2
	s.Parent = pickBox
end
local pickTag = Instance.new("TextLabel")
pickTag.AnchorPoint = Vector2.new(0, 1)
pickTag.Position = UDim2.new(0, 0, 0, -4)
pickTag.Size = UDim2.fromOffset(0, 20)
pickTag.AutomaticSize = Enum.AutomaticSize.X
pickTag.BackgroundColor3 = Theme.Accent
pickTag.BorderSizePixel = 0
pickTag.Font = Enum.Font.GothamMedium
pickTag.TextSize = 12
pickTag.TextColor3 = Color3.new(1, 1, 1)
pickTag.Parent = pickBox
Instance.new("UICorner", pickTag).CornerRadius = UDim.new(0, 4)

local function guiAt(pos)
	local inset = GuiService:GetGuiInset()
	for _, y in ipairs({ pos.Y, pos.Y - inset.Y }) do
		local ok, objs = pcall(function() return PlayerGui:GetGuiObjectsAtPosition(pos.X, y) end)
		if ok and objs then
			for _, o in ipairs(objs) do
				local layer = o:FindFirstAncestorWhichIsA("LayerCollector")
				if layer and not ignored[layer] then return o end
			end
		end
	end
	return nil
end

local pickMoveConn, pickClickConn
local function stopPicker(result, cb)
	if not picker.active then return end
	picker.active = false
	pickBox.Visible = false
	if pickMoveConn then pickMoveConn:Disconnect() pickMoveConn = nil end
	if pickClickConn then pickClickConn:Disconnect() pickClickConn = nil end
	if cb then task.defer(cb, result) end
end

local function startPicker(cb)
	if picker.active then stopPicker(nil, cb) return end
	picker.active = true
	local hovered
	pickMoveConn = RunService.RenderStepped:Connect(function()
		hovered = guiAt(UIS:GetMouseLocation())
		if hovered then
			pickBox.Visible = true
			pickBox.Position = UDim2.fromOffset(hovered.AbsolutePosition.X, hovered.AbsolutePosition.Y)
			pickBox.Size = UDim2.fromOffset(hovered.AbsoluteSize.X, hovered.AbsoluteSize.Y)
			local layer = hovered:FindFirstAncestorWhichIsA("LayerCollector")
			pickTag.Text = string.format("  %s  |  %s  ", hovered.Name, layer and layer.Name or hovered.ClassName)
		else
			pickBox.Visible = false
		end
	end)
	pickClickConn = UIS.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			-- touch has no hover: find what is under the finger now
			local hit = guiAt(Vector2.new(input.Position.X, input.Position.Y)) or hovered
			stopPicker(hit, cb)
		elseif input.KeyCode == Enum.KeyCode.Escape then
			stopPicker(nil, cb)
		end
	end)
end

---------------------------------------------------------------------
-- Output (clipboard / file)
---------------------------------------------------------------------
local function safeName(s)
	s = s:gsub("[^%w%-_ ]", "_"):gsub("%s+", "_"):gsub("_+", "_"):gsub("^_+", ""):gsub("_+$", "")
	if s == "" then s = "Gui" end
	return s:sub(1, 60)
end

local function ensureFolder()
	if not (makefolder_ and isfolder_) then return false end
	return pcall(function()
		if not isfolder_(OUT_DIR) then makefolder_(OUT_DIR) end
		if not isfolder_(OUT_FILES) then makefolder_(OUT_FILES) end
	end)
end

---------------------------------------------------------------------
-- UI
---------------------------------------------------------------------
local selected -- { gui = Instance, name = string } currently chosen target
local guis = {}

local Main = Window:CreateTab("Grabber", "scan")
local listGroup = Main:CreateGroup("GUIs")
local actions = Main:CreateGroup("Export")
local Settings = Window:CreateTab("Settings", "settings")
local sGroup = Settings:CreateGroup("Output")
local scanGroup = Settings:CreateGroup("Scan")

local statusLabel = actions:CreateLabel("Pick a GUI from the list or use Pick Element.")
local function setStatus(t) pcall(function() statusLabel:Set(t) end) end

-- Settings
local tglAttr = sGroup:CreateToggle({ Name = "Include Attributes", Default = true, Flag = "set/attributes", NoKeybind = true })
local tglNonGui = sGroup:CreateToggle({ Name = "Include Non-GUI", Default = true, Flag = "set/nongui", NoKeybind = true })
local tglComments = sGroup:CreateToggle({ Name = "Comments", Default = true, Flag = "set/comments", NoKeybind = true })
local tglMinify = sGroup:CreateToggle({ Name = "Minify", Default = false, Flag = "set/minify", NoKeybind = true })
local selExt = sGroup:CreateSelector({ Name = "File Type", Options = { "lua", "txt" }, Default = "lua", Flag = "set/ext" })
local selMount = sGroup:CreateSelector({ Name = "Mount In", Options = { "PlayerGui", "CoreGui", "gethui" }, Default = "PlayerGui", Flag = "set/mount" })
local tglHighlight = sGroup:CreateToggle({
	Name = "Highlight Selected", Default = true, Flag = "set/highlight", NoKeybind = true,
	Callback = function(v)
		if not v then clearHighlight() elseif selected then setHighlight(selected.gui) end
	end,
})

-- Search state (filters the GUI list)
local query = ""
local shown = {}
local searchToken = 0
local applyFilter

local searchBox = listGroup:CreateTextbox({
	Name = "Search", Placeholder = "name, class, text...", Flag = "set/search",
	Callback = function() end,
})
local tglDeep = listGroup:CreateToggle({
	Name = "Deep Search (inside GUIs)", Default = false, Flag = "set/deep", NoKeybind = true,
	Callback = function() if applyFilter then applyFilter() end end,
})

-- GUI list (cards with the same stroke look as the hub player cards)
local listRow = listGroup:_row(190)
listRow.BackgroundTransparency = 0.7
local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.fromScale(1, 1)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = Theme.Accent
scroll.CanvasSize = UDim2.new()
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.Parent = listRow
do
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 4)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = scroll
	local p = Instance.new("UIPadding")
	p.PaddingTop, p.PaddingBottom = UDim.new(0, 5), UDim.new(0, 5)
	p.PaddingLeft, p.PaddingRight = UDim.new(0, 5), UDim.new(0, 7)
	p.Parent = scroll
end
local emptyLabel = Instance.new("TextLabel")
emptyLabel.Size = UDim2.new(1, 0, 0, 40)
emptyLabel.BackgroundTransparency = 1
emptyLabel.Text = "No GUIs found"
emptyLabel.TextColor3 = Theme.TextDim
emptyLabel.Font = Enum.Font.GothamBold
emptyLabel.TextSize = 11
emptyLabel.Parent = scroll

local cards = {}
local function renderList()
	for _, c in ipairs(cards) do c:Destroy() end
	table.clear(cards)
	emptyLabel.Visible = #shown == 0
	emptyLabel.Text = #guis == 0 and "No GUIs found" or "No matches"
	for i, g in ipairs(shown) do
		local isSel = selected and selected.gui == g.gui
		local card = Instance.new("TextButton")
		card.LayoutOrder = i
		card.Size = UDim2.new(1, 0, 0, 36)
		card.BackgroundColor3 = Theme.Inset
		card.BackgroundTransparency = isSel and 0 or 0.25
		card.AutoButtonColor = false
		card.Text = ""
		card.Parent = scroll
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
		local st = Instance.new("UIStroke")
		st.Color = isSel and Color3.new(1, 1, 1) or Theme.Stroke
		st.Thickness = isSel and 1.2 or 1
		st.Transparency = isSel and 0 or 0.5
		st.Parent = card
		if isSel then Window:_grad(st, 45) end
		local x = 10
		if isSel then
			local icon = Instance.new("ImageLabel")
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.Position = UDim2.new(0, 8, 0.5, 0)
			icon.Size = UDim2.fromOffset(14, 14)
			icon.BackgroundTransparency = 1
			icon.Image = Library.GetIcon("check") or ""
			icon.ImageColor3 = Theme.Accent
			icon.Parent = card
			x = 28
		end
		local name = Instance.new("TextLabel")
		name.Position = UDim2.new(0, x, 0, 3)
		name.Size = UDim2.new(0.62, -x, 0.5, -1)
		name.BackgroundTransparency = 1
		name.Text = g.name
		name.TextColor3 = Theme.Text
		name.Font = Enum.Font.GothamBold
		name.TextSize = 12
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.TextYAlignment = Enum.TextYAlignment.Bottom
		name.TextTruncate = Enum.TextTruncate.AtEnd
		name.Parent = card
		local sub = Instance.new("TextLabel")
		sub.Position = UDim2.new(0, x, 0.5, 1)
		sub.Size = UDim2.new(0.62, -x, 0.5, -4)
		sub.BackgroundTransparency = 1
		sub.Text = g.class .. "  -  " .. g.source .. (g.hits and ("  -  " .. g.hits .. " match" .. (g.hits == 1 and "" or "es")) or "")
		sub.TextColor3 = Theme.TextDim
		sub.Font = Enum.Font.Gotham
		sub.TextSize = 10
		sub.TextXAlignment = Enum.TextXAlignment.Left
		sub.TextYAlignment = Enum.TextYAlignment.Top
		sub.TextTruncate = Enum.TextTruncate.AtEnd
		sub.Parent = card
		local count = Instance.new("TextLabel")
		count.AnchorPoint = Vector2.new(1, 0)
		count.Position = UDim2.new(1, -10, 0, 0)
		count.Size = UDim2.new(0.38, -10, 1, 0)
		count.BackgroundTransparency = 1
		count.Text = g.count .. " items"
		count.TextColor3 = Theme.Green or Theme.Accent
		count.Font = Enum.Font.GothamBold
		count.TextSize = 11
		count.TextXAlignment = Enum.TextXAlignment.Right
		count.Parent = card
		card.Activated:Connect(function()
			selected = { gui = g.gui, name = g.name }
			if tglHighlight:Get() then setHighlight(g.gui) end
			setStatus("Selected: " .. g.name)
			renderList()
		end)
		table.insert(cards, card)
	end
end

local function matches(g, q)
	if g.name:lower():find(q, 1, true) or g.class:lower():find(q, 1, true) or g.source:lower():find(q, 1, true) then
		return true
	end
	return false
end

applyFilter = function()
	query = searchBox:Get():lower():gsub("^%s+", ""):gsub("%s+$", "")
	searchToken += 1
	local token = searchToken
	table.clear(shown)
	if query == "" then
		for _, g in ipairs(guis) do g.hits = nil shown[#shown + 1] = g end
		renderList()
		return
	end
	if not tglDeep:Get() then
		for _, g in ipairs(guis) do
			g.hits = nil
			if matches(g, query) then shown[#shown + 1] = g end
		end
		renderList()
		return
	end
	task.spawn(function()
		local nextYield = os.clock() + 0.01
		for _, g in ipairs(guis) do
			if token ~= searchToken then return end
			local hits = 0
			local okD, desc = pcall(function() return g.gui:GetDescendants() end)
			if okD then
				for _, d in ipairs(desc) do
					local hit = d.Name:lower():find(query, 1, true) or d.ClassName:lower():find(query, 1, true)
					if not hit then
						local okT, t = pcall(function() return d.Text end)
						if okT and type(t) == "string" and t:lower():find(query, 1, true) then hit = true end
					end
					if hit then hits += 1 end
					if os.clock() > nextYield then
						task.wait()
						nextYield = os.clock() + 0.01
						if token ~= searchToken then return end
					end
				end
			end
			g.hits = hits > 0 and hits or nil
			if matches(g, query) or hits > 0 then shown[#shown + 1] = g end
		end
		if token == searchToken then
			renderList()
			setStatus(string.format("%d of %d GUIs match", #shown, #guis))
		end
	end)
end

searchBox.Box:GetPropertyChangedSignal("Text"):Connect(function() applyFilter() end)

local function rescan()
	guis = scanGuis()
	if selected and not selected.gui.Parent then selected = nil clearHighlight() end
	applyFilter()
	setStatus(string.format("%d GUI%s found", #guis, #guis == 1 and "" or "s"))
end

listGroup:CreateButton({ Name = "Rescan", Icon = "refresh-cw", NoKeybind = true, Callback = rescan })
listGroup:CreateButton({
	Name = "Pick Element", Icon = "mouse-pointer-click", NoKeybind = true,
	Callback = function()
		Window:SetVisible(false)
		notify("Pick Element", "Tap the element to grab. Esc cancels.", "info")
		startPicker(function(hit)
			Window:SetVisible(true)
			if hit then
				selected = { gui = hit, name = hit.Name }
				if tglHighlight:Get() then setHighlight(hit) end
				setStatus("Picked: " .. hit.Name .. " (" .. hit.ClassName .. ")")
				renderList()
			else
				setStatus("Pick cancelled")
			end
		end)
	end,
})
listGroup:CreateButton({
	Name = "Parent Of Selected", Icon = "arrow-up", NoKeybind = true,
	Callback = function()
		if not selected then return notify("Parent", "Select something first.", "warning") end
		local p = selected.gui.Parent
		if p and p ~= game and p ~= PlayerGui and p ~= CoreGui and not p:IsA("PlayerGui") then
			selected = { gui = p, name = p.Name }
			if tglHighlight:Get() then setHighlight(p) end
			setStatus("Selected: " .. p.Name .. " (" .. p.ClassName .. ")")
			renderList()
		else
			notify("Parent", "That is already the top.", "info")
		end
	end,
})

local function currentOpt()
	return {
		attributes = tglAttr:Get(),
		nonGui = tglNonGui:Get(),
		comments = tglComments:Get(),
		minify = tglMinify:Get(),
		mount = selMount:Get(),
	}
end

-- Build the script for the current selection
local busy = false
local function build()
	if not selected or not selected.gui.Parent then
		notify("Nothing selected", "Pick a GUI from the list or use Pick Element.", "warning")
		return nil
	end
	if busy then return nil end
	busy = true
	local opt = currentOpt()
	local ok, code, stats = pcall(generate, selected.gui, opt, function(phase, a, b)
		setStatus(b > 0 and string.format("%s %d / %d", phase, a, b) or string.format("%s %d", phase, a))
	end)
	busy = false
	if not ok then
		notify("Grab failed", tostring(code), "error")
		setStatus("Grab failed")
		return nil
	end
	setStatus(string.format("%s: %d items, %d props, %.1f KB", selected.name, stats.instances, stats.properties, stats.bytes / 1024))
	return code, stats
end

actions:CreateButton({
	Name = "Copy Script", Icon = "copy", NoKeybind = true,
	Callback = function()
		if not setclipboard_ then return notify("Not supported", "Your executor has no setclipboard. Use Save.", "warning") end
		task.spawn(function()
			local code = build()
			if not code then return end
			if pcall(setclipboard_, code) then
				notify("Copied", string.format("%s copied (%.1f KB)", selected.name, #code / 1024), "success")
			else
				notify("Copy failed", "setclipboard threw an error.", "error")
			end
		end)
	end,
})
actions:CreateButton({
	Name = "Save To File", Icon = "save", NoKeybind = true,
	Callback = function()
		if not writefile then return notify("Not supported", "Your executor has no writefile. Use Copy.", "warning") end
		task.spawn(function()
			local code = build()
			if not code then return end
			ensureFolder()
			local path = string.format("%s/%s_%s.%s", OUT_FILES, safeName(selected.name), os.date("%Y%m%d_%H%M%S"), selExt:Get())
			local ok, err = pcall(writefile, path, code)
			if ok then
				notify("Saved", path, "success")
				setStatus("Saved: " .. path)
			else
				notify("Save failed", tostring(err), "error")
			end
		end)
	end,
})

-- Extract All: every GUI in the (filtered) list
local allGroup = Main:CreateGroup("Extract All")

local function buildAll()
	if busy then return nil end
	local targets = {}
	for _, g in ipairs(shown) do
		if g.gui.Parent then targets[#targets + 1] = g end
	end
	if #targets == 0 then
		notify("Extract All", "No GUIs to extract.", "warning")
		return nil
	end
	busy = true
	local opt = currentOpt()
	local parts, totalItems, totalBytes, fails = {}, 0, 0, 0
	for i, g in ipairs(targets) do
		setStatus(string.format("Extracting %d / %d: %s", i, #targets, g.name))
		local ok, code, stats = pcall(generate, g.gui, opt)
		if ok then
			parts[#parts + 1] = { name = g.name, class = g.class, code = code }
			totalItems += stats.instances
			totalBytes += stats.bytes
		else
			fails += 1
		end
		task.wait()
	end
	busy = false
	setStatus(string.format("%d GUI%s extracted, %d items, %.1f KB%s", #parts, #parts == 1 and "" or "s", totalItems, totalBytes / 1024,
		fails > 0 and (", " .. fails .. " failed") or ""))
	return parts, opt
end

local function joinParts(parts, opt)
	local out = {}
	local comments = opt.comments and not opt.minify
	if comments then
		out[#out + 1] = string.format("--[[\n    %d GUIs grabbed with Stux GUI Grabber on %s\n    Each block returns its GUI; the script returns them all in a table\n]]", #parts, os.date("%Y-%m-%d %H:%M:%S"))
	end
	out[#out + 1] = "local __all = {}"
	for i, part in ipairs(parts) do
		if comments then out[#out + 1] = string.format("-- [%d/%d] %s (%s)", i, #parts, part.name, part.class) end
		out[#out + 1] = "__all[#__all + 1] = (function()"
		out[#out + 1] = part.code
		out[#out + 1] = "end)()"
	end
	out[#out + 1] = "return __all"
	return table.concat(out, "\n")
end

allGroup:CreateButton({
	Name = "Copy All", Icon = "copy", NoKeybind = true,
	Callback = function()
		if not setclipboard_ then return notify("Not supported", "Your executor has no setclipboard. Use Save All.", "warning") end
		task.spawn(function()
			local parts, opt = buildAll()
			if not parts or #parts == 0 then return end
			local code = joinParts(parts, opt)
			if pcall(setclipboard_, code) then
				notify("Copied", string.format("%d GUIs copied (%.1f KB)", #parts, #code / 1024), "success")
			else
				notify("Copy failed", "setclipboard threw an error.", "error")
			end
		end)
	end,
})
allGroup:CreateButton({
	Name = "Save All In One File", Icon = "save", NoKeybind = true,
	Callback = function()
		if not writefile then return notify("Not supported", "Your executor has no writefile. Use Copy All.", "warning") end
		task.spawn(function()
			local parts, opt = buildAll()
			if not parts or #parts == 0 then return end
			ensureFolder()
			local path = string.format("%s/All_%s.%s", OUT_FILES, os.date("%Y%m%d_%H%M%S"), selExt:Get())
			local ok, err = pcall(writefile, path, joinParts(parts, opt))
			if ok then
				notify("Saved", string.format("%d GUIs in %s", #parts, path), "success")
				setStatus("Saved: " .. path)
			else
				notify("Save failed", tostring(err), "error")
			end
		end)
	end,
})
allGroup:CreateButton({
	Name = "Save All As Separate Files", Icon = "folder", NoKeybind = true,
	Callback = function()
		if not (writefile and makefolder_ and isfolder_) then
			return notify("Not supported", "Your executor has no file functions. Use Copy All.", "warning")
		end
		task.spawn(function()
			local parts = buildAll()
			if not parts or #parts == 0 then return end
			ensureFolder()
			local dir = string.format("%s/Batch_%s", OUT_FILES, os.date("%Y%m%d_%H%M%S"))
			pcall(makefolder_, dir)
			local saved = 0
			for i, part in ipairs(parts) do
				local path = string.format("%s/%02d_%s.%s", dir, i, safeName(part.name), selExt:Get())
				if pcall(writefile, path, part.code) then saved += 1 end
			end
			notify("Saved", string.format("%d of %d files in %s", saved, #parts, dir), saved > 0 and "success" or "error")
			setStatus(string.format("Saved %d files: %s", saved, dir))
		end)
	end,
})

-- New GUI detector
local notifyNew = scanGroup:CreateToggle({
	Name = "Notify New GUIs", Default = true, Flag = "scan/notifynew", NoKeybind = true,
})

local function usesOf(gui)
	local okD, desc = pcall(function() return gui:GetDescendants() end)
	if not okD then return "unreadable" end
	local counts, scripts = {}, 0
	for _, d in ipairs(desc) do
		local c = d.ClassName
		if d:IsA("LuaSourceContainer") then
			scripts += 1
		else
			counts[c] = (counts[c] or 0) + 1
		end
	end
	local list = {}
	for c, n in pairs(counts) do list[#list + 1] = { c = c, n = n } end
	table.sort(list, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.c < b.c end)
	local parts = {}
	for i = 1, math.min(4, #list) do parts[#parts + 1] = list[i].c .. " x" .. list[i].n end
	if scripts > 0 then parts[#parts + 1] = "Scripts x" .. scripts end
	if #parts == 0 then return "empty" end
	return table.concat(parts, ", ")
end

local pendingNew, flushing = {}, false
local function flushNew()
	if flushing then return end
	flushing = true
	task.delay(0.7, function()
		flushing = false
		local batch = pendingNew
		pendingNew = {}
		local alive = {}
		for _, e in ipairs(batch) do
			if e.gui.Parent then alive[#alive + 1] = e end
		end
		if #alive == 0 then return end
		rescan()
		if not notifyNew:Get() then return end
		if #alive <= 4 then
			for _, e in ipairs(alive) do
				local n = descendantCount(e.gui)
				notify("New GUI: " .. e.gui.Name, string.format("%s in %s, %d items\nUses: %s", e.gui.ClassName, e.source, n, usesOf(e.gui)), "info")
			end
		else
			local names = {}
			for i = 1, math.min(5, #alive) do names[#names + 1] = alive[i].gui.Name end
			notify("New GUIs: " .. #alive, table.concat(names, ", ") .. (#alive > 5 and ", ..." or ""), "info")
		end
	end)
end

local function watch(root, label, gate)
	if not root then return end
	root.ChildAdded:Connect(function(g)
		if ignored[g] or (gate and not gate()) then return end
		local ok, isLayer = pcall(function() return g:IsA("LayerCollector") end)
		if ok and isLayer and not isOwn(g) then
			pendingNew[#pendingNew + 1] = { gui = g, source = label }
			flushNew()
		end
	end)
	root.ChildRemoved:Connect(function(g)
		if g:IsA("LayerCollector") then task.defer(function() if flushing == false then rescan() end end) end
	end)
end
watch(PlayerGui, "PlayerGui")
watch(CoreGui, "CoreGui", function() return scanOpt.core end)
if gethui_ then pcall(function() watch(gethui_(), "Hidden", function() return scanOpt.core end) end) end

-- Scan settings
scanGroup:CreateToggle({
	Name = "Scan CoreGui", Default = true, Flag = "scan/core", NoKeybind = true,
	Callback = function(v) scanOpt.core = v if guis then rescan() end end,
})
scanGroup:CreateToggle({
	Name = "Scan StarterGui", Default = true, Flag = "scan/starter", NoKeybind = true,
	Callback = function(v) scanOpt.starter = v if guis then rescan() end end,
})

-- Clean up with the window
table.insert(Window._destroyHooks, function()
	clearHighlight()
	stopPicker(nil, nil)
	pcall(function() overlay:Destroy() end)
end)

rescan()
notify("Stux GUI Grabber", string.format("%d GUI%s found.", #guis, #guis == 1 and "" or "s"), "success")
