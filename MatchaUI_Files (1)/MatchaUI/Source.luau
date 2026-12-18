--[[
    Matcha UI
    Executor-loaded Roblox Luau UI library.
    Load the raw source with: loadstring(game:HttpGet(RAW_URL))()

    Icons:
    Roblox ImageLabels cannot display remote SVG URLs directly. Pass a Roblox
    uploaded image asset ID for each Lucide icon through Config.IconAssets.
    The icon names remain Lucide names, e.g. "layout-dashboard".
]]

local Matcha = {}
Matcha.__index = Matcha

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local DEFAULT_THEME = {
    Background = Color3.fromRGB(15, 15, 17),
    Surface = Color3.fromRGB(21, 21, 24),
    SurfaceHover = Color3.fromRGB(32, 30, 34),
    SurfaceActive = Color3.fromRGB(43, 36, 44),
    Border = Color3.fromRGB(48, 46, 51),
    Text = Color3.fromRGB(238, 236, 240),
    Muted = Color3.fromRGB(143, 139, 148),
    Accent = Color3.fromRGB(231, 119, 185),
    Success = Color3.fromRGB(115, 207, 151),
}

local function make(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    make("UICorner", { CornerRadius = UDim.new(0, radius or 7) }, parent)
end

local function stroke(parent, color, transparency)
    return make("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = 1,
    }, parent)
end

