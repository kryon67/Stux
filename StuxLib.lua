--[[
    Stux Hub - UI Library v2
    Layout: Stux window (sidebar tabs, "S" logo, notifications)
    Components brought over from  UI:
      Groups (cards), Toggle (pill), Chips, Expand, ToggleExpand, Button (glow + shine),
      Stepper, Slider (editable value), Selector, Textbox, ColorPicker, Label,
      keybinds on toggles / buttons (right click, Esc clears), floating panels,
      ripple + hover effects, config saving, resize grip, scale, theme presets,
      settings tab and a round open button for mobile.
    Themes: Stux, Zelqyn, Soul, Jupiter, Serty (+ Custom)
      - applied live to every element and saved on every change (own *_Theme.json file);
        the saved theme is only the starting one, a corrupt file falls back to the default
    Floating panels: Main glass style (dark base, rotating accent border, header fill,
      light sweep, accent line) with open / close / minimize / hover / press animations
    Show / hide the window: RightControl (changeable in Settings)
]]

---------------------------------------------------------------------
-- Logo images (embedded as base64, nothing to upload)
-- On load they are written to the "StuxHub" folder and loaded with
-- getcustomasset. If the executor lacks it, the text logo is used.
---------------------------------------------------------------------
local IMAGE_DATA = {
    Title = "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",
    Logo  = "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",
}

-- Decode a base64 string into raw bytes
local function B64Decode(data)
    local map = {}
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    for i = 1, #chars do map[chars:sub(i, i)] = i - 1 end
    local out, n = {}, 0
    data = data:gsub("[^%w%+/=]", "")
    for i = 1, #data, 4 do
        local a = map[data:sub(i, i)] or 0
        local b = map[data:sub(i + 1, i + 1)] or 0
        local c = map[data:sub(i + 2, i + 2)]
        local d = map[data:sub(i + 3, i + 3)]
        local v = a * 262144 + b * 4096 + (c or 0) * 64 + (d or 0)
        n += 1; out[n] = string.char(bit32.rshift(v, 16) % 256)
        if c then n += 1; out[n] = string.char(bit32.rshift(v, 8) % 256) end
        if d then n += 1; out[n] = string.char(v % 256) end
    end
    return table.concat(out)
end

-- Write the embedded PNG to disk and return a usable asset path
local function LoadEmbedded(name)
    local getAsset = getcustomasset or getsynasset
    if not (getAsset and writefile) then return "" end
    local ok, asset = pcall(function()
        local folder = "StuxHub"
        if makefolder and isfolder and not isfolder(folder) then makefolder(folder) end
        local path = folder .. "/" .. name .. ".png"
        writefile(path, B64Decode(IMAGE_DATA[name]))
        return getAsset(path)
    end)
    return (ok and type(asset) == "string") and asset or ""
end

local IMAGES = {
    Title = LoadEmbedded("Title"),
    Logo  = LoadEmbedded("Logo"),
}

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local HttpService      = game:GetService("HttpService")
local GuiService       = game:GetService("GuiService")
local Workspace        = game:GetService("Workspace")

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait()
    LocalPlayer = Players.LocalPlayer
end

local cloneref = cloneref or function(o) return o end

-- Phone / tablet without keyboard
local TOUCH = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

---------------------------------------------------------------------
-- Stux palette
---------------------------------------------------------------------
local Theme = {
    Black    = Color3.fromRGB(6, 10, 12),
    BgPanel  = Color3.fromRGB(12, 20, 24),
    Stroke   = Color3.fromRGB(30, 52, 60),
    DarkTeal = Color3.fromRGB(18, 60, 66),
    Cyan     = Color3.fromRGB(64, 224, 208),
    Teal     = Color3.fromRGB(32, 150, 150),
    Soul     = Color3.fromRGB(140, 100, 220),
    Text     = Color3.fromRGB(220, 240, 238),
    TextDim  = Color3.fromRGB(130, 165, 165),
    Green    = Color3.fromRGB(64, 220, 120),
    Red      = Color3.fromRGB(230, 80, 90),

    -- Extra shades used by rows and controls
    Inset    = Color3.fromRGB(18, 32, 38),
    Hover    = Color3.fromRGB(26, 50, 58),
    Off      = Color3.fromRGB(34, 54, 60),

    RowH     = TOUCH and 34 or 30,
    TextSize = TOUCH and 13 or 12,
}

-- Theme presets: { Accent, Accent2 }
local PRESETS = {
    Stux  = { Color3.fromRGB(64, 224, 208), Color3.fromRGB(140, 100, 220) },
    Zelqyn  = { Color3.fromRGB(56, 196, 255), Color3.fromRGB(226, 64, 230) },   -- cyan -> magenta (Z logo)
    Soul  = { Color3.fromRGB(140, 100, 220), Color3.fromRGB(255, 112, 200) },
    Jupiter = { Color3.fromRGB(226, 170, 104), Color3.fromRGB(176, 104, 60) },  -- amber -> rust
    Serty   = { Color3.fromRGB(52, 232, 128), Color3.fromRGB(40, 200, 255) },   -- green -> blue
}
local PRESET_ORDER = { "Stux", "Zelqyn", "Soul", "Jupiter", "Serty" }
Theme.Accent, Theme.Accent2 = PRESETS.Stux[1], PRESETS.Stux[2]

local FONT_BOLD = Enum.Font.GothamBold
local FONT_REG  = Enum.Font.GothamMedium
local MIN_SCALE, MAX_SCALE = 0.5, 1.6

---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------

-- Play a tween and return it
local function Tween(obj, props, time, style, dir)
    local info = TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

-- Create an instance with properties (Parent is set last)
local function Create(class, props)
    local obj = Instance.new(class)
    local parent = props and props.Parent
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            obj[k] = v
        end
    end
    if parent then
        obj.Parent = parent
    end
    return obj
end

-- Rounded corners (number = pixels, UDim = custom)
local function Corner(parent, radius)
    local r = typeof(radius) == "UDim" and radius or UDim.new(0, radius or 6)
    return Create("UICorner", { CornerRadius = r, Parent = parent })
end

-- Border stroke
local function Stroke(parent, color, thickness)
    return Create("UIStroke", {
        Color = color or Theme.Stroke,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

-- Run a callback without letting its errors break the UI
local function SafeCall(fn, ...)
    if typeof(fn) ~= "function" then return end
    local args = table.pack(...)
    task.spawn(function()
        local ok, err = pcall(fn, table.unpack(args, 1, args.n))
        if not ok then
            warn("[Stux Hub] Callback error: " .. tostring(err))
        end
    end)
end

local function IsPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

-- Input position in the same space as AbsolutePosition (adds the top bar inset)
local function InputPos(input)
    local inset = GuiService:GetGuiInset()
    return Vector2.new(input.Position.X, input.Position.Y + inset.Y)
end

local function Viewport()
    local cam = Workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

-- Accent gradient (shimmer = 5 stops with a bright middle)
local function AccentSeq(shimmer)
    if shimmer then
        local mid = Theme.Accent:Lerp(Theme.Accent2, 0.5)
        local hi = Theme.Accent2:Lerp(Color3.new(1, 1, 1), 0.3)
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Accent),
            ColorSequenceKeypoint.new(0.3, mid),
            ColorSequenceKeypoint.new(0.5, hi),
            ColorSequenceKeypoint.new(0.7, Theme.Accent2),
            ColorSequenceKeypoint.new(1, Theme.Accent),
        })
    end
    return ColorSequence.new(Theme.Accent, Theme.Accent2)
end

-- Parent the GUI to the safest place available
local function Mount(gui)
    local targets = {
        function() return gethui and gethui() end,
        function() return cloneref(game:GetService("CoreGui")) end,
        function() return LocalPlayer:FindFirstChildOfClass("PlayerGui") end,
    }
    for _, get in ipairs(targets) do
        local ok, parent = pcall(get)
        if ok and parent then
            local ok2 = pcall(function() gui.Parent = parent end)
            if ok2 and gui.Parent then
                return
            end
        end
    end
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Smooth drag helper (mouse + touch), applies movement once per frame
local function TrackDrag(handle, onBegin, onMove, onEnd)
    handle.InputBegan:Connect(function(input)
        if not IsPress(input) then return end
        local start = input.Position
        local ctx = onBegin and onBegin(input) or {}
        local done, pending = false, nil
        local moveConn, endConn, releaseConn, frameConn

        local function flush()
            if pending then
                local d = pending
                pending = nil
                onMove(d, ctx)
            end
        end

        local function finish()
            if done then return end
            done = true
            if moveConn then moveConn:Disconnect() end
            if endConn then endConn:Disconnect() end
            if releaseConn then releaseConn:Disconnect() end
            if frameConn then frameConn:Disconnect() end
            flush()
            if onEnd then onEnd(ctx) end
        end

        moveConn = UserInputService.InputChanged:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseMovement or i == input then
                local p = i.Position - start
                pending = Vector2.new(p.X, p.Y)
            end
        end)
        frameConn = RunService.RenderStepped:Connect(flush)
        endConn = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then finish() end
        end)
        releaseConn = UserInputService.InputEnded:Connect(function(i)
            if i == input then finish() end
        end)
    end)
end

-- Short key names for keybind tags ("LeftControl" -> "LCtrl")
local function KeyShort(k)
    local n = (k and k.Name) or ""
    n = n:gsub("^Left", "L"):gsub("^Right", "R"):gsub("Control", "Ctrl")
    return n
end

-- Diagonal resize grip (bottom-right corner)
local function MakeGrip(parent)
    local s = TOUCH and 24 or 18
    local grip = Create("TextButton", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -2, 1, -2),
        Size = UDim2.fromOffset(s, s),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 20,
        Parent = parent,
    })
    local lines = {}
    for i, def in ipairs({ { 0.58, 0.62 }, { 0.74, 0.32 } }) do
        lines[i] = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(s * def[1], s * def[1]),
            Size = UDim2.fromOffset(s * def[2], 1),
            Rotation = -45,
            BackgroundColor3 = Theme.TextDim,
            BorderSizePixel = 0,
            ZIndex = 20,
            Parent = grip,
        })
    end
    grip.MouseEnter:Connect(function()
        for _, l in ipairs(lines) do Tween(l, { BackgroundColor3 = Theme.Accent }, 0.12) end
    end)
    grip.MouseLeave:Connect(function()
        for _, l in ipairs(lines) do Tween(l, { BackgroundColor3 = Theme.TextDim }, 0.12) end
    end)
    return grip
end

-- Small square header button (hover fill + press shrink)
local function HeaderButton(parent, text, xOff, sizeOverride)
    local size = sizeOverride or (TOUCH and 28 or 24)
    local b = Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, xOff, 0.5, 0),
        Size = UDim2.fromOffset(size, size),
        BackgroundColor3 = Theme.Inset,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.TextDim,
        Font = FONT_BOLD,
        TextSize = 12,
        AutoButtonColor = false,
        ZIndex = 5,
        Parent = parent,
    })
    Corner(b, math.floor(size * 0.36))
    b.MouseEnter:Connect(function()
        Tween(b, { BackgroundTransparency = 0.2, TextColor3 = Theme.Text }, 0.12)
    end)
    b.MouseLeave:Connect(function()
        Tween(b, { BackgroundTransparency = 1, TextColor3 = Theme.TextDim }, 0.12)
    end)
    b.MouseButton1Down:Connect(function()
        Tween(b, { Size = UDim2.fromOffset(size - 4, size - 4) }, 0.07)
    end)
    b.MouseButton1Up:Connect(function()
        Tween(b, { Size = UDim2.fromOffset(size, size) }, 0.15, Enum.EasingStyle.Back)
    end)
    return b
end

