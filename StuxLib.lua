--[[
    Stux Hub - UI Library v3 (full rework)

    Compact, phone-first layout:
      * The whole UI lives in one scaled "stage": UIScale = auto (viewport) x "GUI Size" slider (60% - 120%)
      * Window never passes ~60% width / 65% height at GUI Size 100%, recalculated on rotation
      * Sidebar with planet logo, icon tabs, Discord button and avatar
      * Top bar with tab title, search, minimize (small draggable logo button) and close
      * Home tab (welcome, game info, FPS meter, Discord card, "Active now" chips)
      * Floating panels, Steal Bar pill and Rank List (priority) share one design

    Public API (unchanged):
      Library:CreateWindow(opts) -> Window
      Window:CreateTab(name, icon) / :CreateFloat(title, o) / :CreateStealBar(o) / :BuildSettings()
      Window:Notify{...} / :SetVisible / :Toggle / :Destroy / :SetTheme / :SetAccentColors ...
      Container:CreateGroup / CreateToggle / CreateChips / CreateExpand / CreateToggleExpand / CreateButton
                CreateStepper / CreateSlider / CreateSelector / CreateTextbox / CreateColorPicker
                CreateLabel / CreateSection / CreatePlayerList / CreatePanelToggle / CreateRankList (new)

    CreateWindow options: Title, Version, Subtitle, ToggleKey, ConfigFile, ShowButton, NotifyPosition,
                          Transparency (0-100), Home (false to skip), Discord, Logo (function(parent))
    Show / hide the window: RightControl (changeable in Settings)
]]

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
-- Palette (dark, slightly blue, accent gradient on top)
---------------------------------------------------------------------
local Theme = {
    Black    = Color3.fromRGB(8, 10, 15),
    BgPanel  = Color3.fromRGB(15, 18, 26),
    Stroke   = Color3.fromRGB(42, 48, 66),
    DarkTeal = Color3.fromRGB(20, 40, 56),
    Cyan     = Color3.fromRGB(88, 200, 255),
    Teal     = Color3.fromRGB(40, 150, 170),
    Soul     = Color3.fromRGB(150, 110, 255),
    Text     = Color3.fromRGB(234, 238, 248),
    TextDim  = Color3.fromRGB(138, 147, 168),
    Green    = Color3.fromRGB(70, 222, 130),
    Red      = Color3.fromRGB(240, 90, 100),

    -- Extra shades used by rows and controls
    Inset    = Color3.fromRGB(22, 26, 37),
    Hover    = Color3.fromRGB(33, 39, 54),
    Off      = Color3.fromRGB(46, 52, 70),

    RowH     = TOUCH and 30 or 28,
    TextSize = 12,
}

-- Theme presets: { Accent, Accent2 }
local PRESETS = {
    Stux    = { Color3.fromRGB(88, 200, 255), Color3.fromRGB(150, 110, 255) },
    Zelqyn  = { Color3.fromRGB(56, 196, 255), Color3.fromRGB(226, 64, 230) },
    Soul    = { Color3.fromRGB(150, 110, 255), Color3.fromRGB(255, 112, 200) },
    Jupiter = { Color3.fromRGB(226, 170, 104), Color3.fromRGB(176, 104, 60) },
    Serty   = { Color3.fromRGB(52, 232, 128), Color3.fromRGB(40, 200, 255) },
}
local PRESET_ORDER = { "Stux", "Zelqyn", "Soul", "Jupiter", "Serty" }
Theme.Accent, Theme.Accent2 = PRESETS.Stux[1], PRESETS.Stux[2]

local FONT_BOLD = Enum.Font.GothamBold
local FONT_REG  = Enum.Font.GothamMedium
local FONT_SEMI = Enum.Font.GothamBold

-- Logical window size (the stage UIScale fits it to the screen)
local BASE_W, BASE_H = 470, 286
local MIN_GUI, MAX_GUI = 0.6, 1.2
local DEFAULT_INVITE = "discord.gg/stuxhub"

---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------

-- Play a tween and return it
local function Tween(obj, props, time, style, dir)
    local info = TweenInfo.new(time or 0.18, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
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
local function Stroke(parent, color, thickness, transparency)
    return Create("UIStroke", {
        Color = color or Theme.Stroke,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function Pad(parent, t, r, b, l)
    return Create("UIPadding", {
        PaddingTop = UDim.new(0, t or 0), PaddingRight = UDim.new(0, r or t or 0),
        PaddingBottom = UDim.new(0, b or t or 0), PaddingLeft = UDim.new(0, l or r or t or 0),
        Parent = parent,
    })
end

local function ListLayout(parent, padding, dir)
    return Create("UIListLayout", {
        Padding = UDim.new(0, padding or 0),
        FillDirection = dir or Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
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

-- Copy text (executor function, wrapped in pcall)
local function CopyText(text)
    local fn = setclipboard or toclipboard
    if not fn then return false end
    return (pcall(fn, tostring(text)))
end

-- Accent gradient (shimmer = 3 stops with a bright middle)
local function AccentSeq(shimmer)
    if shimmer then
        local mid = Theme.Accent:Lerp(Theme.Accent2, 0.5):Lerp(Color3.new(1, 1, 1), 0.18)
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Accent),
            ColorSequenceKeypoint.new(0.5, mid),
            ColorSequenceKeypoint.new(1, Theme.Accent2),
        })
    end
    return ColorSequence.new(Theme.Accent, Theme.Accent2)
end

-- Parent the GUI to the safest place available
local function GuiRoots()
    local roots = {}
    local function add(get)
        local ok, r = pcall(get)
        if ok and r then table.insert(roots, r) end
    end
    add(function() return gethui and gethui() end)
    add(function() return cloneref(game:GetService("CoreGui")) end)
    add(function() return LocalPlayer:FindFirstChildOfClass("PlayerGui") end)
    return roots
end

local function Mount(gui)
    for _, parent in ipairs(GuiRoots()) do
        local ok = pcall(function() gui.Parent = parent end)
        if ok and gui.Parent then return end
    end
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Remove copies left behind by an older run (no duplicate GUIs)
local function RemoveOldGuis()
    for _, root in ipairs(GuiRoots()) do
        pcall(function()
            for _, g in ipairs(root:GetChildren()) do
                if g:GetAttribute("StuxHubGui") then g:Destroy() end
            end
        end)
    end
end

-- Smooth drag helper (mouse + touch), applies movement once per frame.
-- onMove receives the pixel delta since the press.
local function TrackDrag(handle, onBegin, onMove, onEnd)
    local conn = handle.InputBegan:Connect(function(input)
        if not IsPress(input) then return end
        local start = input.Position
        local ctx = onBegin and onBegin(input) or {}
        if ctx == false then return end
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
    return conn
end

-- Short key names for keybind tags ("LeftControl" -> "LCtrl")
local function KeyShort(k)
    local n = (k and k.Name) or ""
    n = n:gsub("^Left", "L"):gsub("^Right", "R"):gsub("Control", "Ctrl")
    return n
end

-- Format seconds as 12m / 1h 05m
local function FmtTime(sec)
    sec = math.max(0, math.floor(sec))
    if sec < 60 then return sec .. "s" end
    if sec < 3600 then return math.floor(sec / 60) .. "m" end
    return math.floor(sec / 3600) .. "h " .. string.format("%02d", math.floor(sec % 3600 / 60)) .. "m"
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

-- Planet logo: a sphere + ring + small moon inside a ViewportFrame.
-- Falls back to a gradient dot when ViewportFrame parts are not available.
local function MakePlanet(parent, size)
    local holder = Create("Frame", {
        Name = "Planet",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(size, size),
        Parent = parent,
    })
    local api = { Holder = holder }
    local ok = pcall(function()
        local vp = Create("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Ambient = Color3.fromRGB(130, 130, 150),
            LightColor = Color3.new(1, 1, 1),
            LightDirection = Vector3.new(-1, -0.7, -0.9),
            Parent = holder,
        })
        local cam = Create("Camera", { FieldOfView = 38, Parent = vp })
        cam.CFrame = CFrame.lookAt(Vector3.new(0, 1.3, 5.6), Vector3.new(0, 0, 0))
        vp.CurrentCamera = cam
        local planet = Create("Part", {
            Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), Anchored = true,
            Material = Enum.Material.SmoothPlastic, CanCollide = false, Parent = vp,
        })
        local ring = Create("Part", {
            Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.05, 3.6, 3.6), Anchored = true,
            Material = Enum.Material.SmoothPlastic, Transparency = 0.12, CanCollide = false, Parent = vp,
        })
        local moon = Create("Part", {
            Shape = Enum.PartType.Ball, Size = Vector3.new(0.4, 0.4, 0.4), Anchored = true,
            Material = Enum.Material.SmoothPlastic, CanCollide = false, Parent = vp,
        })
        local t = 0
        function api.Recolor()
            planet.Color = Theme.Accent:Lerp(Theme.Accent2, 0.3)
            ring.Color = Theme.Accent2:Lerp(Color3.new(1, 1, 1), 0.3)
            moon.Color = Color3.new(1, 1, 1):Lerp(Theme.Accent, 0.25)
        end
        function api.Step(dt)
            t += dt
            ring.CFrame = CFrame.Angles(0, 0, math.rad(-16 + math.sin(t * 0.8) * 4))
                * CFrame.Angles(math.rad(28), 0, 0) * CFrame.Angles(0, 0, math.rad(90))
            moon.Position = Vector3.new(math.cos(t * 1.3) * 2.15, math.sin(t * 1.3) * 0.5, math.sin(t * 1.3) * 2.15)
            planet.CFrame = CFrame.Angles(0, t * 0.4, 0)
        end
        api.Recolor()
        api.Step(0)
    end)
    if not ok then
        holder:ClearAllChildren()
        local dot = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(0.7, 0.7), BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0, Parent = holder,
        })
        Corner(dot, UDim.new(1, 0))
        api.Gradient = Create("UIGradient", { Color = AccentSeq(false), Rotation = 45, Parent = dot })
        function api.Recolor() api.Gradient.Color = AccentSeq(false) end
        function api.Step() end
    end
    return api
end

