# Matcha UI, but in LUA.

A compact executor-oriented Roblox Luau UI library with a two-level navigation system: **Sections → Tabs → Controls**.

## Repository files

- `Source.luau` — the reusable library. Custom scripts import this file.
- `Example.luau` — a ready-to-run showcase that imports `Source.luau` and builds the five-section demo.
- `index.html` — standalone documentation page.

## Installation

1. Upload `Source.luau` to your GitHub repository.
2. Open `Source.luau` on GitHub and click **Raw**.
3. Copy the raw URL.
4. Paste it into your custom script as shown below.

### Import Matcha in your own script

```lua
local MatchaUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Discoslua334/MatchaButInLua/refs/heads/main/Source.luau"))()

local Window = MatchaUI:CreateWindow({
    Name = "My Hub"
})

local Main = Window:CreateSection({
    Name = "Main",
    Icon = "layout-dashboard"
})

local General = Main:CreateTab({Name = "General"})

General:CreateButton({
    Name = "Test Button",
    Callback = function()
        print("Matcha is working!")
    end
})
```

**This is the recommended developer workflow:** import `Source.luau` once, then create your own window, sections, tabs, and controls. You do not need to execute `Example.luau` in your own project.

## Running the example

1. Upload both `Source.luau` and `Example.luau` to the same GitHub branch.
2. In `Example.luau`, replace `SOURCE_URL` with the raw URL for your `Source.luau`.
3. Run the raw `Example.luau` URL in an executor that supports HTTP requests and `loadstring`:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Discoslua334/MatchaButInLua/refs/heads/main/Example.luau"))()
```

The example imports the library itself, then creates Dashboard, Combat, Visuals, Misc, and Settings sections with sample controls.

## Navigation model

- **Window** owns the GUI and top-level sections.
- **Sections** appear in the top navigation and wrap into additional rows when needed.
- **Tabs** belong to a section and appear underneath all section rows.
- **Controls** are placed inside tabs, optionally grouped into feature cards.

```lua
local Dashboard = Window:CreateSection({Name = "Dashboard", Icon = "layout-dashboard"})
local General = Dashboard:CreateTab({Name = "General"})
local Card = General:CreateSection({Name = "General options", Side = "Left"})

General:CreateToggle({
    Name = "Enabled",
    Parent = Card,
    Default = false,
    Callback = function(value)
        print("Enabled:", value)
    end
})
```

## Window configuration

```lua
local Window = MatchaUI:CreateWindow({
    Name = "My Hub",
    Size = UDim2.fromOffset(720, 500),
    Position = UDim2.fromScale(0.5, 0.5),
    IconAssets = {}
})
```

The window can be dragged from the topbar. The close button destroys the GUI. `Window:Destroy()` is also available.

## Lucide icons

Use Lucide icon names such as `layout-dashboard`, `crosshair`, `eye`, and `settings`. Roblox `ImageLabel` objects cannot render raw SVG markup or ordinary Lucide SVG API URLs directly. To display icons, upload the SVGs as Roblox image assets and map the resulting asset IDs:

```lua
local Window = MatchaUI:CreateWindow({
    Name = "My Hub",
    IconAssets = {
        ["layout-dashboard"] = "rbxassetid://YOUR_ASSET_ID",
        ["settings"] = "rbxassetid://YOUR_ASSET_ID"
    }
})
```

If an icon has no mapped asset, its image is hidden and the text label remains aligned. The library does not pretend raw Lucide API URLs are directly renderable by Roblox.

## API reference

### `MatchaUI:CreateWindow(options)`

- `Name` (string): window title.
- `Size` (UDim2): optional window size; defaults to 690×490.
- `Position` (UDim2): optional window position; defaults to screen center.
- `Theme` (table): optional theme color overrides.
- `IconAssets` (table): maps Lucide icon names to Roblox image asset IDs.
- `GuiName` (string): optional ScreenGui name; defaults to `MatchaUI`.

### `Window:CreateSection(options)`

- `Name` (required string): visible section name.
- `Icon` (optional string): Lucide icon key used by `IconAssets`.

Returns a Section object.

### `Section:CreateTab(options)`

- `Name` (required string): visible tab name.

Returns a Tab object.

### Feature cards: `Tab:CreateSection(options)`

Creates a titled card inside a tab. `Side` can be `"Left"` or `"Right"`. Returns a card object with `.Frame`.

### Controls

All controls accept an optional `Parent` (a card returned by `Tab:CreateSection`) and optional `Side` (`"Left"` or `"Right"`). If `Parent` is omitted, the library creates a simple feature card automatically.

- `Tab:CreateButton({Name, Callback})` — invokes `Callback()` when clicked.
- `Tab:CreateToggle({Name, Default, Callback})` — invokes `Callback(value)` after user changes; returns `Set(value)`, `Get()`, and `Instance`.
- `Tab:CreateSlider({Name, Min, Max, Default, Step, Callback})` — invokes `Callback(value)` after user changes; returns `Set(value)` and `Get()`.
- `Tab:CreateDropdown({Name, Options, Default, Callback})` — invokes `Callback(choice)` after selection; returns `Set(value)` and `Get()`.
- `Tab:CreateTextbox({Name, Placeholder, Default, Callback})` — invokes `Callback(text, enterPressed)` when focus is lost.
- `Tab:CreateLabel({Text})` — creates a text label.

Initial control values are drawn without firing callbacks. Callbacks run when the user interacts with a control or when its returned `Set` method is called.

### `Window:Notify(options)`

```lua
Window:Notify({
    Title = "Saved",
    Content = "Your settings were saved.",
    Duration = 3
})
```

### `Window:Destroy()`

Disconnects global input listeners and destroys the window GUI.

## Compatibility notes

- This is an executor-oriented loader, not a Roblox Studio ModuleScript setup.
- The library tries `gethui()`, then `CoreGui`, then `LocalPlayer.PlayerGui` as GUI parents. It safely tries each available parent.
- The executor must support `loadstring` and HTTP requests for the loader snippets.
- Executor APIs and GUI permissions vary; test in your target executor.
- This is a UI library. Its controls call callbacks you provide and do not implement game actions by themselves.
