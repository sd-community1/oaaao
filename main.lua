--[[
    ====================================================================
    NOVA UI — Premium Script Interface Library
    Version: 1.0.1
    License: Ethical & Legitimate UI Tools Only
    Description: Complete, Themeable, Responsive Luau UI Library
    ====================================================================
]]

local Nova = {
    Version = "1.0.1",
    Name = "Nova UI",
    Flags = {},
    Windows = {},
    ThemeRegistry = {},
    CurrentTheme = "Dark",
    CustomAccent = nil,
    Connections = {},
    _Setters = {},
    Destroyed = false,
}

--// ====================================================================
--// 1. SERVICES & COMPATIBILITY LAYER
--// ====================================================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local MemoryStorage = {}

local Compat = {}

function Compat.GetGuiParent()
    if typeof(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and typeof(res) == "Instance" then
            return res
        end
    end

    local okCore, testCore = pcall(function()
        local probe = Instance.new("Folder")
        probe.Name = "__NovaProbe"
        probe.Parent = CoreGui
        probe:Destroy()
        return CoreGui
    end)
    if okCore and testCore then
        return CoreGui
    end

    if LocalPlayer then
        return LocalPlayer:WaitForChild("PlayerGui")
    end

    return CoreGui
end

function Compat.ProtectGui(gui)
    if typeof(syn) == "table" and typeof(syn.protect_gui) == "function" then
        pcall(syn.protect_gui, gui)
    elseif typeof(protect_gui) == "function" then
        pcall(protect_gui, gui)
    end
end

function Compat.HasFileSystem()
    return typeof(writefile) == "function"
        and typeof(readfile) == "function"
        and typeof(isfile) == "function"
end

function Compat.EnsureFolder(folderName)
    if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
        local ok, exists = pcall(isfolder, folderName)
        if ok and not exists then
            pcall(makefolder, folderName)
        end
    end
end

function Compat.SaveData(path, content)
    if Compat.HasFileSystem() then
        local ok = pcall(writefile, path, content)
        if ok then return true end
    end
    MemoryStorage[path] = content
    return true
end

function Compat.LoadData(path)
    if Compat.HasFileSystem() then
        local okExists, exists = pcall(isfile, path)
        if okExists and exists then
            local okRead, data = pcall(readfile, path)
            if okRead then return data end
        end
    end
    return MemoryStorage[path]
end

function Compat.ResolveAsset(source)
    if typeof(source) ~= "string" or source == "" then
        return ""
    end
    if string.sub(source, 1, 13) == "rbxassetid://"
        or string.sub(source, 1, 11) == "rbxthumb://"
        or string.sub(source, 1, 10) == "rbxasset://" then
        return source
    end
    if tonumber(source) then
        return "rbxassetid://" .. source
    end
    if typeof(getcustomasset) == "function" and Compat.HasFileSystem() and string.sub(source, 1, 4) == "http" then
        local okHttp, body = pcall(function()
            return game:HttpGet(source)
        end)
        if okHttp and typeof(body) == "string" and #body > 0 then
            Compat.EnsureFolder("NovaUI_Cache")
            local fileName = "NovaUI_Cache/" .. HttpService:GenerateGUID(false) .. ".png"
            local okWrite = pcall(writefile, fileName, body)
            if okWrite then
                local okAsset, assetId = pcall(getcustomasset, fileName)
                if okAsset and typeof(assetId) == "string" then
                    return assetId
                end
            end
        end
    end
    return ""
end

--// ====================================================================
--// 2. THEME SYSTEM & COLOR PALETTES
--// ====================================================================
Nova.Themes = {
    Dark = {
        Background  = Color3.fromRGB(13, 14, 18),
        Sidebar     = Color3.fromRGB(17, 19, 25),
        Surface     = Color3.fromRGB(22, 24, 32),
        Card        = Color3.fromRGB(28, 31, 41),
        CardHover   = Color3.fromRGB(35, 39, 52),
        Border      = Color3.fromRGB(46, 51, 68),
        Accent      = Color3.fromRGB(124, 92, 255),
        AccentHover = Color3.fromRGB(142, 114, 255),
        AccentText  = Color3.fromRGB(255, 255, 255),
        Text        = Color3.fromRGB(240, 242, 248),
        SubText     = Color3.fromRGB(152, 160, 180),
        MutedText   = Color3.fromRGB(105, 112, 132),
        Success     = Color3.fromRGB(46, 204, 113),
        Warning     = Color3.fromRGB(245, 166, 35),
        Danger      = Color3.fromRGB(235, 87, 87),
        Info        = Color3.fromRGB(66, 153, 225),
        ToggleOff   = Color3.fromRGB(52, 57, 74),
        InputBg     = Color3.fromRGB(18, 20, 27),
    },
    Midnight = {
        Background  = Color3.fromRGB(9, 12, 18),
        Sidebar     = Color3.fromRGB(13, 17, 26),
        Surface     = Color3.fromRGB(18, 23, 35),
        Card        = Color3.fromRGB(24, 30, 46),
        CardHover   = Color3.fromRGB(31, 39, 58),
        Border      = Color3.fromRGB(42, 53, 78),
        Accent      = Color3.fromRGB(59, 130, 246),
        AccentHover = Color3.fromRGB(96, 165, 250),
        AccentText  = Color3.fromRGB(255, 255, 255),
        Text        = Color3.fromRGB(238, 244, 255),
        SubText     = Color3.fromRGB(148, 163, 184),
        MutedText   = Color3.fromRGB(100, 116, 139),
        Success     = Color3.fromRGB(34, 197, 94),
        Warning     = Color3.fromRGB(234, 179, 8),
        Danger      = Color3.fromRGB(239, 68, 68),
        Info        = Color3.fromRGB(56, 189, 248),
        ToggleOff   = Color3.fromRGB(48, 59, 82),
        InputBg     = Color3.fromRGB(14, 18, 28),
    },
    Crimson = {
        Background  = Color3.fromRGB(15, 11, 13),
        Sidebar     = Color3.fromRGB(21, 15, 18),
        Surface     = Color3.fromRGB(28, 20, 24),
        Card        = Color3.fromRGB(36, 25, 30),
        CardHover   = Color3.fromRGB(46, 32, 38),
        Border      = Color3.fromRGB(64, 42, 50),
        Accent      = Color3.fromRGB(225, 65, 95),
        AccentHover = Color3.fromRGB(244, 88, 116),
        AccentText  = Color3.fromRGB(255, 255, 255),
        Text        = Color3.fromRGB(248, 240, 242),
        SubText     = Color3.fromRGB(184, 152, 160),
        MutedText   = Color3.fromRGB(132, 102, 110),
        Success     = Color3.fromRGB(46, 204, 113),
        Warning     = Color3.fromRGB(245, 166, 35),
        Danger      = Color3.fromRGB(235, 87, 87),
        Info        = Color3.fromRGB(66, 153, 225),
        ToggleOff   = Color3.fromRGB(70, 48, 56),
        InputBg     = Color3.fromRGB(20, 14, 17),
    },
    Light = {
        Background  = Color3.fromRGB(242, 244, 248),
        Sidebar     = Color3.fromRGB(234, 237, 243),
        Surface     = Color3.fromRGB(255, 255, 255),
        Card        = Color3.fromRGB(248, 249, 252),
        CardHover   = Color3.fromRGB(238, 241, 247),
        Border      = Color3.fromRGB(214, 220, 230),
        Accent      = Color3.fromRGB(109, 40, 217),
        AccentHover = Color3.fromRGB(124, 58, 237),
        AccentText  = Color3.fromRGB(255, 255, 255),
        Text        = Color3.fromRGB(24, 27, 36),
        SubText     = Color3.fromRGB(92, 100, 118),
        MutedText   = Color3.fromRGB(138, 146, 164),
        Success     = Color3.fromRGB(22, 163, 74),
        Warning     = Color3.fromRGB(217, 119, 6),
        Danger      = Color3.fromRGB(220, 38, 38),
        Info        = Color3.fromRGB(37, 99, 235),
        ToggleOff   = Color3.fromRGB(196, 203, 216),
        InputBg     = Color3.fromRGB(238, 240, 245),
    }
}

function Nova:GetTheme()
    local base = self.Themes[self.CurrentTheme] or self.Themes.Dark
    if self.CustomAccent then
        local copy = {}
        for k, v in pairs(base) do
            copy[k] = v
        end
        copy.Accent = self.CustomAccent
        copy.AccentHover = Color3.new(
            math.min(1, self.CustomAccent.R * 1.12),
            math.min(1, self.CustomAccent.G * 1.12),
            math.min(1, self.CustomAccent.B * 1.12)
        )
        return copy
    end
    return base
end

--// ====================================================================
--// 3. ANIMATION & UI UTILITIES
--// ====================================================================
local function Tween(instance, duration, props, style, direction)
    if not instance or not instance.Parent then return nil end
    local info = TweenInfo.new(
        duration or 0.18,
        style or Enum.EasingStyle.Quad,
        direction or Enum.EasingDirection.Out
    )
    local ok, tw = pcall(function()
        return TweenService:Create(instance, info, props)
    end)
    if ok and tw then
        tw:Play()
        return tw
    else
        for k, v in pairs(props) do
            pcall(function() instance[k] = v end)
        end
        return nil
    end
end

local function BindTheme(instance, property, themeKey)
    local theme = Nova:GetTheme()
    if theme[themeKey] then
        pcall(function()
            instance[property] = theme[themeKey]
        end)
    end
    table.insert(Nova.ThemeRegistry, {
        Instance = instance,
        Property = property,
        Key = themeKey
    })
    return instance
end

function Nova:SetTheme(themeName)
    if not self.Themes[themeName] then return false end
    self.CurrentTheme = themeName
    local theme = self:GetTheme()
    for i = #self.ThemeRegistry, 1, -1 do
        local entry = self.ThemeRegistry[i]
        if entry.Instance and entry.Instance.Parent then
            if theme[entry.Key] then
                Tween(entry.Instance, 0.22, { [entry.Property] = theme[entry.Key] })
            end
        else
            table.remove(self.ThemeRegistry, i)
        end
    end
    return true
end

function Nova:SetAccent(color)
    if typeof(color) ~= "Color3" then return false end
    self.CustomAccent = color
    local theme = self:GetTheme()
    for i = #self.ThemeRegistry, 1, -1 do
        local entry = self.ThemeRegistry[i]
        if entry.Instance and entry.Instance.Parent then
            if entry.Key == "Accent" or entry.Key == "AccentHover" then
                Tween(entry.Instance, 0.22, { [entry.Property] = theme[entry.Key] })
            end
        else
            table.remove(self.ThemeRegistry, i)
        end
    end
    return true
end

local function Create(className, props, children)
    local inst = Instance.new(className)
    if props then
        for k, v in pairs(props) do
            if k ~= "Parent" then
                inst[k] = v
            end
        end
        if props.Parent then
            inst.Parent = props.Parent
        end
    end
    if children then
        for _, child in ipairs(children) do
            child.Parent = inst
        end
    end
    return inst
end

local function AddCorner(parent, radius)
    return Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
        Parent = parent
    })
