-- Stux.lua: EVERYTHING in one example.
-- Window, tabs, groups, every component (toggle, slider, button, textbox, keybind, color picker,
-- stepper, selector, dropdown, chips, expand, toggle-expand, label), floating panels,
-- steal bar, theme switching (presets + custom colors), notifications, dialog and settings.
local Stux = loadstring(game:HttpGet("https://raw.githubusercontent.com/kryon67/Stux/refs/heads/main/Stux.lua"))()

local Window = Stux:CreateWindow({
	Title = "Stux Hub",
	ConfigFile = "StuxHub/config.json", -- saves theme, scale, transparency and panel positions
})

----------------------------------------------------------------------
-- Floating panels (drag by the header, collapse, close; position is saved)
----------------------------------------------------------------------
local info = Window:CreateFloat("Info", { Width = 200, Icon = "info" })
info:CreateLabel("Drag me by the header")
info:CreateToggle({ Name = "Panel toggle", Callback = function(v) print("panel toggle", v) end })
info:CreateButton({
	Name = "Say hi",
	Callback = function() Stux:Notify({ Title = "Panel", Content = "Button inside a panel", Type = "success" }) end,
})

local priority = Window:CreateFloat("Priority List", { Width = 210, Icon = "list-ordered" })
for i, n in ipairs({ "Demo Brainrot A", "Demo Brainrot B", "Demo Brainrot C" }) do
	priority:CreateButton({
		Name = i .. ". " .. n,
		Callback = function() Stux:Notify({ Title = "Priority", Content = "Target: " .. n, Type = "info" }) end,
	})
end

-- Steal bar (hidden until you show it)
local bar = Window:CreateStealBar({ Title = "Steal Nearest" })

----------------------------------------------------------------------
-- Tab 1: all components
----------------------------------------------------------------------
local Comp = Window:CreateTab("Components", "layout-grid", "Every control")

local g1 = Comp:CreateGroup("Basic")
g1:CreateLabel("Plain label text")
g1:CreateToggle({ Name = "Toggle", Desc = "On / off switch", Icon = "zap", Default = false, Callback = function(v) print("toggle", v) end })
g1:CreateButton({ Name = "Button", Desc = "Runs a callback", Icon = "sparkles", Callback = function()
	Stux:Notify({ Title = "Button", Content = "Pressed", Type = "info" })
end })
g1:CreateSlider({ Name = "Slider", Min = 0, Max = 100, Default = 40, Increment = 5, Callback = function(v) print("slider", v) end })
g1:CreateStepper({ Name = "Stepper", Min = 0, Max = 10, Default = 3, Callback = function(v) print("stepper", v) end })

local g2 = Comp:CreateGroup("Inputs")
g2:CreateTextbox({ Name = "Textbox", Placeholder = "Type here", Default = "", Callback = function(t) print("text", t) end })
g2:CreateKeybind({ Name = "Keybind", Default = Enum.KeyCode.F, Callback = function() print("key pressed") end })
g2:CreateColorpicker({ Name = "Color picker", Default = Color3.fromRGB(64, 224, 208), Callback = function(c) print("color", c) end })

local g3 = Comp:CreateGroup("Choices")
g3:CreateSelector({ Name = "Selector (3 options)", Options = { "Low", "Mid", "High" }, Default = "Mid", Callback = function(v) print("selector", v) end })
g3:CreateSelector({ Name = "Dropdown (many options)", Options = { "One", "Two", "Three", "Four", "Five" }, Default = "Two", Callback = function(v) print("dropdown", v) end })
g3:CreateChips({
	Columns = 2,
	Items = {
		{ Name = "Chip A", Default = true, Callback = function(v) print("chip A", v) end },
		{ Name = "Chip B", Callback = function(v) print("chip B", v) end },
		{ Name = "Chip C", Callback = function(v) print("chip C", v) end },
		{ Name = "Chip D", Callback = function(v) print("chip D", v) end },
	},
})

local g4 = Comp:CreateGroup("Expandable")
local ex = g4:CreateExpand({ Name = "Expand (tap to open)" })
ex:CreateLabel("Hidden content inside")
ex:CreateSlider({ Name = "Inner slider", Min = 0, Max = 10, Default = 5 })
ex:CreateButton({ Name = "Inner button", Callback = function() print("inner") end })
local tex = g4:CreateToggleExpand({ Name = "Toggle + expand", Default = false, Callback = function(v) print("toggle expand", v) end })
tex.Sub:CreateSlider({ Name = "Speed", Min = 1, Max = 50, Default = 20 })
tex.Sub:CreateToggle({ Name = "Extra option" })

