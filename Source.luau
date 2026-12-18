--[=[
    Matcha UI - executor-oriented Roblox UI library
    Public API:
      local MatchaUI = loadstring(game:HttpGet(SOURCE_URL))()
      local Window = MatchaUI:CreateWindow({ Name = "My Hub" })
      local Section = Window:CreateSection({ Name = "Combat" })
      local Tab = Section:CreateTab({ Name = "Aimbot" })
      Tab:CreateToggle({ Name = "Enabled", Default = false, Callback = function(v) end })

    Icons: Roblox ImageLabels do not render SVG. Supply Roblox image asset IDs
    through config.IconAssets or use the text fallback. See README.md.
]=]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local MatchaUI = {}
MatchaUI.__index = MatchaUI
MatchaUI.Version = "1.0.0"

local DEFAULTS = {
    Name = "MATCHA",
    Size = Vector2.new(650, 470),
    Position = UDim2.fromScale(0.5, 0.5),
    Theme = {
        Background = Color3.fromRGB(13, 13, 15),
        Surface = Color3.fromRGB(18, 18, 21),
        Surface2 = Color3.fromRGB(23, 23, 27),
        Border = Color3.fromRGB(39, 39, 45),
        Text = Color3.fromRGB(235, 235, 239),
        Muted = Color3.fromRGB(133, 133, 143),
        Accent = Color3.fromRGB(225, 91, 155),
        AccentSoft = Color3.fromRGB(62, 31, 47),
        ToggleOff = Color3.fromRGB(54, 54, 61),
    },
    IconAssets = {},
}

local function merge(base, extra)
    local out = {}
    for k, v in pairs(base) do
        if type(v) == "table" then
            out[k] = merge(v, type(extra) == "table" and extra[k] or nil)
        else
            out[k] = v
        end
    end
    if type(extra) == "table" then
        for k, v in pairs(extra) do
            if type(v) == "table" and type(out[k]) == "table" then
                out[k] = merge(out[k], v)
            else
                out[k] = v
            end
        end
    end
    return out
end

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 4)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.Parent = parent
    return s
end

local function new(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function textLabel(parent, text, size, color, font)
    return new("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color,
        TextSize = size or 12,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        AutomaticSize = Enum.AutomaticSize.None,
    }, parent)
end

local function getParent()
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end
    local ok, core = pcall(function() return game:GetService("CoreGui") end)
    if ok and core then return core end
    local player = Players.LocalPlayer
    if player then return player:WaitForChild("PlayerGui") end
    error("Matcha UI: could not find a GUI parent")
end

local function makeDraggable(handle, target)
    local dragging, dragInput, startPos, startFrame
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPos = input.Position
            startFrame = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - startPos
            target.Position = UDim2.new(startFrame.X.Scale, startFrame.X.Offset + delta.X, startFrame.Y.Scale, startFrame.Y.Offset + delta.Y)
        end
    end)
end

local function createIcon(parent, name, assets, theme, size)
    local asset = name and assets[name]
    if asset then
        local img = new("ImageLabel", {
            Name = "Icon", BackgroundTransparency = 1,
            Size = UDim2.fromOffset(size or 14, size or 14),
            Image = tostring(asset):find("rbxassetid://") and tostring(asset) or ("rbxassetid://" .. tostring(asset)),
            ImageColor3 = theme.Muted,
            ScaleType = Enum.ScaleType.Fit,
        }, parent)
        return img
    end
    local fallback = textLabel(parent, name and string.sub(name, 1, 1):upper() or "", size or 12, theme.Muted, Enum.Font.GothamMedium)
    fallback.Size = UDim2.fromOffset(size or 14, size or 14)
    fallback.TextXAlignment = Enum.TextXAlignment.Center
    return fallback
end

