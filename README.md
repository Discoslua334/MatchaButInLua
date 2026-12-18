# Matcha UI

A compact Roblox Luau UI library with a two-level navigation system: **Sections → Tabs → Features**.

## Files

- `Source.luau` — ModuleScript library.
- `Example.luau` — LocalScript showing five default sections and example controls.
- `index.html` — Standalone documentation website.

## Installation

1. In Roblox Studio, create a **ModuleScript** inside `ReplicatedStorage`.
2. Rename it to `MatchaUI`.
3. Paste the contents of `Source.luau` into that ModuleScript.
4. Create a **LocalScript** inside `StarterPlayer > StarterPlayerScripts`.
5. Paste the contents of `Example.luau` into that LocalScript.
6. Press Play.

This is a Roblox Studio UI library. It does not use `loadstring`, executor APIs, or external plugins.

## Navigation model

```lua
local Window = Matcha:CreateWindow({
    Name = "MATCHA"
})

local Dashboard = Window:CreateSection({
    Name = "Dashboard",
    Icon = "layout-dashboard"
})

local General = Dashboard:CreateTab({
    Name = "General"
})

General:CreateButton({
    Name = "Settings",
    Icon = "settings",
    Callback = function()
        print("Clicked!")
    end
})
```

- **Window** contains any number of sections.
- **Sections** appear in the top navigation and automatically wrap into additional rows.
- **Tabs** belong to a section and appear below the section navigation when that section is selected.
- **Features** are controls placed inside a tab.
- The example starts with five sections: Dashboard, Combat, Visuals, Misc, and Settings.

## Window configuration

```lua
local Window = Matcha:CreateWindow({
    Name = "My Hub",
    Size = UDim2.fromOffset(720, 500),
    Position = UDim2.fromScale(0.5, 0.5),
    IconAssets = {}
})
```

`IconAssets` is an optional dictionary mapping Lucide icon names to uploaded Roblox image asset IDs:

```lua
IconAssets = {
    ["layout-dashboard"] = "rbxassetid://1234567890",
    ["settings"] = "rbxassetid://1234567891",
}
```

### Lucide icon note

The library accepts Lucide icon names such as `layout-dashboard`, `crosshair`, `eye`, and `settings`. Roblox `ImageLabel` cannot render a remote Lucide SVG URL directly. To display an icon, export/download the Lucide SVG, upload it as an image asset through Roblox Studio, then put the resulting `rbxassetid://...` value in `IconAssets`. If no asset is mapped, the control still works and the icon image is simply hidden. No external plugin is required.

## API reference

### `Window:CreateSection(options)`

Creates a top-level navigation section.

| Option | Type | Required | Description |
|---|---|---:|---|
| `Name` | string | Yes | Visible section name |
| `Icon` | string | No | Lucide icon name |

Returns a Section object.

### `Section:CreateTab(options)`

Creates a tab inside a section.

| Option | Type | Required | Description |
|---|---|---:|---|
| `Name` | string | Yes | Visible tab name |
| `Icon` | string | No | Reserved Lucide icon name |

Returns a Tab object.

### Tab controls

All controls accept an optional `Side` (`"Left"` or `"Right"`) to choose a column.

#### `Tab:CreateSection(options)`

Creates a titled feature card. Returns an object with `.Frame`, which can be passed as `Parent` to controls.

```lua
local GeneralCard = Tab:CreateSection({
    Name = "General",
    Side = "Left"
})

Tab:CreateToggle({
    Name = "Enabled",
    Parent = GeneralCard,
    Callback = function(value) end
})
```

#### `Tab:CreateButton(options)`

- `Name` — button label.
- `Callback` — called when clicked.
- `Side` — `"Left"` or `"Right"`.
- `Parent` — optional feature section returned by `CreateSection`.

#### `Tab:CreateToggle(options)`

- `Name` — toggle label.
- `Default` — initial boolean.
- `Callback(value)` — called when changed.
- `Side`, `Parent` — optional layout settings.

Returns `{ Set(value), Get(), Instance }`.

#### `Tab:CreateSlider(options)`

- `Name` — slider label.
- `Min`, `Max` — numeric range (defaults `0` and `100`).
- `Default` — initial number.
- `Step` — snap increment (defaults to `1`).
- `Callback(value)` — called when changed.
- `Side`, `Parent` — optional layout settings.

Returns `{ Set(value), Get() }`.

#### `Tab:CreateDropdown(options)`

- `Name` — dropdown label.
- `Options` — array of choices.
- `Default` — initial displayed choice.
- `Callback(choice)` — called when a choice is selected.
- `Side`, `Parent` — optional layout settings.

Returns `{ Set(value), Get() }`.

#### `Tab:CreateTextbox(options)`

- `Name` — label.
- `Placeholder` — placeholder text.
- `Default` — initial text.
- `Callback(text, enterPressed)` — called when focus is lost.

Returns the TextBox instance.

#### `Tab:CreateLabel(options)`

- `Text` — label content (or use `Name`).
- `Side`, `Parent` — optional layout settings.

Returns the TextLabel instance.

### `Window:Notify(options)`

```lua
Window:Notify({
    Title = "Saved",
    Content = "Your settings were saved.",
    Duration = 3
})
```

### `Window:Destroy()`

Destroys the ScreenGui and closes the interface.

## Layout behavior

- A single section gets the full available section-row width.
- Two to five sections share the row.
- More than five sections wrap into additional rows.
- The tab bar sits underneath all section rows.
- Each tab has a left and right feature column.
- The window can be dragged using the topbar's empty area.

## Notes

This is an initial UI-library foundation. Controls are visual UI components and callbacks; they do not implement game mechanics themselves. Add your own game logic inside callbacks. The example callbacks intentionally print demo values only.