end

local function AddStroke(parent, themeKey, thickness, transparency)
    local stroke = Create("UIStroke", {
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent
    })
    BindTheme(stroke, "Color", themeKey or "Border")
    return stroke
end

local function AddPadding(parent, top, right, bottom, left)
    return Create("UIPadding", {
        PaddingTop = UDim.new(0, top or 8),
        PaddingRight = UDim.new(0, right or top or 8),
        PaddingBottom = UDim.new(0, bottom or top or 8),
        PaddingLeft = UDim.new(0, left or right or top or 8),
        Parent = parent
    })
end

local function RoundNumber(num, decimals)
    local mult = 10 ^ (decimals or 0)
    return math.floor(num * mult + 0.5) / mult
end

local function ColorToHex(c)
    return string.format("#%02X%02X%02X",
        math.clamp(math.floor(c.R * 255 + 0.5), 0, 255),
        math.clamp(math.floor(c.G * 255 + 0.5), 0, 255),
        math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
    )
end

local function HexToColor(hex)
    hex = string.gsub(hex, "#", "")
    if #hex == 6 then
        local r = tonumber(string.sub(hex, 1, 2), 16)
        local g = tonumber(string.sub(hex, 3, 4), 16)
        local b = tonumber(string.sub(hex, 5, 6), 16)
        if r and g and b then
            return Color3.fromRGB(r, g, b)
        end
    end
    return nil
end

local IconGlyphs = {
    home = "⌂",
    settings = "⚙",
    user = "👤",
    shield = "🛡",
    sliders = "🎛",
    code = "⌨",
    info = "ℹ",
    star = "★",
    folder = "📁",
    search = "🔍",
    bell = "🔔",
    palette = "🎨",
    eye = "👁",
    zap = "⚡",
    layers = "◫",
}

local function ResolveIcon(icon)
    if typeof(icon) ~= "string" then return "" end
    return IconGlyphs[string.lower(icon)] or icon
end

--// ====================================================================
--// 4. GLOBAL OVERLAY (NOTIFICATIONS, TOASTS, TOOLTIPS)
--// ====================================================================
local GlobalGui = Create("ScreenGui", {
    Name = "NovaUI_Overlay",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 100,
    IgnoreGuiInset = true,
    Parent = Compat.GetGuiParent()
})
Compat.ProtectGui(GlobalGui)

local NotifyContainer = Create("Frame", {
    Name = "Notifications",
    Size = UDim2.new(0, 320, 1, -32),
    Position = UDim2.new(1, -16, 1, -16),
    AnchorPoint = Vector2.new(1, 1),
    BackgroundTransparency = 1,
    Parent = GlobalGui
})
Create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    Padding = UDim.new(0, 10),
    Parent = NotifyContainer
})

local ToastContainer = Create("Frame", {
    Name = "Toasts",
    Size = UDim2.new(0, 360, 0, 200),
    Position = UDim2.new(0.5, 0, 0, 20),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundTransparency = 1,
    Parent = GlobalGui
})
Create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Top,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    Padding = UDim.new(0, 8),
    Parent = ToastContainer
})

local TooltipFrame = Create("Frame", {
    Name = "Tooltip",
    Size = UDim2.new(0, 0, 0, 28),
    AutomaticSize = Enum.AutomaticSize.X,
    Visible = false,
    ZIndex = 200,
    Parent = GlobalGui
})
BindTheme(TooltipFrame, "BackgroundColor3", "Card")
AddCorner(TooltipFrame, 6)
AddStroke(TooltipFrame, "Border", 1)
AddPadding(TooltipFrame, 4, 10, 4, 10)

local TooltipLabel = Create("TextLabel", {
    Size = UDim2.new(0, 0, 1, 0),
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    Text = "",
    ZIndex = 201,
    Parent = TooltipFrame
})
BindTheme(TooltipLabel, "TextColor3", "Text")

local ActiveTooltipTarget = nil
local function AttachTooltip(target, text)
    if not text or text == "" then return end
    target.MouseEnter:Connect(function()
        ActiveTooltipTarget = target
        TooltipLabel.Text = text
        TooltipFrame.Visible = true
    end)
    target.MouseLeave:Connect(function()
        if ActiveTooltipTarget == target then
            ActiveTooltipTarget = nil
            TooltipFrame.Visible = false
        end
    end)
end

table.insert(Nova.Connections, UserInputService.InputChanged:Connect(function(input)
    if ActiveTooltipTarget and TooltipFrame.Visible and input.UserInputType == Enum.UserInputType.MouseMovement then
        local pos = UserInputService:GetMouseLocation()
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
        local w = TooltipFrame.AbsoluteSize.X
        local h = TooltipFrame.AbsoluteSize.Y
        local x = math.clamp(pos.X + 14, 8, vp.X - w - 8)
        local y = math.clamp(pos.Y + 18, 8, vp.Y - h - 8)
        TooltipFrame.Position = UDim2.fromOffset(x, y)
    end
end))