function MatchaUI.new(config)
    local self = setmetatable({}, MatchaUI)
    self.Config = merge(DEFAULTS, config or {})
    self.Theme = self.Config.Theme
    self.IconAssets = self.Config.IconAssets or {}
    self.Sections = {}
    self._connections = {}
    self._destroyed = false

    local parent = getParent()
    local old = parent:FindFirstChild("MatchaUI")
    if old then pcall(function() old:Destroy() end) end

    local gui = new("ScreenGui", {
        Name = "MatchaUI", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    }, parent)
    self.Gui = gui

    local window = new("Frame", {
        Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = self.Config.Position, Size = UDim2.fromOffset(self.Config.Size.X, self.Config.Size.Y),
        BackgroundColor3 = self.Theme.Background, BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    self.Window = window
    stroke(window, self.Theme.Border, 1)

    local top = new("Frame", {
        Name = "Topbar", Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = self.Theme.Surface, BorderSizePixel = 0,
    }, window)
    self.Topbar = top
    local title = textLabel(top, self.Config.Name, 11, self.Theme.Text, Enum.Font.GothamSemibold)
    title.Position = UDim2.fromOffset(13, 0)
    title.Size = UDim2.new(1, -90, 1, 0)
    local close = new("TextButton", {
        Name = "Close", Text = "×", TextSize = 18, Font = Enum.Font.Gotham,
        TextColor3 = self.Theme.Muted, BackgroundTransparency = 1,
        Size = UDim2.fromOffset(34, 34), Position = UDim2.new(1, -34, 0, 0),
    }, top)
    close.MouseButton1Click:Connect(function() self:Destroy() end)
    makeDraggable(top, window)

    -- Main navigation row (categories/sections).
    local nav = new("Frame", {
        Name = "Navigation", Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = self.Theme.Background, BorderSizePixel = 0,
    }, window)
    self.Navigation = nav
    local navLayout = new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 3),
    }, nav)
    local navPad = new("UIPadding", {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}, nav)

    local subnav = new("Frame", {
        Name = "SubNavigation", Position = UDim2.fromOffset(0, 68), Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = self.Theme.Surface, BorderSizePixel = 0,
    }, window)
    self.SubNavigation = subnav
    new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4)}, subnav)
    new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 4)}, subnav)

    local content = new("Frame", {
        Name = "Content", Position = UDim2.fromOffset(0, 98), Size = UDim2.new(1, 0, 1, -120),
        BackgroundColor3 = self.Theme.Background, BorderSizePixel = 0,
    }, window)
    self.Content = content
    local footer = textLabel(window, "MATCHA  •  READY", 9, self.Theme.Muted, Enum.Font.Gotham)
    footer.Name = "Footer"
    footer.Position = UDim2.new(0, 12, 1, -19)
    footer.Size = UDim2.new(1, -24, 0, 14)
    self.Footer = footer

    self._navLayout = navLayout
    self._navButtons = {}
    self._activeSection = nil
    self._activeTab = nil
    self._contentLayout = nil

    -- Resize grip: window remains anchored by its top-left while resized.
    local grip = new("TextButton", {
        Name = "ResizeGrip", Text = "", BackgroundTransparency = 1,
        Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -16, 1, -16),
        AutoButtonColor = false,
    }, window)
    local gripMark = new("Frame", {BackgroundColor3 = self.Theme.Muted, BorderSizePixel = 0, Size = UDim2.fromOffset(7, 1), Position = UDim2.fromOffset(7, 11), Rotation = -45}, grip)
    local resizing, resizeStart, sizeStart
    grip.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            resizing, resizeStart, sizeStart = true, input.Position, window.AbsoluteSize
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - resizeStart
            window.Size = UDim2.fromOffset(math.max(480, sizeStart.X + delta.X), math.max(340, sizeStart.Y + delta.Y))
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then resizing = false end
    end)
    return self
end

function MatchaUI:CreateWindow(config)
    return MatchaUI.new(config)
end

function MatchaUI:_clearContent()
    for _, child in ipairs(self.Content:GetChildren()) do child:Destroy() end
end

function MatchaUI:_showTab(tab)
    self._activeTab = tab
    -- Detach every control before clearing the old tab container; controls are
    -- persistent instances and must survive switching between tabs.
    for _, section in ipairs(self.Sections) do
        for _, existingTab in ipairs(section.Tabs) do
            for _, control in ipairs(existingTab._controls) do
                control.Parent = nil
            end
        end
    end
    self:_clearContent()
    local holder = new("ScrollingFrame", {
        Name = "TabContent", BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
        ScrollBarImageColor3 = self.Theme.Muted,
    }, self.Content)
    new("UIGridLayout", {
        CellPadding = UDim2.fromOffset(10, 9),
        CellSize = UDim2.new(0.5, -15, 0, 48),
        FillDirectionMaxCells = 2, SortOrder = Enum.SortOrder.LayoutOrder,
    }, holder)
    new("UIPadding", {PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12)}, holder)
    tab._holder = holder
    for _, control in ipairs(tab._controls) do
        control.Parent = holder
    end