local function tween(object, properties, duration)
    TweenService:Create(object, TweenInfo.new(duration or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties):Play()
end

local function normalizeIcon(icon)
    if typeof(icon) == "number" then
        return "rbxassetid://" .. icon
    end
    if typeof(icon) == "string" then
        if string.match(icon, "^rbxassetid://") then
            return icon
        end
    end
    return nil
end

local function createIcon(parent, iconName, assets, size, color)
    local image = make("ImageLabel", {
        Name = "Icon",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(size or 16, size or 16),
        Image = "",
        ImageColor3 = color or DEFAULT_THEME.Muted,
        ScaleType = Enum.ScaleType.Fit,
    }, parent)

    local asset = assets and assets[iconName]
    local imageId = normalizeIcon(asset)
    if imageId then
        image.Image = imageId
        image.Visible = true
    else
        image.Visible = false
    end
    return image
end

local function addPadding(parent, left, right, top, bottom)
    make("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, parent)
end

local function makeText(parent, text, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color or DEFAULT_THEME.Text,
        TextSize = size or 13,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        AutomaticSize = Enum.AutomaticSize.None,
    }, parent)
end

local function callback(options, ...)
    if options and typeof(options.Callback) == "function" then
        task.spawn(options.Callback, ...)
    end
end

function Matcha.new(config)
    config = config or {}
    local self = setmetatable({}, Matcha)
    self.Config = config
    self.Theme = config.Theme or DEFAULT_THEME
    self.IconAssets = config.IconAssets or {}
    self.Sections = {}
    self.ActiveSection = nil
    self.ActiveTab = nil
    self._destroyed = false

    self._connections = {}

    -- Prefer the executor's hidden GUI, then CoreGui, then PlayerGui.
    -- Try parenting each candidate safely because executor permissions differ.
    local guiName = config.GuiName or "MatchaUI"
    local candidates = {}
    if typeof(gethui) == "function" then
        local ok, hiddenGui = pcall(gethui)
        if ok and typeof(hiddenGui) == "Instance" then
            table.insert(candidates, hiddenGui)
        end
    end
    local coreOk, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if coreOk and coreGui then
        table.insert(candidates, coreGui)
    end
    local player = Players.LocalPlayer
    if player then
        local playerGuiOk, playerGui = pcall(function()
            return player:WaitForChild("PlayerGui", 5)
        end)
        if playerGuiOk and playerGui then
            table.insert(candidates, playerGui)
        end
    end

    local gui
    local lastError
    for _, candidate in ipairs(candidates) do
        local ok, result = pcall(function()
            local previous = candidate:FindFirstChild(guiName)
            if previous then previous:Destroy() end
            return make("ScreenGui", {
                Name = guiName,
                ResetOnSpawn = false,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                IgnoreGuiInset = true,
            }, candidate)
        end)
        if ok and result then
            gui = result
            break
        end
        lastError = result
    end
    assert(gui, "Matcha UI could not create its ScreenGui. Check executor GUI permissions. " .. tostring(lastError or "No valid GUI parent found."))
    self.Gui = gui

    local window = make("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = config.Position or UDim2.fromScale(0.5, 0.5),
        Size = config.Size or UDim2.fromOffset(690, 490),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    corner(window, 9)
    stroke(window, self.Theme.Border, 0)
    self.Window = window

    local topbar = make("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
    }, window)
    self.Topbar = topbar

    local brand = makeText(topbar, config.Name or "MATCHA", 12, self.Theme.Text, Enum.Font.GothamBold)
    brand.Position = UDim2.fromOffset(16, 0)
    brand.Size = UDim2.new(0, 120, 1, 0)

    local close = make("TextButton", {
        Name = "Close",
        Text = "×",
        TextSize = 22,
        Font = Enum.Font.Gotham,
        TextColor3 = self.Theme.Muted,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(38, 38),
        Position = UDim2.new(1, -42, 0, 2),
        AutoButtonColor = false,
    }, topbar)
    close.MouseButton1Click:Connect(function()
        self:Destroy()
    end)
    close.MouseEnter:Connect(function() tween(close, {TextColor3 = self.Theme.Accent}) end)
    close.MouseLeave:Connect(function() tween(close, {TextColor3 = self.Theme.Muted}) end)

    local dragArea = make("Frame", {
        Name = "DragArea",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(130, 0),
        Size = UDim2.new(1, -180, 1, 0),
    }, topbar)
    local dragging, dragStart, startPosition
    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = window.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            window.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end))

    local sectionBar = make("Frame", {
        Name = "SectionBar",
        Position = UDim2.fromOffset(0, 42),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.None,
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
    }, window)
    addPadding(sectionBar, 12, 12, 5, 7)
    local sectionLayout = make("UIGridLayout", {
        Name = "SectionGrid",
        CellSize = UDim2.new(0.2, -5, 0, 31),
        CellPadding = UDim2.fromOffset(6, 5),
        FillDirectionMaxCells = 5,
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
    }, sectionBar)
    self.SectionBar = sectionBar
    self.SectionLayout = sectionLayout
    sectionLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        if self._destroyed then return end
        sectionBar.Size = UDim2.new(1, 0, 0, sectionLayout.AbsoluteContentSize.Y + 12)
        self:_refreshLayout()
    end)

    local tabBar = make("Frame", {
        Name = "TabBar",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
    }, window)
    addPadding(tabBar, 14, 14, 5, 5)
    local tabLayout = make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabBar)
    self.TabBar = tabBar
    self.TabLayout = tabLayout

    local content = make("ScrollingFrame", {
        Name = "Content",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = self.Theme.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, window)
    addPadding(content, 14, 14, 14, 14)
    local columns = make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, content)
    self.Content = content
    self.Columns = columns

    self:_refreshLayout()
    return self
end

function Matcha:_refreshLayout()
    if not self.Window then return end
    local sectionHeight = self.SectionBar.AbsoluteSize.Y
    self.TabBar.Position = UDim2.fromOffset(0, 42 + sectionHeight)
    self.Content.Position = UDim2.fromOffset(0, 42 + sectionHeight + 42)
    self.Content.Size = UDim2.new(1, 0, 1, -(42 + sectionHeight + 42))
end

function Matcha:_refreshSectionGrid()
    local count = #self.Sections
    local columns = math.min(math.max(count, 1), 5)
    self.SectionLayout.FillDirection = Enum.FillDirection.Horizontal
    self.SectionLayout.FillDirectionMaxCells = 5
    self.SectionLayout.CellSize = UDim2.new(1 / columns, -((columns - 1) * 6 / columns) - 1, 0, 31)
    -- The layout's AbsoluteContentSize signal updates the section bar height
    -- and shifts the tab/content regions whenever wrapping changes.
    task.defer(function()
        if self.SectionBar and self.SectionLayout then
            self.SectionBar.Size = UDim2.new(1, 0, 0, self.SectionLayout.AbsoluteContentSize.Y + 12)
            self:_refreshLayout()
        end
    end)