function Nova:Notify(opts)
    if self.Destroyed then return end
    opts = opts or {}
    local title = opts.Title or "Notification"
    local desc = opts.Description or ""
    local duration = opts.Duration or 3.5
    local nType = opts.Type or "Info"

    local accentKey = "Accent"
    if nType == "Success" then accentKey = "Success"
    elseif nType == "Warning" then accentKey = "Warning"
    elseif nType == "Danger" or nType == "Error" then accentKey = "Danger"
    elseif nType == "Info" then accentKey = "Info" end

    local holder = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = NotifyContainer
    })

    local card = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(1, 30, 0, 0),
        Parent = holder
    })
    BindTheme(card, "BackgroundColor3", "Surface")
    AddCorner(card, 10)
    AddStroke(card, "Border", 1)

    local bar = Create("Frame", {
        Size = UDim2.new(0, 4, 1, -16),
        Position = UDim2.new(0, 8, 0, 8),
        BorderSizePixel = 0,
        Parent = card
    })
    BindTheme(bar, "BackgroundColor3", accentKey)
    AddCorner(bar, 2)

    local content = Create("Frame", {
        Size = UDim2.new(1, -24, 0, 0),
        Position = UDim2.new(0, 20, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = card
    })
    AddPadding(content, 10, 12, 12, 4)
    Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 3),
        Parent = content
    })

    local titleLbl = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = title,
        Parent = content
    })
    BindTheme(titleLbl, "TextColor3", "Text")

    if desc ~= "" then
        local descLbl = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = desc,
            Parent = content
        })
        BindTheme(descLbl, "TextColor3", "SubText")
    end

    local progressBg = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        Position = UDim2.new(0, 0, 1, -2),
        BorderSizePixel = 0,
        BackgroundTransparency = 0.7,
        Parent = card
    })
    BindTheme(progressBg, "BackgroundColor3", "Border")

    local progressFill = Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BorderSizePixel = 0,
        Parent = progressBg
    })
    BindTheme(progressFill, "BackgroundColor3", accentKey)

    Tween(card, 0.28, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    Tween(progressFill, duration, { Size = UDim2.new(0, 0, 1, 0) }, Enum.EasingStyle.Linear)

    task.delay(duration, function()
        if card and card.Parent then
            local tw = Tween(card, 0.22, { Position = UDim2.new(1, 40, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            if tw then tw.Completed:Wait() end
            if holder and holder.Parent then
                holder:Destroy()
            end
        end
    end)
end

function Nova:Toast(opts)
    if self.Destroyed then return end
    opts = opts or {}
    local msg = opts.Message or opts.Text or "Action completed"
    local duration = opts.Duration or 2.5

    local pill = Create("Frame", {
        Size = UDim2.new(0, 0, 0, 34),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Parent = ToastContainer
    })
    BindTheme(pill, "BackgroundColor3", "Card")
    AddCorner(pill, 17)
    local stroke = AddStroke(pill, "Border", 1, 1)
    AddPadding(pill, 0, 16, 0, 16)

    local lbl = Create("TextLabel", {
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        Text = msg,
        TextTransparency = 1,
        Parent = pill
    })
    BindTheme(lbl, "TextColor3", "Text")

    Tween(pill, 0.2, { BackgroundTransparency = 0 })
    Tween(stroke, 0.2, { Transparency = 0 })
    Tween(lbl, 0.2, { TextTransparency = 0 })

    task.delay(duration, function()
        if pill and pill.Parent then
            Tween(pill, 0.2, { BackgroundTransparency = 1 })
            Tween(stroke, 0.2, { Transparency = 1 })
            local tw = Tween(lbl, 0.2, { TextTransparency = 1 })
            if tw then tw.Completed:Wait() end
            if pill and pill.Parent then
                pill:Destroy()
            end
        end
    end)
end

function Nova:Destroy()
    self.Destroyed = true
    for _, win in ipairs(self.Windows) do
        if win and win.Destroy then
            pcall(function() win:Destroy() end)
        end
    end
    for _, conn in ipairs(self.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    self.Connections = {}
    self.Windows = {}
    if GlobalGui and GlobalGui.Parent then
        GlobalGui:Destroy()
    end
end

--// ====================================================================
--// 5. MAIN WINDOW CONSTRUCTOR
--// ====================================================================
function Nova:CreateWindow(opts)
    opts = opts or {}
    local title = opts.Title or "Nova UI"
    local subtitle = opts.Subtitle or "Premium Interface"
    local defaultTheme = opts.Theme or "Dark"
    local toggleKey = opts.ToggleKey or Enum.KeyCode.RightControl
    local defaultSize = opts.Size or Vector2.new(660, 460)
    local minSize = opts.MinSize or Vector2.new(480, 340)

    if self.Themes[defaultTheme] then
        self.CurrentTheme = defaultTheme
    end
    if opts.Accent then
        self.CustomAccent = opts.Accent
    end

    local Screen = Create("ScreenGui", {
        Name = "NovaUI_" .. title,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        Parent = Compat.GetGuiParent()
    })
    Compat.ProtectGui(Screen)

    local OverlayLayer = Create("Frame", {
        Name = "OverlayLayer",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 50,
        Parent = Screen
    })

    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local initW = math.min(defaultSize.X, vp.X - 32)
    local initH = math.min(defaultSize.Y, vp.Y - 32)
    local sidebarWidth = (vp.X < 560) and 140 or 178

    local MainFrame = Create("Frame", {
        Name = "MainWindow",
        Size = UDim2.fromOffset(initW, initH),
        Position = UDim2.fromOffset(math.floor((vp.X - initW) / 2), math.floor((vp.Y - initH) / 2)),
        ClipsDescendants = true,
        Parent = Screen
    })
    BindTheme(MainFrame, "BackgroundColor3", "Background")
    AddCorner(MainFrame, 12)
    AddStroke(MainFrame, "Border", 1)

    local WinScale = Create("UIScale", {
        Scale = 0.94,
        Parent = MainFrame
    })
    Tween(WinScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    local WinConnections = {}
    local function TrackWinConn(conn)
        table.insert(WinConnections, conn)
        return conn
    end

    local Window = {
        Screen = Screen,
        MainFrame = MainFrame,
        Tabs = {},
        ActiveTab = nil,
        Visible = true,
        Minimized = false,
        ToggleKey = toggleKey,
        SavedSize = UDim2.fromOffset(initW, initH),
        ActiveDropdownClose = nil,
        SearchQuery = "",
    }
    table.insert(Nova.Windows, Window)

    function Window:CloseActiveDropdown()
        if self.ActiveDropdownClose then
            pcall(self.ActiveDropdownClose)
            self.ActiveDropdownClose = nil
        end
    end

    --// Topbar
    local Topbar = Create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 52),
        BorderSizePixel = 0,
        Parent = MainFrame
    })
    BindTheme(Topbar, "BackgroundColor3", "Sidebar")

    local TopDivider = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BorderSizePixel = 0,
        Parent = Topbar
    })
    BindTheme(TopDivider, "BackgroundColor3", "Border")

    local LogoBox = Create("Frame", {
        Size = UDim2.fromOffset(30, 30),
        Position = UDim2.new(0, 14, 0.5, -15),
        Parent = Topbar
    })
    BindTheme(LogoBox, "BackgroundColor3", "Accent")
    AddCorner(LogoBox, 8)

    local LogoInner = Create("Frame", {
        Size = UDim2.fromOffset(12, 12),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Rotation = 45,
        BorderSizePixel = 0,
        Parent = LogoBox
    })
    BindTheme(LogoInner, "BackgroundColor3", "AccentText")
    AddCorner(LogoInner, 2)

    local TitleLbl = Create("TextLabel", {
        Size = UDim2.new(0, 220, 0, 20),
        Position = UDim2.new(0, 54, 0, 8),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = title,
        Parent = Topbar
    })
    BindTheme(TitleLbl, "TextColor3", "Text")

    local SubLbl = Create("TextLabel", {
        Size = UDim2.new(0, 220, 0, 14),
        Position = UDim2.new(0, 54, 0, 28),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = subtitle,
        Parent = Topbar
    })
    BindTheme(SubLbl, "TextColor3", "SubText")

    local Controls = Create("Frame", {
        Size = UDim2.new(0, 108, 0, 28),
        Position = UDim2.new(1, -12, 0.5, -14),
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Parent = Topbar
    })
    Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 6),
        Parent = Controls
    })

    local function MakeControlBtn(symbol, hoverThemeKey, callback)
        local btn = Create("TextButton", {
            Size = UDim2.fromOffset(28, 28),
            AutoButtonColor = false,
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            Text = symbol,
            Parent = Controls
        })
        BindTheme(btn, "BackgroundColor3", "Card")
        BindTheme(btn, "TextColor3", "SubText")
        AddCorner(btn, 7)

        btn.MouseEnter:Connect(function()
            Tween(btn, 0.14, { BackgroundColor3 = Nova:GetTheme()[hoverThemeKey or "CardHover"] })
            Tween(btn, 0.14, { TextColor3 = Nova:GetTheme().Text })
        end)
        btn.MouseLeave:Connect(function()
            Tween(btn, 0.14, { BackgroundColor3 = Nova:GetTheme().Card })
            Tween(btn, 0.14, { TextColor3 = Nova:GetTheme().SubText })
        end)
        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    --// Body Container
    local Body = Create("Frame", {
        Name = "Body",
        Size = UDim2.new(1, 0, 1, -78),
        Position = UDim2.new(0, 0, 0, 52),
        BackgroundTransparency = 1,
        Parent = MainFrame
    })

    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, sidebarWidth, 1, 0),
        BorderSizePixel = 0,
        Parent = Body
    })
    BindTheme(Sidebar, "BackgroundColor3", "Sidebar")

    local SideDivider = Create("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BorderSizePixel = 0,
        Parent = Sidebar
    })
    BindTheme(SideDivider, "BackgroundColor3", "Border")

    local SearchWrap = Create("Frame", {
        Size = UDim2.new(1, -16, 0, 32),
        Position = UDim2.new(0, 8, 0, 10),
        Parent = Sidebar
    })
    BindTheme(SearchWrap, "BackgroundColor3", "InputBg")
    AddCorner(SearchWrap, 7)
    AddStroke(SearchWrap, "Border", 1)

    local SearchInput = Create("TextBox", {
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        PlaceholderText = "Search...",
        Text = "",
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = SearchWrap
    })
    BindTheme(SearchInput, "TextColor3", "Text")
    BindTheme(SearchInput, "PlaceholderColor3", "MutedText")

    local TabList = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -52),
        Position = UDim2.new(0, 0, 0, 50),
        BackgroundTransparency = 1,
        ScrollBarThickness = 2,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = Sidebar
    })
    BindTheme(TabList, "ScrollBarImageColor3", "Border")
    AddPadding(TabList, 4, 8, 8, 8)
    local TabListLayout = Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        Parent = TabList
    })
    TabListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        TabList.CanvasSize = UDim2.new(0, 0, 0, TabListLayout.AbsoluteContentSize.Y + 12)
    end)

    local ContentArea = Create("Frame", {
        Name = "ContentArea",
        Size = UDim2.new(1, -sidebarWidth, 1, 0),
        Position = UDim2.new(0, sidebarWidth, 0, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = Body
    })

    local Footer = Create("Frame", {
        Name = "Footer",
        Size = UDim2.new(1, 0, 0, 26),
        Position = UDim2.new(0, 0, 1, -26),
        BorderSizePixel = 0,
        Parent = MainFrame
    })
    BindTheme(Footer, "BackgroundColor3", "Sidebar")

    local FooterDiv = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 0, 0),
        BorderSizePixel = 0,
        Parent = Footer
    })
    BindTheme(FooterDiv, "BackgroundColor3", "Border")

    local FooterLeft = Create("TextLabel", {
        Size = UDim2.new(0.6, 0, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "Nova UI v" .. Nova.Version .. " • Ready",
        Parent = Footer
    })
    BindTheme(FooterLeft, "TextColor3", "MutedText")

    local FooterRight = Create("TextLabel", {
        Size = UDim2.new(0.35, -24, 1, 0),
        Position = UDim2.new(1, -24, 0, 0),
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = "Toggle: " .. toggleKey.Name,
        Parent = Footer
    })
    BindTheme(FooterRight, "TextColor3", "MutedText")

    local ResizeGrip = Create("TextButton", {
        Name = "ResizeGrip",
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.new(1, -2, 1, -2),
        AnchorPoint = Vector2.new(1, 1),
        BackgroundTransparency = 1,
        Text = "◢",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        Parent = Footer
    })
    BindTheme(ResizeGrip, "TextColor3", "MutedText")

    --// Dragging & Resizing Logic
    local dragging = false
    local dragStart, startPos
    Topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            Window:CloseActiveDropdown()
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
        end
    end)

    local resizing = false
    local resizeStart, resizeInitSize
    ResizeGrip.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not Window.Minimized then
            Window:CloseActiveDropdown()
            resizing = true
            resizeStart = input.Position
            resizeInitSize = MainFrame.AbsoluteSize
        end
    end)

    TrackWinConn(UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local curVp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
            if dragging then
                local delta = input.Position - dragStart
                local newX = math.clamp(startPos.X.Offset + delta.X, 4, math.max(4, curVp.X - MainFrame.AbsoluteSize.X - 4))
                local newY = math.clamp(startPos.Y.Offset + delta.Y, 4, math.max(4, curVp.Y - MainFrame.AbsoluteSize.Y - 4))
                MainFrame.Position = UDim2.fromOffset(newX, newY)
            elseif resizing then
                local delta = input.Position - resizeStart
                local maxW = curVp.X - MainFrame.AbsolutePosition.X - 8
                local maxH = curVp.Y - MainFrame.AbsolutePosition.Y - 8
                local newW = math.clamp(resizeInitSize.X + delta.X, minSize.X, math.max(minSize.X, maxW))
                local newH = math.clamp(resizeInitSize.Y + delta.Y, minSize.Y, math.max(minSize.Y, maxH))
                MainFrame.Size = UDim2.fromOffset(newW, newH)
                Window.SavedSize = MainFrame.Size
            end
        end
    end))

    TrackWinConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            resizing = false
        end
    end))

    --// Search Filter Helper (with empty section hiding)
    local function ApplySearchFilter(tab, rawQuery)
        if not tab then return end
        local q = string.lower(rawQuery or "")
        for _, item in ipairs(tab.Searchables) do
            if q == "" then
                item.Frame.Visible = true
            else
                item.Frame.Visible = string.find(string.lower(item.Keyword), q, 1, true) ~= nil
            end
        end
        for _, secInfo in ipairs(tab.Sections) do
            if q == "" then
                secInfo.Frame.Visible = true
            else
                local anyVisible = false
                for _, item in ipairs(secInfo.Items) do
                    if item.Visible then
                        anyVisible = true
                        break
                    end
                end
                secInfo.Frame.Visible = anyVisible
            end
        end
    end

    SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
        Window.SearchQuery = SearchInput.Text
        if Window.ActiveTab then
            ApplySearchFilter(Window.ActiveTab, Window.SearchQuery)
        end
    end)

    --// Modal Dialogs (Confirm & About)
    function Window:Confirm(cOpts)
        cOpts = cOpts or {}
        local backdrop = Create("TextButton", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.45,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 80,
            Parent = OverlayLayer
        })
        local modal = Create("Frame", {
            Size = UDim2.fromOffset(340, 165),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            ZIndex = 81,
            Parent = backdrop
        })
        BindTheme(modal, "BackgroundColor3", "Surface")
        AddCorner(modal, 12)
        AddStroke(modal, "Border", 1)
        AddPadding(modal, 16)

        local mTitle = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = cOpts.Title or "Confirm Action",
            ZIndex = 82,
            Parent = modal
        })
        BindTheme(mTitle, "TextColor3", "Text")

        local mMsg = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 56),
            Position = UDim2.new(0, 0, 0, 28),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            Text = cOpts.Message or "Are you sure you want to proceed?",
            ZIndex = 82,
            Parent = modal
        })
        BindTheme(mMsg, "TextColor3", "SubText")

        local btnRow = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 34),
            Position = UDim2.new(0, 0, 1, -34),
            BackgroundTransparency = 1,
            ZIndex = 82,
            Parent = modal
        })

        local cancelBtn = Create("TextButton", {
            Size = UDim2.new(0.48, 0, 1, 0),
            AutoButtonColor = false,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            Text = cOpts.CancelText or "Cancel",
            ZIndex = 83,
            Parent = btnRow
        })
        BindTheme(cancelBtn, "BackgroundColor3", "Card")
        BindTheme(cancelBtn, "TextColor3", "Text")
        AddCorner(cancelBtn, 8)

        local okBtn = Create("TextButton", {
            Size = UDim2.new(0.48, 0, 1, 0),
            Position = UDim2.new(0.52, 0, 0, 0),
            AutoButtonColor = false,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            Text = cOpts.ConfirmText or "Confirm",
            ZIndex = 83,
            Parent = btnRow
        })
        BindTheme(okBtn, "BackgroundColor3", "Accent")
        BindTheme(okBtn, "TextColor3", "AccentText")
        AddCorner(okBtn, 8)

        cancelBtn.MouseButton1Click:Connect(function()
            backdrop:Destroy()
            if cOpts.OnCancel then pcall(cOpts.OnCancel) end
        end)
        okBtn.MouseButton1Click:Connect(function()
            backdrop:Destroy()
            if cOpts.OnConfirm then pcall(cOpts.OnConfirm) end
        end)
    end

    function Window:ShowAbout()
        Window:Confirm({
            Title = "About " .. title,
            Message = string.format("%s (%s)\nPowered by Nova UI v%s\nEthical & Modular Script Interface Library.", title, subtitle, Nova.Version),
            ConfirmText = "Close",
            CancelText = "Notify Test",
            OnCancel = function()
                Nova:Notify({ Title = "Nova UI", Description = "Library is running smoothly!", Type = "Success", Duration = 3 })
            end
        })
    end

    MakeControlBtn("i", "CardHover", function()
        Window:ShowAbout()
    end)

    MakeControlBtn("—", "CardHover", function()
        Window:CloseActiveDropdown()
        Window.Minimized = not Window.Minimized
        if Window.Minimized then
            Window.SavedSize = MainFrame.Size
            Body.Visible = false
            Footer.Visible = false
            Tween(MainFrame, 0.22, { Size = UDim2.fromOffset(MainFrame.AbsoluteSize.X, 52) })
        else
            Tween(MainFrame, 0.22, { Size = Window.SavedSize })
            task.delay(0.12, function()
                if not Window.Minimized then
                    Body.Visible = true
                    Footer.Visible = true
                end
            end)
        end
    end)

    MakeControlBtn("✕", "Danger", function()
        Window:Confirm({
            Title = "Close Interface",
            Message = "Do you want to close " .. title .. "? You can also hide it using " .. Window.ToggleKey.Name .. ".",
            ConfirmText = "Close UI",
            CancelText = "Cancel",
            OnConfirm = function()
                Window:Destroy()
            end
        })
    end)

    --// Window Methods
    function Window:SetVisible(state)
        self.Visible = state == true
        self:CloseActiveDropdown()
        if self.Visible then
            MainFrame.Visible = true
            WinScale.Scale = 0.94
            Tween(WinScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        else
            local tw = Tween(WinScale, 0.14, { Scale = 0.94 })
            if tw then
                tw.Completed:Connect(function()
                    if not self.Visible then
                        MainFrame.Visible = false
                    end
                end)
            else
                MainFrame.Visible = false
            end
        end
    end

    function Window:Toggle()
        self:SetVisible(not self.Visible)
    end

    function Window:SetStatus(text)
        FooterLeft.Text = tostring(text)
    end

    function Window:Destroy()
        self:CloseActiveDropdown()
        for _, conn in ipairs(WinConnections) do
            pcall(function() conn:Disconnect() end)
        end
        WinConnections = {}
        if Screen and Screen.Parent then
            Screen:Destroy()
        end
    end

    function Window:SaveConfig(configName)
        configName = configName or "default"
        Compat.EnsureFolder("NovaUI_Configs")
        local data = {}
        for flag, val in pairs(Nova.Flags) do
            if typeof(val) == "Color3" then
                data[flag] = { __type = "Color3", hex = ColorToHex(val) }
            elseif typeof(val) == "EnumItem" then
                data[flag] = { __type = "KeyCode", name = val.Name }
            else
                data[flag] = val
            end
        end
        local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
        if ok then
            Compat.SaveData("NovaUI_Configs/" .. configName .. ".json", encoded)
            return true
        end
        return false
    end

    function Window:LoadConfig(configName)
        configName = configName or "default"
        local raw = Compat.LoadData("NovaUI_Configs/" .. configName .. ".json")
        if not raw then return false end
        local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
        if not ok or typeof(decoded) ~= "table" then return false end

        for flag, val in pairs(decoded) do
            if typeof(val) == "table" and val.__type == "Color3" then
                local c = HexToColor(val.hex)
                if c and Nova._Setters[flag] then
                    Nova._Setters[flag](c)
                end
            elseif typeof(val) == "table" and val.__type == "KeyCode" then
                local kc = Enum.KeyCode[val.name]
                if kc and Nova._Setters[flag] then
                    Nova._Setters[flag](kc)
                end
            else
                if Nova._Setters[flag] then
                    Nova._Setters[flag](val)
                end
            end
        end
        return true
    end

    TrackWinConn(UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == Window.ToggleKey then
            Window:Toggle()
        end
    end))

    --// ================================================================
    --// 6. TAB SYSTEM
    --// ================================================================
    function Window:CreateTab(tOpts)
        tOpts = tOpts or {}
        local tabName = tOpts.Name or "Tab"
        local tabIcon = ResolveIcon(tOpts.Icon or "")

        local TabBtn = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            Text = "",
            Parent = TabList
        })
        AddCorner(TabBtn, 8)

        local TabAccent = Create("Frame", {
            Size = UDim2.new(0, 3, 0, 18),
            Position = UDim2.new(0, 4, 0.5, -9),
            BorderSizePixel = 0,
            Visible = false,
            Parent = TabBtn
        })
        BindTheme(TabAccent, "BackgroundColor3", "Accent")
        AddCorner(TabAccent, 2)

        local TabLabel = Create("TextLabel", {
            Size = UDim2.new(1, -20, 1, 0),
            Position = UDim2.new(0, 14, 0, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = (tabIcon ~= "" and (tabIcon .. "  ") or "") .. tabName,
            Parent = TabBtn
        })
        BindTheme(TabLabel, "TextColor3", "SubText")

        local Page = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            Visible = false,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Parent = ContentArea
        })
        BindTheme(Page, "ScrollBarImageColor3", "Border")
        AddPadding(Page, 12, 14, 14, 14)

        local PageLayout = Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 12),
            Parent = Page
        })
        PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            Page.CanvasSize = UDim2.new(0, 0, 0, PageLayout.AbsoluteContentSize.Y + 24)
        end)
        Page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            Window:CloseActiveDropdown()
        end)

        local Tab = {
            Button = TabBtn,
            Accent = TabAccent,
            Label = TabLabel,
            Page = Page,
            Searchables = {},
            Sections = {}
        }
        table.insert(Window.Tabs, Tab)

        local function Activate()
            Window:CloseActiveDropdown()
            for _, t in ipairs(Window.Tabs) do
                t.Page.Visible = false
                t.Accent.Visible = false
                Tween(t.Button, 0.15, { BackgroundTransparency = 1 })
                Tween(t.Label, 0.15, { TextColor3 = Nova:GetTheme().SubText })
            end
            Window.ActiveTab = Tab
            Page.Visible = true
            TabAccent.Visible = true
            TabBtn.BackgroundColor3 = Nova:GetTheme().Card
            Tween(TabBtn, 0.15, { BackgroundTransparency = 0 })
            Tween(TabLabel, 0.15, { TextColor3 = Nova:GetTheme().Text })
            ApplySearchFilter(Tab, Window.SearchQuery)
        end

        function Tab:Select()
            Activate()
        end

        TabBtn.MouseButton1Click:Connect(Activate)
        TabBtn.MouseEnter:Connect(function()
            if Window.ActiveTab ~= Tab then
                TabBtn.BackgroundColor3 = Nova:GetTheme().Card
                Tween(TabBtn, 0.12, { BackgroundTransparency = 0.5 })
            end
        end)
        TabBtn.MouseLeave:Connect(function()
            if Window.ActiveTab ~= Tab then
                Tween(TabBtn, 0.12, { BackgroundTransparency = 1 })
            end
        end)

        if #Window.Tabs == 1 then
            Activate()
        end

        --// ============================================================
        --// 7. SECTION SYSTEM
        --// ============================================================
        function Tab:CreateSection(sOpts)
            sOpts = sOpts or {}
            local secName = sOpts.Name or "Section"

            local SecFrame = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Parent = Page
            })
            BindTheme(SecFrame, "BackgroundColor3", "Surface")
            AddCorner(SecFrame, 10)
            AddStroke(SecFrame, "Border", 1)
            AddPadding(SecFrame, 10, 12, 12, 12)

            Create("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 8),
                Parent = SecFrame
            })

            local SecTitle = Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 18),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = string.upper(secName),
                Parent = SecFrame
            })
            BindTheme(SecTitle, "TextColor3", "SubText")

            local secRecord = { Frame = SecFrame, Items = {} }
            table.insert(Tab.Sections, secRecord)

            local Section = {}

            local function RegisterSearchable(frame, keyword)
                table.insert(Tab.Searchables, { Frame = frame, Keyword = keyword or "" })
                table.insert(secRecord.Items, frame)
            end

            local function RegisterSetter(flag, fn)
                if flag and flag ~= "" then
                    Nova._Setters[flag] = fn
                end
            end

            --// --------------------------------------------------------
            --// COMPONENT 1: BUTTON
            --// --------------------------------------------------------
            function Section:CreateButton(bOpts)
                bOpts = bOpts or {}
                local name = bOpts.Name or "Button"
                local desc = bOpts.Description or ""
                local style = bOpts.Style or "Secondary"
                local disabled = bOpts.Disabled or false
                local callback = bOpts.Callback or function() end

                local bgKey = "Card"
                local textKey = "Text"
                if style == "Primary" or style == "Accent" then
                    bgKey = "Accent"
                    textKey = "AccentText"
                elseif style == "Danger" then
                    bgKey = "Danger"
                    textKey = "AccentText"
                end

                local Btn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, desc ~= "" and 50 or 36),
                    AutoButtonColor = false,
                    Text = "",
                    Parent = SecFrame
                })
                BindTheme(Btn, "BackgroundColor3", bgKey)
                AddCorner(Btn, 8)
                if style == "Secondary" then
                    AddStroke(Btn, "Border", 1)
                end
                AddPadding(Btn, 6, 12, 6, 12)
                AttachTooltip(Btn, bOpts.Tooltip)
                RegisterSearchable(Btn, name .. " " .. desc)

                local BtnScale = Create("UIScale", { Scale = 1, Parent = Btn })

                local Lbl = Create("TextLabel", {
                    Size = UDim2.new(1, -24, 0, 18),
                    Position = UDim2.new(0, 0, 0, desc ~= "" and 2 or 3),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamSemibold,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = name,
                    Parent = Btn
                })
                BindTheme(Lbl, "TextColor3", textKey)

                if desc ~= "" then
                    local DescLbl = Create("TextLabel", {
                        Size = UDim2.new(1, -24, 0, 14),
                        Position = UDim2.new(0, 0, 0, 22),
                        BackgroundTransparency = 1,
                        Font = Enum.Font.Gotham,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Text = desc,
                        Parent = Btn
                    })
                    BindTheme(DescLbl, "TextColor3", style == "Secondary" and "SubText" or "AccentText")
                    if style ~= "Secondary" then DescLbl.TextTransparency = 0.2 end
                end

                local Arrow = Create("TextLabel", {
                    Size = UDim2.new(0, 18, 1, 0),
                    Position = UDim2.new(1, 0, 0, 0),
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamBold,
                    TextSize = 13,
                    Text = "›",
                    Parent = Btn
                })
                BindTheme(Arrow, "TextColor3", textKey)

                Btn.MouseEnter:Connect(function()
                    if disabled then return end
                    local th = Nova:GetTheme()
                    local hoverCol = (bgKey == "Card") and th.CardHover or (bgKey == "Accent" and th.AccentHover or th.Danger)
                    Tween(Btn, 0.14, { BackgroundColor3 = hoverCol })
                end)
                Btn.MouseLeave:Connect(function()
                    local th = Nova:GetTheme()
                    Tween(Btn, 0.14, { BackgroundColor3 = th[bgKey] })
                    Tween(BtnScale, 0.1, { Scale = 1 })
                end)
                Btn.MouseButton1Down:Connect(function()
                    if disabled then return end
                    Tween(BtnScale, 0.08, { Scale = 0.975 })
                end)
                Btn.MouseButton1Up:Connect(function()
                    Tween(BtnScale, 0.1, { Scale = 1 })
                end)
                Btn.MouseButton1Click:Connect(function()
                    if disabled then return end
                    pcall(callback)
                end)

                local obj = {}
                function obj:SetText(newText) Lbl.Text = newText end
                function obj:SetDisabled(state)
                    disabled = state == true
                    Btn.BackgroundTransparency = disabled and 0.45 or 0
                end
                function obj:SetVisible(v) Btn.Visible = v end
                return obj
            end

            --// --------------------------------------------------------
            --// COMPONENT 2: TOGGLE
            --// --------------------------------------------------------
            function Section:CreateToggle(tOpts)
                tOpts = tOpts or {}
                local name = tOpts.Name or "Toggle"
                local state = tOpts.Default == true
                local flag = tOpts.Flag
                local callback = tOpts.Callback or function() end

                if flag then Nova.Flags[flag] = state end

                local Row = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 38),
                    AutoButtonColor = false,
                    Text = "",
                    Parent = SecFrame
                })
                BindTheme(Row, "BackgroundColor3", "Card")
                AddCorner(Row, 8)
                AddPadding(Row, 0, 12, 0, 12)
                AttachTooltip(Row, tOpts.Tooltip)
                RegisterSearchable(Row, name)

                local Lbl = Create("TextLabel", {
                    Size = UDim2.new(1, -56, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = name,
                    Parent = Row
                })
                BindTheme(Lbl, "TextColor3", "Text")

                local Track = Create("Frame", {
                    Size = UDim2.fromOffset(42, 22),
                    Position = UDim2.new(1, 0, 0.5, -11),
                    AnchorPoint = Vector2.new(1, 0),
                    Parent = Row
                })
                BindTheme(Track, "BackgroundColor3", state and "Accent" or "ToggleOff")
                AddCorner(Track, 11)

                local Knob = Create("Frame", {
                    Size = UDim2.fromOffset(16, 16),
                    Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = Track
                })
                AddCorner(Knob, 8)

                local function SetState(newVal, silent)
                    state = newVal == true
                    if flag then Nova.Flags[flag] = state end
                    local th = Nova:GetTheme()
                    Tween(Track, 0.18, { BackgroundColor3 = state and th.Accent or th.ToggleOff })
                    Tween(Knob, 0.18, { Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8) })
                    if not silent then
                        pcall(callback, state)
                    end
                end

                Row.MouseButton1Click:Connect(function()
                    SetState(not state)
                end)

                RegisterSetter(flag, function(v) SetState(v, false) end)

                local obj = {}
                function obj:Set(v, silent) SetState(v, silent) end
                function obj:Get() return state end
                function obj:SetVisible(v) Row.Visible = v end
                return obj
            end

            --// --------------------------------------------------------
            --// COMPONENT 3: SLIDER
            --// --------------------------------------------------------
            function Section:CreateSlider(sOpts)
                sOpts = sOpts or {}
                local name = sOpts.Name or "Slider"
                local min = sOpts.Min or 0
                local max = sOpts.Max or 100
                local increment = sOpts.Increment or 1
                local decimals = sOpts.Decimals or (increment < 1 and 2 or 0)
                local current = math.clamp(sOpts.Default or min, min, max)
                local suffix = sOpts.Suffix or ""
                local flag = sOpts.Flag
                local callback = sOpts.Callback or function() end

                if flag then Nova.Flags[flag] = current end

                local Card = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 54),
                    Parent = SecFrame
                })
                BindTheme(Card, "BackgroundColor3", "Card")
                AddCorner(Card, 8)
                AddPadding(Card, 8, 12, 8, 12)
                AttachTooltip(Card, sOpts.Tooltip)
                RegisterSearchable(Card, name)

                local Lbl = Create("TextLabel", {
                    Size = UDim2.new(0.7, 0, 0, 18),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = name,
                    Parent = Card
                })
                BindTheme(Lbl, "TextColor3", "Text")

                local ValLbl = Create("TextLabel", {
                    Size = UDim2.new(0.3, 0, 0, 18),
                    Position = UDim2.new(1, 0, 0, 0),
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamBold,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Text = tostring(current) .. suffix,
                    Parent = Card
                })
                BindTheme(ValLbl, "TextColor3", "Accent")

                local TrackBtn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 18),
                    Position = UDim2.new(0, 0, 1, -16),
                    BackgroundTransparency = 1,
                    Text = "",
                    Parent = Card
                })

                local TrackBg = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 6),
                    Position = UDim2.new(0, 0, 0.5, -3),
                    Parent = TrackBtn
                })
                BindTheme(TrackBg, "BackgroundColor3", "ToggleOff")
                AddCorner(TrackBg, 3)

                local initPct = (max == min) and 0 or ((current - min) / (max - min))
                local Fill = Create("Frame", {
                    Size = UDim2.new(initPct, 0, 1, 0),
                    Parent = TrackBg
                })
                BindTheme(Fill, "BackgroundColor3", "Accent")
                AddCorner(Fill, 3)

                local Thumb = Create("Frame", {
                    Size = UDim2.fromOffset(14, 14),
                    Position = UDim2.new(initPct, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = TrackBg
                })
                AddCorner(Thumb, 7)

                local function SetValue(val, silent)
                    val = math.clamp(val, min, max)
                    local stepped = math.floor((val - min) / increment + 0.5) * increment + min
                    current = RoundNumber(math.clamp(stepped, min, max), decimals)
                    if flag then Nova.Flags[flag] = current end

                    local pct = (max == min) and 0 or ((current - min) / (max - min))
                    Fill.Size = UDim2.new(pct, 0, 1, 0)
                    Thumb.Position = UDim2.new(pct, 0, 0.5, 0)
                    ValLbl.Text = tostring(current) .. suffix
                    if not silent then
                        pcall(callback, current)
                    end
                end

                local sliding = false
                local function UpdateFromInput(input)
                    local relX = math.clamp((input.Position.X - TrackBg.AbsolutePosition.X) / math.max(1, TrackBg.AbsoluteSize.X), 0, 1)
                    SetValue(min + (max - min) * relX)
                end

                TrackBtn.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = true
                        UpdateFromInput(input)
                    end
                end)
                TrackWinConn(UserInputService.InputChanged:Connect(function(input)
                    if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        UpdateFromInput(input)
                    end
                end))
                TrackWinConn(UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = false
                    end
                end))

                RegisterSetter(flag, function(v) SetValue(v, false) end)

                local obj = {}
                function obj:Set(v, silent) SetValue(v, silent) end
                function obj:Get() return current end
                function obj:SetVisible(v) Card.Visible = v end
                return obj
            end

            --// --------------------------------------------------------
            --// COMPONENT 4: DROPDOWN
            --// --------------------------------------------------------
            function Section:CreateDropdown(dOpts)
                dOpts = dOpts or {}
                local name = dOpts.Name or "Dropdown"
                local options = dOpts.Options or {}
                local multi = dOpts.Multi == true
                local flag = dOpts.Flag
                local callback = dOpts.Callback or function() end

                local selected = multi and {} or (dOpts.Default or options[1] or "None")
                if multi and typeof(dOpts.Default) == "table" then
                    for _, v in ipairs(dOpts.Default) do
                        selected[v] = true
                    end
                end
                if flag then Nova.Flags[flag] = selected end

                local function FormatSelected()
                    if not multi then
                        return tostring(selected)
                    end
                    local list = {}
                    for _, opt in ipairs(options) do
                        if selected[opt] then table.insert(list, opt) end
                    end
                    if #list == 0 then return "None" end
                    return table.concat(list, ", ")
                end

                local Row = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 40),
                    AutoButtonColor = false,
                    Text = "",
                    Parent = SecFrame
                })
                BindTheme(Row, "BackgroundColor3", "Card")
                AddCorner(Row, 8)
                AddPadding(Row, 0, 12, 0, 12)
                AttachTooltip(Row, dOpts.Tooltip)
                RegisterSearchable(Row, name)

                local Lbl = Create("TextLabel", {
                    Size = UDim2.new(0.45, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = name,
                    Parent = Row
                })
                BindTheme(Lbl, "TextColor3", "Text")

                local ValLbl = Create("TextLabel", {
                    Size = UDim2.new(0.55, -20, 1, 0),
                    Position = UDim2.new(1, -20, 0, 0),
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Text = FormatSelected(),
                    Parent = Row
                })
                BindTheme(ValLbl, "TextColor3", "SubText")

                local Chevron = Create("TextLabel", {
                    Size = UDim2.new(0, 16, 1, 0),
                    Position = UDim2.new(1, 0, 0, 0),
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamBold,
                    TextSize = 11,
                    Text = "▾",
                    Parent = Row
                })
                BindTheme(Chevron, "TextColor3", "SubText")

                local activeMenu = nil
                local activeBackdrop = nil

                local function CloseMenu()
                    if activeMenu then activeMenu:Destroy() activeMenu = nil end
                    if activeBackdrop then activeBackdrop:Destroy() activeBackdrop = nil end
                    Chevron.Text = "▾"
                    if Window.ActiveDropdownClose == CloseMenu then
                        Window.ActiveDropdownClose = nil
                    end
                end

                local function OpenMenu()
                    Window:CloseActiveDropdown()
                    Window.ActiveDropdownClose = CloseMenu
                    Chevron.Text = "▴"

                    activeBackdrop = Create("TextButton", {
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        Text = "",
                        ZIndex = 60,
                        Parent = OverlayLayer
                    })
                    activeBackdrop.MouseButton1Click:Connect(CloseMenu)

                    local absPos = Row.AbsolutePosition
                    local absSize = Row.AbsoluteSize
                    local curVp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
                    local menuH = math.min(#options * 30 + 12, 190)

                    local posY = absPos.Y + absSize.Y + 4
                    if posY + menuH > curVp.Y - 8 then
                        posY = math.max(8, absPos.Y - menuH - 4)
                    end

                    activeMenu = Create("ScrollingFrame", {
                        Size = UDim2.fromOffset(absSize.X, 0),
                        Position = UDim2.fromOffset(absPos.X, posY),
                        BorderSizePixel = 0,
                        ScrollBarThickness = 2,
                        CanvasSize = UDim2.new(0, 0, 0, #options * 30 + 8),
                        ZIndex = 61,
                        Parent = OverlayLayer
                    })
                    BindTheme(activeMenu, "BackgroundColor3", "Surface")
                    AddCorner(activeMenu, 8)
                    AddStroke(activeMenu, "Border", 1)
                    AddPadding(activeMenu, 6, 6, 6, 6)
                    Create("UIListLayout", {
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Padding = UDim.new(0, 2),
                        Parent = activeMenu
                    })

                    for _, opt in ipairs(options) do
                        local isSel = multi and (selected[opt] == true) or (selected == opt)
                        local optBtn = Create("TextButton", {
                            Size = UDim2.new(1, 0, 0, 28),
                            AutoButtonColor = false,
                            Font = isSel and Enum.Font.GothamBold or Enum.Font.Gotham,
                            TextSize = 12,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            Text = (isSel and "✓  " or "    ") .. tostring(opt),
                            ZIndex = 62,
                            Parent = activeMenu
                        })
                        BindTheme(optBtn, "BackgroundColor3", isSel and "Card" or "Surface")
                        BindTheme(optBtn, "TextColor3", isSel and "Accent" or "Text")
                        AddCorner(optBtn, 6)

                        optBtn.MouseButton1Click:Connect(function()
                            if multi then
                                selected[opt] = not selected[opt]
                                local nowSel = selected[opt] == true
                                optBtn.Text = (nowSel and "✓  " or "    ") .. tostring(opt)
                                optBtn.Font = nowSel and Enum.Font.GothamBold or Enum.Font.Gotham
                                BindTheme(optBtn, "TextColor3", nowSel and "Accent" or "Text")
                                ValLbl.Text = FormatSelected()
                                if flag then Nova.Flags[flag] = selected end
                                pcall(callback, selected)
                            else
                                selected = opt
                                ValLbl.Text = FormatSelected()
                                if flag then Nova.Flags[flag] = selected end
                                CloseMenu()
                                pcall(callback, selected)
                            end
                        end)
                    end

                    Tween(activeMenu, 0.16, { Size = UDim2.fromOffset(absSize.X, menuH) })
                end

                Row.MouseButton1Click:Connect(function()
                    if activeMenu then CloseMenu() else OpenMenu() end
                end)

                RegisterSetter(flag, function(v)
                    selected = v
                    ValLbl.Text = FormatSelected()
                    pcall(callback, selected)
                end)

                local obj = {}
                function obj:Set(v, silent)
                    selected = v
                    if flag then Nova.Flags[flag] = selected end
                    ValLbl.Text = FormatSelected()
                    if not silent then pcall(callback, selected) end
                end
                function obj:Refresh(newOpts)
                    options = newOpts or {}
                    CloseMenu()
                end
                function obj:Get() return selected end
                function obj:SetVisible(v) Row.Visible = v end
                return obj
            end

            --// --------------------------------------------------------
            --// COMPONENT 5: TEXTBOX
            --// --------------------------------------------------------
            function Section:CreateTextbox(tbOpts)
                tbOpts = tbOpts or {}
                local name = tbOpts.Name or "Input"
                local placeholder = tbOpts.Placeholder or "Enter text..."
                local numeric = tbOpts.Numeric == true
                local flag = tbOpts.Flag
                local callback = tbOpts.Callback or function() end

                local Card = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 40),
                    Parent = SecFrame
                })
                BindTheme(Card, "BackgroundColor3", "Card")
                AddCorner(Card, 8)
                AddPadding(Card, 0, 10, 0, 12)
                AttachTooltip(Card, tbOpts.Tooltip)
                RegisterSearchable(Card, name)

                local Lbl = Create("TextLabel", {
                    Size = UDim2.new(0.42, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = name,
                    Parent = Card
                })
                BindTheme(Lbl, "TextColor3", "Text")

                local InputWrap = Create("Frame", {
                    Size = UDim2.new(0.56, 0, 0, 28),
                    Position = UDim2.new(1, 0, 0.5, -14),
                    AnchorPoint = Vector2.new(1, 0),
                    Parent = Card
                })
                BindTheme(InputWrap, "BackgroundColor3", "InputBg")
                AddCorner(InputWrap, 6)
                local stroke = AddStroke(InputWrap, "Border", 1)

                local Box = Create("TextBox", {
                    Size = UDim2.new(1, -14, 1, 0),
                    Position = UDim2.new(0, 7, 0, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    PlaceholderText = placeholder,
                    Text = tbOpts.Default or "",
                    ClearTextOnFocus = tbOpts.ClearOnFocus == true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = InputWrap
                })
                BindTheme(Box, "TextColor3", "Text")
                BindTheme(Box, "PlaceholderColor3", "MutedText")

                if flag then Nova.Flags[flag] = Box.Text end

                Box.Focused:Connect(function()
                    Tween(stroke, 0.15, { Color = Nova:GetTheme().Accent })
                end)
                Box.FocusLost:Connect(function()
                    Tween(stroke, 0.15, { Color = Nova:GetTheme().Border })
                    if numeric then
                        Box.Text = string.gsub(Box.Text, "[^%d%.%-]", "")
                    end
                    if flag then Nova.Flags[flag] = Box.Text end
                    pcall(callback, Box.Text)
                end)

                RegisterSetter(flag, function(v)
                    Box.Text = tostring(v)
                    if flag then Nova.Flags[flag] = Box.Text end
                    pcall(callback, Box.Text)
                end)

                local obj = {}
                function obj:Set(v) Box.Text = tostring(v) end
                function obj:Get() return Box.Text end
                function obj:SetVisible(v) Card.Visible = v end
                return obj
            end

            --// --------------------------------------------------------
            --// COMPONENT 6: KEYBIND
            --// --------------------------------------------------------
            function Section:CreateKeybind(kOpts)
                kOpts = kOpts or {}
                local name = kOpts.Name or "Keybind"
                local currentKey = kOpts.Default or Enum.KeyCode.F
                local flag = kOpts.Flag
                local callback = kOpts.Callback or function() end
                local listening = false

                if flag then Nova.Flags[flag] = currentKey end

                local Row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 38),
                    Parent = SecFrame
                })
                BindTheme(Row, "BackgroundColor3", "Card")
                AddCorner(Row, 8)
                AddPadding(Row, 0, 10, 0, 12)
                AttachTooltip(Row, kOpts.Tooltip)
                RegisterSearchable(Row, name)

                local Lbl = Create("TextLabel", {
                    Size = UDim2.new(1, -90, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = name,
                    Parent = Row
                })
                BindTheme(Lbl, "TextColor3", "Text")

                local KeyBtn = Create("TextButton", {
                    Size = UDim2.new(0, 78, 0, 26),
                    Position = UDim2.new(1, 0, 0.5, -13),
                    AnchorPoint = Vector2.new(1, 0),
                    AutoButtonColor = false,
                    Font = Enum.Font.GothamBold,
                    TextSize = 11,
                    Text = currentKey and currentKey.Name or "None",
                    Parent = Row
                })
                BindTheme(KeyBtn, "BackgroundColor3", "InputBg")
                BindTheme(KeyBtn, "TextColor3", "Accent")
                AddCorner(KeyBtn, 6)
                AddStroke(KeyBtn, "Border", 1)

                KeyBtn.MouseButton1Click:Connect(function()
                    listening = true
                    KeyBtn.Text = "..."
                end)

                TrackWinConn(UserInputService.InputBegan:Connect(function(input, gp)
                    if listening then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            listening = false
                            if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Escape then
                                currentKey = nil
                                KeyBtn.Text = "None"
                            elseif input.KeyCode == Window.ToggleKey then
                                KeyBtn.Text = currentKey and currentKey.Name or "None"
                                Nova:Toast({ Message = "Key reserved for Window Toggle", Duration = 2 })
                            else
                                currentKey = input.KeyCode
                                KeyBtn.Text = currentKey.Name
                            end
                            if flag then Nova.Flags[flag] = currentKey end
                        end
                    elseif not gp and currentKey and input.KeyCode == currentKey then
                        pcall(callback, currentKey)
                    end
                end))

                RegisterSetter(flag, function(v)
                    currentKey = v
                    KeyBtn.Text = currentKey and currentKey.Name or "None"
                end)

                local obj = {}
                function obj:Set(kc)
                    currentKey = kc
                    if flag then Nova.Flags[flag] = currentKey end
                    KeyBtn.Text = currentKey and currentKey.Name or "None"
                end
                function obj:Get() return currentKey end
                function obj:SetVisible(v) Row.Visible = v end
                return obj
            end

            --// --------------------------------------------------------
            --// COMPONENT 7: COLOR PICKER
            --// --------------------------------------------------------
            function Section:CreateColorPicker(cOpts)
                cOpts = cOpts or {}
                local name = cOpts.Name or "Color"
                local defaultColor = cOpts.Default or Color3.fromRGB(124, 92, 255)
                local current = defaultColor
                local flag = cOpts.Flag
                local callback = cOpts.Callback or function() end

                if flag then Nova.Flags[flag] = current end
                local h, s, v = Color3.toHSV(current)

                local Container = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 38),
                    ClipsDescendants = true,
                    Parent = SecFrame
                })
                BindTheme(Container, "BackgroundColor3", "Card")
                AddCorner(Container, 8)
                AttachTooltip(Container, cOpts.Tooltip)
                RegisterSearchable(Container, name)

                local Header = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 38),
                    BackgroundTransparency = 1,
                    Text = "",
                    Parent = Container
                })
                AddPadding(Header, 0, 12, 0, 12)

                local Lbl = Create("TextLabel", {
                    Size = UDim2.new(1, -60, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = name,
                    Parent = Header
                })
                BindTheme(Lbl, "TextColor3", "Text")

                local Preview = Create("Frame", {
                    Size = UDim2.fromOffset(36, 20),
                    Position = UDim2.new(1, 0, 0.5, -10),
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundColor3 = current,
                    Parent = Header
                })
                AddCorner(Preview, 5)
                AddStroke(Preview, "Border", 1)

                local Drawer = Create("Frame", {
                    Size = UDim2.new(1, -24, 0, 128),
                    Position = UDim2.new(0, 12, 0, 42),
                    BackgroundTransparency = 1,
                    Parent = Container
                })

                local SVBox = Create("TextButton", {
                    Size = UDim2.new(1, -34, 0, 92),
                    AutoButtonColor = false,
                    Text = "",
                    BackgroundColor3 = Color3.fromHSV(h, 1, 1),
                    Parent = Drawer
                })
                AddCorner(SVBox, 6)

                local WhiteGrad = Create("Frame", {
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BorderSizePixel = 0,
                    Parent = SVBox
                })
                AddCorner(WhiteGrad, 6)
                Create("UIGradient", {
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 0),
                        NumberSequenceKeypoint.new(1, 1)
                    }),
                    Parent = WhiteGrad
                })

                local BlackGrad = Create("Frame", {
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderSizePixel = 0,
                    Parent = SVBox
                })
                AddCorner(BlackGrad, 6)
                Create("UIGradient", {
                    Rotation = 90,
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(1, 0)
                    }),
                    Parent = BlackGrad
                })

                local SVCursor = Create("Frame", {
                    Size = UDim2.fromOffset(10, 10),
                    Position = UDim2.new(s, 0, 1 - v, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    Parent = SVBox
                })
                AddCorner(SVCursor, 5)
                AddStroke(SVCursor, "Background", 1.5)

                local HueBar = Create("TextButton", {
                    Size = UDim2.new(0, 22, 0, 92),
                    Position = UDim2.new(1, -22, 0, 0),
                    AutoButtonColor = false,
                    Text = "",
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    Parent = Drawer
                })
                AddCorner(HueBar, 6)
                Create("UIGradient", {
                    Rotation = 90,
                    Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
                        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
                        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
                        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
                        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
                    }),
                    Parent = HueBar
                })

                local HexBox = Create("TextBox", {
                    Size = UDim2.new(1, -76, 0, 26),
                    Position = UDim2.new(0, 0, 0, 100),
                    Font = Enum.Font.GothamMedium,
                    TextSize = 12,
                    Text = ColorToHex(current),
                    ClearTextOnFocus = false,
                    Parent = Drawer
                })
                BindTheme(HexBox, "BackgroundColor3", "InputBg")
                BindTheme(HexBox, "TextColor3", "Text")
                AddCorner(HexBox, 6)

                local ResetBtn = Create("TextButton", {
                    Size = UDim2.new(0, 68, 0, 26),
                    Position = UDim2.new(1, -68, 0, 100),
                    AutoButtonColor = false,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 11,
                    Text = "Reset",
                    Parent = Drawer
                })
                BindTheme(ResetBtn, "BackgroundColor3", "Surface")
                BindTheme(ResetBtn, "TextColor3", "SubText")
                AddCorner(ResetBtn, 6)

                local function ApplyColor(silent)
                    current = Color3.fromHSV(h, s, v)
                    SVBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                    SVCursor.Position = UDim2.new(s, 0, 1 - v, 0)
                    Preview.BackgroundColor3 = current
                    HexBox.Text = ColorToHex(current)
                    if flag then Nova.Flags[flag] = current end
                    if not silent then pcall(callback, current) end
                end

                local dragSV, dragHue = false, false
                SVBox.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                        dragSV = true
                        s = math.clamp((inp.Position.X - SVBox.AbsolutePosition.X) / math.max(1, SVBox.AbsoluteSize.X), 0, 1)
                        v = 1 - math.clamp((inp.Position.Y - SVBox.AbsolutePosition.Y) / math.max(1, SVBox.AbsoluteSize.Y), 0, 1)
                        ApplyColor()
                    end
                end)
                HueBar.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                        dragHue = true
                        h = math.clamp((inp.Position.Y - HueBar.AbsolutePosition.Y) / math.max(1, HueBar.AbsoluteSize.Y), 0, 1)
                        ApplyColor()
                    end
                end)
                TrackWinConn(UserInputService.InputChanged:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseMovement then
                        if dragSV then
                            s = math.clamp((inp.Position.X - SVBox.AbsolutePosition.X) / math.max(1, SVBox.AbsoluteSize.X), 0, 1)
                            v = 1 - math.clamp((inp.Position.Y - SVBox.AbsolutePosition.Y) / math.max(1, SVBox.AbsoluteSize.Y), 0, 1)
                            ApplyColor()
                        elseif dragHue then
                            h = math.clamp((inp.Position.Y - HueBar.AbsolutePosition.Y) / math.max(1, HueBar.AbsoluteSize.Y), 0, 1)
                            ApplyColor()
                        end
                    end
                end))
                TrackWinConn(UserInputService.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                        dragSV = false
                        dragHue = false
                    end
                end))

                HexBox.FocusLost:Connect(function()
                    local parsed = HexToColor(HexBox.Text)
                    if parsed then
                        h, s, v = Color3.toHSV(parsed)
                        ApplyColor()
                    else
                        HexBox.Text = ColorToHex(current)
                    end
                end)

                ResetBtn.MouseButton1Click:Connect(function()
                    h, s, v = Color3.toHSV(defaultColor)
                    ApplyColor()
                end)

                local expanded = false
                Header.MouseButton1Click:Connect(function()
                    expanded = not expanded
                    Tween(Container, 0.18, { Size = UDim2.new(1, 0, 0, expanded and 178 or 38) })
                end)

                RegisterSetter(flag, function(c)
                    h, s, v = Color3.toHSV(c)
                    ApplyColor(false)
                end)

                local obj = {}
                function obj:Set(c, silent)
                    h, s, v = Color3.toHSV(c)
                    ApplyColor(silent)
                end
                function obj:Get() return current end
                function obj:SetVisible(vis) Container.Visible = vis end
                return obj
            end

            --// --------------------------------------------------------
            --// COMPONENT 8: LABEL
            --// --------------------------------------------------------
            function Section:CreateLabel(lOpts)
                lOpts = typeof(lOpts) == "string" and { Text = lOpts } or (lOpts or {})
                local Lbl = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 20),
                    BackgroundTransparency = 1,
                    Font = lOpts.Bold and Enum.Font.GothamBold or Enum.Font.Gotham,
                    TextSize = lOpts.Size or 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = lOpts.Text or "Label",
                    Parent = SecFrame
                })
                if lOpts.Color then
                    Lbl.TextColor3 = lOpts.Color
                else
                    BindTheme(Lbl, "TextColor3", lOpts.Bold and "Text" or "SubText")
                end
                RegisterSearchable(Lbl, Lbl.Text)

                local obj = {}
                function obj:Set(text, color)
                    Lbl.Text = tostring(text)
                    if color then Lbl.TextColor3 = color end
                end
                function obj:SetVisible(v) Lbl.Visible = v end
                return obj
            end

            --// --------------------------------------------------------
            --// COMPONENT 9: PARAGRAPH
            --// --------------------------------------------------------
            function Section:CreateParagraph(pOpts)
                pOpts = pOpts or {}
                local Card = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    Parent = SecFrame
                })
                BindTheme(Card, "BackgroundColor3", "Card")
                AddCorner(Card, 8)
                AddPadding(Card, 10, 12, 10, 12)
                Create("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 4),
                    Parent = Card
                })
                RegisterSearchable(Card, (pOpts.Title or "") .. " " .. (pOpts.Content or ""))

                local Title = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 18),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamBold,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = pOpts.Title or "Information",
                    Parent = Card
                })
                BindTheme(Title, "TextColor3", "Text")

                local BodyLbl = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = pOpts.Content or "",
                    Parent = Card
                })
                BindTheme(BodyLbl, "TextColor3", "SubText")

                local obj = {}
                function obj:Set(newTitle, newContent)
                    if newTitle then Title.Text = newTitle end
                    if newContent then BodyLbl.Text = newContent end
                end
                function obj:SetVisible(v) Card.Visible = v end
                return obj
            end

            --// --------------------------------------------------------
            --// COMPONENT 10: DIVIDER
            --// --------------------------------------------------------
            function Section:CreateDivider(dOpts)
                dOpts = typeof(dOpts) == "string" and { Text = dOpts } or (dOpts or {})
                local Wrap = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, dOpts.Text and 20 or 10),
                    BackgroundTransparency = 1,
                    Parent = SecFrame
                })
                local Line = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 1),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    Parent = Wrap
                })
                BindTheme(Line, "BackgroundColor3", "Border")

                if dOpts.Text and dOpts.Text ~= "" then
                    local Tag = Create("TextLabel", {
                        Size = UDim2.new(0, 0, 1, 0),
                        AutomaticSize = Enum.AutomaticSize.X,
                        Position = UDim2.new(0.5, 0, 0, 0),
                        AnchorPoint = Vector2.new(0.5, 0),
                        Font = Enum.Font.GothamMedium,
                        TextSize = 11,
                        Text = "  " .. dOpts.Text .. "  ",
                        Parent = Wrap
                    })
                    BindTheme(Tag, "BackgroundColor3", "Surface")
                    BindTheme(Tag, "TextColor3", "MutedText")
                end
                return Wrap
            end

            --// --------------------------------------------------------
            --// COMPONENT 11: IMAGE
            --// --------------------------------------------------------
            function Section:CreateImage(iOpts)
                iOpts = iOpts or {}
                local h = iOpts.Height or 120
                local resolved = Compat.ResolveAsset(iOpts.Image or "")

                local Card = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, h + 12),
                    Parent = SecFrame
                })
                BindTheme(Card, "BackgroundColor3", "Card")
                AddCorner(Card, 8)
                AddPadding(Card, 6)
                RegisterSearchable(Card, iOpts.Name or "Image")

                local Img = Create("ImageLabel", {
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundTransparency = 1,
                    ScaleType = iOpts.ScaleType or Enum.ScaleType.Fit,
                    Image = resolved,
                    Parent = Card
                })
                AddCorner(Img, 6)

                local FallbackLbl = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    Text = resolved == "" and "Image unavailable in this environment" or "",
                    Visible = (resolved == ""),
                    Parent = Card
                })
                BindTheme(FallbackLbl, "TextColor3", "MutedText")

                local obj = {}
                function obj:SetImage(newSource)
                    local res = Compat.ResolveAsset(newSource)
                    Img.Image = res
                    FallbackLbl.Visible = (res == "")
                end
                function obj:SetVisible(v) Card.Visible = v end
                return obj
            end

            return Section
        end

        return Tab
    end

    return Window
end

return Nova
