-- Example: Stux UI with the slim steal bar
-- Put Stux.lua next to this script or load it from your repo
local Stux = loadstring(game:HttpGet("https://raw.githubusercontent.com/kryon67/Stux/refs/heads/main/Stux.lua"))()

local Window = Stux:CreateWindow({
	Title = "Stux Hub",
	ConfigFile = "StuxHub/config.json",
})

local Tab = Window:CreateTab("Steal", "zap", "Auto steal controls")

-- The bar stays hidden until you show it
local bar = Window:CreateStealBar({ Title = "Steal Nearest" })

Tab:CreateToggle({
	Name = "Show steal bar",
	Default = false,
	Callback = function(on) bar:SetVisible(on) end,
})

-- Real use: call these while a steal runs
Tab:CreateButton({
	Name = "Fake steal (test)",
	Callback = function()
		bar:SetVisible(true)
		bar:SetTarget("Stolen 0 · Failed 0")
		bar:SetState("active")
		task.spawn(function()
			local t0 = os.clock()
			while true do
				local e = os.clock() - t0
				bar:SetProgress(math.min(e / 1.3, 1), e)  -- 0..1 and elapsed seconds
				if e >= 1.3 then break end
				task.wait()
			end
			bar:Complete("STOLEN!")                       -- green flash, then back to idle
			task.wait(1.2)
			bar:SetProgress(0, 0)
			bar:SetState("idle")
		end)
	end,
})

Tab:CreateButton({
	Name = "Fail state",
	Callback = function()
		bar:SetVisible(true)
		bar:SetState("fail")                              -- idle | active | done | fail
	end,
})

Tab:CreateButton({
	Name = "Demo loop on/off",
	Callback = function()
		bar:SetVisible(true)
		bar.demo = not bar.demo
		if bar.demo then bar:PlayDemo(1.3) else bar:StopDemo() end
	end,
})