end

function MatchaUI:_selectSection(section)
    self._activeSection = section
    for _, item in ipairs(self.Sections) do
        local b = item._button
        local active = item == section
        b.TextColor3 = active and self.Theme.Text or self.Theme.Muted
        b.BackgroundColor3 = active and self.Theme.AccentSoft or self.Theme.Background
        if item._underline then item._underline.Visible = active end
    end
    for _, child in ipairs(self.SubNavigation:GetChildren()) do
        if child:IsA("GuiObject") and child.Name == "TabButton" then child:Destroy() end
    end
    for _, tab in ipairs(section.Tabs) do
        local b = new("TextButton", {
            Name = "TabButton", Text = tab.Name, TextSize = 10, Font = Enum.Font.GothamMedium,
            TextColor3 = self.Theme.Muted, BackgroundTransparency = 1,
            Size = UDim2.fromOffset(math.max(48, #tab.Name * 7 + 17), 22),
            AutoButtonColor = false,
        }, self.SubNavigation)
        tab._button = b
        b.MouseButton1Click:Connect(function()
            for _, t in ipairs(section.Tabs) do
                if t._button then t._button.TextColor3 = (t == tab) and self.Theme.Accent or self.Theme.Muted end
            end
            self:_showTab(tab)
        end)
    end
    local first = section.Tabs[1]
    if first then
        for _, tab in ipairs(section.Tabs) do if tab._button then tab._button.TextColor3 = (tab == first) and self.Theme.Accent or self.Theme.Muted end end
        self:_showTab(first)
    else
        self:_clearContent()
    end
end

function MatchaUI:CreateSection(config)
    assert(type(config) == "table" and config.Name, "CreateSection requires {Name = ...}")
    local section = {Name = config.Name, Icon = config.Icon, Tabs = {}, Window = self}
    table.insert(self.Sections, section)
    local width = math.max(62, #section.Name * 7 + (section.Icon and 27 or 15))
    local button = new("TextButton", {
        Name = "Section_" .. section.Name, Text = section.Name, TextSize = 10,
        Font = Enum.Font.GothamMedium, TextColor3 = self.Theme.Muted,
        BackgroundColor3 = self.Theme.Background, BorderSizePixel = 0,
        Size = UDim2.fromOffset(width, 26), AutoButtonColor = false,
        LayoutOrder = #self.Sections,
    }, self.Navigation)
    corner(button, 3)
    section._button = button
    local underline = new("Frame", {Name = "ActiveLine", BackgroundColor3 = self.Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(1, -12, 0, 2), Position = UDim2.new(0, 6, 1, -2), Visible = false}, button)
    section._underline = underline
    if config.Icon then
        local icon = createIcon(button, config.Icon, self.IconAssets, self.Theme, 12)
        icon.Position = UDim2.fromOffset(7, 7)
        button.TextXAlignment = Enum.TextXAlignment.Left
        button.Text = "   " .. section.Name
    end
    button.MouseButton1Click:Connect(function() self:_selectSection(section) end)
    if #self.Sections == 1 then self:_selectSection(section) end

    function section:CreateTab(tabConfig)
        assert(type(tabConfig) == "table" and tabConfig.Name, "CreateTab requires {Name = ...}")
        local tab = {Name = tabConfig.Name, Section = self, _controls = {}}
        table.insert(self.Tabs, tab)
        if self.Window._activeSection == self then
            self.Window:_selectSection(self)
        end
        function tab:_addControl(frame)
            table.insert(self._controls, frame)
            if self.Section.Window._activeTab == self and self._holder then frame.Parent = self._holder end
            return frame
        end
        function tab:CreateLabel(opts)
            opts = opts or {}
            local row = new("Frame", {BackgroundColor3 = self.Section.Window.Theme.Surface, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 34)}, nil)
            corner(row, 3); stroke(row, self.Section.Window.Theme.Border, 1)
            local label = textLabel(row, opts.Name or opts.Text or "Label", 10, self.Section.Window.Theme.Muted)
            label.Position = UDim2.fromOffset(10, 0); label.Size = UDim2.new(1, -20, 1, 0)
            return self:_addControl(row)
        end
        function tab:CreateButton(opts)
            opts = opts or {}
            local theme = self.Section.Window.Theme
            local row = new("TextButton", {Text = "", BackgroundColor3 = theme.Surface, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 34), AutoButtonColor = false}, nil)
            corner(row, 3); stroke(row, theme.Border, 1)
            local label = textLabel(row, opts.Name or "Button", 10, theme.Text)
            label.Position = UDim2.fromOffset(10, 0); label.Size = UDim2.new(1, -20, 1, 0)
            row.MouseButton1Click:Connect(function() if opts.Callback then task.spawn(opts.Callback) end end)
            row.MouseEnter:Connect(function() TweenService:Create(row, TweenInfo.new(.12), {BackgroundColor3 = theme.Surface2}):Play() end)
            row.MouseLeave:Connect(function() TweenService:Create(row, TweenInfo.new(.12), {BackgroundColor3 = theme.Surface}):Play() end)
            return self:_addControl(row)
        end
        function tab:CreateToggle(opts)
            opts = opts or {}
            local theme = self.Section.Window.Theme
            local value = opts.Default == true
            local row = new("TextButton", {Text = "", BackgroundColor3 = theme.Surface, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 34), AutoButtonColor = false}, nil)
            corner(row, 3); stroke(row, theme.Border, 1)
            local label = textLabel(row, opts.Name or "Toggle", 10, theme.Text); label.Position = UDim2.fromOffset(10, 0); label.Size = UDim2.new(1, -55, 1, 0)
            local track = new("Frame", {BackgroundColor3 = value and theme.Accent or theme.ToggleOff, BorderSizePixel = 0, Size = UDim2.fromOffset(27, 14), Position = UDim2.new(1, -38, .5, -7)}, row); corner(track, 8)
            local knob = new("Frame", {BackgroundColor3 = Color3.fromRGB(245,245,245), BorderSizePixel = 0, Size = UDim2.fromOffset(10,10), Position = value and UDim2.fromOffset(15,2) or UDim2.fromOffset(2,2)}, track); corner(knob, 8)
            local function set(v, fire)
                value = not not v
                TweenService:Create(track, TweenInfo.new(.12), {BackgroundColor3 = value and theme.Accent or theme.ToggleOff}):Play()
                TweenService:Create(knob, TweenInfo.new(.12), {Position = value and UDim2.fromOffset(15,2) or UDim2.fromOffset(2,2)}):Play()
                if fire and opts.Callback then task.spawn(opts.Callback, value) end
            end
            row.MouseButton1Click:Connect(function() set(not value, true) end)
            row.SetValue = function(_, v) set(v, true) end
            row.GetValue = function() return value end
            return self:_addControl(row)
        end
        function tab:CreateSlider(opts)
            opts = opts or {}
            local theme = self.Section.Window.Theme
            local min, max = opts.Min or 0, opts.Max or 100
            local value = math.clamp(opts.Default or min, min, max)
            local row = new("Frame", {BackgroundColor3 = theme.Surface, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 48)}, nil)
            corner(row, 3); stroke(row, theme.Border, 1)
            local label = textLabel(row, opts.Name or "Slider", 10, theme.Text); label.Position = UDim2.fromOffset(10, 3); label.Size = UDim2.new(1, -60, 0, 18)
            local valueLabel = textLabel(row, tostring(value), 9, theme.Muted); valueLabel.TextXAlignment = Enum.TextXAlignment.Right; valueLabel.Position = UDim2.new(1, -48, 0, 3); valueLabel.Size = UDim2.fromOffset(38, 18)
            local bar = new("Frame", {BackgroundColor3 = theme.ToggleOff, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 29), Size = UDim2.new(1, -20, 0, 5)}, row); corner(bar, 4)
            local fill = new("Frame", {BackgroundColor3 = theme.Accent, BorderSizePixel = 0, Size = UDim2.new((value-min)/math.max(max-min, .0001), 0, 1, 0)}, bar); corner(fill, 4)
            local knob = new("Frame", {BackgroundColor3 = theme.Text, BorderSizePixel = 0, Size = UDim2.fromOffset(9,9), AnchorPoint = Vector2.new(.5,.5), Position = UDim2.new((value-min)/math.max(max-min, .0001), 0, .5, 0)}, bar); corner(knob, 9)
            local dragging = false
            local function set(v, fire)
                value = math.clamp(v, min, max)
                local step = opts.Step or 1
                value = min + math.floor(((value-min)/step)+.5)*step
                local pct = (value-min)/math.max(max-min, .0001)
                fill.Size = UDim2.new(pct,0,1,0); knob.Position = UDim2.new(pct,0,.5,0); valueLabel.Text = tostring(value)
                if fire and opts.Callback then task.spawn(opts.Callback, value) end
            end
            local function update(input)
                local pct = math.clamp((input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X,1), 0, 1)
                set(min + (max-min)*pct, true)
            end
            bar.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; update(input) end end)
            UserInputService.InputChanged:Connect(function(input) if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then update(input) end end)
            UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
            row.SetValue = function(_, v) set(v, true) end; row.GetValue = function() return value end
            return self:_addControl(row)
        end
        function tab:CreateTextbox(opts)
            opts = opts or {}
            local theme = self.Section.Window.Theme
            local row = new("Frame", {BackgroundColor3 = theme.Surface, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 48)}, nil)
            corner(row, 3); stroke(row, theme.Border, 1)
            local label = textLabel(row, opts.Name or "Textbox", 10, theme.Text); label.Position = UDim2.fromOffset(10, 2); label.Size = UDim2.new(1, -20, 0, 17)
            local box = new("TextBox", {Text = opts.Default or "", PlaceholderText = opts.Placeholder or "Enter value...", ClearTextOnFocus = false, TextSize = 9, Font = Enum.Font.Gotham, TextColor3 = theme.Text, PlaceholderColor3 = theme.Muted, BackgroundColor3 = theme.Surface2, BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(9, 22), Size = UDim2.new(1, -18, 0, 20)}, row); corner(box, 2)
            new("UIPadding", {PaddingLeft = UDim.new(0,6), PaddingRight = UDim.new(0,6)}, box)
            box.FocusLost:Connect(function(enter) if opts.Callback then task.spawn(opts.Callback, box.Text, enter) end end)
            row.GetValue = function() return box.Text end; row.SetValue = function(_, v) box.Text = tostring(v) end
            return self:_addControl(row)
        end
        function tab:CreateDropdown(opts)
            opts = opts or {}
            local theme = self.Section.Window.Theme
            local options = opts.Options or {}
            local selected = opts.Default
            local row = new("TextButton", {Text = "", BackgroundColor3 = theme.Surface, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 38), AutoButtonColor = false}, nil)
            corner(row, 3); stroke(row, theme.Border, 1)
            local label = textLabel(row, opts.Name or "Dropdown", 9, theme.Muted); label.Position = UDim2.fromOffset(9, 1); label.Size = UDim2.new(1, -18, 0, 15)
            local valueLabel = textLabel(row, tostring(selected or "Select..."), 10, theme.Text); valueLabel.Position = UDim2.fromOffset(9, 16); valueLabel.Size = UDim2.new(1, -18, 0, 18)
            local index = 0
            row.MouseButton1Click:Connect(function()
                if #options == 0 then return end
                index = index % #options + 1; selected = options[index]; valueLabel.Text = tostring(selected)
                if opts.Callback then task.spawn(opts.Callback, selected) end
            end)
            row.GetValue = function() return selected end
            row.SetOptions = function(_, list) options = list or {}; index = 0; selected = nil; valueLabel.Text = "Select..." end
            return self:_addControl(row)
        end
        return tab
    end
    return section
end

function MatchaUI:Notify(opts)
    opts = opts or {}
    local theme = self.Theme
    local toast = new("Frame", {AnchorPoint = Vector2.new(1,0), Position = UDim2.new(1,-18,0,18), Size = UDim2.fromOffset(230,54), BackgroundColor3 = theme.Surface, BorderSizePixel = 0, ZIndex = 20}, self.Gui)
    corner(toast, 4); stroke(toast, theme.Border, 1)
    local title = textLabel(toast, opts.Title or "Matcha", 10, theme.Text, Enum.Font.GothamSemibold); title.Position = UDim2.fromOffset(10,5); title.Size = UDim2.new(1,-20,0,17); title.ZIndex = 21
    local body = textLabel(toast, opts.Content or opts.Description or "", 9, theme.Muted); body.Position = UDim2.fromOffset(10,23); body.Size = UDim2.new(1,-20,0,22); body.ZIndex = 21
    task.delay(opts.Duration or 3, function() if toast.Parent then toast:Destroy() end end)
    return toast
end

function MatchaUI:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    if self.Gui then self.Gui:Destroy() end
end

return MatchaUI
