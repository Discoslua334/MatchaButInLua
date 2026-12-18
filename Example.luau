--[=[
    MATCHA UI - EXECUTOR EXAMPLE

    1. Upload Source.luau to a GitHub repository.
    2. Copy its RAW file URL.
    3. Replace SOURCE_URL below.
    4. Paste/run this example in your executor.

    This example loads the library first, then builds the five-section demo.
]=]

local SOURCE_URL = "loadstring(game:HttpGet(https://raw.githubusercontent.com/Discoslua334/MatchaButInLua/refs/heads/main/Source.luau))()"

local success, MatchaUI = pcall(function()
    local source = game:HttpGet(SOURCE_URL)
    local chunk = loadstring(source)
    assert(chunk, "Matcha source could not be compiled")
    return chunk()
end)

if not success then
    error("[Matcha UI] Failed to load library: " .. tostring(MatchaUI))
end

local Window = MatchaUI:CreateWindow({
    Name = "MATCHA",
    Size = UDim2.fromOffset(720, 500),
    IconAssets = {
        -- Upload Lucide SVG icons as Roblox image assets, then map them here.
        -- ["layout-dashboard"] = "rbxassetid://YOUR_ASSET_ID",
        -- ["crosshair"] = "rbxassetid://YOUR_ASSET_ID",
        -- ["eye"] = "rbxassetid://YOUR_ASSET_ID",
        -- ["package"] = "rbxassetid://YOUR_ASSET_ID",
        -- ["settings"] = "rbxassetid://YOUR_ASSET_ID",
    },
})

-- Five default topbar sections.
local Dashboard = Window:CreateSection({Name = "Dashboard", Icon = "layout-dashboard"})
local Combat = Window:CreateSection({Name = "Combat", Icon = "crosshair"})
local Visuals = Window:CreateSection({Name = "Visuals", Icon = "eye"})
local Misc = Window:CreateSection({Name = "Misc", Icon = "package"})
local Settings = Window:CreateSection({Name = "Settings", Icon = "settings"})

-- DASHBOARD
local Overview = Dashboard:CreateTab({Name = "Overview"})
local WelcomeCard = Overview:CreateSection({Name = "Welcome", Side = "Left"})
Overview:CreateLabel({
    Parent = WelcomeCard,
    Text = "Welcome to Matcha UI. Add your own controls to each tab.",
})
Overview:CreateButton({
    Parent = WelcomeCard,
    Name = "Test notification",
    Callback = function()
        Window:Notify({Title = "Matcha UI", Content = "Your interface is working."})
    end,
})
local QuickCard = Overview:CreateSection({Name = "Quick actions", Side = "Right"})
Overview:CreateToggle({
    Parent = QuickCard,
    Name = "Example toggle",
    Default = true,
    Callback = function(enabled)
        print("Example toggle:", enabled)
    end,
})

-- COMBAT
local Aim = Combat:CreateTab({Name = "Aim"})
local AimCard = Aim:CreateSection({Name = "General", Side = "Left"})
Aim:CreateToggle({
    Parent = AimCard,
    Name = "Enable aim assist (demo)",
    Default = false,
    Callback = function(enabled)
        print("Demo toggle:", enabled)
    end,
})
Aim:CreateSlider({
    Parent = AimCard,
    Name = "Sensitivity",
    Min = 1,
    Max = 100,
    Default = 50,
    Step = 1,
    Callback = function(value)
        print("Sensitivity:", value)
    end,
})
local ActionCard = Aim:CreateSection({Name = "Actions", Side = "Right"})
Aim:CreateButton({
    Parent = ActionCard,
    Name = "Run test action",
    Callback = function()
        print("Test action fired")
    end,
})

-- VISUALS
local Display = Visuals:CreateTab({Name = "Display"})
local Appearance = Display:CreateSection({Name = "Appearance", Side = "Left"})
Display:CreateDropdown({
    Parent = Appearance,
    Name = "Theme preset",
    Options = {"Matcha", "Midnight", "Graphite"},
    Default = "Matcha",
    Callback = function(choice)
        print("Selected theme:", choice)
    end,
})
Display:CreateToggle({
    Parent = Appearance,
    Name = "Show interface hints",
    Default = true,
    Callback = function(enabled)
        print("Hints:", enabled)
    end,
})

-- MISC
local General = Misc:CreateTab({Name = "General"})
local Utilities = General:CreateSection({Name = "Utilities", Side = "Left"})
General:CreateTextbox({
    Parent = Utilities,
    Name = "Player note",
    Placeholder = "Type something...",
    Callback = function(text, enterPressed)
        print("Player note:", text, "Submitted:", enterPressed)
    end,
})
General:CreateButton({
    Parent = Utilities,
    Name = "Print status",
    Callback = function()
        print("Matcha UI is running.")
    end,
})

-- SETTINGS
local Preferences = Settings:CreateTab({Name = "Preferences"})
local Interface = Preferences:CreateSection({Name = "Interface", Side = "Left"})
Preferences:CreateToggle({
    Parent = Interface,
    Name = "Compact mode (demo)",
    Default = false,
    Callback = function(enabled)
        print("Compact mode:", enabled)
    end,
})
Preferences:CreateSlider({
    Parent = Interface,
    Name = "UI scale (demo)",
    Min = 80,
    Max = 120,
    Default = 100,
    Step = 5,
    Callback = function(value)
        print("UI scale:", value)
    end,
})

print("[Matcha UI] Loaded successfully.")
