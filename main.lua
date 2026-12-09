--[[
    ====================================================================
    NOVA UI v2.0 — Luxury Dark Interface Library (Mobile & PC)
    ====================================================================
]]

local function Log(tag, msg)
    local line = string.format("[NovaUI][%s] %s", tostring(tag), tostring(msg))
    if tag == "ERROR" or tag == "WARN" then warn(line) else print(line) end
end

local Nova = {
    Version = "2.0.0",
    Name = "Nova UI",
    Flags = {},
    Windows = {},
    ThemeRegistry = {},
    CurrentTheme = "Obsidian",
    CustomAccent = nil,
    Connections = {},
    _Setters = {},
    Destroyed = false,
}

--// ====================================================================
--// 1. SERVICES & COMPATIBILITY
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
        if ok and typeof(res) == "Instance" then return res end
    end
    local okCore = pcall(function()
        local p = Instance.new("ScreenGui")
        p.Name = "__NovaProbe"
        p.Parent = CoreGui
        p:Destroy()
    end)
    if okCore then return CoreGui end
    if LocalPlayer then
        return LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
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
    return typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfile) == "function"
end

function Compat.EnsureFolder(folderName)
    if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
        local ok, exists = pcall(isfolder, folderName)
        if ok and not exists then pcall(makefolder, folderName) end
    end
end

function Compat.SaveData(path, content)
    if Compat.HasFileSystem() and pcall(writefile, path, content) then return true end
    MemoryStorage[path] = content
    return true
end

function Compat.LoadData(path)
    if Compat.HasFileSystem() then
        local okE, exists = pcall(isfile, path)
        if okE and exists then
            local okR, data = pcall(readfile, path)
            if okR then return data end
        end
    end
    return MemoryStorage[path]
end

--// ====================================================================
--// 2. LUXURY THEMES
--// ====================================================================
Nova.Themes = {
    Obsidian = {
        Background  = Color3.fromRGB(10, 11, 16),
        Sidebar     = Color3.fromRGB(14, 15, 22),
        Surface     = Color3.fromRGB(18, 20, 29),
        Card        = Color3.fromRGB(24, 27, 38),
        CardHover   = Color3.fromRGB(31, 35, 49),
        Border      = Color3.fromRGB(44, 49, 68),
        Accent      = Color3.fromRGB(130, 95, 255),
        AccentHover = Color3.fromRGB(150, 120, 255),
        AccentText  = Color3.fromRGB(255, 255, 255),
        Text        = Color3.fromRGB(244, 246, 252),
        SubText     = Color3.fromRGB(155, 163, 185),
        MutedText   = Color3.fromRGB(98, 106, 128),
        Success     = Color3.fromRGB(52, 211, 153),
        Warning     = Color3.fromRGB(251, 191, 36),
        Danger      = Color3.fromRGB(248, 113, 113),
        Info        = Color3.fromRGB(96, 165, 250),
        ToggleOff   = Color3.fromRGB(46, 51, 68),
        InputBg     = Color3.fromRGB(13, 15, 21),
    },
    Midnight = {
        Background  = Color3.fromRGB(8, 11, 18),
        Sidebar     = Color3.fromRGB(11, 15, 24),
        Surface     = Color3.fromRGB(15, 20, 32),
        Card        = Color3.fromRGB(21, 28, 44),
        CardHover   = Color3.fromRGB(28, 37, 56),
        Border      = Color3.fromRGB(40, 52, 78),
        Accent      = Color3.fromRGB(56, 189, 248),
        AccentHover = Color3.fromRGB(103, 210, 255),
        AccentText  = Color3.fromRGB(255, 255, 255),
        Text        = Color3.fromRGB(240, 247, 255),
        SubText     = Color3.fromRGB(148, 163, 184),
        MutedText   = Color3.fromRGB(94, 110, 134),
        Success     = Color3.fromRGB(52, 211, 153),
        Warning     = Color3.fromRGB(251, 191, 36),
        Danger      = Color3.fromRGB(248, 113, 113),
        Info        = Color3.fromRGB(56, 189, 248),
        ToggleOff   = Color3.fromRGB(42, 54, 78),
        InputBg     = Color3.fromRGB(10, 14, 22),
    },
    Crimson = {
        Background  = Color3.fromRGB(14, 10, 13),
        Sidebar     = Color3.fromRGB(19, 13, 17),
        Surface     = Color3.fromRGB(25, 17, 22),
        Card        = Color3.fromRGB(33, 22, 28),
        CardHover   = Color3.fromRGB(43, 29, 37),
        Border      = Color3.fromRGB(64, 41, 52),
        Accent      = Color3.fromRGB(244, 63, 94),
        AccentHover = Color3.fromRGB(251, 113, 133),
        AccentText  = Color3.fromRGB(255, 255, 255),
        Text        = Color3.fromRGB(252, 242, 245),
        SubText     = Color3.fromRGB(185, 152, 162),
        MutedText   = Color3.fromRGB(128, 98, 108),
        Success     = Color3.fromRGB(52, 211, 153),
        Warning     = Color3.fromRGB(251, 191, 36),
        Danger      = Color3.fromRGB(248, 113, 113),
        Info        = Color3.fromRGB(96, 165, 250),
        ToggleOff   = Color3.fromRGB(66, 44, 54),
        InputBg     = Color3.fromRGB(17, 12, 15),
    },
    Light = {
        Background  = Color3.fromRGB(240, 242, 247),
        Sidebar     = Color3.fromRGB(232, 235, 242),
        Surface     = Color3.fromRGB(255, 255, 255),
        Card        = Color3.fromRGB(246, 248, 252),
        CardHover   = Color3.fromRGB(236, 240, 248),
        Border      = Color3.fromRGB(212, 218, 230),
        Accent      = Color3.fromRGB(109, 40, 217),
        AccentHover = Color3.fromRGB(124, 58, 237),
        AccentText  = Color3.fromRGB(255, 255, 255),
        Text        = Color3.fromRGB(20, 24, 34),
        SubText     = Color3.fromRGB(92, 100, 118),
        MutedText   = Color3.fromRGB(140, 148, 166),
        Success     = Color3.fromRGB(16, 185, 129),
        Warning     = Color3.fromRGB(217, 119, 6),
        Danger      = Color3.fromRGB(220, 38, 38),
        Info        = Color3.fromRGB(37, 99, 235),
        ToggleOff   = Color3.fromRGB(196, 203, 216),
        InputBg     = Color3.fromRGB(236, 239, 246),
    }
}

