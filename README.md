# Matcha UI

A compact, dark Roblox UI library intended for executor environments. The public API is designed so developers load `Source.luau` once and create their own windows, sections, tabs, and controls.

> **Reference fidelity note:** this is a functional implementation and API foundation, not a verified pixel-for-pixel reproduction of Matcha External. Exact matching requires a stable reference screenshot and measurements. The library does not include game-cheat functionality; callbacks are left to the developer.

## GitHub setup

Put these files at the root of your repository:

```text
Matcha-UI/
├── Source.luau
├── Example.luau
└── README.md
```

## Import in your own script

Replace the URL with your repository's raw GitHub URL:

```lua
local MatchaUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/USERNAME/REPOSITORY/main/Source.luau"
))()

local Window = MatchaUI:CreateWindow({Name = "My Hub"})
local Combat = Window:CreateSection({Name = "Combat", Icon = "crosshair"})
local Aimbot = Combat:CreateTab({Name = "Aimbot"})

Aimbot:CreateToggle({
    Name = "Enabled",
    Default = false,
    Callback = function(value)
        print("Enabled:", value)
    end,
})
```

## Run the showcase

1. Edit `SOURCE_URL` at the top of `Example.luau` to point to your raw GitHub `Source.luau` URL.
2. Copy the contents of `Example.luau` into your executor, or load its raw URL with your executor's supported loader.

The example loads the source itself. Do not separately load the example as the library module.

## API

### Window

```lua
local Window = MatchaUI:CreateWindow({
    Name = "MATCHA",
    Size = Vector2.new(650, 470),
    Theme = {
        Accent = Color3.fromRGB(225, 91, 155),
    },
    IconAssets = {
        -- ["crosshair"] = 1234567890,
    },
})
```

Options:

- `Name`: title text.
- `Size`: initial size as `Vector2`.
- `Position`: initial `UDim2` position (defaults to screen center).
- `Theme`: optional color overrides: `Background`, `Surface`, `Surface2`, `Border`, `Text`, `Muted`, `Accent`, `AccentSoft`, `ToggleOff`.
- `IconAssets`: map icon names to Roblox image asset IDs.

### Sections and tabs

```lua
local Section = Window:CreateSection({Name = "Visuals", Icon = "eye"})
local Tab = Section:CreateTab({Name = "ESP"})
```

### Controls

```lua
Tab:CreateButton({Name = "Click me", Callback = function() end})
Tab:CreateToggle({Name = "Enabled", Default = false, Callback = function(value) end})
Tab:CreateSlider({Name = "Amount", Min = 0, Max = 100, Default = 25, Step = 1, Callback = function(value) end})
Tab:CreateDropdown({Name = "Mode", Options = {"A", "B"}, Default = "A", Callback = function(value) end})
Tab:CreateTextbox({Name = "Name", Placeholder = "Type here", Default = "", Callback = function(text, enterPressed) end})
Tab:CreateLabel({Name = "Information"})
```

`CreateToggle` and `CreateSlider` return their control frame, which also exposes `SetValue(value)` and `GetValue()`. `CreateTextbox` exposes `SetValue(value)` and `GetValue()`. Dropdown returns `GetValue()` and `SetOptions(list)`.

### Notifications and cleanup

```lua
Window:Notify({Title = "Saved", Content = "Your config was saved.", Duration = 3})
Window:Destroy()
```

## Icons: important Roblox limitation

Lucide's public icon files are SVG. Roblox `ImageLabel` does **not** natively render SVG URLs, so assigning a Lucide SVG URL directly to `Image` will not work. This library accepts Roblox-uploaded image asset IDs through `IconAssets`. Until an asset is supplied for a name, it displays a small text fallback. For example:

```lua
local MatchaUI = loadstring(game:HttpGet(SOURCE_URL))()
local Window = MatchaUI:CreateWindow({
    Name = "My Hub",
    IconAssets = {
        ["crosshair"] = 1234567890,
        ["eye"] = 1234567891,
        ["settings"] = 1234567892,
    },
})
```

Replace those example IDs with images you have uploaded and are permitted to use.

## Compatibility

- Requires an environment that supports `loadstring` and `game:HttpGet` for the remote loader shown above.
- The library tries `gethui()` first, then `CoreGui`, then the local player's `PlayerGui` as a fallback.
- Executor APIs vary. This is not guaranteed to work in every executor or game context; test in your intended environment.
- `Example.luau` demonstrates UI callbacks only. It does not implement gameplay features.
