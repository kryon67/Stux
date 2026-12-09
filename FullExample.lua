-- Full test for Stux.lua: main window, floating panels, steal bar, themes and notifications.
-- Run it, then use the "Test" tab to check every part.
local Stux = loadstring(game:HttpGet("https://raw.githubusercontent.com/kryon67/Stux/refs/heads/main/Stux.lua"))()

local Window = Stux:CreateWindow({
	Title = "Stux Hub",
	ConfigFile = "StuxHub/config.json", -- saves theme, scale, panel and steal bar positions
})

-- Floating panels (draggable by the header, collapsible, positions saved)
local info = Window:CreateFloat("Info", { Width = 190, Icon = "info" })
info:CreateLabel("Drag me by the header")
info:CreateButton({
	Name = "Say hi",
	Callback = function() Stux:Notify({ Title = "Panel", Content = "Button inside a panel works", Type = "success" }) end,
})

local priority = Window:CreateFloat("Priority List", { Width = 200, Icon = "list-ordered" })
for i, n in ipairs({ "Demo Brainrot A", "Demo Brainrot B", "Demo Brainrot C" }) do
	priority:CreateButton({
		Name = i .. ". " .. n,
		Callback = function() Stux:Notify({ Title = "Priority", Content = "Target: " .. n, Type = "info" }) end,
	})
end

-- Steal bar (hidden until shown)
local bar = Window:CreateStealBar({ Title = "Steal Nearest" })

-- Test tab
local Tab = Window:CreateTab("Test", "zap", "Panels, steal bar and themes")

Tab:CreateLabel("Panels")
Tab:CreatePanelToggle({ Name = "Info panel", Panel = info })
Tab:CreatePanelToggle({ Name = "Priority panel", Panel = priority })

Tab:CreateLabel("Steal bar")
Tab:CreateToggle({ Name = "Show steal bar", Callback = function(on) bar:SetVisible(on) end })
Tab:CreateButton({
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
Tab:CreateButton({ Name = "Steal bar: fail", Callback = function() bar:SetVisible(true) bar:SetState("fail") end })
local demoOn = false
Tab:CreateButton({
	Name = "Steal bar: demo loop on/off",
	Callback = function()
		bar:SetVisible(true)
		demoOn = not demoOn
		if demoOn then bar:PlayDemo(1.3) else bar:StopDemo() end
	end,
})

Tab:CreateLabel("Themes (each tap must change everything at once)")
local idx = 1
Tab:CreateButton({
	Name = "Next theme",
	Callback = function()
		idx = idx % #Stux.ThemeOrder + 1
		Stux:SetTheme(Stux.ThemeOrder[idx])
		Stux:Notify({ Title = "Theme", Content = Stux.ThemeOrder[idx], Type = "info" })
	end,
})
for _, name in ipairs({ "Stux", "Zelqyn", "Soul", "Jupiter", "Serty", "Light" }) do
	Tab:CreateButton({ Name = "Theme: " .. name, Callback = function() Stux:SetTheme(name) end })
end

Tab:CreateLabel("Notifications")
for _, kind in ipairs({ "info", "success", "warning", "error" }) do
	Tab:CreateButton({
		Name = "Notify " .. kind,
		Callback = function() Stux:Notify({ Title = kind, Content = "Test " .. kind, Type = kind }) end,
	})
end

-- Settings tab: theme dropdown, transparency, scale, notification position, configs
Window:SettingsTab()

-- Check the theme save fix: pick a theme, re-run this script, then pick another one.
-- The saved theme is only the starting value and every new pick overwrites it.