function Nova:GetTheme()
    local base = self.Themes[self.CurrentTheme] or self.Themes.Obsidian
    if self.CustomAccent then
        local copy = {}
        for k, v in pairs(base) do copy[k] = v end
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
--// 3. UI & VECTOR HELPERS
--// ====================================================================
local function Tween(instance, duration, props, style, direction)
    if not instance or not instance.Parent then return nil end
    local info = TweenInfo.new(duration or 0.18, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out)
    local ok, tw = pcall(function() return TweenService:Create(instance, info, props) end)
    if ok and tw then
        tw:Play()
        return tw
    else
        for k, v in pairs(props) do pcall(function() instance[k] = v end) end
        return nil
    end
end

local function BindTheme(instance, property, themeKey)
    local theme = Nova:GetTheme()
    if theme[themeKey] then
        pcall(function() instance[property] = theme[themeKey] end)
    end
    table.insert(Nova.ThemeRegistry, { Instance = instance, Property = property, Key = themeKey })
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
            if k ~= "Parent" then inst[k] = v end
        end
        if props.Parent then inst.Parent = props.Parent end
    end
    if children then
        for _, child in ipairs(children) do child.Parent = inst end
    end
    return inst
end

local function AddCorner(parent, radius)
    return Create("UICorner", { CornerRadius = UDim.new(0, radius or 8), Parent = parent })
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

local function AddGradientSheen(parent, rotation, topAlpha, botAlpha)
    return Create("UIGradient", {
        Rotation = rotation or 90,
        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(220, 224, 235)),
        Transparency = NumberSequence.new(topAlpha or 0, botAlpha or 0.08),
        Parent = parent
    })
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

-- Crisp Vector Icons drawn with Frames (Zero blurry/broken Unicode)
local function DrawVectorIcon(parent, kind, themeKey)
    local holder = Create("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Parent = parent
    })
    if kind == "Close" then
        for _, rot in ipairs({ 45, -45 }) do
            local bar = Create("Frame", {
                Size = UDim2.fromOffset(12, 1.8),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Rotation = rot,
                BorderSizePixel = 0,
                Parent = holder
            })
            BindTheme(bar, "BackgroundColor3", themeKey or "SubText")
            AddCorner(bar, 1)
        end
    elseif kind == "Minimize" then
        local bar = Create("Frame", {
            Size = UDim2.fromOffset(10, 1.8),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BorderSizePixel = 0,
            Parent = holder
        })
        BindTheme(bar, "BackgroundColor3", themeKey or "SubText")
        AddCorner(bar, 1)
    elseif kind == "Info" then
        local dot = Create("Frame", {
            Size = UDim2.fromOffset(2, 2),
            Position = UDim2.new(0.5, 0, 0, 2),
            AnchorPoint = Vector2.new(0.5, 0),
            BorderSizePixel = 0,
            Parent = holder
        })
        BindTheme(dot, "BackgroundColor3", themeKey or "SubText")
        AddCorner(dot, 1)
        local stem = Create("Frame", {
            Size = UDim2.fromOffset(2, 6),
            Position = UDim2.new(0.5, 0, 0, 6),
            AnchorPoint = Vector2.new(0.5, 0),
            BorderSizePixel = 0,
            Parent = holder
        })
        BindTheme(stem, "BackgroundColor3", themeKey or "SubText")
        AddCorner(stem, 1)
    end
    return holder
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
        if r and g and b then return Color3.fromRGB(r, g, b) end
    end
    return nil
end

local function GetViewport()
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    if vp.X < 100 or vp.Y < 100 then return Vector2.new(1280, 720) end
    return vp
end

--// ====================================================================
--// 4. GLOBAL OVERLAY (NOTIFICATIONS & TOASTS)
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
    Size = UDim2.new(0, 280, 1, -20),
    Position = UDim2.new(1, -12, 1, -12),
    AnchorPoint = Vector2.new(1, 1),
    BackgroundTransparency = 1,
    Parent = GlobalGui
})
Create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    Padding = UDim.new(0, 8),
    Parent = NotifyContainer
})

local ToastContainer = Create("Frame", {
    Size = UDim2.new(0, 320, 0, 140),
    Position = UDim2.new(0.5, 0, 0, 14),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundTransparency = 1,
    Parent = GlobalGui
})
Create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Top,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    Padding = UDim.new(0, 6),
    Parent = ToastContainer
})