end

function Matcha:_clearContent()
    -- Detach cached tab columns instead of destroying them. Destroying them
    -- made returning to a previously visited tab attempt to reparent dead UI.
    for _, child in ipairs(self.Content:GetChildren()) do
        if child:IsA("Frame") and child.Name == "Column" then
            child.Parent = nil
        end
    end
end

function Matcha:_selectTab(tab)
    if self._destroyed then return end
    self.ActiveTab = tab
    self:_clearContent()
    for _, item in ipairs(tab.Columns) do
        item.Frame.Parent = self.Content
    end
    for _, other in ipairs(tab.Section.Tabs) do
        if other.Button then
            local active = other == tab
            other.Button.BackgroundColor3 = active and self.Theme.SurfaceActive or self.Theme.Surface
            other.Button.TextColor3 = active and self.Theme.Accent or self.Theme.Muted
        end
    end
end

function Matcha:_selectSection(section)
    if self._destroyed then return end
    self.ActiveSection = section
    for _, other in ipairs(self.Sections) do
        local active = other == section
        other.Button.BackgroundColor3 = active and self.Theme.SurfaceActive or self.Theme.SurfaceHover
        other.Button.TextColor3 = active and self.Theme.Accent or self.Theme.Muted
    end
    for _, child in ipairs(self.TabBar:GetChildren()) do
        if child:IsA("GuiObject") then child:Destroy() end
    end
    for _, tab in ipairs(section.Tabs) do
        self:_mountTabButton(tab)
    end
    if section.Tabs[1] then
        self:_selectTab(section.Tabs[1])
    else
        self:_clearContent()
    end
end

function Matcha:_mountTabButton(tab)
    local button = make("TextButton", {
        Name = tab.Name .. "Tab",
        Text = tab.Name,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextColor3 = self.Theme.Muted,
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 30),
        AutoButtonColor = false,
    }, self.TabBar)
    addPadding(button, 11, 11, 0, 0)
    corner(button, 5)
    tab.Button = button
    button.MouseButton1Click:Connect(function() self:_selectTab(tab) end)
end

function Matcha:CreateSection(options)
    assert(typeof(options) == "table" and options.Name, "CreateSection requires a Name")
    local section = {
        Name = options.Name,
        Icon = options.Icon,
        Tabs = {},
        Window = self,
    }
    table.insert(self.Sections, section)

    local button = make("TextButton", {
        Name = options.Name .. "Section",
        Text = "",
        BackgroundColor3 = self.Theme.SurfaceHover,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Size = UDim2.new(0, 100, 0, 31),
    }, self.SectionBar)
    corner(button, 5)
    section.Button = button
    local icon = createIcon(button, options.Icon, self.IconAssets, 15, self.Theme.Muted)
    icon.Position = UDim2.new(0, 10, 0.5, -7)
    local label = makeText(button, options.Name, 11, self.Theme.Muted, Enum.Font.GothamMedium)
    label.Position = UDim2.new(0, icon.Visible and 31 or 10, 0, 0)
    label.Size = UDim2.new(1, -((icon.Visible and 31 or 10) + 7), 1, 0)
    label.TextTruncate = Enum.TextTruncate.AtEnd
    section.Label = label
    button.MouseButton1Click:Connect(function() self:_selectSection(section) end)

    self:_refreshSectionGrid()
    if not self.ActiveSection then self:_selectSection(section) end

    function section:CreateTab(tabOptions)
        return self.Window:_createTab(self, tabOptions)
    end
    return section
end

