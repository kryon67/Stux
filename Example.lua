-- StuxLib example: window, tabs, floating panels, themes, notifications
-- Run it in your executor.

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/kryon67/Stux/main/StuxLib.lua"))()

-- Window (Theme is only the starting theme; a saved or newly picked one wins)
local Window = Library:CreateWindow({
    Title = "Stux Hub",
    Version = "v2.0",
    Subtitle = "discord / stux",
    Theme = "Stux",
})

---------------------------------------------------------------------
-- Main tab
---------------------------------------------------------------------
local Main = Window:CreateTab("Main", "house")
local g = Main:CreateGroup("Combat")

local autoFarm = g:CreateToggle({
    Name = "Auto Farm",
    Default = false,
    Callback = function(v)
        Window:Notify({ Title = "Auto Farm", Content = v and "Enabled" or "Disabled", Type = v and "success" or "warning", Duration = 3 })
    end,
})

g:CreateSlider({
    Name = "Range",
    Min = 5, Max = 100, Increment = 5, Default = 30,
    Callback = function(v) print("Range:", v) end,
})

g:CreateSelector({
    Name = "Target",
    Options = { "Nearest", "Lowest HP", "Highest HP" },
    Callback = function(v) print("Target:", v) end,
})

g:CreateButton({
    Name = "Say hi",
    Icon = "bell",
    Callback = function()
        Window:Notify({ Title = "Hello", Content = "Notification in / out animation", Type = "info", Duration = 3 })
    end,
})

---------------------------------------------------------------------
-- Floating panels (same glass style as Main)
---------------------------------------------------------------------
local quick = Window:CreateFloat("Quick Actions", {
    Subtitle = "Panel example",
    Width = 200,
    Position = UDim2.fromOffset(20, 90),
})
quick:SetBadge("2")
quick:CreateToggle({ Name = "Speed", Default = false, Callback = function(v) print("Speed:", v) end })
quick:CreateButton({
    Name = "Rejoin",
    NoKeybind = true,
    Callback = function() Window:Notify({ Title = "Rejoin", Content = "Not wired in this example", Type = "warning" }) end,
})

-- A second panel that starts hidden and is opened from a toggle in the tab
local stats = Window:CreateFloat("Stats", { Width = 180, Visible = false, Position = UDim2.fromOffset(240, 90) })
local lbl = stats:CreateLabel({ Text = "Hello from a panel" })

g:CreatePanelToggle({ Name = "Stats panel", Panel = stats })

-- Panel API
-- quick:SetVisible(true / false)   open / close animation
-- quick:SetCollapsed(true)         minimize animation
-- quick:SetLocked(true)            lock position
-- quick:SetTitle("New title")      quick:SetBadge("5")   quick:SetSubtitle("...")

---------------------------------------------------------------------
-- Themes
---------------------------------------------------------------------
-- Settings tab: Theme selector + two color pickers (saved on every change)
Window:BuildSettings()

-- From code (applies live to every element and overwrites the saved theme)
-- Window:SetTheme("Jupiter")                              -- Stux, Zelqyn, Soul, Jupiter, Serty
-- Window:SetAccentColors(Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 160, 60))
-- print(Window:GetTheme())                                -- name, accent, accent2

Window:Notify({ Title = "Stux Hub", Content = "Loaded. RightControl toggles the window.", Type = "success", Duration = 4 })
