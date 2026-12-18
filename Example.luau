-- Matcha UI example. Replace USERNAME/REPOSITORY with your GitHub details.
local SOURCE_URL = "https://raw.githubusercontent.com/USERNAME/REPOSITORY/main/Source.luau"
local MatchaUI = loadstring(game:HttpGet(SOURCE_URL))()

local Window = MatchaUI:CreateWindow({
    Name = "MATCHA",
    Size = Vector2.new(650, 470),
    Theme = {
        Accent = Color3.fromRGB(225, 91, 155),
    },
    -- Roblox ImageLabel requires uploaded Roblox image assets, not raw SVG.
    -- Add entries like IconAssets = { ["crosshair"] = 1234567890 } here.
})

local Combat = Window:CreateSection({Name = "Combat", Icon = "crosshair"})
local Aimbot = Combat:CreateTab({Name = "Aimbot"})
Aimbot:CreateToggle({Name = "Enabled", Default = false, Callback = function(value)
    print("Aimbot enabled:", value)
end})
Aimbot:CreateSlider({Name = "Smoothness", Min = 1, Max = 100, Default = 35, Step = 1, Callback = function(value)
    print("Smoothness:", value)
end})
Aimbot:CreateDropdown({Name = "Target Part", Options = {"Head", "UpperTorso", "HumanoidRootPart"}, Default = "Head", Callback = function(value)
    print("Target part:", value)
end})
Aimbot:CreateButton({Name = "Print test", Callback = function()
    print("Matcha button works!")
end})

local Visuals = Window:CreateSection({Name = "Visuals", Icon = "eye"})
local ESP = Visuals:CreateTab({Name = "ESP"})
ESP:CreateToggle({Name = "Player ESP", Default = false, Callback = function(value)
    print("Player ESP:", value)
end})
ESP:CreateToggle({Name = "Names", Default = true, Callback = function(value)
    print("Names:", value)
end})
ESP:CreateSlider({Name = "Max Distance", Min = 100, Max = 2000, Default = 1000, Step = 50, Callback = function(value)
    print("Max distance:", value)
end})

local World = Window:CreateSection({Name = "World", Icon = "globe"})
local Environment = World:CreateTab({Name = "Environment"})
Environment:CreateToggle({Name = "Fullbright", Default = false, Callback = function(value)
    print("Fullbright:", value)
end})
Environment:CreateLabel({Name = "Environment options"})

local Character = Window:CreateSection({Name = "Character", Icon = "user-round"})
local Movement = Character:CreateTab({Name = "Movement"})
Movement:CreateSlider({Name = "Walk Speed", Min = 8, Max = 100, Default = 16, Callback = function(value)
    print("Walk speed:", value)
end})
Movement:CreateToggle({Name = "Enable movement option", Default = false, Callback = function(value)
    print("Movement option:", value)
end})

local Options = Window:CreateSection({Name = "Options", Icon = "settings"})
local General = Options:CreateTab({Name = "General"})
General:CreateTextbox({Name = "Config name", Placeholder = "My config", Callback = function(value)
    print("Config name:", value)
end})
General:CreateButton({Name = "Show notification", Callback = function()
    Window:Notify({Title = "Matcha", Content = "Everything is connected.", Duration = 3})
end})

Window:Notify({Title = "Matcha UI", Content = "Example loaded successfully.", Duration = 3})