function Matcha:_createTab(section, options)
    assert(typeof(options) == "table" and options.Name, "CreateTab requires a Name")
    local tab = {
        Name = options.Name,
        Icon = options.Icon,
        Section = section,
        Window = self,
        Columns = {},
    }
    table.insert(section.Tabs, tab)
    function tab:CreateSection(sectionOptions)
        return self.Window:_createFeatureSection(self, sectionOptions)
    end
    function tab:CreateButton(controlOptions) return self.Window:_createButton(self, controlOptions) end
    function tab:CreateToggle(controlOptions) return self.Window:_createToggle(self, controlOptions) end
    function tab:CreateSlider(controlOptions) return self.Window:_createSlider(self, controlOptions) end
    function tab:CreateDropdown(controlOptions) return self.Window:_createDropdown(self, controlOptions) end
    function tab:CreateTextbox(controlOptions) return self.Window:_createTextbox(self, controlOptions) end
    function tab:CreateLabel(controlOptions) return self.Window:_createLabel(self, controlOptions) end

    if self.ActiveSection == section then
        self:_mountTabButton(tab)
        if #section.Tabs == 1 then self:_selectTab(tab) end
    end
    return tab
end

function Matcha:_getColumn(tab, side)
    side = side or "Left"
    local column = tab._columns and tab._columns[side]
    if column then return column end
    tab._columns = tab._columns or {}
    local frame = make("Frame", {
        Name = "Column",
        BackgroundTransparency = 1,
        Size = UDim2.new(0.5, -6, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = side == "Left" and 1 or 2,
    }, nil)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, frame)
    column = {Frame = frame, Tab = tab}
    tab._columns[side] = column
    table.insert(tab.Columns, column)
    self:_refreshColumns(tab)
    if self.ActiveTab == tab then frame.Parent = self.Content end
    return column
end

function Matcha:_refreshColumns(tab)
    local count = #tab.Columns
    local width = count > 1 and UDim2.new(0.5, -6, 0, 0) or UDim2.new(1, 0, 0, 0)
    for _, item in ipairs(tab.Columns) do
        item.Frame.Size = width
    end
end

function Matcha:_makeCard(tab, options)
    options = options or {}
    local column = self:_getColumn(tab, options.Side)
    local card = make("Frame", {
        Name = options.Name or "FeatureSection",
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, column.Frame)
    corner(card, 7)
    stroke(card, self.Theme.Border, 0.15)
    addPadding(card, 12, 12, 10, 10)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, card)
    return card
end

function Matcha:_createFeatureSection(tab, options)
    options = options or {}
    local card = self:_makeCard(tab, options)
    local title = makeText(card, options.Name or "Section", 12, self.Theme.Text, Enum.Font.GothamBold)
    title.Size = UDim2.new(1, 0, 0, 18)
    return {Frame = card, Tab = tab}
end

function Matcha:_resolveParent(tab, options)
    if options and options.Parent and options.Parent.Frame then return options.Parent.Frame end
    if options and options.Parent and options.Parent:IsA("GuiObject") then return options.Parent end
    return self:_makeCard(tab, {Name = options and options.Name or "Feature"})
end

function Matcha:_controlRow(parent, height)
    local row = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, height or 30),
    }, parent)
    return row
end

function Matcha:_createButton(tab, options)
    options = options or {}
    local parent = self:_resolveParent(tab, options)
    local row = self:_controlRow(parent, 31)
    local button = make("TextButton", {
        Name = options.Name or "Button",
        Text = options.Name or "Button",
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextColor3 = self.Theme.Text,
        BackgroundColor3 = self.Theme.SurfaceHover,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        AutoButtonColor = false,
    }, row)
    corner(button, 5)
    button.MouseEnter:Connect(function() tween(button, {BackgroundColor3 = self.Theme.SurfaceActive}) end)
    button.MouseLeave:Connect(function() tween(button, {BackgroundColor3 = self.Theme.SurfaceHover}) end)
    button.MouseButton1Click:Connect(function() callback(options) end)
    return button
end