function Nova:Notify(opts)
    if self.Destroyed then return end
    opts = opts or {}
    local title = opts.Title or "Notification"
    local desc = opts.Description or ""
    local duration = opts.Duration or 3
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
        Size = UDim2.new(0, 3, 1, -14),
        Position = UDim2.new(0, 8, 0, 7),
        BorderSizePixel = 0,
        Parent = card
    })
    BindTheme(bar, "BackgroundColor3", accentKey)
    AddCorner(bar, 2)

    local content = Create("Frame", {
        Size = UDim2.new(1, -22, 0, 0),
        Position = UDim2.new(0, 18, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = card
    })
    AddPadding(content, 9, 10, 11, 4)
    Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = content })

    local titleLbl = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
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
            TextSize = 11,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = desc,
            Parent = content
        })
        BindTheme(descLbl, "TextColor3", "SubText")
    end

    local progressFill = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        Position = UDim2.new(0, 0, 1, -2),
        BorderSizePixel = 0,
        Parent = card
    })
    BindTheme(progressFill, "BackgroundColor3", accentKey)

    Tween(card, 0.25, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    Tween(progressFill, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)

    task.delay(duration, function()
        if card and card.Parent then
            local tw = Tween(card, 0.2, { Position = UDim2.new(1, 40, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            if tw then tw.Completed:Wait() end
            if holder and holder.Parent then holder:Destroy() end
        end
    end)
end

function Nova:Toast(opts)
    if self.Destroyed then return end
    opts = opts or {}
    local msg = opts.Message or opts.Text or "Done"
    local duration = opts.Duration or 2.2

    local pill = Create("Frame", {
        Size = UDim2.new(0, 0, 0, 30),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Parent = ToastContainer
    })
    BindTheme(pill, "BackgroundColor3", "Card")
    AddCorner(pill, 15)
    local stroke = AddStroke(pill, "Accent", 1, 1)
    AddPadding(pill, 0, 14, 0, 14)

    local lbl = Create("TextLabel", {
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        Text = msg,
        TextTransparency = 1,
        Parent = pill
    })
    BindTheme(lbl, "TextColor3", "Text")

    Tween(pill, 0.18, { BackgroundTransparency = 0.05 })
    Tween(stroke, 0.18, { Transparency = 0.35 })
    Tween(lbl, 0.18, { TextTransparency = 0 })

    task.delay(duration, function()
        if pill and pill.Parent then
            Tween(pill, 0.18, { BackgroundTransparency = 1 })
            Tween(stroke, 0.18, { Transparency = 1 })
            local tw = Tween(lbl, 0.18, { TextTransparency = 1 })
            if tw then tw.Completed:Wait() end
            if pill and pill.Parent then pill:Destroy() end
        end
    end)
end

function Nova:Destroy()
    self.Destroyed = true
    for _, win in ipairs(self.Windows) do
        if win and win.Destroy then pcall(function() win:Destroy() end) end
    end
    for _, conn in ipairs(self.Connections) do pcall(function() conn:Disconnect() end) end
    self.Connections = {}
    self.Windows = {}
    if GlobalGui and GlobalGui.Parent then GlobalGui:Destroy() end
end

--// ====================================================================
--// 5. MAIN WINDOW CONSTRUCTOR
--// ====================================================================
function Nova:CreateWindow(opts)
    opts = opts or {}
    local title = opts.Title or "Nova UI"
    local subtitle = opts.Subtitle or "Premium Interface"
    local defaultTheme = opts.Theme or "Obsidian"
    local toggleKey = opts.ToggleKey or Enum.KeyCode.RightControl
    local defaultSize = opts.Size or Vector2.new(560, 320)
    local minSize = opts.MinSize or Vector2.new(380, 260)

    if self.Themes[defaultTheme] then self.CurrentTheme = defaultTheme end
    if opts.Accent then self.CustomAccent = opts.Accent end

    local Screen = Create("ScreenGui", {
        Name = "NovaUI_" .. title,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        DisplayOrder = 50,
        Parent = Compat.GetGuiParent()
    })
    Compat.ProtectGui(Screen)

    local OverlayLayer = Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 50,
        Parent = Screen
    })

    local vp = GetViewport()
    local initW = math.clamp(defaultSize.X, minSize.X, vp.X - 24)
    local initH = math.clamp(defaultSize.Y, minSize.Y, vp.Y - 24)
    local sidebarWidth = (vp.X < 800) and 136 or 166

    local MainFrame = Create("Frame", {
        Name = "MainWindow",
        Size = UDim2.fromOffset(initW, initH),
        Position = UDim2.fromOffset(math.floor((vp.X - initW) / 2), math.floor((vp.Y - initH) / 2)),
        ClipsDescendants = true,
        Parent = Screen
    })
    BindTheme(MainFrame, "BackgroundColor3", "Background")
    AddCorner(MainFrame, 14)

    local MainStroke = AddStroke(MainFrame, "Border", 1.2)
    Create("UIGradient", {
        Rotation = 135,
        Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(130, 135, 160)),
        Parent = MainStroke
    })

    local WinScale = Create("UIScale", { Scale = 0.93, Parent = MainFrame })
    Tween(WinScale, 0.24, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    -- Sleek Floating Glass Pill Button (for Mobile & Quick Toggle)
    local FloatBtn = Create("TextButton", {
        Size = UDim2.fromOffset(40, 40),
        Position = UDim2.new(0, 14, 0.5, -20),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 90,
        Parent = Screen
    })
    BindTheme(FloatBtn, "BackgroundColor3", "Surface")
    AddCorner(FloatBtn, 12)
    AddStroke(FloatBtn, "Accent", 1.5, 0.2)

    local FloatDiamond = Create("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Rotation = 45,
        BorderSizePixel = 0,
        Parent = FloatBtn
    })
    BindTheme(FloatDiamond, "BackgroundColor3", "Accent")
    AddCorner(FloatDiamond, 3)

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

    --// Topbar with Ambient Accent Wash
    local Topbar = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BorderSizePixel = 0,
        Parent = MainFrame
    })
    BindTheme(Topbar, "BackgroundColor3", "Sidebar")

    local AmbientGlow = Create("Frame", {
        Size = UDim2.new(0.6, 0, 1, 0),
        BorderSizePixel = 0,
        BackgroundTransparency = 0.88,
        Parent = Topbar
    })
    BindTheme(AmbientGlow, "BackgroundColor3", "Accent")
    Create("UIGradient", {
        Transparency = NumberSequence.new(0, 1),
        Parent = AmbientGlow
    })

    local TopDivider = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BorderSizePixel = 0,
        Parent = Topbar
    })
    BindTheme(TopDivider, "BackgroundColor3", "Border")

    local LogoBox = Create("Frame", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(0, 12, 0.5, -14),
        Parent = Topbar
    })
    BindTheme(LogoBox, "BackgroundColor3", "Accent")
    AddCorner(LogoBox, 8)
    AddGradientSheen(LogoBox, 135, 0, 0.2)

    local LogoInner = Create("Frame", {
        Size = UDim2.fromOffset(11, 11),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Rotation = 45,
        BorderSizePixel = 0,
        Parent = LogoBox
    })
    BindTheme(LogoInner, "BackgroundColor3", "AccentText")
    AddCorner(LogoInner, 2)

    local TitleLbl = Create("TextLabel", {
        Size = UDim2.new(0, 200, 0, 18),
        Position = UDim2.new(0, 48, 0, 6),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = title,
        Parent = Topbar
    })
    BindTheme(TitleLbl, "TextColor3", "Text")

    local SubLbl = Create("TextLabel", {
        Size = UDim2.new(0, 200, 0, 13),
        Position = UDim2.new(0, 48, 0, 24),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = subtitle,
        Parent = Topbar
    })
    BindTheme(SubLbl, "TextColor3", "SubText")

    local Controls = Create("Frame", {
        Size = UDim2.new(0, 96, 0, 26),
        Position = UDim2.new(1, -10, 0.5, -13),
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

    local function MakeControlBtn(iconKind, hoverThemeKey, callback)
        local btn = Create("TextButton", {
            Size = UDim2.fromOffset(26, 26),
            AutoButtonColor = false,
            Text = "",
            Parent = Controls
        })
        BindTheme(btn, "BackgroundColor3", "Card")
        AddCorner(btn, 7)
        AddStroke(btn, "Border", 1, 0.3)
        DrawVectorIcon(btn, iconKind, "SubText")

        btn.MouseEnter:Connect(function()
            Tween(btn, 0.14, { BackgroundColor3 = Nova:GetTheme()[hoverThemeKey or "CardHover"] })
        end)
        btn.MouseLeave:Connect(function()
            Tween(btn, 0.14, { BackgroundColor3 = Nova:GetTheme().Card })
        end)
        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    --// Body
    local Body = Create("Frame", {
        Size = UDim2.new(1, 0, 1, -68),
        Position = UDim2.new(0, 0, 0, 46),
        BackgroundTransparency = 1,
        Parent = MainFrame
    })

    local Sidebar = Create("Frame", {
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
        Size = UDim2.new(1, -14, 0, 28),
        Position = UDim2.new(0, 7, 0, 8),
        Parent = Sidebar
    })
    BindTheme(SearchWrap, "BackgroundColor3", "InputBg")
    AddCorner(SearchWrap, 7)
    AddStroke(SearchWrap, "Border", 1, 0.25)

    local SearchInput = Create("TextBox", {
        Size = UDim2.new(1, -14, 1, 0),
        Position = UDim2.new(0, 7, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        PlaceholderText = "Search...",
        Text = "",
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = SearchWrap
    })
    BindTheme(SearchInput, "TextColor3", "Text")
    BindTheme(SearchInput, "PlaceholderColor3", "MutedText")

    local TabList = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -44),
        Position = UDim2.new(0, 0, 0, 42),
        BackgroundTransparency = 1,
        ScrollBarThickness = 2,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = Sidebar
    })
    BindTheme(TabList, "ScrollBarImageColor3", "Border")
    AddPadding(TabList, 2, 7, 8, 7)
    local TabListLayout = Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = TabList })
    TabListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        TabList.CanvasSize = UDim2.new(0, 0, 0, TabListLayout.AbsoluteContentSize.Y + 10)
    end)

    local ContentArea = Create("Frame", {
        Size = UDim2.new(1, -sidebarWidth, 1, 0),
        Position = UDim2.new(0, sidebarWidth, 0, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = Body
    })

    local Footer = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 22),
        Position = UDim2.new(0, 0, 1, -22),
        BorderSizePixel = 0,
        Parent = MainFrame
    })
    BindTheme(Footer, "BackgroundColor3", "Sidebar")

    local FooterDiv = Create("Frame", { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Parent = Footer })
    BindTheme(FooterDiv, "BackgroundColor3", "Border")

    local FooterLeft = Create("TextLabel", {
        Size = UDim2.new(0.65, 0, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "Nova UI v" .. Nova.Version .. " • Ready",
        Parent = Footer
    })
    BindTheme(FooterLeft, "TextColor3", "MutedText")

    local ResizeGrip = Create("TextButton", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.new(1, -2, 1, -2),
        AnchorPoint = Vector2.new(1, 1),
        BackgroundTransparency = 1,
        Text = "◢",
        Font = Enum.Font.Gotham,
        TextSize = 10,
        Parent = Footer
    })
    BindTheme(ResizeGrip, "TextColor3", "MutedText")

    --// Dragging & Resizing
    local dragging, resizing, floatDragging = false, false, false
    local dragStart, startPos, resizeStart, resizeInitSize, floatStart, floatStartPos, floatMoved

    Topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            Window:CloseActiveDropdown()
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
        end
    end)
    ResizeGrip.InputBegan:Connect(function(input)
        if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not Window.Minimized then
            Window:CloseActiveDropdown()
            resizing = true
            resizeStart = input.Position
            resizeInitSize = MainFrame.AbsoluteSize
        end
    end)
    FloatBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            floatDragging = true
            floatMoved = false
            floatStart = input.Position
            floatStartPos = FloatBtn.Position
        end
    end)

    TrackWinConn(UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local curVp = GetViewport()
            if dragging then
                local delta = input.Position - dragStart
                MainFrame.Position = UDim2.fromOffset(
                    math.clamp(startPos.X.Offset + delta.X, 4, math.max(4, curVp.X - MainFrame.AbsoluteSize.X - 4)),
                    math.clamp(startPos.Y.Offset + delta.Y, 4, math.max(4, curVp.Y - MainFrame.AbsoluteSize.Y - 4))
                )
            elseif resizing then
                local delta = input.Position - resizeStart
                MainFrame.Size = UDim2.fromOffset(
                    math.clamp(resizeInitSize.X + delta.X, minSize.X, math.max(minSize.X, curVp.X - MainFrame.AbsolutePosition.X - 8)),
                    math.clamp(resizeInitSize.Y + delta.Y, minSize.Y, math.max(minSize.Y, curVp.Y - MainFrame.AbsolutePosition.Y - 8))
                )
                Window.SavedSize = MainFrame.Size
            elseif floatDragging then
                local delta = input.Position - floatStart
                if delta.Magnitude > 6 then floatMoved = true end
                FloatBtn.Position = UDim2.fromOffset(
                    math.clamp(floatStartPos.X.Offset + delta.X, 6, curVp.X - 46),
                    math.clamp(floatStartPos.Y.Offset + delta.Y, 6, curVp.Y - 46)
                )
            end
        end
    end))

    TrackWinConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if floatDragging and not floatMoved then Window:Toggle() end
            dragging = false resizing = false floatDragging = false
        end
    end))

    local function ApplySearchFilter(tab, rawQuery)
        if not tab then return end
        local q = string.lower(rawQuery or "")
        for _, item in ipairs(tab.Searchables) do
            item.Frame.Visible = (q == "") or (string.find(string.lower(item.Keyword), q, 1, true) ~= nil)
        end
        for _, secInfo in ipairs(tab.Sections) do
            if q == "" then
                secInfo.Frame.Visible = true
            else
                local anyVisible = false
                for _, item in ipairs(secInfo.Items) do if item.Visible then anyVisible = true break end end
                secInfo.Frame.Visible = anyVisible
            end
        end
    end

    SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
        Window.SearchQuery = SearchInput.Text
        if Window.ActiveTab then ApplySearchFilter(Window.ActiveTab, Window.SearchQuery) end
    end)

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
            Size = UDim2.fromOffset(300, 148),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            ZIndex = 81,
            Parent = backdrop
        })
        BindTheme(modal, "BackgroundColor3", "Surface")
        AddCorner(modal, 12)
        AddStroke(modal, "Border", 1)
        AddPadding(modal, 14)

        local mTitle = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = cOpts.Title or "Confirm",
            ZIndex = 82,
            Parent = modal
        })
        BindTheme(mTitle, "TextColor3", "Text")

        local mMsg = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 52),
            Position = UDim2.new(0, 0, 0, 24),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            Text = cOpts.Message or "Are you sure?",
            ZIndex = 82,
            Parent = modal
        })
        BindTheme(mMsg, "TextColor3", "SubText")

        local btnRow = Create("Frame", { Size = UDim2.new(1, 0, 0, 32), Position = UDim2.new(0, 0, 1, -32), BackgroundTransparency = 1, ZIndex = 82, Parent = modal })
        local cancelBtn = Create("TextButton", { Size = UDim2.new(0.48, 0, 1, 0), AutoButtonColor = false, Font = Enum.Font.GothamMedium, TextSize = 12, Text = cOpts.CancelText or "Cancel", ZIndex = 83, Parent = btnRow })
        BindTheme(cancelBtn, "BackgroundColor3", "Card")
        BindTheme(cancelBtn, "TextColor3", "Text")
        AddCorner(cancelBtn, 8)

        local okBtn = Create("TextButton", { Size = UDim2.new(0.48, 0, 1, 0), Position = UDim2.new(0.52, 0, 0, 0), AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = 12, Text = cOpts.ConfirmText or "Confirm", ZIndex = 83, Parent = btnRow })
        BindTheme(okBtn, "BackgroundColor3", "Accent")
        BindTheme(okBtn, "TextColor3", "AccentText")
        AddCorner(okBtn, 8)

        cancelBtn.MouseButton1Click:Connect(function() backdrop:Destroy() if cOpts.OnCancel then pcall(cOpts.OnCancel) end end)
        okBtn.MouseButton1Click:Connect(function() backdrop:Destroy() if cOpts.OnConfirm then pcall(cOpts.OnConfirm) end end)
    end

    MakeControlBtn("Info", "CardHover", function()
        Window:Confirm({
            Title = "About " .. title,
            Message = string.format("%s (%s)\nNova UI v%s • Luxury Edition", title, subtitle, Nova.Version),
            ConfirmText = "Close",
            CancelText = "Test Notify",
            OnCancel = function() Nova:Notify({ Title = "Nova UI", Description = "System working smoothly!", Type = "Success" }) end
        })
    end)
    MakeControlBtn("Minimize", "CardHover", function()
        Window:CloseActiveDropdown()
        Window.Minimized = not Window.Minimized
        if Window.Minimized then
            Window.SavedSize = MainFrame.Size
            Body.Visible = false
            Footer.Visible = false
            Tween(MainFrame, 0.2, { Size = UDim2.fromOffset(MainFrame.AbsoluteSize.X, 46) })
        else
            Tween(MainFrame, 0.2, { Size = Window.SavedSize })
            task.delay(0.1, function() if not Window.Minimized then Body.Visible = true Footer.Visible = true end end)
        end
    end)
    MakeControlBtn("Close", "Danger", function()
        Window:Confirm({
            Title = "Close Interface",
            Message = "Close " .. title .. "? You can also tap the floating diamond button to hide/show.",
            ConfirmText = "Close UI",
            CancelText = "Cancel",
            OnConfirm = function() Window:Destroy() end
        })
    end)

    function Window:SetVisible(state)
        self.Visible = state == true
        self:CloseActiveDropdown()
        if self.Visible then
            MainFrame.Visible = true
            WinScale.Scale = 0.93
            Tween(WinScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        else
            local tw = Tween(WinScale, 0.14, { Scale = 0.93 })
            if tw then tw.Completed:Connect(function() if not self.Visible then MainFrame.Visible = false end end) else MainFrame.Visible = false end
        end
    end
    function Window:Toggle() self:SetVisible(not self.Visible) end
    function Window:SetStatus(text) FooterLeft.Text = tostring(text) end
    function Window:Destroy()
        self:CloseActiveDropdown()
        for _, conn in ipairs(WinConnections) do pcall(function() conn:Disconnect() end) end
        WinConnections = {}
        if Screen and Screen.Parent then Screen:Destroy() end
    end

    TrackWinConn(UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and input.KeyCode == Window.ToggleKey then Window:Toggle() end
    end))

    --// ================================================================
    --// 6. TABS, SECTIONS & COMPONENTS
    --// ================================================================
    function Window:CreateTab(tOpts)
        tOpts = tOpts or {}
        local tabName = tOpts.Name or "Tab"

        local TabBtn = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 32),
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            Text = "",
            Parent = TabList
        })
        AddCorner(TabBtn, 8)

        local TabAccent = Create("Frame", {
            Size = UDim2.new(0, 3, 0, 16),
            Position = UDim2.new(0, 4, 0.5, -8),
            BorderSizePixel = 0,
            Visible = false,
            Parent = TabBtn
        })
        BindTheme(TabAccent, "BackgroundColor3", "Accent")
        AddCorner(TabAccent, 2)

        local TabLabel = Create("TextLabel", {
            Size = UDim2.new(1, -18, 1, 0),
            Position = UDim2.new(0, 14, 0, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamSemibold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = tabName,
            Parent = TabBtn
        })
        BindTheme(TabLabel, "TextColor3", "SubText")

        local Page = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            Visible = false,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Parent = ContentArea
        })
        BindTheme(Page, "ScrollBarImageColor3", "Border")
        AddPadding(Page, 10, 10, 12, 10)

        local PageLayout = Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10), Parent = Page })
        PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            Page.CanvasSize = UDim2.new(0, 0, 0, PageLayout.AbsoluteContentSize.Y + 18)
        end)
        Page:GetPropertyChangedSignal("CanvasPosition"):Connect(function() Window:CloseActiveDropdown() end)

        local Tab = { Button = TabBtn, Accent = TabAccent, Label = TabLabel, Page = Page, Searchables = {}, Sections = {} }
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

        function Tab:Select() Activate() end
        TabBtn.MouseButton1Click:Connect(Activate)
        if #Window.Tabs == 1 then Activate() end

        function Tab:CreateSection(sOpts)
            sOpts = sOpts or {}
            local secName = sOpts.Name or "Section"

            local SecFrame = Create("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = Page })
            BindTheme(SecFrame, "BackgroundColor3", "Surface")
            AddCorner(SecFrame, 10)
            AddStroke(SecFrame, "Border", 1, 0.25)
            AddPadding(SecFrame, 10, 10, 10, 10)
            Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7), Parent = SecFrame })

            local SecTitle = Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 16),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = string.upper(secName),
                Parent = SecFrame
            })
            BindTheme(SecTitle, "TextColor3", "MutedText")

            local secRecord = { Frame = SecFrame, Items = {} }
            table.insert(Tab.Sections, secRecord)
            local Section = {}

            local function RegisterSearchable(frame, keyword)
                table.insert(Tab.Searchables, { Frame = frame, Keyword = keyword or "" })
                table.insert(secRecord.Items, frame)
            end

            -- Button
            function Section:CreateButton(bOpts)
                bOpts = bOpts or {}
                local name = bOpts.Name or "Button"
                local desc = bOpts.Description or ""
                local style = bOpts.Style or "Secondary"
                local callback = bOpts.Callback or function() end

                local bgKey = (style == "Primary" or style == "Accent") and "Accent" or (style == "Danger" and "Danger" or "Card")
                local textKey = (bgKey == "Card") and "Text" or "AccentText"

                local Btn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, desc ~= "" and 46 or 36),
                    AutoButtonColor = false,
                    Text = "",
                    Parent = SecFrame
                })
                BindTheme(Btn, "BackgroundColor3", bgKey)
                AddCorner(Btn, 8)
                AddGradientSheen(Btn, 90, 0, 0.06)
                if style == "Secondary" then AddStroke(Btn, "Border", 1, 0.25) end
                AddPadding(Btn, 6, 12, 6, 12)
                RegisterSearchable(Btn, name .. " " .. desc)

                local BtnScale = Create("UIScale", { Scale = 1, Parent = Btn })

                local Lbl = Create("TextLabel", {
                    Size = UDim2.new(1, -18, 0, 16),
                    Position = UDim2.new(0, 0, 0, desc ~= "" and 2 or 4),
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
                        Size = UDim2.new(1, -18, 0, 14),
                        Position = UDim2.new(0, 0, 0, 20),
                        BackgroundTransparency = 1,
                        Font = Enum.Font.Gotham,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Text = desc,
                        Parent = Btn
                    })
                    BindTheme(DescLbl, "TextColor3", style == "Secondary" and "SubText" or "AccentText")
                end

                Btn.MouseButton1Down:Connect(function() Tween(BtnScale, 0.08, { Scale = 0.975 }) end)
                Btn.MouseButton1Up:Connect(function() Tween(BtnScale, 0.1, { Scale = 1 }) end)
                Btn.MouseLeave:Connect(function() Tween(BtnScale, 0.1, { Scale = 1 }) end)
                Btn.MouseButton1Click:Connect(function() pcall(callback) end)

                local obj = {}
                function obj:SetText(t) Lbl.Text = t end
                return obj
            end

            -- Toggle
            function Section:CreateToggle(tOpts)
                tOpts = tOpts or {}
                local name = tOpts.Name or "Toggle"
                local state = tOpts.Default == true
                local flag = tOpts.Flag
                local callback = tOpts.Callback or function() end
                if flag then Nova.Flags[flag] = state end

                local Row = Create("TextButton", { Size = UDim2.new(1, 0, 0, 36), AutoButtonColor = false, Text = "", Parent = SecFrame })
                BindTheme(Row, "BackgroundColor3", "Card")
                AddCorner(Row, 8)
                AddStroke(Row, "Border", 1, 0.35)
                AddPadding(Row, 0, 12, 0, 12)
                RegisterSearchable(Row, name)

                local Lbl = Create("TextLabel", {
                    Size = UDim2.new(1, -52, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = name,
                    Parent = Row
                })
                BindTheme(Lbl, "TextColor3", "Text")

                local Track = Create("Frame", {
                    Size = UDim2.fromOffset(40, 22),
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
                    if not silent then pcall(callback, state) end
                end

                Row.MouseButton1Click:Connect(function() SetState(not state) end)
                local obj = {}
                function obj:Set(v, s) SetState(v, s) end
                function obj:Get() return state end
                return obj
            end

            -- Slider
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

                local Card = Create("Frame", { Size = UDim2.new(1, 0, 0, 52), Parent = SecFrame })
                BindTheme(Card, "BackgroundColor3", "Card")
                AddCorner(Card, 8)
                AddStroke(Card, "Border", 1, 0.35)
                AddPadding(Card, 8, 12, 8, 12)
                RegisterSearchable(Card, name)

                local Lbl = Create("TextLabel", {
                    Size = UDim2.new(0.7, 0, 0, 16),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = name,
                    Parent = Card
                })
                BindTheme(Lbl, "TextColor3", "Text")

                local ValLbl = Create("TextLabel", {
                    Size = UDim2.new(0.3, 0, 0, 16),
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
                    Size = UDim2.new(1, 0, 0, 20),
                    Position = UDim2.new(0, 0, 1, -18),
                    BackgroundTransparency = 1,
                    Text = "",
                    Parent = Card
                })

                local TrackBg = Create("Frame", { Size = UDim2.new(1, 0, 0, 5), Position = UDim2.new(0, 0, 0.5, -2.5), Parent = TrackBtn })
                BindTheme(TrackBg, "BackgroundColor3", "ToggleOff")
                AddCorner(TrackBg, 3)

                local initPct = (max == min) and 0 or ((current - min) / (max - min))
                local Fill = Create("Frame", { Size = UDim2.new(initPct, 0, 1, 0), Parent = TrackBg })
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
                AddStroke(Thumb, "Accent", 2)

                local function SetValue(val, silent)
                    val = math.clamp(val, min, max)
                    local stepped = math.floor((val - min) / increment + 0.5) * increment + min
                    current = RoundNumber(math.clamp(stepped, min, max), decimals)
                    if flag then Nova.Flags[flag] = current end
                    local pct = (max == min) and 0 or ((current - min) / (max - min))
                    Fill.Size = UDim2.new(pct, 0, 1, 0)
                    Thumb.Position = UDim2.new(pct, 0, 0.5, 0)
                    ValLbl.Text = tostring(current) .. suffix
                    if not silent then pcall(callback, current) end
                end

                local sliding = false
                local function UpdateFromInput(input)
                    local relX = math.clamp((input.Position.X - TrackBg.AbsolutePosition.X) / math.max(1, TrackBg.AbsoluteSize.X), 0, 1)
                    SetValue(min + (max - min) * relX)
                end

                TrackBtn.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = true UpdateFromInput(input)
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

                local obj = {}
                function obj:Set(v, s) SetValue(v, s) end
                function obj:Get() return current end
                return obj
            end

            -- Dropdown
            function Section:CreateDropdown(dOpts)
                dOpts = dOpts or {}
                local name = dOpts.Name or "Dropdown"
                local options = dOpts.Options or {}
                local selected = dOpts.Default or options[1] or "None"
                local flag = dOpts.Flag
                local callback = dOpts.Callback or function() end
                if flag then Nova.Flags[flag] = selected end

                local Row = Create("TextButton", { Size = UDim2.new(1, 0, 0, 38), AutoButtonColor = false, Text = "", Parent = SecFrame })
                BindTheme(Row, "BackgroundColor3", "Card")
                AddCorner(Row, 8)
                AddStroke(Row, "Border", 1, 0.35)
                AddPadding(Row, 0, 12, 0, 12)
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
                    Size = UDim2.new(0.55, -18, 1, 0),
                    Position = UDim2.new(1, -18, 0, 0),
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamSemibold,
                    TextSize = 12,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Text = tostring(selected),
                    Parent = Row
                })
                BindTheme(ValLbl, "TextColor3", "Accent")

                local activeMenu, activeBackdrop
                local function CloseMenu()
                    if activeMenu then activeMenu:Destroy() activeMenu = nil end
                    if activeBackdrop then activeBackdrop:Destroy() activeBackdrop = nil end
                    if Window.ActiveDropdownClose == CloseMenu then Window.ActiveDropdownClose = nil end
                end

                local function OpenMenu()
                    Window:CloseActiveDropdown()
                    Window.ActiveDropdownClose = CloseMenu

                    activeBackdrop = Create("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 60, Parent = OverlayLayer })
                    activeBackdrop.MouseButton1Click:Connect(CloseMenu)

                    local absPos = Row.AbsolutePosition
                    local absSize = Row.AbsoluteSize
                    local curVp = GetViewport()
                    local menuH = math.min(#options * 30 + 12, 150)
                    local posY = absPos.Y + absSize.Y + 4
                    if posY + menuH > curVp.Y - 8 then posY = math.max(8, absPos.Y - menuH - 4) end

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
                    AddStroke(activeMenu, "Accent", 1, 0.4)
                    AddPadding(activeMenu, 6, 6, 6, 6)
                    Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = activeMenu })

                    for _, opt in ipairs(options) do
                        local isSel = (selected == opt)
                        local optBtn = Create("TextButton", {
                            Size = UDim2.new(1, 0, 0, 28),
                            AutoButtonColor = false,
                            Font = isSel and Enum.Font.GothamBold or Enum.Font.Gotham,
                            TextSize = 12,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            Text = "  " .. tostring(opt),
                            ZIndex = 62,
                            Parent = activeMenu
                        })
                        BindTheme(optBtn, "BackgroundColor3", isSel and "Card" or "Surface")
                        BindTheme(optBtn, "TextColor3", isSel and "Accent" or "Text")
                        AddCorner(optBtn, 6)

                        optBtn.MouseButton1Click:Connect(function()
                            selected = opt
                            ValLbl.Text = tostring(selected)
                            if flag then Nova.Flags[flag] = selected end
                            CloseMenu()
                            pcall(callback, selected)
                        end)
                    end
                    Tween(activeMenu, 0.16, { Size = UDim2.fromOffset(absSize.X, menuH) })
                end

                Row.MouseButton1Click:Connect(function() if activeMenu then CloseMenu() else OpenMenu() end end)
                local obj = {}
                function obj:Set(v) selected = v ValLbl.Text = tostring(v) end
                function obj:Get() return selected end
                return obj
            end

            -- Textbox
            function Section:CreateTextbox(tbOpts)
                tbOpts = tbOpts or {}
                local name = tbOpts.Name or "Input"
                local placeholder = tbOpts.Placeholder or "Type..."
                local callback = tbOpts.Callback or function() end

                local Card = Create("Frame", { Size = UDim2.new(1, 0, 0, 38), Parent = SecFrame })
                BindTheme(Card, "BackgroundColor3", "Card")
                AddCorner(Card, 8)
                AddStroke(Card, "Border", 1, 0.35)
                AddPadding(Card, 0, 10, 0, 12)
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
                    Size = UDim2.new(0.56, 0, 0, 26),
                    Position = UDim2.new(1, 0, 0.5, -13),
                    AnchorPoint = Vector2.new(1, 0),
                    Parent = Card
                })
                BindTheme(InputWrap, "BackgroundColor3", "InputBg")
                AddCorner(InputWrap, 6)
                local stroke = AddStroke(InputWrap, "Border", 1)

                local Box = Create("TextBox", {
                    Size = UDim2.new(1, -12, 1, 0),
                    Position = UDim2.new(0, 6, 0, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    PlaceholderText = placeholder,
                    Text = tbOpts.Default or "",
                    ClearTextOnFocus = false,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = InputWrap
                })
                BindTheme(Box, "TextColor3", "Text")
                BindTheme(Box, "PlaceholderColor3", "MutedText")

                Box.Focused:Connect(function() Tween(stroke, 0.15, { Color = Nova:GetTheme().Accent }) end)
                Box.FocusLost:Connect(function() Tween(stroke, 0.15, { Color = Nova:GetTheme().Border }) pcall(callback, Box.Text) end)
                return Box
            end

            -- Paragraph
            function Section:CreateParagraph(pOpts)
                pOpts = pOpts or {}
                local Card = Create("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = SecFrame })
                BindTheme(Card, "BackgroundColor3", "Card")
                AddCorner(Card, 8)
                AddStroke(Card, "Border", 1, 0.35)
                AddPadding(Card, 10, 12, 10, 12)
                Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = Card })
                RegisterSearchable(Card, (pOpts.Title or "") .. " " .. (pOpts.Content or ""))

                local Title = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 16),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamBold,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = pOpts.Title or "Info",
                    Parent = Card
                })
                BindTheme(Title, "TextColor3", "Text")

                local BodyLbl = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    TextSize = 11,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = pOpts.Content or "",
                    Parent = Card
                })
                BindTheme(BodyLbl, "TextColor3", "SubText")
                return Card
            end

            -- Color Picker
            function Section:CreateColorPicker(cOpts)
                cOpts = cOpts or {}
                local name = cOpts.Name or "Accent Color"
                local defaultColor = cOpts.Default or Color3.fromRGB(130, 95, 255)
                local current = defaultColor
                local callback = cOpts.Callback or function() end
                local h, s, v = Color3.toHSV(current)

                local Container = Create("Frame", { Size = UDim2.new(1, 0, 0, 36), ClipsDescendants = true, Parent = SecFrame })
                BindTheme(Container, "BackgroundColor3", "Card")
                AddCorner(Container, 8)
                AddStroke(Container, "Border", 1, 0.35)
                RegisterSearchable(Container, name)

                local Header = Create("TextButton", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = "", Parent = Container })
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

                local Preview = Create("Frame", { Size = UDim2.fromOffset(32, 18), Position = UDim2.new(1, 0, 0.5, -9), AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = current, Parent = Header })
                AddCorner(Preview, 5)

                local Drawer = Create("Frame", { Size = UDim2.new(1, -24, 0, 92), Position = UDim2.new(0, 12, 0, 40), BackgroundTransparency = 1, Parent = Container })
                local SVBox = Create("TextButton", { Size = UDim2.new(1, -30, 0, 82), AutoButtonColor = false, Text = "", BackgroundColor3 = Color3.fromHSV(h, 1, 1), Parent = Drawer })
                AddCorner(SVBox, 6)

                local WhiteGrad = Create("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = SVBox })
                AddCorner(WhiteGrad, 6)
                Create("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = WhiteGrad })

                local BlackGrad = Create("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = SVBox })
                AddCorner(BlackGrad, 6)
                Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = BlackGrad })

                local HueBar = Create("TextButton", { Size = UDim2.new(0, 20, 0, 82), Position = UDim2.new(1, -20, 0, 0), AutoButtonColor = false, Text = "", BackgroundColor3 = Color3.new(1, 1, 1), Parent = Drawer })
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

                local function ApplyColor()
                    current = Color3.fromHSV(h, s, v)
                    SVBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                    Preview.BackgroundColor3 = current
                    pcall(callback, current)
                end

                local dragSV, dragHue = false, false
                SVBox.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragSV = true
                        s = math.clamp((inp.Position.X - SVBox.AbsolutePosition.X) / math.max(1, SVBox.AbsoluteSize.X), 0, 1)
                        v = 1 - math.clamp((inp.Position.Y - SVBox.AbsolutePosition.Y) / math.max(1, SVBox.AbsoluteSize.Y), 0, 1)
                        ApplyColor()
                    end
                end)
                HueBar.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragHue = true
                        h = math.clamp((inp.Position.Y - HueBar.AbsolutePosition.Y) / math.max(1, HueBar.AbsoluteSize.Y), 0, 1)
                        ApplyColor()
                    end
                end)
                TrackWinConn(UserInputService.InputChanged:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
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
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragSV = false dragHue = false
                    end
                end))

                local expanded = false
                Header.MouseButton1Click:Connect(function()
                    expanded = not expanded
                    Tween(Container, 0.18, { Size = UDim2.new(1, 0, 0, expanded and 136 or 36) })
                end)
                return Container
            end

            return Section
        end

        return Tab
    end

    return Window
