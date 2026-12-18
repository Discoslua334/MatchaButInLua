--[[
    Matcha UI example
    Put this LocalScript in StarterPlayer > StarterPlayerScripts.
    Put Source.luau in ReplicatedStorage and name the ModuleScript "MatchaUI".
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Matcha = require(ReplicatedStorage:WaitForChild("MatchaUI"))

-- Optional: map Lucide icon names to Roblox image assets you uploaded.
-- Example: IconAssets = { ["layout-dashboard"] = "rbxassetid://1234567890" }
local Window = Matcha:CreateWindow({
    Name = "MATCHA",
    Size = UDim2.fromOffset(720, 500),
    IconAssets = {},
})

-- Five default sections, as requested.
local Dashboard = Window:CreateSection({
    Name = "Dashboard",
    Icon = "layout-dashboard",
})

local Combat = Window:CreateSection({
    Name = "Combat",
    Icon = "crosshair",
})

local Visuals = Window:CreateSection({
    Name = "Visuals",
    Icon = "eye",
})

local Misc = Window:CreateSection({
    Name = "Misc",
    Icon = "package",
})

local Settings = Window:CreateSection({
    Name = "Settings",
    Icon = "settings",
})

-- DASHBOARD
local Overview = Dashboard:CreateTab({
    Name = "Overview",
    Icon = "house",
})

Overview:CreateSection({Name = "Welcome", Side = "Left"})
Overview:CreateLabel({
    Name = "Intro",
    Text = "Welcome to Matcha UI. Add your own controls to each tab.",
})
Overview:CreateButton({
    Name = "Test notification",
    Callback = function()
        Window:Notify({
            Title = "Matcha UI",
            Content = "Your interface is working.",
        })
    end,
})
Overview:CreateSection({Name = "Quick actions", Side = "Right"})
Overview:CreateToggle({
    Name = "Example toggle",
    Default = true,
    Callback = function(enabled)
        print("Example toggle:", enabled)
    end,
})

-- COMBAT
local Aim = Combat:CreateTab({Name = "Aim"})
Aim:CreateSection({Name = "General", Side = "Left"})
Aim:CreateToggle({
    Name = "Enable aim assist",
    Default = false,
    Callback = function(enabled)
        print("Aim assist:", enabled)
    end,
})
Aim:CreateSlider({
    Name = "Sensitivity",
    Min = 1,
    Max = 100,
    Default = 50,
    Step = 1,
    Callback = function(value)
        print("Sensitivity:", value)
    end,
})
Aim:CreateSection({Name = "Actions", Side = "Right"})
Aim:CreateButton({
    Name = "Run test action",
    Callback = function()
        print("Test action fired")
    end,
})

-- VISUALS
local Display = Visuals:CreateTab({Name = "Display"})
Display:CreateSection({Name = "Appearance", Side = "Left"})
Display:CreateDropdown({
    Name = "Theme preset",
    Options = {"Matcha", "Midnight", "Graphite"},
    Default = "Matcha",
    Callback = function(choice)
        print("Selected theme:", choice)
    end,
})
Display:CreateToggle({
    Name = "Show interface hints",
    Default = true,
    Callback = function(enabled)
        print("Hints:", enabled)
    end,
})

-- MISC
local General = Misc:CreateTab({Name = "General"})
General:CreateSection({Name = "Utilities", Side = "Left"})
General:CreateTextbox({
    Name = "Player note",
    Placeholder = "Type something...",
    Callback = function(text, enterPressed)
        print("Player note:", text, "Submitted:", enterPressed)
    end,
})
General:CreateButton({
    Name = "Print status",
    Callback = function()
        print("Everything is running.")
    end,
})

-- SETTINGS
local Preferences = Settings:CreateTab({Name = "Preferences"})
Preferences:CreateSection({Name = "Interface", Side = "Left"})
Preferences:CreateToggle({
    Name = "Compact mode (demo)",
    Default = false,
    Callback = function(enabled)
        print("Compact mode:", enabled)
    end,
})
Preferences:CreateSlider({
    Name = "UI scale (demo)",
    Min = 80,
    Max = 120,
    Default = 100,
    Step = 5,
    Callback = function(value)
        print("UI scale:", value)
    end,
})

print("Matcha UI loaded.")