---------------------------------------------------------------------
-- Icons (from stuxicons.lua, Lucide names -> asset ids)
---------------------------------------------------------------------
local Icons = {
    ["a-arrow-down"] = "rbxassetid://92867583610071",
    ["a-arrow-up"] = "rbxassetid://132318504999733",
    ["a-large-small"] = "rbxassetid://111491496660216",
    ["accessibility"] = "rbxassetid://114029945302017",
    ["activity"] = "rbxassetid://94212016861936",
    ["air-vent"] = "rbxassetid://81517226012329",
    ["airplay"] = "rbxassetid://115020759309179",
    ["alarm-clock-check"] = "rbxassetid://76437352099157",
    ["alarm-clock-minus"] = "rbxassetid://77364179863205",
    ["alarm-clock-off"] = "rbxassetid://97904885874823",
    ["alarm-clock-plus"] = "rbxassetid://80468822979214",
    ["alarm-clock"] = "rbxassetid://126259032907535",
    ["alarm-smoke"] = "rbxassetid://96965448419685",
    ["album"] = "rbxassetid://127358331163602",
    ["align-center-horizontal"] = "rbxassetid://81570549209434",
    ["align-center-vertical"] = "rbxassetid://118470463752466",
    ["align-end-horizontal"] = "rbxassetid://139502909745427",
    ["align-end-vertical"] = "rbxassetid://96528869059554",
    ["align-horizontal-distribute-center"] = "rbxassetid://97220086126656",
    ["align-horizontal-distribute-end"] = "rbxassetid://106128590702022",
    ["align-horizontal-distribute-start"] = "rbxassetid://76074660002997",
    ["align-horizontal-justify-center"] = "rbxassetid://75732302772427",
    ["align-horizontal-justify-end"] = "rbxassetid://129167626402283",
    ["align-horizontal-justify-start"] = "rbxassetid://130161830325281",
    ["align-horizontal-space-around"] = "rbxassetid://91646106782950",
    ["align-horizontal-space-between"] = "rbxassetid://103886093046990",
    ["align-start-horizontal"] = "rbxassetid://125674804697729",
    ["align-start-vertical"] = "rbxassetid://105020230154823",
    ["align-vertical-distribute-center"] = "rbxassetid://93791183635525",
    ["align-vertical-distribute-end"] = "rbxassetid://139354223511433",
    ["align-vertical-distribute-start"] = "rbxassetid://74961997822126",
    ["align-vertical-justify-center"] = "rbxassetid://134754696166569",
    ["align-vertical-justify-end"] = "rbxassetid://92569381441969",
    ["align-vertical-justify-start"] = "rbxassetid://99692844572718",
    ["align-vertical-space-around"] = "rbxassetid://96206012459190",
    ["align-vertical-space-between"] = "rbxassetid://124998077349706",
    ["ambulance"] = "rbxassetid://78599995190651",
    ["ampersand"] = "rbxassetid://75272915739209",
    ["ampersands"] = "rbxassetid://126947193455996",
    ["amphora"] = "rbxassetid://137370389604364",
    ["anchor"] = "rbxassetid://92181172123618",
    ["angry"] = "rbxassetid://74237056000103",
    ["annoyed"] = "rbxassetid://80064369052011",
    ["antenna"] = "rbxassetid://99628923540956",
    ["anvil"] = "rbxassetid://100203029845919",
    ["aperture"] = "rbxassetid://83396154449972",
    ["app-window-mac"] = "rbxassetid://79587216113811",
    ["app-window"] = "rbxassetid://93142176757189",
    ["apple"] = "rbxassetid://104349242902442",
    ["archive-restore"] = "rbxassetid://78956681942188",
    ["archive-x"] = "rbxassetid://75830115088395",
    ["archive"] = "rbxassetid://122180020814574",
    ["armchair"] = "rbxassetid://105384358373973",
    ["arrow-big-down-dash"] = "rbxassetid://137987229582002",
    ["arrow-big-down"] = "rbxassetid://81081164158885",
    ["arrow-big-left-dash"] = "rbxassetid://97827621354677",
    ["arrow-big-left"] = "rbxassetid://85973092492641",
    ["arrow-big-right-dash"] = "rbxassetid://117825834972403",
    ["arrow-big-right"] = "rbxassetid://82960676755590",
    ["arrow-big-up-dash"] = "rbxassetid://99260194327483",
    ["arrow-big-up"] = "rbxassetid://93136954756149",
    ["arrow-down-0-1"] = "rbxassetid://120961896217875",
    ["arrow-down-1-0"] = "rbxassetid://93474255891850",
    ["arrow-down-a-z"] = "rbxassetid://99554596207900",
    ["arrow-down-from-line"] = "rbxassetid://132045845807798",
    ["arrow-down-left"] = "rbxassetid://102899325237364",
    ["arrow-down-narrow-wide"] = "rbxassetid://129105261655061",
    ["arrow-down-right"] = "rbxassetid://123109928624974",
    ["arrow-down-to-dot"] = "rbxassetid://101675355931221",
    ["arrow-down-to-line"] = "rbxassetid://87050478931254",
    ["arrow-down-up"] = "rbxassetid://85780258549577",
    ["arrow-down-wide-narrow"] = "rbxassetid://88461733425991",
    ["arrow-down-z-a"] = "rbxassetid://76115279362232",
    ["arrow-down"] = "rbxassetid://98764963621439",
    ["arrow-left-from-line"] = "rbxassetid://87857914437603",
    ["arrow-left-right"] = "rbxassetid://131324733048447",
    ["arrow-left-to-line"] = "rbxassetid://118645136026970",
    ["arrow-left"] = "rbxassetid://102531941843733",
    ["arrow-right-from-line"] = "rbxassetid://74073639809355",
    ["arrow-right-left"] = "rbxassetid://77015754304300",
    ["arrow-right-to-line"] = "rbxassetid://78632510329852",
    ["arrow-right"] = "rbxassetid://113692007244654",
    ["arrow-up-0-1"] = "rbxassetid://105257823943016",
    ["arrow-up-1-0"] = "rbxassetid://134175521693798",
    ["arrow-up-a-z"] = "rbxassetid://77763416595160",
    ["arrow-up-down"] = "rbxassetid://81019887641527",
    ["arrow-up-from-dot"] = "rbxassetid://124408496673275",
    ["arrow-up-from-line"] = "rbxassetid://95777664626453",
    ["arrow-up-left"] = "rbxassetid://123490598231261",
    ["arrow-up-narrow-wide"] = "rbxassetid://73006024672636",
    ["arrow-up-right"] = "rbxassetid://129280608535523",
    ["arrow-up-to-line"] = "rbxassetid://108818207813537",
    ["arrow-up-wide-narrow"] = "rbxassetid://87437426951568",
    ["arrow-up-z-a"] = "rbxassetid://107546173611884",
    ["arrow-up"] = "rbxassetid://89282378235317",
    ["arrows-up-from-line"] = "rbxassetid://133710016938621",
    ["asterisk"] = "rbxassetid://88552752106723",
    ["at-sign"] = "rbxassetid://79059152889146",
    ["atom"] = "rbxassetid://73167696981648",
    ["audio-lines"] = "rbxassetid://70930641819242",
    ["audio-waveform"] = "rbxassetid://86462036665209",
    ["award"] = "rbxassetid://132740088158419",
    ["axe"] = "rbxassetid://132405197863294",
    ["axis-3d"] = "rbxassetid://122438676546804",
    ["baby"] = "rbxassetid://93472926933440",
    ["backpack"] = "rbxassetid://140420225386018",
    ["badge-alert"] = "rbxassetid://101829200081951",
    ["badge-cent"] = "rbxassetid://133345018873154",
    ["badge-check"] = "rbxassetid://76078495178149",
    ["badge-dollar-sign"] = "rbxassetid://127139803581141",
    ["badge-euro"] = "rbxassetid://120016477674659",
    ["badge-indian-rupee"] = "rbxassetid://75659682309981",
    ["badge-info"] = "rbxassetid://131995373201472",
    ["badge-japanese-yen"] = "rbxassetid://99081574588615",
    ["badge-minus"] = "rbxassetid://140321561183881",
    ["badge-percent"] = "rbxassetid://121359224294885",
    ["badge-plus"] = "rbxassetid://100325578561866",
    ["badge-pound-sterling"] = "rbxassetid://119688217279444",
    ["badge-question-mark"] = "rbxassetid://121464963737502",
    ["badge-russian-ruble"] = "rbxassetid://108839463659864",
    ["badge-swiss-franc"] = "rbxassetid://91447608372740",
    ["badge-turkish-lira"] = "rbxassetid://137839965873529",
    ["badge-x"] = "rbxassetid://122931434733842",
    ["badge"] = "rbxassetid://116620312917084",
    ["baggage-claim"] = "rbxassetid://86922213051957",
    ["ban"] = "rbxassetid://90767043015246",
    ["banana"] = "rbxassetid://140713420056179",
    ["bandage"] = "rbxassetid://129660129590770",
    ["banknote-arrow-down"] = "rbxassetid://139366449345199",
    ["banknote-arrow-up"] = "rbxassetid://133758343082529",
    ["banknote-x"] = "rbxassetid://95348701438065",
    ["banknote"] = "rbxassetid://104840231536668",
    ["barcode"] = "rbxassetid://118473018143689",
    ["barrel"] = "rbxassetid://130647115622774",
    ["baseline"] = "rbxassetid://124677132511270",
    ["bath"] = "rbxassetid://76031400297942",
    ["battery-charging"] = "rbxassetid://80139357470047",
    ["battery-full"] = "rbxassetid://70906718268972",
    ["battery-low"] = "rbxassetid://139659256984314",
    ["battery-medium"] = "rbxassetid://105934079398915",
    ["battery-plus"] = "rbxassetid://91931341486966",
    ["battery-warning"] = "rbxassetid://115230083817257",
    ["battery"] = "rbxassetid://70765800346189",
    ["beaker"] = "rbxassetid://80902539995520",
    ["bean-off"] = "rbxassetid://98164436608714",
    ["bean"] = "rbxassetid://89491967076869",
    ["bed-double"] = "rbxassetid://73820193212911",
    ["bed-single"] = "rbxassetid://113423940880634",
    ["bed"] = "rbxassetid://97726529032925",
    ["beef"] = "rbxassetid://105850162318915",
    ["beer-off"] = "rbxassetid://120333134736361",
    ["beer"] = "rbxassetid://116404978807744",
    ["bell-dot"] = "rbxassetid://93161277118810",
    ["bell-electric"] = "rbxassetid://100277767266983",
    ["bell-minus"] = "rbxassetid://126334890449727",
    ["bell-off"] = "rbxassetid://78560046118930",
    ["bell-plus"] = "rbxassetid://77014333795836",
    ["bell-ring"] = "rbxassetid://94612128913941",
    ["bell"] = "rbxassetid://97392696311902",
    ["between-horizontal-end"] = "rbxassetid://81602774794322",
    ["between-horizontal-start"] = "rbxassetid://76112384929846",
    ["between-vertical-end"] = "rbxassetid://72817612571631",
    ["between-vertical-start"] = "rbxassetid://85278312190301",
    ["biceps-flexed"] = "rbxassetid://82004462003936",
    ["bike"] = "rbxassetid://102930322246035",
    ["binary"] = "rbxassetid://91751953950088",
    ["binoculars"] = "rbxassetid://101460003267896",
    ["biohazard"] = "rbxassetid://95956532900432",
    ["bird"] = "rbxassetid://132284145117371",
    ["birdhouse"] = "rbxassetid://83999157401433",
    ["bitcoin"] = "rbxassetid://95459240442938",
    ["blend"] = "rbxassetid://111679612185257",
    ["blinds"] = "rbxassetid://71164165283925",
    ["blocks"] = "rbxassetid://72212693357737",
    ["bluetooth-connected"] = "rbxassetid://96315134002985",
    ["bluetooth-off"] = "rbxassetid://80600044218117",
    ["bluetooth-searching"] = "rbxassetid://100673019606426",
    ["bluetooth"] = "rbxassetid://90506573139443",
    ["bold"] = "rbxassetid://116141470019166",
    ["bolt"] = "rbxassetid://102881251417484",
    ["bomb"] = "rbxassetid://139223800924636",
    ["bone"] = "rbxassetid://111242153474115",
    ["book-a"] = "rbxassetid://104067275658465",
    ["book-alert"] = "rbxassetid://124159928044853",
    ["book-audio"] = "rbxassetid://109208148317037",
    ["book-check"] = "rbxassetid://115999656081696",
    ["book-copy"] = "rbxassetid://108543407492005",
    ["book-dashed"] = "rbxassetid://127430784795958",
    ["book-down"] = "rbxassetid://101011730128222",
    ["book-headphones"] = "rbxassetid://108670200799574",
    ["book-heart"] = "rbxassetid://112788845135284",
    ["book-image"] = "rbxassetid://80808285757226",
    ["book-key"] = "rbxassetid://116024426170705",
    ["book-lock"] = "rbxassetid://118765061220571",
    ["book-marked"] = "rbxassetid://73211024251780",
    ["book-minus"] = "rbxassetid://112724962046282",
    ["book-open-check"] = "rbxassetid://130848362492667",
    ["book-open-text"] = "rbxassetid://100629528672195",
    ["book-open"] = "rbxassetid://129845326810392",
    ["book-plus"] = "rbxassetid://140267785051233",
    ["book-text"] = "rbxassetid://94011772484232",
    ["book-type"] = "rbxassetid://97817304725443",
    ["book-up-2"] = "rbxassetid://130161620853665",
    ["book-up"] = "rbxassetid://98640174079190",
    ["book-user"] = "rbxassetid://128489189240523",
    ["book-x"] = "rbxassetid://118754548186537",
    ["book"] = "rbxassetid://125383279695672",
    ["bookmark-check"] = "rbxassetid://93940443347986",
    ["bookmark-minus"] = "rbxassetid://96807096039910",
    ["bookmark-plus"] = "rbxassetid://121469724491615",
    ["bookmark-x"] = "rbxassetid://112272342584706",
    ["bookmark"] = "rbxassetid://121093149326239",
    ["boom-box"] = "rbxassetid://99901322535868",
    ["bot-message-square"] = "rbxassetid://96145330292478",
    ["bot-off"] = "rbxassetid://140417690560013",
    ["bot"] = "rbxassetid://80451686744860",
    ["bottle-wine"] = "rbxassetid://131675403196921",
    ["bow-arrow"] = "rbxassetid://124089655150375",
    ["box"] = "rbxassetid://101768155599700",
    ["boxes"] = "rbxassetid://136372617578355",
    ["braces"] = "rbxassetid://117761094704041",
    ["brackets"] = "rbxassetid://74368995728099",
    ["brain-circuit"] = "rbxassetid://70547962410202",
    ["brain-cog"] = "rbxassetid://132039205501538",
    ["brain"] = "rbxassetid://92424107303177",
    ["brick-wall-fire"] = "rbxassetid://92980588705520",
    ["brick-wall-shield"] = "rbxassetid://75954432775071",
    ["brick-wall"] = "rbxassetid://112878522258821",
    ["briefcase-business"] = "rbxassetid://129135125207283",
    ["briefcase-conveyor-belt"] = "rbxassetid://108665725653714",
    ["briefcase-medical"] = "rbxassetid://119917756334087",
    ["briefcase"] = "rbxassetid://96754188164225",
    ["bring-to-front"] = "rbxassetid://132975903553748",
    ["brush-cleaning"] = "rbxassetid://71728977448805",
    ["brush"] = "rbxassetid://127035535799640",
    ["bubbles"] = "rbxassetid://106183424168227",
    ["bug-off"] = "rbxassetid://88020025049245",
    ["bug-play"] = "rbxassetid://80107955888092",
    ["bug"] = "rbxassetid://83626408925438",
    ["building-2"] = "rbxassetid://77873775611951",
    ["building"] = "rbxassetid://110616258983082",
    ["bus-front"] = "rbxassetid://89863432456045",
    ["bus"] = "rbxassetid://133798469717463",
    ["cable-car"] = "rbxassetid://128643682205596",
    ["cable"] = "rbxassetid://128449944504901",
    ["cake-slice"] = "rbxassetid://136769828413242",
    ["cake"] = "rbxassetid://103131590503275",
    ["calculator"] = "rbxassetid://74915716529646",
    ["calendar-1"] = "rbxassetid://98458364171044",
    ["calendar-arrow-down"] = "rbxassetid://108415736543437",
    ["calendar-arrow-up"] = "rbxassetid://70574654109118",
    ["calendar-check-2"] = "rbxassetid://120231170248276",
    ["calendar-check"] = "rbxassetid://71551019465748",
    ["calendar-clock"] = "rbxassetid://119132152594595",
    ["calendar-cog"] = "rbxassetid://122402172360287",
    ["calendar-days"] = "rbxassetid://99072017568595",
    ["calendar-fold"] = "rbxassetid://117368871270394",
    ["calendar-heart"] = "rbxassetid://88839008103676",
    ["calendar-minus-2"] = "rbxassetid://98846170279891",
    ["calendar-minus"] = "rbxassetid://137354318924383",
    ["calendar-off"] = "rbxassetid://109726151749217",
    ["calendar-plus-2"] = "rbxassetid://112264562093883",
    ["calendar-plus"] = "rbxassetid://125266115249843",
    ["calendar-range"] = "rbxassetid://103641849247576",
    ["calendar-search"] = "rbxassetid://92010083223634",
    ["calendar-sync"] = "rbxassetid://78082218499697",
    ["calendar-x-2"] = "rbxassetid://107518051061147",
    ["calendar-x"] = "rbxassetid://106703374806500",
    ["calendar"] = "rbxassetid://114792700814035",
    ["camera-off"] = "rbxassetid://81057636835256",
    ["camera"] = "rbxassetid://79950339943067",
    ["candy-cane"] = "rbxassetid://71689468772492",
    ["candy-off"] = "rbxassetid://110232752314832",
    ["candy"] = "rbxassetid://107812129154678",
    ["cannabis"] = "rbxassetid://98792006538601",
    ["captions-off"] = "rbxassetid://105223545364193",
    ["captions"] = "rbxassetid://104960225031445",
    ["car-front"] = "rbxassetid://87380942739063",
    ["car-taxi-front"] = "rbxassetid://122455403384057",
    ["car"] = "rbxassetid://121065933462582",
    ["caravan"] = "rbxassetid://120070979471783",
    ["card-sim"] = "rbxassetid://134490550095771",
    ["carrot"] = "rbxassetid://119118221444304",
    ["case-lower"] = "rbxassetid://129303130603241",
    ["case-sensitive"] = "rbxassetid://125410273293056",
    ["case-upper"] = "rbxassetid://111633433531325",
    ["cassette-tape"] = "rbxassetid://137065788934157",
    ["cast"] = "rbxassetid://98202245922071",
    ["castle"] = "rbxassetid://119275077187784",
    ["cat"] = "rbxassetid://124252153404931",
    ["cctv"] = "rbxassetid://99979894766624",
    ["chart-area"] = "rbxassetid://123446436762366",
    ["chart-bar-big"] = "rbxassetid://72336824986044",
    ["chart-bar-decreasing"] = "rbxassetid://107217459044963",
    ["chart-bar-increasing"] = "rbxassetid://88268905998571",
    ["chart-bar-stacked"] = "rbxassetid://98478751113024",
    ["chart-bar"] = "rbxassetid://105389816384108",
    ["chart-candlestick"] = "rbxassetid://125676898615697",
    ["chart-column-big"] = "rbxassetid://98598733210787",
    ["chart-column-decreasing"] = "rbxassetid://73586137373563",
    ["chart-column-increasing"] = "rbxassetid://120421615068601",
    ["chart-column-stacked"] = "rbxassetid://86031449675105",
    ["chart-column"] = "rbxassetid://97915995538580",
    ["chart-gantt"] = "rbxassetid://88811660555940",
    ["chart-line"] = "rbxassetid://101833156055618",
    ["chart-network"] = "rbxassetid://104027882693561",
    ["chart-no-axes-column-decreasing"] = "rbxassetid://123371717192542",
    ["chart-no-axes-column-increasing"] = "rbxassetid://140383830943049",
    ["chart-no-axes-column"] = "rbxassetid://94078751170351",
    ["chart-no-axes-combined"] = "rbxassetid://121424233161912",
    ["chart-no-axes-gantt"] = "rbxassetid://131936541106368",
    ["chart-pie"] = "rbxassetid://113412261630136",
    ["chart-scatter"] = "rbxassetid://108217585014571",
    ["chart-spline"] = "rbxassetid://90307460742494",
    ["check-check"] = "rbxassetid://95183312173858",
    ["check-line"] = "rbxassetid://115122343485290",
    ["check"] = "rbxassetid://93898873302694",
    ["chef-hat"] = "rbxassetid://121744015002573",
    ["cherry"] = "rbxassetid://139519182403183",
    ["chess-bishop"] = "rbxassetid://121701705580238",
    ["chess-king"] = "rbxassetid://90885687223462",
    ["chess-knight"] = "rbxassetid://96467707042169",
    ["chess-pawn"] = "rbxassetid://111318574652751",
    ["chess-queen"] = "rbxassetid://98304702099749",
    ["chess-rook"] = "rbxassetid://76223925830262",
    ["chevron-down"] = "rbxassetid://134243273101015",
    ["chevron-first"] = "rbxassetid://105243363790238",
    ["chevron-last"] = "rbxassetid://89268452603731",
    ["chevron-left"] = "rbxassetid://73780377692148",
    ["chevron-right"] = "rbxassetid://92473583511724",
    ["chevron-up"] = "rbxassetid://122444883127455",
    ["chevrons-down-up"] = "rbxassetid://139404716013205",
    ["chevrons-down"] = "rbxassetid://100524612205956",
    ["chevrons-left-right-ellipsis"] = "rbxassetid://125035817741526",
    ["chevrons-left-right"] = "rbxassetid://87910685945204",
    ["chevrons-left"] = "rbxassetid://82617201744347",
    ["chevrons-right-left"] = "rbxassetid://87149546686569",
    ["chevrons-right"] = "rbxassetid://139121276490483",
    ["chevrons-up-down"] = "rbxassetid://131833120209646",
    ["chevrons-up"] = "rbxassetid://100467452364672",
    ["chromium"] = "rbxassetid://128165143739006",
    ["church"] = "rbxassetid://113714744350666",
    ["cigarette-off"] = "rbxassetid://77797883078452",
    ["circle-alert"] = "rbxassetid://83898160590116",
    ["circle-arrow-down"] = "rbxassetid://95901860261344",
    ["circle-arrow-left"] = "rbxassetid://102148876968988",
    ["circle-arrow-out-down-left"] = "rbxassetid://140598097856694",
    ["circle-arrow-out-down-right"] = "rbxassetid://119952801379305",
    ["circle-arrow-out-up-left"] = "rbxassetid://132858212688303",
    ["circle-arrow-out-up-right"] = "rbxassetid://81783743753173",
    ["circle-arrow-right"] = "rbxassetid://70786767999559",
    ["circle-arrow-up"] = "rbxassetid://84395128546494",
    ["circle-check-big"] = "rbxassetid://93202927221730",
    ["circle-check"] = "rbxassetid://85262178816537",
    ["circle-chevron-down"] = "rbxassetid://137069490345718",
    ["circle-chevron-left"] = "rbxassetid://130250009740827",
    ["circle-chevron-right"] = "rbxassetid://125943696958495",
    ["circle-chevron-up"] = "rbxassetid://111223574026321",
    ["circle-dashed"] = "rbxassetid://126799443883746",
    ["circle-divide"] = "rbxassetid://106398997754208",
    ["circle-dollar-sign"] = "rbxassetid://91106238890387",
    ["circle-dot-dashed"] = "rbxassetid://111451232827180",
    ["circle-dot"] = "rbxassetid://82947033619201",
    ["circle-ellipsis"] = "rbxassetid://91687150884779",
    ["circle-equal"] = "rbxassetid://95133963751438",
    ["circle-fading-arrow-up"] = "rbxassetid://104648212910336",
    ["circle-fading-plus"] = "rbxassetid://91847890443490",
    ["circle-gauge"] = "rbxassetid://108157549473765",
    ["circle-minus"] = "rbxassetid://133556159576809",
    ["circle-off"] = "rbxassetid://97923456918886",
    ["circle-parking-off"] = "rbxassetid://128369410981252",
    ["circle-parking"] = "rbxassetid://124034962915196",
    ["circle-pause"] = "rbxassetid://139337739700879",
    ["circle-percent"] = "rbxassetid://133311912860256",
    ["circle-play"] = "rbxassetid://120408917249739",
    ["circle-plus"] = "rbxassetid://113157136350384",
    ["circle-pound-sterling"] = "rbxassetid://105476153083828",
    ["circle-power"] = "rbxassetid://140676030155098",
    ["circle-question-mark"] = "rbxassetid://97516698664325",
    ["circle-slash-2"] = "rbxassetid://136766902186549",
    ["circle-slash"] = "rbxassetid://125206439913049",
    ["circle-small"] = "rbxassetid://73685402843600",
    ["circle-star"] = "rbxassetid://120318414957104",
    ["circle-stop"] = "rbxassetid://87400503942659",
    ["circle-user-round"] = "rbxassetid://95489465399880",
    ["circle-user"] = "rbxassetid://136220511671311",
    ["circle-x"] = "rbxassetid://76821953846248",
    ["circle"] = "rbxassetid://130359823580534",
    ["circuit-board"] = "rbxassetid://107695264369312",
    ["citrus"] = "rbxassetid://139018222976433",
    ["clapperboard"] = "rbxassetid://132660667070200",
    ["clipboard-check"] = "rbxassetid://92649798577170",
    ["clipboard-clock"] = "rbxassetid://123957515687745",
    ["clipboard-copy"] = "rbxassetid://125851897718493",
    ["clipboard-list"] = "rbxassetid://96460215958908",
    ["clipboard-minus"] = "rbxassetid://107968008485671",
    ["clipboard-paste"] = "rbxassetid://74382068849983",
    ["clipboard-pen-line"] = "rbxassetid://77711589791615",
    ["clipboard-pen"] = "rbxassetid://75290966822953",
    ["clipboard-plus"] = "rbxassetid://134285318675662",
    ["clipboard-type"] = "rbxassetid://89949374318028",
    ["clipboard-x"] = "rbxassetid://102222456890103",
    ["clipboard"] = "rbxassetid://89601995828423",
    ["clock-1"] = "rbxassetid://129363225422045",
    ["clock-10"] = "rbxassetid://104332695855541",
    ["clock-11"] = "rbxassetid://119023205186105",
    ["clock-12"] = "rbxassetid://117789618723068",
    ["clock-2"] = "rbxassetid://134710777209413",
    ["clock-3"] = "rbxassetid://136385631189327",
    ["clock-4"] = "rbxassetid://121808839832144",
    ["clock-5"] = "rbxassetid://85082019959457",
    ["clock-6"] = "rbxassetid://71009733505593",
    ["clock-7"] = "rbxassetid://103111188546225",
    ["clock-8"] = "rbxassetid://110059272125337",
    ["clock-9"] = "rbxassetid://77610027126437",
    ["clock-alert"] = "rbxassetid://97157344465162",
    ["clock-arrow-down"] = "rbxassetid://92349314416042",
    ["clock-arrow-up"] = "rbxassetid://111484286332629",
    ["clock-check"] = "rbxassetid://85231630218857",
    ["clock-fading"] = "rbxassetid://93205297285245",
    ["clock-plus"] = "rbxassetid://93367709263150",
    ["clock"] = "rbxassetid://121808839832144",
    ["closed-caption"] = "rbxassetid://99832644030788",
    ["cloud-alert"] = "rbxassetid://91967273658626",
    ["cloud-check"] = "rbxassetid://97318598202432",
    ["cloud-cog"] = "rbxassetid://96497764065749",
    ["cloud-download"] = "rbxassetid://121435581993566",
    ["cloud-drizzle"] = "rbxassetid://139525315752605",
    ["cloud-fog"] = "rbxassetid://76650233148776",
    ["cloud-hail"] = "rbxassetid://72320462748242",
    ["cloud-lightning"] = "rbxassetid://133517088924849",
    ["cloud-moon-rain"] = "rbxassetid://127667837827018",
    ["cloud-moon"] = "rbxassetid://71938114737914",
    ["cloud-off"] = "rbxassetid://131907154501444",
    ["cloud-rain-wind"] = "rbxassetid://107414583736721",
    ["cloud-rain"] = "rbxassetid://105547081967408",
    ["cloud-snow"] = "rbxassetid://72307126270226",
    ["cloud-sun-rain"] = "rbxassetid://99041604425705",
    ["cloud-sun"] = "rbxassetid://86114208148727",
    ["cloud-upload"] = "rbxassetid://93307473217005",
    ["cloud"] = "rbxassetid://121226497050352",
    ["cloudy"] = "rbxassetid://105360479023346",
    ["clover"] = "rbxassetid://74925550436750",
    ["club"] = "rbxassetid://108490365816628",
    ["code-xml"] = "rbxassetid://130150477351734",
    ["code"] = "rbxassetid://107380207681249",
    ["codepen"] = "rbxassetid://135643965971885",
    ["codesandbox"] = "rbxassetid://106911852964823",
    ["coffee"] = "rbxassetid://106864403231093",
    ["cog"] = "rbxassetid://116544501716299",
    ["coins"] = "rbxassetid://116510979641930",
    ["columns-2"] = "rbxassetid://113004100221850",
    ["columns-3-cog"] = "rbxassetid://121589691981064",
    ["columns-3"] = "rbxassetid://115223357399375",
    ["columns-4"] = "rbxassetid://130807991968419",
    ["combine"] = "rbxassetid://79908476334048",
    ["command"] = "rbxassetid://93648221906330",
    ["compass"] = "rbxassetid://115123411028382",
    ["component"] = "rbxassetid://110027788875080",
    ["computer"] = "rbxassetid://77480056459407",
    ["concierge-bell"] = "rbxassetid://140384259310436",
    ["cone"] = "rbxassetid://97759550688437",
    ["construction"] = "rbxassetid://106539489968173",
    ["contact-round"] = "rbxassetid://71907624112229",
    ["contact"] = "rbxassetid://75868297719012",
    ["container"] = "rbxassetid://91507237573499",
    ["contrast"] = "rbxassetid://112796643981497",
    ["cookie"] = "rbxassetid://73159504540002",
    ["cooking-pot"] = "rbxassetid://94959783129799",
    ["copy-check"] = "rbxassetid://91177247988892",
    ["copy-minus"] = "rbxassetid://109524509933035",
    ["copy-plus"] = "rbxassetid://113618379616952",
    ["copy-slash"] = "rbxassetid://93805787810390",
    ["copy-x"] = "rbxassetid://106557557978061",
    ["copy"] = "rbxassetid://78979572434545",
    ["copyleft"] = "rbxassetid://78559055698593",
    ["copyright"] = "rbxassetid://129433635747111",
    ["corner-down-left"] = "rbxassetid://90473561177832",
    ["corner-down-right"] = "rbxassetid://86512767702085",
    ["corner-left-down"] = "rbxassetid://139876989150630",
    ["corner-left-up"] = "rbxassetid://126228268096099",
    ["corner-right-down"] = "rbxassetid://89237035551302",
    ["corner-right-up"] = "rbxassetid://112851237026705",
    ["corner-up-left"] = "rbxassetid://84669279763024",
    ["corner-up-right"] = "rbxassetid://115099889693145",
    ["cpu"] = "rbxassetid://77549309870247",
    ["creative-commons"] = "rbxassetid://90408210735312",
    ["credit-card"] = "rbxassetid://99163352872346",
    ["croissant"] = "rbxassetid://130710485559420",
    ["crop"] = "rbxassetid://116344601101413",
    ["cross"] = "rbxassetid://101833377863588",
    ["crosshair"] = "rbxassetid://134242818164054",
    ["crown"] = "rbxassetid://127843403295538",
    ["cuboid"] = "rbxassetid://75618807946111",
    ["cup-soda"] = "rbxassetid://121098640829562",
    ["currency"] = "rbxassetid://90551250119972",
    ["cylinder"] = "rbxassetid://90569677179169",
    ["dam"] = "rbxassetid://76874486231393",
    ["database-backup"] = "rbxassetid://103403210984699",
    ["database-zap"] = "rbxassetid://131199921258418",
    ["database"] = "rbxassetid://126791525623846",
    ["decimals-arrow-left"] = "rbxassetid://120198500638749",
    ["decimals-arrow-right"] = "rbxassetid://118263047146797",
    ["delete"] = "rbxassetid://126279426372342",
    ["dessert"] = "rbxassetid://71508133278830",
    ["diameter"] = "rbxassetid://97429051503783",
    ["diamond-minus"] = "rbxassetid://128989071438290",
    ["diamond-percent"] = "rbxassetid://107717860105959",
    ["diamond-plus"] = "rbxassetid://134701163723675",
    ["diamond"] = "rbxassetid://105846996304890",
    ["dice-1"] = "rbxassetid://112650149591038",
    ["dice-2"] = "rbxassetid://112278274566793",
    ["dice-3"] = "rbxassetid://118526270626312",
    ["dice-4"] = "rbxassetid://113365650364004",
    ["dice-5"] = "rbxassetid://72768312430593",
    ["dice-6"] = "rbxassetid://85376239182543",
    ["dices"] = "rbxassetid://81268120302865",
    ["diff"] = "rbxassetid://135052708609715",
    ["disc-2"] = "rbxassetid://91419420404185",
    ["disc-3"] = "rbxassetid://135470554736048",
    ["disc-album"] = "rbxassetid://74693460404344",
    ["disc"] = "rbxassetid://101908120120777",
    ["divide"] = "rbxassetid://136678191878278",
    ["dna-off"] = "rbxassetid://89612426361540",
    ["dna"] = "rbxassetid://74007982981741",
    ["dock"] = "rbxassetid://121997427160252",
    ["dog"] = "rbxassetid://71920105558570",
    ["dollar-sign"] = "rbxassetid://127320961224019",
    ["donut"] = "rbxassetid://72204922742657",
    ["door-closed-locked"] = "rbxassetid://74027613267551",
    ["door-closed"] = "rbxassetid://136249099949073",
    ["door-open"] = "rbxassetid://91306356501736",
    ["dot"] = "rbxassetid://137321056643916",
    ["download"] = "rbxassetid://134814648082393",
    ["drafting-compass"] = "rbxassetid://99701976182841",
    ["drama"] = "rbxassetid://110297795801577",
    ["dribbble"] = "rbxassetid://80231809663849",
    ["drill"] = "rbxassetid://108644821412796",
    ["drone"] = "rbxassetid://117299095794783",
    ["droplet-off"] = "rbxassetid://119365002225172",
    ["droplet"] = "rbxassetid://100597455015098",
    ["droplets"] = "rbxassetid://140111846025180",
    ["drum"] = "rbxassetid://136979060344890",
    ["drumstick"] = "rbxassetid://104662462521709",
    ["dumbbell"] = "rbxassetid://80277236776212",
    ["ear-off"] = "rbxassetid://87421916192807",
    ["ear"] = "rbxassetid://121894949934209",
    ["earth-lock"] = "rbxassetid://88814147073745",
    ["earth"] = "rbxassetid://76231597751076",
    ["eclipse"] = "rbxassetid://114829622118222",
    ["egg-fried"] = "rbxassetid://90622538210545",
    ["egg-off"] = "rbxassetid://92288321309285",
    ["egg"] = "rbxassetid://117851493400222",
    ["ellipsis-vertical"] = "rbxassetid://117978708573781",
    ["ellipsis"] = "rbxassetid://140019550645825",
    ["equal-approximately"] = "rbxassetid://105382689698323",
    ["equal-not"] = "rbxassetid://76864449458032",
    ["equal"] = "rbxassetid://123467780715624",
    ["eraser"] = "rbxassetid://133957773112410",
    ["ethernet-port"] = "rbxassetid://75391715149314",
    ["euro"] = "rbxassetid://72229646524456",
    ["ev-charger"] = "rbxassetid://97906158859623",
    ["expand"] = "rbxassetid://137492887754537",
    ["external-link"] = "rbxassetid://129331830773832",
    ["eye-closed"] = "rbxassetid://111063268625789",
    ["eye-off"] = "rbxassetid://135928786788378",
    ["eye"] = "rbxassetid://100033680381365",
    ["facebook"] = "rbxassetid://72098528632192",
    ["factory"] = "rbxassetid://102170024318039",
    ["fan"] = "rbxassetid://78391400440696",
    ["fast-forward"] = "rbxassetid://121615540167909",
    ["feather"] = "rbxassetid://91872927606406",
    ["fence"] = "rbxassetid://123451565578029",
    ["ferris-wheel"] = "rbxassetid://79729205796176",
    ["figma"] = "rbxassetid://134182122852301",
    ["file-archive"] = "rbxassetid://77018106869967",
    ["file-axis-3d"] = "rbxassetid://133912328009885",
    ["file-badge"] = "rbxassetid://74564895394477",
    ["file-box"] = "rbxassetid://119264004071690",
    ["file-braces-corner"] = "rbxassetid://77253337986109",
    ["file-braces"] = "rbxassetid://95314128621234",
    ["file-chart-column-increasing"] = "rbxassetid://134449481172067",
    ["file-chart-column"] = "rbxassetid://82048481252560",
    ["file-chart-line"] = "rbxassetid://71954360551345",
    ["file-chart-pie"] = "rbxassetid://81072193564497",
    ["file-check-corner"] = "rbxassetid://76295552859171",
    ["file-check"] = "rbxassetid://82604001452455",
    ["file-clock"] = "rbxassetid://102325208830990",
    ["file-code-corner"] = "rbxassetid://78293841184371",
    ["file-code"] = "rbxassetid://130978036895504",
    ["file-cog"] = "rbxassetid://101385347151368",
    ["file-diff"] = "rbxassetid://96147216772241",
    ["file-digit"] = "rbxassetid://89220220354580",
    ["file-down"] = "rbxassetid://120650154178290",
    ["file-exclamation-point"] = "rbxassetid://102821865889635",
    ["file-headphone"] = "rbxassetid://100533735901986",
    ["file-heart"] = "rbxassetid://132214916401696",
    ["file-image"] = "rbxassetid://123334057511782",
    ["file-input"] = "rbxassetid://124728604166044",
    ["file-key"] = "rbxassetid://118790255921100",
    ["file-lock"] = "rbxassetid://72170228691242",
    ["file-minus-corner"] = "rbxassetid://119263271735124",
    ["file-minus"] = "rbxassetid://111014798459222",
    ["file-music"] = "rbxassetid://134948051536671",
    ["file-output"] = "rbxassetid://92146832572911",
    ["file-pen-line"] = "rbxassetid://104622936345006",
    ["file-pen"] = "rbxassetid://79556179730240",
    ["file-play"] = "rbxassetid://89006821567838",
    ["file-plus-corner"] = "rbxassetid://76544604043974",
    ["file-plus"] = "rbxassetid://78881710800060",
    ["file-question-mark"] = "rbxassetid://127617422859576",
    ["file-scan"] = "rbxassetid://129480105228213",
    ["file-search-corner"] = "rbxassetid://90974165234008",
    ["file-search"] = "rbxassetid://97780235974933",
    ["file-signal"] = "rbxassetid://122070252538165",
    ["file-sliders"] = "rbxassetid://85787771732439",
    ["file-spreadsheet"] = "rbxassetid://134501869359270",
    ["file-stack"] = "rbxassetid://138929929862605",
    ["file-symlink"] = "rbxassetid://91865722036510",
    ["file-terminal"] = "rbxassetid://116757454755476",
    ["file-text"] = "rbxassetid://90496405707281",
    ["file-type-corner"] = "rbxassetid://124902230275209",
    ["file-type"] = "rbxassetid://115272552799361",
    ["file-up"] = "rbxassetid://131173039312748",
    ["file-user"] = "rbxassetid://99552018455009",
    ["file-video-camera"] = "rbxassetid://81719056173960",
    ["file-volume"] = "rbxassetid://111264764438958",
    ["file-x-corner"] = "rbxassetid://87554136773609",
    ["file-x"] = "rbxassetid://107333775515154",
    ["file"] = "rbxassetid://74748492079329",
    ["files"] = "rbxassetid://102806336233202",
    ["film"] = "rbxassetid://120978945609706",
    ["fingerprint"] = "rbxassetid://112173305232811",
    ["fire-extinguisher"] = "rbxassetid://111643493006960",
    ["fish-off"] = "rbxassetid://89756724887508",
    ["fish-symbol"] = "rbxassetid://118475177681618",
    ["fish"] = "rbxassetid://124360663785796",
    ["flag-off"] = "rbxassetid://112944528856799",
    ["flag-triangle-left"] = "rbxassetid://88045221285272",
    ["flag-triangle-right"] = "rbxassetid://108292480304566",
    ["flag"] = "rbxassetid://78183383236196",
    ["flame-kindling"] = "rbxassetid://139728976917928",
    ["flame"] = "rbxassetid://98218034436456",
    ["flashlight-off"] = "rbxassetid://79780362871740",
    ["flashlight"] = "rbxassetid://100286985600444",
    ["flask-conical-off"] = "rbxassetid://112597970025298",
    ["flask-conical"] = "rbxassetid://128406680901165",
    ["flask-round"] = "rbxassetid://127508287324940",
    ["flip-horizontal-2"] = "rbxassetid://103726993598186",
    ["flip-horizontal"] = "rbxassetid://122937530107837",
    ["flip-vertical-2"] = "rbxassetid://103836358956328",
    ["flip-vertical"] = "rbxassetid://108003917346888",
    ["flower-2"] = "rbxassetid://72934574245145",
    ["flower"] = "rbxassetid://86129438272762",
    ["focus"] = "rbxassetid://87493973153317",
    ["fold-horizontal"] = "rbxassetid://92835712442240",
    ["fold-vertical"] = "rbxassetid://108873727253656",
    ["folder-archive"] = "rbxassetid://97312009460206",
    ["folder-check"] = "rbxassetid://128492920904557",
    ["folder-clock"] = "rbxassetid://111964836738545",
    ["folder-closed"] = "rbxassetid://118286209350843",
    ["folder-code"] = "rbxassetid://70624096349370",
    ["folder-cog"] = "rbxassetid://85299519462846",
    ["folder-dot"] = "rbxassetid://138687772725278",
    ["folder-down"] = "rbxassetid://118044108459225",
    ["folder-git-2"] = "rbxassetid://101394054141166",
    ["folder-git"] = "rbxassetid://121885778095158",
    ["folder-heart"] = "rbxassetid://79104747211105",
    ["folder-input"] = "rbxassetid://90699920697871",
    ["folder-kanban"] = "rbxassetid://78313285104072",
    ["folder-key"] = "rbxassetid://85270407596791",
    ["folder-lock"] = "rbxassetid://119201572260567",
    ["folder-minus"] = "rbxassetid://85648718999010",
    ["folder-open-dot"] = "rbxassetid://74741494767354",
    ["folder-open"] = "rbxassetid://76018996254888",
    ["folder-output"] = "rbxassetid://101532447937612",
    ["folder-pen"] = "rbxassetid://112770491173911",
    ["folder-plus"] = "rbxassetid://91865663406119",
    ["folder-root"] = "rbxassetid://103333751154693",
    ["folder-search-2"] = "rbxassetid://71276453442655",
    ["folder-search"] = "rbxassetid://110568075123861",
    ["folder-symlink"] = "rbxassetid://127485747227189",
    ["folder-sync"] = "rbxassetid://91544602659796",
    ["folder-tree"] = "rbxassetid://85577554337861",
    ["folder-up"] = "rbxassetid://72008269765857",
    ["folder-x"] = "rbxassetid://91699618247635",
    ["folder"] = "rbxassetid://80846616596607",
    ["folders"] = "rbxassetid://110351216219061",
    ["footprints"] = "rbxassetid://139192589041315",
    ["forklift"] = "rbxassetid://72030930983101",
    ["forward"] = "rbxassetid://97545944739523",
    ["frame"] = "rbxassetid://109080612832751",
    ["framer"] = "rbxassetid://108384807262391",
    ["frown"] = "rbxassetid://124407301067982",
    ["fuel"] = "rbxassetid://106447647274511",
    ["fullscreen"] = "rbxassetid://77793665526178",
    ["funnel-plus"] = "rbxassetid://100780233821928",
    ["funnel-x"] = "rbxassetid://70984385812555",
    ["funnel"] = "rbxassetid://108829540827529",
    ["gallery-horizontal-end"] = "rbxassetid://74672430161161",
    ["gallery-horizontal"] = "rbxassetid://80004001442122",
    ["gallery-thumbnails"] = "rbxassetid://136219289862706",
    ["gallery-vertical-end"] = "rbxassetid://106461402088317",
    ["gallery-vertical"] = "rbxassetid://119299431466725",
    ["gamepad-2"] = "rbxassetid://92483947987410",
    ["gamepad-directional"] = "rbxassetid://84342305212226",
    ["gamepad"] = "rbxassetid://121607283959010",
    ["gauge"] = "rbxassetid://110273524101447",
    ["gavel"] = "rbxassetid://78952298198456",
    ["gem"] = "rbxassetid://112904952151156",
    ["georgian-lari"] = "rbxassetid://98084432591687",
    ["ghost"] = "rbxassetid://113822048130017",
    ["gift"] = "rbxassetid://109855212076373",
    ["git-branch-minus"] = "rbxassetid://97385010649411",
    ["git-branch-plus"] = "rbxassetid://125944221134316",
    ["git-branch"] = "rbxassetid://90490195516649",
    ["git-commit-horizontal"] = "rbxassetid://133646041800147",
    ["git-commit-vertical"] = "rbxassetid://122098032990350",
    ["git-compare-arrows"] = "rbxassetid://84874426520216",
    ["git-compare"] = "rbxassetid://91945124438792",
    ["git-fork"] = "rbxassetid://89954992404765",
    ["git-graph"] = "rbxassetid://86166832019304",
    ["git-merge"] = "rbxassetid://131833355158059",
    ["git-pull-request-arrow"] = "rbxassetid://94507974577439",
    ["git-pull-request-closed"] = "rbxassetid://78070600389091",
    ["git-pull-request-create-arrow"] = "rbxassetid://127422677061091",
    ["git-pull-request-create"] = "rbxassetid://105929577383926",
    ["git-pull-request-draft"] = "rbxassetid://76173459869943",
    ["git-pull-request"] = "rbxassetid://138463010991471",
    ["github"] = "rbxassetid://120349554354380",
    ["gitlab"] = "rbxassetid://114054627192933",
    ["glass-water"] = "rbxassetid://115526102400988",
    ["glasses"] = "rbxassetid://87936407455373",
    ["globe-lock"] = "rbxassetid://134065526704402",
    ["globe"] = "rbxassetid://114238209622913",
    ["goal"] = "rbxassetid://120517954878160",
    ["gpu"] = "rbxassetid://95577823614219",
    ["graduation-cap"] = "rbxassetid://93771896340220",
    ["grape"] = "rbxassetid://134760640415561",
    ["grid-2x2-check"] = "rbxassetid://138468840220821",
    ["grid-2x2-plus"] = "rbxassetid://91811610580247",
    ["grid-2x2-x"] = "rbxassetid://72407303981388",
    ["grid-2x2"] = "rbxassetid://99050491897640",
    ["grid-3x2"] = "rbxassetid://95528684210010",
    ["grid-3x3"] = "rbxassetid://70419024781206",
    ["grip-horizontal"] = "rbxassetid://136255899715930",
    ["grip-vertical"] = "rbxassetid://137183678565296",
    ["grip"] = "rbxassetid://109058783556768",
    ["group"] = "rbxassetid://107643418926671",
    ["guitar"] = "rbxassetid://75915531867926",
    ["ham"] = "rbxassetid://74465607934635",
    ["hamburger"] = "rbxassetid://93086916815495",
    ["hammer"] = "rbxassetid://83545120140895",
    ["hand-coins"] = "rbxassetid://126990543175462",
    ["hand-fist"] = "rbxassetid://83341608917591",
    ["hand-grab"] = "rbxassetid://88867162163985",
    ["hand-heart"] = "rbxassetid://117507367668412",
    ["hand-helping"] = "rbxassetid://89897738419446",
    ["hand-metal"] = "rbxassetid://113619498548713",
    ["hand-platter"] = "rbxassetid://88594727743168",
    ["hand"] = "rbxassetid://130703864968637",
    ["handbag"] = "rbxassetid://135675846264061",
    ["handshake"] = "rbxassetid://78442115255814",
    ["hard-drive-download"] = "rbxassetid://73913801230614",
    ["hard-drive-upload"] = "rbxassetid://85762133615118",
    ["hard-drive"] = "rbxassetid://88183305858463",
    ["hard-hat"] = "rbxassetid://128050846767382",
    ["hash"] = "rbxassetid://82890331678520",
    ["hat-glasses"] = "rbxassetid://101165538224815",
    ["haze"] = "rbxassetid://108857561768901",
    ["hdmi-port"] = "rbxassetid://103693661037020",
    ["heading-1"] = "rbxassetid://118129315662110",
    ["heading-2"] = "rbxassetid://110209069670094",
    ["heading-3"] = "rbxassetid://90267885237062",
    ["heading-4"] = "rbxassetid://129625620307602",
    ["heading-5"] = "rbxassetid://120386663181267",
    ["heading-6"] = "rbxassetid://90959079775093",
    ["heading"] = "rbxassetid://129254312067735",
    ["headphone-off"] = "rbxassetid://85038251615641",
    ["headphones"] = "rbxassetid://118833729589183",
    ["headset"] = "rbxassetid://129269236787694",
    ["heart-crack"] = "rbxassetid://110987638564119",
    ["heart-handshake"] = "rbxassetid://111483078692002",
    ["heart-minus"] = "rbxassetid://96827380163326",
    ["heart-off"] = "rbxassetid://89748414415617",
    ["heart-plus"] = "rbxassetid://94877796283249",
    ["heart-pulse"] = "rbxassetid://129352925579546",
    ["heart"] = "rbxassetid://116559368303288",
    ["heater"] = "rbxassetid://140478466880916",
    ["helicopter"] = "rbxassetid://111557171735930",
    ["hexagon"] = "rbxassetid://127592089339199",
    ["highlighter"] = "rbxassetid://77411555641113",
    ["history"] = "rbxassetid://123980022019922",
    ["hop-off"] = "rbxassetid://103386036934034",
    ["hop"] = "rbxassetid://82778923997672",
    ["hospital"] = "rbxassetid://105868763850707",
    ["hotel"] = "rbxassetid://132283390859718",
    ["hourglass"] = "rbxassetid://86160434939203",
    ["house-heart"] = "rbxassetid://136054771868597",
    ["house-plug"] = "rbxassetid://71438263712075",
    ["house-plus"] = "rbxassetid://118495165208309",
    ["house-wifi"] = "rbxassetid://126495519725698",
    ["house"] = "rbxassetid://98755624629571",
    ["ice-cream-bowl"] = "rbxassetid://124867218454386",
    ["ice-cream-cone"] = "rbxassetid://90751397288639",
    ["id-card-lanyard"] = "rbxassetid://90761480469224",
    ["id-card"] = "rbxassetid://75354294622640",
    ["image-down"] = "rbxassetid://78972295741235",
    ["image-minus"] = "rbxassetid://101066016918565",
    ["image-off"] = "rbxassetid://81934811700938",
    ["image-play"] = "rbxassetid://129501806784210",
    ["image-plus"] = "rbxassetid://70391970623917",
    ["image-up"] = "rbxassetid://126610009605241",
    ["image-upscale"] = "rbxassetid://106963545024679",
    ["images"] = "rbxassetid://79350649395557",
    ["import"] = "rbxassetid://116545008906029",
    ["inbox"] = "rbxassetid://112591360302868",
    ["indian-rupee"] = "rbxassetid://113038778381805",
    ["infinity"] = "rbxassetid://98083086936965",
    ["info"] = "rbxassetid://124560466474914",
    ["inspection-panel"] = "rbxassetid://70905313146088",
    ["instagram"] = "rbxassetid://119864798614855",
    ["italic"] = "rbxassetid://96220378864282",
    ["iteration-ccw"] = "rbxassetid://140221832794083",
    ["iteration-cw"] = "rbxassetid://95534489554662",
    ["japanese-yen"] = "rbxassetid://106362863465813",
    ["joystick"] = "rbxassetid://99416790224739",
    ["kanban"] = "rbxassetid://125934100055431",
    ["kayak"] = "rbxassetid://136107544609389",
    ["key-round"] = "rbxassetid://83619031955390",
    ["key-square"] = "rbxassetid://94621420033649",
    ["key"] = "rbxassetid://96510194465420",
    ["keyboard-music"] = "rbxassetid://121058541758636",
    ["keyboard-off"] = "rbxassetid://92466375369772",
    ["keyboard"] = "rbxassetid://121474456068237",
    ["lamp-ceiling"] = "rbxassetid://80032758469141",
    ["lamp-desk"] = "rbxassetid://85290686983238",
    ["lamp-floor"] = "rbxassetid://104585881375892",
    ["lamp-wall-down"] = "rbxassetid://91271394132073",
    ["lamp-wall-up"] = "rbxassetid://132141464337445",
    ["lamp"] = "rbxassetid://110730830653382",
    ["land-plot"] = "rbxassetid://96449039620294",
    ["landmark"] = "rbxassetid://76885079756393",
    ["languages"] = "rbxassetid://90816903776498",
    ["laptop-minimal-check"] = "rbxassetid://114352019833865",
    ["laptop-minimal"] = "rbxassetid://136705765566068",
    ["laptop"] = "rbxassetid://111387063244975",
    ["lasso-select"] = "rbxassetid://105609719912753",
    ["lasso"] = "rbxassetid://121072936884007",
    ["laugh"] = "rbxassetid://104491311361166",
    ["layers-2"] = "rbxassetid://70536710516357",
    ["layers"] = "rbxassetid://81973586053257",
    ["layout-dashboard"] = "rbxassetid://139929981863901",
    ["layout-grid"] = "rbxassetid://81344910161871",
    ["layout-list"] = "rbxassetid://87462136296578",
    ["layout-panel-left"] = "rbxassetid://125092469751491",
    ["layout-panel-top"] = "rbxassetid://91943941515944",
    ["layout-template"] = "rbxassetid://115564446417985",
    ["leaf"] = "rbxassetid://119951075637174",
    ["leafy-green"] = "rbxassetid://105146290493154",
    ["lectern"] = "rbxassetid://106166425183862",
    ["library-big"] = "rbxassetid://106794530191412",
    ["library"] = "rbxassetid://114334671982047",
    ["life-buoy"] = "rbxassetid://81168450671956",
    ["ligature"] = "rbxassetid://111397873269411",
    ["lightbulb-off"] = "rbxassetid://83795722296178",
    ["lightbulb"] = "rbxassetid://103871245626488",
    ["line-squiggle"] = "rbxassetid://109555164424447",
    ["link-2-off"] = "rbxassetid://76885956296867",
    ["link-2"] = "rbxassetid://86072351557466",
    ["link"] = "rbxassetid://131607023382430",
    ["linkedin"] = "rbxassetid://132842789255788",
    ["list-check"] = "rbxassetid://72374358471156",
    ["list-checks"] = "rbxassetid://99809353635593",
    ["list-chevrons-down-up"] = "rbxassetid://137409641500711",
    ["list-chevrons-up-down"] = "rbxassetid://81825351389084",
    ["list-collapse"] = "rbxassetid://124505247702401",
    ["list-end"] = "rbxassetid://77650610048119",
    ["list-filter-plus"] = "rbxassetid://96385120752336",
    ["list-filter"] = "rbxassetid://103321376129527",
    ["list-indent-decrease"] = "rbxassetid://137879979228193",
    ["list-indent-increase"] = "rbxassetid://79051053161201",
    ["list-minus"] = "rbxassetid://138507965142671",
    ["list-music"] = "rbxassetid://126380635781840",
    ["list-ordered"] = "rbxassetid://83212528113913",
    ["list-plus"] = "rbxassetid://112384738137814",
    ["list-restart"] = "rbxassetid://91703153577421",
    ["list-start"] = "rbxassetid://84828348299727",
    ["list-todo"] = "rbxassetid://132980603752108",
    ["list-tree"] = "rbxassetid://97685396239010",
    ["list-video"] = "rbxassetid://93648525452489",
    ["list-x"] = "rbxassetid://113025303988861",
    ["list"] = "rbxassetid://113179976918783",
    ["loader-circle"] = "rbxassetid://116535712789945",
    ["loader-pinwheel"] = "rbxassetid://108513357940900",
    ["loader"] = "rbxassetid://78408734580845",
    ["locate-fixed"] = "rbxassetid://137367361548433",
    ["locate-off"] = "rbxassetid://73729216338137",
    ["locate"] = "rbxassetid://84467676590391",
    ["lock-keyhole-open"] = "rbxassetid://110863509313073",
    ["lock-keyhole"] = "rbxassetid://78672912777756",
    ["lock-open"] = "rbxassetid://93597915325122",
    ["lock"] = "rbxassetid://134724289526879",
    ["log-in"] = "rbxassetid://103768533135201",
    ["log-out"] = "rbxassetid://84895399304975",
    ["logs"] = "rbxassetid://89772091251787",
    ["lollipop"] = "rbxassetid://84681611583044",
    ["luggage"] = "rbxassetid://76619236486400",
    ["magnet"] = "rbxassetid://135162361226972",
    ["mail-check"] = "rbxassetid://86921536259917",
    ["mail-minus"] = "rbxassetid://81989813236553",
    ["mail-open"] = "rbxassetid://122785416858638",
    ["mail-plus"] = "rbxassetid://104886401588341",
    ["mail-question-mark"] = "rbxassetid://126540170949819",
    ["mail-search"] = "rbxassetid://135616173775287",
    ["mail-warning"] = "rbxassetid://81495303676089",
    ["mail-x"] = "rbxassetid://74607841705644",
    ["mail"] = "rbxassetid://103945161245599",
    ["mailbox"] = "rbxassetid://82765503320335",
    ["mails"] = "rbxassetid://90673453450080",
    ["map-minus"] = "rbxassetid://129525760577747",
    ["map-pin-check-inside"] = "rbxassetid://107130529843809",
    ["map-pin-check"] = "rbxassetid://118110914690154",
    ["map-pin-house"] = "rbxassetid://80546885029816",
    ["map-pin-minus-inside"] = "rbxassetid://79005529692964",
    ["map-pin-minus"] = "rbxassetid://74518762643623",
    ["map-pin-off"] = "rbxassetid://82474689391020",
    ["map-pin-pen"] = "rbxassetid://113515395277504",
    ["map-pin-plus-inside"] = "rbxassetid://134639656514430",
    ["map-pin-plus"] = "rbxassetid://91875228967029",
    ["map-pin-x-inside"] = "rbxassetid://126235934252379",
    ["map-pin-x"] = "rbxassetid://101085273547316",
    ["map-pin"] = "rbxassetid://84279202219901",
    ["map-pinned"] = "rbxassetid://103963788475034",
    ["map-plus"] = "rbxassetid://129388826743495",
    ["map"] = "rbxassetid://95107167260947",
    ["mars-stroke"] = "rbxassetid://131973193186828",
    ["mars"] = "rbxassetid://111287112372511",
    ["martini"] = "rbxassetid://82977695401058",
    ["maximize-2"] = "rbxassetid://73085922906397",
    ["maximize"] = "rbxassetid://76045941763188",
    ["medal"] = "rbxassetid://79016002264450",
    ["megaphone-off"] = "rbxassetid://124280774193935",
    ["megaphone"] = "rbxassetid://118759541854879",
    ["meh"] = "rbxassetid://132197867028557",
    ["memory-stick"] = "rbxassetid://93212591343119",
    ["menu"] = "rbxassetid://77021539815611",
    ["merge"] = "rbxassetid://126201866476775",
    ["message-circle-code"] = "rbxassetid://112865244991651",
    ["message-circle-dashed"] = "rbxassetid://81525157881897",
    ["message-circle-heart"] = "rbxassetid://101990756073677",
    ["message-circle-more"] = "rbxassetid://92856823884663",
    ["message-circle-off"] = "rbxassetid://134955643890328",
    ["message-circle-plus"] = "rbxassetid://106562979649273",
    ["message-circle-question-mark"] = "rbxassetid://107700302759934",
    ["message-circle-reply"] = "rbxassetid://137071749508334",
    ["message-circle-warning"] = "rbxassetid://119020096067894",
    ["message-circle-x"] = "rbxassetid://126843387725536",
    ["message-circle"] = "rbxassetid://127255077587058",
    ["message-square-code"] = "rbxassetid://110968863152123",
    ["message-square-dashed"] = "rbxassetid://107653455516238",
    ["message-square-diff"] = "rbxassetid://75472190472625",
    ["message-square-dot"] = "rbxassetid://127806382463916",
    ["message-square-heart"] = "rbxassetid://75612811742074",
    ["message-square-lock"] = "rbxassetid://81268215619563",
    ["message-square-more"] = "rbxassetid://120139782405970",
    ["message-square-off"] = "rbxassetid://99961019005789",
    ["message-square-plus"] = "rbxassetid://76934450256199",
    ["message-square-quote"] = "rbxassetid://116670768629340",
    ["message-square-reply"] = "rbxassetid://130985622754637",
    ["message-square-share"] = "rbxassetid://131017005324026",
    ["message-square-text"] = "rbxassetid://94899503194205",
    ["message-square-warning"] = "rbxassetid://138432903962261",
    ["message-square-x"] = "rbxassetid://137285463279462",
    ["message-square"] = "rbxassetid://83881670383280",
    ["messages-square"] = "rbxassetid://97532166733358",
    ["mic-off"] = "rbxassetid://82123034444822",
    ["mic-vocal"] = "rbxassetid://99082286164362",
    ["mic"] = "rbxassetid://89640799126523",
    ["microchip"] = "rbxassetid://73937907669903",
    ["microscope"] = "rbxassetid://116875530102782",
    ["microwave"] = "rbxassetid://108411735353008",
    ["milestone"] = "rbxassetid://101618292325920",
    ["milk-off"] = "rbxassetid://72388480962742",
    ["milk"] = "rbxassetid://96221903896918",
    ["minimize-2"] = "rbxassetid://116269596042539",
    ["minimize"] = "rbxassetid://121304296213645",
    ["minus"] = "rbxassetid://118026365011536",
    ["monitor-check"] = "rbxassetid://86651948439229",
    ["monitor-cloud"] = "rbxassetid://85931096038318",
    ["monitor-cog"] = "rbxassetid://94345128715799",
    ["monitor-dot"] = "rbxassetid://130394010063680",
    ["monitor-down"] = "rbxassetid://97466933743423",
    ["monitor-off"] = "rbxassetid://74395526657953",
    ["monitor-pause"] = "rbxassetid://76002184067562",
    ["monitor-play"] = "rbxassetid://133018824306217",
    ["monitor-smartphone"] = "rbxassetid://84335680433378",
    ["monitor-speaker"] = "rbxassetid://81744810060380",
    ["monitor-stop"] = "rbxassetid://98708958984757",
    ["monitor-up"] = "rbxassetid://96035360858377",
    ["monitor-x"] = "rbxassetid://126265210441423",
    ["monitor"] = "rbxassetid://72664649203050",
    ["moon-star"] = "rbxassetid://82782200506348",
    ["moon"] = "rbxassetid://83380517901735",
    ["motorbike"] = "rbxassetid://94580787368233",
    ["mountain-snow"] = "rbxassetid://105315495740588",
    ["mountain"] = "rbxassetid://73269957566415",
    ["mouse-off"] = "rbxassetid://75267871697595",
    ["mouse-pointer-2-off"] = "rbxassetid://104701076865632",
    ["mouse-pointer-2"] = "rbxassetid://117093892862228",
    ["mouse-pointer-ban"] = "rbxassetid://106849413057133",
    ["mouse-pointer-click"] = "rbxassetid://107150227368485",
    ["mouse-pointer"] = "rbxassetid://72322454962935",
    ["mouse"] = "rbxassetid://73096068864710",
    ["move-3d"] = "rbxassetid://103365982054003",
    ["move-diagonal-2"] = "rbxassetid://117298577948096",
    ["move-diagonal"] = "rbxassetid://101433481954184",
    ["move-down-left"] = "rbxassetid://102819433534567",
    ["move-down-right"] = "rbxassetid://101479760041877",
    ["move-down"] = "rbxassetid://70510115135583",
    ["move-horizontal"] = "rbxassetid://88513523439149",
    ["move-left"] = "rbxassetid://137614740247980",
    ["move-right"] = "rbxassetid://132455779472989",
    ["move-up-left"] = "rbxassetid://139079815540148",
    ["move-up-right"] = "rbxassetid://105885140592646",
    ["move-up"] = "rbxassetid://84505444262658",
    ["move-vertical"] = "rbxassetid://86234730730899",
    ["move"] = "rbxassetid://116138709011735",
    ["music-2"] = "rbxassetid://134397426600888",
    ["music-3"] = "rbxassetid://94466120066498",
    ["music-4"] = "rbxassetid://132459323665838",
    ["music"] = "rbxassetid://113343203848535",
    ["navigation-2-off"] = "rbxassetid://116569611780763",
    ["navigation-2"] = "rbxassetid://81889066747907",
    ["navigation-off"] = "rbxassetid://87003270290777",
    ["navigation"] = "rbxassetid://79308213542922",
    ["network"] = "rbxassetid://127410729922644",
    ["newspaper"] = "rbxassetid://123479530460544",
    ["nfc"] = "rbxassetid://76822396542242",
    ["non-binary"] = "rbxassetid://78442360386235",
    ["notebook-pen"] = "rbxassetid://140380614761023",
    ["notebook-tabs"] = "rbxassetid://127371085570083",
    ["notebook-text"] = "rbxassetid://93061585217270",
    ["notebook"] = "rbxassetid://136132108664987",
    ["notepad-text-dashed"] = "rbxassetid://135793446376219",
    ["notepad-text"] = "rbxassetid://93404682958966",
    ["nut-off"] = "rbxassetid://78795397311573",
    ["nut"] = "rbxassetid://127146410705656",
    ["octagon-alert"] = "rbxassetid://140438367956051",
    ["octagon-minus"] = "rbxassetid://74720436795421",
    ["octagon-pause"] = "rbxassetid://103161463909039",
    ["octagon-x"] = "rbxassetid://90498161006311",
    ["octagon"] = "rbxassetid://120803515514852",
    ["omega"] = "rbxassetid://70414080018786",
    ["option"] = "rbxassetid://100776883894054",
    ["orbit"] = "rbxassetid://108926136860562",
    ["origami"] = "rbxassetid://136020626667101",
    ["package-2"] = "rbxassetid://70394974762575",
    ["package-check"] = "rbxassetid://102374216055130",
    ["package-minus"] = "rbxassetid://114492858789692",
    ["package-open"] = "rbxassetid://132890233237818",
    ["package-plus"] = "rbxassetid://129261988138366",
    ["package-search"] = "rbxassetid://95465120894145",
    ["package-x"] = "rbxassetid://70818501607442",
    ["package"] = "rbxassetid://97261141732706",
    ["paint-bucket"] = "rbxassetid://124275586663284",
    ["paint-roller"] = "rbxassetid://115248074358348",
    ["paintbrush-vertical"] = "rbxassetid://105151296591292",
    ["paintbrush"] = "rbxassetid://125572663700289",
    ["palette"] = "rbxassetid://86350350950064",
    ["panda"] = "rbxassetid://132509022802512",
    ["panel-bottom-close"] = "rbxassetid://74287004071159",
    ["panel-bottom-dashed"] = "rbxassetid://131084651621603",
    ["panel-bottom-open"] = "rbxassetid://107768659586540",
    ["panel-bottom"] = "rbxassetid://132127145048511",
    ["panel-left-close"] = "rbxassetid://126579818823552",
    ["panel-left-dashed"] = "rbxassetid://75536606374585",
    ["panel-left-open"] = "rbxassetid://111075816195767",
    ["panel-left-right-dashed"] = "rbxassetid://110100707973959",
    ["panel-left"] = "rbxassetid://97419752870313",
    ["panel-right-close"] = "rbxassetid://139528655524132",
    ["panel-right-dashed"] = "rbxassetid://94959793877311",
    ["panel-right-open"] = "rbxassetid://118114419142794",
    ["panel-right"] = "rbxassetid://116365035443156",
    ["panel-top-bottom-dashed"] = "rbxassetid://134737235653344",
    ["panel-top-close"] = "rbxassetid://83578325777808",
    ["panel-top-dashed"] = "rbxassetid://70522913169237",
    ["panel-top-open"] = "rbxassetid://137959875507454",
    ["panel-top"] = "rbxassetid://75838479462875",
    ["panels-left-bottom"] = "rbxassetid://72996856149149",
    ["panels-right-bottom"] = "rbxassetid://90659068960726",
    ["panels-top-left"] = "rbxassetid://79858853850600",
    ["paperclip"] = "rbxassetid://92088291163453",
    ["parentheses"] = "rbxassetid://78950955173096",
    ["parking-meter"] = "rbxassetid://84652733960568",
    ["party-popper"] = "rbxassetid://111626795712193",
    ["pause"] = "rbxassetid://74873705394436",
    ["paw-print"] = "rbxassetid://112218825427601",
    ["pc-case"] = "rbxassetid://122978648019101",
    ["pen-line"] = "rbxassetid://109108135755303",
    ["pen-off"] = "rbxassetid://84807123119438",
    ["pen-tool"] = "rbxassetid://106145404953445",
    ["pen"] = "rbxassetid://72037878096321",
    ["pencil-line"] = "rbxassetid://88392917053533",
    ["pencil-off"] = "rbxassetid://103330927652832",
    ["pencil-ruler"] = "rbxassetid://110120288284597",
    ["pencil"] = "rbxassetid://137986121120732",
    ["pentagon"] = "rbxassetid://79184802179890",
    ["percent"] = "rbxassetid://130155041032013",
    ["person-standing"] = "rbxassetid://125020872044147",
    ["philippine-peso"] = "rbxassetid://91173798254675",
    ["phone-call"] = "rbxassetid://70555587592860",
    ["phone-forwarded"] = "rbxassetid://113269614319737",
    ["phone-incoming"] = "rbxassetid://82863576359288",
    ["phone-missed"] = "rbxassetid://130156165198376",
    ["phone-off"] = "rbxassetid://133318623553383",
    ["phone-outgoing"] = "rbxassetid://104576478735825",
    ["phone"] = "rbxassetid://128804946640049",
    ["pi"] = "rbxassetid://74936036243146",
    ["piano"] = "rbxassetid://85008880789520",
    ["pickaxe"] = "rbxassetid://105888023317688",
    ["picture-in-picture-2"] = "rbxassetid://112803319544468",
    ["picture-in-picture"] = "rbxassetid://80579597835123",
    ["piggy-bank"] = "rbxassetid://79498575790721",
    ["pilcrow-left"] = "rbxassetid://103803000849583",
    ["pilcrow-right"] = "rbxassetid://104881733911870",
    ["pilcrow"] = "rbxassetid://139512780392871",
    ["pill-bottle"] = "rbxassetid://118394692404597",
    ["pill"] = "rbxassetid://73280534813448",
    ["pin-off"] = "rbxassetid://127696372451750",
    ["pin"] = "rbxassetid://120978111007514",
    ["pipette"] = "rbxassetid://133167932934404",
    ["pizza"] = "rbxassetid://126964453193501",
    ["plane-landing"] = "rbxassetid://122555692211889",
    ["plane-takeoff"] = "rbxassetid://117179478829575",
    ["plane"] = "rbxassetid://126985561580989",
    ["play"] = "rbxassetid://135609604299893",
    ["plug-2"] = "rbxassetid://97912386476366",
    ["plug-zap"] = "rbxassetid://74506269884055",
    ["plug"] = "rbxassetid://99782373064495",
    ["plus"] = "rbxassetid://111774323017047",
    ["pocket-knife"] = "rbxassetid://134075428063965",
    ["pocket"] = "rbxassetid://136686762542964",
    ["podcast"] = "rbxassetid://109577075549215",
    ["pointer-off"] = "rbxassetid://95488389312794",
    ["pointer"] = "rbxassetid://92615117311099",
    ["popcorn"] = "rbxassetid://139446511232750",
    ["popsicle"] = "rbxassetid://112696318077073",
    ["pound-sterling"] = "rbxassetid://127482649469130",
    ["power-off"] = "rbxassetid://118768311012214",
    ["power"] = "rbxassetid://96479131758775",
    ["presentation"] = "rbxassetid://106134583757890",
    ["printer-check"] = "rbxassetid://130273549443689",
    ["printer"] = "rbxassetid://76080649734247",
    ["projector"] = "rbxassetid://103281856385283",
    ["proportions"] = "rbxassetid://130046855997237",
    ["puzzle"] = "rbxassetid://136837798892463",
    ["pyramid"] = "rbxassetid://107811442374127",
    ["qr-code"] = "rbxassetid://105329945723350",
    ["quote"] = "rbxassetid://103271711590001",
    ["rabbit"] = "rbxassetid://98580518804206",
    ["radar"] = "rbxassetid://138528222906635",
    ["radiation"] = "rbxassetid://104499586848433",
    ["radical"] = "rbxassetid://132758286926047",
    ["radio-receiver"] = "rbxassetid://129598303378835",
    ["radio-tower"] = "rbxassetid://93958663130054",
    ["radio"] = "rbxassetid://85611589536956",
    ["radius"] = "rbxassetid://89814505307129",
    ["rail-symbol"] = "rbxassetid://134295386306962",
    ["rainbow"] = "rbxassetid://132488862841895",
    ["rat"] = "rbxassetid://127400975953159",
    ["ratio"] = "rbxassetid://126369423897295",
    ["receipt-cent"] = "rbxassetid://91557573925201",
    ["receipt-euro"] = "rbxassetid://94015722210295",
    ["receipt-indian-rupee"] = "rbxassetid://89718170439990",
    ["receipt-japanese-yen"] = "rbxassetid://132472560758851",
    ["receipt-pound-sterling"] = "rbxassetid://73934967569625",
    ["receipt-russian-ruble"] = "rbxassetid://105164576936853",
    ["receipt-swiss-franc"] = "rbxassetid://72503668620116",
    ["receipt-text"] = "rbxassetid://138483536013737",
    ["receipt-turkish-lira"] = "rbxassetid://91950765836342",
    ["receipt"] = "rbxassetid://77877895901792",
    ["rectangle-circle"] = "rbxassetid://100642423153903",
    ["rectangle-ellipsis"] = "rbxassetid://112919953980965",
    ["rectangle-goggles"] = "rbxassetid://98605436666727",
    ["rectangle-horizontal"] = "rbxassetid://90224199814966",
    ["rectangle-vertical"] = "rbxassetid://117277050590967",
    ["recycle"] = "rbxassetid://140417023381961",
    ["redo-2"] = "rbxassetid://70451039017914",
    ["redo-dot"] = "rbxassetid://94252981719732",
    ["redo"] = "rbxassetid://116150342119054",
    ["refresh-ccw-dot"] = "rbxassetid://106702246753270",
    ["refresh-ccw"] = "rbxassetid://117913330389477",
    ["refresh-cw-off"] = "rbxassetid://140179498843054",
    ["refresh-cw"] = "rbxassetid://138133190015277",
    ["refrigerator"] = "rbxassetid://102614042652753",
    ["regex"] = "rbxassetid://100727200791841",
    ["remove-formatting"] = "rbxassetid://112833162022628",
    ["repeat-1"] = "rbxassetid://130144534857095",
    ["repeat-2"] = "rbxassetid://85927537182704",
    ["repeat"] = "rbxassetid://121886242955173",
    ["replace-all"] = "rbxassetid://127862728198635",
    ["replace"] = "rbxassetid://128404082279430",
    ["reply-all"] = "rbxassetid://71723137343562",
    ["reply"] = "rbxassetid://109788633497028",
    ["rewind"] = "rbxassetid://95205297521988",
    ["ribbon"] = "rbxassetid://94265331526851",
    ["rocket"] = "rbxassetid://87412317685854",
    ["rocking-chair"] = "rbxassetid://110420269495360",
    ["roller-coaster"] = "rbxassetid://112426178972099",
    ["rose"] = "rbxassetid://126336840238769",
    ["rotate-3d"] = "rbxassetid://76300551576392",
    ["rotate-ccw-key"] = "rbxassetid://74976035240976",
    ["rotate-ccw-square"] = "rbxassetid://90515853170424",
    ["rotate-ccw"] = "rbxassetid://110116685948665",
    ["rotate-cw-square"] = "rbxassetid://77095448159303",
    ["rotate-cw"] = "rbxassetid://84183336178654",
    ["route-off"] = "rbxassetid://106350402024079",
    ["route"] = "rbxassetid://89968303228953",
    ["router"] = "rbxassetid://102130331994471",
    ["rows-2"] = "rbxassetid://112556185960101",
    ["rows-3"] = "rbxassetid://117215586961375",
    ["rows-4"] = "rbxassetid://125646021959055",
    ["rss"] = "rbxassetid://131789058984793",
    ["ruler-dimension-line"] = "rbxassetid://70673861371412",
    ["ruler"] = "rbxassetid://81432445547423",
    ["russian-ruble"] = "rbxassetid://126357936542156",
    ["sailboat"] = "rbxassetid://87110567187540",
    ["salad"] = "rbxassetid://128864507821603",
    ["sandwich"] = "rbxassetid://104573187458917",
    ["satellite-dish"] = "rbxassetid://136742443888305",
    ["satellite"] = "rbxassetid://134967053164645",
    ["saudi-riyal"] = "rbxassetid://102282769104635",
    ["save-all"] = "rbxassetid://116946975799440",
    ["save-off"] = "rbxassetid://87085435778560",
    ["save"] = "rbxassetid://126116963775616",
    ["scale-3d"] = "rbxassetid://72414199620352",
    ["scale"] = "rbxassetid://108203682317477",
    ["scaling"] = "rbxassetid://122360365318466",
    ["scan-barcode"] = "rbxassetid://96889457154761",
    ["scan-eye"] = "rbxassetid://99244790601968",
    ["scan-face"] = "rbxassetid://109959345069668",
    ["scan-heart"] = "rbxassetid://106280819776142",
    ["scan-line"] = "rbxassetid://126544908146540",
    ["scan-qr-code"] = "rbxassetid://105409149549927",
    ["scan-search"] = "rbxassetid://80009010551347",
    ["scan-text"] = "rbxassetid://73702396787766",
    ["scan"] = "rbxassetid://123104789658180",
    ["school"] = "rbxassetid://76351530290068",
    ["scissors-line-dashed"] = "rbxassetid://122237447974173",
    ["scissors"] = "rbxassetid://118665510911274",
    ["screen-share-off"] = "rbxassetid://107677572669805",
    ["screen-share"] = "rbxassetid://85137895705653",
    ["scroll-text"] = "rbxassetid://97321022666868",
    ["scroll"] = "rbxassetid://74072101474951",
    ["search-check"] = "rbxassetid://75442076191356",
    ["search-code"] = "rbxassetid://117114794592802",
    ["search-slash"] = "rbxassetid://96483932261041",
    ["search-x"] = "rbxassetid://137319957522951",
    ["search"] = "rbxassetid://121018724060431",
    ["section"] = "rbxassetid://91732188298948",
    ["send-horizontal"] = "rbxassetid://111734392411664",
    ["send-to-back"] = "rbxassetid://75340312862253",
    ["send"] = "rbxassetid://127751956873796",
    ["separator-horizontal"] = "rbxassetid://84864453699927",
    ["separator-vertical"] = "rbxassetid://84031801478581",
    ["server-cog"] = "rbxassetid://138470287250966",
    ["server-crash"] = "rbxassetid://132810618000212",
    ["server-off"] = "rbxassetid://114048751507723",
    ["server"] = "rbxassetid://92188766517878",
    ["settings-2"] = "rbxassetid://135684703553372",
    ["settings"] = "rbxassetid://80758916183665",
    ["shapes"] = "rbxassetid://129989433311409",
    ["share-2"] = "rbxassetid://71210767962065",
    ["share"] = "rbxassetid://87340985053299",
    ["sheet"] = "rbxassetid://134902122480171",
    ["shell"] = "rbxassetid://140212943563599",
    ["shield-alert"] = "rbxassetid://114995877719925",
    ["shield-ban"] = "rbxassetid://108765041044649",
    ["shield-check"] = "rbxassetid://87354736164608",
    ["shield-ellipsis"] = "rbxassetid://114794739892123",
    ["shield-half"] = "rbxassetid://117842634172647",
    ["shield-minus"] = "rbxassetid://89965059528921",
    ["shield-off"] = "rbxassetid://133426959132690",
    ["shield-plus"] = "rbxassetid://100664857995498",
    ["shield-question-mark"] = "rbxassetid://135722075265150",
    ["shield-user"] = "rbxassetid://124832775645347",
    ["shield-x"] = "rbxassetid://73370117343811",
    ["shield"] = "rbxassetid://110987169760162",
    ["ship-wheel"] = "rbxassetid://130797795829448",
    ["ship"] = "rbxassetid://83995100553930",
    ["shirt"] = "rbxassetid://106579555405966",
    ["shopping-bag"] = "rbxassetid://71885477293226",
    ["shopping-basket"] = "rbxassetid://138646411956433",
    ["shopping-cart"] = "rbxassetid://128420521375441",
    ["shovel"] = "rbxassetid://102465000512056",
    ["shower-head"] = "rbxassetid://75884944024117",
    ["shredder"] = "rbxassetid://122125164414463",
    ["shrimp"] = "rbxassetid://102625900815307",
    ["shrink"] = "rbxassetid://90953687918880",
    ["shrub"] = "rbxassetid://127326280714343",
    ["shuffle"] = "rbxassetid://132382786975101",
    ["sigma"] = "rbxassetid://126884244870899",
    ["signal-high"] = "rbxassetid://130436670012270",
    ["signal-low"] = "rbxassetid://73674683500458",
    ["signal-medium"] = "rbxassetid://125003021367019",
    ["signal-zero"] = "rbxassetid://130045332414754",
    ["signal"] = "rbxassetid://78424889355261",
    ["signature"] = "rbxassetid://114402748013000",
    ["signpost-big"] = "rbxassetid://115780185675001",
    ["signpost"] = "rbxassetid://106584743791433",
    ["siren"] = "rbxassetid://134210267818039",
    ["skip-back"] = "rbxassetid://70466132711334",
    ["skip-forward"] = "rbxassetid://124844823753990",
    ["skull"] = "rbxassetid://137726256442333",
    ["slack"] = "rbxassetid://96089719516736",
    ["slash"] = "rbxassetid://117792185664263",
    ["slice"] = "rbxassetid://95810504278179",
    ["sliders-horizontal"] = "rbxassetid://85538382643347",
    ["sliders-vertical"] = "rbxassetid://101190569086853",
    ["smartphone-charging"] = "rbxassetid://102837532613995",
    ["smartphone-nfc"] = "rbxassetid://82326425754446",
    ["smartphone"] = "rbxassetid://96623008834511",
    ["smile-plus"] = "rbxassetid://131981881472144",
    ["smile"] = "rbxassetid://105880397565283",
    ["snail"] = "rbxassetid://70904536548363",
    ["snowflake"] = "rbxassetid://101235206534566",
    ["soap-dispenser-droplet"] = "rbxassetid://77258480479465",
    ["sofa"] = "rbxassetid://114427687218324",
    ["solar-panel"] = "rbxassetid://132448188047921",
    ["soup"] = "rbxassetid://115092551871618",
    ["space"] = "rbxassetid://87072088914178",
    ["spade"] = "rbxassetid://131444449466462",
    ["sparkle"] = "rbxassetid://111044800239623",
    ["sparkles"] = "rbxassetid://138635884129147",
    ["speaker"] = "rbxassetid://96227183003618",
    ["speech"] = "rbxassetid://87013139446349",
    ["spell-check-2"] = "rbxassetid://81556731785534",
    ["spell-check"] = "rbxassetid://91913483031334",
    ["spline-pointer"] = "rbxassetid://84842840956804",
    ["spline"] = "rbxassetid://129406685807412",
    ["split"] = "rbxassetid://105112438805988",
    ["spool"] = "rbxassetid://124541981347743",
    ["spotlight"] = "rbxassetid://77571742539344",
    ["spray-can"] = "rbxassetid://128372039366326",
    ["sprout"] = "rbxassetid://100091687832508",
    ["square-activity"] = "rbxassetid://89496630185293",
    ["square-arrow-down-left"] = "rbxassetid://108194680296901",
    ["square-arrow-down-right"] = "rbxassetid://99403846801050",
    ["square-arrow-down"] = "rbxassetid://135962519626588",
    ["square-arrow-left"] = "rbxassetid://111671474549238",
    ["square-arrow-out-down-left"] = "rbxassetid://125714881756353",
    ["square-arrow-out-down-right"] = "rbxassetid://89971003001390",
    ["square-arrow-out-up-left"] = "rbxassetid://103759986579087",
    ["square-arrow-out-up-right"] = "rbxassetid://91221896066807",
    ["square-arrow-right"] = "rbxassetid://113920471701361",
    ["square-arrow-up-left"] = "rbxassetid://112424670290693",
    ["square-arrow-up-right"] = "rbxassetid://76602291406940",
    ["square-arrow-up"] = "rbxassetid://106998604646718",
    ["square-asterisk"] = "rbxassetid://89186832353625",
    ["square-bottom-dashed-scissors"] = "rbxassetid://79076980104803",
    ["square-chart-gantt"] = "rbxassetid://104034017316411",
    ["square-check-big"] = "rbxassetid://115320390907184",
    ["square-check"] = "rbxassetid://134682053539509",
    ["square-chevron-down"] = "rbxassetid://91032307924592",
    ["square-chevron-left"] = "rbxassetid://73143404829510",
    ["square-chevron-right"] = "rbxassetid://90612077729930",
    ["square-chevron-up"] = "rbxassetid://85565910197337",
    ["square-code"] = "rbxassetid://81604576616881",
    ["square-dashed-bottom-code"] = "rbxassetid://100354801563230",
    ["square-dashed-bottom"] = "rbxassetid://101102319625624",
    ["square-dashed-kanban"] = "rbxassetid://90388067649847",
    ["square-dashed-mouse-pointer"] = "rbxassetid://121016142178467",
    ["square-dashed-top-solid"] = "rbxassetid://117157577548540",
    ["square-dashed"] = "rbxassetid://136905537847606",
    ["square-divide"] = "rbxassetid://99894657101970",
    ["square-dot"] = "rbxassetid://116613421354866",
    ["square-equal"] = "rbxassetid://110283363706707",
    ["square-function"] = "rbxassetid://86075219551088",
    ["square-kanban"] = "rbxassetid://114537101260131",
    ["square-library"] = "rbxassetid://73810931222081",
    ["square-m"] = "rbxassetid://117662700410577",
    ["square-menu"] = "rbxassetid://104067089444415",
    ["square-minus"] = "rbxassetid://116764432015770",
    ["square-mouse-pointer"] = "rbxassetid://76141850603920",
    ["square-parking-off"] = "rbxassetid://100857293535141",
    ["square-parking"] = "rbxassetid://133116656122387",
    ["square-pause"] = "rbxassetid://86608552787615",
    ["square-pen"] = "rbxassetid://120239476110475",
    ["square-percent"] = "rbxassetid://87111930314567",
    ["square-pi"] = "rbxassetid://75383328781618",
    ["square-pilcrow"] = "rbxassetid://131854284699367",
    ["square-play"] = "rbxassetid://108186325238481",
    ["square-plus"] = "rbxassetid://114713264461873",
    ["square-power"] = "rbxassetid://129240437805187",
    ["square-radical"] = "rbxassetid://132645931868292",
    ["square-round-corner"] = "rbxassetid://104592745113567",
    ["square-scissors"] = "rbxassetid://110601255612411",
    ["square-sigma"] = "rbxassetid://113231244246816",
    ["square-slash"] = "rbxassetid://105477013908757",
    ["square-split-horizontal"] = "rbxassetid://76095370148660",
    ["square-split-vertical"] = "rbxassetid://88589192032058",
    ["square-square"] = "rbxassetid://136555087357875",
    ["square-stack"] = "rbxassetid://100463396619394",
    ["square-star"] = "rbxassetid://94506958703720",
    ["square-stop"] = "rbxassetid://80018708472943",
    ["square-terminal"] = "rbxassetid://83969264476798",
    ["square-user-round"] = "rbxassetid://86484997229302",
    ["square-user"] = "rbxassetid://70771214183445",
    ["square-x"] = "rbxassetid://125136183850190",
    ["square"] = "rbxassetid://86304921356806",
    ["squares-exclude"] = "rbxassetid://102345385822324",
    ["squares-intersect"] = "rbxassetid://120869602570119",
    ["squares-subtract"] = "rbxassetid://131484650948795",
    ["squares-unite"] = "rbxassetid://96673080107843",
    ["squircle-dashed"] = "rbxassetid://129936702532522",
    ["squircle"] = "rbxassetid://82426632573807",
    ["squirrel"] = "rbxassetid://112864252085343",
    ["stamp"] = "rbxassetid://92370779813368",
    ["star-half"] = "rbxassetid://117449275562979",
    ["star-off"] = "rbxassetid://75742832732503",
    ["star"] = "rbxassetid://136141469398409",
    ["step-back"] = "rbxassetid://108672750005121",
    ["step-forward"] = "rbxassetid://126131872136145",
    ["stethoscope"] = "rbxassetid://122331031702148",
    ["sticker"] = "rbxassetid://79938203791608",
    ["sticky-note"] = "rbxassetid://111894074643919",
    ["store"] = "rbxassetid://90338129673705",
    ["stretch-horizontal"] = "rbxassetid://87665042192343",
    ["stretch-vertical"] = "rbxassetid://95265463417122",
    ["strikethrough"] = "rbxassetid://103417324549613",
    ["subscript"] = "rbxassetid://74553514785183",
    ["sun-dim"] = "rbxassetid://129141645592715",
    ["sun-medium"] = "rbxassetid://130278807964710",
    ["sun-moon"] = "rbxassetid://75752898854559",
    ["sun-snow"] = "rbxassetid://112791898014579",
    ["sun"] = "rbxassetid://110150589884127",
    ["sunrise"] = "rbxassetid://134705665494098",
    ["sunset"] = "rbxassetid://75904872203588",
    ["superscript"] = "rbxassetid://96887696590118",
    ["swatch-book"] = "rbxassetid://126786244872453",
    ["swiss-franc"] = "rbxassetid://113497920041625",
    ["switch-camera"] = "rbxassetid://76841154349737",
    ["sword"] = "rbxassetid://124448418211665",
    ["swords"] = "rbxassetid://81872698913435",
    ["syringe"] = "rbxassetid://123891270479254",
    ["table-2"] = "rbxassetid://95751552281545",
    ["table-cells-merge"] = "rbxassetid://95363715175258",
    ["table-cells-split"] = "rbxassetid://114799086088649",
    ["table-columns-split"] = "rbxassetid://111011625447949",
    ["table-of-contents"] = "rbxassetid://135044763275414",
    ["table-properties"] = "rbxassetid://125062886015372",
    ["table-rows-split"] = "rbxassetid://96443733673997",
    ["table"] = "rbxassetid://109109148250737",
    ["tablet-smartphone"] = "rbxassetid://133680859813404",
    ["tablet"] = "rbxassetid://128403991264386",
    ["tablets"] = "rbxassetid://80835787970735",
    ["tag"] = "rbxassetid://129104970103940",
    ["tags"] = "rbxassetid://107179263080798",
    ["tally-1"] = "rbxassetid://115301298241643",
    ["tally-2"] = "rbxassetid://110363186864027",
    ["tally-3"] = "rbxassetid://97655344572540",
    ["tally-4"] = "rbxassetid://102633494371890",
    ["tally-5"] = "rbxassetid://88031817475886",
    ["tangent"] = "rbxassetid://123263132981724",
    ["target"] = "rbxassetid://87563802520297",
    ["telescope"] = "rbxassetid://91755049143647",
    ["tent-tree"] = "rbxassetid://76698322463977",
    ["tent"] = "rbxassetid://109779587826330",
    ["terminal"] = "rbxassetid://106783148545356",
    ["test-tube-diagonal"] = "rbxassetid://75662704378840",
    ["test-tube"] = "rbxassetid://98801015650164",
    ["test-tubes"] = "rbxassetid://92555361447433",
    ["text-align-center"] = "rbxassetid://84051028246390",
    ["text-align-end"] = "rbxassetid://130041738343555",
    ["text-align-justify"] = "rbxassetid://80279880143030",
    ["text-align-start"] = "rbxassetid://134489585487649",
    ["text-cursor-input"] = "rbxassetid://107551944047171",
    ["text-cursor"] = "rbxassetid://115984654447300",
    ["text-initial"] = "rbxassetid://129458097472087",
    ["text-quote"] = "rbxassetid://139278366448736",
    ["text-search"] = "rbxassetid://92345384671606",
    ["text-select"] = "rbxassetid://117087320884956",
    ["text-wrap"] = "rbxassetid://114804318314018",
    ["theater"] = "rbxassetid://108558145549163",
    ["thermometer-snowflake"] = "rbxassetid://121876188028425",
    ["thermometer-sun"] = "rbxassetid://106693240074310",
    ["thermometer"] = "rbxassetid://106546011492311",
    ["thumbs-down"] = "rbxassetid://87794009914015",
    ["thumbs-up"] = "rbxassetid://111137070767020",
    ["ticket-check"] = "rbxassetid://105428777212507",
    ["ticket-minus"] = "rbxassetid://78966299769328",
    ["ticket-percent"] = "rbxassetid://80834774406405",
    ["ticket-plus"] = "rbxassetid://110086734392189",
    ["ticket-slash"] = "rbxassetid://89045681172265",
    ["ticket-x"] = "rbxassetid://88674114109926",
    ["ticket"] = "rbxassetid://126527071492145",
    ["tickets-plane"] = "rbxassetid://100367018248695",
    ["tickets"] = "rbxassetid://135268612687833",
    ["timer-off"] = "rbxassetid://110916370767271",
    ["timer-reset"] = "rbxassetid://110052125369932",
    ["timer"] = "rbxassetid://85473888890506",
    ["toggle-left"] = "rbxassetid://85887872573050",
    ["toggle-right"] = "rbxassetid://90411952142550",
    ["toilet"] = "rbxassetid://80930782432931",
    ["tool-case"] = "rbxassetid://87533537832522",
    ["tornado"] = "rbxassetid://88358291515768",
    ["torus"] = "rbxassetid://70855707283051",
    ["touchpad-off"] = "rbxassetid://78784008075456",
    ["touchpad"] = "rbxassetid://74882354908014",
    ["tower-control"] = "rbxassetid://95937619060532",
    ["toy-brick"] = "rbxassetid://86293483924633",
    ["tractor"] = "rbxassetid://103376704722051",
    ["traffic-cone"] = "rbxassetid://74110220470369",
    ["train-front-tunnel"] = "rbxassetid://105194827005114",
    ["train-front"] = "rbxassetid://125237934215370",
    ["train-track"] = "rbxassetid://77451032453723",
    ["tram-front"] = "rbxassetid://93315182364998",
    ["transgender"] = "rbxassetid://135530817673639",
    ["trash-2"] = "rbxassetid://109843431391323",
    ["trash"] = "rbxassetid://106723740584310",
    ["tree-deciduous"] = "rbxassetid://123124389219004",
    ["tree-palm"] = "rbxassetid://103846705893963",
    ["tree-pine"] = "rbxassetid://124662547202594",
    ["trees"] = "rbxassetid://121203841375919",
    ["trello"] = "rbxassetid://130987241149527",
    ["trending-down"] = "rbxassetid://139309232226438",
    ["trending-up-down"] = "rbxassetid://85083293981691",
    ["trending-up"] = "rbxassetid://81819858538839",
    ["triangle-alert"] = "rbxassetid://125920361880643",
    ["triangle-dashed"] = "rbxassetid://124324079103935",
    ["triangle-right"] = "rbxassetid://116930791412791",
    ["triangle"] = "rbxassetid://126330486745540",
    ["trophy"] = "rbxassetid://131545003268773",
    ["truck-electric"] = "rbxassetid://111873446387359",
    ["truck"] = "rbxassetid://86662707764771",
    ["turkish-lira"] = "rbxassetid://114589876174070",
    ["turntable"] = "rbxassetid://129870346487856",
    ["turtle"] = "rbxassetid://118295081560334",
    ["tv-minimal-play"] = "rbxassetid://99201833426972",
    ["tv-minimal"] = "rbxassetid://100382201729427",
    ["tv"] = "rbxassetid://135687724791776",
    ["twitch"] = "rbxassetid://71383308134888",
    ["twitter"] = "rbxassetid://88791703276842",
    ["type-outline"] = "rbxassetid://80108627791690",
    ["type"] = "rbxassetid://133543553793564",
    ["umbrella-off"] = "rbxassetid://72395143739955",
    ["umbrella"] = "rbxassetid://127502210274589",
    ["underline"] = "rbxassetid://123709229216544",
    ["undo-2"] = "rbxassetid://113885292059932",
    ["undo-dot"] = "rbxassetid://132055277744844",
    ["undo"] = "rbxassetid://111258459077271",
    ["unfold-horizontal"] = "rbxassetid://117128358526398",
    ["unfold-vertical"] = "rbxassetid://116593025265499",
    ["ungroup"] = "rbxassetid://106674800451003",
    ["university"] = "rbxassetid://84652528263642",
    ["unlink-2"] = "rbxassetid://128131898892572",
    ["unlink"] = "rbxassetid://139835795227752",
    ["unplug"] = "rbxassetid://90171381619874",
    ["upload"] = "rbxassetid://138212042425501",
    ["usb"] = "rbxassetid://117230058949613",
    ["user-check"] = "rbxassetid://81775205032725",
    ["user-cog"] = "rbxassetid://92795491530865",
    ["user-lock"] = "rbxassetid://78892639693821",
    ["user-minus"] = "rbxassetid://126976941957511",
    ["user-pen"] = "rbxassetid://87445472574836",
    ["user-plus"] = "rbxassetid://118514469915884",
    ["user-round-check"] = "rbxassetid://118794737621941",
    ["user-round-cog"] = "rbxassetid://78239503290053",
    ["user-round-minus"] = "rbxassetid://98944176636447",
    ["user-round-pen"] = "rbxassetid://108155244324878",
    ["user-round-plus"] = "rbxassetid://113301899567470",
    ["user-round-search"] = "rbxassetid://71565774381870",
    ["user-round-x"] = "rbxassetid://122367980560930",
    ["user-round"] = "rbxassetid://136485052187963",
    ["user-search"] = "rbxassetid://101335649828115",
    ["user-star"] = "rbxassetid://98777846316000",
    ["user-x"] = "rbxassetid://139748155894754",
    ["user"] = "rbxassetid://81589895647169",
    ["users-round"] = "rbxassetid://103005444008339",
    ["users"] = "rbxassetid://115398113982385",
    ["utensils-crossed"] = "rbxassetid://109520762270383",
    ["utensils"] = "rbxassetid://139952569804235",
    ["utility-pole"] = "rbxassetid://101965541238242",
    ["variable"] = "rbxassetid://104743088438151",
    ["vault"] = "rbxassetid://108049164599845",
    ["vector-square"] = "rbxassetid://86713728565344",
    ["vegan"] = "rbxassetid://119489190688082",
    ["venetian-mask"] = "rbxassetid://102636443033920",
    ["venus-and-mars"] = "rbxassetid://120227752103771",
    ["venus"] = "rbxassetid://82891342220859",
    ["vibrate-off"] = "rbxassetid://113446447326246",
    ["vibrate"] = "rbxassetid://108330910738733",
    ["video-off"] = "rbxassetid://132239189859305",
    ["video"] = "rbxassetid://107587444636945",
    ["videotape"] = "rbxassetid://114816894323398",
    ["view"] = "rbxassetid://118717253976805",
    ["voicemail"] = "rbxassetid://134313454010227",
    ["volleyball"] = "rbxassetid://83889351124153",
    ["volume-1"] = "rbxassetid://98514588731639",
    ["volume-2"] = "rbxassetid://89344380902620",
    ["volume-off"] = "rbxassetid://103047478058767",
    ["volume-x"] = "rbxassetid://139252359189540",
    ["volume"] = "rbxassetid://103236289817396",
    ["vote"] = "rbxassetid://89409762851246",
    ["wallet-cards"] = "rbxassetid://129728715308337",
    ["wallet-minimal"] = "rbxassetid://137800448816116",
    ["wallet"] = "rbxassetid://132331555762628",
    ["wallpaper"] = "rbxassetid://74682121235494",
    ["wand-sparkles"] = "rbxassetid://82546429942392",
    ["wand"] = "rbxassetid://114580617777835",
    ["warehouse"] = "rbxassetid://78388887451080",
    ["washing-machine"] = "rbxassetid://104194127573858",
    ["watch"] = "rbxassetid://130544621618405",
    ["waves-ladder"] = "rbxassetid://101808619355514",
    ["waves"] = "rbxassetid://96340135183647",
    ["waypoints"] = "rbxassetid://102450133666017",
    ["webcam"] = "rbxassetid://104148487911129",
    ["webhook-off"] = "rbxassetid://96370548093471",
    ["webhook"] = "rbxassetid://112812457747322",
    ["weight"] = "rbxassetid://103860559844854",
    ["wheat-off"] = "rbxassetid://133294844612307",
    ["wheat"] = "rbxassetid://85261952080359",
    ["whole-word"] = "rbxassetid://90111083954485",
    ["wifi-cog"] = "rbxassetid://110500263326209",
    ["wifi-high"] = "rbxassetid://81954601342139",
    ["wifi-low"] = "rbxassetid://138217335635913",
    ["wifi-off"] = "rbxassetid://74113634330106",
    ["wifi-pen"] = "rbxassetid://91290205064712",
    ["wifi-sync"] = "rbxassetid://84043971055177",
    ["wifi-zero"] = "rbxassetid://124286465246123",
    ["wifi"] = "rbxassetid://104669375183960",
    ["wind-arrow-down"] = "rbxassetid://127753987414870",
    ["wind"] = "rbxassetid://114551690399915",
    ["wine-off"] = "rbxassetid://108294164302317",
    ["wine"] = "rbxassetid://115743721332829",
    ["workflow"] = "rbxassetid://99186544029189",
    ["worm"] = "rbxassetid://115752311548091",
    ["wrench"] = "rbxassetid://112148279212860",
    ["x"] = "rbxassetid://110786993356448",
    ["youtube"] = "rbxassetid://123663668456341",
    ["zap-off"] = "rbxassetid://81385483183652",
    ["zap"] = "rbxassetid://130551565616516",
    ["zoom-in"] = "rbxassetid://127956924984803",
    ["zoom-out"] = "rbxassetid://108334162607319",
    ["balloon"] = "rbxassetid://97489111621526",
    ["beef-off"] = "rbxassetid://99869959725200",
    ["book-search"] = "rbxassetid://132585409504950",
    ["calendars"] = "rbxassetid://130944763042289",
    ["cannabis-off"] = "rbxassetid://101938500363812",
    ["cctv-off"] = "rbxassetid://75925370187295",
    ["cigarette"] = "rbxassetid://137149549886852",
    ["circle-pile"] = "rbxassetid://116353155251541",
    ["cloud-backup"] = "rbxassetid://111649579696132",
    ["cloud-sync"] = "rbxassetid://79393911188593",
    ["database-search"] = "rbxassetid://92017137080138",
    ["ellipse"] = "rbxassetid://71559658267482",
    ["fingerprint-pattern"] = "rbxassetid://80934710831288",
    ["fishing-hook"] = "rbxassetid://121038780855899",
    ["fishing-rod"] = "rbxassetid://71754848048049",
    ["form"] = "rbxassetid://72999643971000",
    ["git-merge-conflict"] = "rbxassetid://85677801675703",
    ["globe-off"] = "rbxassetid://77775243585824",
    ["globe-x"] = "rbxassetid://109268097029296",
    ["hd"] = "rbxassetid://71682790698278",
    ["image"] = "rbxassetid://112751259236831",
    ["layers-plus"] = "rbxassetid://77587765623057",
    ["lens-concave"] = "rbxassetid://94819631937027",
    ["lens-convex"] = "rbxassetid://74736504195474",
    ["line-dot-right-horizontal"] = "rbxassetid://104718593155221",
    ["line-style"] = "rbxassetid://90176717785772",
    ["map-pin-search"] = "rbxassetid://89065012915078",
    ["message-circle-check"] = "rbxassetid://132772297689418",
    ["message-square-check"] = "rbxassetid://125789987055668",
    ["metronome"] = "rbxassetid://101991829345965",
    ["mirror-rectangular"] = "rbxassetid://109046769760336",
    ["mirror-round"] = "rbxassetid://121534049429097",
    ["mouse-left"] = "rbxassetid://99144293708743",
    ["mouse-right"] = "rbxassetid://88331710212594",
    ["printer-x"] = "rbxassetid://103002721801548",
    ["radio-off"] = "rbxassetid://80359258046586",
    ["road"] = "rbxassetid://120251329173530",
    ["scooter"] = "rbxassetid://100035452787934",
    ["search-alert"] = "rbxassetid://127597984617505",
    ["shelving-unit"] = "rbxassetid://80116568514793",
    ["shield-cog-corner"] = "rbxassetid://111694066132698",
    ["shield-cog"] = "rbxassetid://129235695057857",
    ["sport-shoe"] = "rbxassetid://120495992692630",
    ["square-arrow-right-enter"] = "rbxassetid://138867831495334",
    ["square-arrow-right-exit"] = "rbxassetid://133688575845430",
    ["square-centerline-dashed-horizontal"] = "rbxassetid://77780104374341",
    ["square-centerline-dashed-vertical"] = "rbxassetid://107878435803525",
    ["stone"] = "rbxassetid://135161057497830",
    ["toolbox"] = "rbxassetid://85341033903792",
    ["towel-rack"] = "rbxassetid://125223915620991",
    ["user-key"] = "rbxassetid://105403041782190",
    ["user-round-key"] = "rbxassetid://124547549008939",
    ["van"] = "rbxassetid://122066377022942",
    ["waves-arrow-down"] = "rbxassetid://129215220911792",
    ["waves-arrow-up"] = "rbxassetid://102314705716217",
    ["weight-tilde"] = "rbxassetid://112081212176951",
    ["x-line-top"] = "rbxassetid://140592656289509",
    ["zodiac-aquarius"] = "rbxassetid://74560047770362",
    ["zodiac-aries"] = "rbxassetid://73255859670234",
    ["zodiac-cancer"] = "rbxassetid://131985162532947",
    ["zodiac-capricorn"] = "rbxassetid://97859568140652",
    ["zodiac-gemini"] = "rbxassetid://80997588122992",
    ["zodiac-leo"] = "rbxassetid://75509406718106",
    ["zodiac-libra"] = "rbxassetid://113222735060218",
    ["zodiac-ophiuchus"] = "rbxassetid://129180108892480",
    ["zodiac-pisces"] = "rbxassetid://95845819440327",
    ["zodiac-sagittarius"] = "rbxassetid://82651026742181",
    ["zodiac-scorpio"] = "rbxassetid://113640924054631",
    ["zodiac-taurus"] = "rbxassetid://123053219704400",
    ["zodiac-virgo"] = "rbxassetid://99462994613661",
}