end

--// ====================================================================
--// 7. LAUNCH DEMO
--// ====================================================================
local ok, err = xpcall(function()
    local Window = Nova:CreateWindow({
        Title = "Nova UI",
        Subtitle = "Luxury Edition",
        Theme = "Obsidian",
        Size = Vector2.new(560, 316)
    })

    local HomeTab = Window:CreateTab({ Name = "Overview" })
    local CtrlTab = Window:CreateTab({ Name = "Controls" })
    local ThemeTab = Window:CreateTab({ Name = "Appearance" })

    local WelcomeSec = HomeTab:CreateSection({ Name = "Dashboard" })
    WelcomeSec:CreateParagraph({
        Title = "Nova UI v2.0",
        Content = "تصميم محدث بحدود متدرجة، أيقونات هندسية نظيفة، وتوافق كامل مع شاشات اللمس."
    })
    WelcomeSec:CreateButton({
        Name = "Send Notification",
        Description = "عرض إشعار جانبي متدرج",
        Style = "Accent",
        Callback = function()
            Nova:Notify({ Title = "Nova UI v2.0", Description = "Everything looks crisp!", Type = "Success" })
        end
    })
    WelcomeSec:CreateButton({
        Name = "Show Toast Pill",
        Style = "Secondary",
        Callback = function()
            Nova:Toast({ Message = "Saved successfully!" })
        end
    })

    local CtrlSec = CtrlTab:CreateSection({ Name = "Interactive" })
    CtrlSec:CreateToggle({
        Name = "Enable Feature",
        Default = true,
        Callback = function(v) Window:SetStatus("Feature: " .. tostring(v)) end
    })
    CtrlSec:CreateSlider({
        Name = "Intensity",
        Min = 0, Max = 100, Default = 65, Suffix = "%",
        Callback = function(v) Window:SetStatus("Intensity: " .. tostring(v) .. "%") end
    })
    CtrlSec:CreateDropdown({
        Name = "Preset Mode",
        Options = { "Balanced", "Performance", "Minimal" },
        Default = "Balanced",
        Callback = function(v) Nova:Toast({ Message = "Preset: " .. v }) end
    })
    CtrlSec:CreateTextbox({
        Name = "Custom Label",
        Placeholder = "Type here...",
        Callback = function(txt) Window:SetStatus("Label: " .. txt) end
    })

    local ThemeSec = ThemeTab:CreateSection({ Name = "Theme & Colors" })
    ThemeSec:CreateDropdown({
        Name = "Theme",
        Options = { "Obsidian", "Midnight", "Crimson", "Light" },
        Default = "Obsidian",
        Callback = function(th) Nova:SetTheme(th) end
    })
    ThemeSec:CreateColorPicker({
        Name = "Accent Color",
        Default = Color3.fromRGB(130, 95, 255),
        Callback = function(c) Nova:SetAccent(c) end
    })

    Log("SUCCESS", "Nova UI v2.0 launched!")
end, debug.traceback)

if not ok then
    Log("ERROR", tostring(err))
end