function Matcha:_createToggle(tab, options)
    options = options or {}
    local parent = self:_resolveParent(tab, options)
    local row = self:_controlRow(parent, 30)
    local label = makeText(row, options.Name or "Toggle", 12, self.Theme.Text)
    label.Size = UDim2.new(1, -55, 1, 0)
    local switch = make("TextButton", {
        Text = "",
        BackgroundColor3 = self.Theme.Border,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(34, 18),
        Position = UDim2.new(1, -34, 0.5, -9),
        AutoButtonColor = false,
    }, row)
    corner(switch, 9)
    local knob = make("Frame", {
        BackgroundColor3 = Color3.fromRGB(245, 245, 245),
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(12, 12),
        Position = UDim2.fromOffset(3, 3),
    }, switch)
    corner(knob, 6)
    local value = options.Default == true
    local function setValue(nextValue, fireCallback)
        value = nextValue == true
        tween(switch, {BackgroundColor3 = value and self.Theme.Accent or self.Theme.Border})
        tween(knob, {Position = value and UDim2.new(1, -15, 0, 3) or UDim2.fromOffset(3, 3)})
        if fireCallback ~= false then callback(options, value) end
    end
    switch.MouseButton1Click:Connect(function() setValue(not value, true) end)
    setValue(value, false)
    return {Set = setValue, Get = function() return value end, Instance = switch}
end

function Matcha:_createSlider(tab, options)
    options = options or {}
    local parent = self:_resolveParent(tab, options)
    local holder = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 47)}, parent)
    local title = makeText(holder, options.Name or "Slider", 12, self.Theme.Text)
    title.Size = UDim2.new(1, -55, 0, 18)
    local min = options.Min or 0
    local max = options.Max or 100
    local value = math.clamp(options.Default or min, min, max)
    local valueText = makeText(holder, tostring(value), 11, self.Theme.Muted)
    valueText.Size = UDim2.fromOffset(48, 18)
    valueText.Position = UDim2.new(1, -48, 0, 0)
    valueText.TextXAlignment = Enum.TextXAlignment.Right
    local track = make("Frame", {
        BackgroundColor3 = self.Theme.Border,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 29),
        Size = UDim2.new(1, 0, 0, 5),
    }, holder)
    corner(track, 4)
    local fill = make("Frame", {BackgroundColor3 = self.Theme.Accent, BorderSizePixel = 0, Size = UDim2.new((value-min)/math.max(max-min, 1), 0, 1, 0)}, track)
    corner(fill, 4)
    local hit = make("TextButton", {BackgroundTransparency = 1, Text = "", Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 22)}, holder)
    local dragging = false
    local function setValue(nextValue, fireCallback)
        value = math.clamp(tonumber(nextValue) or min, min, max)
        local ratio = (value - min) / math.max(max - min, 1)
        fill.Size = UDim2.new(ratio, 0, 1, 0)
        valueText.Text = tostring(value)
        if fireCallback ~= false then callback(options, value) end
    end
    local function update(input)
        local ratio = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local raw = min + (max - min) * ratio
        local step = math.max(tonumber(options.Step) or 1, 0.000001)
        setValue(min + math.floor((raw - min) / step + 0.5) * step, true)
    end
    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
        end
    end)
    table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then update(input) end
    end))
    table.insert(self._connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end))
    setValue(value, false)
    return {Set = function(nextValue) setValue(nextValue, true) end, Get = function() return value end}
end