-- Accepts an icon name ("house"), an asset id string or a number
local function GetIcon(icon)
    if not icon or icon == "" then return nil end
    if type(icon) == "number" then return "rbxassetid://" .. icon end
    if icon:find("^rbxasset") or icon:find("^http") then return icon end
    return Icons[icon] or Icons[string.lower(icon)]
end

---------------------------------------------------------------------
-- Library
---------------------------------------------------------------------
local Library = {}
Library.Icons = Icons
Library.GetIcon = GetIcon -- Library.GetIcon("check") -> asset id string
Library.Theme = Theme
Library.Presets = PRESETS

function Library:CreateWindow(opts)
    opts = opts or {}

    -- Close an older copy of the hub
    local env = (getgenv and getgenv()) or _G
    if env.__StuxHub and env.__StuxHub.Destroy then
        pcall(function() env.__StuxHub:Destroy() end)
    end

    local Window = {
        Name        = opts.Title or "Stux Hub",
        ToggleKey   = opts.ToggleKey or Enum.KeyCode.RightControl,
        ConfigFile  = opts.ConfigFile or "StuxHub_Config.json",
        Flags       = {},
        Connections = {},
        Tabs        = {},
        Floats      = {},
        Minimized   = false,
        _saved      = {},
        _hooks      = {},   -- re-run when the theme color changes
        _anims      = {},   -- animated gradients / effects
        _keybinds   = {},
        _kbIds      = {},
        _destroyHooks = {},
        _visible    = false,
    }
    env.__StuxHub = Window

    -----------------------------------------------------------------
    -- Config (readfile / writefile)
    -----------------------------------------------------------------
    function Window:_load()
        if not (readfile and isfile) then return end
        pcall(function()
            if isfile(self.ConfigFile) then
                local data = HttpService:JSONDecode(readfile(self.ConfigFile))
                if type(data) == "table" then self._saved = data end
            end
        end)
    end

    function Window:_flush()
        if not writefile then return end
        local out = {}
        for k, v in pairs(self._saved) do out[k] = v end
        for k, v in pairs(self.Flags) do out[k] = v end
        -- Drop values that can't be saved as JSON
        for k, v in pairs(out) do
            if not pcall(HttpService.JSONEncode, HttpService, { v }) then out[k] = nil end
        end
        pcall(function()
            writefile(self.ConfigFile, HttpService:JSONEncode(out))
        end)
    end

    -- Read a saved value (or the default) and register it as a flag
    function Window:_get(id, default)
        local v = self._saved[id]
        if v == nil then v = default end
        self.Flags[id] = v
        return v
    end

    -- Store a value; the file is written at most once per second
    function Window:_set(id, value)
        self.Flags[id] = value
        self._saved[id] = value
        if not writefile or self._saveQueued then return end
        self._saveQueued = true
        task.delay(1, function()
            self._saveQueued = false
            self:_flush()
        end)
    end

    function Window:_connect(signal, fn)
        local c = signal:Connect(fn)
        table.insert(self.Connections, c)
        return c
    end

    -- Keep a property synced with a theme key (updates on theme change)
    function Window:_bind(inst, prop, key)
        inst[prop] = Theme[key]
        table.insert(self._hooks, function()
            inst[prop] = Theme[key]
        end)
    end

    -- Accent gradient that follows the theme; strokes also rotate
    function Window:_grad(inst, rot, shimmer)
        local useShimmer = shimmer ~= false
        local g = Create("UIGradient", {
            Color = AccentSeq(useShimmer),
            Rotation = rot or 0,
            Parent = inst,
        })
        table.insert(self._hooks, function()
            g.Color = AccentSeq(useShimmer)
        end)
        if inst:IsA("UIStroke") then
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.5, 0.55),
                NumberSequenceKeypoint.new(1, 0),
            })
            table.insert(self._anims, { kind = "rot", g = g, r0 = math.random(0, 359), spd = 55 + math.random() * 35 })
        end
        return g
    end

    Window:_load()

    -- Saved open key
    do
        local savedKey = Window:_get("ui/togglekey", "")
        if savedKey ~= "" then
            pcall(function() Window.ToggleKey = Enum.KeyCode[savedKey] or Window.ToggleKey end)
        end
    end

    -----------------------------------------------------------------
    -- Theme storage
    -- The theme lives in its own small file and is written on every change.
    -- What is saved is only the STARTING theme: picking another one in the
    -- Settings tab (or calling SetTheme / SetAccentColors) applies right away
    -- and overwrites it. A missing or corrupt file falls back to the default.
    -----------------------------------------------------------------
    local THEME_FILE = (tostring(Window.ConfigFile):gsub("%.json$", "")) .. "_Theme.json"

    local function validRGB(t)
        return type(t) == "table" and tonumber(t[1]) ~= nil and tonumber(t[2]) ~= nil and tonumber(t[3]) ~= nil
    end
    local function toColor(t)
        return Color3.fromRGB(
            math.clamp(tonumber(t[1]) or 0, 0, 255),
            math.clamp(tonumber(t[2]) or 0, 0, 255),
            math.clamp(tonumber(t[3]) or 0, 0, 255)
        )
    end
    local function rgbOf(c)
        return { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) }
    end

    -- Valid { name, c1, c2 } from the theme file, or nil (missing / corrupt)
    local function readThemeFile()
        if not (readfile and isfile) then return nil end
        local ok, data = pcall(function()
            if not isfile(THEME_FILE) then return nil end
            return HttpService:JSONDecode(readfile(THEME_FILE))
        end)
        if not ok or type(data) ~= "table" or type(data.name) ~= "string" then return nil end
        if data.name == "Custom" then
            if validRGB(data.c1) and validRGB(data.c2) then return data end
            return nil
        end
        if PRESETS[data.name] then return data end
        return nil
    end

    function Window:_writeThemeFile()
        if not writefile then return end
        pcall(function()
            writefile(THEME_FILE, HttpService:JSONEncode({
                name = self._accentName,
                c1 = rgbOf(Theme.Accent),
                c2 = rgbOf(Theme.Accent2),
            }))
        end)
    end

    -- now = true writes at once (preset change); otherwise a short trailing
    -- write so dragging a color picker does not hit the disk every frame
    function Window:_saveTheme(now)
        self:_set("ui/accent", self._accentName)
        if self._accentName == "Custom" then
            self:_set("ui/accentRGB", rgbOf(Theme.Accent))
            self:_set("ui/accent2RGB", rgbOf(Theme.Accent2))
        else
            self:_set("ui/accentRGB", false)
            self:_set("ui/accent2RGB", false)
        end
        if now then
            self._themeQueued = false
            self:_writeThemeFile()
            return
        end
        if self._themeQueued then return end
        self._themeQueued = true
        task.delay(0.2, function()
            if not self._themeQueued then return end
            self._themeQueued = false
            self:_writeThemeFile()
        end)
    end
    table.insert(Window._destroyHooks, function()
        Window:_writeThemeFile()
        Window:_flush()
    end)

    -- Starting theme: theme file > old config keys > opts.Theme > "Stux"
    do
        local default = (opts.Theme and PRESETS[opts.Theme]) and opts.Theme or "Stux"
        local name, c1, c2 = default, nil, nil
        local data = readThemeFile()
        if data then
            name = data.name
            if name == "Custom" then c1, c2 = toColor(data.c1), toColor(data.c2) end
        else
            -- Older config files kept the theme under ui/accent
            local oldName = Window._saved["ui/accent"]
            local r1, r2 = Window._saved["ui/accentRGB"], Window._saved["ui/accent2RGB"]
            if oldName == "Custom" and validRGB(r1) and validRGB(r2) then
                name, c1, c2 = "Custom", toColor(r1), toColor(r2)
            elseif type(oldName) == "string" and PRESETS[oldName] then
                name = oldName
            end
        end
        if name == "Custom" then
            Theme.Accent, Theme.Accent2 = c1, c2
        else
            Theme.Accent, Theme.Accent2 = PRESETS[name][1], PRESETS[name][2]
        end
        Window._accentName = name
        Window.Flags["ui/accent"] = name
    end

    -- Scale + size
    local vp = Viewport()
    Window._defScale = opts.Scale or (TOUCH and math.clamp(vp.Y / 480, 0.6, 0.85) or 1)
    Window._scale = math.clamp(Window:_get("ui/scale", Window._defScale), MIN_SCALE, MAX_SCALE)
    -- Panels (floating panels + steal bar) have their own scale (slider in Settings);
    -- width and height are also changed with the corner grip
    Window._panelScale = math.clamp(Window:_get("ui/panelscale", opts.PanelScale or Window._defScale), MIN_SCALE, MAX_SCALE)
    -- Transparency (Serty style): 0-100 %, saved in config
    Window._alpha = math.clamp(tonumber(Window:_get("ui/alpha", opts.Transparency or 0)) or 0, 0, 100) / 100
    Window._bgRec = setmetatable({}, { __mode = "k" })
    Window._txtRec = setmetatable({}, { __mode = "k" })

    local HEADER_H = TOUCH and 48 or 46
    local SIDEBAR_W = TOUCH and 120 or 140
    Window._defSize = Vector2.new(opts.Width or (TOUCH and 440 or 560), opts.Height or (TOUCH and 300 or 400))
    Window._minSize = Vector2.new(380, 240)
    Window._maxSize = Vector2.new(900, 800)

    local W, H = Window._defSize.X, Window._defSize.Y
    do
        local s = Window._saved["size/main"]
        if type(s) == "table" and s[1] and s[2] then W, H = s[1], s[2] end
    end
    W = math.clamp(W, Window._minSize.X, Window._maxSize.X)
    H = math.clamp(H, Window._minSize.Y, Window._maxSize.Y)
    Window._W, Window._H = W, H

    -----------------------------------------------------------------
    -- ScreenGui + roots
    -----------------------------------------------------------------
    local Gui = Create("ScreenGui", {
        Name = "StuxHub",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 999,
    })
    Mount(Gui)
    Window.Gui = Gui

    -----------------------------------------------------------------
    -- Transparency (ported from Serty)
    -- Every dark background in the GUI fades by the same amount,
    -- accent colored parts stay solid, and text gets a soft black
    -- outline when it is very see-through so it stays readable.
    -----------------------------------------------------------------
    local function lum(c)
        return c.R * 0.299 + c.G * 0.587 + c.B * 0.114
    end
    -- A background counts as dark when its final color is dark.
    -- Cards and bars use a white background tinted by a UIGradient,
    -- so the gradient colors are checked too.
    local function bgIsDark(inst)
        local c = inst.BackgroundColor3
        local grad = inst:FindFirstChildWhichIsA("UIGradient")
        if grad then
            local brightest = 0
            for _, kp in ipairs(grad.Color.Keypoints) do
                local v = kp.Value
                brightest = math.max(brightest, lum(Color3.new(c.R * v.R, c.G * v.G, c.B * v.B)))
            end
            return brightest <= 0.3
        end
        return lum(c) <= 0.3
    end
    local function strokeFor(a)
        if a <= 0.35 then return 1 end
        return 1 - 0.65 * math.clamp((a - 0.35) / 0.5, 0, 1)
    end

    function Window:_applyBg(inst, rec)
        local a = self._alpha
        local target = rec.normal
        if a > 0 and rec.normal < 1 and bgIsDark(inst) then
            target = a + rec.normal * (1 - a)
        end
        rec.applied = target
        inst.BackgroundTransparency = target
    end

    function Window:_applyStroke(inst)
        if not self._txtRec[inst] then return end
        local st = strokeFor(self._alpha)
        if st >= 1 then
            inst.TextStrokeTransparency = 1
        else
            inst.TextStrokeColor3 = Color3.new(0, 0, 0)
            inst.TextStrokeTransparency = st
        end
    end

    function Window:_alphaRegister(inst)
        if not inst:IsA("GuiObject") or self._bgRec[inst] then return end
        local rec = { normal = inst.BackgroundTransparency, applied = inst.BackgroundTransparency }
        self._bgRec[inst] = rec
        -- Keep tweens/hover working: a new value becomes the "normal" one
        inst:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
            if math.abs(inst.BackgroundTransparency - rec.applied) < 1e-6 then return end
            rec.normal = inst.BackgroundTransparency
            self:_applyBg(inst, rec)
        end)
        if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            if inst.TextStrokeTransparency >= 1 then
                self._txtRec[inst] = true
                self:_applyStroke(inst)
            end
        end
        if self._alpha > 0 then self:_applyBg(inst, rec) end
    end

    -- pct: 0 = solid, 100 = fully see-through
    function Window:SetTransparency(pct, fromSlider)
        local a = math.clamp((tonumber(pct) or 0) / 100, 0, 1)
        self._alpha = a
        for inst, rec in pairs(self._bgRec) do
            if inst.Parent then self:_applyBg(inst, rec) end
        end
        for inst in pairs(self._txtRec) do
            if inst.Parent then self:_applyStroke(inst) end
        end
        if not fromSlider then
            self:_set("ui/alpha", a * 100)
            if self._transpSlider then self._transpSlider:Set(a * 100, true) end
        end
    end
    Window.SetAlpha = Window.SetTransparency

    -- Re-check a frame when its gradient is added or recolored
    local function refreshParent(grad)
        local par = grad.Parent
        local rec = par and Window._bgRec[par]
        if rec then Window:_applyBg(par, rec) end
    end
    Gui.DescendantAdded:Connect(function(d)
        if d:IsA("UIGradient") then
            refreshParent(d)
            d:GetPropertyChangedSignal("Color"):Connect(function() refreshParent(d) end)
            return
        end
        Window:_alphaRegister(d)
    end)

    local Root = Create("Frame", {
        Name = "Root",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        Parent = Gui,
    })
    local FloatRoot = Create("Frame", {
        Name = "Floats",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = Gui,
    })

    -----------------------------------------------------------------
    -- Animator (one loop for every effect, ~40 fps)
    -----------------------------------------------------------------
    do
        local t0, acc = os.clock(), 0
        Window:_connect(RunService.RenderStepped, function(dt)
            acc += dt
            if acc < 1 / 40 then return end
            acc = 0
            local t = os.clock() - t0
            local list = Window._anims
            for i = #list, 1, -1 do
                local r = list[i]
                local ref = r.g or r.inst
                if not ref or not ref.Parent then
                    table.remove(list, i)
                else
                    if r.inRoot == nil then r.inRoot = ref:IsDescendantOf(Root) end
                    -- Skip work for hidden window parts
                    if (Window._visible or not r.inRoot) and (not r.gate or r.gate()) then
                        if r.kind == "rot" then
                            r.g.Rotation = (r.r0 + t * r.spd) % 360
                        elseif r.kind == "slide" then
                            r.g.Offset = Vector2.new(math.sin(t * r.spd) * 0.5, 0)
                        elseif r.kind == "scan" then
                            local x = ((t * 0.32) % 1.7) - 0.3
                            r.inst.Position = UDim2.new(x, 0, 0, 0)
                        elseif r.kind == "pulse" then
                            r.inst.BackgroundTransparency = r.lo + (r.hi - r.lo) * (0.5 + 0.5 * math.sin(t * r.spd + r.ph))
                        elseif r.kind == "orbit" then
                            local a = t * r.spd
                            r.inst.Position = UDim2.new(0.5, math.cos(a) * r.rad, 0.5, math.sin(a) * r.rad)
                        end
                    end
                end
            end
        end)
    end

    -----------------------------------------------------------------
    -- Main window
    -----------------------------------------------------------------
    local defPos = UDim2.fromOffset(
        math.max(8, (vp.X - W * Window._scale) / 2),
        math.max(8, (vp.Y - H * Window._scale) / 2)
    )
    Window._defPos = defPos
    local startPos = defPos
    do
        local p = Window._saved["pos/main"]
        if type(p) == "table" and p[1] and p[2] then
            startPos = UDim2.fromOffset(
                math.clamp(p[1], -W * Window._scale + 70, vp.X - 70),
                math.clamp(p[2], 0, vp.Y - 40)
            )
        end
    end

    -- Main window v3: big radius, layered soft shadow, fine border
    local MAIN_R = 18
    local MainShadow = Create("Frame", {
        Name = "MainShadow",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 0),
        Parent = Root,
    })
    do
        for i, def in ipairs({ { 3, 0.8 }, { 8, 0.88 }, { 16, 0.94 } }) do -- { spread, transparency }
            local l = Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 4 + i * 2),
                Size = UDim2.new(1, def[1] * 2, 1, def[1] * 2),
                BackgroundColor3 = Color3.new(0, 0, 0),
                BackgroundTransparency = def[2],
                BorderSizePixel = 0,
                Parent = MainShadow,
            })
            Corner(l, MAIN_R + def[1])
        end
    end

    local Main = Create("Frame", {
        Name = "Main",
        Position = startPos,
        Size = UDim2.fromOffset(W, H),
        BackgroundColor3 = Theme.Black,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = Root,
    })
    Corner(Main, MAIN_R)
    -- Very soft vertical falloff (flatter than before)
    Create("UIGradient", {
        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(214, 220, 224)),
        Rotation = 90,
        Parent = Main,
    })
    -- Thin accent border, softened so it frames instead of shouting
    local mainStroke = Stroke(Main, Color3.new(1, 1, 1), 1.4)
    mainStroke.Transparency = 0.3
    Window:_grad(mainStroke, 45)
    local MainScale = Create("UIScale", { Scale = Window._scale, Parent = Main })
    Window.Main = Main

    -- Shadow follows the window (position, size, scale, visibility)
    local function syncMainShadow()
        local rp = Root.AbsolutePosition
        MainShadow.Position = UDim2.fromOffset(Main.AbsolutePosition.X - rp.X, Main.AbsolutePosition.Y - rp.Y)
        MainShadow.Size = UDim2.fromOffset(Main.AbsoluteSize.X, Main.AbsoluteSize.Y)
        MainShadow.Visible = Main.Visible
    end
    Main:GetPropertyChangedSignal("AbsolutePosition"):Connect(syncMainShadow)
    Main:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncMainShadow)
    Main:GetPropertyChangedSignal("Visible"):Connect(syncMainShadow)
    task.defer(syncMainShadow)

    -----------------------------------------------------------------
    -- Header
    -----------------------------------------------------------------
    local Header = Create("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, HEADER_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = Main,
    })
    -- Header fill: rounded top, the bottom corners are clipped away.
    -- One single frame so transparency looks even (no double layer).
    local HeaderFill = Create("Frame", {
        Name = "Fill",
        Size = UDim2.new(1, 0, 0, HEADER_H + 14),
        BackgroundColor3 = Theme.BgPanel,
        BorderSizePixel = 0,
        ZIndex = 0,
        Parent = Header,
    })
    Corner(HeaderFill, MAIN_R)
    -- Thin light edge along the top (depth, same as the floating panels)
    Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 1),
        Size = UDim2.new(1, -MAIN_R * 2, 0, 1),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.9,
        BorderSizePixel = 0,
        ZIndex = 1,
        Parent = Header,
    })

    -- Light sweep moving across the header
    local scan = Create("Frame", {
        Size = UDim2.new(0.22, 0, 1, 0),
        Position = UDim2.new(-0.3, 0, 0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.96,
        BorderSizePixel = 0,
        ZIndex = 0,
        Parent = Header,
    })
    Create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Parent = scan,
    })
    table.insert(Window._anims, { kind = "scan", inst = scan })

    local logoImage = GetIcon(opts.LogoImage or IMAGES.Logo)
    local titleImage = GetIcon(opts.TitleImage or IMAGES.Title)

    if logoImage then
        -- Logo: "S" image with a soft accent glow behind it
        local logoGlow = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 27, 0.5, 0),
            Size = UDim2.fromOffset(26, 26),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.85,
            ZIndex = 1,
            Parent = Header,
        })
        Corner(logoGlow, UDim.new(1, 0))
        Window:_bind(logoGlow, "BackgroundColor3", "Accent")
        table.insert(Window._anims, { kind = "pulse", inst = logoGlow, lo = 0.75, hi = 0.95, spd = 2, ph = 0 })
        Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 27, 0.5, 0),
            Size = UDim2.fromOffset(38, 38),
            BackgroundTransparency = 1,
            Image = logoImage,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 2,
            Parent = Header,
        })
    else
        -- Fallback logo: dark orb, rotating ring, "S" and an orbiting soul
        local Logo = Create("Frame", {
            Size = UDim2.fromOffset(30, 30),
            Position = UDim2.new(0, 10, 0.5, -15),
            BackgroundColor3 = Theme.Black,
            ZIndex = 2,
            Parent = Header,
        })
        Corner(Logo, UDim.new(1, 0))
        Window:_grad(Stroke(Logo, Color3.new(1, 1, 1), 2), 0)
        local logoLetter = Create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "S",
            Font = FONT_BOLD,
            TextSize = 17,
            TextColor3 = Color3.new(1, 1, 1),
            ZIndex = 2,
            Parent = Logo,
        })
        Window:_grad(logoLetter, 90)
        local soul = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = Theme.Accent2,
            ZIndex = 3,
            Parent = Logo,
        })
        Corner(soul, UDim.new(1, 0))
        Window:_bind(soul, "BackgroundColor3", "Accent2")
        table.insert(Window._anims, { kind = "orbit", inst = soul, spd = 2.2, rad = 17 })
    end

    if titleImage then
        -- Title: "Stux" wordmark image + small version text
        local TITLE_H = 30
        Create("ImageLabel", {
            Position = UDim2.fromOffset(50, 2),
            Size = UDim2.fromOffset(math.floor(TITLE_H * 2.52), TITLE_H),
            BackgroundTransparency = 1,
            Image = titleImage,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 2,
            Parent = Header,
        })
        Create("TextLabel", {
            Position = UDim2.fromOffset(50 + math.floor(TITLE_H * 2.52) + 6, 7),
            Size = UDim2.fromOffset(60, 18),
            BackgroundTransparency = 1,
            Text = opts.Version or "v2.0",
            Font = FONT_BOLD,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Theme.TextDim,
            ZIndex = 2,
            Parent = Header,
        })
    else
        -- Fallback title: gradient text + version
        local Title = Create("TextLabel", {
            Position = UDim2.fromOffset(50, 7),
            Size = UDim2.new(1, -110, 0, 18),
            BackgroundTransparency = 1,
            RichText = true,
            Text = Window.Name .. '  <font size="10">' .. (opts.Version or "v2.0") .. "</font>",
            Font = FONT_BOLD,
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Color3.new(1, 1, 1),
            ZIndex = 2,
            Parent = Header,
        })
        Window:_grad(Title, 0)
    end
    Create("TextLabel", {
        Position = UDim2.fromOffset(50, titleImage and 30 or 25),
        Size = UDim2.new(1, -110, 0, 14),
        BackgroundTransparency = 1,
        Text = opts.Subtitle or "discord / stux",
        Font = FONT_REG,
        TextSize = titleImage and 10 or 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextColor3 = Theme.TextDim,
        ZIndex = 2,
        Parent = Header,
    })

    -- Header: only a close button (icon), turns red on hover
    local CloseBtn = HeaderButton(Header, "", -14)
    do
        local xImg = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(14, 14),
            BackgroundTransparency = 1,
            Image = GetIcon("x") or "",
            ImageColor3 = Theme.TextDim,
            ZIndex = 6,
            Parent = CloseBtn,
        })
        CloseBtn.MouseEnter:Connect(function()
            Tween(xImg, { ImageColor3 = Theme.Red, Rotation = 90 }, 0.2)
        end)
        CloseBtn.MouseLeave:Connect(function()
            Tween(xImg, { ImageColor3 = Theme.TextDim, Rotation = 0 }, 0.2)
        end)
    end

    -- Animated accent line under the header
    local accLine = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, HEADER_H),
        Size = UDim2.new(1, -28, 0, 1),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Parent = Main,
    })
    Corner(accLine, 1)
    local lineGrad = Window:_grad(accLine, 0)
    lineGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.2, 0.25),
        NumberSequenceKeypoint.new(0.8, 0.25),
        NumberSequenceKeypoint.new(1, 1),
    })
    table.insert(Window._anims, { kind = "slide", g = lineGrad, spd = 1.5 })

    -----------------------------------------------------------------
    -- Body: sidebar + pages
    -----------------------------------------------------------------
    local Body = Create("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(0, HEADER_H + 2),
        Size = UDim2.new(1, 0, 1, -(HEADER_H + 2)),
        BackgroundTransparency = 1,
        Parent = Main,
    })

    local Sidebar = Create("Frame", {
        Position = UDim2.fromOffset(10, 10),
        Size = UDim2.new(0, SIDEBAR_W, 1, -20),
        BackgroundColor3 = Theme.BgPanel,
        BorderSizePixel = 0,
        Parent = Body,
    })
    Corner(Sidebar, 14)
    local sideStroke = Stroke(Sidebar, Theme.Stroke)
    sideStroke.Transparency = 0.35
    Window:_bind(sideStroke, "Color", "Stroke")


    local TabList = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -56),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = Sidebar,
    })
    Create("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = TabList })
    Create("UIPadding", {
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7),
        Parent = TabList,
    })

    -- Player card at the bottom of the sidebar
    do
        local card = Create("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 7, 1, -7),
            Size = UDim2.new(1, -14, 0, 42),
            BackgroundColor3 = Theme.Inset,
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
            Parent = Sidebar,
        })
        Corner(card, 11)
        local cardStroke = Stroke(card, Theme.Stroke)
        cardStroke.Transparency = 0.5
        Window:_bind(cardStroke, "Color", "Stroke")
        local avatar = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 6, 0.5, 0),
            Size = UDim2.fromOffset(30, 30),
            BackgroundColor3 = Theme.Black,
            Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150",
            ScaleType = Enum.ScaleType.Crop,
            Parent = card,
        })
        Corner(avatar, UDim.new(1, 0))
        Window:_grad(Stroke(avatar, Color3.new(1, 1, 1), 1.5), 45)
        Create("TextLabel", {
            Position = UDim2.fromOffset(42, 6),
            Size = UDim2.new(1, -48, 0, 15),
            BackgroundTransparency = 1,
            Text = LocalPlayer.DisplayName,
            Font = FONT_BOLD,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Theme.Text,
            Parent = card,
        })
        Create("TextLabel", {
            Position = UDim2.fromOffset(42, 21),
            Size = UDim2.new(1, -48, 0, 13),
            BackgroundTransparency = 1,
            Text = "@" .. LocalPlayer.Name,
            Font = FONT_REG,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Theme.TextDim,
            Parent = card,
        })
    end

    local Pages = Create("Frame", {
        Position = UDim2.fromOffset(SIDEBAR_W + 20, 0),
        Size = UDim2.new(1, -(SIDEBAR_W + 22), 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = Body,
    })

    -----------------------------------------------------------------
    -- Drag, resize, scale, minimize, visibility
    -----------------------------------------------------------------
    TrackDrag(Header, function()
        return { x = Main.Position.X.Offset, y = Main.Position.Y.Offset }
    end, function(d, ctx)
        local v = Viewport()
        Main.Position = UDim2.fromOffset(
            math.round(math.clamp(ctx.x + d.X, -Main.AbsoluteSize.X + 70, v.X - 70)),
            math.round(math.clamp(ctx.y + d.Y, 0, v.Y - 40))
        )
    end, function()
        Window:_set("pos/main", { Main.Position.X.Offset, Main.Position.Y.Offset })
    end)

    local Grip = MakeGrip(Main)
    TrackDrag(Grip, function()
        return { w = Window._W, h = Window._H }
    end, function(d, ctx)
        local s = Window._scale
        Window._W = math.clamp(ctx.w + d.X / s, Window._minSize.X, Window._maxSize.X)
        Window._H = math.clamp(ctx.h + d.Y / s, Window._minSize.Y, Window._maxSize.Y)
        Main.Size = UDim2.fromOffset(Window._W, Window._H)
    end, function()
        Window:_set("size/main", { Window._W, Window._H })
    end)

    function Window:SetScale(s, silent)
        s = math.clamp(math.floor(s * 20 + 0.5) / 20, MIN_SCALE, MAX_SCALE)
        self._scale = s
        Tween(MainScale, { Scale = s }, 0.18)
        self:_set("ui/scale", s)
        if self._scaleSlider and not silent then
            self._scaleSlider:Set(s, true)
        end
    end

    -- Size of the floating panels and the steal bar only
    -- Saved scale of one panel (falls back to the "All" scale)
    function Window:_panelScaleFor(name)
        local v = tonumber(self:_get("ui/panelscale/" .. tostring(name), nil))
        return math.clamp(v or self._panelScale, MIN_SCALE, MAX_SCALE)
    end

    -- target = nil or "All": every panel; otherwise one panel by name
    -- e.g. Window:SetPanelScale(1.2, false, "Quick Admin")
    function Window:SetPanelScale(s, silent, target)
        s = math.clamp(math.floor(s * 20 + 0.5) / 20, MIN_SCALE, MAX_SCALE)
        local all = target == nil or target == "All"
        if all then
            self._panelScale = s
            self:_set("ui/panelscale", s)
        end
        for _, f in ipairs(self.Floats) do
            if all or f.Name == target then
                f.Scale = s
                self:_set("ui/panelscale/" .. tostring(f.Name), s)
                if f.Frame.Visible then
                    Tween(f.UIScale, { Scale = s }, 0.18)
                else
                    f.UIScale.Scale = s
                end
            end
        end
        if self._panelScaleSlider and not silent then
            local shown = self._panelTarget or "All"
            if all or shown == target then
                self._panelScaleSlider:Set(s, true)
            end
        end
    end


    function Window:SetVisible(v)
        self._visible = v
        if v then
            Root.Visible = true
            MainScale.Scale = self._scale * 0.94
            local rest = self._openRest or Main.Position
            self._openRest = rest
            Main.Position = rest - UDim2.fromOffset(0, 10)
            Tween(Main, { Position = rest }, 0.3)
            Tween(MainScale, { Scale = self._scale }, 0.3)
            task.delay(0.4, function() self._openRest = nil end)
        else
            Tween(MainScale, { Scale = self._scale * 0.94 }, 0.12)
            task.delay(0.13, function()
                if not self._visible and Root.Parent then
                    Root.Visible = false
                end
            end)
        end
    end

    function Window:Toggle()
        self:SetVisible(not self._visible)
    end

    CloseBtn.Activated:Connect(function() Window:SetVisible(false) end)

    function Window:Destroy()
        for _, fn in ipairs(self._destroyHooks) do pcall(fn) end
        self._destroyHooks = {}
        for _, c in ipairs(self.Connections) do c:Disconnect() end
        self.Connections = {}
        self._hooks = {}
        if self.Gui then self.Gui:Destroy() end
        if env.__StuxHub == self then env.__StuxHub = nil end
    end

    -- Keyboard: keybind listening, open key, bound actions
    Window:_connect(UserInputService.InputBegan, function(input, processed)
        if Window._listening then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                local kb = Window._listening
                Window._listening = nil
                if input.KeyCode == Enum.KeyCode.Escape then
                    kb:Set(nil)
                else
                    kb:Set(input.KeyCode)
                end
            end
            return
        end
        if processed then return end
        if input.KeyCode == Window.ToggleKey then
            Window:Toggle()
            return
        end
        for _, kb in ipairs(Window._keybinds) do
            if kb.Key and kb.Callback and input.KeyCode == kb.Key then
                task.spawn(kb.Callback, kb.Key)
            end
        end
    end)

    -- Round open button (always on touch, optional on PC)
    if UserInputService.TouchEnabled or opts.ShowButton then
        local fs = TOUCH and 46 or 54
        local fab = Create("TextButton", {
            Name = "Open",
            Position = UDim2.new(0, 8, 0.4, 0),
            Size = UDim2.fromOffset(fs, fs),
            BackgroundColor3 = Theme.Black,
            Text = "",
            AutoButtonColor = false,
            Parent = Gui,
        })
        Corner(fab, UDim.new(1, 0))
        local fabStroke = Stroke(fab, Color3.new(1, 1, 1), 2)
        local fg = Window:_grad(fabStroke, 0)
        fabStroke.Thickness = 2.5
        fg.Transparency = NumberSequence.new(0)
        if logoImage then
            -- "S" logo image inside the round button
            Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(0.9, 0.9),
                BackgroundTransparency = 1,
                Image = logoImage,
                ScaleType = Enum.ScaleType.Fit,
                Parent = fab,
            })
        else
            local fabLetter = Create("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = "S",
                Font = FONT_BOLD,
                TextSize = math.floor(fs * 0.45),
                TextColor3 = Color3.new(1, 1, 1),
                Parent = fab,
            })
            Window:_grad(fabLetter, 90)
        end
        fab.MouseEnter:Connect(function() Tween(fab, { BackgroundColor3 = Theme.Inset }, 0.15) end)
        fab.MouseLeave:Connect(function() Tween(fab, { BackgroundColor3 = Theme.Black }, 0.15) end)
        fab.Activated:Connect(function()
            Tween(fab, { Size = UDim2.fromOffset(fs - 6, fs - 6) }, 0.07)
            task.delay(0.08, function()
                Tween(fab, { Size = UDim2.fromOffset(fs, fs) }, 0.25, Enum.EasingStyle.Back)
            end)
            Window:Toggle()
        end)
    end

    -----------------------------------------------------------------
    -- Notifications
    -----------------------------------------------------------------
    local TextService = game:GetService("TextService")
    local MAX_NOTIFS  = 5      -- oldest one closes when this is exceeded
    local NOTIF_WIDTH = 300
    local ActiveNotifs = {}
    local notifOrder = 0

    -- Corner of the screen: "BottomRight" (default), "TopRight", "BottomLeft", "TopLeft"
    local notifPos = opts.NotifyPosition or "BottomRight"
    local onRight = notifPos:find("Right") ~= nil
    local onTop = notifPos:find("Top") ~= nil
    local slideDir = onRight and 1 or -1   -- direction cards slide out to

    local NotifyHolder = Create("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(onRight and 1 or 0, onTop and 0 or 1),
        Size = UDim2.new(0, NOTIF_WIDTH + 16, 1, -24),
        Position = UDim2.new(onRight and 1 or 0, onRight and -8 or 8, onTop and 0 or 1, onTop and 12 or -12),
        BackgroundTransparency = 1,
        ZIndex = 50,
        Parent = Gui,
    })
    local holderScale = Create("UIScale", { Scale = 1, Parent = NotifyHolder })
    Create("UIListLayout", {
        Padding = UDim.new(0, 10),
        VerticalAlignment = onTop and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = NotifyHolder,
    })

    -- Every type: color getter (info follows the theme), icon and tag
    local NotifyTypes = {
        info    = { Color = function() return Theme.Accent end, Icon = "i", Image = "info",           Tag = "INFO" },
        success = { Color = function() return Theme.Green end,  Icon = "✓", Image = "check",          Tag = "SUCCESS" },
        error   = { Color = function() return Theme.Red end,    Icon = "✕", Image = "x",              Tag = "ERROR" },
        warning = { Color = function() return Theme.Soul end,   Icon = "!", Image = "triangle-alert", Tag = "WARNING" },
        loading = { Color = function() return Theme.Accent end, Icon = "",  Tag = "LOADING" },
    }

    -- Height needed for a given content + number of buttons
    local TEXT_W = NOTIF_WIDTH - 80
    local NotifBg = Color3.fromRGB(24, 40, 46)   -- card background (lighter than the window)
    local function MeasureHeight(content, nButtons)
        local textH = 0
        if content ~= "" then
            textH = TextService:GetTextSize(content, 13, FONT_REG, Vector2.new(TEXT_W, 1000)).Y
        end
        local h = 16 + 14 + 18 + (textH > 0 and textH + 6 or 0) + (nButtons > 0 and 36 or 0) + 16
        return math.max(h, 72), textH
    end

    --[[
        Window:Notify({
            Title    = "Stux Hub",
            Content  = "Text",
            Type     = "info" | "success" | "error" | "warning" | "loading",
            Duration = 4,             -- 0 = stays until closed (loading defaults to 0)
            Buttons  = { { Text = "Yes", Callback = function() end } },
            SoundId  = "rbxassetid://...",  -- optional
            ClickToClose = true,      -- click the card to dismiss
            Typewriter = true,        -- content types itself in
            Icon     = "bell",        -- optional: icon name from stuxicons or an asset id
            Stack = true,             -- same notify again = "x2" badge instead of a new card
        })
        Returns a handle:
            handle:Close()
            handle:Update({ Title, Content, Type, Duration })   -- e.g. loading -> success
    ]]
    function Window:Notify(o)
        o = o or {}
        local typeName = NotifyTypes[o.Type or "info"] and (o.Type or "info") or "info"
        local title    = o.Title or "Stux Hub"
        local content  = o.Content or ""
        local buttons  = o.Buttons or {}
        local duration = o.Duration or (typeName == "loading" and 0 or 4)

        -- Same notification already on screen: bump its counter instead
        local key = typeName .. "|" .. title .. "|" .. content
        if o.Stack ~= false and #buttons == 0 then
            for _, h in ipairs(ActiveNotifs) do
                if h.Key == key and not h.Closed then
                    h:_bump()
                    return h
                end
            end
        end

        holderScale.Scale = math.clamp(Window._scale, 0.7, 1.2)
        notifOrder += 1
        local height, textH = MeasureHeight(content, #buttons)
        local offX = slideDir * (NOTIF_WIDTH + 40)

        -- Slot keeps the space in the list; everything slides inside it
        local slot = Create("Frame", {
            Size = UDim2.new(0, NOTIF_WIDTH, 0, height),
            BackgroundTransparency = 1,
            LayoutOrder = onTop and -notifOrder or notifOrder,
            Parent = NotifyHolder,
        })

        -- Mover: shadow + glow + card travel together
        local mover = Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            Position = UDim2.new(0, offX, 0, 0),
            BackgroundTransparency = 1,
            Parent = slot,
        })
        local moverScale = Create("UIScale", { Scale = 1, Parent = mover })

        -- Soft shadow made of stacked transparent frames
        for i = 1, 3 do
            local sh = Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.new(1, i * 6, 1, i * 6),
                Position = UDim2.new(0.5, 0, 0.5, 3),
                BackgroundColor3 = Color3.new(0, 0, 0),
                BackgroundTransparency = 0.75 + i * 0.07,
                ZIndex = 0,
                Parent = mover,
            })
            Corner(sh, 10 + i * 3)
        end

        -- Outer glow tinted with the type color
        local glow = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.new(1, 4, 1, 4),
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundTransparency = 0.82,
            Parent = mover,
        })
        Corner(glow, 12)

        -- Card (plain Frame: CanvasGroup made the text look dark and blurry)
        local card = Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            ClipsDescendants = true,
            Parent = mover,
        })
        Corner(card, 10)
        local bgGrad = Create("UIGradient", { Rotation = 35, Parent = card })

        -- Animated border (rotates in the loop below)
        local borderStroke = Stroke(card, Color3.new(1, 1, 1), 1.5)
        local borderGrad = Create("UIGradient", { Parent = borderStroke })

        -- Accent strip on the outer edge, fading downwards
        local strip = Create("Frame", {
            AnchorPoint = Vector2.new(onRight and 0 or 1, 0),
            Position = UDim2.fromScale(onRight and 0 or 1, 0),
            Size = UDim2.new(0, 3, 1, 0),
            BorderSizePixel = 0,
            Parent = card,
        })
        Create("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(1, 0.85),
            }),
            Rotation = 90,
            Parent = strip,
        })

        -- Light sweep that crosses the card when it appears
        local shine = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(-0.3, 0, 0.5, 0),
            Size = UDim2.new(0.25, 0, 2, 0),
            Rotation = 20,
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.88,
            BorderSizePixel = 0,
            ZIndex = 8,
            Parent = card,
        })

        -- Icon: pulsing ring + filled bubble (+ spinner for loading)
        local iconHolder = Create("Frame", {
            Size = UDim2.fromOffset(34, 34),
            Position = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1,
            Parent = card,
        })
        local pulse = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(30, 30),
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundTransparency = 1,
            Parent = iconHolder,
        })
        Corner(pulse, UDim.new(1, 0))
        local pulseStroke = Stroke(pulse, Color3.new(1, 1, 1), 1.5)
        pulseStroke.Transparency = 1

        local icon = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(0, 0),
            Position = UDim2.fromScale(0.5, 0.5),
            Parent = iconHolder,
        })
        Corner(icon, UDim.new(1, 0))
        local iconGrad = Create("UIGradient", { Rotation = 90, Parent = icon })
        local iconText = Create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Font = FONT_BOLD,
            TextSize = 15,
            TextColor3 = Theme.Black,
            Parent = icon,
        })
        -- Icon image (type default or o.Icon); the text above is the fallback
        local iconImg = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(0.58, 0.58),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Black,
            ScaleType = Enum.ScaleType.Fit,
            Visible = false,
            Parent = icon,
        })
        local customIcon = o.Icon

        -- Spinner (arc made with a half-transparent stroke gradient)
        local spinner = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromScale(0.62, 0.62),
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundTransparency = 1,
            Visible = false,
            Parent = icon,
        })
        Corner(spinner, UDim.new(1, 0))
        local spinStroke = Stroke(spinner, Theme.Black, 2.5)
        local spinGrad = Create("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(0.51, 1),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Parent = spinStroke,
        })

        -- Tag ("STUX • INFO") + time since it appeared
        local tagLbl = Create("TextLabel", {
            Size = UDim2.new(0, 140, 0, 12),
            Position = UDim2.fromOffset(62, 14),
            BackgroundTransparency = 1,
            Font = FONT_BOLD,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = card,
        })
        local timeLbl = Create("TextLabel", {
            Size = UDim2.new(0, 50, 0, 12),
            Position = UDim2.new(1, -88, 0, 14),
            BackgroundTransparency = 1,
            Text = "now",
            Font = FONT_REG,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextColor3 = Color3.fromRGB(175, 205, 205),
            Parent = card,
        })

        -- "x2" badge for stacked notifications
        local badge = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(0, 56, 0, 18),
            Size = UDim2.fromOffset(0, 14),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Black,
            Text = "",
            Font = FONT_BOLD,
            TextSize = 9,
            Visible = false,
            ZIndex = 4,
            Parent = card,
        })
        Corner(badge, UDim.new(1, 0))
        Create("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), Parent = badge })
        local badgeStroke = Stroke(badge, Theme.Stroke, 1)
        local badgeScale = Create("UIScale", { Scale = 1, Parent = badge })

        -- Title with gradient text
        local titleLbl = Create("TextLabel", {
            Size = UDim2.new(1, -100, 0, 18),
            Position = UDim2.fromOffset(62, 28),
            BackgroundTransparency = 1,
            Text = title,
            Font = FONT_BOLD,
            TextSize = 15,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.new(1, 1, 1),
            Parent = card,
        })
        local titleGrad = Create("UIGradient", { Parent = titleLbl })

        -- Close button (X) in a small round chip
        local closeBtn = Create("TextButton", {
            Size = UDim2.fromOffset(22, 22),
            Position = UDim2.new(1, -32, 0, 10),
            BackgroundColor3 = Theme.Black,
            BackgroundTransparency = 0.4,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 3,
            Parent = card,
        })
        Corner(closeBtn, UDim.new(1, 0))
        local closeImg = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(12, 12),
            BackgroundTransparency = 1,
            Image = GetIcon("x") or "",
            ImageColor3 = Theme.TextDim,
            ZIndex = 4,
            Parent = closeBtn,
        })
        closeBtn.MouseEnter:Connect(function()
            Tween(closeBtn, { BackgroundTransparency = 0 }, 0.2)
            Tween(closeImg, { ImageColor3 = Theme.Red, Rotation = 90 }, 0.2)
        end)
        closeBtn.MouseLeave:Connect(function()
            Tween(closeBtn, { BackgroundTransparency = 0.4 }, 0.2)
            Tween(closeImg, { ImageColor3 = Theme.TextDim, Rotation = 0 }, 0.2)
        end)

        -- Content text (types itself in)
        local contentLbl = Create("TextLabel", {
            Size = UDim2.new(0, TEXT_W, 0, textH),
            Position = UDim2.fromOffset(62, 50),
            BackgroundTransparency = 1,
            Text = content,
            Font = FONT_REG,
            TextSize = 13,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextColor3 = Theme.Text,
            Parent = card,
        })

        -- Progress bar with a glowing head
        local track = Create("Frame", {
            Size = UDim2.new(1, -24, 0, 3),
            Position = UDim2.new(0, 12, 1, -9),
            BackgroundColor3 = Theme.Black,
            BorderSizePixel = 0,
            Parent = card,
        })
        Corner(track, UDim.new(1, 0))
        local fill = Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Parent = track,
        })
        Corner(fill, UDim.new(1, 0))
        local fillGrad = Create("UIGradient", { Parent = fill })
        local head = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(7, 7),
            Position = UDim2.fromScale(1, 0.5),
            Parent = fill,
        })
        Corner(head, UDim.new(1, 0))
        local headStroke = Stroke(head, Color3.new(1, 1, 1), 1)

        -- Invisible hit area for hover / click / swipe (under the buttons)
        local hit = Create("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 1,
            Parent = card,
        })

        -----------------------------------------------------------------
        -- Colors for the current type (used on create and on Update)
        -----------------------------------------------------------------
        local accent
        local function ApplyType(name)
            typeName = name
            local kind = NotifyTypes[name]
            accent = kind.Color()
            -- Lighter panel so the text stands out
            bgGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, NotifBg:Lerp(accent, 0.22)),
                ColorSequenceKeypoint.new(0.5, NotifBg),
                ColorSequenceKeypoint.new(1, NotifBg:Lerp(Theme.Black, 0.25)),
            })
            borderGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, accent),
                ColorSequenceKeypoint.new(0.35, Theme.Stroke),
                ColorSequenceKeypoint.new(0.5, Theme.Accent2),
                ColorSequenceKeypoint.new(0.65, Theme.Stroke),
                ColorSequenceKeypoint.new(1, accent),
            })
            glow.BackgroundColor3 = accent
            strip.BackgroundColor3 = accent
            pulse.BackgroundColor3 = accent
            pulseStroke.Color = accent
            icon.BackgroundColor3 = accent
            iconGrad.Color = ColorSequence.new(accent, accent:Lerp(Theme.Black, 0.35))
            iconText.Text = kind.Icon
            local img = name ~= "loading" and GetIcon(customIcon or kind.Image) or nil
            iconImg.Image = img or ""
            iconImg.Visible = img ~= nil
            iconText.Visible = name ~= "loading" and img == nil
            spinner.Visible = name == "loading"
            tagLbl.Text = "STUX  •  " .. kind.Tag
            tagLbl.TextColor3 = accent:Lerp(Color3.new(1, 1, 1), 0.25)
            titleGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), accent:Lerp(Color3.new(1, 1, 1), 0.45))
            fillGrad.Color = ColorSequence.new(Theme.Teal, accent)
            head.BackgroundColor3 = accent
            headStroke.Color = accent:Lerp(Color3.new(1, 1, 1), 0.4)
            badge.TextColor3 = accent
            badgeStroke.Color = accent
        end
        ApplyType(typeName)

        -----------------------------------------------------------------
        -- Handle
        -----------------------------------------------------------------
        local handle = { Closed = false, Key = key, Count = 1 }
        local remaining = duration
        local hovering, dragging, swiped = false, false, false
        local typed = (o.Typewriter == false) and math.huge or 0
        local born = os.clock()
        local anim

        track.Visible = duration > 0
        contentLbl.MaxVisibleGraphemes = (o.Typewriter == false) and -1 or 0

        function handle:Close(instant)
            if self.Closed then return end
            self.Closed = true
            local idx = table.find(ActiveNotifs, handle)
            if idx then table.remove(ActiveNotifs, idx) end

            task.spawn(function()
                if not instant then
                    Tween(glow, { BackgroundTransparency = 1 }, 0.25)
                    Tween(mover, { Position = UDim2.new(0, offX, 0, 0) }, 0.35).Completed:Wait()
                end
                if anim then anim:Disconnect() end
                Tween(slot, { Size = UDim2.new(0, NOTIF_WIDTH, 0, 0) }, 0.2).Completed:Wait()
                slot:Destroy()
            end)
        end

        -- Same notify again: count up, restart the timer, pop the badge
        function handle:_bump()
            self.Count += 1
            badge.Text = "x" .. self.Count
            badge.Visible = true
            badgeScale.Scale = 1.5
            Tween(badgeScale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
            remaining = duration
            born = os.clock()
            moverScale.Scale = 1.04
            Tween(moverScale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
        end

        -- Change the notification in place (e.g. loading -> success)
        function handle:Update(u)
            if self.Closed then return end
            u = u or {}
            if u.Icon ~= nil then customIcon = u.Icon end
            if u.Type and NotifyTypes[u.Type] then
                ApplyType(u.Type)
            elseif u.Icon ~= nil then
                ApplyType(typeName)
                icon.Size = UDim2.fromOffset(18, 18)
                Tween(icon, { Size = UDim2.fromOffset(30, 30) }, 0.35, Enum.EasingStyle.Back)
            end
            if u.Title then titleLbl.Text = u.Title end
            if u.Content then
                content = u.Content
                local newH, newTextH = MeasureHeight(content, #buttons)
                contentLbl.Text = content
                contentLbl.Size = UDim2.new(0, TEXT_W, 0, newTextH)
                if o.Typewriter ~= false then
                    typed = 0
                    contentLbl.MaxVisibleGraphemes = 0
                end
                Tween(slot, { Size = UDim2.new(0, NOTIF_WIDTH, 0, newH) }, 0.25)
            end
            if u.Duration then
                duration = u.Duration
                remaining = duration
                fill.Size = UDim2.fromScale(1, 1)
                track.Visible = duration > 0
            end
            self.Key = typeName .. "|" .. titleLbl.Text .. "|" .. content
            born = os.clock()
        end

        -- Action buttons (first one is the highlighted one)
        if #buttons > 0 then
            local row = Create("Frame", {
                Size = UDim2.new(1, -74, 0, 26),
                Position = UDim2.new(0, 62, 1, -44),
                BackgroundTransparency = 1,
                ZIndex = 3,
                Parent = card,
            })
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 6),
                Parent = row,
            })
            for i, b in ipairs(buttons) do
                local primary = (i == 1)
                local btn = Create("TextButton", {
                    Size = UDim2.new(1 / #buttons, -6, 1, 0),
                    BackgroundColor3 = primary and accent or Theme.DarkTeal,
                    Text = b.Text or "OK",
                    Font = FONT_BOLD,
                    TextSize = 12,
                    TextColor3 = primary and Theme.Black or Theme.Text,
                    AutoButtonColor = false,
                    ZIndex = 3,
                    Parent = row,
                })
                Corner(btn, 6)
                if primary then
                    Create("UIGradient", {
                        Color = ColorSequence.new(accent, accent:Lerp(Theme.Teal, 0.5)),
                        Parent = btn,
                    })
                else
                    Stroke(btn, Theme.Stroke)
                end
                btn.MouseEnter:Connect(function() Tween(btn, { BackgroundTransparency = 0.2 }, 0.15) end)
                btn.MouseLeave:Connect(function() Tween(btn, { BackgroundTransparency = 0 }, 0.15) end)
                btn.Activated:Connect(function()
                    SafeCall(b.Callback)
                    handle:Close()
                end)
            end
        end

        -- Hover: pause timer, brighter glow, tiny lift
        hit.MouseEnter:Connect(function()
            hovering = true
            Tween(glow, { BackgroundTransparency = 0.65 }, 0.2)
            Tween(moverScale, { Scale = 1.02 }, 0.2)
        end)
        hit.MouseLeave:Connect(function()
            hovering = false
            Tween(glow, { BackgroundTransparency = 0.82 }, 0.2)
            Tween(moverScale, { Scale = 1 }, 0.2)
        end)

        -- Swipe sideways to dismiss (mouse or touch)
        TrackDrag(hit, function()
            dragging, swiped = true, false
            return { dx = 0 }
        end, function(d, ctx)
            local dx = math.max(d.X * slideDir, 0)
            if dx > 6 then swiped = true end
            ctx.dx = dx
            mover.Position = UDim2.new(0, dx * slideDir, 0, 0)
        end, function(ctx)
            dragging = false
            if handle.Closed then return end
            if ctx.dx > 90 then
                handle:Close()
            else
                Tween(mover, { Position = UDim2.new(0, 0, 0, 0) }, 0.3, Enum.EasingStyle.Back)
            end
        end)

        closeBtn.Activated:Connect(function() handle:Close() end)
        if o.ClickToClose ~= false then
            hit.Activated:Connect(function()
                if not swiped then handle:Close() end
            end)
        end

        -- One loop: border, spinner, typewriter, time label, countdown
        local lastSec = -1
        anim = RunService.RenderStepped:Connect(function(dt)
            if handle.Closed then return end
            borderGrad.Rotation = (borderGrad.Rotation + dt * 90) % 360
            if spinner.Visible then
                spinGrad.Rotation = (spinGrad.Rotation + dt * 360) % 360
            end

            -- Typewriter
            if typed < math.huge and contentLbl.MaxVisibleGraphemes ~= -1 then
                typed += dt * 70
                local total = utf8.len(content) or #content
                if typed >= total then
                    contentLbl.MaxVisibleGraphemes = -1
                else
                    contentLbl.MaxVisibleGraphemes = math.floor(typed)
                end
            end

            -- "now" / "12s ago"
            local sec = math.floor(os.clock() - born)
            if sec ~= lastSec then
                lastSec = sec
                timeLbl.Text = sec < 5 and "now" or (sec < 60 and (sec .. "s ago") or (math.floor(sec / 60) .. "m ago"))
            end

            -- Countdown (paused while hovering or dragging)
            if duration <= 0 or hovering or dragging then return end
            remaining -= dt
            fill.Size = UDim2.fromScale(math.clamp(remaining / duration, 0, 1), 1)
            if remaining <= 0 then
                handle:Close()
            end
        end)
        table.insert(Window.Connections, anim)

        -- Pulse ring loop around the icon
        task.spawn(function()
            while not handle.Closed and pulse.Parent do
                pulse.Size = UDim2.fromOffset(28, 28)
                pulseStroke.Transparency = 0.2
                Tween(pulse, { Size = UDim2.fromOffset(42, 42) }, 1.2, Enum.EasingStyle.Sine)
                Tween(pulseStroke, { Transparency = 1 }, 1.2, Enum.EasingStyle.Sine)
                task.wait(1.5)
            end
        end)

        -- Optional sound
        if o.SoundId then
            local snd = Create("Sound", { SoundId = o.SoundId, Volume = o.Volume or 0.5, Parent = Gui })
            snd:Play()
            snd.Ended:Connect(function() snd:Destroy() end)
        end

        -- Enter: slide + fade, icon pop, light sweep
        Tween(mover, { Position = UDim2.new(0, 0, 0, 0) }, 0.5, Enum.EasingStyle.Back)
        task.delay(0.2, function()
            Tween(icon, { Size = UDim2.fromOffset(30, 30) }, 0.35, Enum.EasingStyle.Back)
            Tween(shine, { Position = UDim2.new(1.3, 0, 0.5, 0) }, 0.7, Enum.EasingStyle.Quad)
        end)

        -- Keep the stack small
        table.insert(ActiveNotifs, handle)
        if #ActiveNotifs > MAX_NOTIFS then
            ActiveNotifs[1]:Close()
        end

        return handle
    end

    -- Close every notification on screen
    function Window:ClearNotifications()
        for i = #ActiveNotifs, 1, -1 do
            ActiveNotifs[i]:Close()
        end
    end

    -----------------------------------------------------------------
    -- Theme
    -----------------------------------------------------------------
    local function RunHooks()
        for _, fn in ipairs(Window._hooks) do pcall(fn) end
    end

    -- Live recolor: any element still holding the OLD accent colors (set once
    -- at build time, not tied to a hook) is moved to the new ones. Gradients
    -- are remapped key by key. Set the attribute "NoTheme" on an instance to
    -- keep it out of this.
    local function colorNear(a, b)
        return math.abs(a.R - b.R) < 0.004 and math.abs(a.G - b.G) < 0.004 and math.abs(a.B - b.B) < 0.004
    end
    local function RecolorTree(oldA, oldA2, newA, newA2)
        local function swap(c)
            if colorNear(c, oldA) then return newA end
            if colorNear(c, oldA2) then return newA2 end
            return nil
        end
        local n = 0
        for _, d in ipairs(Gui:GetDescendants()) do
            n += 1
            if n % 400 == 0 then task.wait() end
            if d.Parent and not d:GetAttribute("NoTheme") then
                if d:IsA("GuiObject") then
                    local c = swap(d.BackgroundColor3)
                    if c then d.BackgroundColor3 = c end
                    if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                        local t = swap(d.TextColor3)
                        if t then d.TextColor3 = t end
                    elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
                        local i = swap(d.ImageColor3)
                        if i then d.ImageColor3 = i end
                    elseif d:IsA("ScrollingFrame") then
                        local sb = swap(d.ScrollBarImageColor3)
                        if sb then d.ScrollBarImageColor3 = sb end
                    end
                elseif d:IsA("UIStroke") then
                    local c = swap(d.Color)
                    if c then d.Color = c end
                elseif d:IsA("UIGradient") then
                    local keys, changed = {}, false
                    for _, kp in ipairs(d.Color.Keypoints) do
                        local c = swap(kp.Value)
                        if c then changed = true end
                        keys[#keys + 1] = ColorSequenceKeypoint.new(kp.Time, c or kp.Value)
                    end
                    if changed then d.Color = ColorSequence.new(keys) end
                end
            end
        end
    end

    -- Single entry point for every theme change (Settings tab, SetTheme,
    -- SetAccentColors). Applies to the whole UI right now, then saves.
    -- name = preset name or "Custom"; fromUI = the change came from the
    -- Settings controls, so they already show it.
    function Window:_applyTheme(name, c1, c2, fromUI)
        local oldA, oldA2 = Theme.Accent, Theme.Accent2
        if name == "Custom" then
            Theme.Accent = c1 or Theme.Accent
            Theme.Accent2 = c2 or Theme.Accent2
        else
            local p = PRESETS[name]
            if not p then return false end
            Theme.Accent, Theme.Accent2 = p[1], p[2]
        end
        self._accentName = name
        self._themeRev = (self._themeRev or 0) + 1
        local rev = self._themeRev

        RunHooks()
        task.spawn(RecolorTree, oldA, oldA2, Theme.Accent, Theme.Accent2)
        -- Second pass: tweens that were still running toward the old colors
        task.delay(0.45, function()
            if self._themeRev == rev and self.Gui and self.Gui.Parent then
                RecolorTree(oldA, oldA2, Theme.Accent, Theme.Accent2)
            end
        end)

        self:_saveTheme(name ~= "Custom" or not fromUI)
        if not fromUI and self._syncThemeUI then pcall(self._syncThemeUI) end
        return true
    end

    function Window:SetTheme(name)
        if not PRESETS[name] then return false end
        return self:_applyTheme(name, nil, nil, false)
    end

    function Window:SetAccentColors(c1, c2)
        return self:_applyTheme("Custom", c1, c2, false)
    end

    function Window:GetTheme()
        return self._accentName, Theme.Accent, Theme.Accent2
    end

    function Window:ResetLayout()
        self._W, self._H = self._defSize.X, self._defSize.Y
        Tween(Main, { Size = UDim2.fromOffset(self._W, self._H), Position = self._defPos }, 0.35)
        self:SetScale(self._defScale)
        self:SetPanelScale(self._defScale)
        for _, f in ipairs(self.Floats) do
            Tween(f.Frame, { Position = f.DefaultPos }, 0.35)
            -- Back to the default width and "fit content" height
            if f.SetSize then f:SetSize(f.DefaultWidth, 0) end
        end
        self:_set("size/main", { self._W, self._H })
        self:_set("pos/main", { self._defPos.X.Offset, self._defPos.Y.Offset })
    end

    -----------------------------------------------------------------
    -- Shared element helpers
    -----------------------------------------------------------------

    -- Real scale of an element: the UIScale of the window or panel it is in
    local function EffScale(inst)
        local cur = inst
        while cur and cur ~= Gui do
            local sc = cur:FindFirstChildOfClass("UIScale")
            if sc then return sc.Scale end
            cur = cur.Parent
        end
        return Window._scale
    end

    -- Expanding circle where the row was pressed
    local function Ripple(parent, input, z)
        local sc = EffScale(parent)
        local rel = (InputPos(input) - parent.AbsolutePosition) / sc
        local ripple = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(rel.X, rel.Y),
            Size = UDim2.fromOffset(0, 0),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.6,
            BorderSizePixel = 0,
            ZIndex = z or 5,
            Parent = parent,
        })
        Corner(ripple, UDim.new(1, 0))
        local big = parent.AbsoluteSize.X / sc * 2.2
        Tween(ripple, { Size = UDim2.fromOffset(big, big), BackgroundTransparency = 1 }, 0.55)
        task.delay(0.57, function() ripple:Destroy() end)
    end

    -- Hover: row brightens + accent bar on the left + ripple on press
    local function Hover(row, btn)
        local bar = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 3, 0.5, 0),
            Size = UDim2.new(0, 3, 0, 0),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            ZIndex = 4,
            Parent = row,
        })
        Corner(bar, UDim.new(1, 0))
        Window:_bind(bar, "BackgroundColor3", "Accent")
        row.ClipsDescendants = true
        btn.InputBegan:Connect(function(input)
            if IsPress(input) then Ripple(row, input, 5) end
        end)
        btn.MouseEnter:Connect(function()
            Tween(row, { BackgroundTransparency = 0.2 }, 0.12)
            Tween(bar, { Size = UDim2.new(0, 3, 0.5, 0) }, 0.22)
        end)
        btn.MouseLeave:Connect(function()
            Tween(row, { BackgroundTransparency = 0.55 }, 0.12)
            Tween(bar, { Size = UDim2.new(0, 3, 0, 0) }, 0.18)
        end)
    end

    local function RowLabel(row, text, rightPad, fullHeight)
        return Create("TextLabel", {
            Position = UDim2.fromOffset(12, 0),
            Size = fullHeight == false and UDim2.new(1, -(rightPad or 78), 0, Theme.RowH)
                or UDim2.new(1, -(rightPad or 78), 1, 0),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = Theme.Text,
            Font = FONT_REG,
            TextSize = Theme.TextSize,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
            Parent = row,
        })
    end

    -- Keybind for toggles / buttons: right click to bind, Esc to clear
    function Window:_attachKeybind(baseId, hitBtn, activate, render)
        local count = (self._kbIds[baseId] or 0) + 1
        self._kbIds[baseId] = count
        local id = count > 1 and (baseId .. "#" .. count) or baseId
        local kb = { Callback = activate, Render = render }
        local saved = self:_get("kb/" .. id, "")
        if saved ~= "" then
            pcall(function() kb.Key = Enum.KeyCode[saved] end)
        end
        local win = self
        function kb:Set(k)
            self.Key = k
            win:_set("kb/" .. id, k and k.Name or "")
            win:_flush()
            render()
        end
        function kb:Tag()
            if win._listening == self then return "..." end
            if self.Key then return "[" .. KeyShort(self.Key) .. "]" end
            return ""
        end
        table.insert(self._keybinds, kb)
        hitBtn.MouseButton2Click:Connect(function()
            local prev = win._listening
            win._listening = kb
            if prev and prev ~= kb and prev.Render then pcall(prev.Render) end
            render()
        end)
        return kb
    end

    -----------------------------------------------------------------
    -- Container (anything that holds elements: tabs, groups, floats)
    -----------------------------------------------------------------
    local Container = {}
    Container.__index = Container

    local function NewContainer(body, prefix)
        return setmetatable({ Body = body, Prefix = prefix, _order = 0 }, Container)
    end

    function Container:_row(height, class)
        self._order += 1
        local row = Create(class or "Frame", {
            LayoutOrder = self._order,
            Size = UDim2.new(1, 0, 0, height or Theme.RowH),
            BackgroundColor3 = Theme.Inset,
            BackgroundTransparency = 0.55,
            BorderSizePixel = 0,
            Parent = self.Body,
        })
        Corner(row, 10)
        return row
    end

    -----------------------------------------------------------------
    -- Player list (based on Serty's): avatar, display name, @user and
    -- optional command buttons per player. Updates when players
    -- join or leave.
    --[[
        panel:CreatePlayerList({
            Height = 160,                              -- list height
            IncludeSelf = false,
            Commands = { { "TP", "tp" }, { "Spec", "spec" } },
            OnCommand = function(plr, key) end,        -- with Commands
            OnPick = function(plr) end,                -- without Commands
        })
    ]]
    -----------------------------------------------------------------
    function Container:CreatePlayerList(o)
        o = o or {}
        local cmds = o.Commands
        local CARD_H, GAP = TOUCH and 38 or 34, 4
        local row = self:_row(o.Height or 160)
        row.BackgroundTransparency = 0.7
        local scroll = Create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Parent = row,
        })
        Window:_bind(scroll, "ScrollBarImageColor3", "Accent")
        Create("UIListLayout", { Padding = UDim.new(0, GAP), SortOrder = Enum.SortOrder.LayoutOrder, Parent = scroll })
        Create("UIPadding", {
            PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 7),
            Parent = scroll,
        })
        local empty = Create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "No other players",
            TextColor3 = Theme.TextDim,
            Font = FONT_REG,
            TextSize = 11,
            Parent = row,
        })

        local list = { Row = row, Cards = {} }
        local order = 0

        -- Command cooldowns: a pressed button goes dark and shows the seconds left.
        -- o.GetCooldown(cmd) -> seconds left (optional); list:SetCooldown(cmd, secs) also works.
        local cdEnds = {}
        local cdButtons = {}
        local function cdLeft(cmd)
            local left = (cdEnds[cmd] or 0) - os.clock()
            if o.GetCooldown then
                local ok, v = pcall(o.GetCooldown, cmd)
                if ok and type(v) == "number" and v > left then left = v end
            end
            return left
        end
        local function paintCd(ref, left)
            local on = left > 0
            ref.b.BackgroundColor3 = on and Theme.Black or ref.base
            ref.b.TextTransparency = on and 0.8 or 0
            ref.num.Visible = on
            ref.num.Text = on and tostring(math.ceil(left)) or ""
            ref.stroke.Transparency = on and 0.6 or 0
        end
        function list:SetCooldown(cmd, secs)
            cdEnds[cmd] = os.clock() + (tonumber(secs) or 0)
            for _, ref in ipairs(cdButtons) do
                if ref.cmd == cmd then paintCd(ref, cdLeft(cmd)) end
            end
        end
        local function refreshCds()
            for i = #cdButtons, 1, -1 do
                local ref = cdButtons[i]
                if not ref.b.Parent then
                    table.remove(cdButtons, i)
                else
                    paintCd(ref, cdLeft(ref.cmd))
                end
            end
        end
        task.spawn(function()
            while scroll.Parent do
                if next(cdButtons) and row.Visible then refreshCds() end
                task.wait(0.2)
            end
        end)

        local function refreshEmpty()
            empty.Visible = next(list.Cards) == nil
        end

        local function addPlayer(plr)
            if (plr == LocalPlayer and not o.IncludeSelf) or list.Cards[plr] then return end
            order += 1
            local card = Create(cmds and "Frame" or "TextButton", {
                LayoutOrder = order,
                Size = UDim2.new(1, 0, 0, CARD_H),
                BackgroundColor3 = Theme.Inset,
                BorderSizePixel = 0,
                Parent = scroll,
            })
            if not cmds then
                card.AutoButtonColor = false
                card.Text = ""
            end
            Corner(card, 8)
            Window:_grad(Stroke(card, Color3.new(1, 1, 1), 1.2), 45)

            local av = CARD_H - 8
            local avatar = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 5, 0.5, 0),
                Size = UDim2.fromOffset(av, av),
                BackgroundColor3 = Theme.Black,
                BorderSizePixel = 0,
                Image = "rbxthumb://type=AvatarHeadShot&id=" .. plr.UserId .. "&w=150&h=150",
                ScaleType = Enum.ScaleType.Crop,
                Parent = card,
            })
            Corner(avatar, UDim.new(1, 0))
            Window:_grad(Stroke(avatar, Color3.new(1, 1, 1), 1.2), 45)

            local rightW = 6
            if cmds then
                local bs = CARD_H - 12
                rightW = #cmds * (bs + 4) + 8
                local holder = Create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -6, 0.5, 0),
                    Size = UDim2.fromOffset(#cmds * (bs + 4), bs),
                    BackgroundTransparency = 1,
                    Parent = card,
                })
                Create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 4),
                    Parent = holder,
                })
                for _, c in ipairs(cmds) do
                    local b = Create("TextButton", {
                        Size = UDim2.fromOffset(bs + 6, bs),
                        BackgroundColor3 = Theme.Black,
                        Text = c[1],
                        TextColor3 = Theme.Text,
                        Font = FONT_BOLD,
                        TextSize = 10,
                        AutoButtonColor = false,
                        Parent = holder,
                    })
                    Corner(b, 8)
                    local bStroke = Stroke(b, Color3.new(1, 1, 1), 1)
                    Window:_grad(bStroke, 45)
                    -- Seconds left on top of the button while its command is on cooldown
                    local num = Create("TextLabel", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundTransparency = 1,
                        Text = "",
                        Visible = false,
                        TextColor3 = Theme.Text,
                        Font = FONT_BOLD,
                        TextSize = 14,
                        ZIndex = 3,
                        Parent = b,
                    })
                    local ref = { b = b, base = Theme.Black, cmd = c[2], num = num, stroke = bStroke }
                    table.insert(cdButtons, ref)
                    b.MouseEnter:Connect(function()
                        if cdLeft(c[2]) <= 0 then Tween(b, { BackgroundColor3 = Theme.Hover }, 0.1) end
                    end)
                    b.MouseLeave:Connect(function()
                        if cdLeft(c[2]) <= 0 then Tween(b, { BackgroundColor3 = Theme.Black }, 0.1) end
                    end)
                    b.Activated:Connect(function()
                        if cdLeft(c[2]) > 0 then return end -- still cooling down
                        -- Dark right away; the real cooldown replaces this once the command is sent
                        paintCd(ref, 0.01)
                        task.spawn(function()
                            if o.OnCommand then SafeCall(o.OnCommand, plr, c[2]) end
                            refreshCds()
                        end)
                    end)
                end
                -- Fix the holder width to the real button sizes
                holder.Size = UDim2.fromOffset(#cmds * (bs + 10), bs)
                rightW = #cmds * (bs + 10) + 8
            end

            local textX = 5 + av + 7
            Create("TextLabel", {
                Position = UDim2.new(0, textX, 0, 3),
                Size = UDim2.new(1, -(textX + rightW), 0.5, -1),
                BackgroundTransparency = 1,
                Text = plr.DisplayName,
                TextColor3 = Theme.Text,
                Font = FONT_BOLD,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Bottom,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })
            Create("TextLabel", {
                Position = UDim2.new(0, textX, 0.5, 1),
                Size = UDim2.new(1, -(textX + rightW), 0.5, -4),
                BackgroundTransparency = 1,
                Text = "@" .. plr.Name,
                TextColor3 = Theme.TextDim,
                Font = FONT_REG,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })

            if not cmds then
                card.MouseEnter:Connect(function() Tween(card, { BackgroundColor3 = Theme.Hover }, 0.1) end)
                card.MouseLeave:Connect(function() Tween(card, { BackgroundColor3 = Theme.Inset }, 0.1) end)
                card.Activated:Connect(function()
                    if o.OnPick then task.spawn(SafeCall, o.OnPick, plr) end
                end)
            end
            list.Cards[plr] = card
            refreshEmpty()
        end

        for _, plr in ipairs(Players:GetPlayers()) do addPlayer(plr) end
        local cAdd = Players.PlayerAdded:Connect(addPlayer)
        local cRem = Players.PlayerRemoving:Connect(function(plr)
            local card = list.Cards[plr]
            if card then
                card:Destroy()
                list.Cards[plr] = nil
                refreshEmpty()
            end
        end)
        table.insert(Window._destroyHooks, function()
            cAdd:Disconnect()
            cRem:Disconnect()
        end)
        refreshEmpty()
        return list
    end

    -- Small section title inside a container
    function Container:CreateSection(text)
        self._order += 1
        local l = Create("TextLabel", {
            LayoutOrder = self._order,
            Size = UDim2.new(1, 0, 0, 18),
            BackgroundTransparency = 1,
            Text = string.upper(text),
            Font = FONT_BOLD,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.new(1, 1, 1),
            Parent = self.Body,
        })
        Create("UIPadding", { PaddingLeft = UDim.new(0, 4), Parent = l })
        Window:_grad(l, 0)
        return l
    end

    -- Dim text line (string or { Text = "" })
    function Container:CreateLabel(o)
        local text = type(o) == "table" and (o.Text or o.Name or "") or tostring(o or "")
        local row = self:_row(Theme.RowH - 4)
        row.BackgroundTransparency = 1
        local lbl = Create("TextLabel", {
            Position = UDim2.fromOffset(8, 0),
            Size = UDim2.new(1, -16, 1, 0),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = Theme.TextDim,
            Font = FONT_REG,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = row,
        })
        return { Row = row, Set = function(_, t) lbl.Text = t end }
    end

    -- Toggle: pill switch with gradient + keybind tag
    function Container:CreateToggle(o)
        o = o or {}
        local name = o.Name or "Toggle"
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local callback = o.Callback
        local value = Window:_get(id, o.Default or false) and true or false

        local row = self:_row()
        local nameLbl = RowLabel(row, name, 64)
        local pill = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(40, 22),
            BackgroundColor3 = Theme.Off,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = row,
        })
        Corner(pill, UDim.new(1, 0))
        local knob = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 3, 0.5, 0),
            Size = UDim2.fromOffset(16, 16),
            BackgroundColor3 = Theme.Text,
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = pill,
        })
        Corner(knob, UDim.new(1, 0))
        local hit = Create("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 6,
            Parent = row,
        })
        Hover(row, hit)

        local pillGrad = Window:_grad(pill, 0)
        pillGrad.Enabled = value

        local obj = { Row = row, Label = nameLbl }

        local function render(animate)
            local c = value and Color3.new(1, 1, 1) or Theme.Off
            local p = value and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
            if value then pillGrad.Enabled = true end
            if animate then
                Tween(pill, { BackgroundColor3 = c }, 0.2)
                Tween(knob, { Position = p }, 0.28, Enum.EasingStyle.Back)
                if not value then
                    task.delay(0.22, function()
                        if not value then pillGrad.Enabled = false end
                    end)
                end
            else
                pill.BackgroundColor3 = c
                knob.Position = p
                pillGrad.Enabled = value
            end
        end
        table.insert(Window._hooks, function() render(false) end)

        function obj:Set(v, silent)
            value = v and true or false
            render(true)
            Window:_set(id, value)
            if not silent then SafeCall(callback, value) end
        end
        function obj:Get() return value end

        hit.Activated:Connect(function() obj:Set(not value) end)

        -- Keybind tag ("[F]") next to the pill
        local pad = 64
        local tag = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -58, 0.5, 0),
            Size = UDim2.fromOffset(46, 16),
            BackgroundTransparency = 1,
            Text = "",
            Font = FONT_BOLD,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 2,
            Parent = row,
        })
        Window:_bind(tag, "TextColor3", "Accent")
        local kb
        local function renderKey()
            local t = kb and kb:Tag() or ""
            tag.Text = t
            tag.Position = UDim2.new(1, -(pad - 6), 0.5, 0)
            nameLbl.Size = UDim2.new(1, -(t ~= "" and pad + 46 or pad), 1, 0)
        end
        if not o.NoKeybind then
            kb = Window:_attachKeybind(id, hit, function() obj:Set(not value) end, renderKey)
            obj.Keybind = kb
        end
        function obj:SetPad(p)
            pad = p
            renderKey()
        end
        renderKey()

        render(false)
        if callback then SafeCall(callback, value) end
        return obj
    end

    -- Chips: grid of small toggles
    -- { Items = { { Name, Default, Callback, Flag } }, Columns = 2 }
    function Container:CreateChips(o)
        o = o or {}
        local cols = o.Columns or 2
        self._order += 1
        local wrap = Create("Frame", {
            LayoutOrder = self._order,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = self.Body,
        })
        local cellH = cols == 1 and (TOUCH and 30 or 26) or (TOUCH and 36 or 32)
        Create("UIGridLayout", {
            CellSize = UDim2.new(1 / cols, cols > 1 and -3 or 0, 0, cellH),
            CellPadding = UDim2.fromOffset(6, 5),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = wrap,
        })

        local objs = {}
        for i, it in ipairs(o.Items or {}) do
            local id = it.Flag or (self.Prefix .. "/" .. it.Name)
            local value = Window:_get(id, it.Default or false) and true or false
            local chip = Create("TextButton", {
                LayoutOrder = i,
                BackgroundColor3 = Theme.Inset,
                BackgroundTransparency = 0.3,
                Text = "",
                AutoButtonColor = false,
                ClipsDescendants = true,
                Parent = wrap,
            })
            Corner(chip, 10)
            local stroke = Stroke(chip, Theme.Stroke, 1)
            local dot = Create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 9, 0.5, 0),
                Size = UDim2.fromOffset(7, 7),
                BackgroundColor3 = Theme.TextDim,
                BorderSizePixel = 0,
                ZIndex = 2,
                Parent = chip,
            })
            Corner(dot, UDim.new(1, 0))
            local lbl = Create("TextLabel", {
                Position = UDim2.fromOffset(24, 0),
                Size = UDim2.new(1, -30, 1, 0),
                BackgroundTransparency = 1,
                Text = it.Name,
                TextColor3 = Theme.TextDim,
                Font = FONT_BOLD,
                TextSize = 11,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 2,
                Parent = chip,
            })

            local obj = { Row = chip }
            local hovering = false
            local function render(animate)
                local props = {
                    chip = { BackgroundColor3 = value and Theme.Accent or Theme.Inset, BackgroundTransparency = value and 0.78 or (hovering and 0.1 or 0.3) },
                    stroke = { Color = value and Theme.Accent or Theme.Stroke },
                    dot = { BackgroundColor3 = value and Theme.Accent or Theme.TextDim },
                    lbl = { TextColor3 = value and Theme.Text or Theme.TextDim },
                }
                local targets = { chip = chip, stroke = stroke, dot = dot, lbl = lbl }
                for k, p in pairs(props) do
                    if animate then
                        Tween(targets[k], p, 0.2)
                    else
                        for prop, val in pairs(p) do targets[k][prop] = val end
                    end
                end
            end
            table.insert(Window._hooks, function() render(false) end)

            function obj:Set(v, silent)
                value = v and true or false
                render(true)
                Window:_set(id, value)
                if not silent then SafeCall(it.Callback, value) end
            end
            function obj:Get() return value end

            chip.MouseEnter:Connect(function() hovering = true; if not value then render(true) end end)
            chip.MouseLeave:Connect(function() hovering = false; if not value then render(true) end end)
            chip.InputBegan:Connect(function(input)
                if IsPress(input) then Ripple(chip, input, 1) end
            end)
            chip.Activated:Connect(function() obj:Set(not value) end)

            -- Keybind tag
            local tag = Create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -6, 0.5, 0),
                Size = UDim2.fromOffset(34, 14),
                BackgroundTransparency = 1,
                Text = "",
                Font = FONT_BOLD,
                TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 3,
                Parent = chip,
            })
            Window:_bind(tag, "TextColor3", "Accent")
            local kb
            local function renderKey()
                local t = kb and kb:Tag() or ""
                tag.Text = t
                lbl.Size = UDim2.new(1, t ~= "" and -64 or -30, 1, 0)
            end
            kb = Window:_attachKeybind(id, chip, function() obj:Set(not value) end, renderKey)
            obj.Keybind = kb
            renderKey()

            render(false)
            if it.Callback then SafeCall(it.Callback, value) end
            objs[i] = obj
        end
        return objs
    end

    -- Collapsible body used by Expand / ToggleExpand
    local function ExpandBody(self, arrow, prefix)
        self._order += 1
        local wrapper = Create("Frame", {
            LayoutOrder = self._order,
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Visible = false,
            Parent = self.Body,
        })
        local sub = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = wrapper,
        })
        local layout = Create("UIListLayout", {
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = sub,
        })
        Create("UIPadding", { PaddingLeft = UDim.new(0, 10), Parent = sub })

        -- Thin accent line on the left of the sub items
        local guide = Create("Frame", {
            Position = UDim2.fromOffset(3, 2),
            Size = UDim2.new(0, 1, 1, -4),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.6,
            BorderSizePixel = 0,
            Parent = wrapper,
        })
        Window:_bind(guide, "BackgroundColor3", "Accent")

        local inner = NewContainer(sub, prefix)
        local open, token = false, 0
        function inner:SetOpen(v)
            open = v and true or false
            token += 1
            local my = token
            Tween(arrow, { Rotation = open and 90 or 0 }, 0.3, Enum.EasingStyle.Back)
            wrapper.AutomaticSize = Enum.AutomaticSize.None
            local h = layout.AbsoluteContentSize.Y / math.max(EffScale(wrapper), 0.01)
            if open then
                wrapper.Size = UDim2.new(1, 0, 0, 0)
                wrapper.Visible = true
                Tween(wrapper, { Size = UDim2.new(1, 0, 0, h) }, 0.28)
                task.delay(0.3, function()
                    if token == my and open then
                        wrapper.Size = UDim2.new(1, 0, 0, 0)
                        wrapper.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end)
            else
                wrapper.Size = UDim2.new(1, 0, 0, h)
                Tween(wrapper, { Size = UDim2.new(1, 0, 0, 0) }, 0.22)
                task.delay(0.24, function()
                    if token == my and not open then wrapper.Visible = false end
                end)
            end
        end
        function inner:IsOpen() return open end
        return inner
    end

    -- Expand: row with an arrow that opens a sub container
    function Container:CreateExpand(o)
        o = type(o) == "table" and o or { Name = tostring(o) }
        local name = o.Name or "Expand"
        local row = self:_row()
        RowLabel(row, name, 34)
        local arrow = Create("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(1, -18, 0.5, 0),
            Size = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1,
            Text = ">",
            Font = FONT_BOLD,
            TextSize = 13,
            ZIndex = 2,
            Parent = row,
        })
        Window:_bind(arrow, "TextColor3", "Accent")
        local hit = Create("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 6,
            Parent = row,
        })
        Hover(row, hit)

        local inner = ExpandBody(self, arrow, o.Flag or (self.Prefix .. "/" .. name))
        hit.Activated:Connect(function() inner:SetOpen(not inner:IsOpen()) end)
        if o.Open then inner:SetOpen(true) end
        return inner
    end

    -- ToggleExpand: a toggle with its own sub options (obj.Sub)
    function Container:CreateToggleExpand(o)
        o = o or {}
        local obj = self:CreateToggle(o)
        local row = obj.Row
        local arrow = Create("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(1, -62, 0.5, 0),
            Size = UDim2.fromOffset(24, 24),
            BackgroundTransparency = 1,
            Text = ">",
            Font = FONT_BOLD,
            TextSize = 13,
            AutoButtonColor = false,
            ZIndex = 7,
            Parent = row,
        })
        Window:_bind(arrow, "TextColor3", "Accent")
        obj:SetPad(80)

        local inner = ExpandBody(self, arrow, (o.Flag or (self.Prefix .. "/" .. (o.Name or "Toggle"))) .. "/sub")
        arrow.Activated:Connect(function() inner:SetOpen(not inner:IsOpen()) end)
        obj.Sub = inner
        return obj
    end

    -- Button: glow, gradient border, shine sweep, ripple, keybind
    function Container:CreateButton(o)
        o = o or {}
        local name = o.Name or "Button"
        local row = self:_row(Theme.RowH)
        row.ClipsDescendants = true
        row.BackgroundTransparency = 0

        local glow = Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.86,
            BorderSizePixel = 0,
            ZIndex = 1,
            Parent = row,
        })
        Corner(glow, 10)
        Window:_grad(glow, 0)
        Window:_grad(Stroke(row, Color3.new(1, 1, 1), 1.2), 45)

        local shine = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(-0.3, 0, 0.5, 0),
            Size = UDim2.new(0.22, 0, 2, 0),
            Rotation = 20,
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.82,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = row,
        })
        local function sweep()
            shine.Position = UDim2.new(-0.3, 0, 0.5, 0)
            Tween(shine, { Position = UDim2.new(1.3, 0, 0.5, 0) }, 0.55, Enum.EasingStyle.Quad)
        end

        local btn = Create("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = Theme.Text,
            Font = FONT_BOLD,
            TextSize = Theme.TextSize,
            AutoButtonColor = false,
            ZIndex = 3,
            Parent = row,
        })
        -- Optional icon: icon + text centered together
        local btnLabel
        local iconImage = GetIcon(o.Icon)
        if iconImage then
            btn.Text = ""
            local content = Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(0, 18),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                ZIndex = 3,
                Parent = btn,
            })
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 7),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = content,
            })
            local img = Create("ImageLabel", {
                LayoutOrder = 1,
                Size = UDim2.fromOffset(16, 16),
                BackgroundTransparency = 1,
                Image = iconImage,
                ImageColor3 = Theme.Accent,
                ScaleType = Enum.ScaleType.Fit,
                ZIndex = 3,
                Parent = content,
            })
            Window:_bind(img, "ImageColor3", "Accent")
            btnLabel = Create("TextLabel", {
                LayoutOrder = 2,
                Size = UDim2.fromOffset(0, 18),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Text = name,
                TextColor3 = Theme.Text,
                Font = FONT_BOLD,
                TextSize = Theme.TextSize,
                ZIndex = 3,
                Parent = content,
            })
            -- Little icon bounce on hover
            btn.MouseEnter:Connect(function()
                img.Rotation = -12
                Tween(img, { Rotation = 0 }, 0.35, Enum.EasingStyle.Back)
            end)
        end

        btn.MouseEnter:Connect(sweep)
        btn.MouseEnter:Connect(function() Tween(row, { BackgroundColor3 = Theme.Hover }, 0.12) end)
        btn.MouseLeave:Connect(function() Tween(row, { BackgroundColor3 = Theme.Inset }, 0.12) end)
        btn.InputBegan:Connect(function(input)
            if IsPress(input) then Ripple(row, input, 4) end
        end)
        btn.Activated:Connect(function()
            sweep()
            SafeCall(o.Callback)
        end)

        local baseText = name
        local kb
        local function renderKey()
            local t = kb and kb:Tag() or ""
            local s = t ~= "" and (baseText .. "  " .. t) or baseText
            if btnLabel then btnLabel.Text = s else btn.Text = s end
        end
        if not o.NoKeybind then
            kb = Window:_attachKeybind(o.Flag or (self.Prefix .. "/" .. name), btn, function()
                SafeCall(o.Callback)
            end, renderKey)
        end

        return {
            Row = row,
            Button = btn,
            Keybind = kb,
            SetText = function(_, t)
                baseText = t
                renderKey()
            end,
        }
    end

    -- Stepper: - number +
    function Container:CreateStepper(o)
        o = o or {}
        local name = o.Name or "Stepper"
        local min, max, step = o.Min or 0, o.Max or 10, o.Step or 1
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local value = math.clamp(Window:_get(id, o.Default or min), min, max)

        local row = self:_row(Theme.RowH)
        RowLabel(row, name, 104)

        local function stepBtn(txt, x)
            local b = Create("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, x, 0.5, 0),
                Size = UDim2.new(0, 26, 1, -8),
                BackgroundColor3 = Theme.Inset,
                Text = txt,
                Font = FONT_BOLD,
                TextSize = 14,
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = row,
            })
            Corner(b, 8)
            Window:_bind(b, "TextColor3", "Accent")
            b.MouseEnter:Connect(function() Tween(b, { BackgroundColor3 = Theme.Hover }, 0.12) end)
            b.MouseLeave:Connect(function() Tween(b, { BackgroundColor3 = Theme.Inset }, 0.12) end)
            return b
        end
        local plus = stepBtn("+", -6)
        local numLbl = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -34, 0.5, 0),
            Size = UDim2.fromOffset(30, 20),
            BackgroundTransparency = 1,
            TextColor3 = Theme.Text,
            Font = FONT_BOLD,
            TextSize = 12,
            ZIndex = 2,
            Parent = row,
        })
        local minus = stepBtn("-", -66)

        local obj = { Row = row }
        function obj:Set(v, silent)
            v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
            value = v
            numLbl.Text = tostring(v)
            numLbl.TextTransparency = 0.6
            Tween(numLbl, { TextTransparency = 0 }, 0.15)
            Window:_set(id, v)
            if not silent then SafeCall(o.Callback, v) end
        end
        function obj:Get() return value end
        plus.Activated:Connect(function() obj:Set(value + step) end)
        minus.Activated:Connect(function() obj:Set(value - step) end)
        obj:Set(value, true)
        if o.Callback then SafeCall(o.Callback, value) end
        return obj
    end

    -- Slider: gradient fill, growing thumb, value box you can type in
    function Container:CreateSlider(o)
        o = o or {}
        local name = o.Name or "Slider"
        local min, max = o.Min or 0, o.Max or 100
        local inc = o.Increment or 1
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local value = math.clamp(Window:_get(id, o.Default or min), min, max)

        local row = self:_row(Theme.RowH + 18)
        RowLabel(row, name, 76, false)

        local box = Create("TextBox", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -8, 0, 5),
            Size = UDim2.fromOffset(56, Theme.RowH - 10),
            BackgroundColor3 = Theme.Inset,
            Text = "",
            Font = FONT_BOLD,
            TextSize = 11,
            ClearTextOnFocus = false,
            ZIndex = 3,
            Parent = row,
        })
        Corner(box, 8)
        Window:_bind(box, "TextColor3", "Accent")
        local boxStroke = Stroke(box, Theme.Stroke)

        local track = Create("Frame", {
            Position = UDim2.new(0, 12, 0, Theme.RowH + 4),
            Size = UDim2.new(1, -24, 0, 6),
            BackgroundColor3 = Theme.Off,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = row,
        })
        Corner(track, UDim.new(1, 0))
        local fill = Create("Frame", {
            Size = UDim2.fromScale(0, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = track,
        })
        Corner(fill, UDim.new(1, 0))
        Window:_grad(fill, 0, false)
        local thumb = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(13, 13),
            BackgroundColor3 = Theme.Text,
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = fill,
        })
        Corner(thumb, UDim.new(1, 0))
        local hit = Create("TextButton", {
            Position = UDim2.new(0, 0, 0, Theme.RowH - 4),
            Size = UDim2.new(1, 0, 0, 24),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 4,
            Parent = row,
        })

        local function fmt(v)
            return tostring(v) .. (o.Suffix or "")
        end

        local obj = { Row = row }
        function obj:Set(v, silent, animate)
            v = math.clamp(math.floor(v / inc + 0.5) * inc, min, max)
            v = math.floor(v * 1000 + 0.5) / 1000
            value = v
            if not box:IsFocused() then box.Text = fmt(v) end
            local sz = UDim2.fromScale((v - min) / math.max(max - min, 1e-9), 1)
            if animate then Tween(fill, { Size = sz }, 0.15) else fill.Size = sz end
            Window:_set(id, v)
            if not silent then SafeCall(o.Callback, v) end
        end
        function obj:Get() return value end

        local function fromX(x)
            local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            obj:Set(min + (max - min) * rel)
        end

        TrackDrag(hit, function(input)
            local sc = row:FindFirstAncestorOfClass("ScrollingFrame")
            if sc then sc.ScrollingEnabled = false end
            Tween(thumb, { Size = UDim2.fromOffset(15, 15) }, 0.12, Enum.EasingStyle.Back)
            fromX(input.Position.X)
            return { x0 = input.Position.X, sc = sc }
        end, function(d, ctx)
            fromX(ctx.x0 + d.X)
        end, function(ctx)
            if ctx.sc then ctx.sc.ScrollingEnabled = true end
            Tween(thumb, { Size = UDim2.fromOffset(11, 11) }, 0.15)
        end)

        -- Typing a number in the box
        box.Focused:Connect(function()
            Tween(boxStroke, { Color = Theme.Accent }, 0.15)
            box.Text = tostring(value)
        end)
        box.FocusLost:Connect(function()
            Tween(boxStroke, { Color = Theme.Stroke }, 0.15)
            local n = tonumber((box.Text:gsub("[^%d%.%-]", "")))
            if n then obj:Set(n, false, true) end
            box.Text = fmt(value)
        end)

        obj:Set(value, true)
        if o.Callback then SafeCall(o.Callback, value) end
        return obj
    end

    -- Selector: click = next option, right click = previous
    function Container:CreateSelector(o)
        o = o or {}
        local name = o.Name or "Selector"
        local options = o.Options or { "None" }
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local value = Window:_get(id, o.Default or options[1])
        if not table.find(options, value) then value = options[1] end

        local row = self:_row()
        RowLabel(row, name, 110)
        local btn = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -6, 0.5, 0),
            Size = UDim2.fromOffset(96, TOUCH and 24 or 20),
            BackgroundColor3 = Theme.Inset,
            Text = "",
            Font = FONT_BOLD,
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = false,
            ZIndex = 2,
            Parent = row,
        })
        Corner(btn, 8)
        Window:_bind(btn, "TextColor3", "Accent")
        local st = Stroke(btn, Theme.Stroke)
        btn.MouseEnter:Connect(function()
            Tween(btn, { BackgroundColor3 = Theme.Hover }, 0.12)
            Tween(st, { Color = Theme.Accent }, 0.12)
        end)
        btn.MouseLeave:Connect(function()
            Tween(btn, { BackgroundColor3 = Theme.Inset }, 0.12)
            Tween(st, { Color = Theme.Stroke }, 0.12)
        end)

        local obj = { Row = row }
        function obj:Set(v, silent)
            value = v
            btn.Text = "‹  " .. tostring(v) .. "  ›"
            btn.TextTransparency = 1
            Tween(btn, { TextTransparency = 0 }, 0.2)
            Window:_set(id, v)
            if not silent then SafeCall(o.Callback, v) end
        end
        function obj:Get() return value end
        function obj:SetOptions(list, keep)
            options = list
            if not (keep and table.find(options, value)) then obj:Set(options[1]) end
        end

        btn.Activated:Connect(function()
            local i = table.find(options, value) or 0
            obj:Set(options[i % #options + 1])
        end)
        btn.MouseButton2Click:Connect(function()
            local i = table.find(options, value) or 1
            obj:Set(options[(i - 2) % #options + 1])
        end)

        obj:Set(value, true)
        if o.Callback then SafeCall(o.Callback, value) end
        return obj
    end

    -- Textbox (saved; fires on focus lost or only on Enter)
    function Container:CreateTextbox(o)
        o = o or {}
        local name = o.Name or "Textbox"
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local value = Window:_get(id, o.Default or "")

        local row = self:_row()
        RowLabel(row, name, 130)
        local box = Create("TextBox", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -6, 0.5, 0),
            Size = UDim2.fromOffset(116, TOUCH and 24 or 20),
            BackgroundColor3 = Theme.Inset,
            Text = value,
            PlaceholderText = o.Placeholder or "Type here...",
            PlaceholderColor3 = Theme.TextDim,
            TextColor3 = Theme.Text,
            Font = FONT_REG,
            TextSize = 11,
            ClearTextOnFocus = false,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
            Parent = row,
        })
        Corner(box, 8)
        local st = Stroke(box, Theme.Stroke)
        box.Focused:Connect(function() Tween(st, { Color = Theme.Accent }, 0.15) end)
        box.FocusLost:Connect(function(enter)
            Tween(st, { Color = Theme.Stroke }, 0.15)
            Window:_set(id, box.Text)
            if enter or not o.OnlyEnter then
                SafeCall(o.Callback, box.Text)
            end
        end)
        return {
            Row = row,
            Box = box,
            Get = function() return box.Text end,
            Set = function(_, t) box.Text = t end,
        }
    end

    -- ColorPicker: SV square + hue bar + quick swatches
    -- { Name, Default, Callback, Swatches = { { Color3, "name" } }, Flag }
    function Container:CreateColorPicker(o)
        o = o or {}
        local name = o.Name or "Color"
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local default = o.Default or Color3.new(1, 1, 1)
        local saved = Window:_get(id, nil)
        if type(saved) == "table" and tonumber(saved[1]) then
            default = Color3.fromRGB(saved[1], saved[2], saved[3])
        end
        local h, s, v = default:ToHSV()

        local row = self:_row()
        RowLabel(row, name, 58)
        local swatch = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(38, 20),
            BackgroundColor3 = default,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = row,
        })
        Corner(swatch, 8)
        Stroke(swatch, Color3.new(1, 1, 1), 1)
        local hit = Create("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 6,
            Parent = row,
        })
        Hover(row, hit)

        local body = self:_row(160)
        body.Visible = false

        local svBox = Create("Frame", {
            Position = UDim2.fromOffset(8, 8),
            Size = UDim2.new(1, -16, 0, 96),
            BackgroundColor3 = Color3.fromHSV(h, 1, 1),
            BorderSizePixel = 0,
            Parent = body,
        })
        Corner(svBox, 8)
        local white = Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = svBox,
        })
        Corner(white, 8)
        Create("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
        local black = Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = svBox,
        })
        Corner(black, 8)
        Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = black })
        local svCur = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(12, 12),
            BackgroundTransparency = 1,
            ZIndex = 5,
            Parent = svBox,
        })
        Corner(svCur, UDim.new(1, 0))
        Stroke(svCur, Color3.new(1, 1, 1), 2)
        local svHit = Create("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 6,
            Parent = svBox,
        })

        local hueBar = Create("Frame", {
            Position = UDim2.fromOffset(8, 112),
            Size = UDim2.new(1, -16, 0, 14),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Parent = body,
        })
        Corner(hueBar, 8)
        local stops = {}
        for i = 0, 6 do
            stops[#stops + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i == 6 and 0.9999 or i / 6, 1, 1))
        end
        Create("UIGradient", { Color = ColorSequence.new(stops), Parent = hueBar })
        local hueCur = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(6, 20),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 5,
            Parent = hueBar,
        })
        Corner(hueCur, 3)
        Stroke(hueCur, Color3.new(0, 0, 0), 1)
        local hueHit = Create("TextButton", {
            Position = UDim2.fromOffset(0, -6),
            Size = UDim2.new(1, 0, 1, 12),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 6,
            Parent = hueBar,
        })

        local quick = Create("Frame", {
            Position = UDim2.fromOffset(8, 134),
            Size = UDim2.new(1, -16, 0, 18),
            BackgroundTransparency = 1,
            Parent = body,
        })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = quick,
        })

        local obj = { Row = row }
        local function render()
            local c = Color3.fromHSV(h, s, v)
            swatch.BackgroundColor3 = c
            svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            svCur.Position = UDim2.fromScale(s, 1 - v)
            hueCur.Position = UDim2.fromScale(h, 0.5)
            return c
        end
        local function fire(tag)
            local c = render()
            Window:_set(id, { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) })
            if o.Callback then pcall(o.Callback, c, tag) end
        end
        function obj:Get() return Color3.fromHSV(h, s, v) end
        function obj:SetColor(c, silent)
            h, s, v = c:ToHSV()
            if silent then render() else fire() end
        end

        for i, sw in ipairs(o.Swatches or {}) do
            local b = Create("TextButton", {
                LayoutOrder = i,
                Size = UDim2.fromOffset(18, 18),
                BackgroundColor3 = sw[1],
                Text = "",
                AutoButtonColor = false,
                Parent = quick,
            })
            Corner(b, 4)
            Stroke(b, Color3.new(1, 1, 1), 1)
            b.Activated:Connect(function()
                h, s, v = sw[1]:ToHSV()
                fire(sw[2])
            end)
        end

        local function setSV(pos)
            s = math.clamp((pos.X - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
            v = 1 - math.clamp((pos.Y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
            fire()
        end
        local function setHue(x)
            h = math.clamp((x - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 0.9999)
            fire()
        end
        local function lockScroll(input)
            local sc = row:FindFirstAncestorOfClass("ScrollingFrame")
            if sc then sc.ScrollingEnabled = false end
            return { p0 = InputPos(input), sc = sc }
        end
        local function unlockScroll(ctx)
            if ctx.sc then ctx.sc.ScrollingEnabled = true end
        end
        TrackDrag(svHit, function(input)
            setSV(InputPos(input))
            return lockScroll(input)
        end, function(d, ctx)
            setSV(ctx.p0 + d)
        end, unlockScroll)
        TrackDrag(hueHit, function(input)
            setHue(input.Position.X)
            return lockScroll(input)
        end, function(d, ctx)
            setHue(ctx.p0.X + d.X)
        end, unlockScroll)

        hit.Activated:Connect(function() body.Visible = not body.Visible end)
        render()
        return obj
    end

    -----------------------------------------------------------------
    -- Tabs
    -----------------------------------------------------------------
    -- Window:CreateTab("Main", "house")  -- second arg = icon name or asset id
    function Window:CreateTab(name, icon)
        local tabIcon = GetIcon(icon)
        local btn = Create("TextButton", {
            LayoutOrder = #self.Tabs + 1,
            Size = UDim2.new(1, 0, 0, TOUCH and 36 or 34),
            BackgroundColor3 = Theme.Inset,
            BackgroundTransparency = 1,
            Text = (tabIcon and "            " or "      ") .. name,
            TextColor3 = Theme.TextDim,
            Font = FONT_BOLD,
            TextSize = Theme.TextSize + 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = false,
            Parent = TabList,
        })
        Corner(btn, 10)
        local btnStroke = Stroke(btn, Color3.new(1, 1, 1), 1)
        btnStroke.Transparency = 1
        Window:_grad(btnStroke, 45)

        local indicator = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 5, 0.5, 0),
            Size = UDim2.new(0, 3, 0, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Parent = btn,
        })
        Corner(indicator, UDim.new(1, 0))
        Window:_grad(indicator, 90)

        -- Tab icon (follows the text color, accent when selected)
        local iconLbl
        if tabIcon then
            iconLbl = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 15, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                BackgroundTransparency = 1,
                Image = tabIcon,
                ImageColor3 = Theme.TextDim,
                ScaleType = Enum.ScaleType.Fit,
                Parent = btn,
            })
        end

        local page = Create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageTransparency = 0.3,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ElasticBehavior = Enum.ElasticBehavior.Never,
            Visible = false,
            Parent = Pages,
        })
        Window:_bind(page, "ScrollBarImageColor3", "Accent")

        if iconLbl then
            local function paintIcon()
                iconLbl.ImageColor3 = page.Visible and Theme.Accent or btn.TextColor3
            end
            btn:GetPropertyChangedSignal("TextColor3"):Connect(paintIcon)
            page:GetPropertyChangedSignal("Visible"):Connect(function()
                paintIcon()
                if page.Visible then
                    iconLbl.Size = UDim2.fromOffset(12, 12)
                    Tween(iconLbl, { Size = UDim2.fromOffset(16, 16) }, 0.3, Enum.EasingStyle.Back)
                end
            end)
            table.insert(Window._hooks, paintIcon)
        end
        Create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page })
        Create("UIPadding", {
            PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 16),
            PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 12),
            Parent = page,
        })

        -- A tab is also a container (elements can go straight on the page)
        local tab = NewContainer(page, name)
        tab.Name, tab.Page, tab.Button = name, page, btn

        function tab:Select()
            for _, t in ipairs(Window.Tabs) do
                if t ~= self then
                    t.Page.Visible = false
                    Tween(t.Button, { TextColor3 = Theme.TextDim, BackgroundTransparency = 1 }, 0.15)
                    Tween(t._stroke, { Transparency = 1 }, 0.15)
                    Tween(t._indicator, { Size = UDim2.new(0, 3, 0, 0) }, 0.15)
                end
            end
            -- Slide the page in and pop its cards one by one
            page.Position = UDim2.fromOffset(20, 0)
            page.Visible = true
            Tween(page, { Position = UDim2.fromOffset(0, 0) }, 0.3)
            local n = 0
            for _, child in ipairs(page:GetChildren()) do
                if child:IsA("GuiObject") then
                    n += 1
                    local sc = child:FindFirstChild("_pop") or Create("UIScale", { Name = "_pop", Parent = child })
                    sc.Scale = 0.96
                    task.delay(math.min(n - 1, 8) * 0.04, function()
                        Tween(sc, { Scale = 1 }, 0.45)
                    end)
                end
            end
            Tween(btn, { TextColor3 = Theme.Text, BackgroundTransparency = 0.15 }, 0.2)
            Tween(btnStroke, { Transparency = 0.55 }, 0.2)
            Tween(indicator, { Size = UDim2.new(0, 3, 0, 16) }, 0.25, Enum.EasingStyle.Back)
        end

        -- Group: card with pulsing pip and gradient title
        function tab:CreateGroup(title)
            self._order += 1
            local card = Create("Frame", {
                LayoutOrder = self._order,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = page,
            })
            Corner(card, 14)
            local cs = Stroke(card, Theme.Stroke)
            cs.Transparency = 0.4
            Window:_bind(cs, "Color", "Stroke")
            local cardGrad = Create("UIGradient", {
                Color = ColorSequence.new(Theme.Inset:Lerp(Theme.Accent, 0.06), Theme.BgPanel),
                Rotation = 90,
                Parent = card,
            })
            table.insert(Window._hooks, function()
                cardGrad.Color = ColorSequence.new(Theme.Inset:Lerp(Theme.Accent, 0.06), Theme.BgPanel)
            end)
            Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })
            Create("UIPadding", {
                PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
                PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
                Parent = card,
            })
            local head = Create("Frame", {
                LayoutOrder = 0,
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundTransparency = 1,
                Parent = card,
            })
            -- Soft divider under the group title (fades out to the right)
            local divider = Create("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, 0, 1, 0),
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Theme.Stroke,
                BorderSizePixel = 0,
                Parent = head,
            })
            Window:_bind(divider, "BackgroundColor3", "Stroke")
            Create("UIGradient", {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.1),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = divider,
            })
            local pip = Create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, -2),
                Size = UDim2.fromOffset(4, 12),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = head,
            })
            Corner(pip, UDim.new(1, 0))
            Window:_grad(pip, 90)
            table.insert(Window._anims, { kind = "pulse", inst = pip, lo = 0, hi = 0.55, spd = 3, ph = math.random() * 6 })
            local gTitle = Create("TextLabel", {
                Position = UDim2.fromOffset(11, 0),
                Size = UDim2.new(1, -11, 1, -4),
                BackgroundTransparency = 1,
                Text = string.upper(title),
                TextColor3 = Color3.new(1, 1, 1),
                Font = FONT_BOLD,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = head,
            })
            Window:_grad(gTitle, 0)
            return NewContainer(card, name .. "/" .. title)
        end

        tab._stroke, tab._indicator = btnStroke, indicator

        btn.MouseEnter:Connect(function()
            if not page.Visible then Tween(btn, { TextColor3 = Theme.Text, BackgroundTransparency = 0.7 }, 0.1) end
        end)
        btn.MouseLeave:Connect(function()
            if not page.Visible then Tween(btn, { TextColor3 = Theme.TextDim, BackgroundTransparency = 1 }, 0.1) end
        end)
        btn.Activated:Connect(function() tab:Select() end)

        table.insert(self.Tabs, tab)
        if #self.Tabs == 1 then tab:Select() end
        return tab
    end

    -----------------------------------------------------------------
    -- Floating panels v3
    -- Card with a soft layered shadow, neutral hairline border and a
    -- per-panel tone (icon chip + faint header wash) for identity.
    -- Smooth collapse, lock, edge snap, bring-to-front, saved state.
    -----------------------------------------------------------------

    -- Each panel gets its own tone between Accent and Accent2 (stable per name)
    local function PanelToneT(name)
        local h = 0
        for i = 1, #name do h = (h * 31 + string.byte(name, i)) % 1009 end
        return (h % 6) / 5
    end

    -- Soft shadow made of a few rounded layers (no image assets needed)
    local SHADOW_LAYERS = { { 2, 0.82 }, { 6, 0.9 }, { 12, 0.95 } } -- { spread px, transparency }
    local function MakeShadow(parent, radius)
        local box = Create("Frame", {
            Name = "Shadow",
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            Parent = parent,
        })
        local layers = {}
        for i, def in ipairs(SHADOW_LAYERS) do
            local l = Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 3 + i),
                Size = UDim2.new(1, def[1] * 2, 1, def[1] * 2),
                BackgroundColor3 = Color3.new(0, 0, 0),
                BackgroundTransparency = def[2],
                BorderSizePixel = 0,
                Parent = box,
            })
            Corner(l, radius + def[1])
            layers[i] = { frame = l, base = def[2] }
        end
        -- k = 1 normal, < 1 lighter, > 1 deeper (used while dragging)
        local function setDepth(k, t)
            for _, l in ipairs(layers) do
                local tr = 1 - (1 - l.base) * k
                if t then Tween(l.frame, { BackgroundTransparency = tr }, t) else l.frame.BackgroundTransparency = tr end
            end
        end
        return box, setDepth
    end

    function Window:CreateFloat(title, o)
        o = o or {}
        local width = o.Width or 190
        -- Size set with the corner grip: { width, bodyHeight } (height 0 = fit content)
        local MIN_W, MAX_W, MIN_H = 130, 520, 40
        local customH
        do
            local sz = self._saved["size/float/" .. title]
            if type(sz) == "table" then
                if tonumber(sz[1]) then width = math.clamp(tonumber(sz[1]), MIN_W, MAX_W) end
                if tonumber(sz[2]) and tonumber(sz[2]) > 0 then customH = math.max(tonumber(sz[2]), MIN_H) end
            end
        end
        local SNAP, MARGIN, RADIUS = 14, 6, 14
        -- Default spot: columns that fit the screen (never off-screen)
        local defP = o.Position
        if not defP then
            local v = Viewport()
            local slot = width + 12
            local cols = math.max(1, math.floor((v.X - 16) / slot))
            local k = #self.Floats
            defP = UDim2.fromOffset(
                math.clamp(16 + (k % cols) * slot, 8, math.max(v.X - width - 8, 8)),
                math.clamp(80 + math.floor(k / cols) * 40, 8, math.max(v.Y - 80, 8))
            )
        end
        local pos = defP
        local saved = self._saved["pos/float/" .. title]
        if type(saved) == "table" and saved[1] and saved[2] then
            local v = Viewport()
            pos = UDim2.fromOffset(math.clamp(saved[1], -width + 70, v.X - 70), math.clamp(saved[2], 0, v.Y - 40))
        end
        local visible = o.Visible ~= false
        local locked = self._saved["lock/float/" .. title] == true
        local collapsed = self._saved["min/float/" .. title] == true

        -- Panel tone (o.Accent = Color3 to force one): used by the badge and lock only,
        -- the border and the title gradient always follow the theme like Main
        local toneT = PanelToneT(title)
        local function tone()
            return typeof(o.Accent) == "Color3" and o.Accent or Theme.Accent:Lerp(Theme.Accent2, toneT)
        end

        -- Stacking: every panel gets its own layer; pressing one brings it to the front
        self._floatZ = (self._floatZ or 2) + 2
        local shadow, setShadow = MakeShadow(FloatRoot, RADIUS)
        shadow.ZIndex = self._floatZ - 1

        -- Same glass body as Main: dark base, very soft vertical falloff and a thin
        -- accent border that rotates. Clipped so the header fill keeps the round top.
        local frame = Create("Frame", {
            Name = title,
            Position = pos,
            Size = UDim2.fromOffset(width, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Black,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Visible = visible,
            ZIndex = self._floatZ,
            Parent = FloatRoot,
        })
        Corner(frame, RADIUS)
        Create("UIGradient", {
            Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(214, 220, 224)),
            Rotation = 90,
            Parent = frame,
        })
        local border = Stroke(frame, Color3.new(1, 1, 1), 1.4)
        border.Transparency = 0.3
        self:_grad(border, 45)
        -- The rotating border only runs while the panel is on screen
        self._anims[#self._anims].gate = function() return visible and frame.Visible end
        local fscale = Create("UIScale", { Scale = self:_panelScaleFor(title), Parent = frame })

        local holder = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = frame,
        })
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = holder })

        -- Header: same pieces as Main (BgPanel fill with round top, light top edge,
        -- moving light sweep, animated accent line underneath)
        local subtitle = o.Subtitle
        local headerH = (TOUCH and 38 or 34) + (subtitle and 6 or 0)
        local fHeader = Create("Frame", {
            Name = "Header",
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, headerH),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = holder,
        })
        -- Open panel: the fill is taller than the header so its bottom corners are
        -- cut by the clip. Collapsed: it is exactly the header, so all corners round.
        local hFill = Create("Frame", {
            Name = "Fill",
            Size = UDim2.new(1, 0, 0, headerH + (collapsed and 0 or RADIUS)),
            BackgroundColor3 = Theme.BgPanel,
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = fHeader,
        })
        Corner(hFill, RADIUS)
        Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 1),
            Size = UDim2.new(1, -RADIUS * 2, 0, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.9,
            BorderSizePixel = 0,
            ZIndex = 1,
            Parent = fHeader,
        })
        local scan = Create("Frame", {
            Size = UDim2.new(0.22, 0, 1, 0),
            Position = UDim2.new(-0.3, 0, 0, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.96,
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = fHeader,
        })
        Create("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Parent = scan,
        })
        local function onScreen() return visible and frame.Visible end
        table.insert(self._anims, { kind = "scan", inst = scan, gate = onScreen })

        -- Pulsing accent pip (same one the Main cards use) in place of an icon
        local pip = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 10, 0.5, 0),
            Size = UDim2.fromOffset(4, 14),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = fHeader,
        })
        Corner(pip, UDim.new(1, 0))
        local pipGrad = self:_grad(pip, 90)
        if typeof(o.Accent) == "Color3" then
            pipGrad.Enabled = false
            pip.BackgroundColor3 = o.Accent
        end
        table.insert(self._anims, { kind = "pulse", inst = pip, lo = 0, hi = 0.5, spd = 3, ph = math.random() * 6, gate = onScreen })

        -- Header buttons (right side): collapse, and lock when there is room (no close).
        -- Hover: icon turns accent and grows, press: it sinks, release: it springs back.
        local bs = TOUCH and 24 or 20
        local function iconButton(icon, xOff, idle)
            idle = idle or function() return Theme.TextDim end
            local b = HeaderButton(fHeader, "", xOff, bs)
            local img = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(12, 12),
                BackgroundTransparency = 1,
                Image = GetIcon(icon) or "",
                ImageColor3 = idle(),
                ZIndex = 6,
                Parent = b,
            })
            b.MouseEnter:Connect(function()
                Tween(img, { ImageColor3 = Theme.Accent, Size = UDim2.fromOffset(14, 14) }, 0.18, Enum.EasingStyle.Back)
            end)
            b.MouseLeave:Connect(function()
                Tween(img, { ImageColor3 = idle(), Size = UDim2.fromOffset(12, 12) }, 0.15)
            end)
            b.MouseButton1Down:Connect(function()
                Tween(img, { Size = UDim2.fromOffset(9, 9) }, 0.07)
            end)
            b.MouseButton1Up:Connect(function()
                Tween(img, { Size = UDim2.fromOffset(14, 14) }, 0.22, Enum.EasingStyle.Back)
            end)
            return b, img
        end
        local collapse, chevron = iconButton("chevron-down", -6)
        chevron.Rotation = collapsed and 90 or 0
        local lockB, lockImg
        local showLock = o.Lock ~= false and width >= 170
        if showLock then
            lockB, lockImg = iconButton(locked and "lock" or "lock-open", -6 - bs, function()
                return locked and tone() or Theme.TextDim
            end)
        end
        local buttonsW = bs * (showLock and 2 or 1) + 10
        local textX = 22

        -- Title (+ optional subtitle) and a small badge pill
        local textBox = Create("Frame", {
            Position = UDim2.fromOffset(textX, 0),
            Size = UDim2.new(1, -(textX + buttonsW), 1, 0),
            BackgroundTransparency = 1,
            Parent = fHeader,
        })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 1),
            Parent = textBox,
        })
        local titleRow = Create("Frame", {
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 15),
            BackgroundTransparency = 1,
            Parent = textBox,
        })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = titleRow,
        })
        local fTitle = Create("TextLabel", {
            LayoutOrder = 1,
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Color3.new(1, 1, 1),
            Font = FONT_BOLD,
            TextSize = TOUCH and 13 or 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = titleRow,
        })
        -- Accent gradient on the title, like the group titles in Main
        self:_grad(fTitle, 0)
        -- Keep the title from pushing the badge out of the header
        local function fitTitle()
            local k = frame.AbsoluteSize.X > 0 and frame.AbsoluteSize.X / width or 1
            fTitle.AutomaticSize = Enum.AutomaticSize.None
            fTitle.Size = UDim2.new(0, math.max(textBox.AbsoluteSize.X / k, 10), 1, 0)
        end
        local badge = Create("TextLabel", {
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 14),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = tone(),
            BackgroundTransparency = 0.8,
            Text = "",
            TextColor3 = tone(),
            Font = FONT_BOLD,
            TextSize = 9,
            Visible = false,
            Parent = titleRow,
        })
        Corner(badge, 7)
        Create("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5), Parent = badge })
        local badgeScale = Create("UIScale", { Scale = 1, Parent = badge })
        local subLbl
        if subtitle then
            subLbl = Create("TextLabel", {
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 12),
                BackgroundTransparency = 1,
                Text = tostring(subtitle),
                TextColor3 = Theme.TextDim,
                Font = FONT_REG,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = textBox,
            })
        end
        fitTitle()
        textBox:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if not badge.Visible then fitTitle() end
        end)

        -- Animated accent line under the header (same as Main; fades out when collapsed)
        local line = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, 0),
            Size = UDim2.new(1, -28, 0, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = collapsed and 1 or 0,
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = fHeader,
        })
        Corner(line, 1)
        local lineGrad = self:_grad(line, 0)
        lineGrad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.2, 0.25),
            NumberSequenceKeypoint.new(0.8, 0.25),
            NumberSequenceKeypoint.new(1, 1),
        })
        table.insert(self._anims, { kind = "slide", g = lineGrad, spd = 1.5, gate = onScreen })

        -- Body inside a clip frame so collapse can animate its height.
        -- Fit-content mode: body sits in the clip and the panel follows it.
        -- Custom height (grip): body moves into a scroller of that height.
        local clip = Create("Frame", {
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, customH or 0),
            AutomaticSize = customH and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Parent = holder,
        })
        local scroller = Create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Stroke,
            ElasticBehavior = Enum.ElasticBehavior.Never,
            Visible = customH ~= nil,
            Parent = clip,
        })
        local body = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = customH and scroller or clip,
        })
        Create("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = body })
        Create("UIPadding", {
            PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10),
            PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
            Parent = body,
        })

        -- Recolor what is not covered by the shared theme hooks (badge, lock, scrollbar)
        local function paint()
            local t = tone()
            badge.BackgroundColor3 = t
            badge.TextColor3 = t
            if lockImg then lockImg.ImageColor3 = locked and t or Theme.TextDim end
            scroller.ScrollBarImageColor3 = Theme.Accent
        end
        table.insert(self._hooks, paint)

        -- Shadow follows the card (position, size, visibility)
        local function syncShadow()
            local rp = FloatRoot.AbsolutePosition
            shadow.Position = UDim2.fromOffset(frame.AbsolutePosition.X - rp.X, frame.AbsolutePosition.Y - rp.Y)
            shadow.Size = UDim2.fromOffset(frame.AbsoluteSize.X, frame.AbsoluteSize.Y)
            shadow.Visible = frame.Visible
        end
        frame:GetPropertyChangedSignal("AbsolutePosition"):Connect(syncShadow)
        frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncShadow)
        frame:GetPropertyChangedSignal("Visible"):Connect(syncShadow)
        task.defer(syncShadow)

        -- Real pixel scale of the panel (UIScale and any parent scale)
        local function pxScale()
            local w = frame.AbsoluteSize.X
            return (w > 0) and (w / width) or 1
        end

        local float   -- the container, created below (the animations read its Scale)
        local animId = 0
        local function setCollapsed(c, instant)
            collapsed = c
            animId += 1
            local id = animId
            Window:_set("min/float/" .. title, c)
            local function T(obj, props, time, style, dir)
                return Tween(obj, props, instant and 0 or time, style, dir)
            end
            -- Chevron spins with a little overshoot, accent line and header fill follow
            T(chevron, { Rotation = c and 90 or 0 }, 0.32, Enum.EasingStyle.Back)
            T(line, { BackgroundTransparency = c and 1 or 0 }, 0.2)
            T(hFill, { Size = UDim2.new(1, 0, 0, headerH + (c and 0 or RADIUS)) }, 0.26, Enum.EasingStyle.Quint)
            local full = customH or (body.AbsoluteSize.Y / pxScale())
            if instant then
                clip.Visible = not c
                clip.AutomaticSize = (c or customH) and Enum.AutomaticSize.None or Enum.AutomaticSize.Y
                clip.Size = UDim2.new(1, 0, 0, (not c and customH) or 0)
                return
            end
            -- Minimize / restore: the body folds, and the whole card squashes a little
            -- and springs back so it feels physical
            Tween(fscale, { Scale = float.Scale * (c and 0.97 or 0.985) }, 0.1)
            task.delay(0.1, function()
                if id == animId then
                    Tween(fscale, { Scale = float.Scale }, 0.34, Enum.EasingStyle.Back)
                end
            end)
            setShadow(c and 0.55 or 1.3, 0.12)
            task.delay(0.14, function()
                if id == animId then setShadow(1, 0.3) end
            end)
            clip.AutomaticSize = Enum.AutomaticSize.None
            if c then
                clip.Size = UDim2.new(1, 0, 0, full)
                Tween(clip, { Size = UDim2.new(1, 0, 0, 0) }, 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
                task.delay(0.3, function()
                    if id == animId then clip.Visible = false end
                end)
            else
                clip.Visible = true
                clip.Size = UDim2.new(1, 0, 0, 0)
                Tween(clip, { Size = UDim2.new(1, 0, 0, full) }, 0.32, Enum.EasingStyle.Quint)
                task.delay(0.34, function()
                    if id == animId then
                        if customH then
                            clip.Size = UDim2.new(1, 0, 0, customH)
                        else
                            clip.AutomaticSize = Enum.AutomaticSize.Y
                            clip.Size = UDim2.new(1, 0, 0, 0)
                        end
                    end
                end)
            end
        end

        local function setLocked(l)
            locked = l
            Window:_set("lock/float/" .. title, l)
            if lockImg then
                lockImg.Image = GetIcon(l and "lock" or "lock-open") or ""
                lockImg.Rotation = l and -25 or 25
                Tween(lockImg, { ImageColor3 = l and tone() or Theme.TextDim, Rotation = 0 }, 0.4, Enum.EasingStyle.Back)
            end
            -- Border flashes when the panel is locked / unlocked
            border.Thickness = 2.4
            border.Transparency = 0
            Tween(border, { Thickness = 1.4, Transparency = 0.3 }, 0.4)
        end

        -- Keep the panel on screen and pull it to an edge when it is close
        local function settle(animate)
            local v = Viewport()
            local w, h = frame.AbsoluteSize.X, frame.AbsoluteSize.Y
            local x, y = frame.Position.X.Offset, frame.Position.Y.Offset
            x = math.clamp(x, MARGIN, math.max(v.X - w - MARGIN, MARGIN))
            y = math.clamp(y, MARGIN, math.max(v.Y - h - MARGIN, MARGIN))
            if x - MARGIN < SNAP then x = MARGIN end
            if (v.X - w - MARGIN) - x < SNAP then x = math.max(v.X - w - MARGIN, MARGIN) end
            if y - MARGIN < SNAP then y = MARGIN end
            local target = UDim2.fromOffset(math.round(x), math.round(y))
            if animate then Tween(frame, { Position = target }, 0.18) else frame.Position = target end
            return target
        end

        float = NewContainer(body, "float/" .. title)
        float.Frame, float.UIScale, float.DefaultPos = frame, fscale, defP
        float.Name, float.Scale = title, fscale.Scale
        float.DefaultWidth = o.Width or 190

        -- Bring this panel above the others
        local function toFront()
            if frame.ZIndex >= (Window._floatZ or 0) then return end
            Window._floatZ += 2
            frame.ZIndex = Window._floatZ
            shadow.ZIndex = Window._floatZ - 1
        end

        -- Hover: the border gets brighter and a touch thicker, the shadow deepens
        frame.MouseEnter:Connect(function()
            Tween(border, { Transparency = 0.1, Thickness = 1.8 }, 0.18)
            setShadow(1.15, 0.2)
        end)
        frame.MouseLeave:Connect(function()
            Tween(border, { Transparency = 0.3, Thickness = 1.4 }, 0.25)
            setShadow(1, 0.25)
        end)
        -- Header hover: fill picks up a faint accent wash
        fHeader.MouseEnter:Connect(function()
            Tween(hFill, { BackgroundColor3 = Theme.BgPanel:Lerp(Theme.Accent, 0.08) }, 0.15)
        end)
        fHeader.MouseLeave:Connect(function()
            Tween(hFill, { BackgroundColor3 = Theme.BgPanel }, 0.2)
        end)

        -- Drag by the header (blocked while locked); the panel lifts while dragging
        TrackDrag(fHeader, function()
            toFront()
            Tween(hFill, { BackgroundColor3 = Theme.BgPanel:Lerp(Theme.Accent, 0.16) }, 0.08)
            if not locked then
                setShadow(1.5, 0.15)
                Tween(fscale, { Scale = float.Scale * 1.015 }, 0.15)
                Tween(border, { Transparency = 0, Thickness = 2 }, 0.15)
            end
            return { x = frame.Position.X.Offset, y = frame.Position.Y.Offset, locked = locked }
        end, function(d, ctx)
            if ctx.locked then return end
            local v = Viewport()
            frame.Position = UDim2.fromOffset(
                math.round(math.clamp(ctx.x + d.X, -frame.AbsoluteSize.X + 70, v.X - 70)),
                math.round(math.clamp(ctx.y + d.Y, 0, v.Y - 40))
            )
        end, function(ctx)
            Tween(hFill, { BackgroundColor3 = Theme.BgPanel:Lerp(Theme.Accent, 0.08) }, 0.2)
            if ctx.locked then return end
            setShadow(1, 0.25)
            Tween(fscale, { Scale = float.Scale }, 0.3, Enum.EasingStyle.Back)
            Tween(border, { Transparency = 0.3, Thickness = 1.4 }, 0.25)
            local p = settle(true)
            Window:_set("pos/float/" .. title, { p.X.Offset, p.Y.Offset })
        end)

        -- Corner grip (///) in a footer row at the bottom-right of the body:
        -- drag sideways for width, up/down for height (saved per panel).
        -- Dragging down to the content height goes back to "fit content".
        do
            local footer = Create("Frame", {
                LayoutOrder = 3,
                -- Grip is a bit taller than the footer: the extra part sits in the
                -- body's bottom padding, so it never covers a control
                Size = UDim2.new(1, 0, 0, TOUCH and 16 or 10),
                BackgroundTransparency = 1,
                Parent = holder,
            })
            local grip = MakeGrip(footer)
            grip.Position = UDim2.new(1, -3, 1, -1)
            grip.ZIndex = 30

            local function applyH(h)
                customH = h
                -- Move the body between the clip (fit) and the scroller (fixed)
                body.Parent = h and scroller or clip
                scroller.Visible = h ~= nil
                if collapsed then return end
                if h then
                    clip.AutomaticSize = Enum.AutomaticSize.None
                    clip.Size = UDim2.new(1, 0, 0, h)
                else
                    clip.AutomaticSize = Enum.AutomaticSize.Y
                    clip.Size = UDim2.new(1, 0, 0, 0)
                end
            end
            TrackDrag(grip, function()
                toFront()
                local px = math.max(pxScale(), 0.01)
                return {
                    w = width,
                    h = customH or (clip.AbsoluteSize.Y / px),
                    px = px,
                    locked = locked,
                }
            end, function(d, ctx)
                if ctx.locked then return end
                local v = Viewport()
                local maxW = math.min(MAX_W, (v.X - 2 * MARGIN) / ctx.px)
                width = math.floor(math.clamp(ctx.w + d.X / ctx.px, MIN_W, math.max(maxW, MIN_W)))
                frame.Size = UDim2.fromOffset(width, 0)
                if not collapsed then
                    local content = body.AbsoluteSize.Y / ctx.px
                    local h = math.floor(math.max(ctx.h + d.Y / ctx.px, MIN_H))
                    applyH(h < content - 1 and h or nil)
                end
            end, function(ctx)
                if ctx.locked then return end
                fitTitle()
                settle(true)
                Window:_set("size/float/" .. title, { width, customH or 0 })
            end)
            -- Footer (and grip) only while the body is open
            local function gripVis() footer.Visible = clip.Visible end
            clip:GetPropertyChangedSignal("Visible"):Connect(gripVis)
            gripVis()
            float.SetSize = function(_, w, h)
                if w then width = math.clamp(w, MIN_W, MAX_W); frame.Size = UDim2.fromOffset(width, 0) end
                applyH(h and h > 0 and math.max(h, MIN_H) or nil)
                fitTitle()
                Window:_set("size/float/" .. title, { width, customH or 0 })
            end
        end

        -- Open / close: the panel rises and pops in with a little overshoot, its border
        -- and shadow fade in; closing sinks and shrinks it first, then hides it
        local openId = 0
        function float:SetVisible(v, instant)
            v = v and true or false
            if v == visible and frame.Visible == v and not instant then return end
            visible = v
            openId += 1
            local id = openId
            if v then
                frame.Visible = true
                toFront()
                fscale.Scale = float.Scale * 0.88
                border.Transparency = 1
                setShadow(0, 0)
                task.defer(function()
                    if id ~= openId then return end
                    local rest = settle(false)
                    frame.Position = rest + UDim2.fromOffset(0, 16)
                    Tween(frame, { Position = rest }, 0.38, Enum.EasingStyle.Quint)
                    Tween(fscale, { Scale = float.Scale }, 0.4, Enum.EasingStyle.Back)
                    Tween(border, { Transparency = 0.3 }, 0.35)
                    setShadow(1, 0.4)
                end)
            else
                local rest = frame.Position
                Tween(frame, { Position = rest + UDim2.fromOffset(0, 10) }, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                Tween(fscale, { Scale = float.Scale * 0.9 }, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                Tween(border, { Transparency = 1 }, 0.16)
                setShadow(0, 0.16)
                task.delay(0.2, function()
                    if id ~= openId then return end
                    frame.Visible = false
                    -- Back to the rest state so the next open (and saved position) is clean
                    frame.Position = rest
                    fscale.Scale = float.Scale
                    border.Transparency = 0.3
                end)
            end
        end
        function float:GetVisible() return visible end
        function float:Toggle() self:SetVisible(not visible) end
        function float:SetCollapsed(c) setCollapsed(c == true) end
        function float:GetCollapsed() return collapsed end
        function float:SetLocked(l) setLocked(l == true) end
        function float:GetLocked() return locked end
        function float:SetTitle(t)
            fTitle.Text = tostring(t)
        end
        function float:SetSubtitle(t)
            if subLbl then subLbl.Text = tostring(t or "") end
        end
        -- Small pill next to the title (nil / "" hides it), e.g. a count
        function float:SetBadge(t)
            local txt = t ~= nil and tostring(t) or ""
            badge.Text = txt
            badge.Visible = txt ~= ""
            if txt ~= "" then
                -- The pill pops when its text changes
                badgeScale.Scale = 0.6
                Tween(badgeScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
                fTitle.AutomaticSize = Enum.AutomaticSize.X
                fTitle.Size = UDim2.new(0, 0, 1, 0)
                task.defer(function()
                    local room = textBox.AbsoluteSize.X / math.max(pxScale(), 0.01)
                    local bw = badge.AbsoluteSize.X / math.max(pxScale(), 0.01)
                    if fTitle.AbsoluteSize.X / math.max(pxScale(), 0.01) > room - bw - 6 then
                        fTitle.AutomaticSize = Enum.AutomaticSize.None
                        fTitle.Size = UDim2.new(0, math.max(room - bw - 6, 10), 1, 0)
                    end
                end)
            else
                fitTitle()
            end
        end
        function float:SetAccent(c)
            o.Accent = typeof(c) == "Color3" and c or nil
            if o.Accent then
                pipGrad.Enabled = false
                Tween(pip, { BackgroundColor3 = o.Accent }, 0.25)
            else
                pipGrad.Enabled = true
                pip.BackgroundColor3 = Color3.new(1, 1, 1)
            end
            paint()
        end

        collapse.Activated:Connect(function() setCollapsed(not collapsed) end)
        if lockB then
            lockB.Activated:Connect(function() setLocked(not locked) end)
        end
        -- Double-click / double-tap the panel name to collapse (buttons don't count)
        local lastTap = 0
        fHeader.InputBegan:Connect(function(input)
            if not IsPress(input) then return end
            -- Only a tap on the title area counts (not empty header or buttons)
            local p = input.Position
            local a, sz = textBox.AbsolutePosition, textBox.AbsoluteSize
            if p.X < a.X or p.X > a.X + sz.X or p.Y < a.Y or p.Y > a.Y + sz.Y then return end
            local now = os.clock()
            if now - lastTap < 0.3 then
                setCollapsed(not collapsed)
                lastTap = 0
            else
                lastTap = now
            end
        end)
        -- Pressing anywhere on the panel brings it forward
        frame.InputBegan:Connect(function(input)
            if IsPress(input) then toFront() end
        end)

        if collapsed then setCollapsed(true, true) end
        paint()

        table.insert(self.Floats, float)

        -- Intro: panels that start visible play the same open animation
        if visible then
            task.defer(function()
                visible = false
                frame.Visible = false
                float:SetVisible(true)
            end)
        end
        return float
    end

    -----------------------------------------------------------------
    -- Steal Bar (floating progress bar, based on Serty's, upgraded)
    -----------------------------------------------------------------
    --[[
        local bar = Window:CreateStealBar({ Title = "Steal Nearest", Width = 330 })
        bar:SetVisible(true)
        bar:SetProgress(0.5, 0.65)   -- progress 0..1, optional seconds for the chip
        bar:SetTarget("Name")        -- line under the title
        bar:SetState("idle" | "active" | "done" | "fail")
        bar:Complete()               -- green flash + "STOLEN!" pop
        bar:PlayDemo(1.3)            -- looping fake progress (visual only)
        bar:StopDemo()
    ]]
    function Window:CreateStealBar(o)
        o = o or {}
        local win = self
        local v0 = Viewport()
        local BAR_H = TOUCH and 70 or 66
        local w0 = math.min(o.Width or 330, v0.X - 16)
        do
            local s = self._saved["size/StealBar"]
            if type(s) == "table" and tonumber(s[1]) then
                w0 = math.clamp(s[1], 230, math.max(v0.X - 16, 230))
            end
        end
        local pos0 = UDim2.fromOffset(v0.X * 0.5 - w0 / 2, v0.Y * 0.84 - BAR_H)
        do
            local p = self._saved["pos/StealBar"]
            if type(p) == "table" and tonumber(p[1]) and tonumber(p[2]) then
                pos0 = UDim2.fromOffset(
                    math.clamp(p[1], 0, math.max(v0.X - 40, 0)),
                    math.clamp(p[2], 0, math.max(v0.Y - 20, 0))
                )
            end
        end

        -- Holder: drag target, holds the glow + card
        local holder = Create("Frame", {
            Name = "StealBar",
            Position = pos0,
            Size = UDim2.fromOffset(w0, BAR_H),
            BackgroundTransparency = 1,
            Visible = false,
            Parent = FloatRoot,
        })
        local holderScale = Create("UIScale", { Scale = self:_panelScaleFor("Steal Bar"), Parent = holder })

        -- v3 look: soft shadow under the card, faint accent halo
        local barShadow = MakeShadow(holder, 14)
        barShadow.Size = UDim2.fromScale(1, 1)
        barShadow.ZIndex = 0

        local glow = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, 6, 1, 6),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.93,
            BorderSizePixel = 0,
            Parent = holder,
        })
        Corner(glow, 18)
        self:_bind(glow, "BackgroundColor3", "Accent")

        local card = Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = holder,
        })
        Corner(card, 14)
        -- Same card language as the floating panels: solid dark body with
        -- a faint accent tint at the top, neutral hairline, light top edge
        local bgGrad = Create("UIGradient", { Rotation = 90, Parent = card })
        local function paintBg()
            local base = Theme.BgPanel:Lerp(Theme.Black, 0.3)
            bgGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, base:Lerp(Theme.Accent, 0.07)),
                ColorSequenceKeypoint.new(1, base),
            })
        end
        paintBg()
        table.insert(self._hooks, paintBg)
        local cardStroke = Stroke(card, Theme.Stroke, 1)
        cardStroke.Transparency = 0.15
        self:_bind(cardStroke, "Color", "Stroke")
        Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 1),
            Size = UDim2.new(1, -28, 0, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.9,
            BorderSizePixel = 0,
            Parent = card,
        })

        -- Light sweep across the card (loops while active)
        local sweep = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(-0.3, 0, 0.5, 0),
            Size = UDim2.new(0.18, 0, 2.5, 0),
            Rotation = 20,
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.96,
            BorderSizePixel = 0,
            ZIndex = 1,
            Parent = card,
        })

        -- Target icon: bubble + ring + center dot, with a pulse ring
        local iconHolder = Create("Frame", {
            Position = UDim2.fromOffset(12, 9),
            Size = UDim2.fromOffset(30, 30),
            BackgroundTransparency = 1,
            ZIndex = 2,
            Parent = card,
        })
        local pulse = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(28, 28),
            BackgroundTransparency = 1,
            ZIndex = 2,
            Parent = iconHolder,
        })
        Corner(pulse, UDim.new(1, 0))
        local pulseStroke = Stroke(pulse, Theme.Accent, 1.5)
        pulseStroke.Transparency = 1
        self:_bind(pulseStroke, "Color", "Accent")

        local bubble = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(28, 28),
            BackgroundColor3 = Color3.new(1, 1, 1),
            ZIndex = 3,
            Parent = iconHolder,
        })
        Corner(bubble, UDim.new(1, 0))
        self:_grad(bubble, 90, false)
        local ring = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1,
            ZIndex = 4,
            Parent = bubble,
        })
        Corner(ring, UDim.new(1, 0))
        Stroke(ring, Theme.Black, 2)
        local center = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(5, 5),
            BackgroundColor3 = Theme.Black,
            ZIndex = 4,
            Parent = bubble,
        })
        Corner(center, UDim.new(1, 0))

        -- Title + target line
        local titleLbl = Create("TextLabel", {
            Position = UDim2.fromOffset(50, 8),
            Size = UDim2.new(1, -150, 0, 17),
            BackgroundTransparency = 1,
            Text = o.Title or "Steal Nearest",
            Font = FONT_BOLD,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Color3.new(1, 1, 1),
            ZIndex = 2,
            Parent = card,
        })
        local titleGrad = Create("UIGradient", { Parent = titleLbl })
        local function paintTitle()
            titleGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), Theme.Accent:Lerp(Color3.new(1, 1, 1), 0.4))
        end
        paintTitle()
        table.insert(self._hooks, paintTitle)

        local targetLbl = Create("TextLabel", {
            Position = UDim2.fromOffset(50, 25),
            Size = UDim2.new(1, -150, 0, 14),
            BackgroundTransparency = 1,
            Text = o.Target or "Waiting for target...",
            Font = FONT_REG,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Color3.fromRGB(175, 205, 205),
            ZIndex = 2,
            Parent = card,
        })

        -- Chip: status dot + time + percent
        local chip = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -12, 0, 11),
            Size = UDim2.fromOffset(0, 22),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Black,
            BackgroundTransparency = 0.25,
            ZIndex = 2,
            Parent = card,
        })
        Corner(chip, UDim.new(1, 0))
        local chipStroke = Stroke(chip, Theme.Stroke, 1)
        Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 9), Parent = chip })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = chip,
        })
        local dot = Create("Frame", {
            LayoutOrder = 1,
            Size = UDim2.fromOffset(7, 7),
            BackgroundColor3 = Theme.TextDim,
            ZIndex = 3,
            Parent = chip,
        })
        Corner(dot, UDim.new(1, 0))
        local timeLbl = Create("TextLabel", {
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 22),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Text = "0.0s",
            Font = FONT_BOLD,
            TextSize = 11,
            TextColor3 = Theme.Text,
            ZIndex = 3,
            Parent = chip,
        })
        local pctLbl = Create("TextLabel", {
            LayoutOrder = 3,
            Size = UDim2.fromOffset(0, 22),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Text = "0%",
            Font = FONT_BOLD,
            TextSize = 11,
            ZIndex = 3,
            Parent = chip,
        })
        self:_bind(pctLbl, "TextColor3", "Accent")

        -- Track with ticks, gradient fill, shimmer and glowing head
        local track = Create("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 12, 1, -12),
            Size = UDim2.new(1, -24, 0, 10),
            BackgroundColor3 = Theme.Black,
            BackgroundTransparency = 0.15,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = card,
        })
        Corner(track, UDim.new(1, 0))
        Stroke(track, Theme.Stroke, 1).Transparency = 0.3

        local fill = Create("Frame", {
            Size = UDim2.fromScale(0, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 3,
            Parent = track,
        })
        Corner(fill, UDim.new(1, 0))
        local fillGrad = self:_grad(fill, 0, true)
        table.insert(self._anims, { kind = "slide", g = fillGrad, spd = 2.2 })

        -- Shimmer moving inside the fill
        local shimmer = Create("Frame", {
            Size = UDim2.new(0.35, 0, 1, 0),
            Position = UDim2.new(-0.4, 0, 0, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.55,
            BorderSizePixel = 0,
            ZIndex = 4,
            Parent = fill,
        })
        Create("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.2),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Parent = shimmer,
        })

        -- Quarter ticks
        for _, x in ipairs({ 0.25, 0.5, 0.75 }) do
            Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(x, 0.5),
                Size = UDim2.new(0, 1, 0.5, 0),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = 0.7,
                BorderSizePixel = 0,
                ZIndex = 5,
                Parent = track,
            })
        end

        -- Glowing head that follows the fill (outside the fill so it isn't clipped)
        local headGlow = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.fromOffset(20, 20),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.75,
            ZIndex = 5,
            Parent = track,
        })
        Corner(headGlow, UDim.new(1, 0))
        self:_bind(headGlow, "BackgroundColor3", "Accent")
        local head = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(11, 11),
            BackgroundColor3 = Color3.new(1, 1, 1),
            ZIndex = 6,
            Parent = headGlow,
        })
        Corner(head, UDim.new(1, 0))
        local headStroke = Stroke(head, Theme.Accent, 2)
        self:_bind(headStroke, "Color", "Accent")

        -- "STOLEN!" pop shown on Complete()
        local doneLbl = Create("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.42),
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundTransparency = 1,
            Text = o.DoneText or "STOLEN!",
            Font = FONT_BOLD,
            TextSize = 24,
            TextColor3 = Theme.Green,
            TextStrokeColor3 = Theme.Black,
            TextStrokeTransparency = 0.3,
            TextTransparency = 1,
            ZIndex = 9,
            Parent = card,
        })
        local doneScale = Create("UIScale", { Scale = 0.6, Parent = doneLbl })

        -- Green flash overlay
        local flash = Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Theme.Green,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 8,
            Parent = card,
        })
        Corner(flash, 14)

        -----------------------------------------------------------------
        -- Drag + width resize (saved)
        -----------------------------------------------------------------
        local gripBusy = false
        TrackDrag(holder, function()
            return { x = holder.Position.X.Offset, y = holder.Position.Y.Offset }
        end, function(d, ctx)
            if gripBusy then return end
            local v = Viewport()
            holder.Position = UDim2.fromOffset(
                math.round(math.clamp(ctx.x + d.X, -holder.AbsoluteSize.X + 70, v.X - 70)),
                math.round(math.clamp(ctx.y + d.Y, 0, v.Y - 20))
            )
        end, function()
            if gripBusy then return end
            win:_set("pos/StealBar", { holder.Position.X.Offset, holder.Position.Y.Offset })
        end)

        local grip = MakeGrip(card)
        grip.ZIndex = 10
        TrackDrag(grip, function()
            gripBusy = true
            return { w = holder.Size.X.Offset }
        end, function(d, ctx)
            local v = Viewport()
            local w = math.floor(math.clamp(ctx.w + d.X / math.max(holderScale.Scale, 0.01), 230, math.max(v.X - 16, 230)))
            holder.Size = UDim2.fromOffset(w, BAR_H)
        end, function()
            gripBusy = false
            win:_set("size/StealBar", { holder.Size.X.Offset, BAR_H })
        end)

        -----------------------------------------------------------------
        -- API
        -----------------------------------------------------------------
        local bar = { Frame = holder, UIScale = holderScale, DefaultPos = pos0, Name = "Steal Bar", Scale = holderScale.Scale }
        local visible, state, progress = false, "idle", 0
        local demoToken = 0

        function bar:SetProgress(p, secs)
            progress = math.clamp(p or 0, 0, 1)
            fill.Size = UDim2.fromScale(progress, 1)
            headGlow.Position = UDim2.fromScale(progress, 0.5)
            headGlow.Visible = progress > 0.01
            pctLbl.Text = math.floor(progress * 100 + 0.5) .. "%"
            if secs then timeLbl.Text = string.format("%.1fs", secs) end
        end

        function bar:SetTitle(t) titleLbl.Text = t end
        function bar:SetTarget(t) targetLbl.Text = t or "" end

        -- idle = gray, active = accent (pulsing), done = green, fail = red
        function bar:SetState(s)
            state = s
            local c = (s == "active" and Theme.Accent) or (s == "done" and Theme.Green)
                or (s == "fail" and Theme.Red) or Theme.TextDim
            Tween(dot, { BackgroundColor3 = c }, 0.2)
            Tween(chipStroke, { Color = s == "idle" and Theme.Stroke or c }, 0.2)
        end

        function bar:Complete(text)
            if text then doneLbl.Text = text end
            self:SetState("done")
            self:SetProgress(1)
            flash.BackgroundTransparency = 0.6
            Tween(flash, { BackgroundTransparency = 1 }, 0.6)
            doneScale.Scale = 0.6
            doneLbl.TextTransparency = 0
            Tween(doneScale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
            task.delay(0.7, function()
                Tween(doneLbl, { TextTransparency = 1 }, 0.3)
            end)
            glow.BackgroundColor3 = Theme.Green
            glow.BackgroundTransparency = 0.6
            Tween(glow, { BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.93 }, 0.8)
        end

        function bar:SetVisible(v)
            visible = v
            if v then
                holder.Visible = true
                holderScale.Scale = bar.Scale * 0.9
                Tween(holderScale, { Scale = bar.Scale }, 0.3, Enum.EasingStyle.Back)
            else
                Tween(holderScale, { Scale = bar.Scale * 0.9 }, 0.12)
                task.delay(0.13, function()
                    if not visible then holder.Visible = false end
                end)
            end
        end
        function bar:GetVisible() return visible end

        -- Fake looping progress so the bar can be previewed (visual only)
        function bar:PlayDemo(len)
            len = len or 1.3
            demoToken += 1
            local my = demoToken
            task.spawn(function()
                local names = { "Target 1", "Target 2", "Target 3" }
                local n = 0
                while demoToken == my and holder.Parent do
                    n += 1
                    self:SetTarget("Target: " .. names[(n - 1) % #names + 1])
                    self:SetState("active")
                    local t = 0
                    while t < len and demoToken == my do
                        t += RunService.RenderStepped:Wait()
                        self:SetProgress(t / len, math.min(t, len))
                    end
                    if demoToken ~= my then break end
                    self:Complete()
                    task.wait(1.1)
                    self:SetState("idle")
                    self:SetProgress(0, 0)
                    task.wait(0.3)
                end
            end)
        end
        function bar:StopDemo()
            demoToken += 1
            self:SetState("idle")
            self:SetProgress(0, 0)
            self:SetTarget("Waiting for target...")
        end

        -- Loop: icon pulse + shimmer + card sweep while active
        local acc = 0
        self:_connect(RunService.RenderStepped, function(dt)
            if not holder.Visible then return end
            acc += dt
            if state == "active" then
                -- shimmer runs through the fill
                local x = ((acc * 0.9) % 1.6) - 0.4
                shimmer.Position = UDim2.new(x, 0, 0, 0)
                -- slow sweep over the card
                sweep.Position = UDim2.new(((acc * 0.35) % 1.6) - 0.3, 0, 0.5, 0)
                -- pulse ring + dot blink
                local k = (acc * 1.2) % 1
                pulse.Size = UDim2.fromOffset(28 + k * 16, 28 + k * 16)
                pulseStroke.Transparency = 0.2 + k * 0.8
                dot.BackgroundTransparency = 0.5 - 0.5 * math.cos(acc * 8)
            else
                pulseStroke.Transparency = 1
                dot.BackgroundTransparency = 0
            end
        end)

        bar:SetProgress(0, 0)
        bar:SetState("idle")
        if o.Visible then bar:SetVisible(true) end
        table.insert(self.Floats, bar)
        return bar
    end

    -- Toggle in the menu that shows / hides a float
    function Container:CreatePanelToggle(o)
        local panel = o.Panel
        local t = self:CreateToggle({
            Name = o.Name,
            Default = o.Default,
            Flag = o.Flag,
            Callback = function(v)
                if panel and v ~= panel:GetVisible() then panel:SetVisible(v) end
                if o.Callback then SafeCall(o.Callback, v) end
            end,
        })
        if panel then
            panel.OnClose = function() t:Set(false, true) end
        end
        return t
    end

    -----------------------------------------------------------------
    -- Settings tab
    -----------------------------------------------------------------
    function Window:BuildSettings()
        local tab = self:CreateTab("Settings", "settings")
        local g = tab:CreateGroup("Interface")

        self._scaleSlider = g:CreateSlider({
            Name = "Window Scale",
            Min = MIN_SCALE, Max = MAX_SCALE, Increment = 0.05,
            Default = self._scale,
            Flag = "ui/scale",
            Callback = function(v) self:SetScale(v, true) end,
        })

        -- Panels Scale: pick "All" or one panel, then move the slider.
        -- Each panel keeps its own saved size.
        local panelNames = { "All" }
        for _, f in ipairs(self.Floats) do
            if f.Name then table.insert(panelNames, f.Name) end
        end
        self._panelTarget = "All"
        local panelSel = g:CreateSelector({
            Name = "Panel",
            Options = panelNames,
            Default = "All",
            Flag = "ui/paneltarget",
            Callback = function(name)
                self._panelTarget = name
                if self._panelScaleSlider then
                    local v = name == "All" and self._panelScale or self:_panelScaleFor(name)
                    self._panelScaleSlider:Set(v, true)
                end
            end,
        })
        self._panelScaleSlider = g:CreateSlider({
            Name = "Panels Scale",
            Min = MIN_SCALE, Max = MAX_SCALE, Increment = 0.05,
            Default = self._panelScale,
            Flag = "ui/panelscale/_slider",
            Callback = function(v) self:SetPanelScale(v, true, self._panelTarget) end,
        })
        -- Always start on "All"
        panelSel:Set("All", true)
        self._panelScaleSlider:Set(self._panelScale, true)

        self._transpSlider = g:CreateSlider({
            Name = "Transparency",
            Min = 0, Max = 100, Increment = 5,
            Default = self._alpha * 100,
            Flag = "ui/alpha",
            Callback = function(v) self:SetTransparency(v, true) end,
        })

        local picker1, picker2, themeSel
        local ready = false
        local themeNames = table.clone(PRESET_ORDER)
        table.insert(themeNames, "Custom")
        themeSel = g:CreateSelector({
            Name = "Theme",
            Options = themeNames,
            Default = self._accentName,
            Flag = "ui/themeSel",
            Callback = function(name)
                -- Ignore the first call made while the selector is being built
                if not ready then return end
                if name == "Custom" then
                    -- Keep the colors on screen and mark them as the custom theme
                    self:_applyTheme("Custom", Theme.Accent, Theme.Accent2, true)
                else
                    -- Every pick applies live and overwrites the saved theme
                    self:_applyTheme(name, nil, nil, false)
                end
            end,
        })

        local sw1, sw2 = {}, {}
        for _, n in ipairs(PRESET_ORDER) do
            sw1[#sw1 + 1] = { PRESETS[n][1] }
            sw2[#sw2 + 1] = { PRESETS[n][2] }
        end
        sw1[#sw1 + 1] = { Color3.new(1, 1, 1) }
        sw2[#sw2 + 1] = { Color3.new(1, 1, 1) }

        picker1 = g:CreateColorPicker({
            Name = "Color 1", Default = Theme.Accent, Swatches = sw1, Flag = "ui/pick1",
            Callback = function(c)
                self:_applyTheme("Custom", c, nil, true)
                if themeSel then themeSel:Set("Custom", true) end
            end,
        })
        picker2 = g:CreateColorPicker({
            Name = "Color 2", Default = Theme.Accent2, Swatches = sw2, Flag = "ui/pick2",
            Callback = function(c)
                self:_applyTheme("Custom", nil, c, true)
                if themeSel then themeSel:Set("Custom", true) end
            end,
        })
        -- Pickers always start on the current theme colors
        picker1:SetColor(Theme.Accent, true)
        picker2:SetColor(Theme.Accent2, true)
        themeSel:Set(self._accentName, true)
        ready = true
        self._syncThemeUI = function()
            themeSel:Set(self._accentName, true)
            picker1:SetColor(Theme.Accent, true)
            picker2:SetColor(Theme.Accent2, true)
        end

        -- Open key: press the button, then press a key (Esc = reset)
        local win = self
        local hint, openBtn
        local openEntry = {}
        local function renderOpen()
            if openBtn then
                local shown = win._listening == openEntry and "..." or KeyShort(win.ToggleKey)
                openBtn:SetText("Open Key  [" .. shown .. "]")
            end
            if hint then
                hint:Set("Right click a toggle or button to bind a key. Drag the corner to resize.")
            end
        end
        openEntry.Render = renderOpen
        function openEntry:Set(k)
            k = k or Enum.KeyCode.RightControl
            win.ToggleKey = k
            win:_set("ui/togglekey", k.Name)
            win:_flush()
            renderOpen()
        end
        openBtn = g:CreateButton({
            Name = "Open Key",
            NoKeybind = true,
            Callback = function()
                local prev = win._listening
                win._listening = openEntry
                if prev and prev ~= openEntry and prev.Render then pcall(prev.Render) end
                renderOpen()
            end,
        })
        hint = g:CreateLabel("")
        renderOpen()

        local l = tab:CreateGroup("Layout")
        l:CreateButton({ Name = "Reset Layout", Icon = "rotate-ccw", NoKeybind = true, Callback = function() self:ResetLayout() end })
        l:CreateButton({ Name = "Save Config", Icon = "save", NoKeybind = true, Callback = function()
            self:_flush()
            self:Notify({ Title = "Config", Content = "Saved to " .. self.ConfigFile, Type = "success", Duration = 3 })
        end })
        l:CreateButton({ Name = "Destroy UI", Icon = "trash-2", NoKeybind = true, Callback = function() self:Destroy() end })
        return tab
    end

    Window:SetVisible(true)

    -- Let other scripts reach the open window (e.g. run after the hub):
    --   local Window = getgenv().StuxWindow   (also Library.Window / getgenv().Window)
    Library.Window = Window
    env.StuxWindow = Window
    env.Window = Window
    return Window
end

-- Shortcuts that use the open window, so a script run after the hub can call
-- Library:CreateFloat(...) / Library:CreateTab(...) directly
function Library:CreateFloat(...)
    local w = self.Window or ((getgenv and getgenv()) or _G).StuxWindow
    assert(w, "StuxLib: create a window first (Library:CreateWindow)")
    return w:CreateFloat(...)
end

function Library:CreateTab(...)
    local w = self.Window or ((getgenv and getgenv()) or _G).StuxWindow
    assert(w, "StuxLib: create a window first (Library:CreateWindow)")
    return w:CreateTab(...)
end

return Library