----------------------------------------------------------------------
-- Tab 2: panels, steal bar, dialog
----------------------------------------------------------------------
local Test = Window:CreateTab("Panels & Bar", "zap", "Floating panels and steal bar")

local gp = Test:CreateGroup("Panels")
gp:CreatePanelToggle({ Name = "Info panel", Panel = info })
gp:CreatePanelToggle({ Name = "Priority panel", Panel = priority })

local gb = Test:CreateGroup("Steal bar")
gb:CreateToggle({ Name = "Show steal bar", Callback = function(on) bar:SetVisible(on) end })
gb:CreateButton({
	Name = "Fake steal",
	Callback = function()
		bar:SetVisible(true)
		bar:SetTarget("Stolen 0 · Failed 0")
		bar:SetState("active") -- idle | active | done | fail
		task.spawn(function()
			local t0 = os.clock()
			while true do
				local e = os.clock() - t0
				bar:SetProgress(math.min(e / 1.3, 1), e) -- 0..1 and elapsed seconds
				if e >= 1.3 then break end
				task.wait()
			end
			bar:Complete("STOLEN!")
			task.wait(1.2)
			bar:SetProgress(0, 0)
			bar:SetState("idle")
		end)
	end,
})
gb:CreateButton({ Name = "Steal bar: fail", Callback = function() bar:SetVisible(true) bar:SetState("fail") end })
local demoOn = false
gb:CreateButton({
	Name = "Steal bar: demo loop on/off",
	Callback = function()
		bar:SetVisible(true)
		demoOn = not demoOn
		if demoOn then bar:PlayDemo(1.3) else bar:StopDemo() end
	end,
})

local gd = Test:CreateGroup("Dialog and notifications")
gd:CreateButton({
	Name = "Open dialog",
	Callback = function()
		Window:Dialog({
			Title = "Are you sure?",
			Content = "This is a confirmation dialog.",
			Buttons = {
				{ Title = "Cancel" },
				{ Title = "OK", Variant = "Primary", Callback = function() Stux:Notify({ Title = "Dialog", Content = "Confirmed", Type = "success" }) end },
			},
		})
	end,
})
for _, kind in ipairs({ "info", "success", "warning", "error" }) do
	gd:CreateButton({
		Name = "Notify " .. kind,
		Callback = function() Stux:Notify({ Title = kind, Content = "Test " .. kind, Type = kind, Duration = 4 }) end,
	})
end

----------------------------------------------------------------------
-- Tab 3: themes
----------------------------------------------------------------------
local Themes = Window:CreateTab("Themes", "sparkles", "Presets and custom colors")

local gt = Themes:CreateGroup("Presets (applies live to everything)")
local themeDD = gt:CreateSelector({
	Name = "Theme",
	Options = Stux.ThemeOrder, -- Stux, Zelqyn, Soul, Jupiter, Serty, Midnight, Ocean, Rose, Emerald, Light, Custom
	Default = Stux:GetCurrentTheme(),
	Callback = function(v) Stux:SetTheme(v) end,
})
local idx = 1
gt:CreateButton({
	Name = "Next theme",
	Callback = function()
		idx = idx % #Stux.ThemeOrder + 1
		Stux:SetTheme(Stux.ThemeOrder[idx])
		Stux:Notify({ Title = "Theme", Content = Stux.ThemeOrder[idx], Type = "info" })
	end,
})

local gc = Themes:CreateGroup("Custom theme")
local custom = { Background = Color3.fromRGB(7, 13, 16), Accent = Color3.fromRGB(64, 224, 208), Accent2 = Color3.fromRGB(140, 100, 220) }
local function applyCustom()
	Stux:SetCustom(custom)
	Stux:SetTheme("Custom")
end
gc:CreateColorpicker({ Name = "Background", Default = custom.Background, Callback = function(c) custom.Background = c applyCustom() end })
gc:CreateColorpicker({ Name = "Accent", Default = custom.Accent, Callback = function(c) custom.Accent = c applyCustom() end })
gc:CreateColorpicker({ Name = "Accent 2", Default = custom.Accent2, Callback = function(c) custom.Accent2 = c applyCustom() end })

-- Settings tab: theme dropdown, window transparency, scale, notification position, configs
Window:SettingsTab()

-- Check the theme save fix: pick a theme, re-run this script, then pick another one.
-- The saved theme is only the starting value and every new pick overwrites it.