---------------------------------------------------------------------
-- Window
---------------------------------------------------------------------
function Library:CreateWindow(opts)
    opts = opts or {}

    -- Close an older copy of the hub (no duplicate GUIs)
    local env = (getgenv and getgenv()) or _G
    if env.__StuxHub and env.__StuxHub.Destroy then
        pcall(function() env.__StuxHub:Destroy() end)
    end
    RemoveOldGuis()

    local Window = {
        Name        = opts.Title or "Stux Hub",
        Version     = opts.Version or "v1.0",
        Subtitle    = opts.Subtitle or "",
        ToggleKey   = opts.ToggleKey or Enum.KeyCode.RightControl,
        ConfigFile  = opts.ConfigFile or "StuxHub_Config.json",
        Discord     = opts.Discord or DEFAULT_INVITE,
        Flags       = {},
        Connections = {},
        Tabs        = {},
        Floats      = {},
        Toggles     = {},
        Minimized   = false,
        _saved      = {},
        _hooks      = {},   -- re-run when the theme color changes
        _anims      = {},   -- animated gradients
        _keybinds   = {},
        _kbIds      = {},
        _destroyHooks = {},
        _onResize   = {},
        _visible    = false,
        _alpha      = 0,
        _guiSize    = 1,
        _panelScale = 1,
        _panelTarget = "All",
        _accentName = "Stux",
        _compact    = false,
        _startTime  = os.clock(),
    }
    env.__StuxHub = Window

    -----------------------------------------------------------------
    -- Config (readfile / writefile, all wrapped in pcall)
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

    local function jsonSafe(v)
        local t = type(v)
        if t == "boolean" or t == "number" or t == "string" then return true end
        if t == "table" then
            for k, x in pairs(v) do
                if type(k) ~= "number" and type(k) ~= "string" then return false end
                if not jsonSafe(x) then return false end
            end
            return true
        end
        return false
    end

    function Window:_flush()
        if not writefile then return end
        local out = {}
        for k, v in pairs(self._saved) do out[k] = v end
        for k, v in pairs(self.Flags) do out[k] = v end
        for k, v in pairs(out) do
            if not jsonSafe(v) then out[k] = nil end
        end
        pcall(function() writefile(self.ConfigFile, HttpService:JSONEncode(out)) end)
    end

    function Window:_get(id, default)
        local v = self.Flags[id]
        if v == nil then v = self._saved[id] end
        if v == nil then return default end
        return v
    end

    local flushQueued = false
    function Window:_set(id, value)
        self.Flags[id] = value
        if not flushQueued then
            flushQueued = true
            task.delay(1.5, function()
                flushQueued = false
                if not self._destroyed then self:_flush() end
            end)
        end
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

    -- Accent gradient that follows the theme; strokes also rotate slowly.
    -- Gradients of destroyed instances are dropped from the list automatically.
    Window._grads = {}
    function Window:_grad(inst, rot, shimmer)
        local useShimmer = shimmer ~= false
        local g = Create("UIGradient", {
            Color = AccentSeq(useShimmer),
            Rotation = rot or 0,
            Parent = inst,
        })
        local rec = { g = g, shimmer = useShimmer }
        if inst:IsA("UIStroke") then
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.5, 0.5),
                NumberSequenceKeypoint.new(1, 0),
            })
            rec.spin, rec.r0, rec.spd = true, math.random(0, 359), 40 + math.random() * 30
        end
        table.insert(self._grads, rec)
        return g
    end

    local function RunHooks()
        for _, fn in ipairs(Window._hooks) do pcall(fn) end
        for i = #Window._grads, 1, -1 do
            local r = Window._grads[i]
            if r.g.Parent then
                r.g.Color = AccentSeq(r.shimmer)
            else
                table.remove(Window._grads, i)
            end
        end
    end

    Window:_load()

    -- Saved theme
    do
        local name = Window:_get("ui/accent", "Stux")
        if PRESETS[name] then
            Theme.Accent, Theme.Accent2 = PRESETS[name][1], PRESETS[name][2]
            Window._accentName = name
        end
        local c1, c2 = Window:_get("ui/accentRGB", false), Window:_get("ui/accent2RGB", false)
        if type(c1) == "table" and #c1 == 3 then Theme.Accent = Color3.fromRGB(c1[1], c1[2], c1[3]) Window._accentName = "Custom" end
        if type(c2) == "table" and #c2 == 3 then Theme.Accent2 = Color3.fromRGB(c2[1], c2[2], c2[3]) Window._accentName = "Custom" end
        local k = Window:_get("ui/togglekey", false)
        if type(k) == "string" and Enum.KeyCode[k] then Window.ToggleKey = Enum.KeyCode[k] end
        local a = Window:_get("ui/alpha", nil)
        if type(a) ~= "number" then a = tonumber(opts.Transparency) or 0 end
        Window._alpha = math.clamp(a / 100, 0, 0.9)
        local gs = Window:_get("ui/guisize", 1)
        Window._guiSize = math.clamp(tonumber(gs) or 1, MIN_GUI, MAX_GUI)
        local ps = Window:_get("ui/panelscale", 1)
        Window._panelScale = math.clamp(tonumber(ps) or 1, 0.5, 1.5)
    end

    -----------------------------------------------------------------
    -- Screen gui + scaled stage (everything below uses logical pixels)
    -----------------------------------------------------------------
    local Gui = Create("ScreenGui", {
        Name = HttpService:GenerateGUID(false):gsub("%-", ""):sub(1, 12),
        ResetOnSpawn = false,
        IgnoreGuiInset = false,
        DisplayOrder = 2000000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    Gui:SetAttribute("StuxHubGui", true)
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(Gui) end end)
    Mount(Gui)
    Window.Gui = Gui

    local Stage = Create("Frame", {
        Name = "Stage",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = Gui,
    })
    local StageScale = Create("UIScale", { Parent = Stage })
    Window.Stage = Stage

    -- Logical viewport (stage size in logical pixels)
    local function RealViewport()
        local v = Gui.AbsoluteSize
        if v.X < 60 or v.Y < 60 then
            local cam = Workspace.CurrentCamera
            v = cam and cam.ViewportSize or Vector2.new(1280, 720)
        end
        return v
    end
    local function LV()
        local v = RealViewport()
        local s = math.max(StageScale.Scale, 0.01)
        return Vector2.new(v.X / s, v.Y / s)
    end
    local function EffScale() return math.max(StageScale.Scale, 0.01) end
    Window.LogicalViewport = LV

    function Window:_calcScale()
        local vp = RealViewport()
        local fit = math.clamp(math.min(vp.X * 0.6 / BASE_W, vp.Y * 0.65 / BASE_H), 0.5, 1.5)
        local s = fit * self._guiSize
        s = math.min(s, vp.X * 0.94 / BASE_W, vp.Y * 0.94 / BASE_H)
        return math.max(s, 0.35)
    end

    function Window:_applyScale()
        local s = self:_calcScale()
        StageScale.Scale = s
        Stage.Size = UDim2.fromScale(1 / s, 1 / s)
        self._scale = s
        self:_setCompact(TOUCH or RealViewport().X < 800)
        for _, fn in ipairs(self._onResize) do pcall(fn) end
    end

    -- GUI size 60% - 120% (saved)
    function Window:SetScale(v, silent)
        v = math.clamp(tonumber(v) or 1, MIN_GUI, MAX_GUI)
        self._guiSize = v
        self:_set("ui/guisize", v)
        self:_applyScale()
    end
    function Window:GetScale() return self._guiSize end

    -----------------------------------------------------------------
    -- Main window
    -----------------------------------------------------------------
    local SIDE_PAD = 6
    local Main = Create("Frame", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(BASE_W, BASE_H),
        BackgroundColor3 = Theme.BgPanel,
        BackgroundTransparency = 0.06 + Window._alpha * 0.7,
        BorderSizePixel = 0,
        Visible = false,
        Parent = Stage,
    })
    Corner(Main, 14)
    local OpenScale = Create("UIScale", { Scale = 0.94, Parent = Main })
    local mainStroke = Stroke(Main, Color3.new(1, 1, 1), 1.2)
    Window:_grad(mainStroke, 45)
    local mainGrad = Create("UIGradient", {
        Color = ColorSequence.new(Theme.BgPanel:Lerp(Theme.Accent, 0.07), Theme.BgPanel),
        Rotation = 70,
        Parent = Main,
    })
    table.insert(Window._hooks, function()
        mainGrad.Color = ColorSequence.new(Theme.BgPanel:Lerp(Theme.Accent, 0.07), Theme.BgPanel)
    end)
    Window.Main = Main

    -- Saved position (offset from the screen center, in logical pixels)
    local function clampMain()
        local lv = LV()
        local p = Main.Position
        local cx = math.clamp(lv.X / 2 + p.X.Offset, 70, math.max(lv.X - 70, 70))
        local cy = math.clamp(lv.Y / 2 + p.Y.Offset, 40, math.max(lv.Y - 40, 40))
        Main.Position = UDim2.new(0.5, cx - lv.X / 2, 0.5, cy - lv.Y / 2)
    end
    do
        local sp = Window._saved["pos/main"]
        if type(sp) == "table" and tonumber(sp[1]) and tonumber(sp[2]) then
            Main.Position = UDim2.new(0.5, sp[1], 0.5, sp[2])
        end
    end

    -- Sidebar --------------------------------------------------------
    local SIDE_W_COMPACT, SIDE_W_FULL = 44, 128
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(SIDE_PAD, SIDE_PAD),
        Size = UDim2.new(0, SIDE_W_COMPACT, 1, -SIDE_PAD * 2),
        BackgroundColor3 = Theme.Black,
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        Parent = Main,
    })
    Corner(Sidebar, 10)
    Stroke(Sidebar, Theme.Stroke, 1, 0.55)

    local SideTop = Create("Frame", {
        Name = "SideTop",
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundTransparency = 1,
        Parent = Sidebar,
    })
    local planet
    local logoHolder = Create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0.5, -15, 0.5, 0),
        Size = UDim2.fromOffset(30, 30),
        BackgroundTransparency = 1,
        Parent = SideTop,
    })
    if typeof(opts.Logo) == "function" then
        local okLogo = pcall(opts.Logo, logoHolder)
        if not okLogo then planet = MakePlanet(logoHolder, 30) end
    else
        planet = MakePlanet(logoHolder, 30)
    end
    if planet then
        table.insert(Window._hooks, planet.Recolor)
    end
    local brandName = Create("TextLabel", {
        Position = UDim2.fromOffset(42, 5),
        Size = UDim2.new(1, -46, 0, 16),
        BackgroundTransparency = 1,
        Text = Window.Name,
        TextColor3 = Theme.Text,
        Font = FONT_BOLD,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Visible = false,
        Parent = SideTop,
    })
    local brandVer = Create("TextLabel", {
        Position = UDim2.fromOffset(42, 21),
        Size = UDim2.new(1, -46, 0, 12),
        BackgroundTransparency = 1,
        Text = Window.Version,
        TextColor3 = Theme.TextDim,
        Font = FONT_REG,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        Visible = false,
        Parent = SideTop,
    })

    local SideBottom = Create("Frame", {
        Name = "SideBottom",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 74),
        BackgroundTransparency = 1,
        Parent = Sidebar,
    })

    local TabList = Create("ScrollingFrame", {
        Name = "Tabs",
        Position = UDim2.fromOffset(0, 44),
        Size = UDim2.new(1, 0, 1, -44 - 76),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ElasticBehavior = Enum.ElasticBehavior.Never,
        Parent = Sidebar,
    })
    ListLayout(TabList, 3)
    Pad(TabList, 2, 5, 2, 5)

    -- Discord button + avatar (bottom of the sidebar)
    local discordBtn = Create("TextButton", {
        Name = "Discord",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 2),
        Size = UDim2.new(1, -10, 0, 30),
        BackgroundColor3 = Color3.fromRGB(88, 101, 242),
        BackgroundTransparency = 0.25,
        Text = "",
        AutoButtonColor = false,
        Parent = SideBottom,
    })
    Corner(discordBtn, 9)
    Stroke(discordBtn, Color3.fromRGB(120, 132, 255), 1, 0.4)
    local discordIcon = Create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(16, 16),
        BackgroundTransparency = 1,
        Image = GetIcon("message-circle") or "",
        ImageColor3 = Color3.new(1, 1, 1),
        Parent = discordBtn,
    })
    local discordLbl = Create("TextLabel", {
        Position = UDim2.fromOffset(32, 0),
        Size = UDim2.new(1, -36, 1, 0),
        BackgroundTransparency = 1,
        Text = "Discord",
        TextColor3 = Color3.new(1, 1, 1),
        Font = FONT_BOLD,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Visible = false,
        Parent = discordBtn,
    })
    discordBtn.MouseEnter:Connect(function() Tween(discordBtn, { BackgroundTransparency = 0.05 }, 0.12) end)
    discordBtn.MouseLeave:Connect(function() Tween(discordBtn, { BackgroundTransparency = 0.25 }, 0.12) end)

    local userRow = Create("Frame", {
        Name = "User",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 36),
        Size = UDim2.new(1, -10, 0, 34),
        BackgroundColor3 = Theme.Inset,
        BackgroundTransparency = 0.5,
        Parent = SideBottom,
    })
    Corner(userRow, 9)
    local avatar = Create("ImageLabel", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0.5, -12, 0.5, 0),
        Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = Theme.Black,
        BorderSizePixel = 0,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150",
        ScaleType = Enum.ScaleType.Crop,
        Parent = userRow,
    })
    Corner(avatar, UDim.new(1, 0))
    Window:_grad(Stroke(avatar, Color3.new(1, 1, 1), 1.2), 45)
    local onlineDot = Create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 1, 1, 1),
        Size = UDim2.fromOffset(8, 8),
        BackgroundColor3 = Theme.Green,
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = avatar,
    })
    Corner(onlineDot, UDim.new(1, 0))
    Stroke(onlineDot, Theme.BgPanel, 1.5)
    local userName = Create("TextLabel", {
        Position = UDim2.fromOffset(34, 3),
        Size = UDim2.new(1, -38, 0, 15),
        BackgroundTransparency = 1,
        Text = LocalPlayer.DisplayName,
        TextColor3 = Theme.Text,
        Font = FONT_BOLD,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Visible = false,
        Parent = userRow,
    })
    local userSub = Create("TextLabel", {
        Position = UDim2.fromOffset(34, 17),
        Size = UDim2.new(1, -38, 0, 12),
        BackgroundTransparency = 1,
        Text = "@" .. LocalPlayer.Name,
        TextColor3 = Theme.TextDim,
        Font = FONT_REG,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Visible = false,
        Parent = userRow,
    })

    -- Right side: top bar + pages ---------------------------------------
    local TopBar = Create("Frame", {
        Name = "TopBar",
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
        Parent = Main,
    })
    local TitleLbl = Create("TextLabel", {
        Position = UDim2.fromOffset(0, 1),
        Size = UDim2.new(0, 120, 0, 18),
        BackgroundTransparency = 1,
        Text = "Home",
        TextColor3 = Theme.Text,
        Font = FONT_BOLD,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = TopBar,
    })
    local SubLbl = Create("TextLabel", {
        Position = UDim2.fromOffset(0, 18),
        Size = UDim2.new(0, 120, 0, 12),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = Theme.TextDim,
        Font = FONT_REG,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = TopBar,
    })

    local function HeaderBtn(text, iconName, xOff)
        local b = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, xOff, 0.5, 0),
            Size = UDim2.fromOffset(24, 24),
            BackgroundColor3 = Theme.Inset,
            BackgroundTransparency = 0.45,
            Text = iconName and "" or text,
            TextColor3 = Theme.TextDim,
            Font = FONT_BOLD,
            TextSize = 13,
            AutoButtonColor = false,
            Parent = TopBar,
        })
        Corner(b, 8)
        local img
        if iconName and GetIcon(iconName) then
            img = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(13, 13),
                BackgroundTransparency = 1,
                Image = GetIcon(iconName),
                ImageColor3 = Theme.TextDim,
                Parent = b,
            })
        elseif iconName then
            b.Text = text
        end
        b.MouseEnter:Connect(function()
            Tween(b, { BackgroundTransparency = 0.1 }, 0.1)
            if img then Tween(img, { ImageColor3 = Theme.Text }, 0.1) else Tween(b, { TextColor3 = Theme.Text }, 0.1) end
        end)
        b.MouseLeave:Connect(function()
            Tween(b, { BackgroundTransparency = 0.45 }, 0.1)
            if img then Tween(img, { ImageColor3 = Theme.TextDim }, 0.1) else Tween(b, { TextColor3 = Theme.TextDim }, 0.1) end
        end)
        return b, img
    end
    local CloseBtn, CloseImg = HeaderBtn("x", "x", -2)
    local MinBtn = HeaderBtn("-", "minus", -30)

    local SearchBox = Create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -60, 0.5, 0),
        Size = UDim2.fromOffset(120, 24),
        BackgroundColor3 = Theme.Inset,
        BackgroundTransparency = 0.35,
        Parent = TopBar,
    })
    Corner(SearchBox, 8)
    local searchStroke = Stroke(SearchBox, Theme.Stroke, 1, 0.3)
    Create("ImageLabel", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 7, 0.5, 0),
        Size = UDim2.fromOffset(12, 12),
        BackgroundTransparency = 1,
        Image = GetIcon("search") or "",
        ImageColor3 = Theme.TextDim,
        Parent = SearchBox,
    })
    local SearchInput = Create("TextBox", {
        Position = UDim2.fromOffset(24, 0),
        Size = UDim2.new(1, -28, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "Search settings",
        PlaceholderColor3 = Theme.TextDim,
        TextColor3 = Theme.Text,
        Font = FONT_REG,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = SearchBox,
    })
    SearchInput.Focused:Connect(function() Tween(searchStroke, { Color = Theme.Accent, Transparency = 0 }, 0.15) end)
    SearchInput.FocusLost:Connect(function() Tween(searchStroke, { Color = Theme.Stroke, Transparency = 0.3 }, 0.15) end)

    local Pages = Create("Frame", {
        Name = "Pages",
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = Main,
    })

    -- Compact (icons only) or full sidebar
    local function layoutMain()
        local sw = Window._compact and SIDE_W_COMPACT or SIDE_W_FULL
        Sidebar.Size = UDim2.new(0, sw, 1, -SIDE_PAD * 2)
        local x0 = SIDE_PAD + sw + 8
        TopBar.Position = UDim2.fromOffset(x0, SIDE_PAD + 2)
        TopBar.Size = UDim2.new(1, -(x0 + SIDE_PAD), 0, 32)
        Pages.Position = UDim2.fromOffset(x0, SIDE_PAD + 38)
        Pages.Size = UDim2.new(1, -(x0 + SIDE_PAD), 1, -(SIDE_PAD * 2 + 38))
        local full = not Window._compact
        brandName.Visible, brandVer.Visible = full, full
        logoHolder.Position = full and UDim2.new(0, 8, 0.5, 0) or UDim2.new(0.5, -15, 0.5, 0)
        discordLbl.Visible, userName.Visible, userSub.Visible = full, full, full
        discordIcon.Position = full and UDim2.new(0, 18, 0.5, 0) or UDim2.fromScale(0.5, 0.5)
        avatar.Position = full and UDim2.new(0, 6, 0.5, 0) or UDim2.new(0.5, -12, 0.5, 0)
        SearchBox.Size = UDim2.fromOffset(full and 130 or 104, 24)
        TitleLbl.Size = UDim2.new(1, -(SearchBox.Size.X.Offset + 70), 0, 18)
        SubLbl.Size = TitleLbl.Size
        SubLbl.Visible = full
        for _, t in ipairs(Window.Tabs) do
            if t._relayout then t._relayout(full) end
        end
    end
    function Window:_setCompact(c)
        c = c and true or false
        if self._compactSet and c == self._compact then return end
        self._compactSet = true
        self._compact = c
        layoutMain()
    end

    -- Dragging the window (top bar + logo area)
    local function dragWindow(handle)
        TrackDrag(handle, function()
            local p = Main.Position
            return { ox = p.X.Offset, oy = p.Y.Offset }
        end, function(d, ctx)
            local s = EffScale()
            Main.Position = UDim2.new(0.5, ctx.ox + d.X / s, 0.5, ctx.oy + d.Y / s)
            clampMain()
        end, function()
            local p = Main.Position
            Window:_set("pos/main", { p.X.Offset, p.Y.Offset })
        end)
    end
    dragWindow(TopBar)
    dragWindow(SideTop)

    -----------------------------------------------------------------
    -- Mini launcher (minimize turns the window into this logo button)
    -----------------------------------------------------------------
    local Mini = Create("Frame", {
        Name = "Mini",
        Size = UDim2.fromOffset(42, 42),
        BackgroundColor3 = Theme.BgPanel,
        BackgroundTransparency = 0.12,
        Visible = false,
        Parent = Stage,
    })
    Corner(Mini, UDim.new(1, 0))
    Window:_grad(Stroke(Mini, Color3.new(1, 1, 1), 1.4), 45)
    local miniLogoHolder = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(30, 30),
        BackgroundTransparency = 1,
        Parent = Mini,
    })
    local miniPlanet = MakePlanet(miniLogoHolder, 30)
    table.insert(Window._hooks, miniPlanet.Recolor)
    local miniHit = Create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 5,
        Parent = Mini,
    })
    local function clampMini()
        local lv = LV()
        local p = Mini.Position
        Mini.Position = UDim2.fromOffset(
            math.clamp(p.X.Offset, 4, math.max(lv.X - 46, 4)),
            math.clamp(p.Y.Offset, 4, math.max(lv.Y - 46, 4))
        )
    end
    do
        local lv = LV()
        local sp = Window._saved["pos/mini"]
        if type(sp) == "table" and tonumber(sp[1]) and tonumber(sp[2]) then
            Mini.Position = UDim2.fromOffset(sp[1], sp[2])
        else
            Mini.Position = UDim2.fromOffset(math.max(lv.X - 56, 8), 52)
        end
    end
    local miniMoved = false
    TrackDrag(miniHit, function()
        miniMoved = false
        local p = Mini.Position
        return { x = p.X.Offset, y = p.Y.Offset }
    end, function(d, ctx)
        if d.Magnitude > 6 then miniMoved = true end
        if miniMoved then
            local s = EffScale()
            Mini.Position = UDim2.fromOffset(ctx.x + d.X / s, ctx.y + d.Y / s)
            clampMini()
        end
    end, function()
        local p = Mini.Position
        Window:_set("pos/mini", { p.X.Offset, p.Y.Offset })
    end)
    miniHit.Activated:Connect(function()
        if not miniMoved then Window:SetVisible(true) end
    end)

    -----------------------------------------------------------------
    -- Visibility
    -----------------------------------------------------------------
    local function showMini(v)
        if opts.ShowButton == false then v = false end
        if v then
            Mini.Visible = true
            Mini.BackgroundTransparency = 1
            Tween(Mini, { BackgroundTransparency = 0.12 }, 0.2)
        else
            Mini.Visible = false
        end
    end

    function Window:SetVisible(v)
        v = v and true or false
        self._visible = v
        self.Minimized = not v
        if v then
            Main.Visible = true
            clampMain()
            OpenScale.Scale = 0.94
            Tween(OpenScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)
            showMini(false)
        else
            Tween(OpenScale, { Scale = 0.94 }, 0.12)
            task.delay(0.13, function()
                if not self._visible then Main.Visible = false end
            end)
            showMini(true)
        end
    end

    function Window:Toggle()
        self:SetVisible(not self._visible)
    end
    function Window:Minimize() self:SetVisible(false) end

    MinBtn.Activated:Connect(function() Window:SetVisible(false) end)

    -- Close = destroy. First tap arms the button, a second tap within 2s closes.
    local closeArmed = false
    CloseBtn.Activated:Connect(function()
        if closeArmed then
            Window:Destroy()
            return
        end
        closeArmed = true
        Tween(CloseBtn, { BackgroundColor3 = Theme.Red, BackgroundTransparency = 0.1 }, 0.12)
        if CloseImg then Tween(CloseImg, { ImageColor3 = Color3.new(1, 1, 1) }, 0.12) end
        task.delay(2, function()
            closeArmed = false
            if CloseBtn.Parent then
                Tween(CloseBtn, { BackgroundColor3 = Theme.Inset, BackgroundTransparency = 0.45 }, 0.15)
                if CloseImg then Tween(CloseImg, { ImageColor3 = Theme.TextDim }, 0.15) end
            end
        end)
        Window:Notify({ Title = "Close", Content = "Tap X again to close the UI", Type = "warning", Duration = 2 })
    end)

    -----------------------------------------------------------------
    -- Transparency / theme
    -----------------------------------------------------------------
    function Window:SetTransparency(pct, fromSlider)
        pct = math.clamp(tonumber(pct) or 0, 0, 90)
        self._alpha = pct / 100
        Main.BackgroundTransparency = 0.06 + self._alpha * 0.7
        Sidebar.BackgroundTransparency = 0.4 + self._alpha * 0.5
        self:_set("ui/alpha", pct)
        if not fromSlider and self._transpSlider then self._transpSlider:Set(pct, true) end
    end

    function Window:SetTheme(name)
        local p = PRESETS[name]
        if not p then return end
        self._accentName = name
        Theme.Accent, Theme.Accent2 = p[1], p[2]
        self:_set("ui/accent", name)
        self:_set("ui/accentRGB", false)
        self:_set("ui/accent2RGB", false)
        RunHooks()
        if self._syncThemeUI then pcall(self._syncThemeUI) end
    end

    local function rgbOf(c)
        return { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) }
    end

    function Window:SetAccentColors(c1, c2)
        Theme.Accent = c1 or Theme.Accent
        Theme.Accent2 = c2 or Theme.Accent2
        self._accentName = "Custom"
        self:_set("ui/accent", "Custom")
        self:_set("ui/accentRGB", rgbOf(Theme.Accent))
        self:_set("ui/accent2RGB", rgbOf(Theme.Accent2))
        RunHooks()
    end

    -----------------------------------------------------------------
    -- Animation loop (rotating strokes + planet), only while visible
    -----------------------------------------------------------------
    local animAcc, pruneAcc = 0, 0
    Window:_connect(RunService.RenderStepped, function(dt)
        if not (Main.Visible or Mini.Visible) then return end
        animAcc += dt
        for _, a in ipairs(Window._grads) do
            if a.spin and a.g.Parent then a.g.Rotation = (a.r0 + animAcc * a.spd) % 360 end
        end
        pruneAcc += dt
        if pruneAcc > 6 then
            pruneAcc = 0
            for i = #Window._grads, 1, -1 do
                if not Window._grads[i].g.Parent then table.remove(Window._grads, i) end
            end
        end
        if planet and Main.Visible then planet.Step(dt) end
        if Mini.Visible then miniPlanet.Step(dt) end
    end)

    -----------------------------------------------------------------
    -- Keybinds (toggle / button keys, window key)
    -----------------------------------------------------------------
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

    Window:_connect(UserInputService.InputBegan, function(input, gpe)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local listening = Window._listening
        if listening then
            Window._listening = nil
            if input.KeyCode == Enum.KeyCode.Escape then
                listening:Set(nil)
            elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                listening:Set(input.KeyCode)
            end
            if listening.Render then pcall(listening.Render) end
            return
        end
        if gpe then return end
        if input.KeyCode == Window.ToggleKey then
            Window:Toggle()
            return
        end
        for _, kb in ipairs(Window._keybinds) do
            if kb.Key and kb.Key == input.KeyCode then SafeCall(kb.Callback) end
        end
    end)

    -----------------------------------------------------------------
    -- Container (anything that holds elements: tabs, groups, floats)
    -----------------------------------------------------------------
    local Container = {}
    Container.__index = Container

    local function NewContainer(body, prefix)
        return setmetatable({ Body = body, Prefix = prefix, _order = 0 }, Container)
    end

    -- Product of every UIScale from an instance up to the root (pixels per logical pixel)
    local function AncScale(inst)
        local s = 1
        local p = inst
        while p do
            local u = p:FindFirstChildOfClass("UIScale")
            if u then s *= u.Scale end
            p = p.Parent
        end
        return math.max(s, 0.01)
    end

    local function RowLabel(row, text, rightPad, leftPad)
        local l = leftPad or 10
        return Create("TextLabel", {
            Name = "Label",
            Position = UDim2.fromOffset(l, 0),
            Size = UDim2.new(1, -(l + (rightPad or 10)), 1, 0),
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

    local function Hover(row, hit)
        hit.MouseEnter:Connect(function()
            Tween(row, { BackgroundColor3 = Theme.Hover, BackgroundTransparency = 0.35 }, 0.1)
        end)
        hit.MouseLeave:Connect(function()
            Tween(row, { BackgroundColor3 = Theme.Inset, BackgroundTransparency = 0.55 }, 0.14)
        end)
    end

    local function ChevronIcon(parent, size)
        local img = GetIcon("chevron-right")
        if img then
            return Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(size, size),
                BackgroundTransparency = 1,
                Image = img,
                ImageColor3 = Theme.Accent,
                ZIndex = 2,
                Parent = parent,
            })
        end
        return Create("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1,
            Text = ">",
            TextColor3 = Theme.Accent,
            Font = FONT_BOLD,
            TextSize = size,
            ZIndex = 2,
            Parent = parent,
        })
    end

    Window._toggleListeners = {}
    function Window:_toggleChanged()
        for _, fn in ipairs(self._toggleListeners) do pcall(fn) end
    end

    function Container:_row(height, class, name)
        self._order += 1
        local row = Create(class or "Frame", {
            LayoutOrder = self._order,
            Size = UDim2.new(1, 0, 0, height or Theme.RowH),
            BackgroundColor3 = Theme.Inset,
            BackgroundTransparency = 0.55,
            BorderSizePixel = 0,
            Parent = self.Body,
        })
        Corner(row, 8)
        if name then row:SetAttribute("Q", string.lower(tostring(name))) end
        return row
    end

    -- Small section title inside a container
    function Container:CreateSection(text)
        self._order += 1
        local f = Create("Frame", {
            LayoutOrder = self._order,
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            Parent = self.Body,
        })
        f:SetAttribute("Q", string.lower(tostring(text)))
        local pip = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 2, 0.5, 0),
            Size = UDim2.fromOffset(3, 9),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Parent = f,
        })
        Corner(pip, UDim.new(1, 0))
        Window:_grad(pip, 90)
        Create("TextLabel", {
            Position = UDim2.fromOffset(11, 0),
            Size = UDim2.new(1, -11, 1, 0),
            BackgroundTransparency = 1,
            Text = string.upper(tostring(text)),
            TextColor3 = Theme.TextDim,
            Font = FONT_BOLD,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = f,
        })
        return f
    end

    -- Label: text that wraps. Accepts a string or { Name, Text }
    function Container:CreateLabel(o)
        if type(o) ~= "table" then o = { Text = tostring(o or "") } end
        self._order += 1
        local row = Create("Frame", {
            LayoutOrder = self._order,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = self.Body,
        })
        Pad(row, 2, 4, 2, 4)
        local lbl = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Text = o.Text or o.Name or "",
            TextColor3 = Theme.TextDim,
            Font = FONT_REG,
            TextSize = 10,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = row,
        })
        local obj = { Row = row, Text = lbl }
        function obj:Set(t) lbl.Text = tostring(t) end
        return obj
    end

    -----------------------------------------------------------------
    -- Toggle (switch on the right, optional keybind on right click)
    -----------------------------------------------------------------
    function Container:CreateToggle(o)
        o = o or {}
        local name = o.Name or "Toggle"
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local value = Window:_get(id, o.Default or false) and true or false
        local callback = o.Callback

        local row = self:_row(nil, nil, name)
        local nameLbl = RowLabel(row, name, 52)
        local hit = Create("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 6, Parent = row,
        })
        Hover(row, hit)

        local track = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -9, 0.5, 0),
            Size = UDim2.fromOffset(30, 16),
            BackgroundColor3 = Theme.Off,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = row,
        })
        Corner(track, UDim.new(1, 0))
        local trackGrad = Create("UIGradient", { Color = AccentSeq(false), Enabled = false, Parent = track })
        table.insert(Window._hooks, function() trackGrad.Color = AccentSeq(false) end)
        local knob = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 2, 0.5, 0),
            Size = UDim2.fromOffset(12, 12),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = track,
        })
        Corner(knob, UDim.new(1, 0))

        local obj = { Row = row, Name = name }
        local basePad = 52
        local function render(animate)
            local pos = value and UDim2.new(0, 16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
            local col = value and Color3.new(1, 1, 1) or Theme.Off
            nameLbl.TextColor3 = value and Theme.Text or Theme.TextDim
            if value then trackGrad.Enabled = true end
            if animate then
                Tween(knob, { Position = pos }, 0.16, Enum.EasingStyle.Back)
                Tween(track, { BackgroundColor3 = col }, 0.16)
                if not value then
                    task.delay(0.17, function() if not value then trackGrad.Enabled = false end end)
                end
            else
                knob.Position = pos
                track.BackgroundColor3 = col
                trackGrad.Enabled = value
            end
        end

        function obj:Set(v, silent)
            value = v and true or false
            render(true)
            Window:_set(id, value)
            Window:_toggleChanged()
            if not silent then SafeCall(callback, value) end
        end
        function obj:Get() return value end
        hit.Activated:Connect(function() obj:Set(not value) end)

        -- Keybind tag (right click to bind, Esc clears)
        local tag = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -46, 0.5, 0),
            Size = UDim2.fromOffset(44, 14),
            BackgroundTransparency = 1,
            Text = "",
            Font = FONT_BOLD,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 3,
            Parent = row,
        })
        Window:_bind(tag, "TextColor3", "Accent")
        local kb
        local function renderKey()
            local t = kb and kb:Tag() or ""
            tag.Text = t
            tag.Position = UDim2.new(1, -(basePad - 6), 0.5, 0)
            nameLbl.Size = UDim2.new(1, -(basePad + (t ~= "" and 46 or 0)), 1, 0)
        end
        function obj:SetPad(p)
            basePad = p
            renderKey()
        end
        if not o.NoKeybind then
            kb = Window:_attachKeybind(id, hit, function() obj:Set(not value) end, renderKey)
            obj.Keybind = kb
        end
        renderKey()

        table.insert(Window.Toggles, obj)
        render(false)
        if callback then SafeCall(callback, value) end
        return obj
    end

    -----------------------------------------------------------------
    -- Chips: grid of small toggles
    -- { Items = { { Name, Default, Callback, Flag } }, Columns = 2 }
    -----------------------------------------------------------------
    function Container:CreateChips(o)
        o = o or {}
        local cols = math.max(1, o.Columns or 2)
        self._order += 1
        local wrap = Create("Frame", {
            LayoutOrder = self._order,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = self.Body,
        })
        local cellH = TOUCH and 28 or 26
        Create("UIGridLayout", {
            CellSize = UDim2.new(1 / cols, cols > 1 and -4 or 0, 0, cellH),
            CellPadding = UDim2.fromOffset(5, 4),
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
                BackgroundTransparency = 0.4,
                Text = "",
                AutoButtonColor = false,
                Parent = wrap,
            })
            chip:SetAttribute("Q", string.lower(tostring(it.Name)))
            Corner(chip, 8)
            local stroke = Stroke(chip, Theme.Stroke, 1, 0.3)
            local dot = Create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 8, 0.5, 0),
                Size = UDim2.fromOffset(6, 6),
                BackgroundColor3 = Theme.TextDim,
                BorderSizePixel = 0,
                ZIndex = 2,
                Parent = chip,
            })
            Corner(dot, UDim.new(1, 0))
            local lbl = Create("TextLabel", {
                Position = UDim2.fromOffset(20, 0),
                Size = UDim2.new(1, -24, 1, 0),
                BackgroundTransparency = 1,
                Text = it.Name,
                TextColor3 = Theme.TextDim,
                Font = FONT_BOLD,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 2,
                Parent = chip,
            })
            local tag = Create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -5, 0.5, 0),
                Size = UDim2.fromOffset(34, 12),
                BackgroundTransparency = 1,
                Text = "",
                Font = FONT_BOLD,
                TextSize = 8,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 3,
                Parent = chip,
            })
            Window:_bind(tag, "TextColor3", "Accent")

            local obj = { Row = chip, Name = it.Name }
            local function render(animate)
                local p = {
                    chip = { BackgroundColor3 = value and Theme.Accent or Theme.Inset, BackgroundTransparency = value and 0.78 or 0.4 },
                    stroke = { Color = value and Theme.Accent or Theme.Stroke, Transparency = value and 0.1 or 0.3 },
                    dot = { BackgroundColor3 = value and Theme.Accent or Theme.TextDim },
                    lbl = { TextColor3 = value and Theme.Text or Theme.TextDim },
                }
                local targets = { chip = chip, stroke = stroke, dot = dot, lbl = lbl }
                for k, props in pairs(p) do
                    if animate then
                        Tween(targets[k], props, 0.16)
                    else
                        for prop, val in pairs(props) do targets[k][prop] = val end
                    end
                end
            end
            table.insert(Window._hooks, function() render(false) end)

            function obj:Set(v, silent)
                value = v and true or false
                render(true)
                Window:_set(id, value)
                Window:_toggleChanged()
                if not silent then SafeCall(it.Callback, value) end
            end
            function obj:Get() return value end
            chip.Activated:Connect(function() obj:Set(not value) end)

            local kb
            local function renderKey()
                local t = kb and kb:Tag() or ""
                tag.Text = t
                lbl.Size = UDim2.new(1, t ~= "" and -56 or -24, 1, 0)
            end
            kb = Window:_attachKeybind(id, chip, function() obj:Set(not value) end, renderKey)
            obj.Keybind = kb
            renderKey()

            table.insert(Window.Toggles, obj)
            render(false)
            if it.Callback then SafeCall(it.Callback, value) end
            objs[i] = obj
        end
        return objs
    end

    -----------------------------------------------------------------
    -- Collapsible body used by Expand / ToggleExpand
    -----------------------------------------------------------------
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
        local layout = ListLayout(sub, 3)
        Create("UIPadding", { PaddingLeft = UDim.new(0, 10), Parent = sub })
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
            Tween(arrow, { Rotation = open and 90 or 0 }, 0.18)
            wrapper.AutomaticSize = Enum.AutomaticSize.None
            local h = layout.AbsoluteContentSize.Y / AncScale(wrapper)
            if open then
                wrapper.Size = UDim2.new(1, 0, 0, 0)
                wrapper.Visible = true
                Tween(wrapper, { Size = UDim2.new(1, 0, 0, h) }, 0.22)
                task.delay(0.25, function()
                    if token == my and open then
                        wrapper.Size = UDim2.new(1, 0, 0, 0)
                        wrapper.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end)
            else
                wrapper.Size = UDim2.new(1, 0, 0, h)
                Tween(wrapper, { Size = UDim2.new(1, 0, 0, 0) }, 0.18)
                task.delay(0.2, function()
                    if token == my and not open then wrapper.Visible = false end
                end)
            end
        end
        function inner:IsOpen() return open end
        return inner
    end

    function Container:CreateExpand(o)
        o = type(o) == "table" and o or { Name = tostring(o) }
        local name = o.Name or "Expand"
        local row = self:_row(nil, nil, name)
        RowLabel(row, name, 30)
        local arrow = ChevronIcon(row, 12)
        arrow.Position = UDim2.new(1, -16, 0.5, 0)
        local hit = Create("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 6, Parent = row,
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
        local arrowBtn = Create("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(1, -52, 0.5, 0),
            Size = UDim2.fromOffset(22, 22),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 8,
            Parent = row,
        })
        local arrow = ChevronIcon(arrowBtn, 12)
        arrow.Position = UDim2.fromScale(0.5, 0.5)
        obj:SetPad(82)
        local inner = ExpandBody(self, arrow, (o.Flag or (self.Prefix .. "/" .. (o.Name or "Toggle"))) .. "/sub")
        arrowBtn.Activated:Connect(function() inner:SetOpen(not inner:IsOpen()) end)
        obj.Sub = inner
        return obj
    end

    -----------------------------------------------------------------
    -- Button (soft card, gradient hairline on hover, optional icon / keybind)
    -----------------------------------------------------------------
    function Container:CreateButton(o)
        o = o or {}
        local name = o.Name or "Button"
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local row = self:_row(nil, nil, name)
        row.BackgroundTransparency = 0.4
        local st = Stroke(row, Theme.Stroke, 1, 0.45)
        local hit = Create("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 6, Parent = row,
        })
        local x = 10
        local icon = GetIcon(o.Icon)
        if icon then
            local img = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 9, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                BackgroundTransparency = 1,
                Image = icon,
                ImageColor3 = Theme.Accent,
                ZIndex = 2,
                Parent = row,
            })
            Window:_bind(img, "ImageColor3", "Accent")
            x = 30
        end
        local lbl = RowLabel(row, name, 52, x)
        lbl.Font = FONT_BOLD
        local tag = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(44, 14),
            BackgroundTransparency = 1,
            Text = "",
            Font = FONT_BOLD,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 3,
            Parent = row,
        })
        Window:_bind(tag, "TextColor3", "Accent")

        hit.MouseEnter:Connect(function()
            Tween(row, { BackgroundColor3 = Theme.Hover, BackgroundTransparency = 0.2 }, 0.1)
            Tween(st, { Color = Theme.Accent, Transparency = 0.2 }, 0.1)
        end)
        hit.MouseLeave:Connect(function()
            Tween(row, { BackgroundColor3 = Theme.Inset, BackgroundTransparency = 0.4 }, 0.14)
            Tween(st, { Color = Theme.Stroke, Transparency = 0.45 }, 0.14)
        end)
        hit.MouseButton1Down:Connect(function()
            Tween(row, { BackgroundColor3 = Theme.Black, BackgroundTransparency = 0.1 }, 0.06)
        end)
        hit.MouseButton1Up:Connect(function()
            Tween(row, { BackgroundColor3 = Theme.Hover, BackgroundTransparency = 0.2 }, 0.14)
        end)

        local obj = { Row = row, Button = hit, baseText = name }
        function obj:SetText(t)
            lbl.Text = tostring(t)
            self.baseText = t
        end
        local function fire() SafeCall(o.Callback) end
        hit.Activated:Connect(fire)

        local kb
        local function renderKey()
            local t = kb and kb:Tag() or ""
            tag.Text = t
            lbl.Size = UDim2.new(1, -(x + (t ~= "" and 58 or 10)), 1, 0)
        end
        if not o.NoKeybind then
            kb = Window:_attachKeybind(id, hit, fire, renderKey)
            obj.Keybind = kb
        end
        renderKey()
        return obj
    end

    -----------------------------------------------------------------
    -- Stepper  [-] 3 [+]
    -----------------------------------------------------------------
    function Container:CreateStepper(o)
        o = o or {}
        local name = o.Name or "Stepper"
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local min, max, step = o.Min or 0, o.Max or 10, o.Step or 1
        local value = math.clamp(Window:_get(id, o.Default or min), min, max)
        local row = self:_row(nil, nil, name)
        RowLabel(row, name, 100)
        local function stepBtn(text, xOff)
            local b = Create("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, xOff, 0.5, 0),
                Size = UDim2.fromOffset(22, 20),
                BackgroundColor3 = Theme.Black,
                BackgroundTransparency = 0.35,
                Text = text,
                TextColor3 = Theme.Text,
                Font = FONT_BOLD,
                TextSize = 13,
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = row,
            })
            Corner(b, 6)
            b.MouseEnter:Connect(function() Tween(b, { BackgroundColor3 = Theme.Hover }, 0.1) end)
            b.MouseLeave:Connect(function() Tween(b, { BackgroundColor3 = Theme.Black }, 0.1) end)
            return b
        end
        local plus = stepBtn("+", -6)
        local numLbl = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -30, 0.5, 0),
            Size = UDim2.fromOffset(32, 20),
            BackgroundTransparency = 1,
            Text = tostring(value),
            TextColor3 = Theme.Text,
            Font = FONT_BOLD,
            TextSize = 12,
            ZIndex = 2,
            Parent = row,
        })
        local minus = stepBtn("-", -64)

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

    -----------------------------------------------------------------
    -- Slider (gradient fill, thumb, value box you can type in)
    -----------------------------------------------------------------
    function Container:CreateSlider(o)
        o = o or {}
        local name = o.Name or "Slider"
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local min, max = o.Min or 0, o.Max or 100
        local inc = o.Increment or 1
        local suffix = o.Suffix or ""
        local decimals = 0
        if inc < 1 then decimals = math.min(3, math.ceil(-math.log10(inc) - 1e-9)) end
        local function fmt(v)
            if decimals > 0 then return string.format("%." .. decimals .. "f", v) .. suffix end
            return tostring(math.floor(v + 0.5)) .. suffix
        end
        local value = math.clamp(tonumber(Window:_get(id, o.Default or min)) or min, min, max)

        local row = self:_row(Theme.RowH + 12, nil, name)
        local nameLbl = RowLabel(row, name, 70)
        nameLbl.Position = UDim2.fromOffset(10, 2)
        nameLbl.Size = UDim2.new(1, -82, 0, 20)
        local box = Create("TextBox", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -8, 0, 3),
            Size = UDim2.fromOffset(56, 18),
            BackgroundColor3 = Theme.Black,
            BackgroundTransparency = 0.4,
            Text = fmt(value),
            TextColor3 = Theme.Accent,
            Font = FONT_BOLD,
            TextSize = 11,
            ClearTextOnFocus = false,
            ZIndex = 3,
            Parent = row,
        })
        Corner(box, 6)
        Window:_bind(box, "TextColor3", "Accent")
        local boxStroke = Stroke(box, Theme.Stroke, 1, 0.4)

        local track = Create("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 10, 1, -9),
            Size = UDim2.new(1, -20, 0, 4),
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
            ZIndex = 3,
            Parent = track,
        })
        Corner(fill, UDim.new(1, 0))
        Window:_grad(fill, 0, false)
        local thumb = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.fromOffset(11, 11),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 4,
            Parent = track,
        })
        Corner(thumb, UDim.new(1, 0))
        local thumbStroke = Stroke(thumb, Theme.Accent, 1.5)
        Window:_bind(thumbStroke, "Color", "Accent")

        local hit = Create("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 4, 1, -2),
            Size = UDim2.new(1, -8, 0, 22),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 6,
            Parent = row,
        })

        local obj = { Row = row }
        function obj:Set(v, silent, animate)
            v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
            if decimals > 0 then v = tonumber(string.format("%." .. decimals .. "f", v)) end
            value = v
            local r = (max - min) > 0 and (v - min) / (max - min) or 0
            if animate then
                Tween(fill, { Size = UDim2.fromScale(r, 1) }, 0.12)
                Tween(thumb, { Position = UDim2.fromScale(r, 0.5) }, 0.12)
            else
                fill.Size = UDim2.fromScale(r, 1)
                thumb.Position = UDim2.fromScale(r, 0.5)
            end
            if not box:IsFocused() then box.Text = fmt(v) end
            Window:_set(id, v)
            if not silent then SafeCall(o.Callback, v) end
        end
        function obj:Get() return value end

        local function fromX(x)
            local w = math.max(track.AbsoluteSize.X, 1)
            local r = math.clamp((x - track.AbsolutePosition.X) / w, 0, 1)
            obj:Set(min + (max - min) * r)
        end
        TrackDrag(hit, function(input)
            local sc = row:FindFirstAncestorOfClass("ScrollingFrame")
            if sc then sc.ScrollingEnabled = false end
            Tween(thumb, { Size = UDim2.fromOffset(14, 14) }, 0.1, Enum.EasingStyle.Back)
            fromX(input.Position.X)
            return { x0 = input.Position.X, sc = sc }
        end, function(d, ctx)
            fromX(ctx.x0 + d.X)
        end, function(ctx)
            if ctx.sc then ctx.sc.ScrollingEnabled = true end
            Tween(thumb, { Size = UDim2.fromOffset(11, 11) }, 0.12)
        end)

        box.Focused:Connect(function()
            Tween(boxStroke, { Color = Theme.Accent, Transparency = 0 }, 0.12)
            box.Text = tostring(value)
        end)
        box.FocusLost:Connect(function()
            Tween(boxStroke, { Color = Theme.Stroke, Transparency = 0.4 }, 0.12)
            local n = tonumber((box.Text:gsub("[^%d%.%-]", "")))
            if n then obj:Set(n, false, true) end
            box.Text = fmt(value)
        end)

        obj:Set(value, true)
        if o.Callback then SafeCall(o.Callback, value) end
        return obj
    end

    -----------------------------------------------------------------
    -- Selector: tap right = next, tap left = previous (right click = previous)
    -----------------------------------------------------------------
    function Container:CreateSelector(o)
        o = o or {}
        local name = o.Name or "Selector"
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local options = o.Options or {}
        local value = Window:_get(id, o.Default or options[1])
        local row = self:_row(nil, nil, name)
        RowLabel(row, name, 120)
        local btn = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -6, 0.5, 0),
            Size = UDim2.fromOffset(106, 20),
            BackgroundColor3 = Theme.Black,
            BackgroundTransparency = 0.4,
            Text = "",
            TextColor3 = Theme.Accent,
            Font = FONT_BOLD,
            TextSize = 11,
            AutoButtonColor = false,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
            Parent = row,
        })
        Corner(btn, 6)
        Stroke(btn, Theme.Stroke, 1, 0.4)
        Window:_bind(btn, "TextColor3", "Accent")
        btn.MouseEnter:Connect(function() Tween(btn, { BackgroundColor3 = Theme.Hover }, 0.1) end)
        btn.MouseLeave:Connect(function() Tween(btn, { BackgroundColor3 = Theme.Black }, 0.1) end)

        local obj = { Row = row }
        function obj:Set(v, silent)
            value = v
            btn.Text = "‹  " .. tostring(v) .. "  ›"
            Window:_set(id, v)
            if not silent then SafeCall(o.Callback, v) end
        end
        function obj:Get() return value end
        function obj:SetOptions(list, keep)
            options = list
            if not (keep and table.find(options, value)) then obj:Set(options[1]) end
        end

        local pressX = 0
        btn.InputBegan:Connect(function(input)
            if IsPress(input) then pressX = input.Position.X end
        end)
        btn.Activated:Connect(function()
            local i = table.find(options, value) or 0
            local leftThird = btn.AbsolutePosition.X + btn.AbsoluteSize.X * 0.33
            if pressX < leftThird then
                obj:Set(options[(i - 2) % #options + 1])
            else
                obj:Set(options[i % #options + 1])
            end
        end)
        btn.MouseButton2Click:Connect(function()
            local i = table.find(options, value) or 1
            obj:Set(options[(i - 2) % #options + 1])
        end)

        obj:Set(value, true)
        if o.Callback then SafeCall(o.Callback, value) end
        return obj
    end

    -----------------------------------------------------------------
    -- Textbox (saved; fires on focus lost or only on Enter)
    -----------------------------------------------------------------
    function Container:CreateTextbox(o)
        o = o or {}
        local name = o.Name or "Textbox"
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local value = Window:_get(id, o.Default or "")
        local row = self:_row(nil, nil, name)
        RowLabel(row, name, 126)
        local box = Create("TextBox", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -6, 0.5, 0),
            Size = UDim2.fromOffset(112, 20),
            BackgroundColor3 = Theme.Black,
            BackgroundTransparency = 0.4,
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
        Corner(box, 6)
        local st = Stroke(box, Theme.Stroke, 1, 0.4)
        box.Focused:Connect(function() Tween(st, { Color = Theme.Accent, Transparency = 0 }, 0.12) end)
        box.FocusLost:Connect(function(enter)
            Tween(st, { Color = Theme.Stroke, Transparency = 0.4 }, 0.12)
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
            Text = box,
        }
    end

    -----------------------------------------------------------------
    -- Color picker: swatch row that opens a hue bar + saturation/value box
    -----------------------------------------------------------------
    function Container:CreateColorPicker(o)
        o = o or {}
        local name = o.Name or "Color"
        local id = o.Flag or (self.Prefix .. "/" .. name)
        local default = o.Default or Color3.new(1, 1, 1)
        local h, s, v = default:ToHSV()
        do
            local saved = Window:_get(id, nil)
            if type(saved) == "table" and #saved == 3 then
                h, s, v = Color3.fromRGB(saved[1], saved[2], saved[3]):ToHSV()
            end
        end

        local row = self:_row(nil, nil, name)
        RowLabel(row, name, 50)
        local swatch = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(30, 16),
            BackgroundColor3 = Color3.fromHSV(h, s, v),
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = row,
        })
        Corner(swatch, 6)
        Stroke(swatch, Theme.Stroke, 1, 0.2)
        local hit = Create("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 6, Parent = row,
        })
        Hover(row, hit)

        self._order += 1
        local body = Create("Frame", {
            LayoutOrder = self._order,
            Size = UDim2.new(1, 0, 0, 108),
            BackgroundColor3 = Theme.Inset,
            BackgroundTransparency = 0.6,
            Visible = false,
            Parent = self.Body,
        })
        Corner(body, 8)

        local svBox = Create("Frame", {
            Position = UDim2.fromOffset(6, 6),
            Size = UDim2.new(1, -12, 0, 62),
            BackgroundColor3 = Color3.fromHSV(h, 1, 1),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = body,
        })
        Corner(svBox, 6)
        local white = Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = svBox })
        Create("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
        local black = Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = svBox })
        Create("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 90, Parent = black })
        local marker = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(10, 10),
            BackgroundTransparency = 1,
            ZIndex = 3,
            Parent = svBox,
        })
        Corner(marker, UDim.new(1, 0))
        Stroke(marker, Color3.new(1, 1, 1), 1.5)
        local svHit = Create("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5, Parent = svBox })

        local hueBar = Create("Frame", {
            Position = UDim2.fromOffset(6, 74),
            Size = UDim2.new(1, -12, 0, 12),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Parent = body,
        })
        Corner(hueBar, 6)
        local stops = {}
        for i = 0, 6 do stops[#stops + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)) end
        Create("UIGradient", { Color = ColorSequence.new(stops), Parent = hueBar })
        local hueMark = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(h, 0.5),
            Size = UDim2.fromOffset(6, 16),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = hueBar,
        })
        Corner(hueMark, 3)
        local hueHit = Create("TextButton", { Size = UDim2.new(1, 0, 1, 10), Position = UDim2.fromOffset(0, -5), BackgroundTransparency = 1, Text = "", ZIndex = 5, Parent = hueBar })

        local obj = {}
        local function render(fire)
            local c = Color3.fromHSV(h, s, v)
            swatch.BackgroundColor3 = c
            svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            marker.Position = UDim2.fromScale(s, 1 - v)
            hueMark.Position = UDim2.fromScale(h, 0.5)
            if fire then
                Window:_set(id, { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) })
                SafeCall(o.Callback, c)
            end
        end
        function obj:Get() return Color3.fromHSV(h, s, v) end
        function obj:SetColor(c, silent)
            h, s, v = c:ToHSV()
            render(not silent)
        end

        -- Swatches: { { Color3 }, ... }
        if o.Swatches and #o.Swatches > 0 then
            local sw = Create("Frame", {
                Position = UDim2.fromOffset(6, 92),
                Size = UDim2.new(1, -12, 0, 12),
                BackgroundTransparency = 1,
                Parent = body,
            })
            ListLayout(sw, 4, Enum.FillDirection.Horizontal)
            for _, entry in ipairs(o.Swatches) do
                local c = entry[1] or entry
                if typeof(c) == "Color3" then
                    local b = Create("TextButton", {
                        Size = UDim2.fromOffset(18, 12), BackgroundColor3 = c, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = sw,
                    })
                    Corner(b, 4)
                    b.Activated:Connect(function() obj:SetColor(c) end)
                end
            end
        end

        local function lock(on)
            local sc = row:FindFirstAncestorOfClass("ScrollingFrame")
            if sc then sc.ScrollingEnabled = not on end
            return sc
        end
        local function setSV(pos)
            s = math.clamp((pos.X - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
            v = 1 - math.clamp((pos.Y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
            render(true)
        end
        local function setHue(x)
            h = math.clamp((x - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 1)
            render(true)
        end
        TrackDrag(svHit, function(input)
            local p0 = Vector2.new(input.Position.X, input.Position.Y + GuiService:GetGuiInset().Y)
            setSV(p0)
            return { p0 = p0, sc = lock(true) }
        end, function(d, ctx)
            setSV(ctx.p0 + d)
        end, function(ctx) if ctx.sc then ctx.sc.ScrollingEnabled = true end end)
        TrackDrag(hueHit, function(input)
            setHue(input.Position.X)
            return { x0 = input.Position.X, sc = lock(true) }
        end, function(d, ctx)
            setHue(ctx.x0 + d.X)
        end, function(ctx) if ctx.sc then ctx.sc.ScrollingEnabled = true end end)

        hit.Activated:Connect(function() body.Visible = not body.Visible end)
        render(false)
        return obj
    end

    -----------------------------------------------------------------
    -- Player list: avatar, display name, @user and optional command buttons.
    --   panel:CreatePlayerList({ Height, IncludeSelf, Commands = { { "TP", "tp" } },
    --       OnCommand = function(plr, key) end, OnPick = function(plr) end,
    --       GetCooldown = function(cmd) return seconds end })
    -- A pressed command goes dark and shows the seconds left.
    -----------------------------------------------------------------
    function Container:CreatePlayerList(o)
        o = o or {}
        local cmds = o.Commands
        local CARD_H, GAP = TOUCH and 36 or 32, 3
        local row = self:_row(o.Height or 150)
        row.BackgroundTransparency = 0.7
        local scroll = Create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ElasticBehavior = Enum.ElasticBehavior.Never,
            Parent = row,
        })
        Window:_bind(scroll, "ScrollBarImageColor3", "Accent")
        ListLayout(scroll, GAP)
        Pad(scroll, 4, 6, 4, 4)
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

        local cdEnds, cdButtons = {}, {}
        local function cdLeft(cmd)
            local left = (cdEnds[cmd] or 0) - os.clock()
            if o.GetCooldown then
                local ok, val = pcall(o.GetCooldown, cmd)
                if ok and type(val) == "number" and val > left then left = val end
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
            while scroll.Parent and not Window._destroyed do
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
            Window:_grad(Stroke(card, Color3.new(1, 1, 1), 1), 45)

            local av = CARD_H - 8
            local avatarImg = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 5, 0.5, 0),
                Size = UDim2.fromOffset(av, av),
                BackgroundColor3 = Theme.Black,
                BorderSizePixel = 0,
                Image = "rbxthumb://type=AvatarHeadShot&id=" .. plr.UserId .. "&w=150&h=150",
                ScaleType = Enum.ScaleType.Crop,
                Parent = card,
            })
            Corner(avatarImg, UDim.new(1, 0))

            local rightW = 6
            if cmds then
                local bs = CARD_H - 12
                local holder = Create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -5, 0.5, 0),
                    Size = UDim2.fromOffset(#cmds * (bs + 10), bs),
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
                    Corner(b, 7)
                    local bStroke = Stroke(b, Color3.new(1, 1, 1), 1)
                    Window:_grad(bStroke, 45)
                    local num = Create("TextLabel", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundTransparency = 1,
                        Text = "",
                        Visible = false,
                        TextColor3 = Theme.Text,
                        Font = FONT_BOLD,
                        TextSize = 13,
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
                        if cdLeft(c[2]) > 0 then return end
                        paintCd(ref, 0.01)
                        task.spawn(function()
                            if o.OnCommand then SafeCall(o.OnCommand, plr, c[2]) end
                            refreshCds()
                        end)
                    end)
                end
                rightW = #cmds * (bs + 10) + 8
            end

            local textX = 5 + av + 7
            Create("TextLabel", {
                Position = UDim2.new(0, textX, 0, 2),
                Size = UDim2.new(1, -(textX + rightW), 0.5, 0),
                BackgroundTransparency = 1,
                Text = plr.DisplayName,
                TextColor3 = Theme.Text,
                Font = FONT_BOLD,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Bottom,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })
            Create("TextLabel", {
                Position = UDim2.new(0, textX, 0.5, 1),
                Size = UDim2.new(1, -(textX + rightW), 0.5, -3),
                BackgroundTransparency = 1,
                Text = "@" .. plr.Name,
                TextColor3 = Theme.TextDim,
                Font = FONT_REG,
                TextSize = 9,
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

    -----------------------------------------------------------------
    -- Rank list (priority style): numbered rows, selected row gets the
    -- gradient stroke + check icon. Rows update in place (no flicker).
    --   local list = c:CreateRankList({ Height = 150, Empty = "Nothing here" })
    --   list:SetItems({ { Key, Name, Sub, Right, Selected, OnClick } ... })
    -----------------------------------------------------------------
    function Container:CreateRankList(o)
        o = o or {}
        local row = self:_row(o.Height or 150, nil, o.Name or "list")
        row.BackgroundTransparency = 0.7
        local scroll = Create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ElasticBehavior = Enum.ElasticBehavior.Never,
            Parent = row,
        })
        Window:_bind(scroll, "ScrollBarImageColor3", "Accent")
        ListLayout(scroll, 3)
        Pad(scroll, 4, 6, 4, 4)
        local empty = Create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = o.Empty or "Nothing to show",
            TextColor3 = Theme.TextDim,
            Font = FONT_REG,
            TextSize = 11,
            Parent = row,
        })

        local list = { Row = row, Scroll = scroll }
        local rows = {}
        local ROW_H = TOUCH and 30 or 28

        local function build(key)
            local btn = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, ROW_H),
                BackgroundColor3 = Theme.Inset,
                AutoButtonColor = false,
                Text = "",
                Parent = scroll,
            })
            Corner(btn, 8)
            local st = Stroke(btn, Theme.Stroke, 1, 0.5)
            local rank = Create("TextLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 5, 0.5, 0),
                Size = UDim2.fromOffset(20, 20),
                BackgroundColor3 = Theme.Black,
                BackgroundTransparency = 0.3,
                Text = "1",
                TextColor3 = Theme.TextDim,
                Font = FONT_BOLD,
                TextSize = 10,
                Parent = btn,
            })
            Corner(rank, 6)
            local rankGrad = Create("UIGradient", { Color = AccentSeq(false), Rotation = 45, Enabled = false, Parent = rank })
            local name = Create("TextLabel", {
                Position = UDim2.fromOffset(31, 0),
                Size = UDim2.new(0.6, -31, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                RichText = true,
                TextColor3 = Theme.Text,
                Font = FONT_BOLD,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = btn,
            })
            local right = Create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -8, 0, 0),
                Size = UDim2.new(0.4, -24, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                TextColor3 = Theme.Green,
                Font = FONT_BOLD,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = btn,
            })
            local check = Create("ImageLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -6, 0.5, 0),
                Size = UDim2.fromOffset(13, 13),
                BackgroundTransparency = 1,
                Image = GetIcon("check") or "",
                ImageColor3 = Theme.Accent,
                Visible = false,
                Parent = btn,
            })
            Window:_bind(check, "ImageColor3", "Accent")
            -- Selected look: same gradient stroke as the player cards
            local selStroke = Stroke(btn, Color3.new(1, 1, 1), 1.2)
            selStroke.Enabled = false
            Window:_grad(selStroke, 45)
            table.insert(Window._hooks, function() rankGrad.Color = AccentSeq(false) end)

            local r = { btn = btn, st = st, rank = rank, rankGrad = rankGrad, name = name, right = right, check = check, sel = selStroke }
            btn.Activated:Connect(function()
                if r.onClick then SafeCall(r.onClick, r.item) end
            end)
            btn.MouseEnter:Connect(function() if not r.selected then Tween(btn, { BackgroundColor3 = Theme.Hover }, 0.1) end end)
            btn.MouseLeave:Connect(function() Tween(btn, { BackgroundColor3 = Theme.Inset }, 0.1) end)
            rows[key] = r
            return r
        end

        function list:SetItems(items)
            items = items or {}
            local seen = {}
            for i, it in ipairs(items) do
                local key = it.Key or it.Name or i
                seen[key] = true
                local r = rows[key] or build(key)
                r.item, r.onClick, r.selected = it, it.OnClick, it.Selected and true or false
                r.btn.LayoutOrder = i
                r.rank.Text = tostring(i)
                local sub = it.Sub and ("  <font color=\"#8a93a8\">" .. tostring(it.Sub) .. "</font>") or ""
                r.name.Text = tostring(it.Name or "?") .. sub
                r.name.Size = UDim2.new(0.6, (r.selected and -31 or -31), 1, 0)
                r.right.Text = tostring(it.Right or "")
                r.right.TextColor3 = r.selected and Theme.Accent or Theme.Green
                r.right.Position = UDim2.new(1, r.selected and -24 or -8, 0, 0)
                r.check.Visible = r.selected
                r.sel.Enabled = r.selected
                r.st.Transparency = r.selected and 1 or 0.5
                r.btn.BackgroundTransparency = r.selected and 0 or 0.25
                r.rankGrad.Enabled = r.selected
                r.rank.BackgroundColor3 = r.selected and Color3.new(1, 1, 1) or Theme.Black
                r.rank.BackgroundTransparency = r.selected and 0 or 0.3
                r.rank.TextColor3 = r.selected and Theme.Black or Theme.TextDim
            end
            for key, r in pairs(rows) do
                if not seen[key] then
                    r.btn:Destroy()
                    rows[key] = nil
                end
            end
            empty.Visible = #items == 0
        end

        empty.Visible = true
        return list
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
    -- Search (top bar): filters groups / rows on every page
    -----------------------------------------------------------------
    local searchHidden = {}
    local searchToken = 0
    function Window:_search(q)
        q = string.lower(tostring(q or "")):gsub("^%s+", ""):gsub("%s+$", "")
        self._query = q
        for inst in pairs(searchHidden) do
            if inst.Parent then inst.Visible = true end
        end
        table.clear(searchHidden)
        if q == "" then return end
        local firstTab, current
        for _, t in ipairs(self.Tabs) do
            local tabHits = 0
            for _, card in ipairs(t.Page:GetChildren()) do
                if card:IsA("GuiObject") and card:GetAttribute("G") then
                    local groupMatch = string.find(card:GetAttribute("Q") or "", q, 1, true) ~= nil
                    local rows, hits = {}, 0
                    for _, d in ipairs(card:GetDescendants()) do
                        local rq = d:GetAttribute("Q")
                        if rq and d ~= card then
                            local m = groupMatch or string.find(rq, q, 1, true) ~= nil
                            rows[#rows + 1] = { d, m }
                            if m then hits += 1 end
                        end
                    end
                    if hits == 0 then
                        if card.Visible then card.Visible = false searchHidden[card] = true end
                    else
                        tabHits += 1
                        for _, r in ipairs(rows) do
                            if not r[2] and r[1].Visible then
                                r[1].Visible = false
                                searchHidden[r[1]] = true
                            end
                        end
                    end
                end
            end
            if t.Page.Visible then current = tabHits end
            if tabHits > 0 and not firstTab then firstTab = t end
        end
        if (current or 0) == 0 and firstTab then firstTab:Select() end
    end
    SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
        searchToken += 1
        local my = searchToken
        task.delay(0.15, function()
            if my == searchToken and not Window._destroyed then Window:_search(SearchInput.Text) end
        end)
    end)

    -----------------------------------------------------------------
    -- Tabs
    -----------------------------------------------------------------
    local function TabSubtitle(tab)
        if tab.Sub and tab.Sub ~= "" then return tab.Sub end
        return Window.Subtitle ~= "" and Window.Subtitle or (Window.Name .. " " .. Window.Version)
    end

    -- Window:CreateTab("Main", "house")  -- second arg = icon name or asset id
    function Window:CreateTab(name, icon)
        local tabIcon = GetIcon(icon)
        local btn = Create("TextButton", {
            LayoutOrder = #self.Tabs + 1,
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = Theme.Inset,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Parent = TabList,
        })
        Corner(btn, 9)
        local btnStroke = Stroke(btn, Color3.new(1, 1, 1), 1)
        btnStroke.Transparency = 1
        Window:_grad(btnStroke, 45)

        local indicator = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(0, 3, 0, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Parent = btn,
        })
        Corner(indicator, UDim.new(1, 0))
        Window:_grad(indicator, 90)

        local iconLbl
        if tabIcon then
            iconLbl = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(16, 16),
                BackgroundTransparency = 1,
                Image = tabIcon,
                ImageColor3 = Theme.TextDim,
                ScaleType = Enum.ScaleType.Fit,
                Parent = btn,
            })
        end
        local label = Create("TextLabel", {
            Position = UDim2.fromOffset(34, 0),
            Size = UDim2.new(1, -38, 1, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = Theme.TextDim,
            Font = FONT_BOLD,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Visible = false,
            Parent = btn,
        })

        local page = Create("ScrollingFrame", {
            Name = name,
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
        ListLayout(page, 7)
        Pad(page, 2, 7, 10, 0)

        -- A tab is also a container (elements can go straight on the page)
        local tab = NewContainer(page, name)
        tab.Name, tab.Page, tab.Button = name, page, btn

        local function paint()
            local on = page.Visible
            if iconLbl then iconLbl.ImageColor3 = on and Theme.Accent or Theme.TextDim end
            label.TextColor3 = on and Theme.Text or Theme.TextDim
        end
        table.insert(Window._hooks, paint)

        tab._relayout = function(full)
            if iconLbl then
                iconLbl.AnchorPoint = full and Vector2.new(0, 0.5) or Vector2.new(0.5, 0.5)
                iconLbl.Position = full and UDim2.new(0, 11, 0.5, 0) or UDim2.fromScale(0.5, 0.5)
            end
            label.Visible = full
            label.Position = UDim2.fromOffset(iconLbl and 34 or 12, 0)
        end

        function tab:Select()
            for _, t in ipairs(Window.Tabs) do
                if t ~= self then
                    t.Page.Visible = false
                    Tween(t.Button, { BackgroundTransparency = 1 }, 0.14)
                    Tween(t._stroke, { Transparency = 1 }, 0.14)
                    Tween(t._indicator, { Size = UDim2.new(0, 3, 0, 0) }, 0.14)
                    if t._paint then t._paint() end
                end
            end
            page.Position = UDim2.fromOffset(0, 10)
            page.Visible = true
            Tween(page, { Position = UDim2.fromOffset(0, 0) }, 0.22)
            Tween(btn, { BackgroundTransparency = 0.45 }, 0.16)
            Tween(btnStroke, { Transparency = 0.5 }, 0.16)
            Tween(indicator, { Size = UDim2.new(0, 3, 0, 16) }, 0.2, Enum.EasingStyle.Back)
            paint()
            TitleLbl.Text = name
            SubLbl.Text = TabSubtitle(self)
            Window._currentTab = self
        end

        -- Group: soft card with a small gradient title
        function tab:CreateGroup(title)
            self._order += 1
            local card = Create("Frame", {
                Name = "Group",
                LayoutOrder = self._order,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Inset,
                BackgroundTransparency = 0.45,
                BorderSizePixel = 0,
                Parent = page,
            })
            card:SetAttribute("G", true)
            card:SetAttribute("Q", string.lower(tostring(title)))
            Corner(card, 11)
            local cs = Stroke(card, Theme.Stroke, 1, 0.45)
            Window:_bind(cs, "Color", "Stroke")
            ListLayout(card, 4)
            Pad(card, 8, 8, 8, 8)
            local head = Create("Frame", {
                LayoutOrder = 0,
                Size = UDim2.new(1, 0, 0, 16),
                BackgroundTransparency = 1,
                Parent = card,
            })
            local pip = Create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 1, 0.5, 0),
                Size = UDim2.fromOffset(3, 10),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = head,
            })
            Corner(pip, UDim.new(1, 0))
            Window:_grad(pip, 90)
            local gTitle = Create("TextLabel", {
                Position = UDim2.fromOffset(10, 0),
                Size = UDim2.new(1, -10, 1, 0),
                BackgroundTransparency = 1,
                Text = string.upper(title),
                TextColor3 = Color3.new(1, 1, 1),
                Font = FONT_BOLD,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = head,
            })
            Window:_grad(gTitle, 0)
            local g = NewContainer(card, name .. "/" .. title)
            g.Card = card
            return g
        end

        tab._stroke, tab._indicator, tab._paint = btnStroke, indicator, paint

        btn.MouseEnter:Connect(function()
            if not page.Visible then Tween(btn, { BackgroundTransparency = 0.7 }, 0.1) end
        end)
        btn.MouseLeave:Connect(function()
            if not page.Visible then Tween(btn, { BackgroundTransparency = 1 }, 0.1) end
        end)
        btn.Activated:Connect(function() tab:Select() end)

        table.insert(self.Tabs, tab)
        tab._relayout(not self._compact)
        if #self.Tabs == 1 then tab:Select() end
        return tab
    end

    -----------------------------------------------------------------
    -- Home tab: welcome, game info, FPS, Discord, "Active now"
    -----------------------------------------------------------------
    function Window:_buildHome()
        local Stats = game:GetService("Stats")
        local tab = self:CreateTab("Home", "house")
        tab.Sub = "your session at a glance"
        local page = tab.Page
        if self._currentTab == tab then SubLbl.Text = TabSubtitle(tab) end

        local order = 0
        local function nextOrder() order += 1 return order end

        local function Card(parent, h, tint)
            local f = Create("Frame", {
                LayoutOrder = parent == page and nextOrder() or 0,
                Size = UDim2.new(1, 0, 0, h),
                BackgroundColor3 = tint or Theme.Inset,
                BackgroundTransparency = 0.4,
                BorderSizePixel = 0,
                Parent = parent,
            })
            Corner(f, 11)
            Stroke(f, Theme.Stroke, 1, 0.45)
            return f
        end

        local function Pill(parent, iconName, text)
            local p = Create("Frame", {
                Size = UDim2.new(0, 0, 0, 18),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = Theme.Black,
                BackgroundTransparency = 0.45,
                BorderSizePixel = 0,
                Parent = parent,
            })
            Corner(p, UDim.new(1, 0))
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 4),
                Parent = p,
            })
            Pad(p, 0, 7, 0, 6)
            local icon = GetIcon(iconName)
            if icon then
                Create("ImageLabel", {
                    LayoutOrder = 1,
                    Size = UDim2.fromOffset(10, 10),
                    BackgroundTransparency = 1,
                    Image = icon,
                    ImageColor3 = Theme.Accent,
                    Parent = p,
                })
            end
            local l = Create("TextLabel", {
                LayoutOrder = 2,
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Text = text,
                TextColor3 = Theme.Text,
                Font = FONT_REG,
                TextSize = 9,
                Parent = p,
            })
            return p, l
        end

        -- Row 1: welcome + FPS -------------------------------------------
        local row1 = Create("Frame", {
            LayoutOrder = nextOrder(),
            Size = UDim2.new(1, 0, 0, 84),
            BackgroundTransparency = 1,
            Parent = page,
        })
        local welcome = Card(row1, 84)
        welcome.Size = UDim2.new(1, -104, 1, 0)
        Window:_grad(Stroke(welcome, Color3.new(1, 1, 1), 1.2), 30)
        Create("TextLabel", {
            Position = UDim2.fromOffset(12, 9),
            Size = UDim2.new(1, -24, 0, 12),
            BackgroundTransparency = 1,
            Text = "Welcome back,",
            TextColor3 = Theme.TextDim,
            Font = FONT_REG,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = welcome,
        })
        local nameLbl = Create("TextLabel", {
            Position = UDim2.fromOffset(12, 21),
            Size = UDim2.new(1, -24, 0, 22),
            BackgroundTransparency = 1,
            Text = LocalPlayer.DisplayName,
            TextColor3 = Color3.new(1, 1, 1),
            Font = FONT_BOLD,
            TextSize = 17,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = welcome,
        })
        Window:_grad(nameLbl, 0)
        local exec = "executor"
        pcall(function() if identifyexecutor then exec = tostring((identifyexecutor())) end end)
        local wPills = Create("Frame", {
            Position = UDim2.fromOffset(12, 52),
            Size = UDim2.new(1, -24, 0, 18),
            BackgroundTransparency = 1,
            Parent = welcome,
        })
        ListLayout(wPills, 5, Enum.FillDirection.Horizontal)
        Pill(wPills, "star", Window.Name .. " " .. Window.Version)
        Pill(wPills, "gauge", exec)

        local fpsCard = Card(row1, 84)
        fpsCard.AnchorPoint = Vector2.new(1, 0)
        fpsCard.Position = UDim2.new(1, 0, 0, 0)
        fpsCard.Size = UDim2.new(0, 96, 1, 0)
        Create("TextLabel", {
            Position = UDim2.fromOffset(10, 6),
            Size = UDim2.new(1, -20, 0, 11),
            BackgroundTransparency = 1,
            Text = "PERFORMANCE",
            TextColor3 = Theme.TextDim,
            Font = FONT_BOLD,
            TextSize = 8,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = fpsCard,
        })
        local fpsNum = Create("TextLabel", {
            Position = UDim2.fromOffset(10, 17),
            Size = UDim2.new(1, -20, 0, 28),
            BackgroundTransparency = 1,
            Text = "60",
            TextColor3 = Theme.Green,
            Font = FONT_BOLD,
            TextSize = 26,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = fpsCard,
        })
        Create("TextLabel", {
            Position = UDim2.fromOffset(10, 44),
            Size = UDim2.new(1, -20, 0, 10),
            BackgroundTransparency = 1,
            Text = "frames per second",
            TextColor3 = Theme.TextDim,
            Font = FONT_REG,
            TextSize = 8,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = fpsCard,
        })
        local bars = Create("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 10, 1, -7),
            Size = UDim2.new(1, -20, 0, 16),
            BackgroundTransparency = 1,
            Parent = fpsCard,
        })
        local HIST = 16
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            Padding = UDim.new(0, 1),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = bars,
        })
        local barFrames, hist = {}, {}
        for i = 1, HIST do
            hist[i] = 60
            local b = Create("Frame", {
                LayoutOrder = i,
                Size = UDim2.new(1 / HIST, -1, 0.5, 0),
                BackgroundColor3 = Theme.Green,
                BackgroundTransparency = 0.2,
                BorderSizePixel = 0,
                Parent = bars,
            })
            Corner(b, 2)
            barFrames[i] = b
        end

        -- Row 2: game info ------------------------------------------------
        local game_ = Card(page, 66)
        local iconImg = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 10, 0.5, 0),
            Size = UDim2.fromOffset(46, 46),
            BackgroundColor3 = Theme.Black,
            BorderSizePixel = 0,
            Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150",
            ScaleType = Enum.ScaleType.Crop,
            Parent = game_,
        })
        Corner(iconImg, 10)
        Window:_grad(Stroke(iconImg, Color3.new(1, 1, 1), 1.2), 45)
        local gameName = Create("TextLabel", {
            Position = UDim2.fromOffset(64, 8),
            Size = UDim2.new(1, -74, 0, 16),
            BackgroundTransparency = 1,
            Text = "Loading...",
            TextColor3 = Theme.Text,
            Font = FONT_BOLD,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = game_,
        })
        task.spawn(function()
            local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
            if ok and info and info.Name and gameName.Parent then
                gameName.Text = info.Name
            elseif gameName.Parent then
                gameName.Text = "Unknown experience"
            end
        end)
        local gPills = Create("Frame", {
            Position = UDim2.fromOffset(64, 28),
            Size = UDim2.new(1, -74, 0, 40),
            BackgroundTransparency = 1,
            Parent = game_,
        })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Wraps = true,
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = gPills,
        })
        local _, playersLbl = Pill(gPills, "users", "-")
        local _, pingLbl = Pill(gPills, "wifi", "-")
        local _, timeLbl = Pill(gPills, "clock", "0s")
        local jobId = tostring(game.JobId)
        local jobShort = #jobId > 10 and (jobId:sub(1, 4) .. "..." .. jobId:sub(-4)) or (jobId ~= "" and jobId or "no job id")
        local jobPill, jobLbl = Pill(gPills, "copy", "Job " .. jobShort)
        local jobHit = Create("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5, Parent = jobPill })
        jobHit.Activated:Connect(function()
            if CopyText(jobId) then
                Window:Notify({ Title = "Job ID", Content = "Copied to the clipboard", Type = "success", Duration = 2 })
            else
                Window:Notify({ Title = "Job ID", Content = "Your executor has no clipboard function", Type = "warning", Duration = 2 })
            end
        end)

        -- Row 3: Discord ----------------------------------------------------
        local dc = Card(page, 58, Color3.fromRGB(34, 38, 74))
        dc.BackgroundTransparency = 0.25
        Window:_grad(Stroke(dc, Color3.new(1, 1, 1), 1.2), 60)
        local dcLogo = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 10, 0.5, 0),
            Size = UDim2.fromOffset(38, 38),
            BackgroundColor3 = Color3.fromRGB(88, 101, 242),
            BorderSizePixel = 0,
            Parent = dc,
        })
        Corner(dcLogo, 11)
        Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(22, 22),
            BackgroundTransparency = 1,
            Image = GetIcon("message-circle") or "",
            ImageColor3 = Color3.new(1, 1, 1),
            Parent = dcLogo,
        })
        local dcCopy = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(86, 26),
            BackgroundColor3 = Color3.fromRGB(88, 101, 242),
            Text = "Copy invite",
            TextColor3 = Color3.new(1, 1, 1),
            Font = FONT_BOLD,
            TextSize = 11,
            AutoButtonColor = false,
            Parent = dc,
        })
        Corner(dcCopy, 8)
        dcCopy.MouseEnter:Connect(function() Tween(dcCopy, { BackgroundColor3 = Color3.fromRGB(110, 122, 255) }, 0.1) end)
        dcCopy.MouseLeave:Connect(function() Tween(dcCopy, { BackgroundColor3 = Color3.fromRGB(88, 101, 242) }, 0.1) end)
        Create("TextLabel", {
            Position = UDim2.fromOffset(56, 9),
            Size = UDim2.new(1, -156, 0, 16),
            BackgroundTransparency = 1,
            Text = "Join the " .. Window.Name .. " Discord",
            TextColor3 = Theme.Text,
            Font = FONT_BOLD,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = dc,
        })
        local invite = tostring(Window.Discord)
        local inviteUrl = invite:find("^http") and invite or ("https://" .. invite)
        local dcSub = Create("TextLabel", {
            Position = UDim2.fromOffset(56, 27),
            Size = UDim2.new(1, -156, 0, 14),
            BackgroundTransparency = 1,
            Text = invite,
            TextColor3 = Theme.TextDim,
            Font = FONT_REG,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = dc,
        })
        local function copyInvite()
            if CopyText(inviteUrl) then
                Window:Notify({ Title = "Discord", Content = invite .. " copied", Type = "success", Duration = 2.5 })
            else
                Window:Notify({ Title = "Discord", Content = "Copy this link: " .. invite, Type = "info", Duration = 4 })
            end
        end
        dcCopy.Activated:Connect(copyInvite)
        discordBtn.Activated:Connect(copyInvite)
        -- Online / member counts (public invite API, wrapped in pcall)
        task.spawn(function()
            local code = invite:match("([%w%-_]+)/*$")
            if not code then return end
            local ok, data = pcall(function()
                local raw = game:HttpGet("https://discord.com/api/v9/invites/" .. code .. "?with_counts=true")
                return HttpService:JSONDecode(raw)
            end)
            if ok and type(data) == "table" and data.approximate_member_count and dcSub.Parent then
                dcSub.Text = string.format("%s online  ·  %s members", tostring(data.approximate_presence_count or "?"), tostring(data.approximate_member_count))
            end
        end)

        -- Row 4: active now -------------------------------------------------
        local active = Card(page, 0)
        active.AutomaticSize = Enum.AutomaticSize.Y
        active.Size = UDim2.new(1, 0, 0, 0)
        ListLayout(active, 5)
        Pad(active, 8, 8, 8, 8)
        local activeHead = Create("Frame", { LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Parent = active })
        Create("TextLabel", {
            Size = UDim2.new(0.5, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "ACTIVE NOW",
            TextColor3 = Theme.TextDim,
            Font = FONT_BOLD,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = activeHead,
        })
        local activeCount = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.new(0.5, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "tap a chip to turn it off",
            TextColor3 = Theme.TextDim,
            Font = FONT_REG,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = activeHead,
        })
        local chipFlow = Create("Frame", {
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = active,
        })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Wraps = true,
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = chipFlow,
        })
        local noneLbl = Create("TextLabel", {
            LayoutOrder = 0,
            Size = UDim2.new(1, 0, 0, 18),
            BackgroundTransparency = 1,
            Text = "Nothing enabled yet",
            TextColor3 = Theme.TextDim,
            Font = FONT_REG,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = chipFlow,
        })
        local chipFrames = {}
        local refreshQueued = false
        local function refreshActive()
            refreshQueued = false
            for _, c in ipairs(chipFrames) do c:Destroy() end
            table.clear(chipFrames)
            local n, seen = 0, {}
            for _, t in ipairs(Window.Toggles) do
                if t.Row and t.Row.Parent and t:Get() and not seen[t] then
                    seen[t] = true
                    n += 1
                    if n > 60 then break end
                    local chip = Create("TextButton", {
                        LayoutOrder = n,
                        Size = UDim2.new(0, 0, 0, 22),
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundColor3 = Theme.Accent,
                        BackgroundTransparency = 0.8,
                        Text = "",
                        AutoButtonColor = false,
                        Parent = chipFlow,
                    })
                    Corner(chip, UDim.new(1, 0))
                    Stroke(chip, Theme.Accent, 1, 0.35)
                    local dot = Create("Frame", {
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 8, 0.5, 0),
                        Size = UDim2.fromOffset(6, 6),
                        BackgroundColor3 = Theme.Green,
                        BorderSizePixel = 0,
                        Parent = chip,
                    })
                    Corner(dot, UDim.new(1, 0))
                    Create("TextLabel", {
                        Position = UDim2.fromOffset(20, 0),
                        Size = UDim2.new(0, 0, 1, 0),
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        Text = tostring(t.Name),
                        TextColor3 = Theme.Text,
                        Font = FONT_BOLD,
                        TextSize = 10,
                        Parent = chip,
                    })
                    Pad(chip, 0, 9, 0, 0)
                    chip.Activated:Connect(function() t:Set(false) end)
                    chipFrames[#chipFrames + 1] = chip
                end
            end
            noneLbl.Visible = n == 0
            activeCount.Text = n == 0 and "" or (n .. " on  ·  tap a chip to turn it off")
        end
        table.insert(Window._toggleListeners, function()
            if refreshQueued then return end
            refreshQueued = true
            task.delay(0.12, function()
                if not Window._destroyed then refreshActive() end
            end)
        end)
        -- Toggles are created after Home: refresh once the UI had time to load
        task.delay(1, refreshActive)
        tab.Page:GetPropertyChangedSignal("Visible"):Connect(function()
            if page.Visible then refreshActive() end
        end)

        -- Live stats (only while the Home page is on screen)
        local frames, acc, statAcc = 0, 0, 0
        Window:_connect(RunService.RenderStepped, function(dt)
            if not (Main.Visible and page.Visible) then return end
            frames += 1
            acc += dt
            statAcc += dt
            if acc >= 0.5 then
                local fps = math.floor(frames / acc + 0.5)
                frames, acc = 0, 0
                fpsNum.Text = tostring(fps)
                local col = fps >= 50 and Theme.Green or (fps >= 30 and Color3.fromRGB(240, 190, 80) or Theme.Red)
                fpsNum.TextColor3 = col
                table.remove(hist, 1)
                hist[#hist + 1] = fps
                for i, b in ipairs(barFrames) do
                    local f = hist[i]
                    b.Size = UDim2.new(1 / HIST, -1, math.clamp(f / 90, 0.08, 1), 0)
                    b.BackgroundColor3 = f >= 50 and Theme.Green or (f >= 30 and Color3.fromRGB(240, 190, 80) or Theme.Red)
                end
            end
            if statAcc >= 1 then
                statAcc = 0
                playersLbl.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
                local ping
                pcall(function() ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
                if not ping then pcall(function() ping = LocalPlayer:GetNetworkPing() * 1000 end) end
                pingLbl.Text = ping and (math.floor(ping + 0.5) .. " ms") or "- ms"
                timeLbl.Text = FmtTime(os.clock() - Window._startTime)
            end
        end)
        return tab
    end

    -----------------------------------------------------------------
    -- Panel scale (floats + steal bar)
    -----------------------------------------------------------------
    function Window:_panelScaleFor(name)
        local v = tonumber(self._saved["ui/panelscale/" .. tostring(name)])
        if type(self.Flags["ui/panelscale/" .. tostring(name)]) == "number" then
            v = self.Flags["ui/panelscale/" .. tostring(name)]
        end
        return math.clamp(v or self._panelScale, 0.5, 1.5)
    end

    -- target = "All" (default) or a panel name
    function Window:SetPanelScale(s, silent, target)
        s = math.clamp(tonumber(s) or 1, 0.5, 1.5)
        target = target or "All"
        if target == "All" then
            self._panelScale = s
            self:_set("ui/panelscale", s)
            for _, f in ipairs(self.Floats) do
                if f.Name then
                    self.Flags["ui/panelscale/" .. f.Name] = nil
                    self._saved["ui/panelscale/" .. f.Name] = nil
                end
            end
        else
            self:_set("ui/panelscale/" .. target, s)
        end
        for _, f in ipairs(self.Floats) do
            if f.ApplyScale and (target == "All" or f.Name == target) then f:ApplyScale() end
        end
    end

    function Window:ResetLayout()
        for _, f in ipairs(self.Floats) do
            if f.ResetPosition then pcall(function() f:ResetPosition() end) end
        end
        self._panelScale = 1
        self:_set("ui/panelscale", 1)
        for _, f in ipairs(self.Floats) do
            if f.Name then
                self.Flags["ui/panelscale/" .. f.Name] = nil
                self._saved["ui/panelscale/" .. f.Name] = nil
            end
            if f.ApplyScale then f:ApplyScale() end
        end
        Main.Position = UDim2.new(0.5, 0, 0.5, 0)
        Window:_set("pos/main", { 0, 0 })
        local lv = LV()
        Mini.Position = UDim2.fromOffset(math.max(lv.X - 56, 8), 52)
        Window:_set("pos/mini", { Mini.Position.X.Offset, Mini.Position.Y.Offset })
        self:SetScale(1)
        if self._scaleSlider then self._scaleSlider:Set(100, true) end
        if self._panelScaleSlider then self._panelScaleSlider:Set(1, true) end
        self:Notify({ Title = "Layout", Content = "Layout reset", Type = "success", Duration = 2 })
    end

    -----------------------------------------------------------------
    -- Settings tab
    -----------------------------------------------------------------
    function Window:BuildSettings()
        local tab = self:CreateTab("Settings", "settings")
        local g = tab:CreateGroup("Interface")

        self._scaleSlider = g:CreateSlider({
            Name = "GUI Size",
            Min = MIN_GUI * 100, Max = MAX_GUI * 100, Increment = 5, Suffix = "%",
            Default = self._guiSize * 100,
            Flag = "ui/guisize/_slider",
            Callback = function(v) self:SetScale(v / 100, true) end,
        })

        -- Panels Scale: pick "All" or one panel, then move the slider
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
            Min = 0.5, Max = 1.5, Increment = 0.05,
            Default = self._panelScale,
            Flag = "ui/panelscale/_slider",
            Callback = function(v) self:SetPanelScale(v, true, self._panelTarget) end,
        })
        panelSel:Set("All", true)
        self._panelScaleSlider:Set(self._panelScale, true)

        self._transpSlider = g:CreateSlider({
            Name = "Transparency",
            Min = 0, Max = 90, Increment = 5, Suffix = "%",
            Default = self._alpha * 100,
            Flag = "ui/alpha/_slider",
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
                if not ready then return end
                if name ~= "Custom" and name ~= self._accentName then
                    self:SetTheme(name)
                    if picker1 then picker1:SetColor(Theme.Accent, true) end
                    if picker2 then picker2:SetColor(Theme.Accent2, true) end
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
                self:SetAccentColors(c, nil)
                if themeSel then themeSel:Set("Custom", true) end
            end,
        })
        picker2 = g:CreateColorPicker({
            Name = "Color 2", Default = Theme.Accent2, Swatches = sw2, Flag = "ui/pick2",
            Callback = function(c)
                self:SetAccentColors(nil, c)
                themeSel:Set("Custom", true)
            end,
        })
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
                hint:Set("Right click a toggle or button to bind a key. Drag a panel header to move it.")
            end
        end
        openEntry.Render = renderOpen
        function openEntry:Set(k)
            k = k or Enum.KeyCode.RightControl
            win.ToggleKey = k
            win:_set("ui/togglekey", k.Name)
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

    -----------------------------------------------------------------
    -- Floating panels: slim card, header drag, collapse, scrollable body
    --   local p = Window:CreateFloat("Priority List", { Width = 200, Position = UDim2.fromOffset(x, y),
    --                                                   Icon = "list-ordered", Visible = false })
    -----------------------------------------------------------------
    local zTop = 10
    function Window:CreateFloat(title, o)
        o = o or {}
        local width = math.clamp(tonumber(o.Width) or 170, 130, 300)
        if width > 230 then width = math.floor(width * 0.8) end
        local HEAD_H = 26
        local visible = o.Visible ~= false
        local locked = self._saved["lock/float/" .. title] == true
        local collapsed = self._saved["min/float/" .. title] == true

        -- Default spot: columns along the top (clear of joystick and jump button)
        local defX, defY
        if o.Position then
            defX, defY = o.Position.X.Offset, o.Position.Y.Offset
        else
            local lv = LV()
            local slot = width + 8
            local cols = math.max(1, math.floor((lv.X - 16) / slot))
            local k = #self.Floats
            defX = 8 + (k % cols) * slot
            defY = 46 + math.floor(k / cols) * 34
        end
        local px, py = defX, defY
        do
            local sp = self._saved["pos/float/" .. title]
            if type(sp) == "table" and tonumber(sp[1]) and tonumber(sp[2]) then px, py = sp[1], sp[2] end
        end

        local frame = Create("Frame", {
            Name = "Float_" .. title,
            Position = UDim2.fromOffset(px, py),
            Size = UDim2.fromOffset(width, HEAD_H),
            BackgroundColor3 = Theme.BgPanel,
            BackgroundTransparency = 0.08 + self._alpha * 0.5,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Visible = visible,
            ZIndex = zTop,
            Parent = Stage,
        })
        Corner(frame, 11)
        local pscale = Create("UIScale", { Parent = frame })
        Window:_grad(Stroke(frame, Color3.new(1, 1, 1), 1.1), 45)

        local header = Create("Frame", {
            Name = "Header",
            Size = UDim2.new(1, 0, 0, HEAD_H),
            BackgroundTransparency = 1,
            Parent = frame,
        })
        local hx = 8
        local iconImg
        local iconAsset = GetIcon(o.Icon)
        if iconAsset then
            iconImg = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 8, 0.5, 0),
                Size = UDim2.fromOffset(13, 13),
                BackgroundTransparency = 1,
                Image = iconAsset,
                ImageColor3 = typeof(o.Accent) == "Color3" and o.Accent or Theme.Accent,
                Parent = header,
            })
            hx = 26
        else
            local pip = Create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 8, 0.5, 0),
                Size = UDim2.fromOffset(3, 11),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = header,
            })
            Corner(pip, UDim.new(1, 0))
            Window:_grad(pip, 90)
            hx = 17
        end
        if iconImg and typeof(o.Accent) ~= "Color3" then Window:_bind(iconImg, "ImageColor3", "Accent") end

        local function HBtn(iconName, fallback, xOff)
            local b = Create("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, xOff, 0.5, 0),
                Size = UDim2.fromOffset(20, 20),
                BackgroundColor3 = Theme.Inset,
                BackgroundTransparency = 1,
                Text = GetIcon(iconName) and "" or fallback,
                TextColor3 = Theme.TextDim,
                Font = FONT_BOLD,
                TextSize = 12,
                AutoButtonColor = false,
                ZIndex = 4,
                Parent = header,
            })
            Corner(b, 6)
            local img
            if GetIcon(iconName) then
                img = Create("ImageLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(11, 11),
                    BackgroundTransparency = 1,
                    Image = GetIcon(iconName),
                    ImageColor3 = Theme.TextDim,
                    ZIndex = 5,
                    Parent = b,
                })
            end
            b.MouseEnter:Connect(function()
                Tween(b, { BackgroundTransparency = 0.3 }, 0.1)
                if img then Tween(img, { ImageColor3 = Theme.Text }, 0.1) end
            end)
            b.MouseLeave:Connect(function()
                Tween(b, { BackgroundTransparency = 1 }, 0.1)
                if img then Tween(img, { ImageColor3 = Theme.TextDim }, 0.1) end
            end)
            return b, img
        end
        local closeB = HBtn("x", "x", -4)
        local collB, collImg = HBtn("chevron-down", "v", -26)

        local fTitle = Create("TextLabel", {
            Position = UDim2.fromOffset(hx, 0),
            Size = UDim2.new(1, -(hx + 52), 1, 0),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Theme.Text,
            Font = FONT_BOLD,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = header,
        })
        local badge = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -50, 0.5, 0),
            Size = UDim2.new(0, 0, 0, 14),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.75,
            Text = "",
            TextColor3 = Theme.Text,
            Font = FONT_BOLD,
            TextSize = 9,
            Visible = false,
            Parent = header,
        })
        Corner(badge, UDim.new(1, 0))
        Pad(badge, 0, 6, 0, 6)
        Window:_bind(badge, "BackgroundColor3", "Accent")

        local divider = Create("Frame", {
            Position = UDim2.fromOffset(8, HEAD_H - 1),
            Size = UDim2.new(1, -16, 0, 1),
            BackgroundColor3 = Theme.Stroke,
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            Parent = frame,
        })
        Window:_bind(divider, "BackgroundColor3", "Stroke")

        local body = Create("ScrollingFrame", {
            Name = "Body",
            Position = UDim2.fromOffset(0, HEAD_H),
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ElasticBehavior = Enum.ElasticBehavior.Never,
            Parent = frame,
        })
        Window:_bind(body, "ScrollBarImageColor3", "Accent")
        local layout = ListLayout(body, 4)
        Pad(body, 5, 7, 6, 6)

        local float = setmetatable({
            Body = body, Prefix = "float/" .. title, _order = 0,
            Name = title, Frame = frame, UIScale = pscale, Scale = 1,
            DefaultPos = UDim2.fromOffset(defX, defY),
        }, Container)

        -- Height follows the content (up to 60% of the screen), then it scrolls
        local bodyH = 0
        local function targetBody()
            if collapsed then return 0 end
            local content = layout.AbsoluteContentSize.Y / AncScale(body) + 11
            local maxH = math.max(LV().Y * 0.6 / math.max(float.Scale, 0.01) - HEAD_H, 70)
            return math.min(content, maxH)
        end
        local function fit(animate)
            local h = targetBody()
            if math.abs(h - bodyH) < 0.5 and not animate then return end
            bodyH = h
            local sz = UDim2.fromOffset(width, HEAD_H + h)
            body.Visible = h > 0 or not collapsed
            if animate then
                Tween(frame, { Size = sz }, 0.18)
                Tween(body, { Size = UDim2.new(1, 0, 0, h) }, 0.18)
            else
                frame.Size = sz
                body.Size = UDim2.new(1, 0, 0, h)
            end
            divider.Visible = h > 0
        end
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() fit(false) end)

        local function clampPos()
            local lv = LV()
            local w = width * float.Scale
            px = math.clamp(px, 4 - w + 60, math.max(lv.X - 60, 4))
            py = math.clamp(py, 0, math.max(lv.Y - 30, 0))
            frame.Position = UDim2.fromOffset(px, py)
        end
        clampPos()

        local function toFront()
            zTop += 1
            frame.ZIndex = zTop
        end

        function float:ApplyScale()
            self.Scale = Window:_panelScaleFor(title)
            pscale.Scale = self.Scale
            clampPos()
            fit(false)
        end
        function float:ResetPosition()
            px, py = defX, defY
            clampPos()
            Window:_set("pos/float/" .. title, { px, py })
            collapsed = false
            Window:_set("min/float/" .. title, false)
            if collImg then collImg.Rotation = 0 end
            fit(true)
        end

        local function setCollapsed(c, instant)
            collapsed = c
            Window:_set("min/float/" .. title, c)
            if collImg then Tween(collImg, { Rotation = c and -90 or 0 }, 0.16) end
            fit(not instant)
        end

        function float:SetVisible(v)
            visible = v and true or false
            if visible then
                frame.Visible = true
                toFront()
                pscale.Scale = float.Scale * 0.94
                Tween(pscale, { Scale = float.Scale }, 0.2, Enum.EasingStyle.Back)
                task.defer(function() fit(false) end)
            else
                Tween(pscale, { Scale = float.Scale * 0.95 }, 0.1)
                task.delay(0.11, function()
                    if not visible then frame.Visible = false end
                end)
            end
        end
        function float:GetVisible() return visible end
        function float:Toggle() self:SetVisible(not visible) end
        function float:SetCollapsed(c) setCollapsed(c == true) end
        function float:GetCollapsed() return collapsed end
        function float:SetLocked(l)
            locked = l == true
            Window:_set("lock/float/" .. title, locked)
        end
        function float:GetLocked() return locked end
        function float:SetTitle(t) fTitle.Text = tostring(t) end
        function float:SetSubtitle(t) self.Subtitle = tostring(t or "") end
        function float:SetBadge(t)
            local txt = t ~= nil and tostring(t) or ""
            badge.Text = txt
            badge.Visible = txt ~= ""
        end
        function float:SetAccent(c)
            o.Accent = typeof(c) == "Color3" and c or nil
            if iconImg then iconImg.ImageColor3 = o.Accent or Theme.Accent end
        end

        collB.Activated:Connect(function() setCollapsed(not collapsed) end)
        closeB.Activated:Connect(function()
            float:SetVisible(false)
            if float.OnClose then SafeCall(float.OnClose) end
        end)
        -- Double tap the title to collapse
        local lastTap = 0
        fTitle.InputBegan:Connect(function(input)
            if not IsPress(input) then return end
            local now = os.clock()
            if now - lastTap < 0.3 then
                setCollapsed(not collapsed)
                lastTap = 0
            else
                lastTap = now
            end
        end)
        frame.InputBegan:Connect(function(input)
            if IsPress(input) then toFront() end
        end)

        -- Drag by the header (touch + mouse), position saved
        TrackDrag(header, function()
            if locked then return false end
            toFront()
            return { x = px, y = py }
        end, function(d, ctx)
            local s = EffScale()
            px, py = ctx.x + d.X / s, ctx.y + d.Y / s
            clampPos()
        end, function()
            Window:_set("pos/float/" .. title, { px, py })
        end)

        table.insert(self._onResize, function() clampPos() fit(false) end)
        table.insert(self.Floats, float)
        float:ApplyScale()
        if collapsed then
            if collImg then collImg.Rotation = -90 end
            fit(false)
        end
        task.defer(function() fit(false) end)
        return float
    end

    -----------------------------------------------------------------
    -- Steal bar: thin pill with target, percentage and a gradient fill.
    -- Only on screen while something is happening (AutoHide = false keeps it).
    --   local bar = Window:CreateStealBar({ Title = "Steal Nearest" })
    --   bar:SetVisible(true)             -- armed: shows itself when active
    --   bar:SetProgress(0.5, 0.65)       -- 0..1
    --   bar:SetTarget("Name")  bar:SetTitle("Mode")
    --   bar:SetState("idle" | "active" | "done" | "fail")
    --   bar:Complete()  bar:PlayDemo(1.3)  bar:StopDemo()  bar:Preview(6)
    -----------------------------------------------------------------
    function Window:CreateStealBar(o)
        o = o or {}
        local BAR_H = 24
        local w0 = math.clamp(tonumber(o.Width) or 220, 170, 240)
        local lv0 = LV()
        local dx, dy = lv0.X / 2 - w0 / 2, 46
        local px, py = dx, dy
        do
            local sp = self._saved["pos/StealBar"]
            if type(sp) == "table" and tonumber(sp[1]) and tonumber(sp[2]) then px, py = sp[1], sp[2] end
        end

        local holder = Create("Frame", {
            Name = "StealBar",
            Position = UDim2.fromOffset(px, py),
            Size = UDim2.fromOffset(w0, BAR_H),
            BackgroundColor3 = Theme.BgPanel,
            BackgroundTransparency = 0.1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Visible = false,
            ZIndex = 8,
            Parent = Stage,
        })
        Corner(holder, UDim.new(1, 0))
        local hscale = Create("UIScale", { Parent = holder })
        Window:_grad(Stroke(holder, Color3.new(1, 1, 1), 1.1), 45)

        local fill = Create("Frame", {
            Size = UDim2.fromScale(0, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 2,
            Parent = holder,
        })
        local fillGrad = Create("UIGradient", { Color = AccentSeq(false), Parent = fill })
        local shimmer = Create("Frame", {
            Size = UDim2.new(0, 28, 1, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.7,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 3,
            Parent = fill,
        })
        Create("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
            }),
            Parent = shimmer,
        })

        local dot = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 9, 0.5, 0),
            Size = UDim2.fromOffset(7, 7),
            BackgroundColor3 = Theme.TextDim,
            BorderSizePixel = 0,
            ZIndex = 5,
            Parent = holder,
        })
        Corner(dot, UDim.new(1, 0))
        local text = Create("TextLabel", {
            Position = UDim2.fromOffset(22, 0),
            Size = UDim2.new(1, -66, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            RichText = true,
            TextColor3 = Theme.Text,
            Font = FONT_BOLD,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 5,
            Parent = holder,
        })
        local pct = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -10, 0, 0),
            Size = UDim2.fromOffset(40, BAR_H),
            BackgroundTransparency = 1,
            Text = "0%",
            TextColor3 = Theme.Text,
            Font = FONT_BOLD,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 5,
            Parent = holder,
        })

        local bar = {
            Frame = holder, UIScale = hscale, Name = "Steal Bar", Scale = 1, IsStealBar = true,
            DefaultPos = UDim2.fromOffset(dx, dy),
        }
        local armed, state, progress = false, "idle", 0
        local titleStr, targetStr = o.Title or "", ""
        local demoToken, showToken = 0, 0
        local showing = false
        local doneText

        local function stateColor()
            return (state == "active" and Theme.Accent) or (state == "done" and Theme.Green)
                or (state == "fail" and Theme.Red) or Theme.TextDim
        end
        local function paintFill()
            if state == "done" then
                fillGrad.Color = ColorSequence.new(Theme.Green, Theme.Green:Lerp(Color3.new(1, 1, 1), 0.25))
            elseif state == "fail" then
                fillGrad.Color = ColorSequence.new(Theme.Red, Theme.Red:Lerp(Color3.new(1, 1, 1), 0.2))
            else
                fillGrad.Color = AccentSeq(false)
            end
            dot.BackgroundColor3 = stateColor()
        end
        table.insert(Window._hooks, paintFill)

        local function paintText()
            if doneText then
                text.Text = doneText
                return
            end
            local main = targetStr ~= "" and targetStr or titleStr
            if targetStr ~= "" and titleStr ~= "" then
                text.Text = "<font color=\"#8a93a8\">" .. titleStr .. "</font>  " .. targetStr
            else
                text.Text = main
            end
        end

        local function wantShown()
            if o.AutoHide == false then return armed end
            return armed and (state ~= "idle" or progress > 0.001 or demoToken > 0)
        end
        local function refreshShow()
            local want = wantShown()
            showToken += 1
            local my = showToken
            if want and not showing then
                showing = true
                holder.Visible = true
                hscale.Scale = bar.Scale * 0.9
                Tween(hscale, { Scale = bar.Scale }, 0.22, Enum.EasingStyle.Back)
            elseif not want and showing then
                -- short delay so a finished steal stays readable
                task.delay(1.2, function()
                    if my == showToken and showing and not wantShown() then
                        showing = false
                        Tween(hscale, { Scale = bar.Scale * 0.9 }, 0.12)
                        task.delay(0.13, function()
                            if not showing then holder.Visible = false end
                        end)
                    end
                end)
            end
        end

        function bar:SetProgress(p, _secs)
            p = math.clamp(p or 0, 0, 1)
            if math.abs(p - progress) < 0.002 then return end
            progress = p
            fill.Size = UDim2.fromScale(p, 1)
            pct.Text = math.floor(p * 100 + 0.5) .. "%"
            refreshShow()
        end
        function bar:SetTitle(t)
            t = tostring(t or "")
            if t == titleStr then return end
            titleStr = t
            paintText()
        end
        function bar:SetTarget(t)
            t = tostring(t or "")
            if t == targetStr then return end
            targetStr = t
            paintText()
        end
        -- idle = gray, active = accent, done = green, fail = red
        function bar:SetState(s)
            if s == state then return end
            state = s
            paintFill()
            shimmer.Visible = s == "active"
            refreshShow()
        end
        function bar:Complete(txt)
            doneText = txt or "STOLEN!"
            self:SetState("done")
            self:SetProgress(1)
            paintText()
            Tween(hscale, { Scale = bar.Scale * 1.06 }, 0.1)
            task.delay(0.12, function() Tween(hscale, { Scale = bar.Scale }, 0.2, Enum.EasingStyle.Back) end)
            task.delay(1, function()
                doneText = nil
                paintText()
            end)
        end
        function bar:SetVisible(v)
            armed = v and true or false
            refreshShow()
        end
        function bar:GetVisible() return armed end

        function bar:PlayDemo(len)
            len = len or 1.3
            demoToken += 1
            local my = demoToken
            armed = true
            refreshShow()
            task.spawn(function()
                local names = { "Target 1", "Target 2", "Target 3" }
                local n = 0
                while demoToken == my and holder.Parent do
                    n += 1
                    self:SetTarget(names[(n - 1) % #names + 1])
                    self:SetState("active")
                    local t = 0
                    while t < len and demoToken == my do
                        t += RunService.RenderStepped:Wait()
                        self:SetProgress(t / len)
                    end
                    if demoToken ~= my then break end
                    self:Complete()
                    task.wait(1.1)
                    self:SetState("idle")
                    self:SetProgress(0)
                    task.wait(0.3)
                end
            end)
        end
        function bar:StopDemo()
            demoToken = 0
            self:SetState("idle")
            self:SetProgress(0)
            self:SetTarget("")
            refreshShow()
        end
        -- Show the bar for a few seconds so it can be moved
        function bar:Preview(secs)
            local was = armed
            self:PlayDemo(1.3)
            task.delay(secs or 6, function()
                if demoToken > 0 then
                    self:StopDemo()
                    armed = was
                    refreshShow()
                end
            end)
        end

        local function clampPos()
            local lv = LV()
            local w = w0 * bar.Scale
            px = math.clamp(px, 4 - w + 60, math.max(lv.X - 60, 4))
            py = math.clamp(py, 0, math.max(lv.Y - 30, 0))
            holder.Position = UDim2.fromOffset(px, py)
        end
        function bar:ApplyScale()
            self.Scale = Window:_panelScaleFor("Steal Bar")
            hscale.Scale = self.Scale
            clampPos()
        end
        function bar:ResetPosition()
            px, py = dx, dy
            clampPos()
            Window:_set("pos/StealBar", { px, py })
        end

        TrackDrag(holder, function()
            return { x = px, y = py }
        end, function(d, ctx)
            local s = EffScale()
            px, py = ctx.x + d.X / s, ctx.y + d.Y / s
            clampPos()
        end, function()
            Window:_set("pos/StealBar", { px, py })
        end)

        -- Shimmer through the fill while active
        local acc = 0
        Window:_connect(RunService.RenderStepped, function(dt)
            if not (holder.Visible and state == "active") then return end
            acc += dt
            local w = fill.AbsoluteSize.X / math.max(AncScale(fill), 0.01)
            shimmer.Position = UDim2.fromOffset(((acc * 0.9) % 1.4 - 0.2) * math.max(w, 28) - 14, 0)
            dot.BackgroundTransparency = 0.5 - 0.5 * math.cos(acc * 8)
        end)

        table.insert(self._onResize, clampPos)
        table.insert(self.Floats, bar)
        bar:ApplyScale()
        bar:SetProgress(0)
        paintFill()
        paintText()
        if o.Visible then bar:SetVisible(true) end
        return bar
    end

    -----------------------------------------------------------------
    -- Notifications (compact toasts, stacked, auto close)
    --   Window:Notify({ Title, Content, Type = "info|success|warning|error|loading",
    --                   Duration = 4, Icon, Buttons = { { Text, Callback } }, Stack, SoundId })
    -----------------------------------------------------------------
    local NOTIF_W = 232
    local NotifyTypes = {
        info    = { icon = "info", color = function() return Theme.Accent end },
        success = { icon = "circle-check", color = function() return Theme.Green end },
        warning = { icon = "triangle-alert", color = function() return Color3.fromRGB(240, 190, 80) end },
        error   = { icon = "circle-x", color = function() return Theme.Red end },
        loading = { icon = "loader", color = function() return Theme.Accent end },
    }
    local NotifyHolder
    local ActiveNotifs = {}

    local function EnsureNotifyHolder()
        if NotifyHolder and NotifyHolder.Parent then return NotifyHolder end
        local pos = tostring(opts.NotifyPosition or "BottomRight")
        local right = pos:find("Right") ~= nil
        local center = pos:find("Center") ~= nil
        local bottom = pos:find("Bottom") ~= nil
        local ax = center and 0.5 or (right and 1 or 0)
        local margin = 10
        local yOff = bottom and -(TOUCH and 76 or 14) or (TOUCH and 46 or 14)
        NotifyHolder = Create("Frame", {
            Name = "Notifications",
            AnchorPoint = Vector2.new(ax, bottom and 1 or 0),
            Position = UDim2.new(ax, center and 0 or (right and -margin or margin), bottom and 1 or 0, yOff),
            Size = UDim2.fromOffset(NOTIF_W, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 100,
            Parent = Stage,
        })
        Create("UIListLayout", {
            Padding = UDim.new(0, 5),
            SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = right and Enum.HorizontalAlignment.Right or (center and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left),
            VerticalAlignment = bottom and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top,
            Parent = NotifyHolder,
        })
        NotifyHolder:SetAttribute("Bottom", bottom)
        return NotifyHolder
    end

    local notifOrder = 0
    function Window:Notify(n)
        n = n or {}
        if self._destroyed then return end
        local typeName = NotifyTypes[n.Type or "info"] and (n.Type or "info") or "info"
        local def = NotifyTypes[typeName]
        local title = tostring(n.Title or Window.Name)
        local content = tostring(n.Content or "")
        local buttons = n.Buttons or {}
        local duration = n.Duration or (typeName == "loading" and 0 or 4)
        local holderF = EnsureNotifyHolder()
        local bottom = holderF:GetAttribute("Bottom")

        -- The same notification already on screen: bump its counter
        local key = typeName .. "|" .. title .. "|" .. content
        if n.Stack ~= false and #buttons == 0 then
            for _, h in ipairs(ActiveNotifs) do
                if h.Key == key and not h.Closed then
                    h:_bump()
                    return h
                end
            end
        end

        -- Keep at most 5 toasts
        while #ActiveNotifs >= 5 do
            local oldest = table.remove(ActiveNotifs, 1)
            if oldest and not oldest.Closed then oldest:Close() end
        end

        notifOrder += 1
        local color = def.color()
        local card = Create("CanvasGroup", {
            LayoutOrder = bottom and -notifOrder or notifOrder,
            Size = UDim2.new(0, NOTIF_W, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.BgPanel,
            BackgroundTransparency = 0.06,
            BorderSizePixel = 0,
            GroupTransparency = 1,
            Parent = holderF,
        })
        Corner(card, 10)
        local cardScale = Create("UIScale", { Scale = 0.92, Parent = card })
        local cardStroke = Stroke(card, color, 1, 0.35)
        ListLayout(card, 3)
        Pad(card, 8, 10, 9, 10)

        local head = Create("Frame", { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Parent = card })
        local iconAsset = GetIcon(n.Icon) or GetIcon(def.icon)
        local icon
        if iconAsset then
            icon = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                BackgroundTransparency = 1,
                Image = iconAsset,
                ImageColor3 = color,
                Parent = head,
            })
        end
        local titleLbl = Create("TextLabel", {
            Position = UDim2.fromOffset(icon and 20 or 0, 0),
            Size = UDim2.new(1, -(icon and 52 or 32), 1, 0),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Theme.Text,
            Font = FONT_BOLD,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = head,
        })
        local counter = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(28, 14),
            BackgroundTransparency = 1,
            Text = "",
            TextColor3 = color,
            Font = FONT_BOLD,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = head,
        })
        if content ~= "" then
            Create("TextLabel", {
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = content,
                TextColor3 = Theme.TextDim,
                Font = FONT_REG,
                TextSize = 10,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                Parent = card,
            })
        end

        local handle = { Key = key, Closed = false, Count = 1 }

        if #buttons > 0 then
            local row = Create("Frame", { LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Parent = card })
            ListLayout(row, 5, Enum.FillDirection.Horizontal)
            for _, b in ipairs(buttons) do
                local btn = Create("TextButton", {
                    Size = UDim2.new(0, 0, 1, 0),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = color,
                    BackgroundTransparency = 0.8,
                    Text = tostring(b.Text or b.Name or "OK"),
                    TextColor3 = Theme.Text,
                    Font = FONT_BOLD,
                    TextSize = 10,
                    AutoButtonColor = false,
                    Parent = row,
                })
                Corner(btn, 6)
                Pad(btn, 0, 10, 0, 10)
                btn.Activated:Connect(function()
                    SafeCall(b.Callback)
                    handle:Close()
                end)
            end
        end

        -- Time bar
        local timeBar
        if duration > 0 then
            timeBar = Create("Frame", {
                LayoutOrder = 4,
                Size = UDim2.new(1, 0, 0, 2),
                BackgroundColor3 = color,
                BackgroundTransparency = 0.3,
                BorderSizePixel = 0,
                Parent = card,
            })
            Corner(timeBar, UDim.new(1, 0))
        end

        function handle:_bump()
            self.Count += 1
            counter.Text = "x" .. self.Count
            if timeBar then
                timeBar.Size = UDim2.new(1, 0, 0, 2)
                Tween(timeBar, { Size = UDim2.new(0, 0, 0, 2) }, duration, Enum.EasingStyle.Linear)
            end
            self._deadline = os.clock() + duration
        end
        function handle:Close()
            if self.Closed then return end
            self.Closed = true
            local i = table.find(ActiveNotifs, self)
            if i then table.remove(ActiveNotifs, i) end
            Tween(card, { GroupTransparency = 1 }, 0.16)
            Tween(cardScale, { Scale = 0.92 }, 0.16)
            task.delay(0.18, function() card:Destroy() end)
        end
        function handle:SetContent(t) end

        table.insert(ActiveNotifs, handle)
        Tween(card, { GroupTransparency = 0 }, 0.2)
        Tween(cardScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)

        if duration > 0 then
            handle._deadline = os.clock() + duration
            Tween(timeBar, { Size = UDim2.new(0, 0, 0, 2) }, duration, Enum.EasingStyle.Linear)
            task.spawn(function()
                while not handle.Closed and card.Parent do
                    if os.clock() >= handle._deadline then break end
                    task.wait(0.1)
                end
                handle:Close()
            end)
        elseif typeName == "loading" and icon then
            task.spawn(function()
                while not handle.Closed and icon.Parent do
                    icon.Rotation = (icon.Rotation + 12) % 360
                    RunService.RenderStepped:Wait()
                end
            end)
        end

        if n.ClickToClose ~= false and #buttons == 0 then
            local hit = Create("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 20, Parent = card })
            hit.Activated:Connect(function() handle:Close() end)
        end
        if n.SoundId then
            pcall(function()
                local snd = Create("Sound", { SoundId = tostring(n.SoundId), Volume = tonumber(n.Volume) or 0.5, Parent = Gui })
                snd:Play()
                snd.Ended:Connect(function() snd:Destroy() end)
                task.delay(5, function() if snd.Parent then snd:Destroy() end end)
            end)
        end
        return handle
    end

    function Window:ClearNotifications()
        for i = #ActiveNotifs, 1, -1 do
            local h = ActiveNotifs[i]
            if h and not h.Closed then h:Close() end
        end
    end

    -----------------------------------------------------------------
    -- Destroy: every connection and instance goes away
    -----------------------------------------------------------------
    function Window:Destroy()
        if self._destroyed then return end
        self._destroyed = true
        for _, fn in ipairs(self._destroyHooks) do pcall(fn) end
        pcall(function() self:_flush() end)
        for _, c in ipairs(self.Connections) do
            pcall(function() c:Disconnect() end)
        end
        self.Connections = {}
        self._hooks, self._grads, self._keybinds, self._toggleListeners = {}, {}, {}, {}
        pcall(function() Gui:Destroy() end)
        if env.__StuxHub == self then env.__StuxHub = nil end
        if env.StuxWindow == self then env.StuxWindow = nil end
        if env.Window == self then env.Window = nil end
        if Library.Window == self then Library.Window = nil end
    end

    -----------------------------------------------------------------
    -- Start
    -----------------------------------------------------------------
    Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Window:_applyScale() end)
    Window:_connect(Workspace:GetPropertyChangedSignal("CurrentCamera"), function() Window:_applyScale() end)
    table.insert(Window._onResize, function() clampMain() clampMini() end)
    Window:_applyScale()
    clampMain()

    if opts.Home ~= false then Window:_buildHome() end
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