function Matcha:_createDropdown(tab, options)
    options = options or {}
    local parent = self:_resolveParent(tab, options)
    local holder = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 53)}, parent)
    local label = makeText(holder, options.Name or "Dropdown", 12, self.Theme.Text)
    label.Size = UDim2.new(1, 0, 0, 17)
    local button = make("TextButton", {
        Text = options.Default or "Select...",
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextColor3 = self.Theme.Muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundColor3 = self.Theme.SurfaceHover,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 21),
        Size = UDim2.new(1, 0, 0, 29),
        AutoButtonColor = false,
    }, holder)
    addPadding(button, 9, 9, 0, 0)
    corner(button, 5)
    local expanded = false
    local selected = options.Default
    local function closeList()
        for _, child in ipairs(holder:GetChildren()) do
            if child.Name == "OptionsList" then child:Destroy() end
        end
        expanded = false
        holder.Size = UDim2.new(1, 0, 0, 53)
    end
    button.MouseButton1Click:Connect(function()
        if expanded then closeList() return end
        expanded = true
        local choices = options.Options or {}
        local list = make("Frame", {
            Name = "OptionsList",
            BackgroundColor3 = self.Theme.SurfaceHover,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, 53),
            Size = UDim2.new(1, 0, 0, math.min(#choices * 27, 135)),
            ZIndex = 5,
        }, holder)
        corner(list, 5)
        make("UIListLayout", {Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder}, list)
        holder.Size = UDim2.new(1, 0, 0, 53 + list.Size.Y.Offset + 4)
        for index, choice in ipairs(choices) do
            local optionButton = make("TextButton", {
                Text = tostring(choice),
                TextSize = 11,
                Font = Enum.Font.Gotham,
                TextColor3 = self.Theme.Text,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 26),
                LayoutOrder = index,
                ZIndex = 6,
            }, list)
            optionButton.MouseButton1Click:Connect(function()
                selected = choice
                button.Text = tostring(choice)
                closeList()
                callback(options, choice)
            end)
        end
    end)
    return {
        Get = function() return selected end,
        Set = function(value)
            selected = value
            button.Text = tostring(value)
            callback(options, value)
        end,
    }
end

function Matcha:_createTextbox(tab, options)
    options = options or {}
    local parent = self:_resolveParent(tab, options)
    local holder = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52)}, parent)
    local label = makeText(holder, options.Name or "Textbox", 12, self.Theme.Text)
    label.Size = UDim2.new(1, 0, 0, 17)
    local input = make("TextBox", {
        Text = options.Default or "",
        PlaceholderText = options.Placeholder or "Enter text...",
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextColor3 = self.Theme.Text,
        PlaceholderColor3 = self.Theme.Muted,
        ClearTextOnFocus = false,
        BackgroundColor3 = self.Theme.SurfaceHover,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 21),
        Size = UDim2.new(1, 0, 0, 29),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)
    addPadding(input, 9, 9, 0, 0)
    corner(input, 5)
    input.FocusLost:Connect(function(enterPressed) callback(options, input.Text, enterPressed) end)
    return input
end

function Matcha:_createLabel(tab, options)
    options = options or {}
    local parent = self:_resolveParent(tab, options)
    local label = makeText(parent, options.Text or options.Name or "Label", 12, self.Theme.Muted)
    label.Size = UDim2.new(1, 0, 0, 20)
    return label
end

function Matcha:Notify(options)
    options = options or {}
    local toast = make("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -18, 1, 30),
        Size = UDim2.fromOffset(250, 65),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        ZIndex = 20,
    }, self.Gui)
    corner(toast, 7)
    stroke(toast, self.Theme.Border)
    local title = makeText(toast, options.Title or "Matcha UI", 12, self.Theme.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(12, 8)
    title.Size = UDim2.new(1, -24, 0, 18)
    local body = makeText(toast, options.Content or "", 11, self.Theme.Muted)
    body.Position = UDim2.fromOffset(12, 29)
    body.Size = UDim2.new(1, -24, 0, 25)
    tween(toast, {Position = UDim2.new(1, -18, 1, -18)})
    task.delay(options.Duration or 3, function()
        if toast.Parent then
            tween(toast, {Position = UDim2.new(1, -18, 1, 30)})
            task.wait(0.2)
            toast:Destroy()
        end
    end)
end

function Matcha:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    for _, connection in ipairs(self._connections or {}) do
        if connection.Connected then
            connection:Disconnect()
        end
    end
    table.clear(self._connections or {})
    if self.Gui then self.Gui:Destroy() end
end

function Matcha:CreateWindow(config)
    return Matcha.new(config)
end

local PublicAPI = {}

function PublicAPI:CreateWindow(config)
    return Matcha.new(config)
end

-- Also allow Matcha.CreateWindow({...}) with dot syntax.
PublicAPI.CreateWindow = function(first, second)
    local config = second or first
    return Matcha.new(config)
end

return PublicAPI
