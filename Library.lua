local cloneref = (cloneref or clonereference or function(instance: any)
    return instance
end)
local CoreGui: CoreGui = cloneref(game:GetService("CoreGui"))
local GuiService: GuiService = cloneref(game:GetService("GuiService"))
local Players: Players = cloneref(game:GetService("Players"))
local RunService: RunService = cloneref(game:GetService("RunService"))
local SoundService: SoundService = cloneref(game:GetService("SoundService"))
local UserInputService: UserInputService = cloneref(game:GetService("UserInputService"))
local TextService: TextService = cloneref(game:GetService("TextService"))
local Teams: Teams = cloneref(game:GetService("Teams"))
local TweenService: TweenService = cloneref(game:GetService("TweenService"))

local getgenv = getgenv or function()
    return shared
end
local setclipboard = setclipboard or nil
local protectgui = protectgui or (syn and syn.protect_gui) or function() end
local gethui = gethui or function()
    return CoreGui
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = cloneref(LocalPlayer:GetMouse())

local Labels = {}
local Buttons = {}
local Toggles = {}
local Options = {}
local Tooltips = {}

local BaseURL = "https://raw.githubusercontent.com/joustingmatch/Alexandria/refs/heads/main/"
local CustomImageManager = {}
local CustomImageManagerAssets = {
    TransparencyTexture = {
        RobloxId = 139785960036434,
        Path = "Obsidian/assets/TransparencyTexture.png",
        URL = BaseURL .. "assets/TransparencyTexture.png",

        Id = nil,
    },

    SaturationMap = {
        RobloxId = 4155801252,
        Path = "Obsidian/assets/SaturationMap.png",
        URL = BaseURL .. "assets/SaturationMap.png",

        Id = nil,
    },

    LoadingIcon = {
        RobloxId = 97544096941083,
        Path = "Obsidian/assets/LoadingIcon.png",
        URL = BaseURL .. "assets/LoadingIcon.png",

        Id = nil,
    },

    CheckIcon = {
        RobloxId = 97682394690683,
        Path = "Obsidian/assets/CheckIcon.png",
        URL = BaseURL .. "assets/CheckIcon.png",

        Id = nil,
    },
}
do
    local function RecursiveCreatePath(Path: string, IsFile: boolean?)
        if not isfolder or not makefolder then
            return
        end

        local Segments = Path:split("/")
        local TraversedPath = ""

        if IsFile then
            table.remove(Segments, #Segments)
        end

        for _, Segment in ipairs(Segments) do
            if not isfolder(TraversedPath .. Segment) then
                makefolder(TraversedPath .. Segment)
            end

            TraversedPath = TraversedPath .. Segment .. "/"
        end

        return TraversedPath
    end

    function CustomImageManager.AddAsset(
        AssetName: string,
        RobloxAssetId: number,
        URL: string,
        ForceRedownload: boolean?
    )
        if CustomImageManagerAssets[AssetName] ~= nil then
            error(string.format("Asset %q already exists", AssetName))
        end

        assert(typeof(RobloxAssetId) == "number", "RobloxAssetId must be a number")

        CustomImageManagerAssets[AssetName] = {
            RobloxId = RobloxAssetId,
            Path = string.format("Obsidian/custom_assets/%s", AssetName),
            URL = URL,

            Id = nil,
        }

        CustomImageManager.DownloadAsset(AssetName, ForceRedownload)
    end

    function CustomImageManager.GetAsset(AssetName: string)
        if not CustomImageManagerAssets[AssetName] then
            return nil
        end

        local AssetData = CustomImageManagerAssets[AssetName]
        if AssetData.Id then
            return AssetData.Id
        end

        local AssetID = string.format("rbxassetid://%s", AssetData.RobloxId)

        if getcustomasset then
            local Success, NewID = pcall(getcustomasset, AssetData.Path)

            if Success and NewID then
                AssetID = NewID
            end
        end

        AssetData.Id = AssetID
        return AssetID
    end

    function CustomImageManager.DownloadAsset(AssetName: string, ForceRedownload: boolean?)
        if not getcustomasset or not writefile or not isfile then
            return false, "missing functions"
        end

        local AssetData = CustomImageManagerAssets[AssetName]

        RecursiveCreatePath(AssetData.Path, true)

        if ForceRedownload ~= true and isfile(AssetData.Path) then
            return true, nil
        end

        local success, errorMessage = pcall(function()
            writefile(AssetData.Path, game:HttpGet(AssetData.URL))
        end)

        return success, errorMessage
    end

    for AssetName, _ in CustomImageManagerAssets do
        CustomImageManager.DownloadAsset(AssetName)
    end
end

local Library = {
    LocalPlayer = LocalPlayer,
    QuickConfigProvider = nil :: any, --// set by Window:SetQuickConfig (SaveManager does it for you)
    IsRobloxFocused = true,

    --// Device \\--
    DevicePlatform = nil,
    IsMobile = false,

    --// Obsidian Windows \\--
    ScreenGui = nil,
    Floats = nil,
    Overlay = nil,

    Window = nil,
    WindowContainer = nil,

    --// Search \\--
    SearchText = "",
    Searching = false,
    GlobalSearch = false,
    LastSearchTab = nil,

    --// Tabs \\--
    ActiveTab = nil,
    PreviousTab = nil,
    Tabs = {},
    TabButtons = {},

    --// Dependency Boxes \\--
    DependencyBoxes = {},

    --// Keybinds Frame \\--
    KeybindFrame = nil,
    KeybindContainer = nil,
    KeybindToggles = {},
    KeybindMenu = nil,

    --// Notifications \\--
    Notifications = {},
    NotifySide = "Right",
    NotifyTweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),

    --// Dialogues \\--
    Dialogues = {},
    ActiveDialog = nil,

    --// Loading Window \\--
    ActiveLoading = nil,

    --// Context Menu \\--
    ContextMenus = {}, 

    --// Corners \\--
    Corners = {},
    SpecificCorners = {},
    CornerMeta = setmetatable({}, { __mode = "k" }),
    SpecificCornerMeta = setmetatable({}, { __mode = "k" }),

    --// Animations \\--
    TweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    HoverTweenInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    PressTweenInfo = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    GlideTweenInfo = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),

    TabTransitionInfo = TweenInfo.new(0.26, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
    TabSwipeOffset = 14,
    TabSwipeFrom = "bottom",

    WindowAnimationInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    WindowSlideOffset = 10,

    --// Weather backdrop
    Weather = "None",
    WeatherDim = 0.45, --// backdrop transparency while weather is on (lower = darker)
    DropdownTransitionInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    KeyPickerTransitionInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    GroupboxTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    RotatingChevronTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),

    Animations = {
        ToggleWindow = true,
        TabSwitch = true,
        Groupbox = true,
        Dropdown = true,
        KeyPicker = true
    },

    --// States \\--
    Toggled = false,
    Unloaded = false,

    --// Elements \\--
    Labels = Labels,
    Buttons = Buttons,
    Toggles = Toggles,
    Options = Options,

    --// Options \\--
    ToggleKeybind = Enum.KeyCode.RightControl,
    ShowToggleFrameInKeybinds = true,

    NotifyOnError = false,

    CantDragForced = false,
    DraggableElements = {},

    --// Pop Out \\--
    PopOutSnapDistance = 80,
    PopOutDragThreshold = 8,
    PopOutHoldTime = 0.15,

    --// Signals \\--
    Signals = {},
    UnloadSignals = {},

    OriginalMinSize = Vector2.new(480, 360),
    MinSize = Vector2.new(480, 360),
    DPIScale = 1,
    CornerRadius = 10,

    --// Scheme \\--
    --// SurfaceColor, MutedFontColor, HoverColor, InlineColor, DarkAccentColor, ToggleOffColor,
    --// FontMedium and FontBold are derived from these when a theme omits them
    IsLightTheme = false,
    Scheme = {
        BackgroundColor = Color3.fromRGB(20, 16, 17),
        MainColor = Color3.fromRGB(38, 30, 33),
        SurfaceColor = Color3.fromRGB(27, 21, 23),
        HoverColor = Color3.fromRGB(48, 38, 42),
        InlineColor = Color3.fromRGB(58, 46, 51),
        ToggleOffColor = Color3.fromRGB(38, 30, 33),
        AccentColor = Color3.fromRGB(232, 121, 155),
        OutlineColor = Color3.fromRGB(58, 46, 51),
        FontColor = Color3.fromRGB(245, 236, 238),
        MutedFontColor = Color3.fromRGB(163, 146, 151),
        Font = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular),

        RedColor = Color3.fromRGB(242, 92, 108),
        DestructiveColor = Color3.fromRGB(210, 48, 56),
        DarkColor = Color3.new(0, 0, 0),
        WhiteColor = Color3.new(1, 1, 1),

        BackgroundImage = ""
    },

    --// Registry \\--
    Registry = {},
    Scales = {},
    ScalesOffset = {},

    --// Mouse \\--
    OriginalMouseIconEnabled = UserInputService.MouseIconEnabled,
    ShowCursorBinding = string.sub(tostring({}), 10),

    --// Image Manager \\--
    ImageManager = CustomImageManager,

    --// Misc \\--
    Notify = nil, Toggle = nil -- we love luau lsp
}

if RunService:IsStudio() then
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        Library.IsMobile = true
        Library.OriginalMinSize = Vector2.new(480, 240)
    else
        Library.IsMobile = false
        Library.OriginalMinSize = Vector2.new(480, 360)
    end
else
    pcall(function()
        Library.DevicePlatform = UserInputService:GetPlatform()
    end)

    Library.IsMobile = (Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS)
    Library.OriginalMinSize = Library.IsMobile and Vector2.new(480, 240) or Vector2.new(480, 360)
end

local Templates = {
    --// UI \\--
    Frame = {
        BorderSizePixel = 0,
    },
    ImageLabel = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    },
    ImageButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
    },
    ScrollingFrame = {
        BorderSizePixel = 0,
    },
    TextLabel = {
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextBox = {
        BorderSizePixel = 0,
        FontFace = "Font",
        PlaceholderColor3 = function()
            local H, S, V = Library.Scheme.FontColor:ToHSV()
            return Color3.fromHSV(H, S, V / 2)
        end,
        Text = "",
        TextColor3 = "FontColor",
    },
    UIListLayout = {
        SortOrder = Enum.SortOrder.LayoutOrder,
    },
    UIStroke = {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    },

    --// Library \\--
    Window = {
        Title = "Fluffy Hub",
        Footer = "",
        ScriptStatus = false,
        ScriptHeartbeatTimeout = 6,
        IconRail = true,
        AdaptiveColumns = true,
        ExpandIconRail = true,
        ModuleAccents = false,
        Version = nil, --// shown under the title, e.g. "0.0.0.2" -> "Version: 0.0.0.2"

        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(740, 540),
        IconSize = UDim2.fromOffset(18, 18),

        AutoShow = true,
        Center = true,
        Resizable = true,
        AlwaysOnTop = false,

        --// Window Snapping \\--
        Snapping = false,
        SnapDistance = 28,
        SnapMargin = 8,
        SnapAvoidCoreGui = true,

        SearchbarSize = UDim2.fromScale(1, 1),
        GlobalSearch = false,
        DisableSearch = false,

        CornerRadius = 10,
        NotifySide = "Right",

        Font = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular),
        ToggleKeybind = Enum.KeyCode.RightControl,

        ShowMobileButtons = true,
        MobileButtonsSide = "Left",
        ShowToggleButton = nil, --// nil = shown on mobile only
        ToggleButtonIcon = "layout-grid",

        UnlockMouseWhileOpen = true,

        EnableSidebarResize = false,
        EnableCompacting = true,
        DisableCompactingSnap = false,
        SidebarCompacted = false,
        MinContainerWidth = 256,

        --// Snapping \\--
        MinSidebarWidth = 128,
        SidebarCompactWidth = 48,
        SidebarCollapseThreshold = 0.5,

        --// Dragging \\--
        CompactWidthActivation = 128,

        --// Background \\--
        BackgroundImage = "",

        --// Animations \\--
        Animations = {
            ToggleWindow = true,
            TabSwitch = true,
            Groupbox = true,
            Dropdown = true,
            KeyPicker = true,
            ScriptPulse = false,
        },

        TabTransitionTime = 0.22,
        TabSwipeOffset = 26,
        TabSwipeFrom = "bottom",
        TabLayout = "Side", --// "Side" column (default), or "Top" strip in the header
        SideTabsWidth = 172,
        TabButtonsStyle = {
            Gap = 2,
            Padding = 4,
            CornerRadius = 6,
            Indicator = true,
            IndicatorWidth = 3,
            IndicatorHeight = 18,
        },
    },
    Groupbox = {
        Side = 1,
        Name = "Groupbox",
        IconName = nil,
        Description = nil,
        Visible = true,
        Collapsed = false,
        DisableCollapsing = false,
        PopOut = true,
        MaxPopOutHeight = nil,
        PopOutWidth = nil,
        MaxHeight = nil, --// caps the body height; content past it scrolls inside the box
    },
    Tabbox = {
        Side = 1,
        Name = nil,
        MaxHeight = nil,
        PopOut = true,
        MaxPopOutHeight = nil,
        PopOutWidth = nil,
    },
    Settings = {
        Width = nil,
    },
    Dialog = {
        Title = "Dialog",
        Description = "Description",
        AutoDismiss = true,
        OutsideClickDismiss = true,
        FooterButtons = {}
    },
    Loading = {
        Title = "Fluffy Hub",
        Icon = 95816097006870,
        IconSize = UDim2.fromOffset(30, 30),

        LoadingIcon = CustomImageManager.GetAsset("LoadingIcon"),
        LoadingIconColor = nil,
        LoadingIconTweenTime = 1,

        CurrentStep = 0,
        TotalSteps = 10,

        ShowSidebar = false,
        AutoResizeHeight = false,
        AlwaysOnTop = true,

        WindowWidth = 450,
        WindowHeight = 275,

        ContentWidth = 450,
        SidebarWidth = 250,
    },
    Toggle = {
        Text = "Toggle",
        Default = false,

        Callback = function() end,
        Changed = function() end,

        Risky = false,
        Disabled = false,
        Visible = true,
    },
    Input = {
        Text = "Input",
        Default = "",
        Finished = false,
        Numeric = false,
        ClearTextOnFocus = true,
        ClearTextOnBlur = false,
        Placeholder = "",
        AllowEmpty = true,
        EmptyReset = "---",

        Callback = function() end,
        Changed = function() end,
        VerifyValue = nil,

        Disabled = false,
        Visible = true,
    },
    Slider = {
        Text = "Slider",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,

        Prefix = "",
        Suffix = "",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,

        AllowRightClickInput = true
    },
    Dropdown = {
        Values = {},
        DisabledValues = {},
        ValueImages = {},

        Multi = false,
        DragSelect = false,
        MaxVisibleDropdownItems = 8,
        KeepDisabledValuePosition = false,

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    ListBox = {
        Values = {},
        Height = 150,
        AllowNull = true,
        Placeholder = "Nothing here yet",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Viewport = {
        Object = nil,
        Camera = nil,
        Clone = true,
        AutoFocus = true,
        Interactive = false,
        Height = 200,
        Visible = true,
    },
    Image = {
        Image = "",
        Transparency = 0,
        BackgroundTransparency = 0,
        Color = Color3.new(1, 1, 1),
        RectOffset = Vector2.zero,
        RectSize = Vector2.zero,
        ScaleType = Enum.ScaleType.Fit,
        Height = 200,
        Visible = true,
    },
    Video = {
        Video = "",
        Looped = false,
        Playing = false,
        Volume = 1,
        Height = 200,
        Visible = true,
    },
    UIPassthrough = {
        Instance = nil,
        Height = 24,
        Visible = true,
    },

    --// Addons \\-
    KeyPicker = {
        Text = "KeyPicker",

        Default = "None",
        DefaultModifiers = {},

        Blacklisted = {},
        BlacklistedModifiers = {},
        Whitelisted = {},
        WhitelistedModifiers = {},

        Mode = "Toggle",
        Modes = { "Always", "Toggle", "Hold" },
        SyncToggleState = false,

        Callback = function() end,
        ChangedCallback = function() end,
        Changed = function() end,
        Clicked = function() end,
    },
    ColorPicker = {
        Default = Color3.new(1, 1, 1),

        Resizable = true,

        Callback = function() end,
        Changed = function() end,
    },
}

local Places = {
    Bottom = { 0, 1 },
    Right = { 1, 0 },
}
local Sizes = {
    Left = { 0.5, 1 },
    Right = { 0.5, 1 },
}
local SideIndex = {
    left = 1,
    right = 2,
}

--// Scheme Functions \\--
local SchemeReplaceAlias = {
    RedColor = "Red",
    WhiteColor = "White",
    DarkColor = "Dark"
}

local SchemeAlias = {
    Red = "RedColor",
    White = "WhiteColor",
    Dark = "DarkColor"
}

local function WithWeight(Weight: Enum.FontWeight): Font
    local Base = Library.Scheme.Font
    return Font.new(Base.Family, Weight, Base.Style)
end

--// Tones themes don't have to define; computed from the core colors so any palette works
local ActiveModuleAccent
local function GetModuleAccent()
    return ActiveModuleAccent or Library.Scheme.AccentColor
end

local SchemeDerived = {
    ModuleAccentColor = GetModuleAccent,
    SurfaceColor = function()
        return Library.Scheme.BackgroundColor:Lerp(Library.Scheme.MainColor, 0.55)
    end,
    MutedFontColor = function()
        return Library.Scheme.FontColor:Lerp(Library.Scheme.BackgroundColor, 0.44)
    end,
    --// Raised fill for hovered buttons, the active tab and selected rows
    HoverColor = function()
        return Library.Scheme.MainColor:Lerp(Library.Scheme.FontColor, 0.08)
    end,
    --// Hairlines inside boxes (header rule, dividers)
    InlineColor = function()
        return Library.Scheme.OutlineColor:Lerp(Library.Scheme.BackgroundColor, 0.45)
    end,
    --// Lower half of the slider sheen
    DarkAccentColor = function()
        return Library.Scheme.AccentColor:Lerp(Library.Scheme.BackgroundColor, 0.28)
    end,
    --// Unchecked checkbox / switch track
    ToggleOffColor = function()
        return Library.Scheme.MainColor:Lerp(Library.Scheme.OutlineColor, 0.35)
    end,
    FontMedium = function()
        return WithWeight(Enum.FontWeight.SemiBold)
    end,
    FontBold = function()
        return WithWeight(Enum.FontWeight.Bold)
    end,
}

local function GetColorLuminance(Color: Color3): number
    return Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114
end

local function GetContrastInk(Color: Color3): Color3
    return if GetColorLuminance(Color) > 0.55 then Library.Scheme.BackgroundColor else Library.Scheme.WhiteColor
end

local function RegisterCorner(Corner: UICorner, Half: boolean?, Delta: number?): UICorner
    Library.CornerMeta[Corner] = { Half = Half == true, Delta = Delta or 0 }
    table.insert(Library.Corners, Corner)
    return Corner
end

local function RegisterSpecificCorner(
    Corner: UICorner,
    Mask: { TopLeft: boolean?, TopRight: boolean?, BottomLeft: boolean?, BottomRight: boolean? }?,
    Full: boolean?
): UICorner
    Library.SpecificCornerMeta[Corner] = {
        TopLeft = if Mask then Mask.TopLeft == true else true,
        TopRight = if Mask then Mask.TopRight == true else true,
        BottomLeft = if Mask then Mask.BottomLeft == true else true,
        BottomRight = if Mask then Mask.BottomRight == true else true,
        Full = Full == true,
    }
    table.insert(Library.SpecificCorners, Corner)
    return Corner
end

local function UnregisterCorner(Corner: UICorner?)
    if not Corner then
        return
    end
    local Idx = table.find(Library.Corners, Corner)
    if Idx then
        table.remove(Library.Corners, Idx)
    end
    local SpecIdx = table.find(Library.SpecificCorners, Corner)
    if SpecIdx then
        table.remove(Library.SpecificCorners, SpecIdx)
    end
    Library.CornerMeta[Corner] = nil
    Library.SpecificCornerMeta[Corner] = nil
end

local function UnregisterScale(Scale: UIScale?)
    if not Scale then
        return
    end
    local Idx = table.find(Library.Scales, Scale)
    if Idx then
        table.remove(Library.Scales, Idx)
    end
    Library.ScalesOffset[Scale] = nil
end

local function GetViewportSize(): Vector2
    local Camera = workspace.CurrentCamera
    if Camera then
        return Camera.ViewportSize
    end
    if Library.ScreenGui and Library.ScreenGui.AbsoluteSize.X > 0 then
        return Library.ScreenGui.AbsoluteSize
    end
    return Vector2.new(1280, 720)
end

local function GetSchemeValue(Index)
    if not Index then
        return nil
    end

    local ReplaceAliasIndex = SchemeReplaceAlias[Index]
    if ReplaceAliasIndex and Library.Scheme[ReplaceAliasIndex] ~= nil then
        Library.Scheme[Index] = Library.Scheme[ReplaceAliasIndex]
        Library.Scheme[ReplaceAliasIndex] = nil

        return Library.Scheme[Index]
    end

    local AliasIndex = SchemeAlias[Index]
    if AliasIndex and Library.Scheme[AliasIndex] ~= nil then
        warn(string.format("Scheme Value %q is deprecated, please use %q instead.", Index, AliasIndex))
        return Library.Scheme[AliasIndex]
    end

    local Value = Library.Scheme[Index]
    if Value == nil and typeof(Index) == "string" and SchemeDerived[Index] then
        return SchemeDerived[Index]()
    end

    return Value
end

local function GetTextStrokeColor(): Color3
    local Color = Library.Scheme.FontColor
    return (Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114) > 0.5 and Library.Scheme.DarkColor or Library.Scheme.WhiteColor
end

--// Basic Functions \\--
local function WaitForEvent(Event, Timeout, Condition)
    local Bindable = Instance.new("BindableEvent")
    local Connection = Event:Once(function(...)
        if not Condition or typeof(Condition) == "function" and Condition(...) then
            Bindable:Fire(true)
        else
            Bindable:Fire(false)
        end
    end)
    task.delay(Timeout, function()
        Connection:Disconnect()
        Bindable:Fire(false)
    end)

    local Result = Bindable.Event:Wait()
    Bindable:Destroy()

    return Result
end

local function IsMouseInput(Input: InputObject, IncludeM2: boolean?)
    return Input.UserInputType == Enum.UserInputType.MouseButton1
        or (IncludeM2 == true and Input.UserInputType == Enum.UserInputType.MouseButton2)
        or Input.UserInputType == Enum.UserInputType.Touch
end
local function IsClickInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and Input.UserInputState == Enum.UserInputState.Begin
        and Library.IsRobloxFocused
end
local function IsHoverInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Input.UserInputState == Enum.UserInputState.Change
end
local function IsDragInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and (Input.UserInputState == Enum.UserInputState.Begin or Input.UserInputState == Enum.UserInputState.Change)
        and Library.IsRobloxFocused
end
local function IsMouseClickInput(Input: InputObject)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or
        Input.UserInputType == Enum.UserInputType.MouseButton2 or
        Input.UserInputType == Enum.UserInputType.MouseButton3
end
local function IsMovementInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Library.IsRobloxFocused
end

local function GetTableSize(Table: { [any]: any })
    local Size = 0

    for _, _ in Table do
        Size += 1
    end

    return Size
end
local function IsSequentialArray(Table: { [any]: any })
    for Key in Table do
        if typeof(Key) ~= "number" or Key < 1 or Key % 1 ~= 0 then
            return false
        end
    end

    return true
end

local function StopTween(Tween: TweenBase, Destroy: boolean?)
    if not Tween then
        return
    end

    if Tween.PlaybackState == Enum.PlaybackState.Playing then
        Tween:Cancel()
    end

    if Destroy == true then
        pcall(Tween.Destroy, Tween)
    end
end

local function Trim(Text: string)
    return Text:match("^%s*(.-)%s*$")
end
local function Round(Value, Rounding)
    assert(Rounding >= 0, "Invalid rounding number.")

    if Rounding == 0 then
        return math.floor(Value + 0.5)
    end

    return tonumber(string.format("%." .. Rounding .. "f", Value))
end

--// Fuzzy Search \\--
local function LowerText(Text: string): string
    return (Text:lower():gsub("[\195\206\208][\128-\191]", function(Char)
        local Code = utf8.codepoint(Char)
        if (Code >= 0xC0 and Code <= 0xDE and Code ~= 0xD7) or (Code >= 0x391 and Code <= 0x3AB) or (Code >= 0x410 and Code <= 0x42F) then
            return utf8.char(Code + 32)
        elseif Code >= 0x400 and Code <= 0x40F then
            return utf8.char(Code + 80)
        end

        return Char
    end))
end

local function FuzzyScore(Text: string, Search: string): (boolean, number)
    if Search == "" then
        return true, 0
    end
    if Text == "" then
        return false, 0
    end

    --// Fast path: literal substring match (also the best possible score) \\--
    local ExactIdx = Text:find(Search, 1, true)
    if ExactIdx then
        local PrevChar = ExactIdx > 1 and Text:sub(ExactIdx - 1, ExactIdx - 1) or ""
        local AtBoundary = ExactIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

        return true, 1e5 - ExactIdx + (AtBoundary and 500 or 0) + (Search:len() * 5)
    end

    --// Fallback: fuzzy, in-order, non-consecutive character matching \\--
    local TextChars, SearchChars = {}, {}
    for Char in Text:gmatch(utf8.charpattern) do table.insert(TextChars, Char) end
    for Char in Search:gmatch(utf8.charpattern) do table.insert(SearchChars, Char) end

    local TextLen, SearchLen = #TextChars, #SearchChars
    if SearchLen > TextLen then
        return false, 0
    end

    local SearchIdx = 1
    local Score = 0
    local RunLength = 0
    local LastMatchIdx = 0

    for TextIdx = 1, TextLen do
        if SearchIdx > SearchLen then
            break
        end

        if TextChars[TextIdx] == SearchChars[SearchIdx] then
            local PrevChar = TextIdx > 1 and TextChars[TextIdx - 1] or ""
            local AtBoundary = TextIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

            RunLength = (LastMatchIdx == TextIdx - 1) and (RunLength + 1) or 1
            Score += 1 + (AtBoundary and 6 or 0) + math.min(RunLength - 1, 5) * 3

            LastMatchIdx = TextIdx
            SearchIdx += 1
        end
    end

    if SearchIdx <= SearchLen then
        return false, 0 --// Not every Search character was found, in order
    end

    Score -= (LastMatchIdx - SearchLen) * 0.05 --// Slightly favour tighter matches
    return true, Score
end

local function NormalizeSearch(Search: string): string
    return (Search:gsub("%s+", ""))
end

local function TryFuzzyMatch(Text: any, Search: string): (boolean, number)
    if typeof(Text) ~= "string" or Text == "" then
        return false, 0
    end

    return FuzzyScore(LowerText(Text), Search)
end

local function FuzzyMatchScore(Text: any, Search: string): number
    if typeof(Text) ~= "string" or Text == "" then
        return 0
    end

    local Normalized = NormalizeSearch(LowerText(Text))
    local Matched, Score = FuzzyScore(Normalized, Search)
    if not Matched then
        return 0
    end

    if Normalized == Search then
        Score += 1000
    end

    return Score
end

local function MatchesSearch(ElementInfo, Search: string, ForceMatch: boolean?): boolean
    if not ElementInfo then
        return false
    end
    if ForceMatch then
        return true
    end

    if TryFuzzyMatch(ElementInfo.Text, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.Tooltip, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.DisabledTooltip, Search) then
        return true
    end

    --// Optional: search inside Dropdown value lists, so e.g. searching a specific option name reveals the Dropdown that contains it \\--
    if typeof(ElementInfo.Values) == "table" then
        local Checked = 0
        for Key, Value in ElementInfo.Values do
            Checked += 1
            if Checked > 200 then
                break
            end

            if TryFuzzyMatch(Value, Search) or (typeof(Value) ~= "string" and TryFuzzyMatch(tostring(Value), Search)) then
                return true
            end
            if typeof(Key) == "string" and TryFuzzyMatch(Key, Search) then
                return true
            end
        end
    end

    return false
end

local function GetPlayers(ExcludeLocalPlayer: boolean?)
    local PlayerList = Players:GetPlayers()

    if ExcludeLocalPlayer then
        local Idx = table.find(PlayerList, LocalPlayer)
        if Idx then
            table.remove(PlayerList, Idx)
        end
    end

    table.sort(PlayerList, function(Player1, Player2)
        return Player1.Name:lower() < Player2.Name:lower()
    end)

    return PlayerList
end
local function GetTeams()
    local TeamList = Teams:GetTeams()

    table.sort(TeamList, function(Team1, Team2)
        return Team1.Name:lower() < Team2.Name:lower()
    end)

    return TeamList
end

function Library:UpdateDependencyBoxes()
    for _, Depbox in Library.DependencyBoxes do
        Depbox:Update(true)
    end

    if Library.Searching then
        Library:UpdateSearch(Library.SearchText)
    end
end

function Library:UpdateAddons(Parent)
    if not Parent or not Parent.Addons then
        return
    end

    for _, Addon in Parent.Addons do
        Addon:Update()
    end
end

local function CheckDepbox(Box, Search, ForceVisible: boolean?)
    local VisibleElements = 0
    local BestScore = 0

    for _, ElementInfo in Box.Elements do
        if ElementInfo.Type == "Divider" then
            ElementInfo.Holder.Visible = false
            continue
        elseif ElementInfo.SubButton then
            --// Check if any of the Buttons Name matches with Search
            local Visible = false

            --// Check if Search matches Element's Name and if Element is Visible
            if MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Base.Visible = false
            end
            if MatchesSearch(ElementInfo.SubButton, Search, ForceVisible) and ElementInfo.SubButton.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
            else
                ElementInfo.SubButton.Base.Visible = false
            end
            ElementInfo.Holder.Visible = Visible
            if Visible then
                VisibleElements += 1
            end

            continue
        end

        --// Check if Search matches Element's Name/Values and if Element is Visible
        if MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible ~= false then
            ElementInfo.Holder.Visible = true
            VisibleElements += 1
            BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
        else
            ElementInfo.Holder.Visible = false
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        local DepVisible, DepScore = CheckDepbox(Depbox, Search, ForceVisible)
        VisibleElements += DepVisible
        if DepScore > BestScore then
            BestScore = DepScore
        end
    end

    Box.Holder.Visible = VisibleElements > 0
    return VisibleElements, BestScore
end
local function RestoreDepbox(Box)
    for _, ElementInfo in Box.Elements do
        ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

        if ElementInfo.SubButton then
            ElementInfo.Base.Visible = ElementInfo.Visible
            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        RestoreDepbox(Depbox)
    end

    Box.Holder.Visible = Box.Visible
    if Box.Visible then
        Box:Resize()
    end
end

--// Pop Out
function SyncPopOutVisibility(Box: any)
    if not Box.PopOutFloat then
        return
    end

    Box.PopOutFloat.Visible = Box.BoxHolder.Visible ~= false and Box.Visible ~= false
end

local function RegisterPopOutClone(Source: Instance, Clone: Instance)
    local SourceProps = Library.Registry[Source]
    if SourceProps then
        local CloneProps = {}
        for Property, Index in SourceProps do
            if Property ~= "FontFace" then
                CloneProps[Property] = Index
            end
        end
        if next(CloneProps) then
            Library.Registry[Clone] = CloneProps
        end
    end

    local SourceChildren = Source:GetChildren()
    local CloneChildren = Clone:GetChildren()
    for Index = 1, math.min(#SourceChildren, #CloneChildren) do
        RegisterPopOutClone(SourceChildren[Index], CloneChildren[Index])
    end
end

local function DimPopOutClone(Root: GuiObject)
    for _, Descendant in Root:QueryDescendants("TextLabel, TextButton, TextBox") do
        Descendant.TextTransparency = math.max(Descendant.TextTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("ImageLabel, ImageButton") do
        Descendant.ImageTransparency = math.max(Descendant.ImageTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("GuiButton") do
        Descendant.Active = false
        Descendant.AutoButtonColor = false
    end
end

local function IsScreenPointOutsideMain(Point: Vector2): boolean
    local MainFrame = Library.Window and Library.Window.MainFrame
    if not MainFrame or not Library.Toggled or not MainFrame.Visible then
        return true
    end

    return not Library:MouseIsOverFrame(MainFrame, Point)
end

local function GetTopFloatAt(Point: Vector2): GuiObject?
    local Best: GuiObject? = nil
    local BestOrder = -math.huge
    local Floats = Library.Floats

    for _, Surface in Library.DraggableElements do
        if not Surface or not Surface.Parent or not Surface.Visible then
            continue
        end
        if Floats and Surface.Parent ~= Floats then
            continue
        end
        if not Library:MouseIsOverFrame(Surface, Point) then
            continue
        end

        local SiblingIndex = tonumber(select(2, pcall(function() return Surface:GetSiblingIndex() end))) or 0
        local Order = Surface.ZIndex * 100000 + SiblingIndex
        if Order >= BestOrder then
            BestOrder = Order
            Best = Surface
        end
    end

    return Best
end

local function GetPopOutBodyMaxHeight(Box: any, Reserved: number): number
    local Float = Box.PopOutFloat
    local ScreenGui = Library.ScreenGui
    if not Float or not ScreenGui then
        return math.huge
    end

    local Gap = 12 * Library.DPIScale
    local MaxBottom = ScreenGui.AbsolutePosition.Y + ScreenGui.AbsoluteSize.Y - Gap
    local Available = math.min(MaxBottom - Float.AbsolutePosition.Y, ScreenGui.AbsoluteSize.Y * 0.9)
    local ScreenMax = math.max(0, Available / Library.DPIScale - Reserved)

    local CustomMax = Box.PopOutMaxHeight
    if typeof(CustomMax) == "number" then
        return math.min(ScreenMax, math.max(0, CustomMax))
    end

    return ScreenMax
end

--// Search
local UpdatingSearch = false
local function ApplySearchToTab(Tab, Search)
    if not Tab then
        return false, 0
    end

    local HasVisible = false
    local BestScore = 0

    --// If the Tab itself (or its parent module) matches Search, pull its contents along with it \\--
    local ParentName = Tab.ParentTab and Tab.ParentTab.Name or nil
    local TabMatches = TryFuzzyMatch(Tab.Name, Search) or TryFuzzyMatch(Tab.Description, Search) or TryFuzzyMatch(ParentName, Search)
    BestScore = math.max(BestScore, FuzzyMatchScore(Tab.Name, Search), FuzzyMatchScore(Tab.Description, Search), FuzzyMatchScore(ParentName, Search))

    for _, Groupbox in Tab.Groupboxes do
        if Groupbox.Visible == false then
            continue
        end

        --// Optional: matching the Groupbox's own name/description reveals every element inside it, without needing each one to match too
        local GroupboxMatches = TabMatches or (TryFuzzyMatch(Groupbox.Name, Search) or TryFuzzyMatch(Groupbox.Description, Search))
        BestScore = math.max(BestScore, FuzzyMatchScore(Groupbox.Name, Search), FuzzyMatchScore(Groupbox.Description, Search))

        local VisibleElements = 0
        for _, ElementInfo in Groupbox.Elements do
            if ElementInfo.Type == "Divider" then
                ElementInfo.Holder.Visible = false
                continue
            elseif ElementInfo.SubButton then
                --// Check if any of the Buttons Name matches with Search
                local Visible = false
                if MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                    Visible = true
                    ElementInfo.Base.Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
                else
                    ElementInfo.Base.Visible = false
                end

                if MatchesSearch(ElementInfo.SubButton, Search, GroupboxMatches) and ElementInfo.SubButton.Visible then
                    Visible = true
                    ElementInfo.SubButton.Base.Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
                else
                    ElementInfo.SubButton.Base.Visible = false
                end

                ElementInfo.Holder.Visible = Visible
                if Visible then
                    VisibleElements += 1
                end

                continue
            end

            --// Check if Search matches Element's Name/Values and if Element is Visible
            if MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible ~= false then
                ElementInfo.Holder.Visible = true
                VisibleElements += 1
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Holder.Visible = false
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            local DepVisible, DepScore = CheckDepbox(Depbox, Search, GroupboxMatches)
            VisibleElements += DepVisible
            if DepScore > BestScore then
                BestScore = DepScore
            end
        end

        --// Update Groupbox Size and Visibility if found any element
        if VisibleElements > 0 then
            Groupbox:Resize()
            HasVisible = true
        end
        Groupbox.BoxHolder.Visible = VisibleElements > 0
        SyncPopOutVisibility(Groupbox)
    end

    for _, DepGroupbox in Tab.DependencyGroupboxes or {} do
        if not DepGroupbox.Visible then
            DepGroupbox.Holder.Visible = false
            continue
        end

        local DepVisible, DepScore = CheckDepbox(DepGroupbox, Search, TabMatches)
        if DepVisible > 0 then
            DepGroupbox:Resize()
            HasVisible = true
            BestScore = math.max(BestScore, DepScore)
        end
        DepGroupbox.Holder.Visible = DepVisible > 0
    end

    for _, Tabbox in Tab.Tabboxes do
        local VisibleTabs = 0
        local VisibleElements = {}
        local SubTabScores = {}

        for _, SubTab in Tabbox.Tabs do
            VisibleElements[SubTab] = 0

            --// Optional: matching a Tabbox sub-tab's own name reveals every element inside it, without needing each one to match too
            local SubTabMatches = TabMatches or TryFuzzyMatch(SubTab.Name, Search)
            local SubScore = FuzzyMatchScore(SubTab.Name, Search)
            BestScore = math.max(BestScore, SubScore)

            for _, ElementInfo in SubTab.Elements do
                if ElementInfo.Type == "Divider" then
                    ElementInfo.Holder.Visible = false
                    continue
                elseif ElementInfo.SubButton then
                    --// Check if any of the Buttons Name matches with Search
                    local Visible = false
                    if MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                        Visible = true
                        ElementInfo.Base.Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.Base.Visible = false
                    end

                    if MatchesSearch(ElementInfo.SubButton, Search, SubTabMatches) and ElementInfo.SubButton.Visible then
                        Visible = true
                        ElementInfo.SubButton.Base.Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.SubButton.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.SubButton.Base.Visible = false
                    end

                    ElementInfo.Holder.Visible = Visible
                    if Visible then
                        VisibleElements[SubTab] += 1
                    end

                    continue
                end

                --// Check if Search matches Element's Name/Values and if Element is Visible
                if MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible ~= false then
                    ElementInfo.Holder.Visible = true
                    VisibleElements[SubTab] += 1
                    local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                    SubScore = math.max(SubScore, ElementScore)
                    BestScore = math.max(BestScore, ElementScore)
                else
                    ElementInfo.Holder.Visible = false
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                local DepVisible, DepScore = CheckDepbox(Depbox, Search, SubTabMatches)
                VisibleElements[SubTab] += DepVisible
                SubScore = math.max(SubScore, DepScore)
                BestScore = math.max(BestScore, DepScore)
            end

            SubTabScores[SubTab] = SubScore
        end

        local BestSubTab = nil
        local BestSubScore = -1

        for SubTab, Visible in VisibleElements do
            SubTab.ButtonHolder.Visible = Visible > 0
            if Visible > 0 then
                VisibleTabs += 1
                HasVisible = true

                local SubScore = SubTabScores[SubTab] or 0
                if SubScore > BestSubScore then
                    BestSubScore = SubScore
                    BestSubTab = SubTab
                end
            end
        end

        local ActiveSubTab = Tabbox.ActiveTab
        local ActiveSubVisible = ActiveSubTab and (VisibleElements[ActiveSubTab] or 0) > 0
        local ActiveSubScore = ActiveSubTab and (SubTabScores[ActiveSubTab] or -1) or -1

        if ActiveSubVisible and ActiveSubScore >= BestSubScore then
            ActiveSubTab:Resize()
        elseif BestSubTab then
            BestSubTab:Show()
        end

        --// Update Tabbox Visibility if any visible
        Tabbox.BoxHolder.Visible = VisibleTabs > 0
        SyncPopOutVisibility(Tabbox)
    end

    return HasVisible, BestScore
end

local function ResetTab(Tab)
    if not Tab then
        return
    end

    for _, Groupbox in Tab.Groupboxes do
        for _, ElementInfo in Groupbox.Elements do
            ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

            if ElementInfo.SubButton then
                ElementInfo.Base.Visible = ElementInfo.Visible
                ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            RestoreDepbox(Depbox)
        end

        Groupbox:Resize()
        Groupbox.BoxHolder.Visible = Groupbox.Visible ~= false
        SyncPopOutVisibility(Groupbox)
    end

    for _, DepGroupbox in Tab.DependencyGroupboxes or {} do
        RestoreDepbox(DepGroupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        for _, SubTab in Tabbox.Tabs do
            for _, ElementInfo in SubTab.Elements do
                ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

                if ElementInfo.SubButton then
                    ElementInfo.Base.Visible = ElementInfo.Visible
                    ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                RestoreDepbox(Depbox)
            end

            SubTab.ButtonHolder.Visible = true
        end

        if Tabbox.ActiveTab then
            Tabbox.ActiveTab:Resize()
        end
        Tabbox.BoxHolder.Visible = true
        SyncPopOutVisibility(Tabbox)
    end
end

function Library:UpdateSearch(SearchText, FromTabSwitch: boolean?)
    if UpdatingSearch then
        return
    end
    UpdatingSearch = true
    Library.SearchText = SearchText

    local TabsToSearch = {}
    for _, Tab in Library.Tabs do
        if typeof(Tab) == "table" and not Tab.IsKeyTab and not Tab.IsCustomTab then
            table.insert(TabsToSearch, Tab)
        end
    end

    for _, Tab in TabsToSearch do
        ResetTab(Tab)
    end

    local Search = NormalizeSearch(LowerText(SearchText))
    if Trim(Search) == "" then
        Library.Searching = false
        Library.LastSearchTab = nil
        if Library.ActiveTab and Library.ActiveTab.RefreshSides then
            Library.ActiveTab:RefreshSides()
        end
        UpdatingSearch = false
        return
    end

    if not Library.GlobalSearch then
        local Active = Library.ActiveTab
        if not Active or Active.IsKeyTab or Active.IsCustomTab then
            Library.Searching = false
            Library.LastSearchTab = nil
            UpdatingSearch = false
            return
        end

        Library.Searching = true
        ApplySearchToTab(Active, Search)
        if Active.RefreshSides then
            Active:RefreshSides()
        end
        Library.LastSearchTab = Active
        UpdatingSearch = false
        return
    end

    Library.Searching = true

    local BestTab = nil
    local BestScore = -1
    local ActiveScore = -1
    local ActiveHasVisible = false

    for _, Tab in TabsToSearch do
        local HasVisible, Score = ApplySearchToTab(Tab, Search)
        if not HasVisible then
            continue
        end

        if Tab == Library.ActiveTab then
            ActiveHasVisible = true
            ActiveScore = Score
        end
        if Score > BestScore then
            BestScore = Score
            BestTab = Tab
        end
    end

    local StayOnActive = FromTabSwitch or (ActiveHasVisible and ActiveScore >= BestScore)
    if StayOnActive and Library.ActiveTab then
        if Library.ActiveTab.RefreshSides then
            Library.ActiveTab:RefreshSides()
        end
    elseif BestTab then
        local SearchMarker = SearchText
        task.defer(function()
            if Library.SearchText ~= SearchMarker or Library.Unloaded then
                return
            end

            if Library.ActiveTab ~= BestTab then
                UpdatingSearch = true
                BestTab:Show()
                UpdatingSearch = false
            elseif Library.ActiveTab and Library.ActiveTab.RefreshSides then
                Library.ActiveTab:RefreshSides()
            end
        end)
    elseif Library.ActiveTab and Library.ActiveTab.RefreshSides then
        Library.ActiveTab:RefreshSides()
    end

    Library.LastSearchTab = nil
    UpdatingSearch = false
end

function Library:GetSchemeColor(Index: string): any
    return GetSchemeValue(Index)
end

function Library:AddToRegistry(Instance, Properties)
    Library.Registry[Instance] = Properties
end

function Library:RemoveFromRegistry(Instance)
    Library.Registry[Instance] = nil
end

function Library:UpdateColorsUsingRegistry()
    for Instance, Properties in Library.Registry do
        for Property, Index in Properties do
            local SchemeValue = GetSchemeValue(Index)

            if SchemeValue or typeof(Index) == "function" then
                Instance[Property] = SchemeValue or Index()
            end
        end
    end
end

function Library:SetDPIScale(DPIScale: number)
    Library.DPIScale = DPIScale / 100
    Library.MinSize = Library.OriginalMinSize * Library.DPIScale

    for _, UIScale in Library.Scales do
        UIScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[UIScale]) or 0)
    end

    for _, Option in Options do
        if Option.Type == "Dropdown" then
            Option:RecalculateListSize()
            Option:RefreshPool()
        end
    end

    for _, Notification in Library.Notifications do
        Notification:Resize()
    end
end

function Library:GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
    local ConnectionType = typeof(Connection)
    if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
        table.insert(Library.Signals, Connection)
    end

    return Connection
end

function IsValidCustomIcon(Icon: string)
    return typeof(Icon) == "string" and (Icon:match("^rbxasset://textures/") or Icon:match("roblox%.com/asset/%?id=") or Icon:match("rbxthumb://type="))
end

local function IsCustomAssetIcon(Icon: string, IncludeAssetId: boolean)
    return typeof(Icon) == "string" and (Icon:match("^content://") or (Icon:match("^rbxasset://%x+/") or Icon:match("^rbxasset://[^/]+/")) or (IncludeAssetId == true and Icon:match("^rbxassetid://")))
end

type Icon = {
    Url: string,
    Id: number,
    IconName: string,
    ImageRectOffset: Vector2,
    ImageRectSize: Vector2,
    FontFace: Font?,
    Text: string?,
    Custom: boolean?,
}

type IconModule = {
    Icons: { string },
    GetAsset: (Name: string) -> Icon?,
}

local FetchIcons = false
local Icons: IconModule | nil = nil

function Library:GetIcon(IconName: string): Icon?
    if not FetchIcons or not Icons then
        return nil
    end

    local Success, Icon = pcall(Icons.GetAsset, IconName)
    return if Success then Icon else nil
end

function Library:GetCustomIcon(IconName: string): any
    if not IconName then
        return nil
    end

    if tonumber(IconName) then
        IconName = string.format("rbxassetid://%s", tostring(IconName))
    end

    if IsCustomAssetIcon(IconName, true) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
        }
    elseif IsValidCustomIcon(IconName) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
            Custom = true,
        }
    end

    local LucideIcon = Library:GetIcon(IconName)
    if LucideIcon then
        return LucideIcon
    end

    return nil
end

function Library:Validate(Table: { [string]: any }, Template: { [string]: any }): { [string]: any }
    if typeof(Table) ~= "table" then
        return Template
    end

    for k, v in Template do
        if typeof(k) == "number" then
            continue
        end

        if typeof(v) == "table" then
            Table[k] = Library:Validate(Table[k], v)
        elseif Table[k] == nil then
            Table[k] = v
        end
    end

    return Table
end

--// Creator Functions \\--
local function FillInstance(Table: { [string]: any }, Instance: GuiObject)
    local ThemeProperties = Library.Registry[Instance] or {}

    for key, value in Table do
        if key ~= "Text" then
            local SchemeValue = GetSchemeValue(value)

            if SchemeValue or typeof(value) == "function" then
                ThemeProperties[key] = value
                value = SchemeValue or value()
            else
                ThemeProperties[key] = nil
            end
        end

        Instance[key] = value
    end

    if GetTableSize(ThemeProperties) > 0 then
        Library.Registry[Instance] = ThemeProperties
    end
end

local function New(ClassName: string, Properties: { [string]: any }): any
    local Instance = Instance.new(ClassName)

    if Templates[ClassName] then
        FillInstance(Templates[ClassName], Instance)
    end
    FillInstance(Properties, Instance)

    if Properties["Parent"] and not Properties["ZIndex"] then
        pcall(function()
            Instance.ZIndex = Properties.Parent.ZIndex
        end)
    end

    return Instance
end

--// Shared hover + press feel: OnHover(bool) restyles, Scale (a UIScale) dips while held
local function BindInteraction(Button: GuiButton, Info: { OnHover: ((boolean) -> ())?, Scale: UIScale?, PressScale: number?, Enabled: (() -> boolean)? })
    local Hovering, Holding = false, false

    local function IsEnabled()
        return Info.Enabled == nil or Info.Enabled()
    end

    local function SetHover(State: boolean)
        if Hovering == State then
            return
        end

        Hovering = State
        if Info.OnHover then
            Info.OnHover(State and IsEnabled())
        end
    end

    local function SetHold(State: boolean)
        if Holding == State or not Info.Scale then
            return
        end

        Holding = State
        TweenService:Create(Info.Scale, State and Library.PressTweenInfo or Library.GlideTweenInfo, {
            Scale = State and (Info.PressScale or 0.94) or 1,
        }):Play()
    end

    local Connections = {
        Button.MouseEnter:Connect(function()
            SetHover(true)
        end),
        Button.MouseLeave:Connect(function()
            SetHover(false)
            SetHold(false)
        end),
        Button.MouseButton1Down:Connect(function()
            if IsEnabled() then
                SetHold(true)
            end
        end),
        Button.MouseButton1Up:Connect(function()
            SetHold(false)
        end),
    }

    return {
        IsHovering = function()
            return Hovering
        end,
        Disconnect = function()
            for _, Connection in Connections do
                Connection:Disconnect()
            end
        end,
    }
end

--// Icon Instances \\--
local IconTextProperties = { ImageColor3 = "TextColor3", ImageTransparency = "TextTransparency" }

local function IconProperties(ClassName: string, Properties: { [string]: any }): { [string]: any }
    if ClassName ~= "TextLabel" and ClassName ~= "TextButton" then
        return Properties
    end

    local Mapped: { [string]: any } = {}
    for Property, Value in Properties do
        Mapped[IconTextProperties[Property] or Property] = Value
    end

    return Mapped
end

local function ImageContent(Icon: Icon?): { [string]: any }
    return {
        Image = Icon and Icon.Url or "",
        ImageRectOffset = Icon and Icon.ImageRectOffset or Vector2.zero,
        ImageRectSize = Icon and Icon.ImageRectSize or Vector2.zero,
    }
end

local function SetIconProperties(Target: GuiObject, Properties: { [string]: any })
    FillInstance(IconProperties(Target.ClassName, Properties), Target)
end

local function TweenIcon(Target: GuiObject, Properties: { [string]: any }): Tween
    local Tween = TweenService:Create(Target, Library.TweenInfo, IconProperties(Target.ClassName, Properties))
    Tween:Play()

    return Tween
end

--// Icons are always Image instances; font icons render through ApplyLucideIcon's text overlay,
--// so callers can keep tweening ImageColor3/ImageTransparency directly
function Library:CreateIcon(Icon: Icon?, Properties: { [string]: any }?, IsButton: boolean?): GuiObject
    local Merged: { [string]: any } = {
        BackgroundTransparency = 1,
        ImageColor3 = Color3.new(1, 1, 1),
        ScaleType = Enum.ScaleType.Fit,
    }

    if Properties then
        for Property, Value in Properties do
            Merged[Property] = Value
        end
    end

    return Library:ApplyIcon(New(if IsButton then "ImageButton" else "ImageLabel", Merged), Icon)
end

local LucideIconConnections = setmetatable({}, { __mode = "k" })

local function ClearLucideIconConnections(ImageGui: GuiObject)
    local Conns = LucideIconConnections[ImageGui]
    if not Conns then
        return
    end
    for _, Conn in Conns do
        if Conn and Conn.Connected then
            Conn:Disconnect()
        end
    end
    LucideIconConnections[ImageGui] = nil
end

function Library:ApplyIcon(Target: GuiObject, Icon: Icon?): GuiObject
    if not (Target:IsA("ImageLabel") or Target:IsA("ImageButton")) then
        return Target
    end

    if Icon then
        Library:ApplyLucideIcon(Target, Icon)
    else
        ClearLucideIconConnections(Target)
        local FontLabel = Target:FindFirstChild("__IconFont")
        if FontLabel then
            Library:RemoveFromRegistry(FontLabel)
            FontLabel:Destroy()
        end
        FillInstance(ImageContent(nil), Target)
    end

    return Target
end

function Library:ApplyLucideIcon(ImageGui: any, Icon: any, Rotation: number?)
    if not ImageGui or not Icon then
        return
    end

    if not (ImageGui:IsA("ImageLabel") or ImageGui:IsA("ImageButton")) then
        return
    end

    ImageGui.Rotation = Rotation or ImageGui.Rotation

    local FontLabel = ImageGui:FindFirstChild("__IconFont")
    if Icon.FontFace and Icon.Text then
        if not FontLabel then
            ClearLucideIconConnections(ImageGui)
            FontLabel = New("TextLabel", {
                Name = "__IconFont",
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                RichText = false,
                TextScaled = false,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                Parent = ImageGui,
            })
            Library:RemoveFromRegistry(FontLabel)

            local SyncLabel = function()
                if not FontLabel.Parent then
                    return
                end

                FontLabel.TextColor3 = ImageGui.ImageColor3
                FontLabel.TextTransparency = ImageGui.ImageTransparency
            end

            local SyncTextSize = function()
                if not FontLabel.Parent then
                    return
                end

                local Absolute = ImageGui.AbsoluteSize
                local Side = math.min(Absolute.X, Absolute.Y) / Library.DPIScale
                FontLabel.TextSize = math.max(1, math.floor(Side + 0.5))
            end

            SyncLabel()
            SyncTextSize()

            LucideIconConnections[ImageGui] = {
                ImageGui:GetPropertyChangedSignal("ImageColor3"):Connect(SyncLabel),
                ImageGui:GetPropertyChangedSignal("ImageTransparency"):Connect(SyncLabel),
                ImageGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(SyncTextSize),
            }
            FontLabel.Destroying:Once(function()
                ClearLucideIconConnections(ImageGui)
            end)
        else
            Library:RemoveFromRegistry(FontLabel)
        end

        FontLabel.FontFace = Icon.FontFace
        FontLabel.Text = Icon.Text
        FontLabel.TextScaled = false
        FontLabel.TextWrapped = false
        FontLabel.TextXAlignment = Enum.TextXAlignment.Center
        FontLabel.TextYAlignment = Enum.TextYAlignment.Center
        FontLabel.TextColor3 = ImageGui.ImageColor3
        FontLabel.TextTransparency = ImageGui.ImageTransparency

        local Absolute = ImageGui.AbsoluteSize
        local Side = math.min(Absolute.X, Absolute.Y) / Library.DPIScale
        if Side > 0 then
            FontLabel.TextSize = math.max(1, math.floor(Side + 0.5))
        else
            local OffsetSize = ImageGui.Size
            FontLabel.TextSize = math.max(1, math.floor(math.min(OffsetSize.X.Offset, OffsetSize.Y.Offset) + 0.5))
        end

        FontLabel.Visible = true
        ImageGui.ClipsDescendants = true
        ImageGui.Image = ""
        return
    end

    ClearLucideIconConnections(ImageGui)
    if FontLabel then
        Library:RemoveFromRegistry(FontLabel)
        FontLabel:Destroy()
    end

    ImageGui.Image = Icon.Url or ImageGui.Image
    ImageGui.ImageRectOffset = Icon.ImageRectOffset or ImageGui.ImageRectOffset
    ImageGui.ImageRectSize = Icon.ImageRectSize or ImageGui.ImageRectSize
end

--// Main Instances \\-
local function SafeParentUI(Instance: Instance, Parent: Instance | () -> Instance)
    local success, _error = pcall(function()
        if not Parent then
            Parent = CoreGui
        end

        local DestinationParent
        if typeof(Parent) == "function" then
            DestinationParent = Parent()
        else
            DestinationParent = Parent
        end

        Instance.Parent = DestinationParent
    end)

    if not (success and Instance.Parent) then
        Instance.Parent = Library.LocalPlayer:WaitForChild("PlayerGui", math.huge)
    end
end

local function ParentUI(UI: Instance, SkipHiddenUI: boolean?)
    if SkipHiddenUI then
        SafeParentUI(UI, CoreGui)
        return
    end

    pcall(protectgui, UI)
    SafeParentUI(UI, gethui)
end

local function SetAlwaysOnTop(Gui: ScreenGui, Enabled: boolean)
    if not Gui then
        return
    end

    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(Gui, "OnTopOfCoreBlur", Enabled)
        elseif setscriptable then
            setscriptable(Gui, "OnTopOfCoreBlur", true)
            Gui.OnTopOfCoreBlur = Enabled
            setscriptable(Gui, "OnTopOfCoreBlur", false)
        end
    end)
end

local ScreenGui = New("ScreenGui", {
    Name = "Obsidian",
    DisplayOrder = 998,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
ParentUI(ScreenGui)
Library.ScreenGui = ScreenGui

--// Lightweight overlay ScreenGui isolates frequent animations (notifications, tooltips, island, floats)
--// from the main window's GuiLayerCollector batch so they never force a full-window C++ rebuild.
local OverlayScreenGui = New("ScreenGui", {
    Name = "ObsidianOverlay",
    DisplayOrder = 999,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
ParentUI(OverlayScreenGui)
Library.OverlayScreenGui = OverlayScreenGui

local function BindRegistryCleanup(Gui: ScreenGui)
    Gui.DescendantRemoving:Connect(function(Instance)
        if not Library.Registry[Instance] then
            return
        end
        task.defer(function()
            if Instance.Parent and (Instance:IsDescendantOf(ScreenGui) or Instance:IsDescendantOf(OverlayScreenGui)) then
                return
            end

            Library:RemoveFromRegistry(Instance)
        end)
    end)
end
BindRegistryCleanup(ScreenGui)
BindRegistryCleanup(OverlayScreenGui)

local ModalElement = New("TextButton", {
    BackgroundTransparency = 1,
    Modal = false,
    Size = UDim2.fromScale(0, 0),
    AnchorPoint = Vector2.zero,
    Text = "",
    ZIndex = -999,
    Parent = ScreenGui,
})

--// Floats and Overlays
local Floats = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 10,
    Active = false,
    Parent = OverlayScreenGui,
})

local Overlay = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 20,
    Active = false,
    Parent = ScreenGui,
})

Library.Floats = Floats
Library.Overlay = Overlay

--// Weather: a dimmed full-screen backdrop with falling particles, shown only while the menu is open
local SetWeatherShown
do
    local WeatherPresets = {
        Snow = {
            Count = 70,
            Make = function()
                local Size = math.random(2, 5)
                return {
                    Size = Vector2.new(Size, Size),
                    Round = true,
                    Color = Color3.new(1, 1, 1),
                    Transparency = math.random(10, 50) / 100,
                    Fall = math.random(25, 60),
                    Drift = 0,
                    Sway = math.random(8, 22),
                    SwaySpeed = math.random(5, 12) / 10,
                    Spin = 0,
                }
            end,
        },
        Rain = {
            Count = 90,
            Make = function()
                return {
                    Size = Vector2.new(1, math.random(12, 24)),
                    Round = false,
                    Color = Color3.fromRGB(180, 200, 230),
                    Transparency = math.random(40, 70) / 100,
                    Fall = math.random(700, 1000),
                    Drift = 0.2, --// horizontal speed as a fraction of fall speed
                    Sway = 0,
                    SwaySpeed = 0,
                    Spin = 0,
                }
            end,
        },
        Sakura = {
            Count = 40,
            Make = function()
                local Tints = {
                    Color3.fromRGB(255, 183, 197),
                    Color3.fromRGB(255, 205, 215),
                    Color3.fromRGB(248, 160, 182),
                }
                return {
                    Size = Vector2.new(math.random(6, 9), math.random(4, 6)),
                    Round = true,
                    Color = Tints[math.random(1, #Tints)],
                    Transparency = math.random(5, 30) / 100,
                    Fall = math.random(35, 70),
                    Drift = math.random(20, 50) / 100,
                    Sway = math.random(12, 28),
                    SwaySpeed = math.random(4, 9) / 10,
                    Spin = math.random(40, 120) * (math.random() < 0.5 and -1 or 1),
                }
            end,
        },
    }

    local Backdrop = New("Frame", {
        Active = false,
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Name = "Weather",
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        ZIndex = 0, --// sits under the window and everything else in the ScreenGui
        Parent = ScreenGui,
    })
    local ParticleLayer = New("CanvasGroup", {
        BackgroundTransparency = 1,
        GroupTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 0,
        Parent = Backdrop,
    })

    local Particles = {}
    local Elapsed = 0
    local StepConnection
    local Shown = false

    local function ClearParticles()
        for _, Particle in Particles do
            Particle.Frame:Destroy()
        end
        table.clear(Particles)
    end

    local function Respawn(Particle, Bounds: Vector2, AnywhereVertically: boolean)
        Particle.X = math.random() * Bounds.X
        Particle.Y = if AnywhereVertically then math.random() * Bounds.Y else -Particle.Spec.Size.Y - math.random(0, 40)
        Particle.Phase = math.random() * math.pi * 2
    end

    local function BuildParticles(Name: string)
        ClearParticles()

        local Preset = WeatherPresets[Name]
        if not Preset then
            return
        end

        local Bounds = Backdrop.AbsoluteSize
        for _ = 1, Preset.Count do
            local Spec = Preset.Make()
            local Frame = Instance.new("Frame")
            Frame.AnchorPoint = Vector2.new(0.5, 0.5)
            Frame.BackgroundColor3 = Spec.Color
            Frame.BackgroundTransparency = Spec.Transparency
            Frame.BorderSizePixel = 0
            Frame.Size = UDim2.fromOffset(Spec.Size.X, Spec.Size.Y)
            if Spec.Round then
                local Corner = Instance.new("UICorner")
                Corner.CornerRadius = UDim.new(1, 0)
                Corner.Parent = Frame
            end
            if Spec.Drift > 0 and Spec.Spin == 0 then
                Frame.Rotation = -math.deg(math.atan(Spec.Drift))
            end
            Frame.Parent = ParticleLayer

            local Particle = { Frame = Frame, Spec = Spec, Rotation = math.random(0, 360) }
            Respawn(Particle, Bounds, true)
            table.insert(Particles, Particle)
        end
    end

    local function Step(DeltaTime: number)
        Elapsed += DeltaTime
        local Bounds = Backdrop.AbsoluteSize

        for _, Particle in Particles do
            local Spec = Particle.Spec
            Particle.Y += Spec.Fall * DeltaTime
            Particle.X += Spec.Fall * Spec.Drift * DeltaTime

            if Particle.Y > Bounds.Y + Spec.Size.Y + 10 or Particle.X > Bounds.X + 40 then
                Respawn(Particle, Bounds, false)
            end

            local SwayOffset = if Spec.Sway > 0 then math.sin(Elapsed * Spec.SwaySpeed + Particle.Phase) * Spec.Sway else 0
            Particle.Frame.Position = UDim2.fromOffset(Particle.X + SwayOffset, Particle.Y)

            if Spec.Spin ~= 0 then
                Particle.Rotation += Spec.Spin * DeltaTime
                Particle.Frame.Rotation = Particle.Rotation
            end
        end
    end

    local function Apply()
        local Active = Shown and Library.Weather ~= "None" and #Particles > 0

        if Active then
            --// Stretch up under Roblox's top bar; the inset isn't known until the client is ready
            local Inset = GuiService:GetGuiInset().Y
            Backdrop.Position = UDim2.fromOffset(0, -Inset)
            Backdrop.Size = UDim2.new(1, 0, 1, Inset)
            Backdrop.Visible = true
            if not StepConnection then
                StepConnection = Library:GiveSignal(RunService.RenderStepped:Connect(Step))
            end
        end

        TweenService:Create(Backdrop, Library.WindowAnimationInfo, {
            BackgroundTransparency = if Active then Library.WeatherDim else 1,
        }):Play()
        TweenService:Create(ParticleLayer, Library.WindowAnimationInfo, {
            GroupTransparency = if Active then 0 else 1,
        }):Play()

        if not Active then
            task.delay(Library.WindowAnimationInfo.Time, function()
                if Shown and Library.Weather ~= "None" then
                    return
                end

                Backdrop.Visible = false
                if StepConnection then
                    StepConnection:Disconnect()
                    StepConnection = nil
                end
            end)
        end
    end

    --// Called by the window when it opens or closes
    SetWeatherShown = function(Visible: boolean)
        Shown = Visible == true
        Apply()
    end

    function Library:SetWeather(Name: string?)
        local Chosen: string = if Name and WeatherPresets[Name] then Name else "None"
        if Chosen == Library.Weather and #Particles > 0 then
            return
        end

        Library.Weather = Chosen
        BuildParticles(Chosen)
        Apply()
    end

    function Library:GetWeatherTypes(): { string }
        return { "None", "Snow", "Sakura", "Rain" }
    end
end

local function RestoreMouseIcon()
    pcall(function()
        RunService:UnbindFromRenderStep(Library.ShowCursorBinding)
    end)

    UserInputService.MouseIconEnabled = Library.OriginalMouseIconEnabled
end

--// Notification \\--
local NotificationArea
local NotifyOrder = {}
do
    NotificationArea = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -6, 0, 6),
        Size = UDim2.new(0, 300, 1, -6),
        ZIndex = 200,
        Parent = OverlayScreenGui,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = NotificationArea,
        })
    )
end

--// Icons \\--
local CheckIcon, ArrowIcon, ResizeIcon, KeyIcon, PopOutIcon, CloseIcon, SettingsIcon, MinimizeIcon
function Library:SetIconModule(module: IconModule)
    FetchIcons = true
    Icons = module

    CheckIcon = Library:GetIcon("check")
    ArrowIcon = Library:GetIcon("chevron-up")
    ResizeIcon = Library:GetIcon("move-diagonal-2")
    KeyIcon = Library:GetIcon("key")
    PopOutIcon = Library:GetIcon("square-arrow-down-left")
    CloseIcon = Library:GetIcon("x")
    SettingsIcon = Library:GetIcon("settings")
    MinimizeIcon = Library:GetIcon("minimize-2")
end

local OnlineFetchIcons, OnlineIcons = pcall(function()
    return (loadstring(
        game:HttpGet("https://raw.githubusercontent.com/notpoiu/Molto/refs/heads/main/source.lua")
    ) :: () -> IconModule)()
end)
do
    if OnlineFetchIcons and OnlineIcons then
        OnlineIcons.SetProvider("lucide")
        Library:SetIconModule(OnlineIcons)
    else
        OnlineFetchIcons, OnlineIcons = pcall(function()
            return (loadstring(
                game:HttpGet("https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/refs/heads/main/source.lua")
            ) :: () -> IconModule)()
        end)
        
        if OnlineFetchIcons and OnlineIcons then
            Library:SetIconModule(OnlineIcons)
        end
    end
end

--// Lib Functions \\--
--// Colors \\--
function Library:GetBetterColor(Color: Color3, Add: number): Color3
    Add = Add * (Library.IsLightTheme and -4 or 2)
    return Color3.fromRGB(
        math.clamp(Color.R * 255 + Add, 0, 255),
        math.clamp(Color.G * 255 + Add, 0, 255),
        math.clamp(Color.B * 255 + Add, 0, 255)
    )
end

function Library:GetLighterColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, math.max(0, S - 0.1), math.min(1, V + 0.1))
end

function Library:GetDarkerColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, S, V / 2)
end

function Library:GetKeyString(KeyCode: Enum.KeyCode)
    if KeyCode.EnumType == Enum.KeyCode and KeyCode.Value > 33 and KeyCode.Value < 127 then
        return string.char(KeyCode.Value)
    end

    return KeyCode.Name
end

local CachedTextBoundsParams = Instance.new("GetTextBoundsParams")
CachedTextBoundsParams.RichText = true
local TextBoundsCache = {}
local TextBoundsCacheCount = 0

function Library:GetTextBounds(Text: string, Font: Font, Size: number, Width: number?): (number, number)
    local Scale = Library.DPIScale
    local EffectiveWidth = if Width then Width * Scale else GetViewportSize().X - 32
    local CacheKey = string.format(
        "%s\0%s\0%d\0%d\0%.2f\0%.1f\0%.2f",
        Text,
        Font.Family,
        Font.Weight.Value,
        Font.Style.Value,
        Size,
        EffectiveWidth,
        Scale
    )
    local Cached = TextBoundsCache[CacheKey]
    if Cached then
        return Cached[1], Cached[2]
    end

    CachedTextBoundsParams.Text = Text
    CachedTextBoundsParams.Font = Font
    CachedTextBoundsParams.Size = Size * Scale
    CachedTextBoundsParams.Width = EffectiveWidth

    local Bounds = TextService:GetTextBoundsAsync(CachedTextBoundsParams)
    local X, Y = math.ceil(Bounds.X / Scale), math.ceil(Bounds.Y / Scale)

    if TextBoundsCacheCount >= 512 then
        table.clear(TextBoundsCache)
        TextBoundsCacheCount = 0
    end
    TextBoundsCache[CacheKey] = { X, Y }
    TextBoundsCacheCount += 1

    return X, Y
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:IsInsideFrame(ParentFrame: GuiObject?, Frame: GuiObject?)
    if not (ParentFrame and Frame) then
        return false
    end

    local GuiPos = Frame.AbsolutePosition
    local GuiSize = Frame.AbsoluteSize

    local FramePos = ParentFrame.AbsolutePosition
    local FrameSize = ParentFrame.AbsoluteSize

    return GuiPos.X >= FramePos.X
        and GuiPos.X + GuiSize.X <= FramePos.X + FrameSize.X
        and GuiPos.Y >= FramePos.Y
        and GuiPos.Y + GuiSize.Y <= FramePos.Y + FrameSize.Y
end

function Library:SafeCallback(Func: (...any) -> ...any, ...: any)
    if not (Func and typeof(Func) == "function") then
        return
    end

    local Result = table.pack(xpcall(Func, function(Error)
        task.defer(error, debug.traceback(Error, 2))
        if Library.NotifyOnError and Library.Notify then
            Library:Notify(Error)
        end

        return Error
    end, ...))

    if not Result[1] then
        return nil
    end

    return table.unpack(Result, 2, Result.n)
end

function GetOverlappingDraggable(UI: GuiObject, TargetPos: Vector2?)
    local Pos1 = TargetPos or UI.AbsolutePosition
    local Size1 = UI.AbsoluteSize

    for _, Other in ipairs(Library.DraggableElements) do
        if Other == UI or not Other.Visible or not Other.Parent then
            continue
        end

        local Pos2 = Other.AbsolutePosition
        local Size2 = Other.AbsoluteSize

        if Pos1.X < Pos2.X + Size2.X and
            Pos1.X + Size1.X > Pos2.X and
            Pos1.Y < Pos2.Y + Size2.Y and
            Pos1.Y + Size1.Y > Pos2.Y then
            return Other
        end
    end

    return nil
end

function GetNonOverlappingPosition(UI: GuiObject, StartPos: UDim2?)
    local ScreenSize = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)) - Vector2.new(100, 100)
    local Start = StartPos and Vector2.new(StartPos.X.Offset, StartPos.Y.Offset) or Vector2.new(6, 6)
    local Padding = 6

    local CurrentX = Start.X
    local CurrentY = Start.Y

    local Size = UI.AbsoluteSize
    if Size.X == 0 and Size.Y == 0 then
        RunService.RenderStepped:Wait()
        Size = UI.AbsoluteSize
    end

    if Size.X == 0 then Size = Vector2.new(150, 40) end

    local MaxXInColumn = Size.X

    while true do
        local Obstacle = GetOverlappingDraggable(UI, Vector2.new(CurrentX, CurrentY))
        if not Obstacle then
            break
        end

        if Obstacle.AbsoluteSize.X > MaxXInColumn then
            MaxXInColumn = Obstacle.AbsoluteSize.X
        end

        local NextY = Obstacle.AbsolutePosition.Y + Obstacle.AbsoluteSize.Y + Padding
        if NextY + Size.Y > ScreenSize.Y - Padding then
            local NextX = CurrentX + MaxXInColumn + Padding

            if NextX + Size.X > ScreenSize.X - Padding then
                break
            end

            CurrentY = Start.Y
            CurrentX = NextX
            MaxXInColumn = Size.X
        else
            CurrentY = NextY
        end
    end

    return UDim2.fromOffset(CurrentX, CurrentY)
end

function PositionDraggable(UI: GuiObject, StartPos: UDim2?)
    UI.Position = GetNonOverlappingPosition(UI, StartPos)
end

--// Window Snapping \\--
local function GetCoreGuiInset(): (Vector2, Vector2)
    local Success, TopLeft, BottomRight = pcall(function()
        return GuiService:GetGuiInset()
    end)

    if Success and TopLeft and BottomRight then
        return TopLeft, BottomRight
    end

    return Vector2.zero, Vector2.zero
end

local function GetSnapEdges(ElemSize: Vector2, ViewportSize: Vector2, Margin: number, AvoidCoreGui: boolean)
    local SafeMin, SafeMax = Vector2.zero, ViewportSize

    if AvoidCoreGui then
        local TopLeftInset, BottomRightInset = GetCoreGuiInset()
        SafeMin = TopLeftInset
        SafeMax = ViewportSize - BottomRightInset
    end

    local TargetsX = {
        LeftEdge = SafeMin.X + Margin,
        Center = SafeMin.X + (SafeMax.X - SafeMin.X - ElemSize.X) / 2,
        RightEdge = SafeMax.X - ElemSize.X - Margin,
    }
    local TargetsY = {
        TopEdge = SafeMin.Y + Margin,
        Center = SafeMin.Y + (SafeMax.Y - SafeMin.Y - ElemSize.Y) / 2,
        BottomEdge = SafeMax.Y - ElemSize.Y - Margin,
    }

    return TargetsX, TargetsY
end

local function GetClosestSnapTarget(Value: number, Targets: { [string]: number }, Distance: number): (number?, string?)
    local ClosestName, ClosestValue, ClosestDist = nil, nil, Distance

    for Name, Target in Targets do
        local Dist = math.abs(Value - Target)
        if Dist <= ClosestDist then
            ClosestDist = Dist
            ClosestName = Name
            ClosestValue = Target
        end
    end

    return ClosestValue, ClosestName
end

local function GetSnapGuideOffset(Name: string, SnappedValue: number, ElemDimension: number): number
    if Name == "RightEdge" or Name == "BottomEdge" then
        return SnappedValue + ElemDimension
    elseif Name == "Center" then
        return SnappedValue + ElemDimension / 2
    end

    return SnappedValue -- LeftEdge / TopEdge
end

function Library:MakeDraggable(
    UI: GuiObject,
    DragFrame: GuiObject,
    IgnoreToggled: boolean?,
    IsMainWindow: boolean?,
    SnapConfig: { Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean? }?
)
    local StartPos
    local FramePos
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    local SnapGuideX, SnapGuideY

    local function GetSnapGuides()
        if not SnapGuideX then
            SnapGuideX = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0),
                Size = UDim2.new(0, 2, 1, 0),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        if not SnapGuideY then
            SnapGuideY = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        return SnapGuideX, SnapGuideY
    end

    local function HideSnapGuides()
        if SnapGuideX then
            SnapGuideX.Visible = false
        end
        if SnapGuideY then
            SnapGuideY.Visible = false
        end
    end

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) or IsMainWindow and Library.CantDragForced then
            return
        end

        StartPos = Input.Position
        FramePos = UI.Position
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            HideSnapGuides()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if
            (not IgnoreToggled and not Library.Toggled)
            or (IsMainWindow and Library.CantDragForced)
            or not (ScreenGui and ScreenGui.Parent)
        then
            Dragging = false
            HideSnapGuides()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            local NewX = FramePos.X.Offset + Delta.X
            local NewY = FramePos.Y.Offset + Delta.Y

            if SnapConfig and SnapConfig.Enabled then
                local ParentGui = UI.Parent
                local ContainerSize = if ParentGui and ParentGui:IsA("GuiBase2d") and ParentGui.AbsoluteSize.X > 0
                    then ParentGui.AbsoluteSize
                    else GetViewportSize()
                local Distance = SnapConfig.Distance or 28
                local Margin = SnapConfig.Margin or 8
                local ElemSize = UI.AbsoluteSize
                local AnchorOffset = UI.AnchorPoint * ElemSize

                local TopLeftX = FramePos.X.Scale * ContainerSize.X + NewX - AnchorOffset.X
                local TopLeftY = FramePos.Y.Scale * ContainerSize.Y + NewY - AnchorOffset.Y

                local AvoidCoreGui = SnapConfig.AvoidCoreGui ~= false and ScreenGui.IgnoreGuiInset == true
                local TargetsX, TargetsY = GetSnapEdges(ElemSize, ContainerSize, Margin, AvoidCoreGui)
                local SnappedX, SnappedXName = GetClosestSnapTarget(TopLeftX, TargetsX, Distance)
                local SnappedY, SnappedYName = GetClosestSnapTarget(TopLeftY, TargetsY, Distance)

                if SnappedX then
                    NewX = SnappedX + AnchorOffset.X - FramePos.X.Scale * ContainerSize.X
                end
                if SnappedY then
                    NewY = SnappedY + AnchorOffset.Y - FramePos.Y.Scale * ContainerSize.Y
                end

                local GuideX, GuideY = GetSnapGuides()
                GuideX.Visible = SnappedX ~= nil
                if SnappedX then
                    GuideX.Position = UDim2.fromOffset(GetSnapGuideOffset(SnappedXName, SnappedX, ElemSize.X), 0)
                end

                GuideY.Visible = SnappedY ~= nil
                if SnappedY then
                    GuideY.Position = UDim2.fromOffset(0, GetSnapGuideOffset(SnappedYName, SnappedY, ElemSize.Y))
                end
            end

            UI.Position = UDim2.new(FramePos.X.Scale, NewX, FramePos.Y.Scale, NewY)
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        if SnapGuideX then
            SnapGuideX:Destroy()
        end
        if SnapGuideY then
            SnapGuideY:Destroy()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeResizable(UI: GuiObject, DragFrame: GuiObject, Callback: () -> ()?)
    local StartPos
    local FrameSize
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        StartPos = Input.Position
        FrameSize = UI.Size
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not UI.Visible or not (ScreenGui and ScreenGui.Parent) then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Scale = math.max(Library.DPIScale, 0.01)
            local Delta = (Input.Position - StartPos) / Scale
            local Viewport = GetViewportSize() / Scale
            local MinX = Library.OriginalMinSize.X
            local MinY = Library.OriginalMinSize.Y
            local MaxX = math.max(MinX, Viewport.X - 16)
            local MaxY = math.max(MinY, Viewport.Y - 16)
            UI.Size = UDim2.new(
                FrameSize.X.Scale,
                math.clamp(FrameSize.X.Offset + Delta.X, MinX, MaxX),
                FrameSize.Y.Scale,
                math.clamp(FrameSize.Y.Offset + Delta.Y, MinY, MaxY)
            )
            if Callback then
                Library:SafeCallback(Callback)
            end
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeCover(Holder: GuiObject, Place: string)
    local Pos = Places[Place] or { 0, 0 }
    local Size = Sizes[Place] or { 1, 0.5 }

    local Cover = New("Frame", {
        AnchorPoint = Vector2.new(Pos[1], Pos[2]),
        BackgroundColor3 = Holder.BackgroundColor3,
        Position = UDim2.fromScale(Pos[1], Pos[2]),
        Size = UDim2.fromScale(Size[1], Size[2]),
        Parent = Holder,
    })

    return Cover
end

function Library:MakeLine(Frame: GuiObject, Info)
    local Line = New("Frame", {
        AnchorPoint = Info.AnchorPoint or Vector2.zero,
        BackgroundColor3 = "OutlineColor",
        LayoutOrder = Info.LayoutOrder or 0,
        Position = Info.Position,
        Size = Info.Size,
        ZIndex = Info.ZIndex or Frame.ZIndex,
        Parent = Frame,
    })

    return Line
end

function Library:AddOutline(Frame: GuiObject, Transparency: number?)
    --// Flat tonal UI: keep subtle borderless-feel strokes for API compatibility (no bevel gradient / double border)
    local OutlineStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        Transparency = math.max(Transparency or 0.85, 0.85),
        ZIndex = 2,
        Parent = Frame,
    })
    local ShadowStroke = New("UIStroke", {
        Color = "DarkColor",
        Thickness = 1,
        Transparency = 1,
        Enabled = false,
        ZIndex = 1,
        Parent = Frame,
    })
    return OutlineStroke, ShadowStroke
end

function Library:AddBlank(Frame: GuiObject, Size: UDim2)
    return New("Frame", {
        BackgroundTransparency = 1,
        Size = Size or UDim2.fromScale(0, 0),
        Parent = Frame,
    })
end

--// Animations \\--
local TransparencyCache = {}
local ActiveTabTweens = setmetatable({}, { __mode = "k" })
local BaseTabZIndices = setmetatable({}, { __mode = "k" })

function Library:PlayTabAnimation(Tab, Showing: boolean, OnComplete: (() -> ())?)
    if type(Tab) ~= "table" or not Tab.Container then
        if OnComplete then
            OnComplete()
        end

        return
    end

    local TabContainer = Tab.Container :: Frame
    local Existing = ActiveTabTweens[TabContainer]
    if Existing then
        StopTween(Existing, true)
        ActiveTabTweens[TabContainer] = nil
    end

    if BaseTabZIndices[TabContainer] == nil then
        BaseTabZIndices[TabContainer] = TabContainer.ZIndex
    end
    local BaseZIndex = BaseTabZIndices[TabContainer]
    if not (Library.Animations and Library.Animations.TabSwitch) then
        TabContainer.Visible = Showing
        TabContainer.Position = UDim2.fromScale(0, 0)
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end

        return
    end

    if Showing then
        local TweenInfo = Library.TabTransitionInfo or TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local Offset = Library.TabSwipeOffset or 26
        local SwipeFrom = string.lower(Library.TabSwipeFrom or "bottom")
        local StartPosition
        local StartingPositions = {
            Left = UDim2.fromOffset(-Offset, 0),
            Right = UDim2.fromOffset(Offset, 0),
            Top = UDim2.fromOffset(0, -Offset),
            Bottom = UDim2.fromOffset(0, Offset),
        }

        if SwipeFrom == "auto" and Library.PreviousTab then
            local CurrentOrder = Tab.Button.LayoutOrder
            local PreviousOrder = Library.PreviousTab.Button.LayoutOrder
            if CurrentOrder and PreviousOrder then -- this may be unnecessary but oh well
                StartPosition = CurrentOrder > PreviousOrder and StartingPositions.Top or StartingPositions.Bottom -- bigger order means its under the current button
            else
                StartPosition = StartingPositions.Bottom
            end
        elseif SwipeFrom == "left" then
            StartPosition = StartingPositions.Left
        elseif SwipeFrom == "top" then
            StartPosition = StartingPositions.Top
        elseif SwipeFrom == "right" then
            StartPosition = StartingPositions.Right
        else -- bottom (Default)
            StartPosition = StartingPositions.Bottom
        end

        TabContainer.ZIndex = BaseZIndex + 1
        TabContainer.Position = StartPosition
        TabContainer.Visible = true

        local Tween = TweenService:Create(TabContainer, TweenInfo, {
            Position = UDim2.fromScale(0, 0)
        })

        ActiveTabTweens[TabContainer] = Tween
        Tween:Play()

        local Connection; Connection = Tween.Completed:Connect(function(PlaybackState)
            if Connection then
                Connection:Disconnect()
            end

            if ActiveTabTweens[TabContainer] == Tween then
                ActiveTabTweens[TabContainer] = nil
            end

            if PlaybackState == Enum.PlaybackState.Cancelled then
                return
            end

            TabContainer.ZIndex = BaseZIndex
            if OnComplete then
                OnComplete()
            end
        end)
    else
        TabContainer.Visible = false
        TabContainer.Position = UDim2.fromScale(0, 0)
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end
    end
end

--// Pop Out \\--
function Library:MakeBoxPopOut(Box: any, Options: {
    Enabled: boolean?,
    Header: GuiObject?,
    Children: (() -> { GuiObject })?,
    Before: (() -> ())?,
    After: (() -> ())?,
    MaxPopOutHeight: number?,
    PopOutWidth: number?,
})
    Box.PoppedOut = false
    Box.PopOutEnabled = Options.Enabled ~= false
    Box.PopOutFloat = nil
    Box.PopOutPlaceholder = nil
    Box.PopOutMaxHeight = if typeof(Options.MaxPopOutHeight) == "number" then Options.MaxPopOutHeight else nil
    Box.PopOutWidth = if typeof(Options.PopOutWidth) == "number" then Options.PopOutWidth else nil

    if not Box.PopOutEnabled then
        function Box:SetPoppedOut(_Value: boolean, _SetPoppedOut: UDim2) end
        function Box:TogglePoppedOut() end
        function Box:RefreshPopOutPlaceholder() end
        function Box:SetMaxPopOutHeight(_Height: number?) end
        function Box:SetPopOutWidth(_Width: number?) end
        return
    end

    local BoxHolder = Box.BoxHolder
    local Holder = Box.Holder
    local Header = Options.Header

    local Placeholder
    local PlaceholderHeader
    local Float
    local FloatScale

    local HandledChildren: { GuiObject } = {}
    local OriginalParents: { [GuiObject]: Instance? } = {}
    local OriginalLayoutOrders: { [GuiObject]: number } = {}

    local DragState: "Idle" | "Holding" | "Dragging" = "Idle"
    local DragInput: InputObject?
    local PressMouse: Vector2?

    local DragStartPos: UDim2?
    local DragChanged: RBXScriptConnection?
    local DragDidMove = false

    --// UI Handler
    local function GetPopOutWidth(): number
        if typeof(Box.PopOutWidth) == "number" then
            return math.max(50, math.floor(Box.PopOutWidth + 0.5))
        end

        if typeof(Box.PopOutDockedWidth) == "number" then
            return math.max(50, math.floor(Box.PopOutDockedWidth + 0.5))
        end

        local Width = Holder.AbsoluteSize.X / Library.DPIScale
        if Width < 50 then
            Width = 200
        end

        return math.max(50, math.floor(Width + 0.5))
    end

    local function ApplyPopOutWidth()
        if not (Box.PoppedOut and Float) then
            return
        end

        Float.Size = UDim2.fromOffset(GetPopOutWidth(), Float.Size.Y.Offset)
        if Box.Resize then
            Box:Resize()
        end
    end

    local function RaiseFloat()
        if not Float or not Floats then
            return
        end

        local MaxZ = Float.ZIndex
        for _, Child in Floats:GetChildren() do
            if Child:IsA("GuiObject") and Child ~= Float then
                MaxZ = math.max(MaxZ, Child.ZIndex)
            end
        end

        Float.ZIndex = MaxZ + 1
        if Float.Parent == Floats then
            Float.Parent = Overlay
        end
        Float.Parent = Floats
    end

    local function CreatePlaceholder()
        local Frame = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0.12,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = BoxHolder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Frame,
            })
        )
        Library:AddOutline(Frame)

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Frame
        RegisterPopOutClone(Header, PlaceholderHeader)
        DimPopOutClone(PlaceholderHeader)

        if PopOutIcon then
            local PlaceholderDockIcon = Library:CreateIcon(PopOutIcon, {
                AnchorPoint = Vector2.new(1, 0.5),
                ImageColor3 = "WhiteColor",
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(22, 22),
                ZIndex = PlaceholderHeader.ZIndex + 1,
                Parent = Frame,
            }, true)
            PlaceholderDockIcon.MouseButton1Click:Connect(function()
                Box:SetPoppedOut(false)
            end)
        end

        return Frame
    end

    function Box:RefreshPopOutPlaceholder()
        if not Box.PoppedOut or not Placeholder or not Header then
            return
        end

        if PlaceholderHeader then
            PlaceholderHeader:Destroy()
            PlaceholderHeader = nil
        end

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Placeholder
        RegisterPopOutClone(Header, PlaceholderHeader)
        DimPopOutClone(PlaceholderHeader)
    end

    function Box:SetPoppedOut(Value: boolean, FloatPosition: UDim2?)
        if not Box.PopOutEnabled or Box.Destroyed then
            return
        end

        Value = Value == true
        if Box.PoppedOut == Value then
            if Value and FloatPosition and Float then
                Float.Position = FloatPosition
            end
            return
        end

        if Value then
            if Options.Before then
                Options.Before()
            end

            local BoxChildren = if Options.Children then Options.Children() else { Holder }
            HandledChildren = {}

            table.clear(OriginalParents)
            table.clear(OriginalLayoutOrders)

            for _, Child in BoxChildren do
                if not Child or not Child.Parent then
                    continue
                end

                table.insert(HandledChildren, Child)
                OriginalParents[Child] = Child.Parent
                OriginalLayoutOrders[Child] = Child.LayoutOrder
            end

            if #HandledChildren == 0 then
                return
            end

            local DockedWidth = Holder.AbsoluteSize.X / Library.DPIScale
            if DockedWidth < 50 then
                DockedWidth = 200
            end
            Box.PopOutDockedWidth = math.max(50, math.floor(DockedWidth + 0.5))

            local Width = GetPopOutWidth()

            local AbsolutePosition = Holder.AbsolutePosition
            local FloatsOrigin = Floats and Floats.AbsolutePosition or Vector2.zero
            Placeholder = CreatePlaceholder()
            Box.PopOutPlaceholder = Placeholder

            Float = New("Frame", {
                Active = true,
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Position = FloatPosition or UDim2.fromOffset(
                    AbsolutePosition.X - FloatsOrigin.X,
                    AbsolutePosition.Y - FloatsOrigin.Y
                ),
                Size = UDim2.fromOffset(Width, 0),
                ZIndex = 1,
                Parent = Floats,
            })
            FloatScale = New("UIScale", {
                Parent = Float,
            })
            table.insert(Library.Scales, FloatScale)
            FloatScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[FloatScale]) or 0)

            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = Float,
            })

            for _, Child in HandledChildren do
                Child.Parent = Float
            end

            if not table.find(Library.DraggableElements, Float) then
                table.insert(Library.DraggableElements, Float)
            end

            Box.PopOutFloat = Float
            Box.PoppedOut = true
            SyncPopOutVisibility(Box)
            RaiseFloat()

            Float:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
                Box:Resize()
            end)

            if Options.After then
                Options.After()
            end

            return
        end

        if Float then
            local DraggableIndex = table.find(Library.DraggableElements, Float)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end
        end

        if FloatScale then
            local ScaleIndex = table.find(Library.Scales, FloatScale)
            if ScaleIndex then
                table.remove(Library.Scales, ScaleIndex)
            end

            FloatScale = nil
        end

        for _, Child in HandledChildren do
            if not Child or not Child.Parent then
                continue
            end

            Child.Parent = OriginalParents[Child] or BoxHolder
            Child.LayoutOrder = OriginalLayoutOrders[Child] or 0
        end

        if Placeholder then
            Placeholder:Destroy()
            Placeholder = nil
        end
        
        PlaceholderHeader = nil

        if Float then
            Float:Destroy()
            Float = nil
        end

        Box.PopOutFloat = nil
        Box.PopOutPlaceholder = nil
        Box.PopOutDockedWidth = nil
        Box.PoppedOut = false

        table.clear(HandledChildren)
        table.clear(OriginalParents)
        table.clear(OriginalLayoutOrders)

        if Options.After then
            Options.After()
        end
    end

    function Box:TogglePoppedOut()
        Box:SetPoppedOut(not Box.PoppedOut)
    end

    function Box:SetMaxPopOutHeight(Height: number?)
        if Height ~= nil then
            assert(typeof(Height) == "number", "Height must be a number or nil")
            assert(Height >= 0, "Height must be higher than 0")
        end

        Box.PopOutMaxHeight = Height
        if Box.PoppedOut and Box.Resize then
            Box:Resize()
        end
    end

    function Box:SetPopOutWidth(Width: number?)
        if Width ~= nil then
            assert(typeof(Width) == "number", "Width must be a number or nil")
            assert(Width >= 0, "Width must be higher than 0")
        end

        Box.PopOutWidth = Width
        ApplyPopOutWidth()
    end

    --// Drag Handler
    local function StopDrag()
        if DragState == "Idle" then
            return
        end

        local WasDragging = DragState == "Dragging"
        local DidMove = DragDidMove
        DragState = "Idle"
        DragInput = nil
        PressMouse = nil
        DragStartPos = nil
        DragDidMove = false

        if DragChanged and DragChanged.Connected then
            DragChanged:Disconnect()
            DragChanged = nil
        end

        if not WasDragging or not Box.PoppedOut or not Float then
            return
        end

        local FloatCenter = Float.AbsolutePosition + (Float.AbsoluteSize * 0.5)
        local NearPlaceholder = false
        if Library.Toggled and Placeholder and Placeholder.Parent then
            local PlaceholderCenter = Placeholder.AbsolutePosition + (Placeholder.AbsoluteSize * 0.5)
            NearPlaceholder = (FloatCenter - PlaceholderCenter).Magnitude <= Library.PopOutSnapDistance
        end

        if NearPlaceholder or (DidMove and not IsScreenPointOutsideMain(FloatCenter)) then
            Box:SetPoppedOut(false)
        end
    end

    local function BeginDrag(Input: InputObject)
        if DragState ~= "Idle" or Box.Destroyed or not (ScreenGui and ScreenGui.Parent) then
            return
        end

        local Point = Vector2.new(Input.Position.X, Input.Position.Y)
        local Top = GetTopFloatAt(Point)
        if Box.PoppedOut then
            if not Float or Top ~= Float then
                return
            end
        elseif Top ~= nil and not Header:IsDescendantOf(Top) then
            return
        end

        DragState = "Holding"
        DragInput = Input
        PressMouse = Vector2.new(Input.Position.X, Input.Position.Y)
        DragStartPos = nil
        DragDidMove = false

        if Box.PoppedOut and Float then
            RaiseFloat()
        end

        DragChanged = Input.Changed:Connect(function()
            if Input.UserInputState == Enum.UserInputState.End then
                StopDrag()
            end
        end)

        task.delay(Library.PopOutHoldTime, function()
            if (DragState :: any) ~= "Holding" or DragInput ~= Input then
                return
            end

            DragState = "Dragging"
            if Box.PoppedOut and Float then
                RaiseFloat()
                DragStartPos = Float.Position
            end
        end)
    end

    local function UpdateDrag(Input: InputObject)
        if DragState ~= "Dragging" or not PressMouse then
            return
        end
        if not (ScreenGui and ScreenGui.Parent) then
            StopDrag()
            return
        end

        local MousePosition = Vector2.new(Input.Position.X, Input.Position.Y)
        local Delta = MousePosition - PressMouse

        if not Box.PoppedOut then
            if Delta.Magnitude < Library.PopOutDragThreshold then
                return
            end

            Box:SetPoppedOut(true)
            if not Float then
                return
            end

            RaiseFloat()
            DragStartPos = Float.Position
            DragDidMove = true
        elseif Delta.Magnitude >= Library.PopOutDragThreshold then
            DragDidMove = true
        end

        if Float and DragStartPos then
            Float.Position = UDim2.new(
                DragStartPos.X.Scale,
                DragStartPos.X.Offset + Delta.X,
                DragStartPos.Y.Scale,
                DragStartPos.Y.Offset + Delta.Y
            )
        end
    end

    local function BindDragSource(Gui: GuiObject)
        Library:GiveSignal(Gui.InputBegan:Connect(function(Input: InputObject)
            if IsClickInput(Input) then
                BeginDrag(Input)
            end
        end))
    end

    BindDragSource(Header)
    for _, Descendant in Header:QueryDescendants("GuiObject:not(ImageButton)") do
        BindDragSource(Descendant)
    end

    Library:GiveSignal(Header.DescendantAdded:Connect(function(Descendant)
        if Descendant:IsA("GuiObject") and not Descendant:IsA("ImageButton") then
            BindDragSource(Descendant)
        end
    end))

    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
        if IsHoverInput(Input) then
            UpdateDrag(Input)
        end
    end))
end

--// Deprecated \\--
function Library:MakeOutline(Frame: GuiObject, Corner: number?, ZIndex: number?)
    warn("Obsidian:MakeOutline is deprecated, please use Obsidian:AddOutline instead.")
    local Holder = New("Frame", {
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromOffset(-2, -2),
        Size = UDim2.new(1, 4, 1, 4),
        ZIndex = ZIndex,
        Parent = Frame,
    })

    local Outline = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = ZIndex,
        Parent = Holder,
    })

    if Corner and Corner > 0 then
        RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, Corner + 1),
            Parent = Holder,
        }), false, 1)
        RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, Corner),
            Parent = Outline,
        }), false, 0)
    end

    return Holder, Outline
end

function Library:AddDraggableLabel(...)
    local Params = select(1, ...)
    local Text
    local Icon
    local IconPosition = "left"

    if typeof(Params) == "table" then
        Text = Params.Text
        Icon = Params.Icon
        IconPosition = Params.IconPosition or "left"
    elseif typeof(Params) == "string" then
        Text = Params
        Icon = select(2, ...)
        IconPosition = select(3, ...) or "left"
    end

    if typeof(IconPosition) ~= "string" then
        IconPosition = "left"
    end

    IconPosition = string.lower(IconPosition)
    assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

    local DraggableLabel = {
        Connections = {},
        Destroyed = false
    }

    local IconImage
    local Label = New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Size = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(6, 6),
        Text = Text,
        TextSize = 15,
        ZIndex = 1,
        Parent = Floats,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Label,
        })
    )

    local Padding = New("UIPadding", {
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 6),
        Parent = Label,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Label,
        })
    )

    Library:AddOutline(Label)
    Library:MakeDraggable(Label, Label, true)

    function DraggableLabel:SetText(Text: string)
        Label.Text = Text
    end

    function DraggableLabel:SetIcon(NewIcon: string)
        Icon = NewIcon

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        if IsNotEmpty then
            local CustomIcon = Library:GetCustomIcon(Icon)
            assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            IconImage = if IconImage then Library:ApplyIcon(IconImage, CustomIcon) else Library:CreateIcon(CustomIcon, {
                ImageColor3 = "FontColor",
                Size = UDim2.fromOffset(16, 16),
                ZIndex = 2,
                Parent = Label,
            })
        end

        if IconImage then IconImage.Visible = IsNotEmpty end
        DraggableLabel:SetIconPosition(IconPosition)
    end

    function DraggableLabel:SetIconPosition(NewPosition: string)
        IconPosition = string.lower(NewPosition)
        assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        Padding.PaddingLeft = UDim.new(0, (IsNotEmpty and IconPosition == "left") and 34 or 12)
        Padding.PaddingRight = UDim.new(0, (IsNotEmpty and IconPosition == "right") and 34 or 12)

        if IconImage then
            if IconPosition == "left" then
                IconImage.AnchorPoint = Vector2.new(0, 0.5)
                IconImage.Position = UDim2.new(0, -22, 0.5, 0)
            else
                IconImage.AnchorPoint = Vector2.new(1, 0.5)
                IconImage.Position = UDim2.new(1, 22, 0.5, 0)
            end
        end
    end

    function DraggableLabel:SetVisible(Visible: boolean)
        Label.Visible = Visible
    end

    DraggableLabel:SetIcon(Icon)
    DraggableLabel.Label = Label

    if not table.find(Library.DraggableElements, Label) then
        table.insert(Library.DraggableElements, Label)
    end

    PositionDraggable(Label, Label.Position)

    function DraggableLabel:Destroy()
        DraggableLabel.Destroyed = true

        if DraggableLabel.Connections then
            for _, connection in DraggableLabel.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Label)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Label then
            Label:Destroy()
        end
    end

    return DraggableLabel
end

function Library:AddDraggableButton(...)
    local Params = select(1, ...)

    local Text
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Text = Params.Text
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" then
        Text = Params
        Func = select(2, ...)
        ExcludeScaling = select(3, ...)
        ExcludeDragging = select(4, ...)
    end

    local DraggableButton = {
        Connections = {},
        Destroyed = false
    }

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        TextSize = 16,
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local PressPosition
    Button.InputBegan:Connect(function(Input: InputObject)
        if IsMouseInput(Input) then
            PressPosition = Button.AbsolutePosition
        end
    end)
    Button.Activated:Connect(function()
        if PressPosition and (Button.AbsolutePosition - PressPosition).Magnitude > 10 then
            return
        end

        Library:SafeCallback(Func, DraggableButton)
    end)

    function DraggableButton:SetText(Text: string)
        local X, Y = Library:GetTextBounds(Text, Library.Scheme.Font, 16)

        Button.Text = Text
        Button.Size = UDim2.fromOffset(X * 2, Y * 2)
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableButton:SetText(Text)
    DraggableButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    function DraggableButton:Destroy()
        DraggableButton.Destroyed = true

        if DraggableButton.Connections then
            for _, connection in DraggableButton.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Button)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Button then
            Button:Destroy()
        end
    end

    return DraggableButton
end

function Library:AddDraggableMenu(Name: string)
    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    local DividerLine = Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local Label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Text = Name,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })
    local LabelPadding = New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = Label,
    })

    local Container = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.new(1, 0, 1, -35),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 7),
        Parent = Container,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 7),
        Parent = Container,
    })

    Library:MakeDraggable(Holder, Label, true)

    if not table.find(Library.DraggableElements, Holder) then
        table.insert(Library.DraggableElements, Holder)
    end

    PositionDraggable(Holder, Holder.Position)

    return Holder, Container, Label, DividerLine, LabelPadding
end

function Library:AddDraggableImageButton(...)
    local Params = select(1, ...)

    local Icon
    local IconSize
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Icon = Params.Icon
        IconSize = Params.IconSize or 24
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" or typeof(Params) == "number" then
        Icon = Params
        IconSize = select(2, ...) or 24
        Func = select(3, ...)
        ExcludeScaling = select(4, ...)
        ExcludeDragging = select(5, ...)
    end
    IconSize = tonumber(IconSize) or 24

    local DraggableImageButton = {
        Connections = {},
        Destroyed = false,
    }

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(IconSize + 12, IconSize + 12),
        Text = "",
        ZIndex = 1,
        Parent = Floats,
    })

    local IconImage = Library:CreateIcon(nil, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(IconSize, IconSize),
        ImageColor3 = "FontColor",
        ZIndex = 2,
        Parent = Button,
    })

    local ButtonCorner = RegisterCorner(New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius),
        Parent = Button,
    }), false)
    local ButtonScale
    if not ExcludeScaling then
        ButtonScale = New("UIScale", {
            Parent = Button,
        })
        table.insert(Library.Scales, ButtonScale)
    end
    Library:AddOutline(Button)

    local PressPosition
    table.insert(DraggableImageButton.Connections, Button.InputBegan:Connect(function(Input: InputObject)
        if IsMouseInput(Input) then
            PressPosition = Button.AbsolutePosition
        end
    end))
    table.insert(DraggableImageButton.Connections, Button.Activated:Connect(function()
        if PressPosition and (Button.AbsolutePosition - PressPosition).Magnitude > 10 then
            return
        end

        Library:SafeCallback(Func, DraggableImageButton)
    end))

    function DraggableImageButton:SetIcon(NewIcon: string)
        Icon = NewIcon or Icon

        local CustomIcon = Library:GetCustomIcon(Icon)
        assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        IconImage = Library:ApplyIcon(IconImage, CustomIcon)
        DraggableImageButton.IconImage = IconImage
    end

    function DraggableImageButton:SetIconSize(NewSize: number)
        IconSize = NewSize
        IconImage.Size = UDim2.fromOffset(IconSize, IconSize)
        Button.Size = UDim2.fromOffset(IconSize + 12, IconSize + 12)
    end

    function DraggableImageButton:SetVisible(Visible: boolean)
        Button.Visible = Visible == true
    end

    function DraggableImageButton:Destroy()
        if DraggableImageButton.Destroyed then
            return
        end
        DraggableImageButton.Destroyed = true

        for _, Connection in DraggableImageButton.Connections do
            if Connection and Connection.Connected then
                Connection:Disconnect()
            end
        end
        table.clear(DraggableImageButton.Connections)

        UnregisterCorner(ButtonCorner)
        UnregisterScale(ButtonScale)

        local DragIdx = table.find(Library.DraggableElements, Button)
        if DragIdx then
            table.remove(Library.DraggableElements, DragIdx)
        end

        if Button then
            Button:Destroy()
        end
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableImageButton:SetIcon(Icon)
    DraggableImageButton.Button = Button
    DraggableImageButton.IconImage = IconImage

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    return DraggableImageButton
end

--// Watermark - Deprecated \\--
do
    local WatermarkLabel = Library:AddDraggableLabel("")
    WatermarkLabel:SetVisible(false)

    function Library:SetWatermark(Text: string)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetText(Text)
    end

    function Library:SetWatermarkVisibility(Visible: boolean)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetVisible(Visible)
    end
end

--// Context Menu \\--
local CurrentMenu

local function CloseMenus(Until: any?, ShouldClose: ((Menu: any) -> boolean)?)
    local Closed = {}

    while CurrentMenu and CurrentMenu ~= Until and not Closed[CurrentMenu] do
        local Menu = CurrentMenu
        if ShouldClose and not ShouldClose(Menu) then
            break
        end

        Closed[Menu] = true
        Menu:Close()
    end
end

function Library:AddContextMenu(
    Holder: GuiObject,
    Size: UDim2 | () -> (),
    Offset: { [number]: number } | () -> {},
    List: number?,
    ActiveCallback: (Active: boolean) -> ()?,
    IgnoreCornerRadius: boolean?,
    SpecificCornersOnly: ("top" | "bottom" | "no_left" | "no_top_left")?, -- stupid way of doing this
    AnimationType: ("Dropdown" | "KeyPicker" | "none")?,
    InlineParent: GuiObject?
)
    local Menu
    local HolderGui = Holder:FindFirstAncestorOfClass("ScreenGui")
    local ParentGui = Overlay
    if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
        ParentGui = HolderGui
    end
    if InlineParent then
        ParentGui = InlineParent
    end

    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = "BackgroundColor",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = List == 2 and 2 or 0,
            Size = typeof(Size) == "function" and Size() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = typeof(Size) == "function" and Size() or Size,
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    end
    local MenuScale
    if not InlineParent then
        MenuScale = New("UIScale", { Scale = Library.DPIScale, Parent = Menu })
        table.insert(Library.Scales, MenuScale)
    end

    New("UIStroke", {
        Color = "OutlineColor",
        Transparency = 0.2,
        Parent = Menu,
    })

    local Corner
    if IgnoreCornerRadius ~= true then
        if SpecificCornersOnly == "top" then
            Corner = RegisterSpecificCorner(New("UICorner", {
                TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }), { TopLeft = true, TopRight = true })
        elseif SpecificCornersOnly == "bottom" then
            Corner = RegisterSpecificCorner(New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }), { BottomLeft = true, BottomRight = true })
        elseif SpecificCornersOnly == "no_left" then
            Corner = RegisterSpecificCorner(New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }), { TopRight = true, BottomRight = true })
        elseif SpecificCornersOnly == "no_top_left" then
            Corner = RegisterSpecificCorner(New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }), { TopRight = true, BottomRight = true, BottomLeft = true })
        else
            Corner = RegisterCorner(New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }), true)
        end
    end

    local Table = {
        Connections = {},
        Destroyed = false,

        Active = false,
        ActiveCallback = ActiveCallback,

        Holder = Holder,
        Menu = Menu,
        Corner = Corner,

        List = nil,
        Signal = nil,

        Size = Size,
        AutoSizeY = List == 1,

        OpenCloseTween = nil,
        Animated = function()
            if not AnimationType or AnimationType == "none" then
                return false
            end

            if not (Library.Animations and Library.Animations[AnimationType] == true) then
                return false
            end

            return true, Library[string.format("%sTransitionInfo", AnimationType)] or TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        end
    }

    if List == 1 then
        Table.List = New("UIListLayout", {
            Parent = Menu,
        })
    end

    local function PositionOverlayMenu()
        local XY = if typeof(Offset) == "function" then Offset() else Offset
        local ParentPos = if ParentGui and ParentGui:IsA("GuiBase2d") then ParentGui.AbsolutePosition else Vector2.zero
        local Bounds = if ParentGui and ParentGui:IsA("GuiBase2d") and ParentGui.AbsoluteSize.X > 0
            then ParentGui.AbsoluteSize
            else GetViewportSize()
        local X = math.floor(Holder.AbsolutePosition.X - ParentPos.X + XY[1])
        local Y = math.floor(Holder.AbsolutePosition.Y - ParentPos.Y + XY[2])
        local TargetSize = typeof(Table.Size) == "function" and Table.Size() or Table.Size
        local EstW = math.max(Menu.AbsoluteSize.X, TargetSize.X.Offset * Library.DPIScale)
        local EstH = math.max(Menu.AbsoluteSize.Y, TargetSize.Y.Offset * Library.DPIScale)
        local MaxX = math.max(4, Bounds.X - EstW - 6)
        local MaxY = math.max(4, Bounds.Y - EstH - 6)
        Menu.Position = UDim2.fromOffset(math.clamp(X, 4, MaxX), math.clamp(Y, 4, MaxY))
    end

    function Table:Open()
        if CurrentMenu == Table then
            return
        end

        local NestedParent = nil
        local Check = CurrentMenu
        while Check do
            if Holder:IsDescendantOf(Check.Menu) then
                NestedParent = Check
                break
            end
            Check = Check.ParentMenu
        end

        CloseMenus(NestedParent)

        Table.ParentMenu = NestedParent
        CurrentMenu = Table
        Table.Active = true
        if InlineParent then
            Menu.ZIndex = Holder.ZIndex + 1
        else
            Menu.ZIndex = NestedParent and NestedParent.Menu.ZIndex + 1 or 1
            Menu.Parent = nil
            Menu.Parent = ParentGui
            PositionOverlayMenu()
        end

        local TargetSize = typeof(Table.Size) == "function" and Table.Size() or Table.Size

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            local OpenSize = TargetSize
            if Table.AutoSizeY then
                Menu.AutomaticSize = Enum.AutomaticSize.Y
                local FullHeight = if Table.List then (Table.List.AbsoluteContentSize.Y / math.max(Library.DPIScale, 0.01)) else Menu.AbsoluteSize.Y
                if FullHeight <= 0 then
                    FullHeight = Menu.AbsoluteSize.Y / math.max(Library.DPIScale, 0.01)
                end

                Menu.AutomaticSize = Enum.AutomaticSize.None
                OpenSize = UDim2.new(TargetSize.X.Scale, TargetSize.X.Offset, 0, FullHeight)
            end

            Menu.Size = UDim2.new(OpenSize.X.Scale, OpenSize.X.Offset, 0, 0)
            Menu.Visible = true

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = OpenSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function()
                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                    if not InlineParent and Table.Active then
                        PositionOverlayMenu()
                    end
                end
            end)

            Tween:Play()
        else
            Menu.Size = TargetSize
            Menu.Visible = true
            if not InlineParent then
                PositionOverlayMenu()
            end
        end

        if InlineParent then
            return
        end
        Table.Signal = Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            PositionOverlayMenu()

            local HolderAllowed = Table.ParentMenu ~= nil
                or (Library.WindowContainer ~= nil and Library:IsInsideFrame(Library.WindowContainer, Holder))
                or (Library.ActiveLoading ~= nil and Library.ActiveLoading.ScreenGui ~= nil and Holder:IsDescendantOf(Library.ActiveLoading.ScreenGui))
            if not HolderAllowed then
                for _, Surface in Library.DraggableElements do
                    if not (Surface and Library:IsInsideFrame(Surface, Holder)) then
                        continue
                    end

                    HolderAllowed = true
                    break
                end
            end

            if not HolderAllowed and Table.Active then
                Table:Close()
            end
        end)
    end

    function Table:Close()
        if not Table.Active then
            return
        end

        if CurrentMenu ~= Table then
            CloseMenus(Table)
            if CurrentMenu ~= Table then
                return
            end
        end

        if Table.Signal then
            Table.Signal:Disconnect()
            Table.Signal = nil
        end

        Table.Active = false
        CurrentMenu = Table.ParentMenu
        Table.ParentMenu = nil

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, false)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            if Table.AutoSizeY then
                Menu.AutomaticSize = Enum.AutomaticSize.None
            end

            local CurrentSize = Menu.Size
            local CollapsedSize = UDim2.new(CurrentSize.X.Scale, CurrentSize.X.Offset, 0, 0)

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = CollapsedSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function()
                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    Menu.Visible = false
                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end)

            Tween:Play()
        else
            Menu.Visible = false
        end
    end

    function Table:Toggle()
        if Table.Active then
            Table:Close()
        else
            Table:Open()
        end
    end

    function Table:SetSize(Size)
        Table.Size = Size
        Menu.Size = typeof(Size) == "function" and Size() or Size
    end

    function Table:Destroy()
        Table.Destroyed = true

        if Table.Connections then
            for _, Connection in Table.Connections do
                Connection:Disconnect()
            end
        end

        if Table.Active then
            CloseMenus(Table)
            Table:Close()
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        UnregisterCorner(Corner)
        UnregisterScale(MenuScale)

        local MenuIndex = table.find(Library.ContextMenus, Table)
        if MenuIndex then
            table.remove(Library.ContextMenus, MenuIndex)
        end

        if Menu then
            Menu:Destroy()
        end
    end

    table.insert(Library.ContextMenus, Table)
    return Table
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
    if Library.Unloaded then
        return
    end

    if IsClickInput(Input, true) then
        local Location = Input.Position

        CloseMenus(nil, function(Menu)
            return not (Library:MouseIsOverFrame(Menu.Menu, Location) or Library:MouseIsOverFrame(Menu.Holder, Location))
        end)
    end
end))

--// Tooltip \\--
local TooltipLabel = New("TextLabel", {
    BackgroundColor3 = "SurfaceColor",
    TextSize = 12,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    Visible = false,
    ZIndex = 30,
    Parent = OverlayScreenGui,
})
New("UIPadding", {
    PaddingBottom = UDim.new(0, 5),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8),
    PaddingTop = UDim.new(0, 5),
    Parent = TooltipLabel,
})
table.insert(
    Library.Scales,
    New("UIScale", {
        Parent = TooltipLabel,
    })
)
local TooltipStroke = New("UIStroke", {
    Color = "OutlineColor",
    Transparency = 0.2,
    Parent = TooltipLabel,
})
RegisterCorner(New("UICorner", {
    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
    Parent = TooltipLabel,
}), true)

local TooltipMeasureId = 0
local LastTooltipText = ""
local LastTooltipMaxWidth = 0

local function UpdateTooltipSize(Force: boolean?)
    if Library.Unloaded or not TooltipLabel.Visible then
        return
    end

    local Viewport = GetViewportSize()
    local MaxWidth = math.max(
        40,
        math.min(280, (Viewport.X - 16) / math.max(Library.DPIScale, 0.01))
    )

    if
        not Force
        and TooltipLabel.Text == LastTooltipText
        and math.abs(MaxWidth - LastTooltipMaxWidth) < 1
        and TooltipLabel.Size.X.Offset > 0
    then
        return
    end

    TooltipMeasureId += 1
    local MeasureId = TooltipMeasureId
    local Text = TooltipLabel.Text

    local X, Y = Library:GetTextBounds(Text, TooltipLabel.FontFace, TooltipLabel.TextSize, MaxWidth)
    if MeasureId ~= TooltipMeasureId or TooltipLabel.Text ~= Text then
        return
    end

    LastTooltipText = Text
    LastTooltipMaxWidth = MaxWidth
    TooltipLabel.Size = UDim2.fromOffset(X + 16, Y + 10)
end

local CurrentHoverInstance
local CurrentHoverToken = 0
function Library:AddTooltip(InfoStr: string, DisabledInfoStr: string, HoverInstance: GuiObject)
    local TooltipTable = {
        Disabled = false,
        Suppressed = false,
        Hovering = false,
        Signals = {},
    }

    local function DoHover()
        if
            CurrentHoverInstance == HoverInstance
            or TooltipTable.Suppressed
            or Library.ActiveDialog
            or (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
        then
            return
        end
        CurrentHoverInstance = HoverInstance
        CurrentHoverToken += 1
        local Token = CurrentHoverToken

        local HolderGui = HoverInstance:FindFirstAncestorOfClass("ScreenGui")
        if HolderGui and HolderGui ~= ScreenGui and HolderGui ~= OverlayScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
            TooltipLabel.Parent = HolderGui
        else
            TooltipLabel.Parent = OverlayScreenGui
        end

        local function CursorAnchor()
            local Bounds = if TooltipLabel.Parent and TooltipLabel.Parent:IsA("GuiBase2d") and TooltipLabel.Parent.AbsoluteSize.X > 0
                then TooltipLabel.Parent.AbsoluteSize
                else GetViewportSize()
            local W = math.max(TooltipLabel.AbsoluteSize.X, TooltipLabel.Size.X.Offset * Library.DPIScale)
            local H = math.max(TooltipLabel.AbsoluteSize.Y, TooltipLabel.Size.Y.Offset * Library.DPIScale)
            local X = Mouse.X + 14
            local Y = Mouse.Y + 12
            if X + W + 8 > Bounds.X then
                X = math.max(6, Mouse.X - W - 10)
            end
            if Y + H + 8 > Bounds.Y then
                Y = math.max(6, Mouse.Y - H - 10)
            end
            return Vector2.new(X, Y)
        end

        --// Fade in from slightly below the cursor, then trail it with a little easing
        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        TooltipLabel.BackgroundTransparency = 1
        TooltipLabel.TextTransparency = 1
        TooltipStroke.Transparency = 1
        TooltipLabel.Visible = true
        UpdateTooltipSize(true)

        local Current = CursorAnchor() + Vector2.new(0, 4)
        TooltipLabel.Position = UDim2.fromOffset(Current.X, Current.Y)

        TweenService:Create(TooltipLabel, Library.HoverTweenInfo, {
            BackgroundTransparency = 0,
            TextTransparency = 0,
        }):Play()
        TweenService:Create(TooltipStroke, Library.HoverTweenInfo, {
            Transparency = 0.2,
        }):Play()

        while
            Token == CurrentHoverToken
            and not TooltipTable.Suppressed
            and not Library.Unloaded
            and (Library.Toggled or Library.ActiveLoading)
            and not Library.ActiveDialog
            and HoverInstance.Parent
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
        do
            local DeltaTime = RunService.RenderStepped:Wait()
            if Token ~= CurrentHoverToken then
                return
            end
            Current = Current:Lerp(CursorAnchor(), math.clamp(DeltaTime * 22, 0, 1))
            TooltipLabel.Position = UDim2.fromOffset(Current.X, Current.Y)
        end

        if Token == CurrentHoverToken then
            TooltipLabel.Visible = false
            CurrentHoverInstance = nil
        end
    end

    local function GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
        local ConnectionType = typeof(Connection)
        if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
            table.insert(TooltipTable.Signals, Connection)
        end

        return Connection
    end

    GiveSignal(HoverInstance.MouseEnter:Connect(DoHover))
    GiveSignal(HoverInstance.MouseMoved:Connect(DoHover))
    GiveSignal(HoverInstance.MouseLeave:Connect(function()
        if CurrentHoverInstance ~= HoverInstance then
            return
        end

        CurrentHoverToken += 1
        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end))

    function TooltipTable:Destroy()
        for Index = #TooltipTable.Signals, 1, -1 do
            local Connection = table.remove(TooltipTable.Signals, Index)
            if Connection and Connection.Connected then
                Connection:Disconnect()
            end
        end

        if CurrentHoverInstance == HoverInstance then
            CurrentHoverToken += 1
            if TooltipLabel then
                TooltipLabel.Visible = false
            end

            CurrentHoverInstance = nil
        end

        local TIdx = table.find(Tooltips, TooltipTable)
        if TIdx then
            table.remove(Tooltips, TIdx)
        end
    end

    table.insert(Tooltips, TooltipTable)
    return TooltipTable
end

function Library:OnUnload(Callback)
    table.insert(Library.UnloadSignals, Callback)
end

local BaseAddons, BaseGroupbox = {}, {}
do
    local Funcs = {}

    function Funcs:AddKeyPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.KeyPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        if ParentObj.Type == "Button" or ParentObj.Type == "SubButton" then
            assert(Info.Mode == "Press", "KeyPicker on Buttons can only be applied with the 'Press' mode.")

            ToggleLabel = ParentObj.Base
        end

        local KeyPicker = {
            Connections = {},

            Text = Info.Text,
            Value = Info.Default, -- Key
            Modifiers = Info.DefaultModifiers, -- Modifiers
            DisplayValue = Info.Default, -- Picker Text

            Blacklisted = Info.Blacklisted,
            BlacklistedModifiers = Info.BlacklistedModifiers,
            Whitelisted = Info.Whitelisted,
            WhitelistedModifiers = Info.WhitelistedModifiers,

            Toggled = false,
            Mode = Info.Mode,
            SyncToggleState = Info.SyncToggleState,

            NoUI = Info.NoUI == true,
            MenuVisible = Info.NoUI ~= true,

            Callback = Info.Callback,
            ChangedCallback = Info.ChangedCallback,
            Changed = Info.Changed,
            Clicked = Info.Clicked,

            Type = "KeyPicker",
            Idx = Idx,
        }

        if KeyPicker.Mode == "Press" then
            assert(ParentObj.Type == "Label" or ParentObj.Type == "Button" or ParentObj.Type == "SubButton", "KeyPicker with the mode 'Press' can be only applied on Labels and Buttons.")

            KeyPicker.SyncToggleState = false
            Info.Modes = { "Press" }
            Info.Mode = "Press"
        end

        if KeyPicker.SyncToggleState then
            Info.Modes = { "Toggle", "Hold" }

            if not table.find(Info.Modes, Info.Mode) then
                Info.Mode = "Toggle"
            end
        end

        local Picking = false
        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"

        -- Special Keys
        local SpecialKeys = {
            ["MB1"] = Enum.UserInputType.MouseButton1,
            ["MB2"] = Enum.UserInputType.MouseButton2,
            ["MB3"] = Enum.UserInputType.MouseButton3,
        }

        local SpecialKeysInput = {
            [Enum.UserInputType.MouseButton1] = "MB1",
            [Enum.UserInputType.MouseButton2] = "MB2",
            [Enum.UserInputType.MouseButton3] = "MB3",
        }

        -- Modifiers
        local Modifiers = {
            ["LAlt"] = Enum.KeyCode.LeftAlt,
            ["RAlt"] = Enum.KeyCode.RightAlt,

            ["LCtrl"] = Enum.KeyCode.LeftControl,
            ["RCtrl"] = Enum.KeyCode.RightControl,

            ["LShift"] = Enum.KeyCode.LeftShift,
            ["RShift"] = Enum.KeyCode.RightShift,

            ["Tab"] = Enum.KeyCode.Tab,
            ["CapsLock"] = Enum.KeyCode.CapsLock,
        }

        local ModifiersInput = {
            [Enum.KeyCode.LeftAlt] = "LAlt",
            [Enum.KeyCode.RightAlt] = "RAlt",

            [Enum.KeyCode.LeftControl] = "LCtrl",
            [Enum.KeyCode.RightControl] = "RCtrl",

            [Enum.KeyCode.LeftShift] = "LShift",
            [Enum.KeyCode.RightShift] = "RShift",

            [Enum.KeyCode.Tab] = "Tab",
            [Enum.KeyCode.CapsLock] = "CapsLock",
        }

        local IsModifierInput = function(Input)
            return Input.UserInputType == Enum.UserInputType.Keyboard and ModifiersInput[Input.KeyCode] ~= nil
        end

        local GetActiveModifiers = function()
            local ActiveModifiers = {}

            for Name, Input in Modifiers do
                if table.find(ActiveModifiers, Name) then
                    continue
                end
                if not UserInputService:IsKeyDown(Input) then
                    continue
                end

                table.insert(ActiveModifiers, Name)
            end

            return ActiveModifiers
        end

        local AreModifiersHeld = function(Required)
            if not (typeof(Required) == "table" and GetTableSize(Required) > 0) then
                return true
            end

            local ActiveModifiers = GetActiveModifiers()
            local Holding = true

            for _, Name in Required do
                if table.find(ActiveModifiers, Name) then
                    continue
                end

                Holding = false
                break
            end

            return Holding
        end

        local IsInputDown = function(Input)
            if not Input then
                return false
            end

            if SpecialKeysInput[Input.UserInputType] ~= nil then
                return UserInputService:IsMouseButtonPressed(Input.UserInputType)
                    and not UserInputService:GetFocusedTextBox()
            elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                return UserInputService:IsKeyDown(Input.KeyCode) and not UserInputService:GetFocusedTextBox()
            else
                return false
            end
        end

        local ConvertToInputModifiers = function(CurrentModifiers)
            local InputModifiers = {}

            for _, name in CurrentModifiers do
                table.insert(InputModifiers, Modifiers[name])
            end

            return InputModifiers
        end

        local VerifyModifiers = function(CurrentModifiers)
            if typeof(CurrentModifiers) ~= "table" then
                return {}
            end

            local ValidModifiers = {}

            for _, name in CurrentModifiers do
                if not Modifiers[name] then
                    continue
                end

                table.insert(ValidModifiers, name)
            end

            return ValidModifiers
        end

        KeyPicker.Modifiers = VerifyModifiers(KeyPicker.Modifiers)

        local SlideOverflow = true
        local LastDisplayText = nil
        local MaxPickerWidth = 85
        local SlidingLabel

        local SlideForwardTween
        local SlideBackTween
        local HandleForwardTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideBackTween then
                SlideBackTween:Play()
            end
        end

        local HandleBackTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideForwardTween then
                SlideForwardTween:Play()
            end
        end

        local SlideForwardConn, SlideBackConn
        local CancelSlidingTweens = function()
            if SlideForwardConn then
                SlideForwardConn:Disconnect()
                SlideForwardConn = nil
            end

            if SlideBackConn then
                SlideBackConn:Disconnect()
                SlideBackConn = nil
            end

            if SlideForwardTween then
                StopTween(SlideForwardTween, true)
                SlideForwardTween = nil
            end

            if SlideBackTween then
                StopTween(SlideBackTween, true)
                SlideBackTween = nil
            end

            RunService.RenderStepped:Wait()
        end

        local Picker = New("TextButton", {
            BackgroundColor3 = "BackgroundColor",
            FontFace = "FontMedium",
            Size = UDim2.fromOffset(20, 20),
            Text = (IsForButton and SlideOverflow) and "" or KeyPicker.Value,
            TextSize = 11,
            TextTransparency = 0.2,
            Parent = ToggleLabel,
        })

        if IsForButton and SlideOverflow then
            Picker.ClipsDescendants = true

            SlidingLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                Text = KeyPicker.Value,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = Picker,
            })
        end

        local PickerStroke = New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 0.25,
            Parent = Picker,
        })

        local PickerCorner = RegisterSpecificCorner(New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Picker,
        }))

        local PickerHoverTween = nil

        local function ApplyPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)
            PickerHoverTween = nil

            Picker.TextTransparency = Transparency
            if SlidingLabel then
                SlidingLabel.TextTransparency = Transparency
            end
        end

        local function TweenPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)

            PickerHoverTween = TweenService:Create(Picker, Library.HoverTweenInfo, {
                TextTransparency = Transparency,
            })
            PickerHoverTween:Play()

            if SlidingLabel then
                TweenService:Create(SlidingLabel, Library.HoverTweenInfo, {
                    TextTransparency = Transparency,
                }):Play()
            end

            --// The edge lifts together with the text on hover
            TweenService:Create(PickerStroke, Library.HoverTweenInfo, {
                Color = Transparency == 0 and Library:GetLighterColor(Library.Scheme.OutlineColor) or Library.Scheme.OutlineColor,
            }):Play()
        end

        table.insert(KeyPicker.Connections, Picker.MouseEnter:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenPickerTextTransparency(0)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseLeave:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenPickerTextTransparency(0.35)
        end))

        if IsForButton then
            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 21),
                Parent = ToggleLabel.Parent,
            })

            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 6),
                Parent = Holder,
            })

            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.Fill,
                Parent = ToggleLabel,
            })

            ToggleLabel.Parent = Holder
            Picker.Parent = Holder

            Picker.Size = UDim2.new(0, 18, 1, 0)
        end

        local KeybindsToggle = { Normal = KeyPicker.Mode ~= "Toggle" }
        do
            local Holder = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Text = "",
                Visible = not Info.NoUI,
                Parent = Library.KeybindContainer,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Holder,
                })
            )
            local ButtonStroke = New("UIStroke", {
                Color = "OutlineColor",
                Enabled = false,
                Parent = Holder,
            })
            local ButtonPadding = New("UIPadding", {
                Parent = Holder,
            })

            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })

            local Checkbox = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(14, 14),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Holder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Checkbox,
                })
            )
            local CheckboxStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })
            New("UIGradient", {
                Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(196, 196, 200)),
                Rotation = 90,
                Parent = Checkbox,
            })

            function KeybindsToggle:Display(State)
                local On = State and KeyPicker.Mode ~= "Press"
                local Fill = On and "AccentColor" or "ToggleOffColor"
                local Edge = On and "AccentColor" or "OutlineColor"

                Library.Registry[Checkbox].BackgroundColor3 = Fill
                Library.Registry[CheckboxStroke].Color = Edge

                Label.TextTransparency = if KeyPicker.Mode == "Press" then 0.4 elseif On then 0 else 0.5
                TweenService:Create(Checkbox, Library.HoverTweenInfo, {
                    BackgroundColor3 = GetSchemeValue(Fill),
                }):Play()
                TweenService:Create(CheckboxStroke, Library.HoverTweenInfo, {
                    Color = GetSchemeValue(Edge),
                }):Play()
            end

            function KeybindsToggle:SetText(Text)
                Label.Text = Text
            end

            function KeybindsToggle:SetVisibility(Visibility)
                Holder.Visible = Visibility
            end

            function KeybindsToggle:SetNormal(Normal)
                KeybindsToggle.Normal = Normal

                local IsPress = KeyPicker.Mode == "Press"
                Holder.Active = not Normal or IsPress
                Checkbox.Visible = not Normal
                ButtonStroke.Enabled = IsPress
                Holder.BackgroundTransparency = IsPress and 0 or 1
                Holder.AutomaticSize = IsPress and Enum.AutomaticSize.X or Enum.AutomaticSize.None
                Holder.Size = IsPress and UDim2.fromOffset(0, 20) or UDim2.new(1, 0, 0, 16)
                ButtonPadding.PaddingLeft = UDim.new(0, IsPress and 8 or 0)
                ButtonPadding.PaddingRight = UDim.new(0, IsPress and 8 or 0)

                Label.AutomaticSize = Enum.AutomaticSize.X
                Label.Size = UDim2.fromScale(0, 1)
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Position = (not IsPress and not Normal) and UDim2.fromOffset(22, 0) or UDim2.fromOffset(0, 0)
            end

            KeyPicker.DoClick = function(...) end --// make luau lsp shut up
            table.insert(KeyPicker.Connections, Holder.MouseButton1Click:Connect(function()
                if KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                    return
                end

                if KeybindsToggle.Normal then
                    return
                end

                KeyPicker.Toggled = not KeyPicker.Toggled
                KeyPicker:DoClick()
                KeyPicker:Update()
            end))
            table.insert(KeyPicker.Connections, Holder.MouseEnter:Connect(function()
                if KeyPicker.Mode == "Press" and not ParentObj.Disabled then
                    Label.TextTransparency = 0
                end
            end))
            table.insert(KeyPicker.Connections, Holder.MouseLeave:Connect(function()
                if KeyPicker.Mode == "Press" then
                    Label.TextTransparency = 0.4
                end
            end))

            KeybindsToggle.Holder = Holder
            KeybindsToggle.Label = Label
            KeybindsToggle.Checkbox = Checkbox
            KeybindsToggle.Loaded = true
            table.insert(Library.KeybindToggles, KeybindsToggle)
        end

        local ModeButtons = {}
        local ModeCorners = {}
        local TotalModeButtons = GetTableSize(Info.Modes) + 1
        local MenuCornersOnly = if TotalModeButtons == 1 then "no_left" else "no_top_left"

        local MenuTable
        MenuTable = Library:AddContextMenu(Picker, UDim2.fromOffset(62, 0), function()
            return { Picker.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            PickerCorner.TopLeftRadius = Half
            PickerCorner.BottomLeftRadius = Half
            PickerCorner.TopRightRadius = Active and Zero or Half
            PickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = MenuTable and MenuTable.Corner
            if MenuCorner then
                if MenuCornersOnly == "no_left" then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.BottomLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                else
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end

            for _, Entry in ModeCorners do
                local Corner = Entry.Corner
                if Entry.Style == "single" then
                    Corner.TopLeftRadius = Zero
                    Corner.BottomLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomRightRadius = Half
                elseif Entry.Style == "first" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomLeftRadius = Zero
                    Corner.BottomRightRadius = Zero
                elseif Entry.Style == "last" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Zero
                    Corner.BottomLeftRadius = Half
                    Corner.BottomRightRadius = Half
                end
            end
        end, false, MenuCornersOnly, "KeyPicker")
        KeyPicker.Menu = MenuTable

        for Index, Mode in Info.Modes do
            local ModeButton = {}

            local Button = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Size = UDim2.new(1, 0, 0, IsForButton and 22 or 20),
                Text = Mode,
                TextSize = 15,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            if Index == 1 and TotalModeButtons == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "single" })
            elseif Index == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, 0),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "first" })
            elseif Index == TotalModeButtons then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "last" })
            end

            function ModeButton:Select()
                for _, Button in ModeButtons do
                    Button:Deselect()
                end

                KeyPicker.Mode = Mode

                Button.BackgroundTransparency = 0
                Button.TextTransparency = 0

                MenuTable:Close()
                if KeyPicker.Update then
                    KeyPicker:Update()
                end
            end

            function ModeButton:Deselect()
                KeyPicker.Mode = nil

                Button.BackgroundTransparency = 1
                Button.TextTransparency = 0.5
            end

            table.insert(KeyPicker.Connections, Button.MouseButton1Click:Connect(function()
                ModeButton:Select()
            end))

            table.insert(KeyPicker.Connections, Button.MouseEnter:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, Button.MouseLeave:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))

            if KeyPicker.Mode == Mode then
                ModeButton:Select()
            end

            ModeButtons[Mode] = ModeButton
        end

        do
            local RemoveButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                LayoutOrder = TotalModeButtons,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or 19),
                Text = "Remove",
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RemoveButton,
            })
            table.insert(Library.SpecificCorners, Corner)
            table.insert(ModeCorners, { Corner = Corner, Style = "last" })

            table.insert(KeyPicker.Connections, RemoveButton.MouseButton1Click:Connect(function()
                MenuTable:Close()
                KeyPicker:SetValue({ "None", KeyPicker.Mode, {} })
            end))

            table.insert(KeyPicker.Connections, RemoveButton.MouseEnter:Connect(function()
                TweenService:Create(RemoveButton, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, RemoveButton.MouseLeave:Connect(function()
                TweenService:Create(RemoveButton, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))
        end

        local SetPickingState = function(State, SkipUpdate: boolean?)
            Picking = State
            Library.IsPicking = State

            if ParentObj then
                ParentObj.AnyKeyPickerPicking = Picking
            end

            if IsForButton then
                ToggleLabel.Visible = not Picking
                LastDisplayText = nil
                RunService.RenderStepped:Wait()
            end

            if SkipUpdate ~= true then
                (KeyPicker :: any):Update()
            end
        end

        function KeyPicker:Display(PickerText)
            if Library.Unloaded then
                return
            end

            local DisplayText = PickerText or KeyPicker.DisplayValue
            if IsForButton and SlideOverflow then
                local X, _Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    10000
                )

                local OffsetScale = X + 9
                local TextChanged = LastDisplayText ~= DisplayText
                local LabelWidth

                SlidingLabel.Text = DisplayText
                LastDisplayText = DisplayText

                if Picking then
                    Picker.Size = UDim2.new(1, 0, 1, 0)
                    RunService.RenderStepped:Wait()
                    LabelWidth = Picker.AbsoluteSize.X

                    if LabelWidth <= 0 then
                        LabelWidth = MaxPickerWidth
                    end
                else
                    LabelWidth = math.min(OffsetScale, MaxPickerWidth)
                    Picker.Size = UDim2.new(0, LabelWidth, 1, 0)
                end

                if OffsetScale > LabelWidth then
                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Left
                    SlidingLabel.Size = UDim2.new(0, OffsetScale, 1, 0)

                    local OverflowDistance = OffsetScale - LabelWidth - 4.5
                    if OverflowDistance > 0 then
                        if TextChanged or not SlideForwardTween then
                            SlidingLabel.Position = UDim2.fromOffset(4.5, 0)
                            CancelSlidingTweens()

                            local Duration = math.max(OverflowDistance / 25, 0.35)
                            local TweenInfo = TweenInfo.new(
                                Duration,
                                Enum.EasingStyle.Linear,
                                Enum.EasingDirection.InOut
                            )

                            SlideForwardTween = TweenService:Create(SlidingLabel, TweenInfo, {
                                Position = UDim2.fromOffset(-OverflowDistance, 0),
                            })

                            SlideBackTween = TweenService:Create(SlidingLabel, TweenInfo, {
                                Position = UDim2.fromOffset(4.5, 0),
                            })

                            SlideForwardTween:Play()

                            if SlideForwardConn then
                                SlideForwardConn:Disconnect()
                            end

                            if SlideBackConn then
                                SlideBackConn:Disconnect()
                            end

                            SlideForwardConn = SlideForwardTween.Completed:Connect(HandleForwardTween)
                            SlideBackConn = SlideBackTween.Completed:Connect(HandleBackTween)
                        end
                    else
                        CancelSlidingTweens()

                        SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                        SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                        SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                    end
                else
                    CancelSlidingTweens()

                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                    SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                    SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                end
            else
                local X, Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    ToggleLabel.AbsoluteSize.X / Library.DPIScale
                )
                Picker.Text = DisplayText
                Picker.Size = IsForButton and UDim2.new(0, X + 12, 1, 0) or UDim2.fromOffset((X + 12), (Y + 6))
            end
        end

        function KeyPicker:Update()
            local Disabled = ParentObj.Disabled == true

            if Disabled and Picking then
                SetPickingState(false, true)
            end

            KeyPicker:Display()

            Picker.Active = not Disabled
            ApplyPickerTextTransparency(Disabled and 0.8 or 0.4)

            if Disabled then
                if MenuTable.Active then
                    MenuTable:Close()
                end
            end

            if KeyPicker.Mode == "Toggle" and ParentObj.Type == "Toggle" and ParentObj.Disabled then
                KeybindsToggle:SetVisibility(false)
                return
            end

            local State = KeyPicker:GetState()
            local ShowToggle = Library.ShowToggleFrameInKeybinds and KeyPicker.Mode == "Toggle"

            if KeyPicker.SyncToggleState and ParentObj.Value ~= State then
                ParentObj:SetValue(State)
                State = KeyPicker:GetState()
            end

            if Info.NoUI then
                return
            end

            if KeybindsToggle.Loaded then
                if ShowToggle then
                    KeybindsToggle:SetNormal(false)
                else
                    KeybindsToggle:SetNormal(true)
                end

                KeybindsToggle:SetText(("[%s] %s (%s)"):format(KeyPicker.DisplayValue, KeyPicker.Text, KeyPicker.Mode))
                KeybindsToggle:SetVisibility(KeyPicker.MenuVisible ~= false)
                KeybindsToggle:Display(State)
            end
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then
                return true
            elseif KeyPicker.Mode == "Hold" then
                local Key = KeyPicker.Value
                if Key == "None" then
                    return false
                end

                if not AreModifiersHeld(KeyPicker.Modifiers) then
                    return false
                end

                if Picking then
                    return false
                end

                if SpecialKeys[Key] ~= nil then
                    if Library.Toggled then
                        return false
                    end

                    return UserInputService:IsMouseButtonPressed(SpecialKeys[Key])
                        and not UserInputService:GetFocusedTextBox()
                else
                    return UserInputService:IsKeyDown(Enum.KeyCode[Key] :: any) and not UserInputService:GetFocusedTextBox()
                end
            else
                return KeyPicker.Toggled
            end
        end

        function KeyPicker:OnChanged(Func)
            KeyPicker.Changed = Func
        end

        function KeyPicker:OnClick(Func)
            KeyPicker.Clicked = Func
        end

        function KeyPicker:DoClick()
            if Picking or ParentObj.Disabled then
                return
            end

            if KeyPicker.Mode == "Press" then
                if KeyPicker.Toggled and Info.WaitForCallback == true then
                    return
                end

                KeyPicker.Toggled = true
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled)

            if IsForButton then
                Library:SafeCallback(ParentObj.Func, KeyPicker.Toggled)
            end

            if Library.ToggleKeybind == KeyPicker and Library.Toggle then
                Library:Toggle()
            end

            if KeyPicker.Mode == "Press" then
                KeyPicker.Toggled = false
            end
        end

        function KeyPicker:RunChanged(IsKeyValid, KeyCode)
            if ParentObj.Disabled then
                return
            end

            if IsKeyValid == nil or KeyCode == nil then
                IsKeyValid, KeyCode = pcall(function()
                    if KeyPicker.Value == "None" then
                        return nil
                    end

                    if SpecialKeys[KeyPicker.Value] == nil then
                        return Enum.KeyCode[KeyPicker.Value]
                    end

                    return SpecialKeys[KeyPicker.Value]
                end)
            end

            local NewModifiers = ConvertToInputModifiers(KeyPicker.Modifiers)
            Library:SafeCallback(KeyPicker.ChangedCallback, KeyCode, NewModifiers)
            Library:SafeCallback(KeyPicker.Changed, KeyCode, NewModifiers)
        end

        function KeyPicker:SetValue(Data)
            local Key, Mode, Modifiers = Data[1], Data[2], Data[3]

            local IsKeyValid, KeyCode = pcall(function()
                if Key == "None" then
                    Key = nil
                    return nil
                end

                if SpecialKeys[Key] == nil then
                    return Enum.KeyCode[Key]
                end

                return SpecialKeys[Key]
            end)

            if Key == nil then
                KeyPicker.Value = "None"
            elseif IsKeyValid then
                KeyPicker.Value = Key
            else
                KeyPicker.Value = "Unknown"
            end

            KeyPicker.Modifiers =
                VerifyModifiers(if typeof(Modifiers) == "table" then Modifiers else KeyPicker.Modifiers)
            KeyPicker.DisplayValue = if GetTableSize(KeyPicker.Modifiers) > 0
                then (table.concat(KeyPicker.Modifiers, " + ") .. " + " .. KeyPicker.Value)
                else KeyPicker.Value

            if ModeButtons[Mode] then
                ModeButtons[Mode]:Select()
            end

            KeyPicker:Update()
            KeyPicker:RunChanged(IsKeyValid, KeyCode)
        end

        function KeyPicker:SetText(Text)
            KeyPicker.Text = Text
            KeybindsToggle:SetText(Text)
            KeyPicker:Update()

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        function KeyPicker:SetMenuVisibility(Visible: boolean)
            assert(typeof(Visible) == "boolean", "Visible must be a boolean")

            KeyPicker.MenuVisible = Visible
            KeyPicker:Update()

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        table.insert(KeyPicker.Connections, Picker.MouseButton1Click:Connect(function()
            if Picking or Library.IsPicking or ParentObj.Disabled then
                return
            end

            SetPickingState(true)

            if IsForButton and SlideOverflow then
                KeyPicker:Display("...")
            else
                Picker.Text = "..."
                Picker.Size = IsForButton and UDim2.new(0, 29, 1, 0) or UDim2.fromOffset(29, 21)
            end

            -- Wait for any input --
            local ActiveModifiers = {}
            local CurrentInput = nil

            local IsValidInput = function(InputObj)
                if InputObj.KeyCode == Enum.KeyCode.Escape then
                    return true
                end

                local IsMod = IsModifierInput(InputObj)
                local KeyName
                if SpecialKeysInput[InputObj.UserInputType] ~= nil then
                    KeyName = SpecialKeysInput[InputObj.UserInputType]
                elseif InputObj.UserInputType == Enum.UserInputType.Keyboard then
                    if IsMod then
                        KeyName = ModifiersInput[InputObj.KeyCode]
                    else
                        KeyName = InputObj.KeyCode.Name
                    end
                end

                if KeyName then
                    if IsMod then
                        if KeyPicker.WhitelistedModifiers and #KeyPicker.WhitelistedModifiers > 0 and not table.find(KeyPicker.WhitelistedModifiers, KeyName) then
                            return false
                        end

                        if KeyPicker.BlacklistedModifiers and table.find(KeyPicker.BlacklistedModifiers, KeyName) then
                            return false
                        end
                    else
                        if KeyPicker.Whitelisted and #KeyPicker.Whitelisted > 0 and not table.find(KeyPicker.Whitelisted, KeyName) then
                            return false
                        end

                        if KeyPicker.Blacklisted and table.find(KeyPicker.Blacklisted, KeyName) then
                            return false
                        end
                    end
                end

                return true
            end

            -- Wait for the first valid InputBegan --
            while true do
                local InputObj = UserInputService.InputBegan:Wait()
                if Library.Unloaded or KeyPicker.Destroyed or UserInputService:GetFocusedTextBox() ~= nil then
                    SetPickingState(false)
                    return
                end

                local IsBindable = SpecialKeysInput[InputObj.UserInputType] ~= nil
                    or (InputObj.UserInputType == Enum.UserInputType.Keyboard and InputObj.KeyCode ~= Enum.KeyCode.Unknown)
                if IsBindable and IsValidInput(InputObj) then
                    CurrentInput = InputObj
                    break
                end
            end

            -- If it's a modifier key, we wait for either its release or another input --
            while IsModifierInput(CurrentInput) do
                if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                    break
                end

                -- Display the current state including the current modifier key --
                local ModName = ModifiersInput[CurrentInput.KeyCode]
                if ModName then
                    local text = if #ActiveModifiers > 0 then table.concat(ActiveModifiers, " + ") .. " + " .. ModName .. " + ..." else ModName .. " + ..."
                    KeyPicker:Display(text)
                end

                local NextInput = nil
                local Released = false

                local BeganConn
                local EndedConn

                BeganConn = UserInputService.InputBegan:Connect(function(InputObj)
                    if UserInputService:GetFocusedTextBox() ~= nil then
                        return
                    end
                    local IsBindable = SpecialKeysInput[InputObj.UserInputType] ~= nil
                        or (InputObj.UserInputType == Enum.UserInputType.Keyboard and InputObj.KeyCode ~= Enum.KeyCode.Unknown)
                    if IsBindable and IsValidInput(InputObj) then
                        NextInput = InputObj
                    end
                end)

                EndedConn = UserInputService.InputEnded:Connect(function(InputObj)
                    if InputObj.KeyCode == CurrentInput.KeyCode then
                        Released = true
                    end
                end)

                repeat
                    task.wait()
                until Released or NextInput or UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded or KeyPicker.Destroyed

                if BeganConn then BeganConn:Disconnect() end
                if EndedConn then EndedConn:Disconnect() end

                if UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded or KeyPicker.Destroyed then
                    SetPickingState(false)
                    return
                end

                if Released then
                    break -- Use modifier key as bind
                elseif NextInput then
                    -- Add another modifier or continue to normal key
                    local OldModName = ModifiersInput[CurrentInput.KeyCode]
                    if OldModName and not table.find(ActiveModifiers, OldModName) then
                        ActiveModifiers[#ActiveModifiers + 1] = OldModName
                    end

                    CurrentInput = NextInput
                    if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                        break
                    end
                end
            end

            local Key = "Unknown"
            if SpecialKeysInput[CurrentInput.UserInputType] ~= nil then
                Key = SpecialKeysInput[CurrentInput.UserInputType]
            elseif CurrentInput.UserInputType == Enum.UserInputType.Keyboard then
                Key = CurrentInput.KeyCode == Enum.KeyCode.Escape and "None" or CurrentInput.KeyCode.Name
            end

            ActiveModifiers = if CurrentInput.KeyCode == Enum.KeyCode.Escape or Key == "Unknown" then {} else ActiveModifiers

            KeyPicker.Toggled = if ParentObj.Type == "Toggle" then ParentObj.Value else false
            KeyPicker:SetValue({ Key, KeyPicker.Mode, ActiveModifiers })

            repeat
                task.wait()
            until not IsInputDown(CurrentInput) or UserInputService:GetFocusedTextBox() or Library.Unloaded or KeyPicker.Destroyed

            SetPickingState(false)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            MenuTable:Toggle()
        end))

        local HoldInputChanged: RBXScriptConnection? = nil
        table.insert(KeyPicker.Connections, UserInputService.InputBegan:Connect(function(Input: InputObject)
            if Library.Unloaded or KeyPicker.Destroyed then
                return
            end

            local IsMouse = IsMouseClickInput(Input)
            if
                ParentObj.Disabled
                or KeyPicker.Mode == "Always"
                or KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or Library.IsPicking
                or UserInputService:GetFocusedTextBox()
                or (IsMouse and Library.Toggled)
            then
                return
            end

            local Key = KeyPicker.Value
            local HoldingModifiers = AreModifiersHeld(KeyPicker.Modifiers)
            local HoldingKey = false

            if
                Key
                and HoldingModifiers == true
                and (
                    SpecialKeysInput[Input.UserInputType] == Key
                    or (Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == Key)
                )
            then
                HoldingKey = true
            end

            if HoldingKey then
                local PrevParentValue = if KeyPicker.SyncToggleState and ParentObj.Type == "Toggle" then ParentObj.Value else nil
                if KeyPicker.Mode == "Toggle" then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Hold" then
                    if HoldInputChanged and HoldInputChanged.Connected then
                        HoldInputChanged:Disconnect()
                        HoldInputChanged = nil
                    end
                    local LocalChanged
                    LocalChanged = Input.Changed:Connect(function()
                        if KeyPicker.Destroyed or Library.Unloaded then
                            if LocalChanged and LocalChanged.Connected then
                                LocalChanged:Disconnect()
                            end
                            return
                        end
                        if KeyPicker:GetState() then
                            return
                        end

                        KeyPicker:Update()
                        if LocalChanged and LocalChanged.Connected then
                            LocalChanged:Disconnect()
                        end
                        if HoldInputChanged == LocalChanged then
                            HoldInputChanged = nil
                        end
                    end)
                    HoldInputChanged = LocalChanged
                end

                KeyPicker:Update()
                if KeyPicker.SyncToggleState and ParentObj.Type == "Toggle" and ParentObj.NotifyToggleChange and ParentObj.Value ~= PrevParentValue then
                    ParentObj:NotifyToggleChange()
                end
            end
        end))

        KeyPicker:Update()

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, KeyPicker)

        KeyPicker.Default = KeyPicker.Value
        KeyPicker.DefaultModifiers = table.clone(KeyPicker.Modifiers or {})

        function KeyPicker:Destroy()
            KeyPicker.Destroyed = true

            if HoldInputChanged and HoldInputChanged.Connected then
                HoldInputChanged:Disconnect()
                HoldInputChanged = nil
            end

            UnregisterCorner(PickerCorner)

            if SlideForwardConn then
                SlideForwardConn:Disconnect()
                SlideForwardConn = nil
            end

            if SlideBackConn then
                SlideBackConn:Disconnect()
                SlideBackConn = nil
            end

            if KeyPicker.Connections then
                for _, Connection in KeyPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if KeybindsToggle and KeybindsToggle.Loaded then
                if KeybindsToggle.Holder then
                    KeybindsToggle.Holder:Destroy()
                end
                local KTIdx = table.find(Library.KeybindToggles, KeybindsToggle)
                if KTIdx then
                    table.remove(Library.KeybindToggles, KTIdx)
                end
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if IsForButton and SlideOverflow then
                if SlideForwardTween then
                    SlideForwardTween:Destroy()
                end

                if SlideBackTween then
                    SlideBackTween:Destroy()
                end
            end

            if Picker then
                Picker:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, KeyPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        Options[Idx] = KeyPicker

        local KeybindMenu = Library.KeybindMenu
        if KeybindMenu and KeybindMenu.SettingsOpen then
            KeybindMenu:RefreshSettings()
        end

        return self
    end

    local HueSequenceTable = {}
    for Hue = 0, 1, 0.1 do
        table.insert(HueSequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)))
    end
    function Funcs:AddColorPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.ColorPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local ColorPicker = {
            Connections = {},
            Destroyed = false,

            Value = Info.Default,

            Transparency = Info.Transparency or 0,
            Title = Info.Title,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Type = "ColorPicker",
        }
        ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = ColorPicker.Value:ToHSV()

        local Holder = New("TextButton", {
            BackgroundColor3 = ColorPicker.Value,
            Size = UDim2.fromOffset(22, 16),
            Text = "",
            Parent = ToggleLabel,
        })

        local HolderStroke = New("UIStroke", {
            Color = Library:GetDarkerColor(ColorPicker.Value),
            Transparency = 0.22,
            Parent = Holder,
        })

        local ColorPickerCorner = RegisterSpecificCorner(New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Holder,
        }))

        local HolderTransparency = New("ImageLabel", {
            Image = CustomImageManager.GetAsset("TransparencyTexture"),
            ImageTransparency = (1 - ColorPicker.Transparency),
            ScaleType = Enum.ScaleType.Tile,
            Position = UDim2.new(0, -1, 0, -1),
            Size = UDim2.new(1, 2, 1, 2),
            TileSize = UDim2.fromOffset(9, 9),
            Parent = Holder,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HolderTransparency,
            })
        )

        --// Color Menu \\--
        local MapSize = Library.IsMobile and 140 or 200
        local BarWidth = 16
        local MenuWidth = MapSize + BarWidth + 6 + 12
        if Info.Transparency then
            MenuWidth += BarWidth + 6
        end

        local ColorMenu
        local FooterCorner
        ColorMenu = Library:AddContextMenu(
            Holder,
            UDim2.fromOffset(MenuWidth, 0),
            function()
                return { 0.5, Holder.AbsoluteSize.Y + 1.5 }
            end,
            1, function(Active: boolean)
                local Half = UDim.new(0, Library.CornerRadius / 2)
                local Zero = UDim.new(0, 0)

                ColorPickerCorner.TopLeftRadius = Half
                ColorPickerCorner.TopRightRadius = Half
                ColorPickerCorner.BottomRightRadius = Active and Zero or Half
                ColorPickerCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = ColorMenu and ColorMenu.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end

                if FooterCorner then
                    FooterCorner.TopLeftRadius = Zero
                    FooterCorner.TopRightRadius = Zero
                    FooterCorner.BottomLeftRadius = Half
                    FooterCorner.BottomRightRadius = Half
                end
            end, false, "no_top_left")
        ColorMenu.List.Padding = UDim.new(0, 0)
        ColorPicker.ColorMenu = ColorMenu

        --// Content Holder \\--
        local ContentHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = ContentHolder,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 6),
            Parent = ContentHolder,
        })

        --// Footer \\--
        local FooterHeight = Library.IsMobile and 30 or 22

        local FooterBackground = New("Frame", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            Size = UDim2.new(1, 0, 0, FooterHeight),
            Parent = ColorMenu.Menu,
        })
        FooterCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 0),
            TopRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = FooterBackground,
        })
        table.insert(Library.SpecificCorners, FooterCorner)
        Library:MakeLine(FooterBackground, {
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.new(1, 0, 0, 1),
        })

        local FooterBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = FooterBackground,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, Info.Resizable and (FooterHeight + 4) or 6),
            Parent = FooterBar,
        })

        local FooterInfoLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            TextTransparency = 0.5,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = FooterBar,
        })

        local function RefreshFooterInfo()
            FooterInfoLabel.Text = string.format(
                "#%s • %d, %d, %d",
                ColorPicker.Value:ToHex(),
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255)
            )
        end
        RefreshFooterInfo()

        if typeof(ColorPicker.Title) == "string" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 8),
                Text = ColorPicker.Title,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ContentHolder,
            })
        end

        local ColorHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, MapSize),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            Parent = ColorHolder,
        })

        --// Sat Map
        local SatVipMap = New("ImageButton", {
            BackgroundColor3 = ColorPicker.Value,
            Image = CustomImageManager.GetAsset("SaturationMap"),
            Size = UDim2.fromOffset(MapSize, MapSize),
            Parent = ColorHolder,
        })

        local SatVibCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            Size = UDim2.fromOffset(6, 6),
            Parent = SatVipMap,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = SatVibCursor,
        })
        New("UIStroke", {
            Color = "DarkColor",
            Parent = SatVibCursor,
        })

        --// Hue
        local HueSelector = New("TextButton", {
            Size = UDim2.fromOffset(BarWidth, MapSize),
            Text = "",
            Parent = ColorHolder,
        })
        New("UIGradient", {
            Color = ColorSequence.new(HueSequenceTable),
            Rotation = 90,
            Parent = HueSelector,
        })

        local HueCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            BorderColor3 = "DarkColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0.5, ColorPicker.Hue),
            Size = UDim2.new(1, 2, 0, 1),
            Parent = HueSelector,
        })

        --// Alpha
        local TransparencySelector, TransparencyColor, TransparencyCursor
        if Info.Transparency then
            TransparencySelector = New("ImageButton", {
                Image = CustomImageManager.GetAsset("TransparencyTexture"),
                ScaleType = Enum.ScaleType.Tile,
                Size = UDim2.fromOffset(BarWidth, MapSize),
                TileSize = UDim2.fromOffset(8, 8),
                Parent = ColorHolder,
            })

            TransparencyColor = New("Frame", {
                BackgroundColor3 = ColorPicker.Value,
                Size = UDim2.fromScale(1, 1),
                Parent = TransparencySelector,
            })
            New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = TransparencyColor,
            })

            TransparencyCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "WhiteColor",
                BorderColor3 = "DarkColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0.5, ColorPicker.Transparency),
                Size = UDim2.new(1, 2, 0, 1),
                Parent = TransparencySelector,
            })
        end

        --// Resizing \\--
        local ResizeGrabber
        if Info.Resizable then
            local BaseMapSize = 200
            local BaseBarWidth = BarWidth
            local BasePadding = 6
            local MinMapSize = 140

            ColorPicker.MapWidth = MapSize
            ColorPicker.MapHeight = MapSize

            local function GetBarWidth(MapWidth)
                return math.clamp(math.floor((MapWidth / BaseMapSize) * BaseBarWidth + 0.5), 12, 24)
            end

            local function GetContentWidth(MapWidth)
                local CurrentBarWidth = GetBarWidth(MapWidth)
                local Width = MapWidth + CurrentBarWidth + BasePadding
                if Info.Transparency then
                    Width += (CurrentBarWidth + BasePadding)
                end

                return Width + 12
            end

            local FixedVerticalOverhead = 6 + 6 + 8 + 20 + 8 + 20 + FooterHeight
            if typeof(ColorPicker.Title) == "string" then
                FixedVerticalOverhead += 8 + 8
            end

            local function ClampToViewport(NewWidth, NewHeight)
                local Camera = workspace.CurrentCamera
                if not Camera then
                    return NewWidth, NewHeight
                end

                local ViewportSize = Camera.ViewportSize
                local ScreenMargin = 12

                local MaxWidth = ViewportSize.X - ColorMenu.Menu.AbsolutePosition.X - ScreenMargin
                local MaxHeight = ViewportSize.Y - ColorMenu.Menu.AbsolutePosition.Y - ScreenMargin - FixedVerticalOverhead

                while NewWidth > MinMapSize and GetContentWidth(NewWidth) > MaxWidth do
                    NewWidth -= 4
                end

                if NewHeight > MaxHeight then
                    NewHeight = math.max(MinMapSize, math.floor(MaxHeight))
                end

                return NewWidth, NewHeight
            end

            local function UpdateColorMenuSize(NewWidth, NewHeight)
                NewWidth = math.max(MinMapSize, math.floor(NewWidth + 0.5))
                NewHeight = math.max(MinMapSize, math.floor(NewHeight + 0.5))
                NewWidth, NewHeight = ClampToViewport(NewWidth, NewHeight)

                if NewWidth == ColorPicker.MapWidth and NewHeight == ColorPicker.MapHeight then
                    return
                end

                local CurrentBarWidth = GetBarWidth(NewWidth)
                local CursorSize = math.clamp(math.floor((math.min(NewWidth, NewHeight) / BaseMapSize) * 6 + 0.5), 4, 10)

                ColorHolder.Size = UDim2.new(1, 0, 0, NewHeight)
                SatVipMap.Size = UDim2.fromOffset(NewWidth, NewHeight)
                SatVibCursor.Size = UDim2.fromOffset(CursorSize, CursorSize)
                HueSelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)

                if TransparencySelector then
                    TransparencySelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)
                end

                ColorPicker.MapWidth = NewWidth
                ColorPicker.MapHeight = NewHeight
                ColorMenu:SetSize(UDim2.new(0, GetContentWidth(NewWidth), 0, 0))
            end

            ResizeGrabber = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -Library.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = FooterBackground,
            })
            Library:CreateIcon(ResizeIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = ResizeGrabber,
            })

            table.insert(ColorPicker.Connections, ResizeGrabber.InputBegan:Connect(function(Input: InputObject)
                Library.CantDragForced = true
                local StartMouse = Vector2.new(Mouse.X, Mouse.Y)
                local StartWidth = ColorPicker.MapWidth
                local StartHeight = ColorPicker.MapHeight

                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Scale = math.max(Library.DPIScale, 0.01)
                    local Delta = (Vector2.new(Mouse.X, Mouse.Y) - StartMouse) / Scale
                    UpdateColorMenuSize(StartWidth + Delta.X, StartHeight + Delta.Y)

                    RunService.RenderStepped:Wait()
                end

                Library.CantDragForced = false
            end))
        end

        local InfoHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = InfoHolder,
        })

        local HueBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "#??????",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local HueBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = HueBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HueBox,
            })
        )

        local RgbBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "?, ?, ?",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local RgbBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = RgbBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RgbBox,
            })
        )

        --// Context Menu \\--
        local ContextMenu
        ContextMenu = Library:AddContextMenu(Holder, UDim2.fromOffset(93, 0), function()
            return { Holder.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            ColorPickerCorner.TopLeftRadius = Half
            ColorPickerCorner.BottomLeftRadius = Half
            ColorPickerCorner.TopRightRadius = Active and Zero or Half
            ColorPickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = ContextMenu and ContextMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end
        end, false, "no_top_left")
        ColorPicker.ContextMenu = ContextMenu
        ContextMenu.List.Padding = UDim.new(0, 6)
        do
            local function CreateButton(Text, Func)
                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = Text,
                    TextSize = 14,
                    Parent = ContextMenu.Menu,
                })

                table.insert(ColorPicker.Connections, Button.MouseButton1Click:Connect(function()
                    Library:SafeCallback(Func)
                    ContextMenu:Close()
                end))

                table.insert(ColorPicker.Connections, Button.MouseEnter:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 0.7,
                    }):Play()
                end))

                table.insert(ColorPicker.Connections, Button.MouseLeave:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                    }):Play()
                end))
            end

            CreateButton("Copy color", function()
                Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }
            end)

            ColorPicker.SetValueRGB = function(...) end --// make luau lsp shut up
            CreateButton("Paste color", function()
                if not Library.CopiedColor then
                    return
                end

                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
            end)

            if setclipboard then
                CreateButton("Copy Hex", function()
                    setclipboard(tostring(ColorPicker.Value:ToHex()))
                end)

                CreateButton("Copy RGB", function()
                    setclipboard(table.concat({
                        math.floor(ColorPicker.Value.R * 255),
                        math.floor(ColorPicker.Value.G * 255),
                        math.floor(ColorPicker.Value.B * 255),
                    }, ", "))
                end)
            end
        end

        --// Copy/Paste Buttons \\--
        local ActionHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = ActionHolder,
        })

        local CopyColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Copy color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = CopyColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = CopyColorButton,
            })
        )

        local PasteColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Paste color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = PasteColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = PasteColorButton,
            })
        )

        local CopyColorOriginalText = CopyColorButton.Text
        local PasteColorOriginalText = PasteColorButton.Text
        local CopyColorResetId = 0
        local PasteColorResetId = 0

        table.insert(ColorPicker.Connections, CopyColorButton.MouseEnter:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseLeave:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseEnter:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseLeave:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseButton1Click:Connect(function()
            Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }

            CopyColorResetId += 1
            local ThisResetId = CopyColorResetId
            CopyColorButton.Text = "Copied color"

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= CopyColorResetId then
                    return
                end

                CopyColorButton.Text = CopyColorOriginalText
            end)
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseButton1Click:Connect(function()
            PasteColorResetId += 1
            local ThisResetId = PasteColorResetId

            if not Library.CopiedColor then
                PasteColorButton.Text = "Nothing to paste"
            else
                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
                PasteColorButton.Text = "Pasted color"
            end

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= PasteColorResetId then
                    return
                end

                PasteColorButton.Text = PasteColorOriginalText
            end)
        end))

        --// End \\--
        function ColorPicker:SetHSVFromRGB(Color)
            ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
        end

        function ColorPicker:Display()
            if Library.Unloaded then
                return
            end

            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib)

            SatVipMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1)
            if TransparencyColor then
                TransparencyColor.BackgroundColor3 = ColorPicker.Value
            end

            SatVibCursor.Position = UDim2.fromScale(ColorPicker.Sat, 1 - ColorPicker.Vib)
            HueCursor.Position = UDim2.fromScale(0.5, ColorPicker.Hue)
            if TransparencyCursor then
                TransparencyCursor.Position = UDim2.fromScale(0.5, ColorPicker.Transparency)
            end

            HueBox.Text = "#" .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255),
            }, ", ")

            RefreshFooterInfo()
        end

        local function ApplyHolderVisual(Disabled: boolean)
            Holder.Active = not Disabled
            HolderStroke.Transparency = Disabled and 0.5 or 0
            Holder.BackgroundTransparency = Disabled and 0.5 or 0

            if Disabled then
                Holder.BackgroundColor3 = ColorPicker.Value:Lerp(Library.Scheme.BackgroundColor, 0.5)
                HolderTransparency.ImageTransparency = math.clamp((1 - ColorPicker.Transparency) + 0.5, 0, 1)
            else
                Holder.BackgroundColor3 = ColorPicker.Value
                HolderStroke.Color = Library:GetDarkerColor(ColorPicker.Value)
                HolderTransparency.ImageTransparency = (1 - ColorPicker.Transparency)
            end
        end

        function ColorPicker:RunChanged()
            if ParentObj.Disabled then
                return
            end

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value)
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value)
        end

        function ColorPicker:Update()
            ColorPicker:Display()

            local Disabled = ParentObj.Disabled == true
            ApplyHolderVisual(Disabled)

            if Disabled then
                if ColorMenu.Active then
                    ColorMenu:Close()
                end

                if ContextMenu.Active then
                    ContextMenu:Close()
                end
            end

            ColorPicker:RunChanged()
        end

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func
        end

        function ColorPicker:SetValue(HSV, Transparency)
            if typeof(HSV) == "Color3" then
                ColorPicker:SetValueRGB(HSV, Transparency)
                return
            end

            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3])
            if Info.Transparency then
                if Transparency ~= nil then
                    ColorPicker.Transparency = math.clamp(tonumber(Transparency) or 0, 0, 1)
                end
            else
                ColorPicker.Transparency = 0
            end
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        function ColorPicker:SetValueRGB(Color, Transparency)
            if Info.Transparency then
                if Transparency ~= nil then
                    ColorPicker.Transparency = math.clamp(tonumber(Transparency) or 0, 0, 1)
                end
            else
                ColorPicker.Transparency = 0
            end
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        table.insert(ColorPicker.Connections, Holder.MouseButton1Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ColorMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, Holder.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ContextMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, SatVipMap.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local SizeX = SatVipMap.AbsoluteSize.X
                local SizeY = SatVipMap.AbsoluteSize.Y
                if SizeX > 0 and SizeY > 0 then
                    local MinX = SatVipMap.AbsolutePosition.X
                    local LocationX = math.clamp(Mouse.X, MinX, MinX + SizeX)

                    local MinY = SatVipMap.AbsolutePosition.Y
                    local LocationY = math.clamp(Mouse.Y, MinY, MinY + SizeY)

                    local OldSat = ColorPicker.Sat
                    local OldVib = ColorPicker.Vib
                    ColorPicker.Sat = (LocationX - MinX) / SizeX
                    ColorPicker.Vib = 1 - ((LocationY - MinY) / SizeY)

                    if ColorPicker.Sat ~= OldSat or ColorPicker.Vib ~= OldVib then
                        ColorPicker:Update()
                    end
                end

                RunService.RenderStepped:Wait()
            end
        end))

        table.insert(ColorPicker.Connections, HueSelector.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local SizeY = HueSelector.AbsoluteSize.Y
                if SizeY > 0 then
                    local Min = HueSelector.AbsolutePosition.Y
                    local Location = math.clamp(Mouse.Y, Min, Min + SizeY)

                    local OldHue = ColorPicker.Hue
                    ColorPicker.Hue = (Location - Min) / SizeY

                    if ColorPicker.Hue ~= OldHue then
                        ColorPicker:Update()
                    end
                end

                RunService.RenderStepped:Wait()
            end
        end))

        if TransparencySelector then
            table.insert(ColorPicker.Connections, TransparencySelector.InputBegan:Connect(function(Input: InputObject)
                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local SizeY = TransparencySelector.AbsoluteSize.Y
                    if SizeY > 0 then
                        local Min = TransparencySelector.AbsolutePosition.Y
                        local Location = math.clamp(Mouse.Y, Min, Min + SizeY)

                        local OldTransparency = ColorPicker.Transparency
                        ColorPicker.Transparency = (Location - Min) / SizeY

                        if ColorPicker.Transparency ~= OldTransparency then
                            ColorPicker:Update()
                        end
                    end

                    RunService.RenderStepped:Wait()
                end
            end))
        end

        table.insert(ColorPicker.Connections, HueBox.FocusLost:Connect(function()
            local Success, Color = pcall(Color3.fromHex, HueBox.Text)
            if Success and typeof(Color) == "Color3" then
                ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
            end

            ColorPicker:Update()
        end))

        table.insert(ColorPicker.Connections, RgbBox.FocusLost:Connect(function()
            local R, G, B = RgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
            if R and G and B then
                ColorPicker:SetHSVFromRGB(Color3.fromRGB(
                    math.clamp(tonumber(R) or 0, 0, 255),
                    math.clamp(tonumber(G) or 0, 0, 255),
                    math.clamp(tonumber(B) or 0, 0, 255)
                ))
            end

            ColorPicker:Update()
        end))

        for _, BoxPair in {
            { HueBox, HueBoxStroke },
            { RgbBox, RgbBoxStroke }
        } do
            local TextBoxInstance, Stroke = BoxPair[1], BoxPair[2]

            table.insert(ColorPicker.Connections, TextBoxInstance.Focused:Connect(function()
                Library.Registry[Stroke].Color = "AccentColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(ColorPicker.Connections, TextBoxInstance.FocusLost:Connect(function()
                Library.Registry[Stroke].Color = "OutlineColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        ColorPicker:Update()

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, ColorPicker)

        ColorPicker.Default = ColorPicker.Value

        function ColorPicker:Destroy()
            ColorPicker.Destroyed = true

            if ColorPicker.Connections then
                for _, Connection in ColorPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if ColorMenu then
                ColorMenu:Destroy()
            end

            if ResizeGrabber then
                ResizeGrabber:Destroy()
            end

            if ContextMenu then
                ContextMenu:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, ColorPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil
        end

        Options[Idx] = ColorPicker

        return self
    end

    function Funcs:AddSettings(Info)
        if self.Destroyed then return nil end

        local ParentObj = self
        if ParentObj.Settings and not ParentObj.Settings.Destroyed then
            return ParentObj.Settings
        end

        Info = Library:Validate(Info, Templates.Settings)

        local Settings = {
            Connections = {},
            Destroyed = false,

            Elements = {},
            DependencyBoxes = {},

            Width = Info.Width,

            Type = "Settings",
            Parent = ParentObj,
        }

        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"
        local IsForContainer = ParentObj.Type == "Input" or ParentObj.Type == "Dropdown"
        local ParentContainer = IsForContainer and ParentObj.Container or nil

        local Gear = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(20, 20),
            Text = "",
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 0.25,
            Parent = Gear,
        })

        local GearCorner = RegisterSpecificCorner(New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Gear,
        }))

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 4),
            PaddingRight = UDim.new(0, 4),
            PaddingTop = UDim.new(0, 4),
            Parent = Gear,
        })

        local Icon = Library:CreateIcon(SettingsIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.45,
            Size = UDim2.fromScale(1, 1),
            Parent = Gear,
        })

        if IsForButton then
            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.None,
                Parent = Gear,
            })

            Gear.LayoutOrder = ParentObj.Base.LayoutOrder + 1
            Gear.Size = UDim2.new(0, 26, 1, 0)
            Gear.Parent = ParentObj.Base.Parent
        elseif IsForContainer then
            local Height = ParentContainer.Size.Y.Offset
            Gear.Size = UDim2.fromOffset(Height, Height)
            if ParentObj.Row then
                Gear.AnchorPoint = Vector2.new(1, 0.5)
                Gear.Position = UDim2.fromScale(1, 0.5)
                Gear.ZIndex = 3
                Gear.Parent = ParentObj.Row
            else
                ParentContainer.Size = UDim2.new(1, -(Height + 6), 0, Height)
                Gear.AnchorPoint = Vector2.new(1, 1)
                Gear.Position = UDim2.fromScale(1, 1)
                Gear.Parent = ParentObj.Holder
            end
        else
            Gear.Size = UDim2.fromOffset(20, 20)
            Gear.Parent = ParentObj.TextLabel
        end

        local function GetMenuSize()
            if typeof(Settings.Width) == "number" then
                return UDim2.fromOffset(Settings.Width, 0)
            end

            if not Library.WindowContainer then
                return UDim2.fromOffset(200, 0)
            end

            local Width = (Library.WindowContainer.AbsoluteSize.X / Library.DPIScale - 12) / 2 - 7
            return UDim2.fromOffset(math.floor(Width), 0)
        end

        local SettingsMenu; SettingsMenu = Library:AddContextMenu(Gear, GetMenuSize, function()
            return { 0.5, Gear.AbsoluteSize.Y + 1.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            GearCorner.TopLeftRadius = Half
            GearCorner.TopRightRadius = Half
            GearCorner.BottomRightRadius = Active and Zero or Half
            GearCorner.BottomLeftRadius = Active and Zero or Half

            local MenuCorner = SettingsMenu and SettingsMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end

            if ParentObj.Disabled then
                return
            end

            SetIconProperties(Icon, { ImageTransparency = Active and 0 or 0.5 })
        end, false, "no_top_left")
        Settings.Menu = SettingsMenu

        local Container = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = SettingsMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = Container,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 7),
            PaddingLeft = UDim.new(0, 7),
            PaddingRight = UDim.new(0, 7),
            PaddingTop = UDim.new(0, 7),
            Parent = Container,
        })

        Settings.Holder = Container
        Settings.Container = Container
        Settings.Gear = Gear

        function Settings:Resize() end

        function Settings:SetWidth(Width: number?)
            if Width ~= nil then
                assert(typeof(Width) == "number", "Width must be a number or nil")
                assert(Width >= 0, "Width must be higher than 0")
            end

            Settings.Width = Width
            SettingsMenu:SetSize(GetMenuSize)
        end

        function Settings:Open()
            if ParentObj.Disabled then
                return
            end

            SettingsMenu:Open()
        end

        function Settings:Close()
            if not SettingsMenu.Active then
                return
            end

            CloseMenus(SettingsMenu)

            SettingsMenu:Close()
        end

        function Settings:Toggle()
            if SettingsMenu.Active then
                Settings:Close()
            else
                Settings:Open()
            end
        end

        function Settings:Update()
            local Disabled = ParentObj.Disabled == true

            Gear.Active = not Disabled
            Gear.BackgroundColor3 = Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Gear].BackgroundColor3 = Disabled and "BackgroundColor" or "MainColor"
            SetIconProperties(Icon, { ImageTransparency = Disabled and 0.8 or (SettingsMenu.Active and 0 or 0.5) })

            if Disabled then
                Settings:Close()
            end
        end

        table.insert(Settings.Connections, Gear.MouseButton1Click:Connect(function()
            Settings:Toggle()
        end))

        table.insert(Settings.Connections, Gear.MouseEnter:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenIcon(Icon, { ImageTransparency = 0 })
        end))

        table.insert(Settings.Connections, Gear.MouseLeave:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenIcon(Icon, { ImageTransparency = SettingsMenu.Active and 0 or 0.5 })
        end))

        setmetatable(Settings, BaseGroupbox)

        function Settings:Destroy()
            Settings.Destroyed = true

            for _, Connection in Settings.Connections do
                Connection:Disconnect()
            end

            for Index = #Settings.Elements, 1, -1 do
                local Element = Settings.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end

            for Index = #Settings.DependencyBoxes, 1, -1 do
                local SubDepbox = Settings.DependencyBoxes[Index]
                if SubDepbox and SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            SettingsMenu:Destroy()

            UnregisterCorner(GearCorner)

            if ParentObj.Settings == Settings then
                ParentObj.Settings = nil
            end

            if ParentObj.FitDropdown then
                ParentObj:FitDropdown()
            elseif ParentContainer and ParentContainer.Parent then
                ParentContainer.Size = UDim2.new(1, 0, 0, ParentContainer.Size.Y.Offset)
            end

            if Gear then
                Gear:Destroy()
            end

            if ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, Settings)
                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end
        end

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, Settings)
        ParentObj.Settings = Settings

        if ParentObj.FitDropdown then
            ParentObj:FitDropdown()
        end

        Settings:Update()

        return Settings
    end

    BaseAddons.__index = Funcs
    BaseAddons.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

do
    local Funcs = {}

    function Funcs:AddDivider(...)
        if self.Destroyed then return nil end

        local Params = select(1, ...)
        local Text
        local MarginTop = 0
        local MarginBottom = 0

        if typeof(Params) == "table" then
            Text = Params.Text
            MarginTop = Params.MarginTop or Params.Margin or 0
            MarginBottom = Params.MarginBottom or Params.Margin or 0
        elseif typeof(Params) == "string" then
            Text = Params
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local BaseHeight = if Text and Text ~= "" then 16 else 8
        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, BaseHeight + MarginTop + MarginBottom),
            Parent = Container,
        })

        local InnerHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingTop = UDim.new(0, MarginTop),
            PaddingBottom = UDim.new(0, MarginBottom),
            Parent = Holder,
        })

        if Text and Text ~= "" then
            local TextLabel = New("TextLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(0, 1),
                Text = Text,
                TextColor3 = "MutedFontColor",
                TextSize = 11,
                TextTransparency = 0.15,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = InnerHolder,
            })

            local X, _ = Library:GetTextBounds(Text, TextLabel.FontFace, TextLabel.TextSize, 260)
            local SizeX = X // 2 + 10

            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "InlineColor",
                BackgroundTransparency = 0.3,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 1),
                Parent = InnerHolder,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "InlineColor",
                BackgroundTransparency = 0.3,
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 1),
                Parent = InnerHolder,
            })
        else
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "InlineColor",
                BackgroundTransparency = 0.3,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 1),
                Parent = InnerHolder,
            })
        end

        Groupbox:Resize()

        local Divider = {
            Connections = {},
            Destroyed = false,

            Holder = Holder,
            Text = Text,
            MarginTop = MarginTop,
            MarginBottom = MarginBottom,
            Type = "Divider",

            Parent = Groupbox,
        }

        function Divider:SetVisible(Value)
            Holder.Visible = Value == true
            Groupbox:Resize()
        end

        function Divider:Destroy()
            Divider.Destroyed = true

            if Divider.Connections then
                for _, Connection in Divider.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Divider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
        end

        table.insert(Groupbox.Elements, Divider)
        return Divider
    end

    function Funcs:AddLabel(...)
        if self.Destroyed then return nil end

        local Data = {}
        local Addons = {}

        local First = select(1, ...)
        local Second = select(2, ...)

        if typeof(First) == "table" or typeof(Second) == "table" then
            local Params = typeof(First) == "table" and First or Second

            Data.Text = Params.Text or ""
            Data.DoesWrap = Params.DoesWrap or false
            Data.Size = Params.Size or 13
            Data.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
            Data.Idx = if typeof(Second) == "table" then First else Params.Idx
        else
            Data.Text = First or ""
            Data.DoesWrap = Second or false
            Data.Size = 13
            Data.Visible = true
            Data.Idx = select(3, ...) or nil
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Label = {
            Connections = {},
            Destroyed = false,

            Text = Data.Text,
            DoesWrap = Data.DoesWrap,

            Addons = Addons,

            Visible = Data.Visible,
            Type = "Label",

            Parent = Groupbox,
        }

        local TextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = Label.Text,
            TextSize = Data.Size,
            TextWrapped = Label.DoesWrap,
            TextXAlignment = Groupbox.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            Visible = Label.Visible,
            Parent = Container,
        })

        function Label:Display()
            if not Label.DoesWrap then
                return
            end

            local Width = TextLabel.AbsoluteSize.X / Library.DPIScale
            if Width <= 0 then return end

            local _, Y = Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, Width)
            TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)
        end

        function Label:SetVisible(Visible: boolean)
            Label.Visible = Visible

            TextLabel.Visible = Label.Visible
            Groupbox:Resize()
        end

        function Label:SetText(Text: string)
            if Label.Text == Text then
                return
            end
            Label.Text = Text
            TextLabel.Text = Text

            if Label.DoesWrap then
                local PrevHeight = TextLabel.Size.Y.Offset
                Label:Display()
                if TextLabel.Size.Y.Offset ~= PrevHeight then
                    Groupbox:Resize()
                end
            end
        end

        if Label.DoesWrap then
            Label:Display()

            local LastX = TextLabel.AbsoluteSize.X
            table.insert(Label.Connections, TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                local CurX = TextLabel.AbsoluteSize.X
                if math.abs(CurX - LastX) < 0.5 then
                    return
                end
                LastX = CurX

                local PrevHeight = TextLabel.Size.Y.Offset
                Label:Display()
                if TextLabel.Size.Y.Offset ~= PrevHeight then
                    Groupbox:Resize()
                end
            end))
        else
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = TextLabel,
            })
        end

        Groupbox:Resize()

        Label.TextLabel = TextLabel
        Label.Container = Container
        if not Data.DoesWrap then
            setmetatable(Label, BaseAddons)
        end

        Label.Holder = TextLabel
        table.insert(Groupbox.Elements, Label)

        if Data.Idx then
            Labels[Data.Idx] = Label
        else
            table.insert(Labels, Label)
        end

        function Label:Destroy()
            Label.Destroyed = true

            if Label.Connections then
                for _, Connection in Label.Connections do
                    Connection:Disconnect()
                end
            end

            if Label.Addons then
                for Index = #Label.Addons, 1, -1 do
                    local Addon = table.remove(Label.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if TextLabel then
                TextLabel:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Label)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()

            if Data.Idx then
                Labels[Data.Idx] = nil
            else
                local LblIdx = table.find(Labels, Label)

                if LblIdx then
                    table.remove(Labels, LblIdx)
                end
            end
        end

        return Label
    end

    function Funcs:AddButton(...)
        if self.Destroyed then return nil end

        local function GetInfo(...)
            local Info = {}

            local First = select(1, ...)
            local Second = select(2, ...)

            if typeof(First) == "table" or typeof(Second) == "table" then
                local Params = typeof(First) == "table" and First or Second

                Info.Text = Params.Text or ""
                Info.Func = Params.Func or Params.Callback or function() end
                Info.DoubleClick = Params.DoubleClick
                Info.Icon = Params.Icon or Params.IconName

                Info.Tooltip = Params.Tooltip
                Info.DisabledTooltip = Params.DisabledTooltip

                Info.Risky = Params.Risky or false
                Info.Disabled = Params.Disabled or false
                Info.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
                Info.Idx = if typeof(Second) == "table" then First else Params.Idx
            else
                Info.Text = First or ""
                Info.Func = Second or function() end
                Info.DoubleClick = false
                Info.Icon = nil

                Info.Tooltip = nil
                Info.DisabledTooltip = nil

                Info.Risky = false
                Info.Disabled = false
                Info.Visible = true
                Info.Idx = select(3, ...) or nil
            end

            return Info
        end
        local Info = GetInfo(...)

        local Groupbox = self
        local Container = Groupbox.Container

        local Button = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Func = Info.Func,
            DoubleClick = Info.DoubleClick,
            Icon = Info.Icon,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Locked = false,

            Base = nil,
            Stroke = nil,
            Content = nil,
            Label = nil,
            IconImage = nil,

            Addons = {},

            Tween = nil,
            Type = "Button",

            Parent = Groupbox,
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 28),
            Parent = Container,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = Holder,
        })

        local function ApplyButtonIcon(Button, IconName)
            local Content = Button.Content
            if not Content then
                return
            end

            local ParsedIcon = Library:GetCustomIcon(IconName)
            if ParsedIcon then
                Button.IconImage = if Button.IconImage then Library:ApplyIcon(Button.IconImage, ParsedIcon) else Library:CreateIcon(ParsedIcon, {
                    LayoutOrder = 0,
                    Size = UDim2.fromOffset(13, 13),
                    Parent = Content,
                })

                Button.IconImage.Visible = true
                SetIconProperties(Button.IconImage, {
                    ImageColor3 = if Button.Risky then "RedColor" elseif ParsedIcon.Custom then "WhiteColor" else "FontColor",
                    ImageTransparency = Button.Disabled and 0.58 or 0.18,
                })
            elseif Button.IconImage then
                Button.IconImage.Visible = false
            end
        end

        local function CreateButton(Button)
            local Base = New("TextButton", {
                Active = not Button.Disabled,
                BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor",
                LayoutOrder = Button.Type == "SubButton" and 2 or 0,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                Visible = Button.Visible,
                Parent = Holder,
            })
            New("UIGradient", {
                Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(234, 236, 242)),
                Rotation = 90,
                Parent = Base,
            })

            local Stroke = New("UIStroke", {
                Color = if Button.Risky then "RedColor" else "OutlineColor",
                Transparency = if Button.Disabled then 0.55 elseif Button.Risky then 0.62 else 0.18,
                Parent = Base,
            })

            Button.Corner = RegisterCorner(New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Base,
            }), true)
            Button.Scale = New("UIScale", {
                Parent = Base,
            })

            local Content = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(0, 16),
                Parent = Base,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = Content,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 10),
                Parent = Content,
            })

            Button.Content = Content
            Button.Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                LayoutOrder = 1,
                Size = UDim2.fromOffset(0, 16),
                Text = Button.Text,
                TextSize = 12,
                TextTransparency = Button.Disabled and 0.58 or 0.08,
                Parent = Content,
            })

            if Button.Risky then
                Button.Label.TextColor3 = Library.Scheme.RedColor
                Library.Registry[Button.Label].TextColor3 = "RedColor"
            end

            ApplyButtonIcon(Button, Button.Icon)

            return Base, Stroke
        end

        local function InitEvents(Button)
            --// Hover lifts the fill and edge a step; press dips the scale
            local function SetHovered(Hovered: boolean)
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Label, Library.HoverTweenInfo, {
                    TextTransparency = Hovered and 0 or 0.08,
                })
                Button.Tween:Play()

                local HoverBg = if Button.Risky
                    then Library.Scheme.MainColor:Lerp(Library.Scheme.DestructiveColor, 0.16)
                    else GetSchemeValue("HoverColor")
                local RestStroke = if Button.Risky then Library.Scheme.RedColor else Library.Scheme.OutlineColor
                local HoverStroke = if Button.Risky then Library.Scheme.RedColor else Library:GetLighterColor(Library.Scheme.OutlineColor)

                TweenService:Create(Button.Base, Library.HoverTweenInfo, {
                    BackgroundColor3 = Hovered and HoverBg or Library.Scheme.MainColor,
                }):Play()
                TweenService:Create(Button.Stroke, Library.HoverTweenInfo, {
                    Color = Hovered and HoverStroke or RestStroke,
                    Transparency = if Button.Risky then (Hovered and 0.25 or 0.62) else (Hovered and 0.05 or 0.18),
                }):Play()

                if Button.IconImage and Button.IconImage.Visible then
                    TweenService:Create(Button.IconImage, Library.HoverTweenInfo, {
                        ImageTransparency = Hovered and 0 or 0.18,
                    }):Play()
                end
            end

            local Interaction = BindInteraction(Button.Base, {
                Scale = Button.Scale,
                PressScale = 0.97,
                Enabled = function()
                    return not (Button.Disabled or Button.Locked)
                end,
                OnHover = SetHovered,
            })
            table.insert(Button.Connections, Interaction)

            table.insert(Button.Connections, Button.Base.MouseButton1Click:Connect(function()
                if Button.Disabled or Button.Locked then
                    return
                end

                if Button.DoubleClick then
                    Button.Locked = true

                    local IconWasVisible = false
                    if Button.IconImage then
                        IconWasVisible = Button.IconImage.Visible
                        Button.IconImage.Visible = false
                    end

                    Button.Label.Text = "Are you sure?"
                    Button.Label.Visible = true
                    Button.Label.TextColor3 = Library.Scheme.AccentColor
                    Library.Registry[Button.Label].TextColor3 = "AccentColor"

                    local Clicked = WaitForEvent(Button.Base.MouseButton1Click, 0.5)

                    Button.Label.Text = Button.Text
                    Button.Label.Visible = Button.Text ~= ""
                    Button.Label.TextColor3 = Button.Risky and Library.Scheme.RedColor or Library.Scheme.FontColor
                    Library.Registry[Button.Label].TextColor3 = Button.Risky and "RedColor" or "FontColor"

                    if Button.IconImage then
                        Button.IconImage.Visible = IconWasVisible
                    end

                    if Clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    RunService.RenderStepped:Wait()
                    Button.Locked = false
                    return
                end

                Library:SafeCallback(Button.Func)
            end))
        end

        Button.Base, Button.Stroke = CreateButton(Button)
        InitEvents(Button)

        function Button:AddButton(...)
            local Info = GetInfo(...)

            local SubButton = {
                Connections = {},
                Destroyed = false,

                Text = Info.Text,
                Func = Info.Func,
                DoubleClick = Info.DoubleClick,
                Icon = Info.Icon,

                Tooltip = Info.Tooltip,
                DisabledTooltip = Info.DisabledTooltip,
                TooltipTable = nil,

                Risky = Info.Risky,
                Disabled = Info.Disabled,
                Visible = Info.Visible,
                Locked = false,

                Base = nil,
                Stroke = nil,
                Content = nil,
                Label = nil,
                IconImage = nil,

                Addons = {},

                Tween = nil,
                Type = "SubButton",
            }

            Button.SubButton = SubButton
            SubButton.Base, SubButton.Stroke = CreateButton(SubButton)
            InitEvents(SubButton)

            function SubButton:UpdateColors()
                if Library.Unloaded then
                    return
                end

                StopTween(SubButton.Tween)

                SubButton.Base.BackgroundColor3 = SubButton.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
                SubButton.Label.TextTransparency = SubButton.Disabled and 0.58 or 0.08
                SubButton.Stroke.Transparency = if SubButton.Disabled then 0.55 elseif SubButton.Risky then 0.62 else 0.18

                if SubButton.IconImage and SubButton.IconImage.Visible then
                    SetIconProperties(SubButton.IconImage, { ImageTransparency = SubButton.Disabled and 0.58 or 0.18 })
                end

                Library.Registry[SubButton.Base].BackgroundColor3 = SubButton.Disabled and "BackgroundColor"
                    or "MainColor"
            end

            function SubButton:SetDisabled(Disabled: boolean)
                SubButton.Disabled = Disabled

                if SubButton.TooltipTable then
                    SubButton.TooltipTable.Disabled = SubButton.Disabled
                end

                SubButton.Base.Active = not SubButton.Disabled
                SubButton:UpdateColors()
                Library:UpdateAddons(SubButton)
            end

            function SubButton:SetVisible(Visible: boolean)
                SubButton.Visible = Visible

                SubButton.Base.Visible = SubButton.Visible
                Groupbox:Resize()
            end

            function SubButton:SetText(Text: string)
                SubButton.Text = Text
                SubButton.Label.Text = Text
                SubButton.Label.Visible = Text ~= ""
            end

            function SubButton:SetIcon(Icon: string?)
                SubButton.Icon = Icon
                ApplyButtonIcon(SubButton, Icon)
            end

            if typeof(SubButton.Tooltip) == "string" or typeof(SubButton.DisabledTooltip) == "string" then
                SubButton.TooltipTable =
                    Library:AddTooltip(SubButton.Tooltip, SubButton.DisabledTooltip, SubButton.Base)
                SubButton.TooltipTable.Disabled = SubButton.Disabled
            end

            SubButton:UpdateColors()

            if Info.Idx then
                Buttons[Info.Idx] = SubButton
            else
                table.insert(Buttons, SubButton)
            end

            SubButton.AddKeyPicker = BaseAddons.__index.AddKeyPicker
            SubButton.AddSettings = BaseAddons.__index.AddSettings

            function SubButton:Destroy()
                SubButton.Destroyed = true

                if SubButton.Connections then
                    for _, Connection in SubButton.Connections do
                        Connection:Disconnect()
                    end
                end

                if SubButton.Addons then
                    for Index = #SubButton.Addons, 1, -1 do
                        local Addon = table.remove(SubButton.Addons, Index)
                        if Addon and Addon.Destroy then
                            Addon:Destroy()
                        end
                    end
                end

                if SubButton.TooltipTable then
                    SubButton.TooltipTable:Destroy()
                end

                if SubButton.Tween then
                    SubButton.Tween:Destroy()
                end

                if SubButton.Base then
                    SubButton.Base:Destroy()
                end

                if Info.Idx then
                    Buttons[Info.Idx] = nil
                else
                    local BIdx = table.find(Buttons, SubButton)

                    if BIdx then
                        table.remove(Buttons, BIdx)
                    end
                end
            end

            return SubButton
        end

        function Button:UpdateColors()
            if Library.Unloaded then
                return
            end

            StopTween(Button.Tween)

            Button.Base.BackgroundColor3 = Button.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Button.Label.TextTransparency = Button.Disabled and 0.58 or 0.08
            Button.Stroke.Transparency = if Button.Disabled then 0.55 elseif Button.Risky then 0.62 else 0.18

            if Button.IconImage and Button.IconImage.Visible then
                SetIconProperties(Button.IconImage, { ImageTransparency = Button.Disabled and 0.58 or 0.18 })
            end

            Library.Registry[Button.Base].BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor"
        end

        function Button:SetDisabled(Disabled: boolean)
            Button.Disabled = Disabled

            if Button.TooltipTable then
                Button.TooltipTable.Disabled = Button.Disabled
            end

            Button.Base.Active = not Button.Disabled
            Button:UpdateColors()
            Library:UpdateAddons(Button)
        end

        function Button:SetVisible(Visible: boolean)
            Button.Visible = Visible

            Holder.Visible = Button.Visible
            Groupbox:Resize()
        end

        function Button:SetText(Text: string)
            Button.Text = Text
            Button.Label.Text = Text
            Button.Label.Visible = Text ~= ""
        end

        function Button:SetIcon(Icon: string?)
            Button.Icon = Icon
            ApplyButtonIcon(Button, Icon)
        end

        if typeof(Button.Tooltip) == "string" or typeof(Button.DisabledTooltip) == "string" then
            Button.TooltipTable = Library:AddTooltip(Button.Tooltip, Button.DisabledTooltip, Button.Base)
            Button.TooltipTable.Disabled = Button.Disabled
        end

        Button:UpdateColors()
        Groupbox:Resize()

        Button.Holder = Holder
        table.insert(Groupbox.Elements, Button)

        if Info.Idx then
            Buttons[Info.Idx] = Button
        else
            table.insert(Buttons, Button)
        end

        Button.AddKeyPicker = BaseAddons.__index.AddKeyPicker
        Button.AddSettings = BaseAddons.__index.AddSettings

        function Button:Destroy()
            Button.Destroyed = true

            if Button.Connections then
                for _, Connection in Button.Connections do
                    Connection:Disconnect()
                end
            end

            if Button.Addons then
                for Index = #Button.Addons, 1, -1 do
                    local Addon = table.remove(Button.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Button.TooltipTable then
                Button.TooltipTable:Destroy()
            end

            if Button.Tween then
                Button.Tween:Destroy()
            end

            if Button.SubButton then
                Button.SubButton:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Button)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()

            if Info.Idx then
                Buttons[Info.Idx] = nil
            else
                local BIdx = table.find(Buttons, Button)

                if BIdx then
                    table.remove(Buttons, BIdx)
                end
            end
        end

        return Button
    end

    --// Minimal inline status pill row matching BigFroot ("Quest   [• off]" / "[• fighting...]")
    function Funcs:AddStatusPill(LabelText: string, ValueText: string?, Active: boolean?)
        if self.Destroyed then return nil end
        local Row = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 22),
            Parent = self.Container,
        })
        New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "Font",
            Size = UDim2.new(0.5, 0, 1, 0),
            Text = tostring(LabelText or ""),
            TextColor3 = "FontColor",
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Row,
        })
        local Pill = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = if Active then Color3.fromRGB(27, 59, 43) else "MainColor",
            BorderSizePixel = 0,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(0, 20),
            Parent = Row,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Pill })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 9),
            Parent = Pill,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 5),
            Parent = Pill,
        })
        local Dot = New("Frame", {
            BackgroundColor3 = if Active then Color3.fromRGB(74, 222, 128) else "MutedFontColor",
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(5, 5),
            Parent = Pill,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Dot })
        local Txt = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Size = UDim2.fromScale(0, 1),
            Text = tostring(ValueText or (if Active then "on" else "off")),
            TextColor3 = if Active then Color3.fromRGB(74, 222, 128) else "MutedFontColor",
            TextSize = 11,
            Parent = Pill,
        })
        return {
            Row = Row,
            Set = function(_, NextText: string, IsActive: boolean?)
                local On = IsActive == true
                Txt.Text = tostring(NextText or (if On then "on" else "off"))
                Pill.BackgroundColor3 = if On then Color3.fromRGB(27, 59, 43) else GetSchemeValue("MainColor")
                Dot.BackgroundColor3 = if On then Color3.fromRGB(74, 222, 128) else GetSchemeValue("MutedFontColor")
                Txt.TextColor3 = if On then Color3.fromRGB(74, 222, 128) else GetSchemeValue("MutedFontColor")
            end,
        }
    end

    function Funcs:AddCheckbox(Idx, Info, RenderAsSwitch)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = if RenderAsSwitch then "Switch" else "Checkbox",
            Type = "Toggle",

            Parent = Groupbox,
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundColor3 = "HoverColor",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, if RenderAsSwitch then 28 else 24),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })
        local RowCorner = RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Button,
        }), true)

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "Font",
            Position = UDim2.fromOffset(if RenderAsSwitch then 4 else 26, 0),
            Size = UDim2.new(1, if RenderAsSwitch then -44 else -30, 1, 0),
            Text = Toggle.Text,
            TextSize = if RenderAsSwitch then 14 else 13,
            TextTransparency = 0,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Checkbox = New("Frame", {
            AnchorPoint = Vector2.new(if RenderAsSwitch then 1 else 0, 0.5),
            BackgroundColor3 = "ToggleOffColor",
            ClipsDescendants = RenderAsSwitch,
            Position = if RenderAsSwitch then UDim2.new(1, -4, 0.5, 0) else UDim2.new(0, 4, 0.5, 0),
            Size = if RenderAsSwitch then UDim2.fromOffset(30, 18) else UDim2.fromOffset(15, 15),
            Parent = Button,
        })
        local CheckboxCorner = New("UICorner", {
            CornerRadius = if RenderAsSwitch then UDim.new(1, 0) else UDim.new(0, math.min(4, Library.CornerRadius / 2)),
            Parent = Checkbox,
        })
        if not RenderAsSwitch then
            RegisterCorner(CheckboxCorner, true)
        end
        local CheckboxScale = New("UIScale", {
            Parent = Checkbox,
        })

        local CheckboxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Transparency = if RenderAsSwitch then 1 else 0.35,
            Parent = Checkbox,
        })

        New("UIGradient", {
            Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(224, 226, 232)),
            Rotation = 90,
            Parent = Checkbox,
        })

        local Checkmark = if not RenderAsSwitch then Library:CreateIcon(CheckIcon, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            ImageColor3 = "BackgroundColor",
            ImageTransparency = 1,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(10, 10),
            ZIndex = 2,
            Parent = Checkbox,
        }) else nil

        local Knob = if RenderAsSwitch then New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = "FontColor",
            BorderSizePixel = 0,
            Position = UDim2.new(0, 2, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            ZIndex = 2,
            Parent = Checkbox,
        }) else nil
        if Knob then
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Knob })
        end
        --// Subtle gleam sheen sweep & soft accent glow ring for crisp toggle feedback
        local SwitchGlow = if RenderAsSwitch then New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundColor3 = "AccentColor",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(1, -1, 0.5, 0),
            Size = UDim2.fromOffset(36, 24),
            ZIndex = 0,
            Parent = Button,
        }) else nil
        if SwitchGlow then
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = SwitchGlow })
        end
        local GleamBar = if RenderAsSwitch then New("Frame", {
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.62,
            BorderSizePixel = 0,
            Position = UDim2.new(-0.7, 0, -0.2, 0),
            Rotation = 22,
            Size = UDim2.new(0, 9, 1.4, 0),
            Visible = false,
            ZIndex = 1,
            Parent = Checkbox,
        }) else nil
        if GleamBar then
            New("UIGradient", {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.5, 0.2),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = GleamBar,
            })
        end
        local PreviousKnobValue

        local Interaction = BindInteraction(Button, {
            Scale = CheckboxScale,
            PressScale = 0.9,
            Enabled = function()
                return not Toggle.Disabled
            end,
            OnHover = function()
                (Toggle :: any):Display()
            end,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            local ActiveColorKey = if RenderAsSwitch then "ModuleAccentColor" else "AccentColor"
            local ActiveRgb = GetSchemeValue(ActiveColorKey)
            local Fill = Toggle.Value and ActiveColorKey or "ToggleOffColor"
            local Edge = Toggle.Value and ActiveColorKey or "OutlineColor"
            Library.Registry[Checkbox].BackgroundColor3 = Fill
            Library.Registry[CheckboxStroke].Color = Edge

            local Ink = GetContrastInk(ActiveRgb)

            if Knob then
                local KnobColor = if Toggle.Value then Library.Scheme.BackgroundColor else Library.Scheme.FontColor
                Knob.BackgroundTransparency = if Toggle.Disabled then 0.55 else 0
                if PreviousKnobValue ~= Toggle.Value then
                    local Target = UDim2.new(0, if Toggle.Value then 14 else 2, 0.5, 0)
                    if PreviousKnobValue == nil or Toggle.Disabled then
                        Knob.Position = Target
                        Knob.BackgroundColor3 = KnobColor
                    else
                        --// Split slide (Quint Out, no overshoot) from color (fast linear sync) so knob never flashes or lags
                        TweenService:Create(Knob, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                            Position = Target,
                        }):Play()
                        TweenService:Create(Knob, TweenInfo.new(0.09, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                            BackgroundColor3 = KnobColor,
                        }):Play()
                        if SwitchGlow then
                            if Toggle.Value then
                                SwitchGlow.BackgroundColor3 = GetSchemeValue("AccentColor")
                                SwitchGlow.BackgroundTransparency = 0.78
                                TweenService:Create(SwitchGlow, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                    BackgroundTransparency = 0.91,
                                }):Play()
                            else
                                TweenService:Create(SwitchGlow, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                    BackgroundTransparency = 1,
                                }):Play()
                            end
                        end
                        if GleamBar and Toggle.Value then
                            GleamBar.Position = UDim2.new(-0.7, 0, -0.2, 0)
                            GleamBar.Visible = true
                            local gt = TweenService:Create(GleamBar, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                Position = UDim2.new(1.35, 0, -0.2, 0),
                            })
                            gt.Completed:Once(function()
                                if GleamBar then GleamBar.Visible = false end
                            end)
                            gt:Play()
                        end
                    end
                    PreviousKnobValue = Toggle.Value
                else
                    Knob.BackgroundColor3 = KnobColor
                    if SwitchGlow then
                        SwitchGlow.BackgroundColor3 = GetSchemeValue("AccentColor")
                        SwitchGlow.BackgroundTransparency = if Toggle.Value and not Toggle.Disabled then 0.90 else 1
                    end
                end
            end

            if Checkmark then
                SetIconProperties(Checkmark, { ImageColor3 = Ink })
                if Toggle.Disabled then
                    SetIconProperties(Checkmark, { ImageTransparency = Toggle.Value and 0.45 or 1 })
                else
                    TweenIcon(Checkmark, { ImageTransparency = Toggle.Value and 0 or 1 })
                end
            end

            if Toggle.Disabled then
                Button.BackgroundTransparency = 1
                Label.TextTransparency = 0.56

                Checkbox.BackgroundColor3 = GetSchemeValue(Fill)
                Checkbox.BackgroundTransparency = 0.45
                CheckboxStroke.Color = GetSchemeValue(Edge)
                CheckboxStroke.Transparency = if RenderAsSwitch then 1 else 0.5

                return
            end

            local Hovering = Interaction.IsHovering()
            local RestTextAlpha = if Toggle.Risky then 0.12 else 0.06
            local HoverTextAlpha = 0

            TweenService:Create(Button, Library.HoverTweenInfo, {
                BackgroundTransparency = Hovering and 0.52 or 1,
            }):Play()
            TweenService:Create(Label, Library.HoverTweenInfo, {
                TextTransparency = if Toggle.Value then 0 elseif Hovering then HoverTextAlpha else RestTextAlpha,
            }):Play()
            TweenService:Create(Checkbox, TweenInfo.new(0.11, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                BackgroundColor3 = GetSchemeValue(Fill),
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(CheckboxStroke, Library.HoverTweenInfo, {
                Color = if not Toggle.Value and Hovering then Library:GetLighterColor(Library.Scheme.OutlineColor) else GetSchemeValue(Edge),
                Transparency = if RenderAsSwitch then 1 elseif Toggle.Value then 0.1 else 0.2,
            }):Play()
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            Groupbox:Resize()
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        function Toggle:NotifyToggleChange()
            if not RenderAsSwitch or Info.NotifyOnChange == false or Toggle.Destroyed or Library.Unloaded then
                return
            end
            if Toggle.ActiveNotification and not Toggle.ActiveNotification.Destroyed then
                Toggle.ActiveNotification:Destroy("replaced")
            end
            Toggle.ActiveNotification = Library:Notify({
                Title = Toggle.Text,
                Description = if Toggle.Value then "Enabled" else "Disabled",
                Time = 2.2,
            })
        end

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
            Toggle:NotifyToggleChange()
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        Groupbox:Resize()

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            Interaction.Disconnect()
            UnregisterCorner(RowCorner)
            if not RenderAsSwitch then
                UnregisterCorner(CheckboxCorner)
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Toggles[Idx] = nil
        end

        return Toggle
    end

    --// Keep explicit checkboxes available; the regular toggle uses a right-aligned switch.
    function Funcs:AddToggle(Idx, Info)
        return Funcs.AddCheckbox(self, Idx, Info, true)
    end

    function Funcs:AddInput(Idx, Info)
        if self.Destroyed then return nil end

        if typeof(Info) == "table" and (typeof(Info.VerifyValue) == "function" and Info.Finished ~= true) then
            Info.Finished = true
        end

        Info = Library:Validate(Info, Templates.Input)

        local Groupbox = self
        local Container = Groupbox.Container

        local Input = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Finished = Info.Finished,
            Numeric = Info.Numeric,
            ClearTextOnFocus = Info.ClearTextOnFocus,
            ClearTextOnBlur = Info.ClearTextOnBlur,
            Placeholder = Info.Placeholder,
            AllowEmpty = Info.AllowEmpty,
            EmptyReset = Info.EmptyReset,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            VerifyValue = Info.VerifyValue,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},

            Holder = nil,
            Label = nil,
            Container = nil,

            Type = "Input",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 46),
            Visible = Input.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Size = UDim2.new(1, 0, 0, 15),
            Text = Input.Text,
            TextColor3 = "FontColor",
            TextSize = 12,
            TextTransparency = 0.14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local Box = New("TextBox", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus,
            PlaceholderText = Input.Placeholder,
            PlaceholderColor3 = "MutedFontColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 28),
            Text = Input.Value,
            TextEditable = not Input.Disabled,
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
            Parent = Box,
        })

        local BoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 1,
            Parent = Box,
        })

        local BoxCorner = RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Box,
        }), true)

        local function IsFiniteNumericString(Text: string): boolean
            local Num = tonumber(Text)
            if not Num then
                return false
            end
            return Num == Num and math.abs(Num) ~= math.huge
        end

        local function IsNumericTypingPrefix(Text: string): boolean
            return Text == "-" or Text == "." or Text == "-."
        end

        --// Focus glow: the edge eases toward the accent while typing
        local function SetFocusStyle(Focused: boolean)
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = Focused and "ModuleAccentColor" or "OutlineColor"
            TweenService:Create(BoxStroke, Library.HoverTweenInfo, {
                Color = Focused and GetModuleAccent() or Library.Scheme.OutlineColor,
                Transparency = Focused and 0.15 or 0.22,
            }):Play()
            TweenService:Create(Box, Library.HoverTweenInfo, {
                BackgroundColor3 = Focused and Library.Scheme.MainColor or Library.Scheme.BackgroundColor,
            }):Play()
        end
        table.insert(Input.Connections, Box.Focused:Connect(function()
            SetFocusStyle(true)
        end))
        table.insert(Input.Connections, Box.FocusLost:Connect(function()
            SetFocusStyle(false)
            if Input.Numeric and IsNumericTypingPrefix(Box.Text) then
                Box.Text = tostring(Input.Value or "")
            end
            if Input.ClearTextOnBlur and not Input.Disabled then
                Box.Text = ""
            end
        end))

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Input.Disabled and 0.56 or 0.08
            Box.TextTransparency = Input.Disabled and 0.56 or 0
            BoxStroke.Transparency = 1

            Box.BackgroundColor3 = Library.Scheme.MainColor
            Library.Registry[Box].BackgroundColor3 = "MainColor"
        end

        function Input:OnChanged(Func)
            Input.Changed = Func
        end

        function Input:RunChanged()
            if Input.Disabled then
                return
            end

            Library:SafeCallback(Input.Callback, Input.Value)
            Library:SafeCallback(Input.Changed, Input.Value)
        end

        function Input:SetValue(Text)
            Text = tostring(Text or "")
            if not Input.AllowEmpty and Trim(Text) == "" then
                Text = Input.EmptyReset
            end

            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end

            if Input.Numeric then
                if #Text > 0 and not IsFiniteNumericString(Text) then
                    Text = Input.Value
                end
            end

            if typeof(Info.VerifyValue) == "function" and (Text ~= Input.EmptyReset and Info.VerifyValue(Text) ~= true) then
                Text = Input.EmptyReset
            end

            Input.Value = Text
            Box.Text = Text

            Input:RunChanged()
        end

        function Input:SetDisabled(Disabled: boolean)
            Input.Disabled = Disabled

            if Input.TooltipTable then
                Input.TooltipTable.Disabled = Input.Disabled
            end

            Box.ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus
            Box.TextEditable = not Input.Disabled
            Input:UpdateColors()

            Library:UpdateAddons(Input)
        end

        function Input:SetVisible(Visible: boolean)
            Input.Visible = Visible

            Holder.Visible = Input.Visible
            Groupbox:Resize()
        end

        function Input:SetText(Text: string)
            Input.Text = Text
            Label.Text = Text
        end

        if Input.Finished then
            table.insert(Input.Connections, Box.FocusLost:Connect(function()
                Input:SetValue(Box.Text)
            end))
        else
            table.insert(Input.Connections, Box:GetPropertyChangedSignal("Text"):Connect(function()
                if Box.Text == Input.Value then return end
                if Input.Numeric and IsNumericTypingPrefix(Box.Text) then
                    return
                end

                Input:SetValue(Box.Text)
            end))
        end

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        Groupbox:Resize()

        Input.Holder = Holder
        Input.Label = Label
        Input.Container = Box

        Input.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Input)

        Input.Default = Input.Value
        if typeof(Info.VerifyValue) == "function" and (Input.Default ~= Input.EmptyReset and Info.VerifyValue(Input.Default) ~= true) then
            Input:SetValue(Input.EmptyReset)
            Input.Default = Input.EmptyReset
        end

        Input:UpdateColors()
        Options[Idx] = Input

        function Input:Destroy()
            Input.Destroyed = true

            if Input.Connections then
                for _, Connection in Input.Connections do
                    Connection:Disconnect()
                end
            end

            if Input.Addons then
                for Index = #Input.Addons, 1, -1 do
                    local Addon = table.remove(Input.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Input.TooltipTable then
                Input.TooltipTable:Destroy()
            end

            UnregisterCorner(BoxCorner)

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Input)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Input
    end

    function Funcs:AddSlider(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Slider)

        local Groupbox = self
        local Container = Groupbox.Container

        local Slider = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Min = Info.Min,
            Max = Info.Max,

            Prefix = Info.Prefix,
            Suffix = Info.Suffix,
            Compact = Info.Compact,
            Rounding = Info.Rounding,
            HideMax = Info.HideMax,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            AllowRightClickInput = Info.AllowRightClickInput,

            Type = "Slider",
        }

        --// Layout: label + value + (- +) steppers on top, a slim pill track below.
        --// Compact sliders keep a single row with the text drawn inside the track.
        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Compact and 16 or 32),
            Visible = Slider.Visible,
            Parent = Container,
        })

        local SliderLabel
        local ValueHolder
        local MinusButton, PlusButton
        if not Info.Compact then
            SliderLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Size = UDim2.new(1, -96, 0, 14),
                Text = Slider.Text,
                TextSize = 13,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })

            ValueHolder = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.fromOffset(0, 14),
                Parent = Holder,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                Padding = UDim.new(0, 2),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = ValueHolder,
            })

            local function Stepper(Text: string, Order: number)
                local StepButton = New("TextButton", {
                    BackgroundTransparency = 1,
                    FontFace = "FontBold",
                    LayoutOrder = Order,
                    Size = UDim2.fromOffset(12, 14),
                    Text = Text,
                    TextColor3 = "MutedFontColor",
                    TextSize = 13,
                    Parent = ValueHolder,
                })
                table.insert(Slider.Connections, StepButton.MouseEnter:Connect(function()
                    if Slider.Disabled then
                        return
                    end
                    TweenService:Create(StepButton, Library.HoverTweenInfo, {
                        TextColor3 = Library.Scheme.FontColor,
                    }):Play()
                end))
                table.insert(Slider.Connections, StepButton.MouseLeave:Connect(function()
                    TweenService:Create(StepButton, Library.HoverTweenInfo, {
                        TextColor3 = GetSchemeValue("MutedFontColor"),
                    }):Play()
                end))
                return StepButton
            end

            MinusButton = Stepper("-", 2)
            PlusButton = Stepper("+", 3)
            MinusButton.Visible = false
            PlusButton.Visible = false

            --// The label gets whatever width the value cluster leaves
            local function FitLabel()
                SliderLabel.Size = UDim2.new(1, -(ValueHolder.AbsoluteSize.X / Library.DPIScale) - 8, 0, 14)
            end
            table.insert(Slider.Connections, ValueHolder:GetPropertyChangedSignal("AbsoluteSize"):Connect(FitLabel))
            FitLabel()
        end

        local Bar = New("TextButton", {
            Active = not Slider.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, Info.Compact and 18 or 14),
            Text = "",
            Parent = Holder,
        })

        local Track = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.new(1, 0, 0, Info.Compact and 18 or 6),
            Parent = Bar,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Track,
        })
        local TrackStroke = New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 1,
            Parent = Track,
        })

        local DisplayLabel = New("TextLabel", {
            AnchorPoint = Info.Compact and Vector2.zero or Vector2.new(1, 0),
            AutomaticSize = Info.Compact and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            LayoutOrder = 1,
            Size = Info.Compact and UDim2.fromScale(1, 1) or UDim2.fromOffset(0, 14),
            Text = "",
            TextSize = Info.Compact and 12 or 13,
            ZIndex = Bar.ZIndex + 2,
            Parent = Info.Compact and Track or ValueHolder,
        })
        if Info.Compact then
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = "DarkColor",
                LineJoinMode = Enum.LineJoinMode.Miter,
                Transparency = 0.4,
                Parent = DisplayLabel,
            })
        end

        local InputTextBox
        if Info.AllowRightClickInput then
            InputTextBox = New("TextBox", {
                AutomaticSize = Info.Compact and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                LayoutOrder = 1,
                Size = Info.Compact and UDim2.fromScale(1, 1) or UDim2.fromOffset(24, 14),
                Text = "",
                TextSize = Info.Compact and 12 or 13,
                ZIndex = Bar.ZIndex + 3,
                Visible = false,
                ClearTextOnFocus = false,
                Parent = Info.Compact and Track or ValueHolder,
            })
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = GetTextStrokeColor,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Transparency = Info.Compact and 0 or 1,
                Parent = InputTextBox,
            })
        end

        --// Flat solid accent fill matching tonal UI
        local Fill = New("Frame", {
            BackgroundColor3 = "ModuleAccentColor",
            Size = UDim2.fromScale(0.5, 1),
            ZIndex = Bar.ZIndex + 1,
            Parent = Track,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Fill,
        })
        if not Info.Compact then
            local Thumb = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "FontColor",
                BorderSizePixel = 0,
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.fromOffset(12, 12),
                Parent = Fill,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Thumb })
        end

        local FillTween

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SliderLabel.TextTransparency = Slider.Disabled and 0.56 or 0.08
            end
            DisplayLabel.TextTransparency = Slider.Disabled and 0.56 or 0

            if Info.AllowRightClickInput then
                InputTextBox.TextTransparency = Slider.Disabled and 0.56 or 0
            end
            if MinusButton then
                MinusButton.TextTransparency = Slider.Disabled and 0.56 or 0
                PlusButton.TextTransparency = Slider.Disabled and 0.56 or 0
            end

            TrackStroke.Transparency = 1
            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or GetModuleAccent()
            Library.Registry[Fill].BackgroundColor3 = Slider.Disabled and "OutlineColor" or "ModuleAccentColor"
        end

        function Slider:Display()
            if Library.Unloaded then
                return
            end

            local CustomDisplayText = nil
            if Info.FormatDisplayValue then
                CustomDisplayText = Info.FormatDisplayValue(Slider, Slider.Value)
            end

            if CustomDisplayText then
                DisplayLabel.Text = tostring(CustomDisplayText)
            else
                if Info.Compact then
                    DisplayLabel.Text =
                        string.format("%s: %s%s%s", Slider.Text, Slider.Prefix, Slider.Value, Slider.Suffix)
                elseif Info.HideMax ~= false then
                    --// The track already shows the range, so the max is opt-in (HideMax = false)
                    DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, Slider.Value, Slider.Suffix)
                else
                    DisplayLabel.Text = string.format(
                        "%s%s%s/%s%s%s",
                        Slider.Prefix,
                        Slider.Value,
                        Slider.Suffix,
                        Slider.Prefix,
                        Slider.Max,
                        Slider.Suffix
                    )
                end
            end

            --// Glide toward the new value instead of snapping; this is most of the "silk" feel
            local Span = Slider.Max - Slider.Min
            local X = if Span > 0 then math.clamp((Slider.Value - Slider.Min) / Span, 0, 1) else 0
            if FillTween then
                FillTween:Cancel()
            end
            FillTween = TweenService:Create(Fill, Library.GlideTweenInfo, {
                Size = UDim2.fromScale(X, 1),
            })
            FillTween:Play()
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
        end

        function Slider:SetMax(Value)
            assert(Value > Slider.Min, "Max value cannot be less than the current min value.")

            Slider.Max = Value
            local Clamped = math.clamp(Slider.Value, Slider.Min, Slider.Max)
            if Clamped ~= Slider.Value then
                Slider:SetValue(Clamped)
            else
                Slider:Display()
            end
        end

        function Slider:SetMin(Value)
            assert(Value < Slider.Max, "Min value cannot be greater than the current max value.")

            Slider.Min = Value
            local Clamped = math.clamp(Slider.Value, Slider.Min, Slider.Max)
            if Clamped ~= Slider.Value then
                Slider:SetValue(Clamped)
            else
                Slider:Display()
            end
        end

        function Slider:RunChanged()
            if Slider.Disabled then
                return
            end

            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)
        end

        function Slider:SetValue(Str)
            local Num = tonumber(Str)
            if not Num or Num ~= Num or math.abs(Num) == math.huge then
                return
            end

            Num = math.clamp(Num, Slider.Min, Slider.Max)
            if Num == Slider.Value then
                Slider:Display()
                return
            end

            Slider.Value = Num
            Slider:Display()

            Slider:RunChanged()
        end

        function Slider:SetDisabled(Disabled: boolean)
            Slider.Disabled = Disabled

            if Slider.TooltipTable then
                Slider.TooltipTable.Disabled = Slider.Disabled
            end

            Bar.Active = not Slider.Disabled
            Slider:UpdateColors()
        end

        function Slider:SetVisible(Visible: boolean)
            Slider.Visible = Visible

            Holder.Visible = Slider.Visible
            Groupbox:Resize()
        end

        function Slider:SetText(Text: string)
            Slider.Text = Text
            if SliderLabel then
                SliderLabel.Text = Text
                return
            end
            Slider:Display()
        end

        function Slider:SetPrefix(Prefix: string)
            Slider.Prefix = Prefix
            Slider:Display()
        end

        function Slider:SetSuffix(Suffix: string)
            Slider.Suffix = Suffix
            Slider:Display()
        end

        if Info.AllowRightClickInput then
            local LastValidText = ""
            table.insert(Slider.Connections, InputTextBox:GetPropertyChangedSignal("Text"):Connect(function()
                local Text = InputTextBox.Text
                local AsNum = tonumber(Text)

                if #tostring(Text) > 0 and not AsNum and Text ~= "-" then
                    InputTextBox.Text = LastValidText
                else
                    if Slider.Rounding == 0 and Text:find("%.") then
                        InputTextBox.Text = LastValidText
                        return
                    end

                    local DecimalPos = Text:find("%.")
                    if DecimalPos and Slider.Rounding > 0 then
                        local Decimals = #Text - DecimalPos
                        if Decimals > Slider.Rounding then
                            InputTextBox.Text = LastValidText
                            return
                        end
                    end

                    LastValidText = Text
                end
            end))

            table.insert(Slider.Connections, InputTextBox.FocusLost:Connect(function()
                InputTextBox.Visible = false
                DisplayLabel.Visible = true

                local Num = tonumber(InputTextBox.Text)
                if not Num then
                    return
                end

                Num = Round(Num, Slider.Rounding)
                Slider:SetValue(Num)
            end))
        end

        if MinusButton then
            --// One step per click; holding repeats after a short delay
            local Step = 10 ^ -Slider.Rounding

            local function Nudge(Direction: number)
                if Slider.Disabled then
                    return
                end
                Slider:SetValue(Round(Slider.Value + Step * Direction, Slider.Rounding))
            end

            local function BindStepper(StepButton: TextButton, Direction: number)
                local HoldId = 0

                table.insert(Slider.Connections, StepButton.MouseButton1Down:Connect(function()
                    HoldId += 1
                    local Id = HoldId

                    Nudge(Direction)
                    task.delay(0.35, function()
                        while HoldId == Id and not Slider.Destroyed do
                            Nudge(Direction)
                            task.wait(0.05)
                        end
                    end)
                end))
                table.insert(Slider.Connections, StepButton.MouseButton1Up:Connect(function()
                    HoldId += 1
                end))
                table.insert(Slider.Connections, StepButton.MouseLeave:Connect(function()
                    HoldId += 1
                end))
            end

            BindStepper(MinusButton, -1)
            BindStepper(PlusButton, 1)
        end

        --// Hovering the track lifts its edge so it reads as grabbable
        table.insert(Slider.Connections, Bar.MouseEnter:Connect(function()
            if Slider.Disabled then
                return
            end
            TweenService:Create(TrackStroke, Library.HoverTweenInfo, {
                Color = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end))
        table.insert(Slider.Connections, Bar.MouseLeave:Connect(function()
            TweenService:Create(TrackStroke, Library.HoverTweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        local LastTap = 0
        table.insert(Slider.Connections, Bar.InputBegan:Connect(function(Input: InputObject)
            local ValidInput = IsClickInput(Input) or Input.UserInputType == Enum.UserInputType.MouseButton2
            if not ValidInput or Slider.Disabled then
                return
            end

            if Info.AllowRightClickInput then
                local IsRightClick = Input.UserInputType == Enum.UserInputType.MouseButton2
                local IsDoubleTap = false

                if Library.IsMobile and Input.UserInputType == Enum.UserInputType.Touch then
                    if tick() - LastTap < 0.3 then
                        IsDoubleTap = true
                    end

                    LastTap = tick()
                end

                if IsRightClick or IsDoubleTap then
                    InputTextBox.Text = tostring(Slider.Value)
                    InputTextBox.Visible = true
                    DisplayLabel.Visible = false

                    task.spawn(InputTextBox.CaptureFocus, InputTextBox)
                    return
                end
            end

            if not IsClickInput(Input) then
                return
            end

            local LockedSides = {}
            if Library.ActiveTab and Library.ActiveTab.Sides then
                for _, Side in Library.ActiveTab.Sides do
                    table.insert(LockedSides, Side)
                    Side.ScrollingEnabled = false
                end
            end

            local LockedLoadingSidebar = Library.ActiveLoading and Library.ActiveLoading.Sidebar and Library.ActiveLoading.Sidebar.Container or nil
            if LockedLoadingSidebar then
                LockedLoadingSidebar.ScrollingEnabled = false
            end

            while IsDragInput(Input) and not Slider.Destroyed do
                local TrackWidth = Track.AbsoluteSize.X
                if TrackWidth > 0 then
                    local Location = Mouse.X
                    local Scale = math.clamp((Location - Track.AbsolutePosition.X) / TrackWidth, 0, 1)

                    local OldValue = Slider.Value
                    Slider.Value = math.clamp(Round(Slider.Min + ((Slider.Max - Slider.Min) * Scale), Slider.Rounding), Slider.Min, Slider.Max)

                    Slider:Display()
                    if Slider.Value ~= OldValue then
                        Slider:RunChanged()
                    end
                end

                RunService.RenderStepped:Wait()
            end

            for _, Side in LockedSides do
                if Side and Side.Parent then
                    Side.ScrollingEnabled = true
                end
            end

            if LockedLoadingSidebar and LockedLoadingSidebar.Parent then
                LockedLoadingSidebar.ScrollingEnabled = true
            end
        end))

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        Slider:UpdateColors()
        Slider:Display()
        Groupbox:Resize()

        Slider.Holder = Holder
        table.insert(Groupbox.Elements, Slider)

        Slider.Default = Slider.Value

        Options[Idx] = Slider

        function Slider:Destroy()
            Slider.Destroyed = true

            if Slider.Connections then
                for _, Connection in Slider.Connections do
                    Connection:Disconnect()
                end
            end

            if Slider.TooltipTable then
                Slider.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Slider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Slider
    end

    function Funcs:AddDropdown(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Dropdown)

        local Groupbox = self
        local Container = Groupbox.Container
        local ExpandInRow = Info.Presentation ~= "Popover"

        if Info.SpecialType == "Player" then
            Info.Values = GetPlayers(Info.ExcludeLocalPlayer)
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeams()
            Info.AllowNull = true
        end

        local Dropdown = {
            Connections = {},
            Destroyed = false,

            Text = typeof(Info.Text) == "string" and Info.Text or nil,

            Value = Info.Multi and {} or nil,
            Values = Info.Values,
            DisabledValues = Info.DisabledValues,
            ValueImages = Info.ValueImages,

            Multi = Info.Multi,
            DragSelect = Info.Multi and not Library.IsMobile and Info.DragSelect == true,
            KeepDisabledValuePosition = Info.KeepDisabledValuePosition == true,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,
            EnablePlayerImages = Info.EnablePlayerImages,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},

            Holder = nil,
            Label = nil,
            Container = nil,

            Type = "Dropdown",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Dropdown.Text and 46 or 26),
            Visible = Dropdown.Visible,
            Parent = Container,
        })
        local Row = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.new(1, 0, 0, Dropdown.Text and 46 or 26),
            Parent = Holder,
        })
        Dropdown.Row = Row

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Size = UDim2.new(1, 0, 0, 15),
            Text = Dropdown.Text,
            TextSize = 12,
            TextTransparency = 0.12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not not Info.Text,
            ZIndex = 3,
            Parent = Row,
        })

        local DisplayContainer = New("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 26),
            Text = "",
            TextTransparency = 1,
            ZIndex = 2,
            Parent = Row,
        })

        local MenuTable
        local LastHolderHeight = -1
        local function FitDropdown()
            if Dropdown.Destroyed then
                return
            end
            local Scale = math.max(Library.DPIScale, 0.01)
            local Width = Holder.AbsoluteSize.X / Scale
            local HasLabel = Dropdown.Text ~= nil and Dropdown.Text ~= ""
            local HasGear = Dropdown.Settings ~= nil and not Dropdown.Settings.Destroyed and Dropdown.Settings.Gear ~= nil
            local GearReserve = if HasGear then 32 else 0
            local SideBySide = HasLabel and Width >= (248 + GearReserve)
            local FieldWidth = math.max(96, math.min(168, math.floor((Width - GearReserve) * 0.5)))
            local Height = if SideBySide then 28 elseif HasLabel then 46 else 26
            local Menu = ExpandInRow and MenuTable and MenuTable.Menu
            local ExpandedHeight = if Menu and Menu.Visible then Menu.Size.Y.Offset + 6 else 0
            local TotalHeight = Height + ExpandedHeight
            Holder.Size = UDim2.new(1, 0, 0, TotalHeight)
            Row.Size = UDim2.new(1, 0, 0, Height)
            if ExpandInRow and Menu then
                Menu.Position = UDim2.fromOffset(0, Height + 6)
            end

            Label.AnchorPoint = if SideBySide then Vector2.new(0, 0.5) else Vector2.zero
            Label.Position = UDim2.new(0, 0, if SideBySide then 0.5 else 0, 0)
            Label.Size = UDim2.new(1, if SideBySide then -(FieldWidth + GearReserve + 10) else 0, 0, 15)
            Label.TextTruncate = Enum.TextTruncate.AtEnd

            DisplayContainer.AnchorPoint = if SideBySide then Vector2.new(1, 0.5) else Vector2.new(0, 1)
            DisplayContainer.Position = if SideBySide then UDim2.new(1, -GearReserve, 0.5, 0) else UDim2.fromScale(0, 1)
            DisplayContainer.Size = if SideBySide then UDim2.fromOffset(FieldWidth, 26) else UDim2.new(1, -GearReserve, 0, 26)

            if HasGear then
                local Gear = Dropdown.Settings.Gear
                Gear.Size = UDim2.fromOffset(26, 26)
                Gear.AnchorPoint = if SideBySide then Vector2.new(1, 0.5) else Vector2.new(1, 1)
                Gear.Position = if SideBySide then UDim2.fromScale(1, 0.5) else UDim2.fromScale(1, 1)
            end

            if TotalHeight ~= LastHolderHeight then
                LastHolderHeight = TotalHeight
                if Groupbox and Groupbox.Resize and not Groupbox.Destroyed then
                    Groupbox:Resize(ExpandInRow and MenuTable and MenuTable.OpenCloseTween ~= nil)
                end
            end
        end
        Dropdown.FitDropdown = FitDropdown
        table.insert(Dropdown.Connections, Holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(FitDropdown))
        FitDropdown()

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 6),
            Parent = DisplayContainer,
        })

        local DisplayStroke = New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 1,
            Parent = DisplayContainer,
        })

        local DropdownCorner = RegisterSpecificCorner(New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = DisplayContainer,
        }))

        local DisplayImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(0, -4, 0.5, 0),
            Size = UDim2.fromOffset(15, 15),
            ImageTransparency = 1,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local DisplayButton = New("TextButton", {
            Active = not Dropdown.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -18, 1, 0),
            Text = "---",
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local ArrowImage = Library:CreateIcon(ArrowIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "MutedFontColor",
            ImageTransparency = 0.15,
            Position = UDim2.new(1, -2, 0.5, 0),
            Size = UDim2.fromOffset(13, 13),
            Parent = DisplayContainer,
        })
        if ArrowIcon then
            Library:ApplyLucideIcon(ArrowImage, ArrowIcon, 180)
        end

        --// Field hover: calm hairline at rest, crisp accent lift on hover/open
        local DropdownOpen = false
        local function SetFieldHover(Hovered: boolean)
            if Dropdown.Disabled or DropdownOpen then
                return
            end
            Library.Registry[DisplayStroke].Color = if Hovered then "ModuleAccentColor" else "OutlineColor"
            TweenService:Create(DisplayStroke, Library.HoverTweenInfo, {
                Color = if Hovered then GetModuleAccent() else Library.Scheme.OutlineColor,
                Transparency = if Hovered then 0.55 else 1,
            }):Play()
            TweenService:Create(DisplayContainer, Library.HoverTweenInfo, {
                BackgroundColor3 = if Hovered then Library.Scheme.HoverColor else Library.Scheme.MainColor,
            }):Play()
            TweenService:Create(ArrowImage, Library.HoverTweenInfo, {
                ImageTransparency = Hovered and 0 or 0.15,
            }):Play()
        end
        table.insert(Dropdown.Connections, DisplayContainer.MouseEnter:Connect(function()
            SetFieldHover(true)
        end))
        table.insert(Dropdown.Connections, DisplayContainer.MouseLeave:Connect(function()
            SetFieldHover(false)
        end))

        local SearchBox
        if Info.Searchable then
            SearchBox = New("TextBox", {
                BackgroundTransparency = 1,
                PlaceholderText = "Search...",
                PlaceholderColor3 = "MutedFontColor",
                Position = UDim2.fromOffset(-10, 0),
                Size = UDim2.new(1, 8, 1, 0),
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = DisplayButton,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 10),
                Parent = SearchBox,
            })

            table.insert(Dropdown.Connections, SearchBox.Focused:Connect(function()
                Library.Registry[DisplayStroke].Color = "ModuleAccentColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = GetModuleAccent(),
                    Transparency = 0.12,
                }):Play()
            end))

            table.insert(Dropdown.Connections, SearchBox.FocusLost:Connect(function()
                if not DropdownOpen then
                    Library.Registry[DisplayStroke].Color = "OutlineColor"
                    TweenService:Create(DisplayStroke, Library.TweenInfo, {
                        Color = Library.Scheme.OutlineColor,
                        Transparency = 0.22,
                    }):Play()
                end
            end))
        end

        local GetValueImage = function(Value, RawValue)
            if not Value then
                return nil
            end

            local ValueImage = nil
            if Dropdown.SpecialType == "Player" and Dropdown.EnablePlayerImages == true then
                local PlayerValue = Value
                if typeof(PlayerValue) ~= "Instance" and RawValue ~= nil then
                    PlayerValue = RawValue
                end

                if typeof(PlayerValue) == "Instance" and PlayerValue:IsA("Player") then
                    ValueImage = { Url = string.format("rbxthumb://type=AvatarHeadShot&id=%s&w=48&h=48", tostring(PlayerValue.UserId)) }
                end
            end

            if Dropdown.ValueImages then
                local IconRef = Dropdown.ValueImages[Value]
                if IconRef == nil and RawValue ~= nil then
                    IconRef = Dropdown.ValueImages[RawValue]
                end

                if IconRef then
                    ValueImage = Library:GetCustomIcon(IconRef)
                end
            end

            return ValueImage
        end

        MenuTable = Library:AddContextMenu(
            DisplayContainer,
            function()
                return if ExpandInRow then UDim2.new(1, 0, 0, 0) else UDim2.fromOffset(DisplayContainer.AbsoluteSize.X / Library.DPIScale, 0)
            end,
            function()
                return { 0, DisplayContainer.AbsoluteSize.Y + 4 }
            end,
            2,
            function(Active: boolean)
                DropdownOpen = Active
                DisplayButton.TextTransparency = (Active and SearchBox) and 1 or 0

                Library.Registry[DisplayStroke].Color = if Active then "ModuleAccentColor" else "OutlineColor"
                TweenService:Create(ArrowImage, Library.GlideTweenInfo, {
                    ImageTransparency = Active and 0 or 0.15,
                    Rotation = Active and 0 or 180,
                }):Play()
                TweenService:Create(DisplayStroke, Library.HoverTweenInfo, {
                    Color = if Active then GetModuleAccent() else Library.Scheme.OutlineColor,
                    Transparency = if Active then 0.3 else 1,
                }):Play()
                TweenService:Create(DisplayContainer, Library.HoverTweenInfo, {
                    BackgroundColor3 = if Active then Library.Scheme.HoverColor else Library.Scheme.MainColor,
                }):Play()

                if SearchBox then
                    SearchBox.Text = ""
                    SearchBox.Visible = Active

                    if Active then
                        task.defer(function()
                            if MenuTable.Active and SearchBox.Visible then
                                SearchBox:CaptureFocus()
                            end
                        end)
                    elseif SearchBox:IsFocused() then
                        SearchBox:ReleaseFocus()
                    end
                end

                local Half = UDim.new(0, Library.CornerRadius / 2)

                DropdownCorner.TopLeftRadius = Half
                DropdownCorner.TopRightRadius = Half
                DropdownCorner.BottomRightRadius = Half
                DropdownCorner.BottomLeftRadius = Half

                local MenuCorner = MenuTable and MenuTable.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Half
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end

                if Active and Dropdown.RefreshPool then
                    Dropdown:RefreshPool()
                end
            end,
            false,
            "bottom",
            "Dropdown",
            if ExpandInRow then Holder else nil
        )
        if ExpandInRow then
            for _, Property in { "Size", "Visible" } do
                table.insert(Dropdown.Connections, MenuTable.Menu:GetPropertyChangedSignal(Property):Connect(FitDropdown))
            end
            FitDropdown()
        end
        Dropdown.Menu = MenuTable

        local ItemHeight = 24
        --// Multi dropdowns reserve the top row of the list for Select All / Deselect
        local HeaderHeight = Info.Multi and ItemHeight or 0
        local PoolSize = math.max(1, Info.MaxVisibleDropdownItems + 2)
        local Pool = {}
        local FilteredEntries = {}

        function Dropdown:RecalculateListSize(Count)
            local ItemCount = Count or #FilteredEntries
            local Y = math.clamp(ItemCount * ItemHeight, 0, Info.MaxVisibleDropdownItems * ItemHeight) + HeaderHeight

            MenuTable.Menu.CanvasSize = UDim2.fromOffset(0, ItemCount * ItemHeight + HeaderHeight)

            MenuTable:SetSize(function()
                return if ExpandInRow then UDim2.new(1, 0, 0, Y) else UDim2.fromOffset(DisplayContainer.AbsoluteSize.X / Library.DPIScale, Y)
            end)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.56 or 0.12
            DisplayButton.TextTransparency = Dropdown.Disabled and 0.56 or 0
            SetIconProperties(DisplayImage, { ImageTransparency = Dropdown.Disabled and 0.56 or 0 })
            SetIconProperties(ArrowImage, { ImageTransparency = Dropdown.Disabled and 0.56 or MenuTable.Active and 0 or 0.15 })
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""
            local ValueImage = nil
            local IsDictionary = not IsSequentialArray(Dropdown.Values)

            if Info.Multi then
                for Key, RawValue in Dropdown.Values do
                    local Value = IsDictionary and Key or RawValue

                    if Dropdown.Value[Value] then
                        if not ValueImage then
                            ValueImage = GetValueImage(Value, RawValue)
                        end

                        Str = Str
                            .. (Info.FormatDisplayValue and tostring(Info.FormatDisplayValue(RawValue)) or tostring(RawValue))
                            .. ", "
                    end
                end

                Str = Str:sub(1, #Str - 2)
            else
                local DisplayValue = Dropdown.Value
                if IsDictionary and Dropdown.Value ~= nil then
                    DisplayValue = Dropdown.Values[Dropdown.Value]
                end

                ValueImage = GetValueImage(Dropdown.Value, DisplayValue)
                Str = DisplayValue and tostring(DisplayValue) or ""

                if Str ~= "" and Info.FormatDisplayValue then
                    Str = tostring(Info.FormatDisplayValue(Str))
                end
            end

            local CharCount = utf8.len(Str)
            if CharCount and CharCount > 25 then
                local CutIdx = utf8.offset(Str, 23)
                if CutIdx then
                    Str = Str:sub(1, CutIdx - 1) .. "..."
                end
            elseif not CharCount and #Str > 25 then
                Str = Str:sub(1, 22) .. "..."
            end

            DisplayButton.Text = (Str == "" and "---" or Str)

            DisplayImage = Library:ApplyIcon(DisplayImage, ValueImage)
            SetIconProperties(DisplayImage, { ImageTransparency = if ValueImage then 0 else 1 })

            --// Full field height keeps the value vertically centred; the right inset clears the chevron
            DisplayButton.Size = ValueImage and UDim2.new(1, -32, 1, 0) or UDim2.new(1, -18, 1, 0)
            DisplayButton.Position = ValueImage and UDim2.fromOffset(14, 0) or UDim2.fromOffset(0, 0)
        end

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func
        end

        function Dropdown:GetActiveValues(ReturnCount)
            local Table = {}

            if Info.Multi then
                for Value, _ in Dropdown.Value do
                    table.insert(Table, Value)
                end
            else
                if Dropdown.Value then
                    table.insert(Table, Dropdown.Value)
                end
            end

            return ReturnCount == true and GetTableSize(Table) or Table
        end

        local DragSelecting = false
        local DragStartIndex = nil
        local DragPrevMin = nil
        local DragPrevMax = nil
        local DragLastIndex = nil
        local DragInitialValues = {}
        local DragInputEndedConn = nil
        local DragInputChangedConn = nil

        local function RecomputeFilteredEntries()
            local Values = Dropdown.Values
            local DisabledValues = Dropdown.DisabledValues
            local IsDictionary = not IsSequentialArray(Values)

            --// Fuzzy-match dropdown values the same way the sidebar search
            --// does, so e.g. "clr" can find "Clear Inventory" in a list \\--
            local SearchQuery = SearchBox and NormalizeSearch(LowerText(SearchBox.Text)) or ""
            local IsSearching = SearchQuery ~= ""

            local EnabledList, DisabledList = {}, {}
            local Pending = {}

            for Key, RawValue in Values do
                local Value = IsDictionary and Key or RawValue

                local FormattedValue = tostring(Info.FormatListValue and Info.FormatListValue(RawValue) or RawValue)

                local MatchScore = 0
                if IsSearching then
                    local Matched, Score = FuzzyScore(LowerText(FormattedValue), SearchQuery)
                    if not Matched then
                        continue
                    end
                    MatchScore = Score
                end

                local IsDisabled = table.find(DisabledValues, Value) ~= nil
                    or (RawValue ~= nil and RawValue ~= Value and table.find(DisabledValues, RawValue) ~= nil)

                local Entry = {
                    Value = Value,
                    RawValue = RawValue,
                    FormattedValue = FormattedValue,
                    IsDisabled = IsDisabled,
                    ValueImage = GetValueImage(Value, RawValue),
                    SortKey = Key,
                    MatchScore = MatchScore,
                    Order = #Pending + 1,
                }

                table.insert(Pending, Entry)
            end

            if IsSearching then
                --// Best matches first; ties fall back to original order \\--
                table.sort(Pending, function(A, B)
                    if A.MatchScore ~= B.MatchScore then
                        return A.MatchScore > B.MatchScore
                    end
                    return A.Order < B.Order
                end)
            elseif not IsDictionary then
                table.sort(Pending, function(A, B)
                    return A.SortKey < B.SortKey
                end)
            end

            table.clear(FilteredEntries)

            if Dropdown.KeepDisabledValuePosition then
                for _, Entry in Pending do
                    table.insert(FilteredEntries, Entry)
                end
                return
            end

            for _, Entry in Pending do
                if Entry.IsDisabled then
                    table.insert(DisabledList, Entry)
                else
                    table.insert(EnabledList, Entry)
                end
            end

            for _, Entry in EnabledList do
                table.insert(FilteredEntries, Entry)
            end
            for _, Entry in DisabledList do
                table.insert(FilteredEntries, Entry)
            end
        end

        local function GetFirstVisibleIndex()
            local Total = #FilteredEntries
            if Total <= PoolSize then
                return 1
            end

            local MaxFirst = Total - PoolSize + 1
            local ScrollY = math.max(0, MenuTable.Menu.CanvasPosition.Y / Library.DPIScale - HeaderHeight)
            local Index = math.floor(ScrollY / ItemHeight) + 1
            return math.clamp(Index, 1, MaxFirst)
        end

        local CreatePoolRow

        function Dropdown:RefreshPool()
            if not MenuTable.Active and not MenuTable.Menu.Visible then
                return
            end

            local Total = #FilteredEntries
            local Needed = math.min(PoolSize, Total)
            while #Pool < Needed do
                table.insert(Pool, CreatePoolRow())
            end

            local First = GetFirstVisibleIndex()

            for SlotIndex, Row in Pool do
                local DataIndex = First + SlotIndex - 1
                local Entry = FilteredEntries[DataIndex]

                Row.Entry = Entry
                Row.Index = Entry and DataIndex or nil

                if not Entry then
                    Row.Container.Visible = false
                    continue
                end

                Row.Container.Visible = true
                Row.Container.Position = UDim2.fromOffset(0, (DataIndex - 1) * ItemHeight + HeaderHeight)

                local IsLast = DataIndex == Total
                Row.Corner.BottomRightRadius = IsLast and UDim.new(0, Library.CornerRadius / 2) or UDim.new(0, 0)
                Row.Corner.BottomLeftRadius = IsLast and UDim.new(0, Library.CornerRadius / 2) or UDim.new(0, 0)

                Row.Button.Text = Entry.FormattedValue

                if Entry.ValueImage then
                    Row.Image = Library:ApplyIcon(Row.Image, Entry.ValueImage)
                    Row.Image.Visible = true
                    Row.Button.Size = UDim2.new(1, -18, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(18, 0)
                else
                    Row.Image.Visible = false
                    Row.Button.Size = UDim2.new(1, 0, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(0, 0)
                end

                Row:UpdateButton()
            end
        end

        function Dropdown:RunChanged()
            if Dropdown.Disabled then
                return
            end

            Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
        end

        local function StopDragSelect()
            DragSelecting = false
            DragStartIndex = nil
            DragPrevMin = nil
            DragPrevMax = nil
            DragLastIndex = nil
            table.clear(DragInitialValues)

            if DragInputEndedConn then
                DragInputEndedConn:Disconnect()
                DragInputEndedConn = nil
            end

            if DragInputChangedConn then
                DragInputChangedConn:Disconnect()
                DragInputChangedConn = nil
            end
        end

        local DragActiveCount = 0

        local function ApplyDragIndex(Index, InRange)
            local Entry = FilteredEntries[Index]
            if not Entry or Entry.IsDisabled then
                return
            end

            local Try = DragInitialValues[Entry.Value]
            if InRange then
                Try = not Try
            end

            local WantActive = Try and true or false
            local IsActive = Dropdown.Value[Entry.Value] and true or false
            if WantActive == IsActive then
                return
            end

            if not WantActive and DragActiveCount == 1 and not Info.AllowNull then
                return
            end

            Dropdown.Value[Entry.Value] = WantActive and true or nil
            DragActiveCount += WantActive and 1 or -1
        end

        local function ApplyDragRange(From, To, InRange)
            for Index = From, To do
                ApplyDragIndex(Index, InRange)
            end
        end

        local function UpdateDrag(CurrentIndex)
            if CurrentIndex == nil or CurrentIndex == DragLastIndex then
                return
            end

            DragLastIndex = CurrentIndex

            local Min = math.min(DragStartIndex, CurrentIndex)
            local Max = math.max(DragStartIndex, CurrentIndex)
            DragActiveCount = Dropdown:GetActiveValues(true)

            if DragPrevMin == nil then
                ApplyDragRange(Min, Max, true)
            else
                if DragPrevMin < Min then
                    ApplyDragRange(DragPrevMin, Min - 1, false)
                end
                if DragPrevMax > Max then
                    ApplyDragRange(Max + 1, DragPrevMax, false)
                end
                if Min < DragPrevMin then
                    ApplyDragRange(Min, DragPrevMin - 1, true)
                end
                if Max > DragPrevMax then
                    ApplyDragRange(DragPrevMax + 1, Max, true)
                end
            end

            DragPrevMin = Min
            DragPrevMax = Max

            for _, OtherRow in Pool do
                OtherRow:UpdateButton()
            end
        end

        CreatePoolRow = function()
            local Row = {
                Entry = nil,
                Index = nil
            }

            local Container = New("Frame", {
                BackgroundColor3 = "HoverColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Visible = false,
                Parent = MenuTable.Menu,
            })

            local Corner = RegisterSpecificCorner(New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Container,
            }), { BottomLeft = false, BottomRight = false })

            local AccentBar = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "ModuleAccentColor",
                BorderSizePixel = 0,
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.fromOffset(2, 12),
                Visible = false,
                Parent = Container,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = AccentBar })

            local Image = Library:CreateIcon(nil, {
                ImageTransparency = 0.4,
                Size = UDim2.fromOffset(14, 14),
                Position = UDim2.fromOffset(6, 5),
                Visible = false,
                Parent = Container,
            })

            local Button = New("TextButton", {
                BackgroundTransparency = 1,
                FontFace = "Font",
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Text = "",
                TextSize = 12,
                TextTransparency = 0.35,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Container,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 10),
                Parent = Button,
            })

            Row.Container = Container
            Row.Corner = Corner
            Row.AccentBar = AccentBar
            Row.Image = Image
            Row.Button = Button

            function Row:UpdateButton()
                local Entry = Row.Entry
                if not Entry then
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                Row.Selected = Selected and true or false

                Container.BackgroundTransparency = Selected and 0.15 or 1
                AccentBar.Visible = Selected and true or false
                Button.TextTransparency = Entry.IsDisabled and 0.58 or Selected and 0 or 0.35

                if Entry.ValueImage then
                    SetIconProperties(Row.Image, { ImageTransparency = Entry.IsDisabled and 0.58 or Selected and 0 or 0.35 })
                end
            end

            table.insert(Dropdown.Connections, Button.MouseButton1Click:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or DragSelecting then
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                local Try = not Selected
                if Dropdown:GetActiveValues(true) == 1 and not Try and not Info.AllowNull then
                    if ExpandInRow and not Info.Multi then
                        MenuTable:Close()
                    end
                    return
                end

                Selected = Try
                if Info.Multi then
                    Dropdown.Value[Entry.Value] = Selected and true or nil
                else
                    Dropdown.Value = Selected and Entry.Value or nil
                end

                for _, OtherRow in Pool do
                    OtherRow:UpdateButton()
                end

                Row:UpdateButton()
                Dropdown:Display()
                if ExpandInRow and not Info.Multi then
                    MenuTable:Close()
                end

                Library:UpdateDependencyBoxes()
                Dropdown:RunChanged()
            end))

            table.insert(Dropdown.Connections, Button.MouseEnter:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled then
                    return
                end

                if Row.Selected then
                    return
                end

                TweenService:Create(Container, Library.HoverTweenInfo, {
                    BackgroundTransparency = 0.5,
                }):Play()
                TweenService:Create(Button, Library.HoverTweenInfo, {
                    TextTransparency = 0.08,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.15 })
            end))

            table.insert(Dropdown.Connections, Button.MouseLeave:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled then
                    return
                end

                if Row.Selected then
                    return
                end

                TweenService:Create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.35,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.35 })
            end))

            table.insert(Dropdown.Connections, Button.InputBegan:Connect(function(StartInput)
                if not (Info.Multi and Dropdown.DragSelect and not Library.IsMobile) then
                    return
                end

                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled then
                    return
                end

                if not IsMouseInput(StartInput) then
                    return
                end

                DragSelecting = true
                DragStartIndex = Row.Index
                table.clear(DragInitialValues)

                for _, FilteredEntry in FilteredEntries do
                    DragInitialValues[FilteredEntry.Value] = Dropdown.Value[FilteredEntry.Value]
                end

                UpdateDrag(Row.Index)

                if DragInputEndedConn then DragInputEndedConn:Disconnect() end
                if DragInputChangedConn then DragInputChangedConn:Disconnect() end

                DragInputChangedConn = UserInputService.InputChanged:Connect(function(ChangeInput)
                    if Library.Unloaded or Dropdown.Destroyed then
                        StopDragSelect()
                        return
                    end
                    if not IsMovementInput(ChangeInput) and ChangeInput ~= StartInput then
                        return
                    end

                    local Pos = ChangeInput.Position
                    for _, OtherRow in Pool do
                        if OtherRow.Entry and Library:MouseIsOverFrame(OtherRow.Button, Pos) then
                            UpdateDrag(OtherRow.Index)
                            break
                        end
                    end
                end)

                DragInputEndedConn = UserInputService.InputEnded:Connect(function(EndInput)
                    if Library.Unloaded or Dropdown.Destroyed then
                        StopDragSelect()
                        return
                    end
                    if EndInput ~= StartInput and not (IsMouseInput(EndInput) and EndInput.UserInputType == StartInput.UserInputType) then
                        return
                    end

                    Dropdown:Display()
                    Library:UpdateDependencyBoxes()
                    Dropdown:RunChanged()

                    StopDragSelect()
                end)
            end))

            return Row
        end

        function Dropdown:BuildDropdownList()
            StopDragSelect()

            RecomputeFilteredEntries()

            MenuTable.Menu.CanvasPosition = Vector2.new(0, 0)

            Dropdown:RecalculateListSize(#FilteredEntries)
            if MenuTable.Active or MenuTable.Menu.Visible then
                Dropdown:RefreshPool()
            end
        end

        if Info.Multi then
            local function SetAllFiltered(Active)
                StopDragSelect()

                local Changed = false
                for _, Entry in FilteredEntries do
                    if not Entry.IsDisabled and (Dropdown.Value[Entry.Value] and true or false) ~= Active then
                        Dropdown.Value[Entry.Value] = Active or nil
                        Changed = true
                    end
                end

                --// Without AllowNull keep one value selected, mirroring the click guard
                if not Active and not Info.AllowNull and Dropdown:GetActiveValues(true) == 0 then
                    for _, Entry in FilteredEntries do
                        if not Entry.IsDisabled then
                            Dropdown.Value[Entry.Value] = true
                            break
                        end
                    end
                end

                if not Changed then
                    return
                end

                for _, Row in Pool do
                    Row:UpdateButton()
                end
                Dropdown:Display()

                Library:UpdateDependencyBoxes()
                Dropdown:RunChanged()
            end

            local Header = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, HeaderHeight),
                Parent = MenuTable.Menu,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = Header,
            })

            for Order, Action in { { "Select All", true }, { "Deselect", false } } do
                local HeaderButton = New("TextButton", {
                    BackgroundTransparency = 1,
                    LayoutOrder = Order,
                    Size = UDim2.new(0.5, 0, 1, 0),
                    Text = Action[1],
                    TextSize = 12,
                    TextTransparency = 0.5,
                    Parent = Header,
                })

                table.insert(Dropdown.Connections, HeaderButton.MouseEnter:Connect(function()
                    TweenService:Create(HeaderButton, Library.HoverTweenInfo, {
                        TextTransparency = 0,
                    }):Play()
                end))
                table.insert(Dropdown.Connections, HeaderButton.MouseLeave:Connect(function()
                    TweenService:Create(HeaderButton, Library.TweenInfo, {
                        TextTransparency = 0.5,
                    }):Play()
                end))
                table.insert(Dropdown.Connections, HeaderButton.MouseButton1Click:Connect(function()
                    SetAllFiltered(Action[2])
                end))
            end
        end

        table.insert(Dropdown.Connections, MenuTable.Menu:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            Dropdown:RefreshPool()
        end))

        local function ValueExists(Val)
            if IsSequentialArray(Dropdown.Values) then
                for _, Existing in Dropdown.Values do
                    if Existing == Val then
                        return true
                    end
                end

                return false
            end

            return Dropdown.Values[Val] ~= nil
        end

        function Dropdown:SetValue(Value)
            if Info.Multi then
                if typeof(Value) == "string" then
                    Value = if Value == "" then {} else { [Value] = true }
                end

                local Table = {}

                for Val, Active in Value or {} do
                    if typeof(Active) ~= "boolean" then
                        if ValueExists(Active) then
                            Table[Active] = true
                        end
                    elseif Active and ValueExists(Val) then
                        Table[Val] = true
                    end
                end

                Dropdown.Value = Table
            else
                if ValueExists(Value) then
                    Dropdown.Value = Value
                elseif not Value then
                    Dropdown.Value = nil
                end
            end

            Dropdown:Display()
            for _, Row in Pool do
                Row:UpdateButton()
            end

            if not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            Dropdown:RunChanged()
        end

        function Dropdown:SetValues(Values)
            Dropdown.Values = Values

            local Changed = false
            if Info.Multi then
                for Val in Dropdown.Value do
                    if not ValueExists(Val) then
                        Dropdown.Value[Val] = nil
                        Changed = true
                    end
                end

            elseif Dropdown.Value ~= nil and not ValueExists(Dropdown.Value) then
                Dropdown.Value = nil
                Changed = true
            end

            Dropdown:BuildDropdownList()
            Dropdown:Display()

            if Changed and not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if Changed then
                Dropdown:RunChanged()
            end
        end

        function Dropdown:AddValues(Values)
            if typeof(Values) ~= "table" and typeof(Values) ~= "string" then
                return
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            if IsDictionary then
                if typeof(Values) == "string" then
                    Dropdown.Values[Values] = Values

                elseif IsSequentialArray(Values) then
                    for _, Val in Values do
                        Dropdown.Values[Val] = Val
                    end

                else
                    for Key, Val in Values do
                        Dropdown.Values[Key] = Val
                    end
                end
            else
                if typeof(Values) == "table" then
                    for _, Val in Values do
                        table.insert(Dropdown.Values, Val)
                    end
                else
                    table.insert(Dropdown.Values, Values)
                end
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabledValues(DisabledValues)
            Dropdown.DisabledValues = DisabledValues
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddDisabledValues(DisabledValues)
            if typeof(DisabledValues) == "table" then
                for _, val in DisabledValues do
                    table.insert(Dropdown.DisabledValues, val)
                end
            elseif typeof(DisabledValues) == "string" then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            Dropdown.ValueImages = ValueImages
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            for key, val in ValueImages do
                Dropdown.ValueImages[key] = val
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            MenuTable:Close()
            DisplayButton.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()
            Library:UpdateAddons(Dropdown)

            Library:UpdateDependencyBoxes()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible

            if not Visible and MenuTable.Active then
                MenuTable:Close()
            end
            Holder.Visible = Dropdown.Visible
            Groupbox:Resize()
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text
            Label.Text = Text and Text or ""
            Label.Visible = Text ~= nil and Text ~= ""
            FitDropdown()
            Groupbox:Resize()
        end

        function Dropdown:SetDragSelect(Value: boolean)
            if not Info.Multi or Library.IsMobile then
                Value = false
            end

            Dropdown.DragSelect = Value == true
            Dropdown:BuildDropdownList()
        end

        local ToggleDropdown = function()
            if Dropdown.Disabled then
                return
            end

            MenuTable:Toggle()
        end

        table.insert(Dropdown.Connections, DisplayContainer.MouseButton1Click:Connect(ToggleDropdown))
        table.insert(Dropdown.Connections, DisplayButton.MouseButton1Click:Connect(ToggleDropdown))

        if SearchBox then
            table.insert(Dropdown.Connections, SearchBox:GetPropertyChangedSignal("Text"):Connect(Dropdown.BuildDropdownList))
        end

        local Defaults = (function()
            local Resolved = {}
            local Default = Info.Default
            if Default == nil then
                return Resolved
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            local function ResolveOne(Candidate)
                if IsDictionary then
                    return Dropdown.Values[Candidate] ~= nil and Candidate or nil
                end

                for _, Existing in Dropdown.Values do
                    if Existing == Candidate then
                        return Existing
                    end
                end

                return nil
            end

            local DefaultType = typeof(Default)
            if DefaultType == "string" then
                local Value = ResolveOne(Default)
                if Value ~= nil then
                    table.insert(Resolved, Value)
                end

            elseif DefaultType == "table" then
                for _, Candidate in Default do
                    local Value = ResolveOne(Candidate)
                    if Value ~= nil then
                        table.insert(Resolved, Value)
                    end
                end

            elseif Dropdown.Values[Default] ~= nil then
                table.insert(Resolved, IsDictionary and Default or Dropdown.Values[Default])
            end

            return Resolved
        end)()

        for _, SelectValue in Defaults do
            if Info.Multi then
                Dropdown.Value[SelectValue] = true
            else
                Dropdown.Value = SelectValue
                break
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, DisplayContainer)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList()
        Groupbox:Resize()

        Dropdown.Holder = Holder
        Dropdown.Label = Label
        Dropdown.Container = DisplayContainer

        Dropdown.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Dropdown)

        Dropdown.Default = Defaults
        Dropdown.DefaultValues = Dropdown.Values

        Options[Idx] = Dropdown

        function Dropdown:Destroy()
            Dropdown.Destroyed = true

            StopDragSelect()

            if Dropdown.Connections then
                for _, Connection in Dropdown.Connections do
                    Connection:Disconnect()
                end
            end

            if Dropdown.Addons then
                for Index = #Dropdown.Addons, 1, -1 do
                    local Addon = table.remove(Dropdown.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable:Destroy()
            end

            UnregisterCorner(DropdownCorner)
            for _, Row in Pool do
                UnregisterCorner(Row.Corner)
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Dropdown)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Dropdown
    end

    --// Always-open selectable list, e.g. a config browser. Value is the selected entry (or nil).
    function Funcs:AddListBox(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.ListBox)

        local Groupbox = self
        local Container = Groupbox.Container

        local ListBox = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Values = Info.Values,
            Value = Info.Default,

            Callback = Info.Callback,
            Changed = Info.Changed,
            FormatListValue = Info.FormatListValue,

            AllowNull = Info.AllowNull,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "ListBox",
        }

        local LabelHeight = Info.Text and 18 or 0

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, LabelHeight + Info.Height),
            Visible = ListBox.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Size = UDim2.new(1, 0, 0, 15),
            Text = Info.Text or "",
            TextSize = 12,
            TextTransparency = 0.14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = Info.Text ~= nil and Info.Text ~= "",
            Parent = Holder,
        })

        local Box = New("ScrollingFrame", {
            AnchorPoint = Vector2.new(0, 1),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromScale(0, 1),
            ScrollBarImageColor3 = "MutedFontColor",
            ScrollBarImageTransparency = 0.65,
            ScrollBarThickness = 2,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Parent = Holder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 0.22,
            Parent = Box,
        })
        local BoxCorner = RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Box,
        }), true)
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            PaddingLeft = UDim.new(0, 5),
            PaddingRight = UDim.new(0, 7),
            PaddingTop = UDim.new(0, 5),
            Parent = Box,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 2),
            Parent = Box,
        })

        local EmptyLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 24),
            Text = Info.Placeholder,
            TextColor3 = "MutedFontColor",
            TextSize = 12,
            Visible = false,
            Parent = Box,
        })

        local Rows = {}

        local function StyleRow(Row, Hovered: boolean?)
            local Selected = ListBox.Value == Row.Value
            if Row.AccentBar then
                Row.AccentBar.Visible = Selected
            end

            TweenService:Create(Row.Button, Library.HoverTweenInfo, {
                BackgroundTransparency = if Selected then 0.15 elseif Hovered then 0.5 else 1,
                TextTransparency = if ListBox.Disabled then 0.56 elseif Selected then 0 elseif Hovered then 0.12 else 0.35,
            }):Play()
        end

        function ListBox:Display()
            if Library.Unloaded then
                return
            end

            for _, Row in Rows do
                StyleRow(Row)
            end
        end

        function ListBox:UpdateColors()
            ListBox:Display()
        end

        function ListBox:OnChanged(Func)
            ListBox.Changed = Func
        end

        function ListBox:RunChanged()
            if ListBox.Disabled then
                return
            end
            Library:SafeCallback(ListBox.Callback, ListBox.Value)
            Library:SafeCallback(ListBox.Changed, ListBox.Value)
        end

        function ListBox:SetValue(Value)
            if Value ~= nil and not table.find(ListBox.Values, Value) then
                Value = nil
            end

            ListBox.Value = Value
            ListBox:Display()
            ListBox:RunChanged()
        end

        function ListBox:SetValues(Values)
            ListBox.Values = Values or {}

            for _, Row in Rows do
                UnregisterCorner(Row.Corner)
                Row.Button:Destroy()
            end
            table.clear(Rows)

            for Index, Value in ListBox.Values do
                local Text = tostring(Value)
                if typeof(ListBox.FormatListValue) == "function" then
                    Text = tostring(ListBox.FormatListValue(Value))
                end

                local Button = New("TextButton", {
                    BackgroundColor3 = "HoverColor",
                    BackgroundTransparency = 1,
                    LayoutOrder = Index,
                    Size = UDim2.new(1, 0, 0, 24),
                    Text = Text,
                    TextSize = 12,
                    TextTransparency = 0.35,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Box,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 8),
                    Parent = Button,
                })
                local RowCorner = RegisterCorner(New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                }), true)
                local AccentBar = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = "ModuleAccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, -10, 0.5, 0),
                    Size = UDim2.fromOffset(2, 12),
                    Visible = false,
                    Parent = Button,
                })
                New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = AccentBar })

                local Row = { Button = Button, Value = Value, Corner = RowCorner, AccentBar = AccentBar }
                table.insert(Rows, Row)

                Button.MouseEnter:Connect(function()
                    if not ListBox.Disabled then
                        StyleRow(Row, true)
                    end
                end)
                Button.MouseLeave:Connect(function()
                    StyleRow(Row)
                end)
                Button.MouseButton1Click:Connect(function()
                    if ListBox.Disabled then
                        return
                    end

                    if ListBox.Value == Value then
                        if ListBox.AllowNull then
                            ListBox:SetValue(nil)
                        end
                        return
                    end

                    ListBox:SetValue(Value)
                end)
            end

            EmptyLabel.Visible = #ListBox.Values == 0

            local ClearedSelection = false
            if ListBox.Value ~= nil and not table.find(ListBox.Values, ListBox.Value) then
                ListBox.Value = nil
                ClearedSelection = true
            end
            ListBox:Display()
            if ClearedSelection then
                ListBox:RunChanged()
            end
        end

        function ListBox:SetDisabled(Disabled: boolean)
            ListBox.Disabled = Disabled
            Box.ScrollingEnabled = not Disabled
            Label.TextTransparency = Disabled and 0.56 or 0.14
            ListBox:Display()
        end

        function ListBox:SetVisible(Visible: boolean)
            ListBox.Visible = Visible
            Holder.Visible = Visible
            Groupbox:Resize()
        end

        function ListBox:SetText(Text: string?)
            ListBox.Text = Text
            local HasText = typeof(Text) == "string" and Text ~= ""
            Label.Text = HasText and Text or ""
            Label.Visible = HasText
            Holder.Size = UDim2.new(1, 0, 0, (HasText and 20 or 0) + Info.Height)
            Groupbox:Resize()
        end

        function ListBox:Destroy()
            ListBox.Destroyed = true

            for _, Connection in ListBox.Connections do
                Connection:Disconnect()
            end

            for _, Row in Rows do
                UnregisterCorner(Row.Corner)
            end
            table.clear(Rows)
            UnregisterCorner(BoxCorner)

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, ListBox)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        ListBox:SetValues(ListBox.Values)
        ListBox:SetDisabled(ListBox.Disabled)
        Groupbox:Resize()

        ListBox.Holder = Holder
        table.insert(Groupbox.Elements, ListBox)

        ListBox.Default = ListBox.Value
        Options[Idx] = ListBox

        return ListBox
    end

    function Funcs:AddViewport(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Viewport)

        local Groupbox = self
        local Container = Groupbox.Container

        local Dragging, Pinching = false, false
        local LastMousePos, LastPinchDist = nil, 0

        local ViewportObject = Info.Object
        if Info.Clone and typeof(Info.Object) == "Instance" then
            if Info.Object.Archivable then
                ViewportObject = ViewportObject:Clone()
            else
                Info.Object.Archivable = true
                ViewportObject = ViewportObject:Clone()
                Info.Object.Archivable = false
            end
        end

        local OwnsCamera = Info.Camera == nil
        local Viewport = {
            Connections = {},
            Destroyed = false,

            Object = ViewportObject :: PVInstance,
            Camera = if OwnsCamera then Instance.new("Camera") else Info.Camera,
            Interactive = Info.Interactive,
            AutoFocus = Info.AutoFocus,
            Visible = Info.Visible,
            Type = "Viewport",
        }

        assert(
            typeof(Viewport.Object) == "Instance" and (Viewport.Object:IsA("BasePart") or Viewport.Object:IsA("Model")),
            "Instance must be a BasePart or Model."
        )

        assert(
            typeof(Viewport.Camera) == "Instance" and Viewport.Camera:IsA("Camera"),
            "Camera must be a valid Camera instance."
        )

        local function GetModelSize(model)
            if model:IsA("BasePart") then
                return model.Size
            end

            return select(2, model:GetBoundingBox())
        end

        local function FocusCamera()
            local ModelSize = GetModelSize(Viewport.Object)
            local MaxExtent = math.max(ModelSize.X, ModelSize.Y, ModelSize.Z)
            local CameraDistance = MaxExtent * 2
            local ModelPosition = (Viewport.Object :: PVInstance):GetPivot().Position

            Viewport.Camera.CFrame = CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition)
        end

        local function GetPivotPosition()
            return (Viewport.Object :: PVInstance):GetPivot().Position
        end

        local function OrbitCamera(Yaw: number, Pitch: number)
            local Position = GetPivotPosition()
            local Camera = Viewport.Camera

            local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), Yaw)
            Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

            local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, Pitch)
            local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

            if PitchedCFrame.UpVector.Y > 0.1 then
                Camera.CFrame = PitchedCFrame
            end
        end

        local function ZoomCamera(Amount: number)
            Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * Amount
        end

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Viewport.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "BackgroundColor",
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        local BoxCorner = RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Box,
        }), true)
        New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 0.22,
            Parent = Box,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local ViewportFrame = New("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Box,
            CurrentCamera = Viewport.Camera,
            Active = Viewport.Interactive,
        })

        local function SetParentSidesScroll(Enabled: boolean)
            local TabRef = Groupbox and Groupbox.Tab
            if TabRef and TabRef.Sides then
                for _, Side in TabRef.Sides do
                    if Side and Side.Parent then
                        Side.ScrollingEnabled = Enabled
                    end
                end
            end
        end

        table.insert(Viewport.Connections, ViewportFrame.MouseEnter:Connect(function()
            if not Viewport.Interactive then
                return
            end

            SetParentSidesScroll(false)
        end))

        table.insert(Viewport.Connections, ViewportFrame.MouseLeave:Connect(function()
            if not Viewport.Interactive then
                return
            end

            SetParentSidesScroll(true)
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputBegan:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 or (input.UserInputType == Enum.UserInputType.Touch and not Pinching) then
                Dragging = true
                LastMousePos = input.Position
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputEnded:Connect(function(input)
            if Library.Unloaded or Viewport.Destroyed then
                return
            end

            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputChanged:Connect(function(input)
            if Library.Unloaded or Viewport.Destroyed then
                return
            end

            if not Viewport.Interactive or not Dragging or Pinching then
                return
            end

            if
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            then
                local MouseDelta = input.Position - LastMousePos
                LastMousePos = input.Position

                OrbitCamera(-MouseDelta.X * 0.01, -MouseDelta.Y * 0.01)
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputChanged:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseWheel then
                ZoomCamera(input.Position.Z * 2)
            end
        end))

        table.insert(Viewport.Connections, UserInputService.TouchPinch:Connect(function(touchPositions, _, _, state)
            if Library.Unloaded or Viewport.Destroyed then
                return
            end

            if not Viewport.Interactive or #touchPositions < 2 or not Library:MouseIsOverFrame(ViewportFrame, touchPositions[1]) then
                return
            end

            if state == Enum.UserInputState.Begin then
                Pinching = true
                Dragging = false
                LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
            elseif state == Enum.UserInputState.Change then
                local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
                local delta = (currentDist - LastPinchDist) * 0.1
                LastPinchDist = currentDist
                ZoomCamera(delta)
            elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
                Pinching = false
            end
        end))

        ;(Viewport.Object :: PVInstance).Parent = ViewportFrame
        if Viewport.AutoFocus then
            FocusCamera()
        end

        function Viewport:SetObject(Object: Instance, Clone: boolean?)
            assert(Object, "Object cannot be nil.")

            local FinalObject = Object
            if Clone then
                if Object.Archivable then
                    FinalObject = Object:Clone()
                else
                    Object.Archivable = true
                    FinalObject = Object:Clone()
                    Object.Archivable = false
                end
            end

            if Viewport.Object then
                Viewport.Object:Destroy()
            end

            Viewport.Object = FinalObject :: PVInstance
            ;(Viewport.Object :: PVInstance).Parent = ViewportFrame

            Groupbox:Resize()
        end

        function Viewport:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Viewport:Focus()
            if not Viewport.Object then
                return
            end

            FocusCamera()
        end

        function Viewport:SetCamera(Camera: Instance)
            assert(
                Camera and typeof(Camera) == "Instance" and Camera:IsA("Camera"),
                "Camera must be a valid Camera instance."
            )

            Viewport.Camera = Camera
            ViewportFrame.CurrentCamera = Camera
        end

        function Viewport:SetCameraCFrame(NewCFrame: CFrame)
            assert(typeof(NewCFrame) == "CFrame", "CFrame must be a valid CFrame.")

            Viewport.Camera.CFrame = NewCFrame
        end

        function Viewport:GetCameraCFrame(): CFrame
            return Viewport.Camera.CFrame
        end

        function Viewport:Rotate(Yaw: number, Pitch: number?)
            if not Viewport.Object then
                return
            end

            OrbitCamera(math.rad(Yaw or 0), math.rad(Pitch or 0))
        end

        function Viewport:Zoom(Amount: number)
            assert(typeof(Amount) == "number", "Amount must be a number.")

            ZoomCamera(Amount)
        end

        function Viewport:LookAt(Target: Vector3?)
            if not Target and not Viewport.Object then
                return
            end

            Viewport.Camera.CFrame = CFrame.lookAt(Viewport.Camera.CFrame.Position, Target or GetPivotPosition())
        end

        function Viewport:SetDistance(Distance: number)
            assert(typeof(Distance) == "number" and Distance > 0, "Distance must be greater than 0.")
            if not Viewport.Object then
                return
            end

            local Position = GetPivotPosition()
            local Offset = Viewport.Camera.CFrame.Position - Position
            local Direction = Offset.Magnitude > 0 and Offset.Unit or -Viewport.Camera.CFrame.LookVector

            Viewport.Camera.CFrame = CFrame.lookAt(Position + Direction * Distance, Position)
        end

        function Viewport:GetDistance(): number
            if not Viewport.Object then
                return 0
            end

            return (Viewport.Camera.CFrame.Position - GetPivotPosition()).Magnitude
        end

        function Viewport:SetFieldOfView(FieldOfView: number)
            assert(typeof(FieldOfView) == "number", "FieldOfView must be a number.")

            Viewport.Camera.FieldOfView = math.clamp(FieldOfView, 1, 120)
        end

        function Viewport:SetInteractive(Interactive: boolean)
            Viewport.Interactive = Interactive
            ViewportFrame.Active = Interactive
        end

        function Viewport:SetVisible(Visible: boolean)
            Viewport.Visible = Visible

            Holder.Visible = Viewport.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Viewport.Holder = Holder
        Viewport.ViewportFrame = ViewportFrame
        table.insert(Groupbox.Elements, Viewport)

        Options[Idx] = Viewport

        function Viewport:Destroy()
            Viewport.Destroyed = true
            SetParentSidesScroll(true)

            if Viewport.Connections then
                for _, Connection in Viewport.Connections do
                    Connection:Disconnect()
                end
            end

            UnregisterCorner(BoxCorner)

            if OwnsCamera and Viewport.Camera then
                Viewport.Camera:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Viewport)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Viewport
    end

    function Funcs:AddImage(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Image)

        local Groupbox = self
        local Container = Groupbox.Container

        local Image = {
            Connections = {},
            Destroyed = false,

            Image = Info.Image,
            Color = Info.Color,
            RectOffset = Info.RectOffset,
            RectSize = Info.RectSize,
            Height = Info.Height,
            ScaleType = Info.ScaleType,
            Transparency = Info.Transparency,
            BackgroundTransparency = Info.BackgroundTransparency,

            Visible = Info.Visible,
            Type = "Image",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Image.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = Image.BackgroundTransparency,
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        local BoxCorner = RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Box,
        }), true)
        New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 0.22,
            Parent = Box,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local Icon = Library:GetCustomIcon(Image.Image)
        assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        local ImageLabel = New("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ImageTransparency = Image.Transparency,
            ImageColor3 = Image.Color,
            ScaleType = Image.ScaleType,
            Parent = Box,
        })
        Library:ApplyIcon(ImageLabel, Icon)
        if Image.RectOffset ~= Vector2.zero then
            ImageLabel.ImageRectOffset = Image.RectOffset
        end
        if Image.RectSize ~= Vector2.zero then
            ImageLabel.ImageRectSize = Image.RectSize
        end

        function Image:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Image.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Image:SetImage(NewImage: string)
            assert(typeof(NewImage) == "string", "Image must be a string.")

            local ParsedIcon = Library:GetCustomIcon(NewImage)
            assert(ParsedIcon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            Image.RectOffset = ParsedIcon.ImageRectOffset or Vector2.zero
            Image.RectSize = ParsedIcon.ImageRectSize or Vector2.zero

            Library:ApplyIcon(ImageLabel, ParsedIcon)
            Image.Image = ParsedIcon.Url or NewImage
        end

        function Image:SetColor(Color: Color3)
            assert(typeof(Color) == "Color3", "Color must be a Color3 value.")

            ImageLabel.ImageColor3 = Color
            Image.Color = Color
        end

        function Image:SetRectOffset(RectOffset: Vector2)
            assert(typeof(RectOffset) == "Vector2", "RectOffset must be a Vector2 value.")

            ImageLabel.ImageRectOffset = RectOffset
            Image.RectOffset = RectOffset
        end

        function Image:SetRectSize(RectSize: Vector2)
            assert(typeof(RectSize) == "Vector2", "RectSize must be a Vector2 value.")

            ImageLabel.ImageRectSize = RectSize
            Image.RectSize = RectSize
        end

        function Image:SetScaleType(ScaleType: Enum.ScaleType)
            assert(
                typeof(ScaleType) == "EnumItem" and ScaleType:IsA("ScaleType"),
                "ScaleType must be a valid Enum.ScaleType."
            )

            ImageLabel.ScaleType = ScaleType
            Image.ScaleType = ScaleType
        end

        function Image:SetTransparency(Transparency: number)
            assert(typeof(Transparency) == "number", "Transparency must be a number between 0 and 1.")
            assert(Transparency >= 0 and Transparency <= 1, "Transparency must be between 0 and 1.")

            ImageLabel.ImageTransparency = Transparency
            Image.Transparency = Transparency
        end

        function Image:SetVisible(Visible: boolean)
            Image.Visible = Visible

            Holder.Visible = Image.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Image.Holder = Holder
        Image.ImageLabel = ImageLabel
        table.insert(Groupbox.Elements, Image)

        Options[Idx] = Image

        function Image:Destroy()
            Image.Destroyed = true
            UnregisterCorner(BoxCorner)

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Image)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Image
    end

    function Funcs:AddVideo(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Video)

        local Groupbox = self
        local Container = Groupbox.Container

        local Video = {
            Connections = {},
            Destroyed = false,

            Video = Info.Video,
            Looped = Info.Looped,
            Playing = Info.Playing,
            Volume = Info.Volume,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "Video",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Video.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "BackgroundColor",
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        local BoxCorner = RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Box,
        }), true)
        New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 0.22,
            Parent = Box,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local VideoFrameInstance = New("VideoFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Video = Video.Video,
            Looped = Video.Looped,
            Volume = Video.Volume,
            Parent = Box,
        })

        VideoFrameInstance.Playing = Video.Playing

        function Video:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Video.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Video:SetVideo(NewVideo: string)
            assert(typeof(NewVideo) == "string", "Video must be a string.")

            VideoFrameInstance.Video = NewVideo
            Video.Video = NewVideo
        end

        function Video:SetLooped(Looped: boolean)
            assert(typeof(Looped) == "boolean", "Looped must be a boolean.")

            VideoFrameInstance.Looped = Looped
            Video.Looped = Looped
        end

        function Video:SetVolume(Volume: number)
            assert(typeof(Volume) == "number", "Volume must be a number between 0 and 10.")

            VideoFrameInstance.Volume = Volume
            Video.Volume = Volume
        end

        function Video:SetPlaying(Playing: boolean)
            assert(typeof(Playing) == "boolean", "Playing must be a boolean.")

            VideoFrameInstance.Playing = Playing
            Video.Playing = Playing
        end

        function Video:Play()
            VideoFrameInstance.Playing = true
            Video.Playing = true
        end

        function Video:Pause()
            VideoFrameInstance.Playing = false
            Video.Playing = false
        end

        function Video:SetVisible(Visible: boolean)
            Video.Visible = Visible

            Holder.Visible = Video.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Video.Holder = Holder
        Video.VideoFrame = VideoFrameInstance
        table.insert(Groupbox.Elements, Video)

        Options[Idx] = Video

        function Video:Destroy()
            Video.Destroyed = true

            if Video.Connections then
                for _, Connection in Video.Connections do
                    Connection:Disconnect()
                end
            end

            UnregisterCorner(BoxCorner)

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Video)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Video
    end

    function Funcs:AddUIPassthrough(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.UIPassthrough)

        local Groupbox = self
        local Container = Groupbox.Container

        assert(Info.Instance, "Instance must be provided.")
        assert(
            typeof(Info.Instance) == "Instance" and Info.Instance:IsA("GuiBase2d"),
            "Instance must inherit from GuiBase2d."
        )
        assert(typeof(Info.Height) == "number" and Info.Height > 0, "Height must be a number greater than 0.")

        local Passthrough = {
            Connections = {},
            Destroyed = false,

            Instance = Info.Instance,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "UIPassthrough",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Passthrough.Visible,
            Parent = Container,
        })

        Passthrough.Instance.Parent = Holder

        Groupbox:Resize()

        function Passthrough:SetHeight(Height: number)
            assert(typeof(Height) == "number" and Height > 0, "Height must be a number greater than 0.")

            Passthrough.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Passthrough:SetInstance(Instance: Instance)
            assert(Instance, "Instance must be provided.")
            assert(
                typeof(Instance) == "Instance" and Instance:IsA("GuiBase2d"),
                "Instance must inherit from GuiBase2d."
            )

            if Passthrough.Instance then
                Passthrough.Instance.Parent = nil
            end

            Passthrough.Instance = Instance
            Passthrough.Instance.Parent = Holder
        end

        function Passthrough:SetVisible(Visible: boolean)
            Passthrough.Visible = Visible

            Holder.Visible = Passthrough.Visible
            Groupbox:Resize()
        end

        Passthrough.Holder = Holder
        table.insert(Groupbox.Elements, Passthrough)

        Options[Idx] = Passthrough

        function Passthrough:Destroy()
            Passthrough.Destroyed = true

            if Passthrough.Connections then
                for _, Connection in Passthrough.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Passthrough)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Passthrough
    end

    function Funcs:AddDependencyBox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Container = Groupbox.Container

        local DepboxContainer
        local DepboxList

        do
            DepboxContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            DepboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepboxContainer,
            })
        end

        local Depbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            Holder = DepboxContainer,
            Container = DepboxContainer,

            Elements = {},
            DependencyBoxes = {}
        }

        function Depbox:Resize()
            DepboxContainer.Size = UDim2.new(1, 0, 0, DepboxList.AbsoluteContentSize.Y / Library.DPIScale)
            Groupbox:Resize()
        end

        function Depbox:Update(CancelSearch)
            for _, Dependency in Depbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                end

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    end
                end
            end

            Depbox.Visible = true
            DepboxContainer.Visible = true
            if not Library.Searching then
                task.defer(function()
                    Depbox:Resize()
                end)
            elseif not CancelSearch then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        table.insert(Depbox.Connections, DepboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not Depbox.Visible then
                return
            end

            Depbox:Resize()
        end))

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            Depbox.Dependencies = Dependencies
            Depbox:Update()
        end

        table.insert(Depbox.Connections, DepboxContainer:GetPropertyChangedSignal("Visible"):Connect(function()
            Depbox:Resize()
        end))

        setmetatable(Depbox, BaseGroupbox)

        table.insert(Groupbox.DependencyBoxes, Depbox)
        table.insert(Library.DependencyBoxes, Depbox)

        function Depbox:Destroy()
            Depbox.Destroyed = true

            if Depbox.Connections then
                for _, Connection in Depbox.Connections do
                    Connection:Disconnect()
                end
            end

            for Index = #Depbox.Elements, 1, -1 do
                local Element = Depbox.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(Depbox.Elements)

            for Index = #Depbox.DependencyBoxes, 1, -1 do
                local SubDepbox = Depbox.DependencyBoxes[Index]
                if SubDepbox and SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end
            table.clear(Depbox.DependencyBoxes)

            if DepboxContainer then
                DepboxContainer:Destroy()
            end

            local ElemIdx = table.find(Groupbox.DependencyBoxes, Depbox)
            if ElemIdx then
                table.remove(Groupbox.DependencyBoxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, Depbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return Depbox
    end

    function Funcs:AddDependencyGroupbox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Tab = Groupbox.Tab
        local BoxHolder = Groupbox.BoxHolder

        local DepGroupboxContainer
        local DepGroupboxList

        local DepGroupboxCorner
        do
            DepGroupboxContainer = New("Frame", {
                BackgroundColor3 = "SurfaceColor",
                Size = UDim2.fromScale(1, 0),
                Visible = false,
                Parent = BoxHolder,
            })
            DepGroupboxCorner = RegisterCorner(New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = DepGroupboxContainer,
            }), false)
            Library:AddOutline(DepGroupboxContainer, 0.24)

            DepGroupboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepGroupboxContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 10),
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 12),
                PaddingTop = UDim.new(0, 10),
                Parent = DepGroupboxContainer,
            })
        end

        local DepGroupbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            BoxHolder = BoxHolder,
            Holder = DepGroupboxContainer,
            Container = DepGroupboxContainer,

            Tab = Tab,
            Elements = {},
            DependencyBoxes = {},
        }

        function DepGroupbox:Resize()
            if DepGroupbox.Destroyed then
                return
            end
            DepGroupboxContainer.Size = UDim2.new(1, 0, 0, (DepGroupboxList.AbsoluteContentSize.Y / math.max(Library.DPIScale, 0.01)) + 20)
            if Groupbox.RefreshBoxHolderLayout then
                Groupbox.RefreshBoxHolderLayout()
            end
        end

        table.insert(DepGroupbox.Connections, DepGroupboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not DepGroupbox.Visible or DepGroupbox.Destroyed then
                return
            end
            DepGroupbox:Resize()
        end))

        function DepGroupbox:Update(CancelSearch)
            for _, Dependency in DepGroupbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                end

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    end
                end
            end

            DepGroupbox.Visible = true
            if not Library.Searching then
                DepGroupboxContainer.Visible = true
                DepGroupbox:Resize()
            elseif not CancelSearch then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function DepGroupbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            DepGroupbox.Dependencies = Dependencies
            DepGroupbox:Update()
        end

        setmetatable(DepGroupbox, BaseGroupbox)

        table.insert(Tab.DependencyGroupboxes, DepGroupbox)
        table.insert(Library.DependencyBoxes, DepGroupbox :: any)

        function DepGroupbox:Destroy()
            DepGroupbox.Destroyed = true

            if DepGroupbox.Connections then
                for _, Connection in DepGroupbox.Connections do
                    Connection:Disconnect()
                end
            end

            for Index = #DepGroupbox.Elements, 1, -1 do
                local Element = DepGroupbox.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(DepGroupbox.Elements)

            for Index = #DepGroupbox.DependencyBoxes, 1, -1 do
                local SubDepbox = DepGroupbox.DependencyBoxes[Index]
                if SubDepbox and SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end
            table.clear(DepGroupbox.DependencyBoxes)

            UnregisterCorner(DepGroupboxCorner)

            if DepGroupboxContainer then
                DepGroupboxContainer:Destroy()
            end

            local ElemIdx = table.find(Tab.DependencyGroupboxes, DepGroupbox)
            if ElemIdx then
                table.remove(Tab.DependencyGroupboxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, DepGroupbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return DepGroupbox
    end

    BaseGroupbox.__index = Funcs
    BaseGroupbox.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

function Library:SetFont(FontFace)
    if typeof(FontFace) == "EnumItem" then
        FontFace = Font.fromEnum(FontFace :: any)
    end

    Library.Scheme.Font = FontFace
    Library:UpdateColorsUsingRegistry()

    for _, Label in Labels do
        if Label.DoesWrap then
            Label:Display()
            Label.Parent:Resize()
        end
    end

    if Library.Window and Library.Window.RefreshTitleSize then
        Library.Window:RefreshTitleSize()
    end
end

function Library:SetBackgroundImage(Image: string | number)
    assert(typeof(Image) == "string" or typeof(Image) == "number", "Expected string/number got " .. typeof(Image))

    Library.Scheme.BackgroundImage = Image
    if Library.Window then
        Library.Window:SetBackgroundImage(Image)
    end

    Library:UpdateColorsUsingRegistry()
end

function Library:UpdateNotificationPositions(Snap: boolean?)
    local IsLeft = Library.NotifySide:lower() == "left"
    local XScale = IsLeft and 0 or 1
    local RunningY = 0

    for _, FakeBackground in NotifyOrder do
        local Data = Library.Notifications[FakeBackground]
        if not (Data and FakeBackground.Parent) then continue end

        local Target = UDim2.new(XScale, 0, 0, RunningY)
        if Snap or not Data.PositionInitialized then
            FakeBackground.Position = Target
            Data.PositionInitialized = true

        elseif FakeBackground.Position ~= Target then
            TweenService:Create(FakeBackground, Library.NotifyTweenInfo, {
                Position = Target,
            }):Play()
        end

        RunningY = RunningY + FakeBackground.AbsoluteSize.Y / Library.DPIScale + 8
    end
end

function Library:SetNotifySide(Side: string)
    Library.NotifySide = Side

    local IsLeft = Side:lower() == "left"
    if IsLeft then
        NotificationArea.AnchorPoint = Vector2.new(0, 0)
        NotificationArea.Position = UDim2.fromOffset(6, 6)
    else
        NotificationArea.AnchorPoint = Vector2.new(1, 0)
        NotificationArea.Position = UDim2.new(1, -6, 0, 6)
    end

    for FakeBackground in Library.Notifications do
        if not (FakeBackground and FakeBackground.Parent) then continue end
        FakeBackground.AnchorPoint = if IsLeft then Vector2.new(0, 0) else Vector2.new(1, 0)
    end

    if Library.UpdateNotificationPositions then
        Library:UpdateNotificationPositions(true)
    end
end

function Library:Notify(...)
    local Data = {}
    local Info = select(1, ...)

    if typeof(Info) == "table" then
        Data.Title = if Info.Title ~= nil then tostring(Info.Title) else nil
        Data.TitleColor = Info.TitleColor

        Data.Description = if Info.Description ~= nil then tostring(Info.Description) else nil
        Data.DescriptionColor = Info.DescriptionColor

        Data.Time = Info.Time or 5
        Data.SoundId = Info.SoundId
        Data.Steps = Info.Steps
        Data.Persist = Info.Persist

        Data.Callback = typeof(Info.Callback) == "function" and Info.Callback or nil
        Data.Closable = Info.Closable == true

        Data.Icon = Info.Icon
        Data.BigIcon = Info.BigIcon
        Data.IconColor = Info.IconColor

        Data.Volume = tonumber(Info.Volume) or 3
    else
        Data.Description = tostring(Info)
        Data.Time = select(2, ...) or 5
        Data.SoundId = select(3, ...)
        Data.Volume = select(4, ...) or 3
    end
    Data.Destroyed = false

    local DeletedInstance = false
    local DeleteConnection = nil
    if typeof(Data.Time) == "Instance" then
        DeleteConnection = Data.Time.Destroying:Connect(function()
            DeletedInstance = true

            DeleteConnection:Disconnect()
            DeleteConnection = nil
        end)
    end

    local FakeBackground = New("Frame", {
        AnchorPoint = Library.NotifySide:lower() == "left" and Vector2.new(0, 0) or Vector2.new(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 0),
        Visible = false,
        Parent = NotificationArea,
    })

    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "SurfaceColor",
        ClipsDescendants = true,
        Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -8, 0, 0) or UDim2.new(1, 8, 0, 0),
        Size = UDim2.new(1, 0, 0, 0),
        ZIndex = 5,
        Parent = FakeBackground,
    })
    local HolderCorner = RegisterCorner(New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius),
        Parent = Holder,
    }), false)
    Library:AddOutline(Holder, 0.16)
    New("Frame", {
        BackgroundColor3 = Data.IconColor or "AccentColor",
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 2, 1, 0),
        ZIndex = 6,
        Parent = Holder,
    })

    local ContentHolder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 6),
        Parent = ContentHolder,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 10),
        Parent = ContentHolder,
    })

    local CloseButton
    if Data.Closable then
        CloseButton = Library:CreateIcon(CloseIcon, {
            AnchorPoint = Vector2.new(1, 0),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.new(1, -10, 0, 10),
            Size = UDim2.fromOffset(13, 13),
            ZIndex = 6,
            Parent = Holder,
        }, true)

        CloseButton.MouseEnter:Connect(function()
            TweenService:Create(CloseButton, Library.HoverTweenInfo, {
                ImageTransparency = 0,
            }):Play()
        end)
        CloseButton.MouseLeave:Connect(function()
            TweenService:Create(CloseButton, Library.HoverTweenInfo, {
                ImageTransparency = 0.5,
            }):Play()
        end)
        CloseButton.MouseButton1Click:Connect(function()
            Data:Destroy("user")
        end)
    end

    local ContentContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = ContentHolder,
    })

    if Data.BigIcon then
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = ContentContainer,
        })
    end

    local BigIconLabel
    if Data.BigIcon then
        local ParsedIcon = Library:GetCustomIcon(Data.BigIcon)
        if ParsedIcon then
            BigIconLabel = Library:CreateIcon(ParsedIcon, {
                Size = UDim2.fromOffset(24, 24),
                ImageColor3 = Data.IconColor or "AccentColor",
                Parent = ContentContainer,
            })
        end
    end

    local TextContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = ContentContainer,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = TextContainer,
    })

    local TitleContainer
    if Data.Title then
        TitleContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            Parent = TextContainer,
        })
    end

    local IconLabel
    if Data.Icon and TitleContainer then
        local ParsedIcon = Library:GetCustomIcon(Data.Icon)
        if ParsedIcon then
            IconLabel = Library:CreateIcon(ParsedIcon, {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 1),
                Size = UDim2.fromOffset(15, 15),
                ImageColor3 = Data.IconColor or "FontColor",
                Parent = TitleContainer,
            })
        end
    end

    local Title
    local Desc
    local TitleX = 0
    local DescX = 0

    local TimerFill

    if Data.Title then
        Title = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, (IconLabel and 21 or 0), 0.5, 0),
            Size = UDim2.fromScale(0, 0),
            FontFace = "FontBold",
            Text = Data.Title,
            TextColor3 = Data.TitleColor or "FontColor",
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextWrapped = true,
            Parent = TitleContainer,
        })
    end

    if Data.Description then
        Desc = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Text = Data.Description,
            TextColor3 = Data.DescriptionColor or (Data.Title and "MutedFontColor" or "FontColor"),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = TextContainer,
        })
    end

    function Data:Resize()
        local ExtraWidth = BigIconLabel and 32 or 0
        local IconWidth = IconLabel and 21 or 0
        local CloseWidth = Data.Closable and 20 or 0
        local MaxTextWidth = math.max(
            40,
            (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 32 - ExtraWidth - CloseWidth
        )

        if Title then
            local X, Y = Library:GetTextBounds(Title.Text, Title.FontFace, Title.TextSize, MaxTextWidth - IconWidth)
            Title.Size = UDim2.fromOffset(X, Y)
            TitleX = X + IconWidth
            TitleContainer.Size = UDim2.fromOffset(TitleX, math.max(Y, IconLabel and 16 or 0))
        end

        if Desc then
            local X, Y = Library:GetTextBounds(Desc.Text, Desc.FontFace, Desc.TextSize, MaxTextWidth)
            Desc.Size = UDim2.fromOffset(X, Y)
            DescX = X
        end

        FakeBackground.Size = UDim2.fromOffset(math.max(TitleX, DescX) + 32 + ExtraWidth + CloseWidth, 0)

        if Library.Notifications[FakeBackground] then
            task.defer(function()
                if Data.Destroyed or not FakeBackground.Parent then
                    return
                end

                if FakeBackground.AbsoluteSize.Y <= 0 then
                    task.defer(function()
                        if Data.Destroyed or not FakeBackground.Parent then
                            return
                        end

                        Library:UpdateNotificationPositions(true)
                    end)
                    return
                end

                Library:UpdateNotificationPositions(true)
            end)
        end
    end

    function Data:ChangeTitle(Text)
        if Title then
            Data.Title = tostring(Text)
            Title.Text = Data.Title
            Data:Resize()
        end
    end

    function Data:ChangeDescription(Text)
        if Desc then
            Data.Description = tostring(Text)
            Desc.Text = Data.Description
            Data:Resize()
        end
    end

    function Data:ChangeStep(NewStep)
        if TimerFill and Data.Steps then
            NewStep = math.clamp(NewStep or 0, 0, Data.Steps)
            TweenService:Create(TimerFill, Library.GlideTweenInfo, {
                Size = UDim2.fromScale(NewStep / Data.Steps, 1),
            }):Play()
        end
    end

    function Data:Destroy(Reason)
        if Data.Destroyed then
            return
        end

        Reason = Reason or "script"
        Data.Destroyed = true

        if Data.Callback then
            pcall(Data.Callback, Reason)
        end

        if typeof(Data.Time) == "Instance" then
            pcall(Data.Time.Destroy, Data.Time)
        end

        if DeleteConnection then
            DeleteConnection:Disconnect()
        end

        if FakeBackground then
            local Idx = table.find(NotifyOrder, FakeBackground)
            if Idx then
                table.remove(NotifyOrder, Idx)
            end
        end

        Library:UpdateNotificationPositions()

        TweenService
            :Create(Holder, Library.NotifyTweenInfo, {
                Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
            })
            :Play()

        UnregisterCorner(HolderCorner)

        task.delay(Library.NotifyTweenInfo.Time, function()
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
        end)
    end

    --// Timer: a hairline pill that drains toward the left (or fills with Steps)
    local TimerHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 4),
        Visible = (Data.Persist ~= true and typeof(Data.Time) ~= "Instance") or typeof(Data.Steps) == "number",
        Parent = ContentHolder,
    })
    local TimerBar = New("Frame", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(0, 1),
        Size = UDim2.new(1, 0, 0, 2),
        Parent = TimerHolder,
    })
    New("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = TimerBar,
    })
    TimerFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        Size = UDim2.fromScale(1, 1),
        Parent = TimerBar,
    })
    New("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = TimerFill,
    })

    if typeof(Data.Time) == "Instance" or typeof(Data.Steps) == "number" then
        TimerFill.Size = UDim2.fromScale(0, 1)
    end
    if Data.SoundId then
        local SoundId = Data.SoundId
        if typeof(SoundId) == "number" then
            SoundId = string.format("rbxassetid://%d", SoundId)
        end

        New("Sound", {
            SoundId = SoundId,
            Volume = tonumber(Data.Volume) or 3,
            PlayOnRemove = true,
            Parent = SoundService,
        }):Destroy()
    end

    Data.Holder = Holder

    table.insert(NotifyOrder, FakeBackground)
    Library.Notifications[FakeBackground] = Data

    Data:Resize()

    FakeBackground.Visible = true
    TweenService:Create(Holder, Library.NotifyTweenInfo, {
        Position = UDim2.fromOffset(0, 0),
    }):Play()

    task.defer(function()
        if not Data.Destroyed then
            Library:UpdateNotificationPositions(true)
        end
    end)

    task.delay(Library.NotifyTweenInfo.Time, function()
        if Data.Persist then
            return
        elseif typeof(Data.Time) == "Instance" then
            repeat
                task.wait()
            until DeletedInstance or Data.Destroyed
        else
            TweenService
                :Create(TimerFill, TweenInfo.new(Data.Time, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                    Size = UDim2.fromScale(0, 1),
                })
                :Play()
            task.wait(Data.Time)
        end

        Data:Destroy("timer")
    end)

    return Data
end

-- Reports come from useful script work, not from the UI render loop.
local function CreateScriptStatusTracker(Timeout, Clock, Schedule, Cancel, Render)
    local State, Detail = "Idle", nil
    local Heartbeats, LastHeartbeat = 0, nil
    local Deadline, Pending, Closed
    local ExplicitStates = { Idle = true, Running = true, Paused = true, Stopped = true, Error = true }

    local function ClearCheck()
        Deadline = nil
        if Pending then
            Cancel(Pending)
            Pending = nil
        end
    end

    local function Check()
        Pending = nil
        if Closed or State ~= "Running" or not Deadline then
            return
        end
        local Remaining = Deadline - Clock()
        if Remaining > 0 then
            Pending = Schedule(Remaining, Check)
        else
            Deadline = nil
            State = "Stale"
            Render(State, Detail, false)
        end
    end

    local function Extend(Now)
        Deadline = Now + Timeout
        if not Pending then
            Pending = Schedule(Timeout, Check)
        end
    end

    local function CleanDetail(Value)
        return if typeof(Value) == "string" then (Value:gsub("[%c]", " ")) else nil
    end

    return {
        Set = function(NextState, NextDetail)
            if Closed or typeof(NextState) ~= "string" or not ExplicitStates[NextState] then
                return false
            end
            if NextState ~= State then
                ClearCheck()
                if NextState == "Idle" or NextState == "Running" then
                    LastHeartbeat = nil
                    Heartbeats = 0
                end
                if NextState == "Running" then
                    Extend(Clock())
                end
            end
            State, Detail = NextState, CleanDetail(NextDetail)
            Render(State, Detail, false)
            return true
        end,
        Beat = function(NextDetail)
            if Closed or (State ~= "Idle" and State ~= "Running" and State ~= "Stale") then
                return false
            end
            State = "Running"
            if NextDetail ~= nil then
                Detail = CleanDetail(NextDetail)
            end
            LastHeartbeat = Clock()
            Heartbeats += 1
            Extend(LastHeartbeat)
            Render(State, Detail, true)
            return true
        end,
        Get = function()
            return {
                State = State,
                Detail = Detail,
                Heartbeats = Heartbeats,
                LastHeartbeatAge = if LastHeartbeat then math.max(0, Clock() - LastHeartbeat) else nil,
            }
        end,
        Destroy = function()
            Closed = true
            ClearCheck()
        end,
    }
end

local function GetIconRailExtent(WindowWidth, CompactWidth, Expanded)
    if not Expanded or CompactWidth == 0 or WindowWidth < 560 then
        return CompactWidth
    end
    return math.max(CompactWidth, math.min(180, math.floor(WindowWidth * 0.22), math.floor(WindowWidth - 350)))
end

local function FitGraphiteHeader(Width, ActionWidth, Padding, ShowSearch)
    local Gap = 8
    local TitleStart = Padding + 2
    local ActionStart = math.max(TitleStart, Width - Padding - ActionWidth)
    local SearchMin = TitleStart + math.min(112, math.floor(Width * 0.36)) + Gap
    local Available = math.max(0, ActionStart - Gap - SearchMin)
    local SearchWidth = if ShowSearch and Available >= 48
        then math.min(Available, math.clamp(math.floor(Width * 0.36), 64, 224))
        else 0
    local SearchLeft = if SearchWidth > 0
        then math.clamp(math.floor((Width - SearchWidth) / 2), SearchMin, ActionStart - Gap - SearchWidth)
        else ActionStart
    local TitleWidth = math.max(0, SearchLeft - Gap - TitleStart)
    return SearchLeft, SearchWidth, TitleWidth
end

local function HasColumnContent(Column)
    for _, Child in Column:GetChildren() do
        if Child:IsA("GuiObject") and Child.Name ~= "ColumnSpacer" and Child.Visible then
            return true
        end
    end
    return false
end

-- A module owns its last usable section. Hidden or destroyed sections cannot win a fallback.
local function GetVisibleSection(Module)
    local First, Remembered, Count = nil, nil, 0
    for _, Section in Module.SubTabs or {} do
        if not Section.Destroyed and Section.Button and Section.Button.Visible then
            Count += 1
            if not First or Section.Button.LayoutOrder < First.Button.LayoutOrder then
                First = Section
            end
            if Section == Module.ActiveSubTab then
                Remembered = Section
            end
        end
    end
    return Remembered or First, Count
end

local function IsWithinTab(Active, Tab)
    while Active do
        if Active == Tab then
            return true
        end
        Active = Active.ParentTab
    end
    return false
end

local function CreateScriptPulse(Parent, Animate)
    local Strip = New("Frame", {
        Name = "FluffyPulse",
        AnchorPoint = Vector2.new(0, 1),
        BackgroundColor3 = "SurfaceColor",
        BackgroundTransparency = 0.25,
        Size = UDim2.new(1, 0, 0, 28),
        ZIndex = 4,
        Parent = Parent,
    })
    New("Frame", {
        BackgroundColor3 = "InlineColor",
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 1),
        Parent = Strip,
    })
    New("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        BackgroundColor3 = "InlineColor",
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        Parent = Strip,
    })
    local State = "Idle"
    local function TraceColor()
        if State == "Running" then
            return GetModuleAccent()
        elseif State == "Error" then
            return Library.Scheme.RedColor
        end
        return GetSchemeValue("MutedFontColor")
    end
    local StatusDot = New("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = TraceColor,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(6, 6),
        Parent = Strip,
    })
    New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = StatusDot })
    local Trace = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(24, 6),
        Size = UDim2.fromOffset(42, 16),
        Parent = Strip,
    })
    local Points = {
        Vector2.new(0, 8), Vector2.new(11, 8), Vector2.new(15, 5), Vector2.new(19, 8),
        Vector2.new(22, 12), Vector2.new(26, 2), Vector2.new(30, 14), Vector2.new(34, 8),
        Vector2.new(42, 8),
    }
    local Segments = {}
    for I = 2, #Points do
        local A, B = Points[I - 1], Points[I]
        local Delta, Midpoint = B - A, (A + B) / 2
        Segments[#Segments + 1] = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = TraceColor,
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(Midpoint.X, Midpoint.Y),
            Rotation = math.deg(math.atan2(Delta.Y, Delta.X)),
            Size = UDim2.fromOffset(Delta.Magnitude + 0.5, 1),
            Parent = Trace,
        })
    end
    local StatusText = New("TextLabel", {
        BackgroundTransparency = 1,
        FontFace = "FontMedium",
        Position = UDim2.fromOffset(74, 0),
        Size = UDim2.new(1, -86, 1, 0),
        Text = "Idle",
        TextSize = 11,
        TextTransparency = 0.1,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Strip,
    })
    local Phase = New("NumberValue", { Value = -2, Parent = Strip })
    local ActiveTween
    local LastFlash = -math.huge
    local Sweep = TweenInfo.new(0.62, Enum.EasingStyle.Linear)
    local function RestTransparency()
        return if State == "Running" then 0.25 else 0.55
    end
    local function ClearFlash()
        if ActiveTween then
            ActiveTween:Cancel()
            ActiveTween:Destroy()
            ActiveTween = nil
        end
    end
    Library:GiveSignal(Phase.Changed:Connect(function(Value)
        local Rest = RestTransparency()
        for Index, Segment in Segments do
            local Highlight = math.max(0, 1 - math.abs(Index - Value) / 1.6)
            Segment.BackgroundTransparency = Rest * (1 - Highlight)
        end
    end))
    Library:OnUnload(ClearFlash)

    local function RefreshPulseColor()
        local Color = TraceColor()
        StatusDot.BackgroundColor3 = Color
        for _, Segment in Segments do
            Segment.BackgroundColor3 = Color
        end
    end

    return Strip, function(NextState, Detail, Heartbeat)
        local Changed = State ~= NextState
        State = NextState
        local Label = if State == "Stale" then "Stale · No heartbeat" else State
        if State == "Stale" and Detail and Detail ~= "" then
            Detail = "Last: " .. Detail
        end
        StatusText.Text = if Detail and Detail ~= "" then Label .. "  ·  " .. Detail else Label
        if Changed then
            LastFlash = -math.huge
            ClearFlash()
            local Color = TraceColor()
            StatusDot.BackgroundColor3 = Color
            for _, Segment in Segments do
                Segment.BackgroundColor3 = Color
                Segment.BackgroundTransparency = RestTransparency()
            end
        end
        local Now = os.clock()
        if Heartbeat and Strip.Visible and Parent.Visible and Animate() and Now - LastFlash >= 0.75 then
            LastFlash = Now
            ClearFlash()
            Phase.Value = -2
            ActiveTween = TweenService:Create(Phase, Sweep, { Value = #Segments + 2 })
            ActiveTween:Play()
        end
    end, RefreshPulseColor
end

function Library:CreateWindow(WindowInfo)
    WindowInfo = Library:Validate(WindowInfo, Templates.Window)
    ActiveModuleAccent = nil
    local ViewportSize: Vector2 = GetViewportSize()
    if RunService:IsStudio() and ViewportSize.X <= 5 and ViewportSize.Y <= 5 then
        repeat
            ViewportSize = GetViewportSize()
            task.wait()
        until ViewportSize.X > 5 and ViewportSize.Y > 5
    end

    local MaxX = math.max(320, ViewportSize.X - 64)
    local MaxY = math.max(240, ViewportSize.Y - 64)

    Library.OriginalMinSize =
        Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), math.min(Library.OriginalMinSize.Y, MaxY))
    Library.MinSize = Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), Library.OriginalMinSize.Y)

    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font :: any)
    end
    WindowInfo.CornerRadius = math.clamp(WindowInfo.CornerRadius, 0, 20)

    local TabButtonsStyle = WindowInfo.TabButtonsStyle

    --// Shell layout: header, tab strip, content, pulse, footer
    local WindowPadding = 12
    --// Top: centered command search over content; the icon rail is independent of legacy Side mode.
    local HeaderRowHeight = 62
    local TabBarHeight = if Library.IsMobile then 42 else 34
    local HeaderHeight = HeaderRowHeight + TabBarHeight
    local FooterHeight = if WindowInfo.TabLayout == "Side" then 0 else 26
    local StatusHeight = if WindowInfo.TabLayout ~= "Side" and WindowInfo.ScriptStatus ~= false then 28 else 0
    local BottomInset = if WindowInfo.TabLayout == "Side" then 10 else (FooterHeight + StatusHeight)
    local SearchWidth = math.max(120, tonumber(WindowInfo.SideTabsWidth) or 172) --// sidebar column width
    local SidebarWidth = SearchWidth
    local HeaderRightX = SidebarWidth + 12
    local ContentTop = if WindowInfo.TabLayout == "Side" then HeaderRowHeight + 6 else HeaderHeight + 8
    local RailWidth = if WindowInfo.IconRail == false then 0 elseif Library.IsMobile then 42 else 52

    --// Grip sits in the footer's corner, inset further as the window corner rounds
    local function GetResizeGripPosition(Radius: number): UDim2
        local Inset = 4 + math.floor(Radius / 4)
        return UDim2.new(1, -Inset, 1, -Inset)
    end

    --// Old Naming \\--
    if WindowInfo.Compact ~= nil then
        WindowInfo.SidebarCompacted = WindowInfo.Compact
    end
    if WindowInfo.SidebarMinWidth ~= nil then
        WindowInfo.MinSidebarWidth = WindowInfo.SidebarMinWidth
    end
    WindowInfo.MinSidebarWidth = math.max(64 + TabButtonsStyle.Padding * 2, WindowInfo.MinSidebarWidth)
    WindowInfo.SidebarCompactWidth = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.SidebarCompactWidth)
    WindowInfo.SidebarCollapseThreshold = math.clamp(WindowInfo.SidebarCollapseThreshold, 0.1, 0.9)
    WindowInfo.CompactWidthActivation = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.CompactWidthActivation)
    WindowInfo.SnapDistance = math.max(0, WindowInfo.SnapDistance)
    WindowInfo.SnapMargin = math.max(0, WindowInfo.SnapMargin)

    Library.CornerRadius = WindowInfo.CornerRadius
    Library:SetNotifySide(WindowInfo.NotifySide)
    Library.Scheme.Font = WindowInfo.Font
    Library.ToggleKeybind = WindowInfo.ToggleKeybind
    Library.GlobalSearch = WindowInfo.GlobalSearch

    Library.Animations = WindowInfo.Animations
    Library.TabTransitionInfo = TweenInfo.new(
        math.max(0, WindowInfo.TabTransitionTime or 0.22),
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    Library.TabSwipeOffset = math.max(1, WindowInfo.TabSwipeOffset or 26)
    Library.TabSwipeFrom = WindowInfo.TabSwipeFrom or "right"

    local MainFrame
    local MainScale
    local DividerLine
    local TitleHolder
    local WindowTitle
    local VersionLabel
    local WindowIcon
    local RightWrapper
    local UsernameLabel
    local BadgeLabel
    local SearchBox
    local SearchPadding, SearchHint
    local CurrentTabInfo
    local CurrentTabLabel
    local CurrentTabDescription
    local ResizeButton
    local Tabs
    local TabsListLayout
    local TabsPadding
    local Container
    local BackgroundImage
    local HasBackgroundImage = false
    local FooterLabel
    local FooterLeftLabel
    local FooterRightLabel
    local TopBar
    local TopSpecular
    local SidebarPanel
    local ProfileCard
    local ProfileHeight = 52
    local FolderButton
    local MinimizeButton
    local TabPicker
    local TabPickerLabel
    local TabPickerMenu
    local CloseTabPicker
    local QuickMenu
    local CloseQuickConfig
    local ToggleSidebarCallback
    local WindowSnapConfig = {
        Enabled = WindowInfo.Snapping,
        Distance = WindowInfo.SnapDistance,
        Margin = WindowInfo.SnapMargin,
        AvoidCoreGui = WindowInfo.SnapAvoidCoreGui,
    }

    local RefreshWindowTitleSize
    local FitTopTabsBounds
    local SyncSubTabStrips
    local StatusStrip, RenderStatus, RefreshPulseColor, RenderIslandStatus
    local IconRail, HeaderDivider
    local RailEntries = {}
    local ModuleAccentPool = {
        false,
        Color3.fromRGB(120, 214, 180),
        Color3.fromRGB(183, 162, 244),
        Color3.fromRGB(126, 184, 240),
        Color3.fromRGB(229, 166, 135),
    }
    local NextModuleAccent = 0
    local NextRailOrder = 0
    local FitRailContent
    local SetRailOpen
    local RailOpen, RailTween, RailHoverToken = false, nil, 0
    local DialogStack = {}

    do
        local KeybindFrame, KeybindContainer, _, KeybindDivider, KeybindLabelPadding = Library:AddDraggableMenu("Keybinds")
        KeybindFrame.AnchorPoint = Vector2.new(0, 0.5)
        KeybindFrame.Position = UDim2.new(0, 6, 0.5, 0)
        KeybindFrame.Visible = false
        KeybindLabelPadding.PaddingRight = UDim.new(0, 34)

        local HeaderButtons = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(0, 22),
            ZIndex = 2,
            Parent = KeybindFrame,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 4),
            Parent = HeaderButtons,
        })

        local SettingsButton = Library:CreateIcon(SettingsIcon, {
            ImageColor3 = "FontColor",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(18, 18),
            Visible = false,
            ZIndex = 2,
            Parent = HeaderButtons,
        }, true)

        local CollapseButton = Library:CreateIcon(ArrowIcon, {
            ImageColor3 = "FontColor",
            LayoutOrder = 2,
            Rotation = 180,
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 2,
            Parent = HeaderButtons,
        }, true)

        local SettingsFrame, SettingsContainer, _, _, SettingsLabelPadding = Library:AddDraggableMenu("Visible Keybinds")
        SettingsFrame.Visible = false
        SettingsLabelPadding.PaddingRight = UDim.new(0, 34)

        local CloseSettingsButton = Library:CreateIcon(CloseIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 2,
            Parent = SettingsFrame,
        }, true)

        local KeybindMenu = {
            VisibilityControl = false,
            Collapsed = false,
            SettingsOpen = false,
            Frame = KeybindFrame,
            Container = KeybindContainer,
            SettingsFrame = SettingsFrame,
            SettingsContainer = SettingsContainer,
        }

        function KeybindMenu:RefreshSettings()
            for _, Child in SettingsContainer:GetChildren() do
                if Child:IsA("GuiObject") and not Child:IsA("UIListLayout") and not Child:IsA("UIPadding") then
                    Child:Destroy()
                end
            end

            for Idx, Option in Options do
                if Option.Type ~= "KeyPicker" or Option.NoUI == true then
                    continue
                end

                local Holder = New("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 16),
                    Text = "",
                    Parent = SettingsContainer,
                })

                local Visible = Option.MenuVisible ~= false
                New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(22, 0),
                    Size = UDim2.fromScale(0, 1),
                    Text = ("[%s] %s (%s)"):format(
                        Option.DisplayValue or Option.Value or "None",
                        Option.Text or tostring(Idx),
                        Option.Mode or "Toggle"
                    ),
                    TextSize = 14,
                    TextTransparency = Visible and 0 or 0.5,
                    Parent = Holder,
                })

                local Checkbox = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = "MainColor",
                    Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Holder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                        Parent = Checkbox,
                    })
                )
                New("UIStroke", {
                    Color = "OutlineColor",
                    Parent = Checkbox,
                })

                Library:CreateIcon(CheckIcon, {
                    ImageColor3 = "FontColor",
                    ImageTransparency = Visible and 0 or 1,
                    Position = UDim2.fromOffset(2, 2),
                    Size = UDim2.new(1, -4, 1, -4),
                    Parent = Checkbox,
                })

                Holder.MouseButton1Click:Connect(function()
                    local Picker = Options[Idx]
                    if not (Picker and Picker.Type == "KeyPicker" and Picker.SetMenuVisibility) then
                        return
                    end

                    Picker:SetMenuVisibility(Picker.MenuVisible == false)
                end)
            end
        end

        function KeybindMenu:SetCollapsed(Collapsed: boolean)
            Collapsed = Collapsed == true
            KeybindMenu.Collapsed = Collapsed

            KeybindContainer.Visible = not Collapsed
            KeybindDivider.Visible = not Collapsed

            if Collapsed then
                local Width = math.max(160, KeybindFrame.AbsoluteSize.X / Library.DPIScale)
                KeybindFrame.AutomaticSize = Enum.AutomaticSize.None
                KeybindFrame.Size = UDim2.fromOffset(Width, 34)
                CollapseButton.Rotation = 0
            else
                KeybindFrame.AutomaticSize = Enum.AutomaticSize.XY
                KeybindFrame.Size = UDim2.fromOffset(0, 0)
                CollapseButton.Rotation = 180
            end
        end

        function KeybindMenu:ToggleCollapsed()
            KeybindMenu:SetCollapsed(not KeybindMenu.Collapsed)
        end

        function KeybindMenu:SetSettingsOpen(Open: boolean)
            Open = Open == true
            if Open and not KeybindMenu.VisibilityControl then
                return
            end

            KeybindMenu.SettingsOpen = Open
            SettingsFrame.Visible = Open

            if Open then
                KeybindMenu:RefreshSettings()

                local Bounds = Floats.AbsoluteSize
                local Pos = KeybindFrame.AbsolutePosition - Floats.AbsolutePosition
                local Size = KeybindFrame.AbsoluteSize
                local SettingsSize = SettingsFrame.AbsoluteSize

                local X = Pos.X + Size.X + 8
                if X + SettingsSize.X > Bounds.X then
                    X = Pos.X - SettingsSize.X - 8
                end

                SettingsFrame.Position = UDim2.fromOffset(
                    math.clamp(X, 0, math.max(0, Bounds.X - SettingsSize.X)),
                    math.clamp(Pos.Y, 0, math.max(0, Bounds.Y - SettingsSize.Y))
                )
            end
        end

        function KeybindMenu:ToggleSettings()
            KeybindMenu:SetSettingsOpen(not KeybindMenu.SettingsOpen)
        end

        function KeybindMenu:SetVisibilityControl(Enabled: boolean)
            Enabled = Enabled == true
            KeybindMenu.VisibilityControl = Enabled
            SettingsButton.Visible = Enabled
            KeybindLabelPadding.PaddingRight = UDim.new(0, Enabled and 56 or 34)

            if not Enabled then
                KeybindMenu:SetSettingsOpen(false)
            end
        end

        function KeybindMenu:Destroy()
            local DraggableIndex = table.find(Library.DraggableElements, SettingsFrame)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end

            SettingsFrame:Destroy()
            KeybindMenu.SettingsFrame = nil
            KeybindMenu.SettingsContainer = nil
            KeybindMenu.SettingsOpen = false
            Library.KeybindMenu = nil
        end

        SettingsButton.MouseButton1Click:Connect(function()
            KeybindMenu:ToggleSettings()
        end)
        CollapseButton.MouseButton1Click:Connect(function()
            KeybindMenu:ToggleCollapsed()
        end)
        CloseSettingsButton.MouseButton1Click:Connect(function()
            KeybindMenu:SetSettingsOpen(false)
        end)

        Library.KeybindFrame = KeybindFrame
        Library.KeybindContainer = KeybindContainer
        Library.KeybindMenu = KeybindMenu

        MainFrame = New("TextButton", {
            BackgroundColor3 = "BackgroundColor",
            Name = "Main",
            Text = "",
            Position = WindowInfo.Position,
            Size = WindowInfo.Size,
            Visible = false,
            Parent = ScreenGui,
        })
        RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = MainFrame,
        }), false)
        MainScale = New("UIScale", {
            Parent = MainFrame,
        })
        table.insert(Library.Scales, MainScale)
        Library:AddOutline(MainFrame, 0.12)

        --// Subtle top catch-light hairline along the top edge of the shell
        TopSpecular = New("Frame", {
            Active = false,
            BackgroundColor3 = "WhiteColor",
            BackgroundTransparency = 0.88,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(WindowInfo.CornerRadius, 0),
            Size = UDim2.new(1, -(WindowInfo.CornerRadius * 2), 0, 1),
            ZIndex = 10,
            Parent = MainFrame,
        })
        New("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.22, 0.15),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(0.78, 0.15),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Parent = TopSpecular,
        })

        --// The sidebar divider only exists so sidebar APIs keep working; tabs live in the top bar
        DividerLine = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            Size = UDim2.fromOffset(0, 0),
            Visible = false,
            Parent = MainFrame,
        })

        local BackgroundIcon = Library:GetCustomIcon(WindowInfo.BackgroundImage)
        HasBackgroundImage = BackgroundIcon ~= nil
        BackgroundImage = New("ImageLabel", {
            Active = false,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            ScaleType = Enum.ScaleType.Crop,
            ZIndex = 0,
            BackgroundTransparency = 1,
            ImageTransparency = 0.82,
            Visible = HasBackgroundImage,
            Parent = MainFrame,
        })
        FillInstance(ImageContent(BackgroundIcon), BackgroundImage)

        RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = BackgroundImage,
        }), false)

        if WindowInfo.Center then
            MainFrame.Position = UDim2.new(0.5, -MainFrame.Size.X.Offset / 2, 0.5, -MainFrame.Size.Y.Offset / 2)
        end

        --// Sidebar panel: lifted smoked column using native left-only corner radii (no overlap seam)
        SidebarPanel = New("Frame", {
            BackgroundColor3 = "SurfaceColor",
            BackgroundTransparency = 0,
            Size = UDim2.new(0, SidebarWidth, 1, 0),
            Parent = MainFrame,
        })
        RegisterSpecificCorner(New("UICorner", {
            TopLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
            TopRightRadius = UDim.new(0, 0),
            BottomRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = SidebarPanel,
        }), { TopLeft = true, BottomLeft = true }, true)
        New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = "InlineColor",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.new(0, 1, 1, 0),
            Parent = SidebarPanel,
        })

        --// Profile footer at bottom of sidebar: flat borderless layout with single top hairline
        ProfileCard = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "SurfaceColor",
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 0, 1, 0),
            Size = UDim2.new(1, 0, 0, 62),
            Parent = SidebarPanel,
        })
        New("Frame", {
            BackgroundColor3 = "InlineColor",
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -24, 0, 1),
            Parent = ProfileCard,
        })
        local AvatarImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = "MainColor",
            Position = UDim2.new(0, 14, 0.5, 0),
            Size = UDim2.fromOffset(34, 34),
            Parent = ProfileCard,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = AvatarImage,
        })
        local ProfileName = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.new(0, 56, 0.5, -14),
            Size = UDim2.new(1, -66, 0, 15),
            Text = LocalPlayer.DisplayName,
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = ProfileCard,
        })
        local ProfileGame = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "Font",
            Position = UDim2.new(0, 56, 0.5, 1),
            Size = UDim2.new(1, -66, 0, 14),
            Text = "",
            TextColor3 = "AccentColor",
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = ProfileCard,
        })
        Library.ProfileName = ProfileName
        Library.ProfileGame = ProfileGame

        task.spawn(function()
            local Ok, Image = pcall(function()
                return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if Ok and Image and AvatarImage.Parent then
                AvatarImage.Image = Image
            end
        end)
        task.spawn(function()
            local GameName
            if game.PlaceId ~= 0 then
                local Ok, Info = pcall(function()
                    local MarketplaceService = game:GetService("MarketplaceService")
                    local GetInfo = (MarketplaceService :: any).GetProductInfoAsync or (MarketplaceService :: any).GetProductInfo
                    return GetInfo(MarketplaceService, game.PlaceId)
                end)
                GameName = Ok and Info and Info.Name or nil
            end
            if ProfileGame.Parent and ProfileGame.Text == "" then
                ProfileGame.Text = GameName or game.Name
            end
        end)

        --// Top Bar \\-
        TopBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, HeaderRowHeight),
            Parent = MainFrame,
        })
        Library:MakeDraggable(MainFrame, TopBar, false, true, WindowSnapConfig)

        --// Title (36x36 rounded-square logo badge + 17px bold title + 12px muted subtitle)
        TitleHolder = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(14, 0),
            Size = UDim2.fromOffset(SidebarWidth - 20, HeaderRowHeight),
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 10),
            Parent = TitleHolder,
        })

        local TitleIconBadge = nil
        if WindowInfo.Icon then
            TitleIconBadge = New("Frame", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Size = UDim2.fromOffset(36, 36),
                Parent = TitleHolder,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 9), Parent = TitleIconBadge })
            WindowIcon = Library:CreateIcon(Library:GetCustomIcon(WindowInfo.Icon), {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                ScaleType = Enum.ScaleType.Crop,
                Size = UDim2.fromScale(1, 1),
                Parent = TitleIconBadge,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 9), Parent = WindowIcon })
        end

        --// Title with the version stacked underneath
        local TitleStack = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Size = UDim2.fromOffset(0, 0),
            Parent = TitleHolder,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 1),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TitleStack,
        })

        WindowTitle = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontBold",
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Text = WindowInfo.Title,
            TextSize = 17,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Parent = TitleStack,
        })

        VersionLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "Font",
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 14),
            Text = "",
            TextColor3 = "MutedFontColor",
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = false,
            Parent = TitleStack,
        })

        RefreshWindowTitleSize = function()
            local IconWidth = 0
            if TitleIconBadge and TitleIconBadge.Visible then
                IconWidth = 36 + 10
            elseif WindowIcon and WindowIcon.Visible then
                IconWidth = WindowIcon.Size.X.Offset + 10
            end

            local Width = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - IconWidth)
            TitleStack.Size = UDim2.fromOffset(Width, 0)
        end
        RefreshWindowTitleSize()
        Library:GiveSignal(TitleHolder:GetPropertyChangedSignal("AbsoluteSize"):Connect(RefreshWindowTitleSize))

        --// Breadcrumb under the tabs: "Parent › Tab" (or just "Tab")
        CurrentTabLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.fromOffset(HeaderRightX + 2, HeaderRowHeight - 6),
            RichText = true,
            Size = UDim2.new(1, -HeaderRightX - WindowPadding - 2, 0, 24),
            Text = "",
            TextColor3 = "MutedFontColor",
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = TopBar,
        })

        --// Top Right Bar: [search] username [badge], right-aligned and sized to its content
        RightWrapper = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -WindowPadding, 0, HeaderRowHeight / 2),
            Size = UDim2.fromOffset(0, 26),
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = RightWrapper,
        })

        UsernameLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            LayoutOrder = 2,
            Size = UDim2.fromScale(0, 1),
            Text = "",
            TextColor3 = "MutedFontColor",
            TextSize = 13,
            Visible = false,
            Parent = RightWrapper,
        })

        BadgeLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = "MainColor",
            FontFace = "FontBold",
            LayoutOrder = 3,
            Size = UDim2.fromOffset(0, 26),
            Text = "",
            TextSize = 13,
            Visible = false,
            Parent = RightWrapper,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = BadgeLabel,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 13),
            PaddingRight = UDim.new(0, 13),
            Parent = BadgeLabel,
        })

        --// Minimize button: a square that fills on hover, hides the UI like the toggle keybind
        MinimizeButton = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 1,
            LayoutOrder = 4,
            Size = UDim2.fromOffset(28, 28),
            Text = "",
            Parent = RightWrapper,
        })
        RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, math.max(0, Library.CornerRadius / 2)),
            Parent = MinimizeButton,
        }), true)
        local MinimizeImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            ImageColor3 = "FontColor",
            ImageTransparency = 0.4,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(17, 17),
            Parent = MinimizeButton,
        })
        if MinimizeIcon then
            Library:ApplyLucideIcon(MinimizeImage, MinimizeIcon)
        end

        local function SetMinimizeHover(Hovering: boolean, Instant: boolean?)
            local Info = Instant and TweenInfo.new(0) or Library.HoverTweenInfo
            TweenService:Create(MinimizeButton, Info, {
                BackgroundTransparency = Hovering and 0 or 1,
            }):Play()
            TweenService:Create(MinimizeImage, Info, {
                ImageTransparency = Hovering and 0 or 0.4,
            }):Play()
        end
        Library:GiveSignal(MinimizeButton.MouseEnter:Connect(function()
            SetMinimizeHover(true)
        end))
        Library:GiveSignal(MinimizeButton.MouseLeave:Connect(function()
            SetMinimizeHover(false)
        end))
        Library:GiveSignal(MinimizeButton.MouseButton1Click:Connect(function()
            --// MouseLeave never fires once the window hides, so reset the hover state ourselves
            SetMinimizeHover(false, true)
            if (Library :: any).Minimize then
                (Library :: any):Minimize()
            else
                Library:Toggle(false)
            end
        end))


        --// Tab descriptions now surface as tooltips; these stay for API compatibility
        CurrentTabInfo = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Visible = false,
            Parent = RightWrapper,
        })
        CurrentTabDescription = New("TextLabel", {
            BackgroundTransparency = 1,
            Text = "",
            Parent = CurrentTabInfo,
        })

        SearchBox = New("TextBox", {
            BackgroundColor3 = "SurfaceColor",
            BackgroundTransparency = 0,
            ClearTextOnFocus = false,
            LayoutOrder = 1,
            PlaceholderText = "Search...",
            PlaceholderColor3 = "MutedFontColor",
            Position = UDim2.fromOffset(WindowPadding, HeaderRowHeight),
            Size = UDim2.fromOffset(SearchWidth, 32),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not WindowInfo.DisableSearch,
            Parent = TopBar,
        })
        RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, math.max(0, WindowInfo.CornerRadius - 2)),
            Parent = SearchBox,
        }), false, -2)
        SearchPadding = New("UIPadding", {
            PaddingLeft = UDim.new(0, 28),
            PaddingRight = UDim.new(0, 8),
            Parent = SearchBox,
        })
        local SearchBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 1,
            Parent = SearchBox,
        })
        SearchHint = New("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 0,
            FontFace = "FontMedium",
            Size = UDim2.fromOffset(40, 18),
            Text = "Ctrl K",
            TextColor3 = "MutedFontColor",
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Center,
            Visible = false,
            ZIndex = 3,
            Parent = TopBar,
        })
        RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, math.min(4, WindowInfo.CornerRadius / 2)),
            Parent = SearchHint,
        }), true)
        New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 0.35,
            Parent = SearchHint,
        })

        Library:GiveSignal(SearchBox.Focused:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "ModuleAccentColor"
            TweenService:Create(SearchBoxStroke, Library.HoverTweenInfo, {
                Color = GetModuleAccent(),
                Transparency = 0.15,
            }):Play()
            TweenService:Create(SearchBox, Library.HoverTweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        Library:GiveSignal(SearchBox.FocusLost:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "OutlineColor"
            TweenService:Create(SearchBoxStroke, Library.HoverTweenInfo, {
                Color = Library.Scheme.OutlineColor,
                Transparency = 1,
            }):Play()
            TweenService:Create(SearchBox, Library.HoverTweenInfo, {
                BackgroundColor3 = GetSchemeValue("SurfaceColor"),
            }):Play()
        end))

        local SearchIcon = Library:GetIcon("search")
        if SearchIcon then
            local SearchIconImage = New("ImageLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                ImageColor3 = "MutedFontColor",
                Position = UDim2.new(0, -18, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                Parent = SearchBox,
            })
            Library:ApplyLucideIcon(SearchIconImage, SearchIcon)
        else
            SearchPadding.PaddingLeft = UDim.new(0, 8)
        end

        --// Folder button (hides/shows the sidebar) and the tab picker, side layout only
        local PickerY = HeaderRowHeight / 2
        FolderButton = New("TextButton", {
            AnchorPoint = Vector2.new(0, 0.5),
            AutoButtonColor = false,
            BackgroundColor3 = "MainColor",
            LayoutOrder = 1,
            Position = UDim2.fromOffset(HeaderRightX, PickerY),
            Size = UDim2.fromOffset(36, 36),
            Text = "",
            Parent = TopBar,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = FolderButton,
            })
        )
        local FolderImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            ImageColor3 = "FontColor",
            ImageTransparency = 0.25,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(16, 16),
            Parent = FolderButton,
        })
        local FolderIcon = Library:GetIcon("folder-cog") or Library:GetIcon("folder")
        if FolderIcon then
            Library:ApplyLucideIcon(FolderImage, FolderIcon)
        end
        Library:GiveSignal(FolderButton.MouseEnter:Connect(function()
            TweenService:Create(FolderImage, Library.HoverTweenInfo, { ImageTransparency = 0 }):Play()
        end))
        Library:GiveSignal(FolderButton.MouseLeave:Connect(function()
            TweenService:Create(FolderImage, Library.HoverTweenInfo, { ImageTransparency = 0.25 }):Play()
        end))
        --// Quick config menu: wired up in the folder-button handler below
        local ToggleQuickConfig
        Library:GiveSignal(FolderButton.MouseButton1Click:Connect(function()
            if Library.QuickConfigProvider then
                ToggleQuickConfig()
            elseif ToggleSidebarCallback then
                ToggleSidebarCallback()
            end
        end))

        TabPicker = New("TextButton", {
            AnchorPoint = Vector2.new(0, 0.5),
            AutoButtonColor = false,
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromOffset(HeaderRightX + 44, PickerY),
            Size = UDim2.fromOffset(210, 36),
            Text = "",
            Parent = TopBar,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = TabPicker,
            })
        )
        TabPickerLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.fromOffset(13, 0),
            Size = UDim2.new(1, -44, 1, 0),
            Text = "",
            TextSize = 13,
            TextTransparency = 0.15,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = TabPicker,
        })
        local PickerChevron = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            ImageColor3 = "MutedFontColor",
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            Parent = TabPicker,
        })
        local ChevronIcon = Library:GetIcon("chevron-down")
        if ChevronIcon then
            Library:ApplyLucideIcon(PickerChevron, ChevronIcon)
        end

        TabPickerMenu = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "SurfaceColor",
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromOffset(HeaderRightX + 44, PickerY + 22),
            ScrollBarImageColor3 = "MutedFontColor",
            ScrollBarImageTransparency = 0.65,
            ScrollBarThickness = 2,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Size = UDim2.fromOffset(210, 36),
            Visible = false,
            ZIndex = 50,
            Parent = MainFrame,
        })
        RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = TabPickerMenu,
        }), false)
        New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 0.2,
            Parent = TabPickerMenu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 2),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TabPickerMenu,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 4),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 4),
            Parent = TabPickerMenu,
        })

        --// Tabs that share the active tab's parent, category or (when uncategorised) the top level
        local function GetSiblingTabs()
            local Active = Library.ActiveTab
            local List = {}
            if not Active then
                return List
            end
            if Active.ParentTab then
                for _, SubTab in Active.ParentTab.SubTabs do
                    if not SubTab.Destroyed and SubTab.Button and SubTab.Button.Visible then
                        table.insert(List, SubTab)
                    end
                end
            else
                for _, Tab in Library.Tabs do
                    if not Tab.Destroyed and not Tab.ParentTab and Tab.Category == Active.Category and Tab.Button and Tab.Button.Visible then
                        table.insert(List, Tab)
                    end
                end
            end
            table.sort(List, function(A, B)
                return A.Button.LayoutOrder < B.Button.LayoutOrder
            end)
            return List
        end

        CloseTabPicker = function()
            TabPickerMenu.Visible = false
            TweenService:Create(PickerChevron, Library.HoverTweenInfo, { Rotation = 0 }):Play()
        end

        local function OpenTabPicker()
            if CloseQuickConfig then
                CloseQuickConfig()
            end
            for _, Child in TabPickerMenu:GetChildren() do
                if Child:IsA("TextButton") then
                    Child:Destroy()
                end
            end

            local Siblings = GetSiblingTabs()
            local Rows = math.max(1, math.min(#Siblings, 7))
            TabPickerMenu.Size = UDim2.fromOffset(210, Rows * 28 + (Rows - 1) * 2 + 8)

            for Index, Tab in Siblings do
                local IsActive = Library.ActiveTab == Tab
                local Item = New("TextButton", {
                    AutoButtonColor = false,
                    BackgroundColor3 = "HoverColor",
                    BackgroundTransparency = IsActive and 0 or 1,
                    FontFace = "FontMedium",
                    LayoutOrder = Index,
                    Size = UDim2.new(1, 0, 0, 28),
                    Text = Tab.Name,
                    TextSize = 12,
                    TextTransparency = IsActive and 0 or 0.35,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 51,
                    Parent = TabPickerMenu,
                })
                RegisterCorner(New("UICorner", {
                    CornerRadius = UDim.new(0, math.max(0, WindowInfo.CornerRadius / 2)),
                    Parent = Item,
                }), true)
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 9),
                    PaddingRight = UDim.new(0, 9),
                    Parent = Item,
                })
                Item.MouseEnter:Connect(function()
                    if Library.ActiveTab ~= Tab then
                        TweenService:Create(Item, Library.HoverTweenInfo, { BackgroundTransparency = 0.5, TextTransparency = 0.1 }):Play()
                    end
                end)
                Item.MouseLeave:Connect(function()
                    if Library.ActiveTab ~= Tab then
                        TweenService:Create(Item, Library.HoverTweenInfo, { BackgroundTransparency = 1, TextTransparency = 0.4 }):Play()
                    end
                end)
                Item.MouseButton1Click:Connect(function()
                    CloseTabPicker()
                    Tab:Show()
                end)
            end

            TabPickerMenu.Visible = true
            TweenService:Create(PickerChevron, Library.HoverTweenInfo, { Rotation = 180 }):Play()
        end

        Library:GiveSignal(TabPicker.MouseButton1Click:Connect(function()
            if TabPickerMenu.Visible then
                CloseTabPicker()
            else
                OpenTabPicker()
            end
        end))

        --// Quick config popover: a searchable list of saved configs that load on click \\--
        local QuickWidth = 260
        QuickMenu = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.fromOffset(HeaderRightX, PickerY + 24),
            Size = UDim2.fromOffset(QuickWidth, 0),
            Visible = false,
            ZIndex = 50,
            Parent = MainFrame,
        })
        RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius + 2),
            Parent = QuickMenu,
        }), false, 2)
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = QuickMenu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = QuickMenu,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 10),
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
            PaddingTop = UDim.new(0, 10),
            Parent = QuickMenu,
        })

        local function QuickIconButton(IconName: string, Order: number, Parent: Instance, Size: number?)
            local Button = New("TextButton", {
                AutoButtonColor = false,
                BackgroundColor3 = "MainColor",
                LayoutOrder = Order,
                Size = UDim2.fromOffset(Size or 30, Size or 30),
                Text = "",
                ZIndex = 51,
                Parent = Parent,
            })
            RegisterCorner(New("UICorner", {
                CornerRadius = UDim.new(0, math.max(0, WindowInfo.CornerRadius / 2)),
                Parent = Button,
            }), true)
            local Image = New("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                ImageColor3 = "FontColor",
                ImageTransparency = 0.25,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(15, 15),
                ZIndex = 52,
                Parent = Button,
            })
            local Icon = Library:GetIcon(IconName)
            if Icon then
                Library:ApplyLucideIcon(Image, Icon)
            end
            Button.MouseEnter:Connect(function()
                TweenService:Create(Image, Library.HoverTweenInfo, { ImageTransparency = 0 }):Play()
            end)
            Button.MouseLeave:Connect(function()
                TweenService:Create(Image, Library.HoverTweenInfo, { ImageTransparency = 0.25 }):Play()
            end)
            return Button, Image
        end

        --// Row 1: "Presets" label pill, then save-new and copy-to-clipboard buttons
        local QuickTop = New("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 30),
            ZIndex = 51,
            Parent = QuickMenu,
        })
        local PresetsPill = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(0, 30),
            ZIndex = 51,
            Parent = QuickTop,
        })
        RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, math.max(0, WindowInfo.CornerRadius / 2)),
            Parent = PresetsPill,
        }), true)
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 12),
            Parent = PresetsPill,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = PresetsPill,
        })
        local PresetsIcon = New("ImageLabel", {
            BackgroundTransparency = 1,
            ImageColor3 = "FontColor",
            Size = UDim2.fromOffset(15, 15),
            ZIndex = 52,
            Parent = PresetsPill,
        })
        local CloudIcon = Library:GetIcon("cloud-upload") or Library:GetIcon("layers")
        if CloudIcon then
            Library:ApplyLucideIcon(PresetsIcon, CloudIcon)
        end
        New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = "FontBold",
            LayoutOrder = 1,
            Size = UDim2.fromScale(0, 1),
            Text = "Presets",
            TextSize = 13,
            ZIndex = 52,
            Parent = PresetsPill,
        })

        local QuickActions = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(0, 30),
            ZIndex = 51,
            Parent = QuickTop,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = QuickActions,
        })
        local QuickSaveButton = QuickIconButton("plus", 1, QuickActions)
        local QuickCopyButton = QuickIconButton("clipboard-copy", 2, QuickActions)

        --// Row 2: filter box + sort toggle
        local QuickSearchRow = New("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 32),
            ZIndex = 51,
            Parent = QuickMenu,
        })
        local QuickSearch = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            PlaceholderText = "Search",
            Size = UDim2.new(1, -38, 1, 0),
            Text = "",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 51,
            Parent = QuickSearchRow,
        })
        RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, math.max(0, WindowInfo.CornerRadius / 2)),
            Parent = QuickSearch,
        }), true)
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 30),
            PaddingRight = UDim.new(0, 8),
            Parent = QuickSearch,
        })
        local QuickSearchIcon = New("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundTransparency = 1,
            ImageColor3 = "MutedFontColor",
            Position = UDim2.new(0, -21, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            ZIndex = 52,
            Parent = QuickSearch,
        })
        if SearchIcon then
            Library:ApplyLucideIcon(QuickSearchIcon, SearchIcon)
        end
        local QuickSortButton, QuickSortImage = QuickIconButton("arrow-down-wide-narrow", 1, QuickSearchRow, 32)
        QuickSortButton.AnchorPoint = Vector2.new(1, 0)
        QuickSortButton.Position = UDim2.fromScale(1, 0)
        QuickSortButton.BackgroundTransparency = 1

        --// Row 3: the configs themselves
        local QuickList = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            CanvasSize = UDim2.fromScale(0, 0),
            LayoutOrder = 3,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = "OutlineColor",
            Size = UDim2.new(1, 0, 0, 30),
            ZIndex = 51,
            Parent = QuickMenu,
        })
        local QuickListLayout = New("UIListLayout", {
            Padding = UDim.new(0, 2),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = QuickList,
        })

        local SortDescending = false
        local RefreshQuickList

        local function QuickNotify(Text: string)
            Library:Notify(Text)
        end

        RefreshQuickList = function()
            for _, Child in QuickList:GetChildren() do
                if Child:IsA("GuiObject") then
                    Child:Destroy()
                end
            end

            local Provider = Library.QuickConfigProvider
            local Names = {}
            if Provider then
                local Ok, Result = pcall(Provider.RefreshConfigList, Provider)
                if Ok and typeof(Result) == "table" then
                    Names = Result
                end
            end

            local Filter = string.lower(Trim(QuickSearch.Text))
            local Shown = {}
            for _, Name in Names do
                if Filter == "" or string.find(string.lower(Name), Filter, 1, true) then
                    table.insert(Shown, Name)
                end
            end
            table.sort(Shown, function(A, B)
                if SortDescending then
                    return string.lower(A) > string.lower(B)
                end
                return string.lower(A) < string.lower(B)
            end)

            if #Shown == 0 then
                New("TextLabel", {
                    BackgroundTransparency = 1,
                    FontFace = "FontMedium",
                    Size = UDim2.new(1, 0, 0, 30),
                    Text = if #Names == 0 then "No Configs Yet" else "No matches",
                    TextColor3 = "MutedFontColor",
                    TextSize = 13,
                    ZIndex = 52,
                    Parent = QuickList,
                })
            end

            for Index, Name in Shown do
                local Row = New("TextButton", {
                    AutoButtonColor = false,
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    FontFace = "FontMedium",
                    LayoutOrder = Index,
                    Size = UDim2.new(1, -4, 0, 30),
                    Text = Name,
                    TextSize = 13,
                    TextTransparency = 0.2,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 52,
                    Parent = QuickList,
                })
                RegisterCorner(New("UICorner", {
                    CornerRadius = UDim.new(0, math.max(0, WindowInfo.CornerRadius / 2)),
                    Parent = Row,
                }), true)
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 10),
                    Parent = Row,
                })
                Row.MouseEnter:Connect(function()
                    TweenService:Create(Row, Library.HoverTweenInfo, { BackgroundTransparency = 0, TextTransparency = 0 }):Play()
                end)
                Row.MouseLeave:Connect(function()
                    TweenService:Create(Row, Library.HoverTweenInfo, { BackgroundTransparency = 1, TextTransparency = 0.2 }):Play()
                end)
                Row.MouseButton1Click:Connect(function()
                    local Current = Library.QuickConfigProvider
                    if not Current then
                        return
                    end
                    local Ok, Success, Err = pcall(Current.Load, Current, Name)
                    if Ok and Success then
                        QuickNotify(string.format("Loaded config %q", Name))
                        CloseQuickConfig()
                    else
                        QuickNotify(string.format("Failed to load %q: %s", Name, tostring(if Ok then Err else Success)))
                    end
                end)
            end

            --// Show up to six rows before scrolling
            local Rows = math.max(1, math.min(#Shown, 6))
            QuickList.Size = UDim2.new(1, 0, 0, Rows * 30 + (Rows - 1) * 2)
        end
        Library:GiveSignal(QuickSearch:GetPropertyChangedSignal("Text"):Connect(function()
            if QuickMenu.Visible then
                RefreshQuickList()
            end
        end))
        local _ = QuickListLayout

        Library:GiveSignal(QuickSortButton.MouseButton1Click:Connect(function()
            SortDescending = not SortDescending
            TweenService:Create(QuickSortImage, Library.HoverTweenInfo, { Rotation = SortDescending and 180 or 0 }):Play()
            RefreshQuickList()
        end))

        --// "+" saves the current settings as a new config, named from the search box when it has text
        Library:GiveSignal(QuickSaveButton.MouseButton1Click:Connect(function()
            local Provider = Library.QuickConfigProvider
            if not Provider then
                return
            end
            local Existing = {}
            local Ok, Names = pcall(Provider.RefreshConfigList, Provider)
            if Ok and typeof(Names) == "table" then
                for _, Name in Names do
                    Existing[string.lower(Name)] = true
                end
            end

            local Typed = Trim(QuickSearch.Text)
            local BaseName = if Typed ~= "" and string.lower(Typed) ~= "autoload" then Typed else "Config"
            local Name, Suffix = BaseName, 1
            if BaseName == "Config" or Existing[string.lower(Name)] then
                repeat
                    Name = string.format("%s %d", BaseName, Suffix)
                    Suffix += 1
                until not Existing[string.lower(Name)]
            end

            local SaveOk, Success, Err = pcall(Provider.Save, Provider, Name)
            if SaveOk and Success then
                QuickNotify(string.format("Saved config %q", Name))
                QuickSearch.Text = ""
                if Provider.RefreshConfigUI then
                    pcall(Provider.RefreshConfigUI)
                end
            else
                QuickNotify(string.format("Failed to save config: %s", tostring(if SaveOk then Err else Success)))
            end
            RefreshQuickList()
        end))

        --// Clipboard: copies the current settings as JSON
        Library:GiveSignal(QuickCopyButton.MouseButton1Click:Connect(function()
            local Provider = Library.QuickConfigProvider
            if not (Provider and Provider.SaveJSON) then
                return
            end
            local Ok, Data, Success, Err = pcall(Provider.SaveJSON, Provider)
            if not (Ok and Success) then
                QuickNotify(string.format("Failed to export config: %s", tostring(if Ok then Err else Data)))
                return
            end
            local Clipboard = setclipboard or (getgenv and getgenv().setclipboard) or rawget(_G, "setclipboard")
            if typeof(Clipboard) == "function" then
                Clipboard(Data)
                QuickNotify("Copied the current config to your clipboard")
            else
                QuickNotify("Clipboard isn't available here")
            end
        end))

        CloseQuickConfig = function()
            QuickMenu.Visible = false
        end
        ToggleQuickConfig = function()
            if QuickMenu.Visible then
                CloseQuickConfig()
                return
            end
            local Width = MainFrame.AbsoluteSize.X / Library.DPIScale
            local Available = math.max(0, Width - WindowPadding * 2)
            local MenuWidth = math.min(QuickWidth, Available)
            QuickMenu.Size = UDim2.fromOffset(MenuWidth, 0)
            local X = if WindowInfo.TabLayout == "Side" then HeaderRightX else Width - WindowPadding - MenuWidth
            QuickMenu.Position = UDim2.fromOffset(math.clamp(X, WindowPadding, WindowPadding + Available - MenuWidth), HeaderRowHeight)
            CloseTabPicker()
            RefreshQuickList()
            QuickMenu.Visible = true
        end
        Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input)
            if not QuickMenu.Visible then
                return
            end
            if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end
            local Position = Vector2.new(Input.Position.X, Input.Position.Y)
            local P, S = QuickMenu.AbsolutePosition, QuickMenu.AbsoluteSize
            local B, BS = FolderButton.AbsolutePosition, FolderButton.AbsoluteSize
            local InMenu = Position.X >= P.X and Position.X <= P.X + S.X and Position.Y >= P.Y and Position.Y <= P.Y + S.Y
            local InButton = Position.X >= B.X and Position.X <= B.X + BS.X and Position.Y >= B.Y and Position.Y <= B.Y + BS.Y
            if not (InMenu or InButton) then
                CloseQuickConfig()
            end
        end))

        --// Clicking anywhere outside the picker closes it
        local function IsInside(Gui: GuiObject, Position: Vector2): boolean
            local P, S = Gui.AbsolutePosition, Gui.AbsoluteSize
            return Position.X >= P.X and Position.X <= P.X + S.X and Position.Y >= P.Y and Position.Y <= P.Y + S.Y
        end
        Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input)
            if not TabPickerMenu.Visible then
                return
            end
            if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end
            local Position = Vector2.new(Input.Position.X, Input.Position.Y)
            if not (IsInside(TabPickerMenu, Position) or IsInside(TabPicker, Position)) then
                CloseTabPicker()
            end
        end))

        --// Tabs \\--
        Tabs = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromOffset(HeaderRightX, (HeaderRowHeight - TabBarHeight) / 2),
            ScrollBarImageTransparency = 1,
            ScrollBarThickness = 0,
            ScrollingDirection = Enum.ScrollingDirection.X,
            Size = UDim2.new(1, -HeaderRightX - WindowPadding, 0, TabBarHeight),
            Parent = MainFrame,
        })
        TabsListLayout = New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, math.max(TabButtonsStyle.Gap, 4)),
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = Tabs,
        })
        TabsPadding = New("UIPadding", {
            PaddingLeft = UDim.new(0, 1),
            PaddingRight = UDim.new(0, 1),
            Parent = Tabs,
        })

        --// Container \\--
        IconRail = New("ScrollingFrame", {
            Name = "IconRail",
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "SurfaceColor",
            BackgroundTransparency = 0.3,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            CanvasSize = UDim2.fromOffset(0, 0),
            Position = UDim2.fromOffset(0, HeaderRowHeight + 1),
            ScrollBarThickness = 0,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Size = UDim2.new(0, math.max(0, RailWidth), 1, -HeaderRowHeight - BottomInset - 1),
            Visible = false,
            ZIndex = 12,
            Parent = MainFrame,
        })
        New("UIListLayout", {
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = IconRail,
        })
        New("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), Parent = IconRail })
        local IconRailDivider = New("Frame", {
            BackgroundColor3 = "InlineColor",
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(RailWidth, HeaderRowHeight + 1),
            Size = UDim2.new(0, 1, 1, -HeaderRowHeight - BottomInset - 1),
            Visible = false,
            ZIndex = 12,
            Parent = MainFrame,
        })
        Library:GiveSignal(IconRail:GetPropertyChangedSignal("Visible"):Connect(function()
            IconRailDivider.Visible = IconRail.Visible
        end))

        --// Keep the centered search clear of title and header actions at every window width.
        local function FitTopTabs()
            local RightWidth = RightWrapper.AbsoluteSize.X / math.max(Library.DPIScale, 0.01)
            if WindowInfo.TabLayout == "Side" then
                TitleHolder.Size = UDim2.fromOffset(SearchWidth - 2, HeaderRowHeight)
                return
            end
            local Width = MainFrame.AbsoluteSize.X / math.max(Library.DPIScale, 0.01)
            local SearchLeft, BoxWidth, TitleWidth = FitGraphiteHeader(Width, RightWidth, WindowPadding, not WindowInfo.DisableSearch)
            local SearchHeight = if Library.IsMobile then 38 else 28
            SearchBox.Visible = BoxWidth > 0
            SearchBox.Position = UDim2.fromOffset(SearchLeft, math.floor((HeaderRowHeight - SearchHeight) / 2))
            SearchBox.Size = UDim2.fromOffset(BoxWidth, SearchHeight)
            SearchHint.Visible = not Library.IsMobile and BoxWidth >= 156
            SearchHint.Position = UDim2.fromOffset(SearchLeft + BoxWidth - 6, HeaderRowHeight / 2)
            SearchPadding.PaddingRight = UDim.new(0, if SearchHint.Visible then 52 else 8)
            local Left = WindowPadding + (if IconRail.Visible then RailWidth + 1 else 0)
            Tabs.Position = UDim2.fromOffset(Left, HeaderRowHeight + 1)
            Tabs.Size = UDim2.new(1, -Left - WindowPadding, 0, TabBarHeight)
            TitleHolder.Size = UDim2.fromOffset(TitleWidth, HeaderRowHeight)
        end
        FitTopTabsBounds = FitTopTabs
        Library:GiveSignal(RightWrapper:GetPropertyChangedSignal("AbsoluteSize"):Connect(FitTopTabs))
        Library:GiveSignal(MainFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(FitTopTabs))
        FitTopTabs()

        Container = New("Frame", {
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Name = "Container",
            Position = UDim2.fromOffset(WindowPadding, ContentTop),
            Size = UDim2.new(1, -WindowPadding * 2, 1, -ContentTop - BottomInset),
            Parent = MainFrame,
        })
        FitRailContent = function()
            if not IconRail.Visible then
                return
            end
            local Extent = math.max(0, IconRail.Size.X.Offset)
            IconRailDivider.Position = UDim2.fromOffset(Extent, HeaderRowHeight + 1)
            IconRail.BackgroundTransparency = if Extent > RailWidth + 2 then 0.04 else 0.3
            local ShowLabels = Extent >= 106
            for _, Entry in RailEntries do
                Entry.Label.Visible = ShowLabels
                if Entry.Tooltip then
                    Entry.Tooltip.Suppressed = ShowLabels
                end
            end
        end
        SetRailOpen = function(Open, Instant)
            RailOpen = Open and not Library.IsMobile and WindowInfo.ExpandIconRail ~= false and IconRail.Visible
            local Extent = GetIconRailExtent(MainFrame.AbsoluteSize.X / math.max(Library.DPIScale, 0.01), RailWidth, RailOpen)
            local Target = UDim2.new(0, math.max(0, Extent), 1, -HeaderRowHeight - BottomInset - 1)
            if RailTween then
                StopTween(RailTween, true)
                RailTween = nil
            end
            if Instant or IconRail.Size == Target then
                IconRail.Size = Target
                FitRailContent()
                return
            end
            RailTween = TweenService:Create(IconRail, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Target })
            RailTween:Play()
        end
        Library:GiveSignal(IconRail:GetPropertyChangedSignal("Size"):Connect(FitRailContent))
        Library:GiveSignal(IconRail:GetPropertyChangedSignal("Visible"):Connect(function()
            if not IconRail.Visible then
                RailHoverToken += 1
                SetRailOpen(false, true)
            end
        end))
        Library:GiveSignal(MainFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if IconRail.Visible then
                SetRailOpen(RailOpen, true)
            end
        end))
        Library:GiveSignal(IconRail.MouseEnter:Connect(function()
            RailHoverToken += 1
            SetRailOpen(true, true)
        end))
        Library:GiveSignal(IconRail.MouseLeave:Connect(function()
            RailHoverToken += 1
            local Token = RailHoverToken
            task.delay(0.12, function()
                if Token == RailHoverToken and not Library.Unloaded then
                    SetRailOpen(false, true)
                end
            end)
        end))
        Library:OnUnload(function()
            if RailTween then
                StopTween(RailTween, true)
                RailTween = nil
            end
        end)
        HeaderDivider = New("Frame", {
            BackgroundColor3 = "InlineColor",
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, HeaderRowHeight),
            Size = UDim2.new(1, 0, 0, 1),
            Parent = MainFrame,
        })
        if StatusHeight > 0 then
            StatusStrip, RenderStatus, RefreshPulseColor = CreateScriptPulse(MainFrame, function()
                return Library.Animations.ScriptPulse ~= false
            end)
        end
        local ActiveControlToast
        local function ShowControlToast(Message)
            if Library.Unloaded then
                return
            end
            if ActiveControlToast and not ActiveControlToast.Destroyed then
                ActiveControlToast:Destroy("replaced")
            end
            ActiveControlToast = Library:Notify({
                Description = tostring(Message),
                Time = 2.2,
            })
        end
        Library.ShowControlToast = ShowControlToast
        Library:OnUnload(function()
            ActiveControlToast = nil
            if Library.ShowControlToast == ShowControlToast then
                Library.ShowControlToast = nil
            end
        end)

        --// Bottom Bar \\--
        local BottomBar = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, FooterHeight),
            ZIndex = 4,
            Parent = MainFrame,
        })


        --// Footer \\-
        FooterLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Size = UDim2.fromScale(1, 1),
            Text = WindowInfo.Footer,
            TextColor3 = "MutedFontColor",
            TextSize = 11,
            TextTransparency = 0.12,
            Parent = BottomBar,
        })

        --// Optional corner texts either side of the centred footer (e.g. a link and a build stamp)
        FooterLeftLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.fromOffset(WindowPadding, 0),
            Size = UDim2.new(0.5, -WindowPadding, 1, 0),
            Text = WindowInfo.FooterLeft or "",
            TextColor3 = "MutedFontColor",
            TextSize = 11,
            TextTransparency = 0.12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = BottomBar,
        })
        FooterRightLabel = New("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.new(1, -(WindowPadding + 16), 0, 0), --// clears the resize grip
            Size = UDim2.new(0.5, -WindowPadding - 16, 1, 0),
            Text = WindowInfo.FooterRight or "",
            TextColor3 = "MutedFontColor",
            TextSize = 11,
            TextTransparency = 0.12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = BottomBar,
        })

        --// Resize Button \\--
        if WindowInfo.Resizable then
            ResizeButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 1),
                BackgroundTransparency = 1,
                Position = GetResizeGripPosition(WindowInfo.CornerRadius),
                Size = UDim2.fromOffset(16, 16),
                Text = "",
                Parent = BottomBar,
            })

            Library:MakeResizable(MainFrame, ResizeButton, function()
                for _, Tab in Library.Tabs do
                    if Tab.Resize then
                        Tab:Resize(Tab.WarningBox and Tab.WarningBox.Visible == true)
                    end
                end
            end)

            --// Minimal two-line diagonal resize grip (replaces chunky double-arrow icon)
            local GripLong = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "MutedFontColor",
                BackgroundTransparency = 0.55,
                BorderSizePixel = 0,
                Position = UDim2.new(0.5, 1, 0.5, 1),
                Rotation = -45,
                Size = UDim2.fromOffset(9, 1.5),
                Parent = ResizeButton,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = GripLong })
            local GripShort = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "MutedFontColor",
                BackgroundTransparency = 0.55,
                BorderSizePixel = 0,
                Position = UDim2.new(0.5, 3, 0.5, 3),
                Rotation = -45,
                Size = UDim2.fromOffset(5, 1.5),
                Parent = ResizeButton,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = GripShort })
        end

        Library.WindowContainer = Container
    end

    --// Window Table \\--
    local Window = {}
    local Fading = false

    local RawTimeout = tonumber(WindowInfo.ScriptHeartbeatTimeout) or 6
    local ScriptStatus = CreateScriptStatusTracker(
        if RawTimeout == RawTimeout then math.clamp(RawTimeout, 1, 120) else 6,
        os.clock,
        task.delay,
        task.cancel,
        function(State, Detail, Heartbeat)
            if RenderStatus then
                RenderStatus(State, Detail, Heartbeat)
            end
            if RenderIslandStatus then
                RenderIslandStatus(State)
            end
        end
    )
    Library:OnUnload(ScriptStatus.Destroy)

    function Window:SetScriptStatus(State, Detail)
        return ScriptStatus.Set(State, Detail)
    end

    function Window:ReportScriptHeartbeat(Detail)
        return ScriptStatus.Beat(Detail)
    end

    function Window:GetScriptStatus()
        return ScriptStatus.Get()
    end

    function Window:ChangeTitle(title)
        assert(typeof(title) == "string", "Expected string for title got: " .. typeof(title))

        WindowTitle.Text = title
        WindowInfo.Title = title
        RefreshWindowTitleSize()
        if RenderIslandStatus then
            RenderIslandStatus(ScriptStatus.Get().State)
        end
    end

    function Window:RefreshTitleSize()
        RefreshWindowTitleSize()
    end

    --// Muted line under the title; nil/"" hides it. Bare versions ("1.2", "v1.2") get a "Version: " prefix
    function Window:SetVersion(Version: any)
        WindowInfo.Version = Version
        local Text = if Version == nil then "" else tostring(Version)
        if Text ~= "" and Text:match("^v?[%d%.]+") == Text then
            Text = "Version: " .. Text
        end
        VersionLabel.Text = Text
        VersionLabel.Visible = Text ~= ""
    end
    Window:SetVersion(WindowInfo.Version)

    function Window:SetBackgroundImage(Image: string | number)
        local ValidIcon = false
        local RawImage = if typeof(Image) == "number" then tostring(Image) else Image

        if typeof(RawImage) == "string" and RawImage ~= "" then
            local BackgroundIcon = Library:GetCustomIcon(RawImage)

            if BackgroundIcon then
                ValidIcon = true

                FillInstance(ImageContent(BackgroundIcon), BackgroundImage)
            elseif RawImage:match("^https?://") then
                local RawFileName = RawImage:match("(.+)%..+$")
                local _, Domain = RawImage:match("^(https?://)([^/]+)")

                if RawFileName and Domain then
                    local Extention = string.sub(RawImage, #RawFileName + 1, #RawImage)
                    local FileNamePos = RawFileName:gsub("\\", "/"):find("/[^/]*$")
                    local FileName = FileNamePos and RawImage:sub(FileNamePos + 1) or nil

                    if FileName then
                        ValidIcon = true

                        local AssetName = (Domain .. "_" .. FileName):gsub('[<>:"/\\|%?%*]', "_")
                        if #AssetName > 200 then
                            local NewLength = math.max(1, 200 - #Domain - #Extention - 1)
                            AssetName = Domain .. "_" .. string.sub(FileName:sub(1, math.max(1, #FileName - #Extention)), 1, NewLength) .. Extention
                        end

                        if CustomImageManagerAssets[AssetName] == nil then
                            CustomImageManager.AddAsset(AssetName, 0, RawImage)
                        else
                            CustomImageManager.DownloadAsset(AssetName, true)
                        end

                        FillInstance(ImageContent({ Url = CustomImageManager.GetAsset(AssetName) }), BackgroundImage)
                    end
                end
            end
        end

        if not ValidIcon then
            FillInstance(ImageContent(nil), BackgroundImage)
        end

        HasBackgroundImage = ValidIcon
        BackgroundImage.Visible = ValidIcon
        WindowInfo.BackgroundImage = Image
    end

    --// Muted text left of the badge; nil hides it (hidden in clean Side layout)
    function Window:SetUsername(Username: string?)
        WindowInfo.Username = Username
        UsernameLabel.Text = Username or ""
        UsernameLabel.Visible = (WindowInfo.TabLayout ~= "Side") and typeof(Username) == "string" and Username ~= ""
    end

    --// Filled pill at the far right of the header; nil hides it (hidden in clean Side layout)
    function Window:SetBadge(Badge: string?)
        WindowInfo.Badge = Badge
        BadgeLabel.Text = Badge or ""
        BadgeLabel.Visible = (WindowInfo.TabLayout ~= "Side") and typeof(Badge) == "string" and Badge ~= ""
    end

    function Window:SetFooter(Footer: string)
        assert(typeof(Footer) == "string", "Expected string for footer got: " .. typeof(Footer))

        FooterLabel.Text = Footer
        WindowInfo.Footer = Footer
    end

    function Window:SetFooterLeft(Text: string?)
        FooterLeftLabel.Text = Text or ""
        WindowInfo.FooterLeft = Text
    end

    function Window:SetFooterRight(Text: string?)
        FooterRightLabel.Text = Text or ""
        WindowInfo.FooterRight = Text
    end

    function Window:SetAlwaysOnTop(Enabled: boolean)
        WindowInfo.AlwaysOnTop = Enabled == true
        SetAlwaysOnTop(Library.ScreenGui, WindowInfo.AlwaysOnTop)
        if Library.OverlayScreenGui then
            SetAlwaysOnTop(Library.OverlayScreenGui, WindowInfo.AlwaysOnTop)
        end
    end

    function Window:SetSnapping(Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean?)
        WindowInfo.Snapping = Enabled == true
        WindowSnapConfig.Enabled = WindowInfo.Snapping

        if Distance then
            WindowInfo.SnapDistance = math.max(0, Distance)
            WindowSnapConfig.Distance = WindowInfo.SnapDistance
        end

        if Margin then
            WindowInfo.SnapMargin = math.max(0, Margin)
            WindowSnapConfig.Margin = WindowInfo.SnapMargin
        end

        if AvoidCoreGui ~= nil then
            WindowInfo.SnapAvoidCoreGui = AvoidCoreGui == true
            WindowSnapConfig.AvoidCoreGui = WindowInfo.SnapAvoidCoreGui
        end
    end

    function Window:SetCornerRadius(Radius: number)
        assert(typeof(Radius) == "number", "Expected number for Radius got: " .. typeof(Radius))
        Radius = math.clamp(Radius, 0, 20)

        local RadiusHalf = UDim.new(0, Radius / 2)
        local RadiusUDim = UDim.new(0, Radius)
        local ZeroUDim = UDim.new(0, 0)
        local HalfCurrent = Library.CornerRadius / 2

        for Index = #Library.Corners, 1, -1 do
            local UICorner = Library.Corners[Index]
            if not UICorner or not UICorner.Parent then
                table.remove(Library.Corners, Index)
                continue
            end

            local Meta = Library.CornerMeta[UICorner]
            if not Meta then
                local WasHalf = HalfCurrent > 0 and math.abs(UICorner.CornerRadius.Offset - HalfCurrent) < 0.001
                Meta = { Half = WasHalf, Delta = 0 }
                Library.CornerMeta[UICorner] = Meta
            end

            if Meta.Half then
                UICorner.CornerRadius = UDim.new(0, math.max(0, Radius / 2 + (Meta.Delta or 0)))
            else
                UICorner.CornerRadius = UDim.new(0, math.max(0, Radius + (Meta.Delta or 0)))
            end
        end

        for Index = #Library.SpecificCorners, 1, -1 do
            local UICorner = Library.SpecificCorners[Index]
            if not UICorner or not UICorner.Parent then
                table.remove(Library.SpecificCorners, Index)
                continue
            end

            local Meta = Library.SpecificCornerMeta[UICorner]
            if not Meta then
                Meta = {
                    TopLeft = UICorner.TopLeftRadius.Offset > 0 or UICorner.TopLeftRadius.Scale > 0,
                    TopRight = UICorner.TopRightRadius.Offset > 0 or UICorner.TopRightRadius.Scale > 0,
                    BottomLeft = UICorner.BottomLeftRadius.Offset > 0 or UICorner.BottomLeftRadius.Scale > 0,
                    BottomRight = UICorner.BottomRightRadius.Offset > 0 or UICorner.BottomRightRadius.Scale > 0,
                    Full = false,
                }
                Library.SpecificCornerMeta[UICorner] = Meta
            end

            local TargetUDim = if Meta.Full then RadiusUDim else RadiusHalf
            UICorner.TopLeftRadius = if Meta.TopLeft then TargetUDim else ZeroUDim
            UICorner.TopRightRadius = if Meta.TopRight then TargetUDim else ZeroUDim
            UICorner.BottomLeftRadius = if Meta.BottomLeft then TargetUDim else ZeroUDim
            UICorner.BottomRightRadius = if Meta.BottomRight then TargetUDim else ZeroUDim
        end

        Library.CornerRadius = Radius
        WindowInfo.CornerRadius = Radius

        if TopSpecular then
            TopSpecular.Position = UDim2.fromOffset(Radius, 0)
            TopSpecular.Size = UDim2.new(1, -(Radius * 2), 0, 1)
        end

        if ResizeButton then
            ResizeButton.Position = GetResizeGripPosition(Radius)
        end

        for _, Menu in Library.ContextMenus do
            if Menu.Destroyed then
                continue
            end

            if typeof(Menu.ActiveCallback) ~= "function" then
                continue
            end

            if not Menu.Active then
                local HolderActive = false
                for _, Other in Library.ContextMenus do
                    if Other == Menu then 
                        continue
                    end
   
                    if Other.Active and Other.Holder == Menu.Holder then
                        HolderActive = true
                        break
                    end
                end

                if HolderActive then
                    continue
                end

                Menu.ActiveCallback(false)
                continue
            end

            Menu.ActiveCallback(true)
        end

        for _, Option in Options do
            if Option.Type == "Dropdown" and Option.RefreshPool then
                Option:RefreshPool()
            end
        end

        for _, Tab in Library.Tabs do
            if Tab.IsKeyTab then
                continue
            end

            for _, Tabbox in Tab.Tabboxes do
                Tabbox:UpdateCorners()
            end
        end
    end

    function Window:SetAnimations(Animations: { [string]: boolean }?, TabTransitionTime: number?, TabSwipeOffset: number?, TabSwipeFrom: ("left" | "right" | "top" | "bottom" | string)?)
        if typeof(Animations) == "table" then
            WindowInfo.Animations = Animations
            Library.Animations = Animations
        end

        if typeof(TabTransitionTime) == "number" then
            local TweenInfo = TweenInfo.new(
                math.max(0, TabTransitionTime or 0.22),
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            )

            WindowInfo.TabTransitionInfo = TweenInfo
            Library.TabTransitionInfo = TweenInfo
        end

        if typeof(TabSwipeOffset) == "number" then
            TabSwipeOffset = math.max(1, TabSwipeOffset)

            WindowInfo.TabSwipeOffset = TabSwipeOffset
            Library.TabSwipeOffset = TabSwipeOffset
        end

        if typeof(TabSwipeFrom) == "string" then
            TabSwipeFrom = string.lower(TabSwipeFrom)

            WindowInfo.TabSwipeFrom = TabSwipeFrom
            Library.TabSwipeFrom = TabSwipeFrom
        end
    end

    --// Tabs sit in a top strip, so the sidebar API is kept only as no-ops for old scripts
    function Window:IsSidebarCompacted()
        return false
    end

    function Window:SetCompact(_State) end

    function Window:GetSidebarWidth()
        return 0
    end

    function Window:SetSidebarWidth(_Width) end

    local function ApplyTabButtonLayout(Entry)
        if Entry.Sub then
            return
        end
        if Entry.Button and Entry.Button.Parent and Entry.Button.Parent.Name == "SideChildHolder" then
            Entry.Button.AutomaticSize = Enum.AutomaticSize.None
            Entry.Button.Size = UDim2.new(1, 0, 0, 28)
            return
        end

        local Side = WindowInfo.TabLayout == "Side"
        Entry.Button.AutomaticSize = if Side then Enum.AutomaticSize.None else Enum.AutomaticSize.X
        Entry.Button.Size = if Side then UDim2.new(1, 0, 0, TabBarHeight) else UDim2.fromOffset(0, TabBarHeight - 4)
        if Entry.Bar then
            Entry.Bar.Visible = false
            Entry.Padding.PaddingLeft = UDim.new(0, if Side then 14 else 11)
        end
        if Entry.Refresh then
            Entry.Refresh()
        end
    end

    --// Categories: collapsible headings in the side column that group tabs
    local Categories = {}

    local function ApplyCategoryLayout(Category)
        local Side = WindowInfo.TabLayout == "Side"
        Category.Header.Visible = Side
        Category.ItemsLayout.FillDirection = if Side then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
        Category.Holder.AutomaticSize = if Side then Enum.AutomaticSize.Y else Enum.AutomaticSize.XY
        Category.Holder.Size = if Side then UDim2.new(1, 0, 0, 0) else UDim2.fromOffset(0, TabBarHeight)
        Category.Items.AutomaticSize = if Side then Enum.AutomaticSize.Y else Enum.AutomaticSize.XY
        Category.Items.Size = if Side then UDim2.new(1, 0, 0, 0) else UDim2.fromOffset(0, TabBarHeight)
        Category.Items.Visible = not (Side and Category.Collapsed)
        Category.Items.ClipsDescendants = false
        Category.AnimToken = (Category.AnimToken or 0) + 1 --// cancels any running collapse animation
    end

    --// With a rail, root tabs move out of the top strip; only the active module's sections go there.
    function Window:SetTabLayout(Layout: string)
        Layout = if typeof(Layout) == "string" and string.lower(Layout) == "side" then "Side" else "Top"
        WindowInfo.TabLayout = Layout

        local SideTop = HeaderRowHeight + 6
        local Side = Layout == "Side"
        local SidebarShown = Side and not Window.SidebarHidden
        SidebarPanel.Visible = SidebarShown
        IconRail.Visible = not Side and RailWidth > 0 and not Window.SidebarHidden
        HeaderDivider.Visible = not Side
        ProfileCard.Visible = WindowInfo.ShowProfile ~= false
        FooterLeftLabel.Visible = not Side and not (SidebarShown and ProfileCard.Visible)
        FooterRightLabel.Visible = not Side
        FooterLabel.Visible = not Side
        UsernameLabel.Visible = not Side and typeof(WindowInfo.Username) == "string" and WindowInfo.Username ~= ""
        BadgeLabel.Visible = not Side and typeof(WindowInfo.Badge) == "string" and WindowInfo.Badge ~= ""
        FolderButton.Parent = if Side then TopBar else RightWrapper
        local SideContentX = if SidebarShown then HeaderRightX else WindowPadding
        local SideActivePill = SidebarPanel:FindFirstChild("SideActivePill")
        if not SideActivePill then
            SideActivePill = New("Frame", {
                Name = "SideActivePill",
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "AccentColor",
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(0, SideTop + 17),
                Size = UDim2.fromOffset(3, 18),
                Visible = false,
                ZIndex = 6,
                Parent = SidebarPanel,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = SideActivePill })
        end
        SideActivePill.Visible = SidebarShown and (Library.ActiveTab ~= nil)
        if Tabs and not Tabs:GetAttribute("SidePillBound") then
            Tabs:SetAttribute("SidePillBound", true)
            local function SnapActiveSidePill()
                if WindowInfo.TabLayout ~= "Side" or not SidebarPanel.Visible then
                    SideActivePill.Visible = false
                    return
                end
                local Act = Library.ActiveTab
                local AnchorBtn = Act and Act.Button or nil
                if not (SideActivePill.Parent and AnchorBtn and AnchorBtn.Parent) then
                    SideActivePill.Visible = false
                    return
                end
                local Scale = math.max(Library.DPIScale, 0.01)
                local TargetY = ((AnchorBtn.AbsolutePosition.Y + AnchorBtn.AbsoluteSize.Y * 0.5) - SidebarPanel.AbsolutePosition.Y) / Scale
                local TabsTop = (Tabs.AbsolutePosition.Y - SidebarPanel.AbsolutePosition.Y) / Scale
                local TabsBot = TabsTop + (Tabs.AbsoluteSize.Y / Scale)
                if TargetY >= (TabsTop - 2) and TargetY <= (TabsBot + 2) then
                    SideActivePill.BackgroundColor3 = GetSchemeValue("AccentColor")
                    SideActivePill.Position = UDim2.fromOffset(0, TargetY)
                    SideActivePill.Visible = true
                else
                    SideActivePill.Visible = false
                end
            end
            Tabs:GetPropertyChangedSignal("CanvasPosition"):Connect(SnapActiveSidePill)
            Tabs:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(SnapActiveSidePill)
        end
        if Side then
            CurrentTabLabel.AnchorPoint = Vector2.new(0, 0.5)
            CurrentTabLabel.Position = UDim2.fromOffset(SideContentX + 2, 26)
            CurrentTabLabel.Size = UDim2.new(1, -SideContentX - 152, 0, 28)
            CurrentTabLabel.TextSize = 16
            CurrentTabLabel.TextColor3 = GetSchemeValue("FontColor")
            SearchBox.AnchorPoint = Vector2.new(1, 0.5)
            SearchBox.Visible = not WindowInfo.DisableSearch
            SearchHint.Visible = false
            SearchPadding.PaddingRight = UDim.new(0, 8)
            SearchBox.Position = UDim2.new(1, -WindowPadding, 0, 26)
            SearchBox.Size = UDim2.fromOffset(128, 30)
            SearchBox.Parent = TopBar
            if MinimizeButton then MinimizeButton.Visible = false end
        else
            local ButtonSize = if Library.IsMobile then 40 else 28
            FolderButton.Size = UDim2.fromOffset(ButtonSize, ButtonSize)
            CurrentTabLabel.AnchorPoint = Vector2.zero
            CurrentTabLabel.TextSize = 13
            SearchBox.AnchorPoint = Vector2.zero
            if MinimizeButton then MinimizeButton.Visible = true end
        end
        FolderButton.Visible = (not Side) and (Library.QuickConfigProvider ~= nil)
        TabPicker.Visible = false
        CurrentTabLabel.Visible = Side
        CloseTabPicker()
        CloseQuickConfig()
        Tabs.Visible = SidebarShown or (not Side and not IconRail.Visible)
        if Side then
            Tabs.AutomaticCanvasSize = Enum.AutomaticSize.Y
            Tabs.ScrollingDirection = Enum.ScrollingDirection.Y
            Tabs.ScrollBarThickness = 2
            Tabs.ScrollBarImageColor3 = GetSchemeValue("MutedFontColor")
            Tabs.ScrollBarImageTransparency = 0.72
            Tabs.Position = UDim2.fromOffset(0, SideTop)
            local ShowProfile = ProfileCard.Visible
            local ProfileSpace = if ShowProfile then 66 else 12
            Tabs.Size = UDim2.new(0, SidebarWidth, 1, -SideTop - ProfileSpace)
            TabsListLayout.FillDirection = Enum.FillDirection.Vertical
            TabsListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
            TabsPadding.PaddingTop = UDim.new(0, 2)
            TabsPadding.PaddingBottom = UDim.new(0, 4)
            TabsPadding.PaddingLeft = UDim.new(0, 0)
            TabsPadding.PaddingRight = UDim.new(0, 8)
        else
            Tabs.AutomaticCanvasSize = Enum.AutomaticSize.X
            Tabs.ScrollingDirection = Enum.ScrollingDirection.X
            Tabs.ScrollBarThickness = 0
            Tabs.ScrollBarImageTransparency = 1
            TabsListLayout.FillDirection = Enum.FillDirection.Horizontal
            TabsListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
            TabsPadding.PaddingTop = UDim.new(0, 0)
            TabsPadding.PaddingBottom = UDim.new(0, 0)
        end
        local Left = if SidebarShown then HeaderRightX else WindowPadding + (if IconRail.Visible then RailWidth + 1 else 0)
        local NavigationTop = if Side then 52 elseif IconRail.Visible then (HeaderRowHeight + 10) else ContentTop
        local EffBottom = if Side then 10 else BottomInset
        Container.Position = UDim2.fromOffset(Left, NavigationTop)
        Container.Size = UDim2.new(1, -Left - WindowPadding, 1, -NavigationTop - EffBottom)
        if IconRail.Visible then
            FitRailContent()
        end
        if StatusStrip then
            StatusStrip.Visible = not Side and StatusHeight > 0
            local StatusLeft = if SidebarShown then SidebarWidth + 1 else 0
            StatusStrip.Position = UDim2.new(0, StatusLeft, 1, -FooterHeight)
            StatusStrip.Size = UDim2.new(1, -StatusLeft, 0, StatusHeight)
        end
        if SidebarShown then
            FooterLabel.Position = UDim2.fromOffset(SidebarWidth + 1, 0)
            FooterLabel.Size = UDim2.new(1, -(SidebarWidth + 1), 1, 0)
        else
            FooterLabel.Position = UDim2.fromOffset(0, 0)
            FooterLabel.Size = UDim2.fromScale(1, 1)
        end
        FitTopTabsBounds()
        Tabs.CanvasPosition = Vector2.zero

        for _, Category in Categories do
            ApplyCategoryLayout(Category)
        end

        for _, Entry in Library.TabButtons do
            if typeof(Entry) == "table" and Entry.Button then
                ApplyTabButtonLayout(Entry)
            end
        end

        --// Re-apply the selected look (pill vs accent bar) for the new layout
        for _, Tab in Library.Tabs do
            if Tab.SetSelected and Tab.Selected ~= nil then
                Tab:SetSelected(Tab.Selected)
            end
        end
        if SyncSubTabStrips then
            SyncSubTabStrips()
        end

        for _, Tab in Library.Tabs do
            Tab:Resize(true)
        end
    end

    function Window:GetTabLayout(): string
        return WindowInfo.TabLayout
    end

    --// Folder button: hides the side column so the content gets the full width
    function Window:SetSidebarVisible(Visible: boolean)
        Window.SidebarHidden = Visible == false
        Window:SetTabLayout(WindowInfo.TabLayout)
    end

    --// Profile card: Window:SetProfile({ Name = "...", Game = "..." }); false hides it
    function Window:SetProfile(Info: any)
        if Info == false then
            WindowInfo.ShowProfile = false
        else
            WindowInfo.ShowProfile = true
            if typeof(Info) == "table" then
                if Info.Name then
                    Library.ProfileName.Text = tostring(Info.Name)
                end
                if Info.Game then
                    Library.ProfileGame.Text = tostring(Info.Game)
                end
            end
        end
        Window:SetTabLayout(WindowInfo.TabLayout)
    end

    --// The folder button's quick config menu talks to this (SaveManager registers itself).
    --// Provider needs RefreshConfigList(), Save(Name), Load(Name); SaveJSON() and RefreshConfigUI() are optional.
    function Window:SetQuickConfig(Provider: any)
        Library.QuickConfigProvider = Provider
        FolderButton.Visible = (WindowInfo.TabLayout ~= "Side") and (Provider ~= nil)
        CloseQuickConfig()
    end

    function Window:IsSidebarVisible(): boolean
        return not Window.SidebarHidden
    end

    ToggleSidebarCallback = function()
        Window:SetSidebarVisible(Window.SidebarHidden == true)
    end

    function Window:ShowTabInfo(Name, Description, ParentName)
        local function Escape(Text)
            return (tostring(Text or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
        end
        local Bright = '<font color="#' .. Library.Scheme.FontColor:ToHex() .. '">'
        CurrentTabLabel.Text = if WindowInfo.TabLayout == "Side"
            then Bright .. Escape(Name) .. "</font>"
            elseif ParentName and ParentName ~= ""
            then Bright .. Escape(ParentName) .. "</font>  ›  " .. Escape(Name)
            else Bright .. Escape(Name) .. "</font>"
        TabPickerLabel.Text = tostring(Name or "")
        CloseTabPicker()
        CurrentTabDescription.Text = Description or ""
        RefreshWindowTitleSize()
    end

    function Window:HideTabInfo() end

    local function SyncIconRail()
        local Active = Library.ActiveTab
        while Active and Active.ParentTab do
            Active = Active.ParentTab
        end
        local Accent = if Active and IconRail.Visible and WindowInfo.ModuleAccents ~= false then Active.ModuleAccent else nil
        if ActiveModuleAccent ~= Accent then
            ActiveModuleAccent = Accent
            local Color = GetModuleAccent()
            for Instance, Properties in Library.Registry do
                for Property, Index in Properties do
                    if Index == "ModuleAccentColor" then
                        Instance[Property] = Color
                    end
                end
            end
            if RefreshPulseColor then
                RefreshPulseColor()
            end
            if RenderIslandStatus then
                RenderIslandStatus(ScriptStatus.Get().State)
            end
        end
        for Tab, Entry in RailEntries do
            local Selected = Tab == Active
            Entry.Selected = Selected
            Entry.Button.BackgroundTransparency = if Selected then 0.15 else 1
            Entry.Marker.Visible = Selected
            Entry.Label.TextColor3 = if Selected then Library.Scheme.FontColor else GetSchemeValue("MutedFontColor")
            Library.Registry[Entry.Label].TextColor3 = if Selected then "FontColor" else "MutedFontColor"
            if Entry.Glyph and not Entry.CustomIcon then
                local GlyphColor = if Selected then GetModuleAccent() else GetSchemeValue("MutedFontColor")
                local GlyphKey = if Selected then "ModuleAccentColor" else "MutedFontColor"
                if Entry.Glyph:IsA("TextLabel") then
                    Entry.Glyph.TextColor3 = GlyphColor
                    Library.Registry[Entry.Glyph].TextColor3 = GlyphKey
                else
                    SetIconProperties(Entry.Glyph, { ImageColor3 = GlyphKey, ImageTransparency = if Selected then 0 else 0.15 })
                end
            end
        end
    end

    local function RegisterIconRail(Tab, SourceButton, Name, Icon)
        if RailWidth == 0 or Tab.ParentTab then
            return
        end
        NextModuleAccent += 1
        NextRailOrder += 1
        local Accent = ModuleAccentPool[(NextModuleAccent - 1) % #ModuleAccentPool + 1]
        Tab.ModuleAccent = if typeof(Tab.ModuleAccent) == "Color3" then Tab.ModuleAccent else Accent or nil
        local RailOrder = NextRailOrder
        local Button = New("TextButton", {
            Name = "Shortcut",
            AutoButtonColor = false,
            BackgroundColor3 = "HoverColor",
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            LayoutOrder = RailOrder,
            Size = UDim2.new(1, -10, 0, if Library.IsMobile then 40 else 36),
            Text = "",
            Visible = SourceButton.Visible,
            Parent = IconRail,
        })
        local RailCorner = RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, math.max(0, WindowInfo.CornerRadius / 2)),
            Parent = Button,
        }), true)
        local GlyphX = math.floor((RailWidth - 10) / 2)
        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.fromOffset(GlyphX * 2, 0),
            Size = UDim2.new(1, -GlyphX * 2 - 6, 1, 0),
            Text = tostring(Name),
            TextSize = 12,
            TextColor3 = "MutedFontColor",
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = IconRail.Size.X.Offset >= 106,
            Parent = Button,
        })
        local Marker = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = "ModuleAccentColor",
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(3, 16),
            Visible = false,
            Parent = Button,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Marker })
        local Glyph
        if Icon then
            Glyph = Library:CreateIcon(Icon, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                ImageColor3 = if Icon.Custom then "WhiteColor" else "MutedFontColor",
                ImageTransparency = 0.15,
                Position = UDim2.new(0, GlyphX, 0.5, 0),
                Size = UDim2.fromOffset(15, 15),
                Parent = Button,
            })
        else
            Glyph = New("TextLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Position = UDim2.new(0, GlyphX, 0.5, 0),
                Size = UDim2.fromOffset(15, 16),
                Text = tostring(Name):match("^%a") or "•",
                TextColor3 = "MutedFontColor",
                TextSize = 13,
                Parent = Button,
            })
        end
        local Tooltip = Library:AddTooltip(tostring(Name), nil, Button)
        Tooltip.Suppressed = IconRail.Size.X.Offset >= 106
        local Entry = {
            Button = Button,
            Marker = Marker,
            Label = Label,
            Glyph = Glyph,
            CustomIcon = Icon and Icon.Custom == true,
            Tooltip = Tooltip,
            Selected = false,
        }
        RailEntries[Tab] = Entry
        Button.Activated:Connect(function()
            if SourceButton.Visible then
                Tab:Show()
            end
        end)
        Button.MouseEnter:Connect(function()
            if not Entry.Selected then
                TweenService:Create(Button, Library.HoverTweenInfo, { BackgroundTransparency = 0.55 }):Play()
            end
        end)
        Button.MouseLeave:Connect(function()
            if not Entry.Selected then
                TweenService:Create(Button, Library.HoverTweenInfo, { BackgroundTransparency = 1 }):Play()
            end
        end)
        SourceButton:GetPropertyChangedSignal("Visible"):Connect(function()
            Button.Visible = SourceButton.Visible
        end)
        SourceButton.Destroying:Connect(function()
            RailEntries[Tab] = nil
            UnregisterCorner(RailCorner)
            Tooltip:Destroy()
            Button:Destroy()
        end)
        SyncIconRail()
    end

    --// Tab strip pill: icon + label, filled and outlined while active, with centered bottom accent
    local function CreateTabButton(Name, Icon, Order, Parent, ButtonParent)
        local TabButton = New("TextButton", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, if Parent then 28 else 34),
            Text = "",
            LayoutOrder = Order,
            Parent = Parent or ButtonParent or Tabs,
        })
        RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, math.max(0, WindowInfo.CornerRadius / 2)),
            Parent = TabButton,
        }), true)
        local TabStroke = New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 1,
            Parent = TabButton,
        })

        local TabContent = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 1),
            Parent = TabButton,
        })
        local ButtonPadding = New("UIPadding", {
            PaddingLeft = UDim.new(0, 11),
            PaddingRight = UDim.new(0, 12),
            Parent = TabContent,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = TabContent,
        })

        --// Accent bar on the left of the active tab (side layout only)
        local TabBar = if Parent then nil else New("Frame", {
            BackgroundColor3 = "AccentColor",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = -1,
            Size = UDim2.fromOffset(3, 18),
            Visible = false,
            Parent = TabContent,
        })
        if TabBar then
            New("UICorner", {
                CornerRadius = UDim.new(1, 0),
                Parent = TabBar,
            })
        end

        local TabIcon
        if Icon then
            TabIcon = New("ImageLabel", {
                ImageColor3 = Icon.Custom and "WhiteColor" or "MutedFontColor",
                ImageTransparency = 0,
                ScaleType = Enum.ScaleType.Fit,
                Size = UDim2.fromOffset(if Parent then 14 else 16, if Parent then 14 else 16),
                Parent = TabContent,
            })
            Library:ApplyLucideIcon(TabIcon, Icon)
        end

        local TabLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            LayoutOrder = 1,
            Size = UDim2.fromScale(0, 1),
            Text = Name,
            TextSize = if Parent then 12 else 14,
            TextTransparency = 0,
            TextColor3 = "MutedFontColor",
            Parent = TabContent,
        })

        --// Centered pill underline spanning cleanly across the whole tab button
        local Underline = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 1),
            BackgroundColor3 = "ModuleAccentColor",
            BorderSizePixel = 0,
            Position = UDim2.new(0.5, 0, 1, -1),
            Size = UDim2.new(0.62, 0, 0, 2),
            Visible = false,
            ZIndex = 2,
            Parent = TabButton,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Underline })

        local Entry = {
            Button = TabButton,
            Label = TabLabel,
            Padding = ButtonPadding,
            Icon = TabIcon,
            Bar = TabBar,
            Underline = Underline,
            Sub = Parent ~= nil,
        }
        table.insert(Library.TabButtons, Entry)
        ApplyTabButtonLayout(Entry)

        return TabButton, TabLabel, TabIcon, TabStroke, TabBar, Entry
    end

    function Window:AddCategory(Info)
        if typeof(Info) == "string" then
            Info = { Name = Info }
        end
        Info = Info or {}

        local Category = {
            AnimToken = 0,
            Name = Info.Name or "Category",
            Collapsed = Info.Collapsed == true,
        }

        local Holder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = tonumber(Info.Order) or #Tabs:GetChildren(),
            Size = UDim2.new(1, 0, 0, 0),
            Parent = Tabs,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 2),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Holder,
        })

        local Header = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 1,
            LayoutOrder = 0,
            Size = UDim2.new(1, 0, 0, 24),
            Text = "",
            Parent = Holder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = Header,
            })
        )
        local HeaderLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.fromOffset(14, 0),
            Size = UDim2.new(1, -38, 1, 0),
            Text = Category.Name,
            TextColor3 = "MutedFontColor",
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Header,
        })
        local Chevron = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            ImageColor3 = "MutedFontColor",
            Position = UDim2.new(1, -8, 0.5, 0),
            Rotation = Category.Collapsed and -90 or 0,
            Size = UDim2.fromOffset(14, 14),
            Parent = Header,
        })
        local ChevronIcon = Library:GetIcon("chevron-down")
        if ChevronIcon then
            Library:ApplyLucideIcon(Chevron, ChevronIcon)
        end

        local Items = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = Holder,
        })
        local ItemsLayout = New("UIListLayout", {
            Padding = UDim.new(0, math.max(TabButtonsStyle.Gap, 2)),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = Items,
        })

        Category.Holder = Holder
        Category.Header = Header
        Category.Label = HeaderLabel
        Category.Items = Items
        Category.ItemsLayout = ItemsLayout

        local CollapseTweenInfo = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

        function Category:SetCollapsed(Collapsed: boolean, Instant: boolean?)
            Collapsed = Collapsed == true
            if Collapsed == Category.Collapsed and not Instant then
                return
            end
            Category.Collapsed = Collapsed
            TweenService:Create(Chevron, CollapseTweenInfo, {
                Rotation = Collapsed and -90 or 0,
            }):Play()

            if Instant or WindowInfo.TabLayout ~= "Side" or not (Library.Animations and Library.Animations.Groupbox) then
                ApplyCategoryLayout(Category)
                return
            end

            --// Slide the tab list open/closed: pin its height, tween it, then hand back to AutomaticSize
            local Token = (Category.AnimToken or 0) + 1
            Category.AnimToken = Token

            local Scale = math.max(Library.DPIScale, 0.01)
            local FullHeight = ItemsLayout.AbsoluteContentSize.Y / Scale
            local StartHeight = if Items.Visible then Items.AbsoluteSize.Y / Scale else 0

            Items.AutomaticSize = Enum.AutomaticSize.None
            Items.ClipsDescendants = true
            Items.Size = UDim2.new(1, 0, 0, StartHeight)
            Items.Visible = true

            local Tween = TweenService:Create(Items, CollapseTweenInfo, {
                Size = UDim2.new(1, 0, 0, if Collapsed then 0 else FullHeight),
            })
            Tween.Completed:Connect(function()
                if Category.AnimToken ~= Token then
                    return
                end
                ApplyCategoryLayout(Category)
            end)
            Tween:Play()
        end

        function Category:Toggle()
            Category:SetCollapsed(not Category.Collapsed)
        end

        function Category:SetName(Name: string)
            Category.Name = Name
            HeaderLabel.Text = Name
        end

        --// Same arguments as Window:AddTab; the tab's button lives under this heading
        function Category:AddTab(...)
            local TabInfo
            if select("#", ...) == 1 and typeof(...) == "table" then
                TabInfo = table.clone((...))
            else
                local Name, Icon, Description, Order = ...
                TabInfo = { Name = Name, Icon = Icon, Description = Description, Order = Order }
            end
            TabInfo.Category = Category
            return Window:AddTab(TabInfo)
        end

        --// Hover: soft fill behind the heading, label and chevron brighten
        Library:GiveSignal(Header.MouseEnter:Connect(function()
            TweenService:Create(Header, Library.HoverTweenInfo, { BackgroundTransparency = 0.5 }):Play()
            TweenService:Create(HeaderLabel, Library.HoverTweenInfo, { TextColor3 = Library.Scheme.FontColor }):Play()
            TweenService:Create(Chevron, Library.HoverTweenInfo, { ImageColor3 = Library.Scheme.FontColor }):Play()
        end))
        Library:GiveSignal(Header.MouseLeave:Connect(function()
            local Muted = GetSchemeValue("MutedFontColor")
            TweenService:Create(Header, Library.HoverTweenInfo, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(HeaderLabel, Library.HoverTweenInfo, { TextColor3 = Muted }):Play()
            TweenService:Create(Chevron, Library.HoverTweenInfo, { ImageColor3 = Muted }):Play()
        end))
        Library:GiveSignal(Header.MouseButton1Click:Connect(function()
            Category:Toggle()
        end))

        table.insert(Categories, Category)
        ApplyCategoryLayout(Category)
        return Category
    end

    --// The header strip belongs to the immediate parent of the active page only.
    SyncSubTabStrips = function()
        local Active = Library.ActiveTab
        for _, Tab in Library.Tabs do
            if Tab.SubTabStrip and not Tab.Destroyed then
                local Open = Active ~= nil and Active.ParentTab == Tab and Tab.Button.Visible
                local _, Count = GetVisibleSection(Tab)
                local ShowStrip = Open and Count >= (if IconRail.Visible then 2 else 1)
                local Inset = if ShowStrip then TabBarHeight + 6 else 0
                Tab.SubTabStrip.Visible = ShowStrip
                Tab.SubHolder.Visible = Open
                Tab.SubHolder.Position = UDim2.fromOffset(0, Inset)
                Tab.SubHolder.Size = UDim2.new(1, 0, 1, -Inset)
                local Selected = IsWithinTab(Active, Tab)
                if Tab.Selected ~= Selected then
                    Tab:SetSelected(Selected)
                end
            end
        end
        SyncIconRail()
    end

    local function OpenNavigationFallback(Module)
        if Library.Unloaded then
            return
        end
        if Module and not Module.Destroyed and Module.Button.Visible then
            Module:Show()
            return
        end
        local First
        for _, Tab in Library.Tabs do
            if not Tab.ParentTab and not Tab.Destroyed and Tab.Button and Tab.Button.Visible
                and (not First or Tab.Button.LayoutOrder < First.Button.LayoutOrder) then
                First = Tab
            end
        end
        if First then
            First:Show()
        else
            SyncSubTabStrips()
        end
    end

    function Window:AddTab(...)
        local Name = nil
        local ParentTab = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil
        local Category = nil
        local ModuleAccent = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            ModuleAccent = Info.AccentColor
            Order = Info.Order
            ParentTab = Info.ParentTab
            Category = if Info.ParentTab then nil else Info.Category
        else
            Name = select(1, ...)
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #(if ParentTab then ParentTab.SubTabStrip elseif Category then Category.Items else Tabs):GetChildren()
        end

        --// Sub-tabs are keyed under their parent so names can repeat across parents
        local TabKey = if ParentTab then ParentTab.Name .. "/" .. Name else Name

        local TabButton: TextButton
        local TabLabel
        local TabIcon
        local TabStroke
        local TabBar
        local _TabEntry

        local TabContainer
        local TabLeft
        local TabRight

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton, TabLabel, TabIcon, TabStroke, TabBar, _TabEntry =
                CreateTabButton(Name, Icon, Order, ParentTab and ParentTab.SubTabStrip, Category and Category.Items)

            --// Tab Container \\--
            TabContainer = New("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = if ParentTab then ParentTab.SubHolder else Container,
            })

            TabLeft = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarImageColor3 = "MutedFontColor",
                ScrollBarImageTransparency = 0.72,
                ScrollBarThickness = 2,
                Size = UDim2.new(0.5, -5, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = TabLeft,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabLeft,
            })
            do
                New("Frame", {
                    Name = "ColumnSpacer",
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabLeft,
                })
                New("Frame", {
                    Name = "ColumnSpacer",
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabLeft,
                })
            end

            TabRight = New("ScrollingFrame", {
                AnchorPoint = Vector2.new(1, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromScale(1, 0),
                ScrollBarImageColor3 = "MutedFontColor",
                ScrollBarImageTransparency = 0.72,
                ScrollBarThickness = 2,
                Size = UDim2.new(0.5, -5, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = TabRight,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabRight,
            })
            do
                New("Frame", {
                    Name = "ColumnSpacer",
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabRight,
                })
                New("Frame", {
                    Name = "ColumnSpacer",
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabRight,
                })
            end
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,
            ModuleAccent = ModuleAccent,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            Button = TabButton,
            Container = TabContainer,
            Sides = {
                TabLeft,
                TabRight,
            },
            WarningBox = {
                IsNormal = false,
                LockSize = false,
                Visible = false,
                Title = "WARNING",
                Text = "",
            },

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},

            ParentTab = ParentTab,
            Category = Category,
            SubTabs = {},
            ActiveSubTab = nil,
            SubTabStrip = nil :: ScrollingFrame?,
            SubHolder = nil :: Frame?,
        }

        --// Warning Box \\--
        local WarningBoxHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 7),
            Size = UDim2.fromScale(1, 0),
            Visible = false,
            Parent = TabContainer,
        })

        local WarningBox
        local WarningBoxOutline
        local WarningBoxShadowOutline
        local WarningBoxScrollingFrame
        local WarningTitle
        local WarningStroke
        local WarningText
        do
            WarningBox = New("Frame", {
                BackgroundColor3 = Color3.fromRGB(127, 0, 0),
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -5, 0, 0),
                Parent = WarningBoxHolder,
            })
            Library:AddToRegistry(WarningBox, {
                BackgroundColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor or Color3.fromRGB(127, 0, 0)
                end
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = WarningBox,
                })
            )
            WarningBoxOutline, WarningBoxShadowOutline = Library:AddOutline(WarningBox)
            Library:AddToRegistry(WarningBoxOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(255, 50, 50)
                end
            })
            Library:AddToRegistry(WarningBoxShadowOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.DarkColor or Color3.fromRGB(85, 0, 0)
                end
            })

            WarningBoxScrollingFrame = New("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollBarThickness = 3,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Parent = WarningBox,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                PaddingTop = UDim.new(0, 4),
                Parent = WarningBoxScrollingFrame,
            })

            WarningTitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -4, 0, 14),
                Text = "",
                TextColor3 = Color3.fromRGB(255, 50, 50),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = WarningBoxScrollingFrame,
            })
            Library:AddToRegistry(WarningTitle, {
                TextColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor or Color3.fromRGB(255, 50, 50)
                end
            })

            WarningStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = Color3.fromRGB(169, 0, 0),
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningTitle,
            })
            Library:AddToRegistry(WarningStroke, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(169, 0, 0)
                end
            })

            WarningText = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.new(1, -4, 0, 0),
                Text = "",
                TextSize = 14,
                TextWrapped = true,
                Parent = WarningBoxScrollingFrame,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            })

            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = GetTextStrokeColor,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningText,
            })
        end

        --// Tab Handlers \\--
        function Tab:UpdateWarningBox(Info)
            if typeof(Info.IsNormal) == "boolean" then
                Tab.WarningBox.IsNormal = Info.IsNormal
            end
            if typeof(Info.LockSize) == "boolean" then
                Tab.WarningBox.LockSize = Info.LockSize
            end
            if typeof(Info.Visible) == "boolean" then
                Tab.WarningBox.Visible = Info.Visible
            end
            if typeof(Info.Title) == "string" then
                Tab.WarningBox.Title = Info.Title
            end
            if typeof(Info.Text) == "string" then
                Tab.WarningBox.Text = Info.Text
            end

            WarningBoxHolder.Visible = Tab.WarningBox.Visible
            WarningTitle.Text = Tab.WarningBox.Title
            WarningText.Text = Tab.WarningBox.Text
            Tab:Resize(true)

            WarningBox.BackgroundColor3 = Library.Registry[WarningBox].BackgroundColor3()
            WarningBoxShadowOutline.Color = Library.Registry[WarningBoxShadowOutline].Color()
            WarningBoxOutline.Color = Library.Registry[WarningBoxOutline].Color()
            WarningTitle.TextColor3 = Library.Registry[WarningTitle].TextColor3()
            WarningStroke.Color = Library.Registry[WarningStroke].Color()
        end

        function Tab:RefreshSides()
            local Offset = WarningBoxHolder.Visible and WarningBox.Size.Y.Offset + 8 or 0
            local Adaptive = WindowInfo.AdaptiveColumns ~= false
            local HasLeft = not Adaptive or HasColumnContent(TabLeft)
            local HasRight = not Adaptive or HasColumnContent(TabRight)
            local Split = HasLeft and HasRight
            for Index, Side in Tab.Sides do
                Side.Visible = if Index == 1 then HasLeft else HasRight
                Side.Position = UDim2.new(Side.Position.X.Scale, 0, 0, Offset)
                Side.Size = UDim2.new(if Split then 0.5 else 1, if Split then -4 else 0, 1, -Offset)
            end
        end
        table.insert(Tab.Connections, TabContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Tab:RefreshSides() end))
        if WindowInfo.AdaptiveColumns ~= false then
            for _, Side in Tab.Sides do
                local function RefreshForChild(Child)
                    if Child:IsA("GuiObject") and not Tab.Destroyed then
                        Tab:RefreshSides()
                    end
                end
                table.insert(Tab.Connections, Side.ChildAdded:Connect(RefreshForChild))
                table.insert(Tab.Connections, Side.ChildRemoved:Connect(RefreshForChild))
            end
        end
        Tab:RefreshSides()

        function Tab:Resize(ResizeWarningBox: boolean?)
            if ResizeWarningBox then
                local MaximumSize = math.floor((TabContainer.AbsoluteSize.Y / Library.DPIScale) / 3.25)
                local _, YText = Library:GetTextBounds(
                    WarningText.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X / Library.DPIScale
                )

                local YBox = 24 + YText
                if Tab.WarningBox.LockSize == true and YBox >= MaximumSize then
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, YBox)
                    YBox = MaximumSize
                else
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, 0)
                end

                WarningText.Size = UDim2.new(1, -4, 0, YText)
                WarningBox.Size = UDim2.new(1, -5, 0, YBox + 4)
            end

            Tab:RefreshSides()
        end

        local function AddTabbox(self, Info)
            Info = Library:Validate(Info, Templates.Tabbox)
            local ParentObj = self
            local IsNested = ParentObj.Type == "Groupbox" or ParentObj.Type == "SubTab"

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = if IsNested then ParentObj.Container else (Info.Side == 1 and TabLeft or TabRight),
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local TabboxHolder
            local TabboxButtons

            do
                TabboxHolder = New("Frame", {
                    BackgroundColor3 = "SurfaceColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                New("UIGradient", {
                    Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(240, 241, 246)),
                    Rotation = 90,
                    Parent = TabboxHolder,
                })
                RegisterCorner(New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = TabboxHolder,
                }), false)
                Library:AddOutline(TabboxHolder, 0.24)

                TabboxButtons = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 34),
                    Parent = TabboxHolder,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Parent = TabboxButtons,
                })
            end

            local TotalTabs = 0
            local FirstTab
            local LastTab

            local Tabbox: any = {
                Type = "Tabbox",

                Connections = {},
                Destroyed = false,

                Visible = true,
                ActiveTab = nil,
                MaxHeight = Info.MaxHeight,

                BoxHolder = BoxHolder,
                Holder = TabboxHolder,
                Tabs = {},

                ParentBox = if IsNested then ParentObj else nil,
            }

            function Tabbox:UpdateCorners()
                for _, Tab in Tabbox.Tabs do
                    Tab:UpdateCorners()
                end
            end

            function Tabbox:Resize()
                if Tabbox.ActiveTab then
                    Tabbox.ActiveTab:Resize()
                end
            end

            function Tabbox:SetMaxHeight(MaxHeight: number?)
                if MaxHeight ~= nil then
                    assert(typeof(MaxHeight) == "number", "MaxHeight must be a number or nil")
                    assert(MaxHeight > 0, "MaxHeight must be higher than 0")
                end

                Tabbox.MaxHeight = MaxHeight
                Tabbox:Resize()
            end

            function Tabbox:AddTab(Name, IconName, MaxHeight)
                TotalTabs = TotalTabs + 1
                local TabIndex = TotalTabs

                LastTab = TabIndex
                if not FirstTab then
                    FirstTab = TabIndex
                end

                local IsNameEmpty = Name == nil or Trim(tostring(Name)) == ""
                local TabStoringIndex = IsNameEmpty and tostring(TabIndex) or Name

                local Button = New("TextButton", {
                    BackgroundColor3 = "BackgroundColor",
                    BackgroundTransparency = 0.35,
                    Size = UDim2.fromOffset(0, 34),
                    Text = "",
                    Parent = TabboxButtons,
                })

                local ButtonCorner = RegisterSpecificCorner(New("UICorner", {
                    TopLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
                    TopRightRadius = UDim.new(0, WindowInfo.CornerRadius),
                    BottomRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, 0),
                    Parent = Button,
                }), { TopLeft = true, TopRight = true }, true)

                local ButtonContent = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(0, 16),
                    Parent = Button,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 6),
                    Parent = ButtonContent,
                })

                local ButtonIcon
                local BoxIcon = Library:GetCustomIcon(IconName)
                if BoxIcon then
                    ButtonIcon = Library:CreateIcon(BoxIcon, {
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "ModuleAccentColor",
                        ImageTransparency = 0.45,
                        Size = UDim2.fromOffset(14, 14),
                        Parent = ButtonContent,
                    })
                end

                local ButtonLabel
                if not IsNameEmpty then
                    ButtonLabel = New("TextLabel", {
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        FontFace = "FontMedium",
                        Size = UDim2.fromOffset(0, 16),
                        Text = Name,
                        TextSize = 12,
                        TextTransparency = 0.45,
                        Parent = ButtonContent,
                    })
                end

                local Line = Library:MakeLine(Button, {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 1),
                })
                Library.Registry[Line].BackgroundColor3 = "InlineColor"
                Line.BackgroundColor3 = GetSchemeValue("InlineColor")
                Line.BackgroundTransparency = 0.3

                local ActiveLine = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 1),
                    BackgroundColor3 = "ModuleAccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0.5, 0, 1, 0),
                    Size = UDim2.new(0.58, 0, 0, 2),
                    Visible = false,
                    ZIndex = 2,
                    Parent = Button,
                })
                New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ActiveLine })

                local Container = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    Position = UDim2.fromOffset(0, 35),
                    ScrollBarImageColor3 = "MutedFontColor",
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 2,
                    ScrollingEnabled = false,
                    Size = UDim2.new(1, 0, 1, -35),
                    Visible = false,
                    Parent = TabboxHolder,
                })
                local List = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = Container,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 11),
                    PaddingLeft = UDim.new(0, 12),
                    PaddingRight = UDim.new(0, 12),
                    PaddingTop = UDim.new(0, 10),
                    Parent = Container,
                })

                local Tab = {
                    Type = "SubTab",
                    Name = Name,
                    MaxHeight = MaxHeight,

                    Connections = {},
                    Destroyed = false,

                    ButtonHolder = Button,
                    Container = Container,
                    ButtonCorner = ButtonCorner,

                    Tab = Tab,
                    Tabbox = Tabbox,

                    Elements = {},
                    DependencyBoxes = {},
                }

                function Tab:Show()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Hide()
                    end

                    Button.BackgroundTransparency = 1

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0 })
                    end

                    Line.Visible = false
                    ActiveLine.Visible = true

                    Container.Visible = true

                    Tabbox.ActiveTab = Tab
                    Tab:Resize()
                    Tabbox:RefreshPopOutPlaceholder()
                end

                function Tab:Hide()
                    Button.BackgroundTransparency = 0.35

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0.45
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0.45 })
                    end
                    Line.Visible = true
                    ActiveLine.Visible = false
                    Container.Visible = false

                    Tabbox.ActiveTab = nil
                end

                function Tab:Resize()
                    if Tabbox.ActiveTab ~= Tab or Tab.Destroyed then
                        return
                    end

                    local ContentSize = (List.AbsoluteContentSize.Y / math.max(Library.DPIScale, 0.01)) + 21
                    local FrameSize = ContentSize
                    local TabMaxHeight = Tab.MaxHeight or Tabbox.MaxHeight
                    if Tabbox.PoppedOut then
                        FrameSize = math.min(ContentSize, GetPopOutBodyMaxHeight(Tabbox, 35))
                    elseif typeof(TabMaxHeight) == "number" then
                        FrameSize = math.min(ContentSize, math.max(TabMaxHeight - 35, 0))
                    end

                    local NeedsScroll = ContentSize > FrameSize + 1
                    Container.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                    Container.ScrollingEnabled = NeedsScroll
                    Container.ScrollBarImageTransparency = if NeedsScroll then 0.65 else 1
                    TabboxHolder.Size = UDim2.new(1, 0, 0, FrameSize + 35)

                    if IsNested then
                        ParentObj:Resize()
                    end
                end

                table.insert(Tab.Connections, List:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    if Tab.Destroyed or Tabbox.ActiveTab ~= Tab then
                        return
                    end
                    Tab:Resize()
                end))

                function Tab:SetMaxHeight(NewMaxHeight: number?)
                    if NewMaxHeight ~= nil then
                        assert(typeof(NewMaxHeight) == "number", "MaxHeight must be a number or nil")
                        assert(NewMaxHeight > 0, "MaxHeight must be higher than 0")
                    end

                    Tab.MaxHeight = NewMaxHeight
                    Tab:Resize()
                end

                function Tab:UpdateCorners()
                    local Radius = WindowInfo.CornerRadius
                    local IsFirst = TabIndex == FirstTab
                    local IsLast = TabIndex == LastTab
                    Library.SpecificCornerMeta[ButtonCorner] = {
                        TopLeft = IsFirst,
                        TopRight = IsLast,
                        BottomLeft = false,
                        BottomRight = false,
                        Full = true,
                    }

                    ButtonCorner.TopLeftRadius = UDim.new(0, IsFirst and Radius or 0)
                    ButtonCorner.TopRightRadius = UDim.new(0, IsLast and Radius or 0)
                end

                function Tab:Destroy()
                    Tab.Destroyed = true

                    if Tab.Connections then
                        for _, Connection in Tab.Connections do
                            Connection:Disconnect()
                        end
                    end

                    for Index = #Tab.Elements, 1, -1 do
                        local Element = Tab.Elements[Index]
                        if Element and Element.Destroy then
                            Element:Destroy()
                        end
                    end
                    table.clear(Tab.Elements)

                    for Index = #Tab.DependencyBoxes, 1, -1 do
                        local SubDepbox = Tab.DependencyBoxes[Index]
                        if SubDepbox and SubDepbox.Destroy then
                            SubDepbox:Destroy()
                        end
                    end
                    table.clear(Tab.DependencyBoxes)

                    UnregisterCorner(ButtonCorner)

                    if Container then
                        Container:Destroy()
                    end

                    if Button then
                        Button:Destroy()
                    end
                end

                --// Execution \\--
                if not Tabbox.ActiveTab then
                    Tab:Show()
                end

                Button.MouseButton1Click:Connect(Tab.Show)

                Tab.AddTabbox = AddTabbox
                setmetatable(Tab, BaseGroupbox)

                Tabbox.Tabs[TabStoringIndex] = Tab
                Tabbox:UpdateCorners()

                return Tab, TabStoringIndex
            end

            Library:MakeBoxPopOut(Tabbox, {
                Enabled = Info.PopOut ~= false,
                MaxPopOutHeight = Info.MaxPopOutHeight,
                PopOutWidth = Info.PopOutWidth,

                Header = TabboxButtons,
                Children = function()
                    return { TabboxHolder }
                end,

                After = function()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Resize()
                    end
                    if IsNested then
                        ParentObj:Resize()
                    end
                end,
            })

            function Tabbox:Destroy()
                if Tabbox.PoppedOut then
                    Tabbox:SetPoppedOut(false)
                end

                Tabbox.Destroyed = true

                if Tabbox.Connections then
                    for _, Connection in Tabbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, SubTab in table.clone(Tabbox.Tabs) do
                    if SubTab and SubTab.Destroy then
                        SubTab:Destroy()
                    end
                end
                table.clear(Tabbox.Tabs)

                if Info.Name then
                    if Tab.Tabboxes[Info.Name] == Tabbox then
                        Tab.Tabboxes[Info.Name] = nil
                    end
                else
                    local TbIdx = table.find(Tab.Tabboxes, Tabbox)
                    if TbIdx then
                        table.remove(Tab.Tabboxes, TbIdx)
                    end
                end

                if TabboxHolder then
                    TabboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            if Info.Name then
                Tab.Tabboxes[Info.Name] = Tabbox
            else
                table.insert(Tab.Tabboxes, Tabbox)
            end

            return Tabbox
        end

        Tab.AddTabbox = AddTabbox

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Side = 1, Name = Name })
        end

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Side = 2, Name = Name })
        end

        function Tab:AddGroupbox(Info)
            Info = Library:Validate(Info, Templates.Groupbox)

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = (Info.Side == 1) and TabLeft or TabRight,
            })
            local BoxHolderList = New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 0),
                PaddingTop = UDim.new(0, 0),
                Parent = BoxHolder,
            })

            local GroupboxHolder

            local GroupboxTop
            local GroupboxLabel
            local GroupboxDescription

            local GroupboxContainer
            local GroupboxList

            local GroupboxCollapseArrow
            local GroupboxLine

            local GroupboxCorner
            do
                GroupboxHolder = New("Frame", {
                    BackgroundColor3 = "SurfaceColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                GroupboxCorner = RegisterCorner(New("UICorner", {
                    CornerRadius = UDim.new(0, 14),
                    Parent = GroupboxHolder,
                }), false)
                New("UIListLayout", {
                    Parent = GroupboxHolder,
                })

                GroupboxTop = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 40),
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 12),
                    PaddingRight = UDim.new(0, 14),
                    PaddingTop = UDim.new(0, 8),
                    Parent = GroupboxTop,
                })

                local BoxIcon = Library:GetCustomIcon(Info.IconName)
                if BoxIcon then
                    local IconBadge = New("Frame", {
                        AnchorPoint = Vector2.new(0, 0.5),
                        BackgroundColor3 = "AccentColor",
                        BackgroundTransparency = 0.81,
                        Position = UDim2.fromScale(0, 0.5),
                        Size = UDim2.fromOffset(24, 24),
                        Parent = GroupboxTop,
                    })
                    New("UICorner", {
                        CornerRadius = UDim.new(0, 7),
                        Parent = IconBadge,
                    })
                    Library:CreateIcon(BoxIcon, {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        ImageTransparency = 0,
                        Position = UDim2.fromScale(0.5, 0.5),
                        Size = UDim2.fromOffset(14, 14),
                        Parent = IconBadge,
                    })
                end

                local RightInset = if Info.DisableCollapsing ~= true then 20 else 0
                local IconInset = BoxIcon and 34 or 0
                local TextsFrame = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, IconInset, 0.5, 0),
                    Size = UDim2.new(1, -RightInset - IconInset, 0, 0),
                    Parent = GroupboxTop,
                })
                New("UIListLayout", {
                    Padding = UDim.new(0, 2),
                    Parent = TextsFrame,
                })

                GroupboxLabel = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    FontFace = "FontMedium",
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Name,
                    TextSize = 14,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = TextsFrame,
                })

                GroupboxDescription = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Description or "",
                    TextColor3 = "MutedFontColor",
                    TextSize = 11,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Visible = false,
                    Parent = TextsFrame,
                })

                GroupboxCollapseArrow = Library:CreateIcon(ArrowIcon, {
                    Visible = Info.DisableCollapsing ~= true,
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundTransparency = 1,
                    ImageColor3 = "MutedFontColor",
                    ImageTransparency = 0.2,
                    Position = UDim2.fromScale(1, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    Parent = GroupboxTop,
                }, true)

                local GroupboxLineWrap = New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Size = UDim2.new(1, 0, 0, 0),
                    Visible = false,
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 12),
                    PaddingRight = UDim.new(0, 12),
                    Parent = GroupboxLineWrap,
                })
                GroupboxLine = GroupboxLineWrap
                local InnerRule = Library:MakeLine(GroupboxLineWrap, {
                    Size = UDim2.new(1, 0, 0, 1),
                })
                Library.Registry[InnerRule].BackgroundColor3 = "InlineColor"
                InnerRule.BackgroundColor3 = GetSchemeValue("InlineColor")
                InnerRule.BackgroundTransparency = 0.72

                GroupboxContainer = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    LayoutOrder = 2,
                    ScrollBarImageColor3 = "MutedFontColor",
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 2,
                    ScrollingEnabled = false,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })

                GroupboxList = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = GroupboxContainer,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 14),
                    PaddingLeft = UDim.new(0, 14),
                    PaddingRight = UDim.new(0, 14),
                    PaddingTop = UDim.new(0, 4),
                    Parent = GroupboxContainer,
                })
            end

            local Groupbox: any = {
                Type = "Groupbox",

                Name = Info.Name,
                Description = Info.Description,

                Connections = {},
                Destroyed = false,

                Visible = true,
                Collapsed = false,
                MaxHeight = Info.MaxHeight,

                BoxHolder = BoxHolder,
                Holder = GroupboxHolder,
                Container = GroupboxContainer,

                Tab = Tab,
                DependencyBoxes = {},
                Elements = {}
            }

            local ResizeTween
            local CollapseArrowTween
            local LastTargetSize
            local LastContainerSize
            local LastNeedsScroll
            local LastCollapsed

            local function RefreshBoxHolderLayout()
                BoxHolder.AutomaticSize = Enum.AutomaticSize.None
                BoxHolder.Size = UDim2.new(1, 0, 0, BoxHolderList.AbsoluteContentSize.Y / math.max(Library.DPIScale, 0.01) + 8)
                BoxHolder.AutomaticSize = Enum.AutomaticSize.Y
            end
            Groupbox.RefreshBoxHolderLayout = RefreshBoxHolderLayout

            function Groupbox:Resize(Instant: boolean?)
                if Groupbox.Destroyed then
                    return
                end

                local Scale = math.max(Library.DPIScale, 0.01)
                local TopSize = (GroupboxTop.AbsoluteSize.Y / Scale)
                local ContentSize = (GroupboxList.AbsoluteContentSize.Y / Scale) + 21
                local ContainerSize = ContentSize
                if Groupbox.PoppedOut then
                    ContainerSize = math.min(ContainerSize, GetPopOutBodyMaxHeight(Groupbox, TopSize + 1))
                elseif typeof(Groupbox.MaxHeight) == "number" then
                    ContainerSize = math.min(ContainerSize, Groupbox.MaxHeight)
                end

                local NeedsScroll = ContentSize > ContainerSize + 1
                local TargetSize = UDim2.new(1, 0, 0, if Groupbox.Collapsed then TopSize else (TopSize + 1 + ContainerSize))
                if
                    LastTargetSize == TargetSize
                    and LastContainerSize == ContainerSize
                    and LastNeedsScroll == NeedsScroll
                    and LastCollapsed == Groupbox.Collapsed
                then
                    return
                end
                LastTargetSize = TargetSize
                LastContainerSize = ContainerSize
                LastNeedsScroll = NeedsScroll
                LastCollapsed = Groupbox.Collapsed

                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                GroupboxContainer.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                GroupboxContainer.ScrollingEnabled = NeedsScroll
                GroupboxContainer.ScrollBarImageTransparency = if NeedsScroll then 0.55 else 1

                GroupboxContainer.Size = UDim2.new(1, 0, 0, ContainerSize)
                GroupboxLine.Visible = not Groupbox.Collapsed

                if not Instant and Library.Animations and Library.Animations.Groupbox then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxHolder, TweenInfo, { Size = TargetSize })
                    ResizeTween = Tween

                    Tween.Completed:Once(function()
                        if ResizeTween == Tween then
                            StopTween(ResizeTween, true)
                            ResizeTween = nil
                        end

                        RefreshBoxHolderLayout()
                    end)

                    Tween:Play()
                else
                    GroupboxHolder.Size = TargetSize
                    RefreshBoxHolderLayout()
                end
            end

            table.insert(Groupbox.Connections, GroupboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if Groupbox.Visible == false or Groupbox.Destroyed then
                    return
                end

                Groupbox:Resize()
            end))

            function Groupbox:SetDescription(Description: string | nil)
                GroupboxDescription.Text = Description or ""
                GroupboxDescription.Visible = (Description ~= nil)

                Groupbox:Resize()
            end

            function Groupbox:SetCollapsed(Collapsed: boolean)
                if Info.DisableCollapsing == true then return end
                Groupbox.Collapsed = Collapsed

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                local TargetRotation = if Collapsed then 0 else 180

                GroupboxContainer.Visible = not Collapsed
                if Library.Animations and Library.Animations.Groupbox then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxCollapseArrow, TweenInfo, { Rotation = TargetRotation })
                    CollapseArrowTween = Tween

                    Tween.Completed:Once(function()
                        if CollapseArrowTween == Tween then
                            StopTween(CollapseArrowTween, true)
                            CollapseArrowTween = nil
                        end
                    end)

                    Tween:Play()
                else
                    GroupboxCollapseArrow.Rotation = TargetRotation
                end

                Groupbox:Resize()
            end

            function Groupbox:ToggleCollapsed()
                if Info.DisableCollapsing == true then return end
                Groupbox:SetCollapsed(not Groupbox.Collapsed)
            end

            function Groupbox:SetMaxHeight(MaxHeight: number?)
                if MaxHeight ~= nil then
                    assert(typeof(MaxHeight) == "number", "MaxHeight must be a number or nil")
                    assert(MaxHeight > 0, "MaxHeight must be higher than 0")
                end

                Groupbox.MaxHeight = MaxHeight
                Groupbox:Resize()
            end

            Library:MakeBoxPopOut(Groupbox, {
                Enabled = Info.PopOut ~= false,
                MaxPopOutHeight = Info.MaxPopOutHeight,
                PopOutWidth = Info.PopOutWidth,

                Header = GroupboxTop,
                Children = function()
                    local Children = {}
                    for _, Child in BoxHolder:GetChildren() do
                        if Child:IsA("GuiObject") and Child ~= Groupbox.PopOutPlaceholder then
                            table.insert(Children, Child)
                        end
                    end
                    return Children
                end,

                Before = function()
                    GroupboxCollapseArrow.Visible = false
                end,
                After = function()
                    GroupboxCollapseArrow.Visible = Info.DisableCollapsing ~= true
                    Groupbox:Resize()
                end
            })

            function Groupbox:Destroy()
                if Groupbox.PoppedOut then
                    Groupbox:SetPoppedOut(false)
                end

                Groupbox.Destroyed = true

                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                if Groupbox.Connections then
                    for _, Connection in Groupbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for Index = #Groupbox.Elements, 1, -1 do
                    local Element = Groupbox.Elements[Index]
                    if Element and Element.Destroy then
                        Element:Destroy()
                    end
                end
                table.clear(Groupbox.Elements)

                for Index = #Groupbox.DependencyBoxes, 1, -1 do
                    local SubDepbox = Groupbox.DependencyBoxes[Index]
                    if SubDepbox and SubDepbox.Destroy then
                        SubDepbox:Destroy()
                    end
                end
                table.clear(Groupbox.DependencyBoxes)

                UnregisterCorner(GroupboxCorner)

                if Tab.Groupboxes[Info.Name] == Groupbox then
                    Tab.Groupboxes[Info.Name] = nil
                end

                if GroupboxHolder then
                    GroupboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            function Groupbox:SetVisible(Visible: boolean)
                Groupbox.Visible = Visible
                BoxHolder.Visible = Visible
                SyncPopOutVisibility(Groupbox)

                if Visible == true and Library.Searching then
                    Library:UpdateSearch(Library.SearchText)
                end
            end

            function Groupbox:Show()
                Groupbox:SetVisible(true)
            end

            function Groupbox:Hide()
                Groupbox:SetVisible(false)
            end

            if Info.DisableCollapsing ~= true then
                GroupboxCollapseArrow.MouseButton1Click:Connect(function()
                    Groupbox:ToggleCollapsed()
                end)

                --// Clicking anywhere on a collapsed groupbox expands it (ignores drags and the arrow itself)
                local PressPosition: Vector3? = nil
                local function IsClickInput(Input: InputObject)
                    return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
                end
                local function IsOverArrow(Position: Vector3)
                    local ArrowPos, ArrowSize = GroupboxCollapseArrow.AbsolutePosition, GroupboxCollapseArrow.AbsoluteSize
                    return Position.X >= ArrowPos.X and Position.X <= ArrowPos.X + ArrowSize.X
                        and Position.Y >= ArrowPos.Y and Position.Y <= ArrowPos.Y + ArrowSize.Y
                end

                table.insert(Groupbox.Connections, GroupboxHolder.InputBegan:Connect(function(Input: InputObject)
                    if IsClickInput(Input) and Groupbox.Collapsed and not Groupbox.PoppedOut then
                        PressPosition = Input.Position
                    end
                end))
                table.insert(Groupbox.Connections, GroupboxHolder.InputEnded:Connect(function(Input: InputObject)
                    if not IsClickInput(Input) or not PressPosition then
                        return
                    end

                    local Start = PressPosition
                    PressPosition = nil
                    if not Groupbox.Collapsed or Groupbox.PoppedOut or IsOverArrow(Input.Position) then
                        return
                    end
                    if (Input.Position - Start).Magnitude > 5 then
                        return
                    end

                    Groupbox:SetCollapsed(false)
                end))
            end

            Groupbox.AddTabbox = AddTabbox
            setmetatable(Groupbox, BaseGroupbox)

            Groupbox:Resize()
            Tab.Groupboxes[Info.Name] = Groupbox

            if Info.Visible == false then
                Groupbox:Hide()
            end

            if Info.DisableCollapsing ~= true and Info.Collapsed == true then
                Groupbox:SetCollapsed(true)
            end

            return Groupbox
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddLeftGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 1, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddRightGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 2, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab or (Library.ActiveTab and Library.ActiveTab.ParentTab == Tab) then
                return
            end

            TweenService:Create(TabLabel, Library.HoverTweenInfo, {
                TextColor3 = if Hovering then GetSchemeValue("FontColor") else GetSchemeValue("MutedFontColor"):Lerp(GetSchemeValue("FontColor"), 0.35),
                TextTransparency = 0,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.HoverTweenInfo, {
                    ImageColor3 = if Hovering then GetSchemeValue("FontColor") else GetSchemeValue("MutedFontColor"):Lerp(GetSchemeValue("FontColor"), 0.30),
                    ImageTransparency = 0,
                }):Play()
            end
        end

        function Tab:SetSelected(Selected: boolean)
            Tab.Selected = Selected == true
            --// Top tabs carry a muted fill and a thin active underline.
            local Pill = Selected and (not TabBar or WindowInfo.TabLayout == "Top")
            if _TabEntry.Underline then
                local IsHeaderLevel = if IconRail.Visible then ParentTab ~= nil else ParentTab == nil
                _TabEntry.Underline.Visible = Selected and WindowInfo.TabLayout == "Top" and IsHeaderLevel
            end
            local function TweenChildHolder(OwnerTab, Show: boolean)
                local Holder = OwnerTab and OwnerTab.SideChildHolder
                if not Holder then return end
                OwnerTab.SideAnimToken = (OwnerTab.SideAnimToken or 0) + 1
                local MyTok = OwnerTab.SideAnimToken
                local TargetH = 0
                if Show then
                    local Layout = Holder:FindFirstChildOfClass("UIListLayout")
                    local Pad = Holder:FindFirstChildOfClass("UIPadding")
                    local PTop = Pad and Pad.PaddingTop.Offset or 0
                    local PBot = Pad and Pad.PaddingBottom.Offset or 0
                    local Gap = Layout and Layout.Padding.Offset or 0
                    local N = 0
                    for _, Ch in ipairs(Holder:GetChildren()) do
                        if Ch:IsA("GuiObject") then
                            N += 1
                            local H = Ch.Size.Y.Offset
                            TargetH += (if H > 0 then H else 28)
                        end
                    end
                    if N > 1 then TargetH += Gap * (N - 1) end
                    TargetH += PTop + PBot
                end
                Holder.AutomaticSize = Enum.AutomaticSize.None
                Holder.ClipsDescendants = true
                if Show then
                    if not Holder.Visible then
                        Holder.Size = UDim2.new(1, 0, 0, 0)
                        Holder.Visible = true
                    end
                    local tw = TweenService:Create(Holder, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                        Size = UDim2.new(1, 0, 0, TargetH),
                    })
                    tw:Play()
                elseif Holder.Visible then
                    local tw = TweenService:Create(Holder, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                        Size = UDim2.new(1, 0, 0, 0),
                    })
                    tw.Completed:Once(function()
                        if OwnerTab.SideAnimToken == MyTok then
                            Holder.Visible = false
                        end
                    end)
                    tw:Play()
                end
            end

            if Tab.SideChildren and #Tab.SideChildren > 0 then
                local IsChildActive = false
                for _, c in ipairs(Tab.SideChildren) do
                    if Library.ActiveTab == c then IsChildActive = true break end
                end
                TweenChildHolder(Tab, Selected or IsChildActive)
            elseif Tab.SideParent and Tab.SideParent.SideChildHolder then
                if Selected then
                    TweenChildHolder(Tab.SideParent, true)
                else
                    task.defer(function()
                        local Act = Library.ActiveTab
                        local Keep = (Act == Tab.SideParent)
                        for _, c in ipairs(Tab.SideParent.SideChildren or {}) do
                            if Act == c then Keep = true break end
                        end
                        TweenChildHolder(Tab.SideParent, Keep)
                    end)
                end
            end
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = Pill and 0 or 1,
            }):Play()
            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = 1,
            }):Play()
            if TabBar then
                TabBar.Visible = false
            end
            if Selected and WindowInfo.TabLayout == "Side" and SidebarPanel then
                local Pill = SidebarPanel:FindFirstChild("SideActivePill")
                local AnchorBtn = if ParentTab and ParentTab.Button then ParentTab.Button else TabButton
                if Pill and AnchorBtn then
                    local function GlidePill()
                        if not (Pill.Parent and AnchorBtn.Parent and SidebarPanel.Visible and Tab.Selected) then return end
                        local Scale = math.max(Library.DPIScale, 0.01)
                        local TargetY = ((AnchorBtn.AbsolutePosition.Y + AnchorBtn.AbsoluteSize.Y * 0.5) - SidebarPanel.AbsolutePosition.Y) / Scale
                        local TabsTop = (Tabs.AbsolutePosition.Y - SidebarPanel.AbsolutePosition.Y) / Scale
                        local TabsBot = TabsTop + (Tabs.AbsoluteSize.Y / Scale)
                        if TargetY >= (TabsTop - 2) and TargetY <= (TabsBot + 2) then
                            Pill.BackgroundColor3 = GetSchemeValue("AccentColor")
                            if not Pill.Visible then
                                Pill.Position = UDim2.fromOffset(0, TargetY)
                                Pill.Visible = true
                            else
                                TweenService:Create(Pill, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                    Position = UDim2.fromOffset(0, TargetY),
                                }):Play()
                            end
                        else
                            Pill.Visible = false
                        end
                    end
                    GlidePill()
                    task.delay(0.06, GlidePill)
                    task.delay(0.26, GlidePill)
                end
            end
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextColor3 = if Selected then GetSchemeValue("FontColor") else GetSchemeValue("MutedFontColor"):Lerp(GetSchemeValue("FontColor"), 0.35),
                TextTransparency = 0,
            }):Play()
            if TabIcon then
                local IconColor = if Selected then GetSchemeValue("AccentColor") else GetSchemeValue("MutedFontColor"):Lerp(GetSchemeValue("FontColor"), 0.30)
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageColor3 = IconColor,
                    ImageTransparency = 0,
                }):Play()
            end
        end

        function Tab:Show()
            --// If this sidebar tab owns nested children, open the first child immediately (never show an empty page!)
            if Tab.SideChildren and #Tab.SideChildren > 0 then
                Tab.SideChildren[1]:Show()
                return
            end

            --// A module restores its last visible section, or shows its own page if there are none.
            local SubTab = GetVisibleSection(Tab)
            if SubTab then
                SubTab:Show()
                return
            end

            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide(true)
            end

            Tab:SetSelected(true)

            Window:ShowTabInfo(Name, Description, if ParentTab then ParentTab.Name elseif Category then Category.Name else nil)

            Library.ActiveTab = Tab
            local Child = Tab
            local Module = ParentTab
            while Module do
                Module.ActiveSubTab = Child
                Child = Module
                Module = Module.ParentTab
            end
            SyncSubTabStrips()
            Library:PlayTabAnimation(Tab, true)
            Tab:RefreshSides()

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText, true)
            end
        end

        function Tab:Hide(DeferNavigation)
            if CurrentMenu and CurrentMenu.Holder:IsDescendantOf(TabContainer) then
                CloseMenus(nil)
            end
            Tab:SetSelected(false)

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
            if not DeferNavigation then
                SyncSubTabStrips()
            end
        end

        --// Adds a tab inside this one. In Side mode (InlineSubTabs ~= false), cards stack directly
        --// on the parent tab's 2-column scrollable canvas (no inner sub-tab bar / page switch needed).
        function Tab:AddSubTab(...)
            local Info
            if select("#", ...) == 1 and typeof(...) == "table" then
                Info = table.clone((...))
            else
                Info = {
                    Name = select(1, ...),
                    Icon = select(2, ...),
                    Description = select(3, ...),
                    Order = select(4, ...),
                }
            end

            if WindowInfo.TabLayout == "Side" and WindowInfo.InlineSubTabs ~= false then
                local Proxy = {
                    Name = Info.Name or Tab.Name,
                    Description = Info.Description,
                    ParentTab = Tab,
                    Tab = Tab,
                    Window = Window,
                    Container = Tab.Container,
                    Sides = Tab.Sides,
                    Visible = true,
                    Type = "Tab",
                }
                setmetatable(Proxy, { __index = Tab })
                function Proxy:Show()
                    Tab:Show()
                end
                function Proxy:Hide() end
                function Proxy:SetVisible(Visible: boolean)
                    Proxy.Visible = Visible ~= false
                end
                function Proxy:AddGroupbox(BoxInfo)
                    return Tab:AddGroupbox(BoxInfo)
                end
                function Proxy:AddLeftGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
                    return Tab:AddLeftGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
                end
                function Proxy:AddRightGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
                    return Tab:AddRightGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
                end
                function Proxy:AddTabbox(BoxInfo)
                    return Tab:AddTabbox(BoxInfo)
                end
                function Proxy:AddLeftTabbox(Name, IconName)
                    return Tab:AddLeftTabbox(Name, IconName)
                end
                function Proxy:AddRightTabbox(Name, IconName)
                    return Tab:AddRightTabbox(Name, IconName)
                end
                return Proxy
            end

            if not Tab.SubTabStrip then
                Tab.SubTabStrip = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    CanvasSize = UDim2.fromScale(0, 0),
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    ScrollingDirection = Enum.ScrollingDirection.X,
                    Size = UDim2.new(1, 0, 0, TabBarHeight),
                    Visible = false,
                    Parent = Container,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, math.max(TabButtonsStyle.Gap, 4)),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Parent = Tab.SubTabStrip,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 2),
                    PaddingRight = UDim.new(0, 2),
                    Parent = Tab.SubTabStrip,
                })

                Tab.SubHolder = New("Frame", {
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    Position = UDim2.fromOffset(0, TabBarHeight + 6),
                    Size = UDim2.new(1, 0, 1, -TabBarHeight - 6),
                    Visible = false,
                    Parent = Container,
                })
            end

            Info.ParentTab = Tab
            local SubTab = Window:AddTab(Info)
            table.insert(Tab.SubTabs, SubTab)

            --// The parent was showing its own (empty) page; move onto the new sub-tab
            if Library.ActiveTab == Tab then
                SubTab:Show()
            else
                SyncSubTabStrips()
            end

            return SubTab
        end

        --// Expandable nested sidebar sub-tabs (BigFroot "Farm -> Farm / Bosses" tree)
        function Tab:AddSidebarTab(Info)
            if typeof(Info) == "string" then
                Info = { Name = Info }
            end
            Info = table.clone(Info or {})
            Info.Category = Category
            Info.SideChildOf = Tab
            if not Tab.SideChildren then
                Tab.SideChildren = {}
                local ParentList = TabButton.Parent
                local ChildHolder = New("Frame", {
                    Name = "SideChildHolder",
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    LayoutOrder = TabButton.LayoutOrder,
                    Size = UDim2.new(1, 0, 0, 0),
                    Visible = false,
                    Parent = ParentList,
                })
                New("UIListLayout", {
                    Padding = UDim.new(0, 1),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = ChildHolder,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 16),
                    PaddingTop = UDim.new(0, 1),
                    PaddingBottom = UDim.new(0, 3),
                    Parent = ChildHolder,
                })
                Tab.SideChildHolder = ChildHolder
            end

            --// Put child tab cleanly inside ChildHolder with indented style
            local ChildTab = Window:AddTab(Info)
            if ChildTab and ChildTab.Button then
                ChildTab.Button.Parent = Tab.SideChildHolder
                ChildTab.Button.Size = UDim2.new(1, 0, 0, 28)
                ChildTab.Button.LayoutOrder = #Tab.SideChildren + 1
                for _, d in ipairs(ChildTab.Button:GetDescendants()) do
                    if d:IsA("ImageLabel") then d.Size = UDim2.fromOffset(14, 14) end
                    if d:IsA("TextLabel") then d.TextSize = 13 end
                end
            end
            ChildTab.SideParent = Tab
            table.insert(Tab.SideChildren, ChildTab)

            local function SyncChildrenVis()
                if not Tab.SideChildHolder then return end
                --// Keep parent icon rose when one of its children is active
                if TabIcon then
                    TabIcon.ImageColor3 = GetSchemeValue("AccentColor")
                end
            end
            local OrigShow = ChildTab.Show
            function ChildTab:Show()
                OrigShow(ChildTab)
                SyncChildrenVis()
            end
            return ChildTab
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and IsWithinTab(Library.ActiveTab, Tab) then
                Library.ActiveTab:Hide(true)
                OpenNavigationFallback(ParentTab)
            else
                SyncSubTabStrips()
            end
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            local Reopen = not Library.Unloaded and IsWithinTab(Library.ActiveTab, Tab)
            Tab.Destroyed = true
            if Reopen then
                Library.ActiveTab:Hide(true)
            end

            for _, SubTab in table.clone(Tab.SubTabs) do
                SubTab:Destroy()
            end
            if Tab.SubTabStrip then
                Tab.SubTabStrip:Destroy()
                Tab.SubHolder:Destroy()
            end
            if ParentTab then
                local Index = table.find(ParentTab.SubTabs, Tab)
                if Index then
                    table.remove(ParentTab.SubTabs, Index)
                end
                if ParentTab.ActiveSubTab == Tab then
                    ParentTab.ActiveSubTab = nil
                end
            end

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            for _, Groupbox in table.clone(Tab.Groupboxes) do
                if Groupbox.Destroy then
                    Groupbox:Destroy()
                end
            end
            table.clear(Tab.Groupboxes)

            for _, Tabbox in table.clone(Tab.Tabboxes) do
                if Tabbox.Destroy then
                    Tabbox:Destroy()
                end
            end
            table.clear(Tab.Tabboxes)

            for Index = #Tab.DependencyGroupboxes, 1, -1 do
                local DepGroupbox = Tab.DependencyGroupboxes[Index]
                if DepGroupbox and DepGroupbox.Destroy then
                    DepGroupbox:Destroy()
                end
            end
            table.clear(Tab.DependencyGroupboxes)

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[TabKey] = nil
            if Reopen then
                OpenNavigationFallback(ParentTab)
            elseif not Library.Unloaded then
                SyncSubTabStrips()
            end
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Library.Tabs[TabKey] = Tab
        RegisterIconRail(Tab, TabButton, Name, Icon)

        return Tab
    end

    function Window:AddKeyTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        Icon = Icon or "key"

        local TabButton: TextButton
        local TabLabel
        local TabIcon
        local TabStroke
        local TabBar
        local KeyTabEntry

        local TabContainer
        local KeyTabLayout

        Icon = if Icon == "key" then KeyIcon else Library:GetCustomIcon(Icon)
        do
            TabButton, TabLabel, TabIcon, TabStroke, TabBar, KeyTabEntry = CreateTabButton(Name, Icon, Order)

            --// Tab Container \\--
            TabContainer = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarImageColor3 = "MutedFontColor",
                ScrollBarImageTransparency = 0.72,
                ScrollBarThickness = 2,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
            KeyTabLayout = New("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 10),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 12),
                PaddingLeft = UDim.new(0, 4),
                PaddingRight = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 12),
                Parent = TabContainer,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,
            IsKeyTab = true,

            Connections = {},
            Destroyed = false,
            Selected = false,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Elements = {},
            DependencyBoxes = {},

            Window = Window,
            Button = TabButton,
            Container = TabContainer
        }

        local function SyncKeyTabAlign()
            if Tab.Destroyed then
                return
            end
            local ContentY = KeyTabLayout.AbsoluteContentSize.Y + 24 * Library.DPIScale
            local ViewY = TabContainer.AbsoluteSize.Y
            KeyTabLayout.VerticalAlignment = if ViewY > 0 and ContentY > ViewY
                then Enum.VerticalAlignment.Top
                else Enum.VerticalAlignment.Center
        end
        table.insert(Tab.Connections, KeyTabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(SyncKeyTabAlign))
        table.insert(Tab.Connections, TabContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(SyncKeyTabAlign))

        --// AddKeyBox(Callback) -> Callback(Key)
        --// AddKeyBox(ExpectedKey, Callback) -> Callback(Success, Key)
        --// AddKeyBox(Info) -> card with title, status, Get key / Premium buttons and optional saved key
        function Tab:AddKeyBox(...)
            local Info
            if typeof(...) == "table" then
                Info = select(1, ...)
            elseif typeof(...) == "function" then
                Info = { Callback = select(1, ...), Legacy = true }
            else
                Info = { ExpectedKey = select(1, ...), Callback = select(2, ...) }
            end

            assert(typeof(Info.Callback) == "function" or Info.ExpectedKey or Info.Validate, "AddKeyBox needs a Callback, ExpectedKey or Validate")

            local Checking = false
            local KeyBox = {}

            local function Corner(Parent, Radius)
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Radius or Library.CornerRadius),
                        Parent = Parent,
                    })
                )
            end

            local function Recolor(Instance, Property, Key)
                Library.Registry[Instance][Property] = Key
                TweenService:Create(Instance, Library.TweenInfo, {
                    [Property] = Library.Scheme[Key],
                }):Play()
            end

            --// Card \\--
            local Card = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = "SurfaceColor",
                Size = UDim2.new(1, -16, 0, 0),
                Parent = TabContainer,
            })
            New("UISizeConstraint", {
                MaxSize = Vector2.new(360, math.huge),
                Parent = Card,
            })
            Library:AddOutline(Card, 0.22)
            Corner(Card)
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 16),
                PaddingLeft = UDim.new(0, 18),
                PaddingRight = UDim.new(0, 18),
                PaddingTop = UDim.new(0, 16),
                Parent = Card,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 10),
                Parent = Card,
            })

            local function Label(Text, Size, Color, Order, Font)
                return New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    FontFace = Font or "Font",
                    LayoutOrder = Order,
                    Size = UDim2.fromScale(1, 0),
                    Text = Text,
                    TextColor3 = Color,
                    TextSize = Size,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Card,
                })
            end

            --// Header \\--
            local Header = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = Card,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 3),
                Parent = Header,
            })

            local TitleRow = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 20),
                Parent = Header,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 7),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TitleRow,
            })
            New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = "FontBold",
                Size = UDim2.fromScale(0, 1),
                Text = Info.Title or Name,
                TextSize = 16,
                Parent = TitleRow,
            })
            local Dot = New("Frame", {
                BackgroundColor3 = "AccentColor",
                LayoutOrder = 1,
                Size = UDim2.fromOffset(7, 7),
                Parent = TitleRow,
            })
            Corner(Dot, 4)

            if Info.Subtitle then
                New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Subtitle,
                    TextColor3 = "MutedFontColor",
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Header,
                })
            end

            New("Frame", {
                BackgroundColor3 = "OutlineColor",
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 1),
                Parent = Card,
            })

            Label(Info.Text or "Enter your key to continue.", 13, "MutedFontColor", 3)

            --// Input \\--
            local Box = New("TextBox", {
                BackgroundColor3 = "MainColor",
                ClearTextOnFocus = false,
                LayoutOrder = 4,
                PlaceholderText = Info.Placeholder or "your key...",
                Size = UDim2.new(1, 0, 0, 32),
                TextSize = 14,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Card,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 10),
                Parent = Box,
            })
            local BoxStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = "OutlineColor",
                Parent = Box,
            })
            Corner(Box)

            local Status = Label("", 12, "RedColor", 5)
            Status.Visible = false

            --// Buttons \\--
            local function MakeButton(Text, Primary, Parent, Order, Size)
                local BgKey = Primary and "AccentColor" or "MainColor"
                local Button = New("TextButton", {
                    BackgroundColor3 = BgKey,
                    FontFace = "FontBold",
                    LayoutOrder = Order,
                    Size = Size,
                    Text = Text,
                    TextColor3 = Primary and "BackgroundColor" or "FontColor",
                    TextSize = 14,
                    Parent = Parent,
                })
                Corner(Button)
                if not Primary then
                    New("UIStroke", {
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                        Color = "OutlineColor",
                        Parent = Button,
                    })
                end

                local Scale = New("UIScale", { Parent = Button })
                BindInteraction(Button, {
                    Scale = Scale,
                    PressScale = 0.97,
                    Enabled = function()
                        return not Checking
                    end,
                    OnHover = function(Hovering)
                        local Base = Library.Scheme[BgKey]
                        TweenService:Create(Button, Library.TweenInfo, {
                            BackgroundColor3 = Hovering and Library:GetBetterColor(Base, Primary and -12 or 8) or Base,
                        }):Play()
                    end,
                })

                return Button
            end

            local CheckText = Info.ButtonText or "Check key"
            local CheckButton = MakeButton(CheckText, true, Card, 6, UDim2.new(1, 0, 0, 32))

            local function RunAction(Action, Copied)
                if typeof(Action) == "function" then
                    Action()
                elseif typeof(Action) == "string" then
                    if setclipboard then
                        setclipboard(Action)
                    end
                    Library:Notify({
                        Title = Copied,
                        Description = setclipboard and "Link copied to clipboard." or Action,
                        Time = 3,
                    })
                end
            end

            local Secondary = {}
            if Info.GetKey then
                table.insert(Secondary, { Info.GetKeyText or "Get key", Info.GetKey })
            end
            if Info.Premium then
                table.insert(Secondary, { Info.PremiumText or "Buy premium", Info.Premium })
            end

            if #Secondary > 0 then
                local Row = New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 7,
                    Size = UDim2.new(1, 0, 0, 30),
                    Parent = Card,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 8),
                    Parent = Row,
                })

                local Gap = 8 * (#Secondary - 1) / #Secondary
                for Index, Entry in Secondary do
                    local Button = MakeButton(Entry[1], false, Row, Index, UDim2.new(1 / #Secondary, -Gap, 1, 0))
                    Button.MouseButton1Click:Connect(function()
                        RunAction(Entry[2], Entry[1])
                    end)
                end
            end

            if Info.Footer then
                Label(Info.Footer, 12, "MutedFontColor", 8)
            end

            --// Logic \\--
            function KeyBox:SetStatus(Text: string?, Success: boolean?)
                Status.Visible = Text ~= nil and Text ~= ""
                Status.Text = Text or ""
                Recolor(Status, "TextColor3", Success and "AccentColor" or "RedColor")
                Recolor(BoxStroke, "Color", if Text == nil or Text == "" then "OutlineColor" elseif Success then "AccentColor" else "RedColor")
            end

            local function Validate(Key)
                if Info.Validate then
                    return Info.Validate(Key)
                end

                local Expected = Info.ExpectedKey
                if typeof(Expected) == "table" then
                    return table.find(Expected, Key) ~= nil
                end

                return Key == Expected
            end

            function KeyBox:Submit()
                if Checking then
                    return
                end

                local Key = Box.Text:gsub("^%s+", ""):gsub("%s+$", "")
                if Key == "" then
                    KeyBox:SetStatus("Enter a key first.", false)
                    return
                end

                if Info.Legacy then
                    Info.Callback(Key)
                    return
                end

                Checking = true
                CheckButton.Text = "Checking..."
                KeyBox:SetStatus(nil)

                task.spawn(function()
                    local Ok, Success, Message = pcall(Validate, Key)
                    if not Ok then
                        Success, Message = false, "Couldn't check key."
                    end
                    Success = Success == true

                    Checking = false
                    CheckButton.Text = CheckText
                    KeyBox:SetStatus(Message or (Success and "Key accepted." or "Invalid key."), Success)

                    if Success and Info.SaveKey and writefile then
                        if isfolder and makefolder then
                            local Segments = tostring(Info.SaveKey):gsub("\\", "/"):split("/")
                            local Built = ""
                            for I = 1, #Segments - 1 do
                                Built = if Built == "" then Segments[I] else (Built .. "/" .. Segments[I])
                                if not isfolder(Built) then
                                    pcall(makefolder, Built)
                                end
                            end
                        end
                        pcall(writefile, Info.SaveKey, Key)
                    end

                    if Info.Callback then
                        Info.Callback(Success, Key)
                    end
                end)
            end

            Box.Focused:Connect(function()
                if not Status.Visible then
                    Recolor(BoxStroke, "Color", "AccentColor")
                end
            end)
            Box.FocusLost:Connect(function(EnterPressed)
                if not Status.Visible then
                    Recolor(BoxStroke, "Color", "OutlineColor")
                end
                if EnterPressed then
                    KeyBox:Submit()
                end
            end)
            Box:GetPropertyChangedSignal("Text"):Connect(function()
                if Status.Visible and not Checking then
                    KeyBox:SetStatus(nil)
                end
            end)
            CheckButton.MouseButton1Click:Connect(KeyBox.Submit)

            --// Saved key: prefill and check it straight away \\--
            if Info.SaveKey and isfile and readfile then
                local Ok, Saved = pcall(function()
                    return isfile(Info.SaveKey) and readfile(Info.SaveKey)
                end)
                if Ok and typeof(Saved) == "string" and Saved ~= "" then
                    Box.Text = Saved
                    task.defer(KeyBox.Submit)
                end
            end

            KeyBox.Box = Box
            KeyBox.Card = Card
            return KeyBox
        end

        function Tab:SetSelected(Selected: boolean)
            Tab.Selected = Selected == true
            local Pill = Selected and (not TabBar or WindowInfo.TabLayout == "Top")
            if KeyTabEntry and KeyTabEntry.Underline then
                KeyTabEntry.Underline.Visible = Selected and WindowInfo.TabLayout == "Top" and not IconRail.Visible
            end
            local function TweenChildHolder(OwnerTab, Show: boolean)
                local Holder = OwnerTab and OwnerTab.SideChildHolder
                if not Holder then return end
                OwnerTab.SideAnimToken = (OwnerTab.SideAnimToken or 0) + 1
                local MyTok = OwnerTab.SideAnimToken
                local TargetH = 0
                if Show then
                    local Layout = Holder:FindFirstChildOfClass("UIListLayout")
                    local Pad = Holder:FindFirstChildOfClass("UIPadding")
                    local PTop = Pad and Pad.PaddingTop.Offset or 0
                    local PBot = Pad and Pad.PaddingBottom.Offset or 0
                    local Gap = Layout and Layout.Padding.Offset or 0
                    local N = 0
                    for _, Ch in ipairs(Holder:GetChildren()) do
                        if Ch:IsA("GuiObject") then
                            N += 1
                            local H = Ch.Size.Y.Offset
                            TargetH += (if H > 0 then H else 28)
                        end
                    end
                    if N > 1 then TargetH += Gap * (N - 1) end
                    TargetH += PTop + PBot
                end
                Holder.AutomaticSize = Enum.AutomaticSize.None
                Holder.ClipsDescendants = true
                if Show then
                    if not Holder.Visible then
                        Holder.Size = UDim2.new(1, 0, 0, 0)
                        Holder.Visible = true
                    end
                    local tw = TweenService:Create(Holder, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                        Size = UDim2.new(1, 0, 0, TargetH),
                    })
                    tw:Play()
                elseif Holder.Visible then
                    local tw = TweenService:Create(Holder, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                        Size = UDim2.new(1, 0, 0, 0),
                    })
                    tw.Completed:Once(function()
                        if OwnerTab.SideAnimToken == MyTok then
                            Holder.Visible = false
                        end
                    end)
                    tw:Play()
                end
            end

            if Tab.SideChildren and #Tab.SideChildren > 0 then
                local IsChildActive = false
                for _, c in ipairs(Tab.SideChildren) do
                    if Library.ActiveTab == c then IsChildActive = true break end
                end
                TweenChildHolder(Tab, Selected or IsChildActive)
            elseif Tab.SideParent and Tab.SideParent.SideChildHolder then
                if Selected then
                    TweenChildHolder(Tab.SideParent, true)
                else
                    task.defer(function()
                        local Act = Library.ActiveTab
                        local Keep = (Act == Tab.SideParent)
                        for _, c in ipairs(Tab.SideParent.SideChildren or {}) do
                            if Act == c then Keep = true break end
                        end
                        TweenChildHolder(Tab.SideParent, Keep)
                    end)
                end
            end
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = Pill and 0 or 1,
            }):Play()
            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = 1,
            }):Play()
            if TabBar then
                TabBar.Visible = false
            end
            if Selected and WindowInfo.TabLayout == "Side" and SidebarPanel then
                local Pill = SidebarPanel:FindFirstChild("SideActivePill")
                local AnchorBtn = TabButton
                if Pill and AnchorBtn then
                    local function GlidePill()
                        if not (Pill.Parent and AnchorBtn.Parent and SidebarPanel.Visible and Tab.Selected) then return end
                        local Scale = math.max(Library.DPIScale, 0.01)
                        local TargetY = ((AnchorBtn.AbsolutePosition.Y + AnchorBtn.AbsoluteSize.Y * 0.5) - SidebarPanel.AbsolutePosition.Y) / Scale
                        local TabsTop = (Tabs.AbsolutePosition.Y - SidebarPanel.AbsolutePosition.Y) / Scale
                        local TabsBot = TabsTop + (Tabs.AbsoluteSize.Y / Scale)
                        if TargetY >= (TabsTop - 2) and TargetY <= (TabsBot + 2) then
                            Pill.BackgroundColor3 = GetSchemeValue("AccentColor")
                            if not Pill.Visible then
                                Pill.Position = UDim2.fromOffset(0, TargetY)
                                Pill.Visible = true
                            else
                                TweenService:Create(Pill, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                    Position = UDim2.fromOffset(0, TargetY),
                                }):Play()
                            end
                        else
                            Pill.Visible = false
                        end
                    end
                    GlidePill()
                    task.delay(0.06, GlidePill)
                    task.delay(0.26, GlidePill)
                end
            end
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Selected and 0 or 0.45,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Selected and 0 or 0.45 })
            end
        end

        function Tab:Destroy()
            local Reopen = not Library.Unloaded and Library.ActiveTab == Tab
            Tab.Destroyed = true
            if Reopen then
                Tab:Hide(true)
            end

            for _, Connection in Tab.Connections do
                if Connection and Connection.Connected then
                    Connection:Disconnect()
                end
            end
            table.clear(Tab.Connections)

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            for Index = #Tab.Elements, 1, -1 do
                local Element = Tab.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(Tab.Elements)

            for Index = #Tab.DependencyBoxes, 1, -1 do
                local SubDepbox = Tab.DependencyBoxes[Index]
                if SubDepbox and SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end
            table.clear(Tab.DependencyBoxes)

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
            if Reopen then
                OpenNavigationFallback(nil)
            elseif not Library.Unloaded then
                SyncSubTabStrips()
            end
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.2 or 0.45,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.2 or 0.45 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide(true)
            end

            Tab:SetSelected(true)
            Library:PlayTabAnimation(Tab, true)
            Window:ShowTabInfo(Name, Description)
            SyncKeyTabAlign()

            Library.ActiveTab = Tab
            SyncSubTabStrips()
        end

        function Tab:Hide(DeferNavigation)
            if CurrentMenu and CurrentMenu.Holder:IsDescendantOf(TabContainer) then
                CloseMenus(nil)
            end
            Tab:SetSelected(false)
            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
            if not DeferNavigation then
                SyncSubTabStrips()
            end
        end

        --// Expandable nested sidebar sub-tabs (BigFroot "Farm -> Farm / Bosses" tree)
        function Tab:AddSidebarTab(Info)
            if typeof(Info) == "string" then
                Info = { Name = Info }
            end
            Info = table.clone(Info or {})
            Info.Category = Category
            Info.SideChildOf = Tab
            if not Tab.SideChildren then
                Tab.SideChildren = {}
                local ParentList = TabButton.Parent
                local ChildHolder = New("Frame", {
                    Name = "SideChildHolder",
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    LayoutOrder = TabButton.LayoutOrder,
                    Size = UDim2.new(1, 0, 0, 0),
                    Visible = false,
                    Parent = ParentList,
                })
                New("UIListLayout", {
                    Padding = UDim.new(0, 1),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = ChildHolder,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 16),
                    PaddingTop = UDim.new(0, 1),
                    PaddingBottom = UDim.new(0, 3),
                    Parent = ChildHolder,
                })
                Tab.SideChildHolder = ChildHolder
            end

            --// Put child tab cleanly inside ChildHolder with indented style
            local ChildTab = Window:AddTab(Info)
            if ChildTab and ChildTab.Button then
                ChildTab.Button.Parent = Tab.SideChildHolder
                ChildTab.Button.Size = UDim2.new(1, 0, 0, 28)
                ChildTab.Button.LayoutOrder = #Tab.SideChildren + 1
                for _, d in ipairs(ChildTab.Button:GetDescendants()) do
                    if d:IsA("ImageLabel") then d.Size = UDim2.fromOffset(14, 14) end
                    if d:IsA("TextLabel") then d.TextSize = 13 end
                end
            end
            ChildTab.SideParent = Tab
            table.insert(Tab.SideChildren, ChildTab)

            local function SyncChildrenVis()
                if not Tab.SideChildHolder then return end
                --// Keep parent icon rose when one of its children is active
                if TabIcon then
                    TabIcon.ImageColor3 = GetSchemeValue("AccentColor")
                end
            end
            local OrigShow = ChildTab.Show
            function ChildTab:Show()
                OrigShow(ChildTab)
                SyncChildrenVis()
            end
            return ChildTab
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide(true)
                OpenNavigationFallback(nil)
            end
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Tab.Container = TabContainer
        setmetatable(Tab, BaseGroupbox)

        Library.Tabs[Name] = Tab
        RegisterIconRail(Tab, TabButton, Name, Icon)

        return Tab
    end

    function Window:AddCustomTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        local TabButton: TextButton
        local TabLabel
        local TabIcon
        local TabStroke
        local TabBar
        local CustomTabEntry

        local TabContainer

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton, TabLabel, TabIcon, TabStroke, TabBar, CustomTabEntry = CreateTabButton(Name, Icon, Order)

            --// Tab Container \\--
            TabContainer = New("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,
            IsCustomTab = true,
            Selected = false,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            Button = TabButton,
            Container = TabContainer,
            Sides = {},

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},
        }

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.2 or 0.45,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.2 or 0.45 })
            end
        end

        function Tab:SetSelected(Selected: boolean)
            Tab.Selected = Selected == true
            local Pill = Selected and (not TabBar or WindowInfo.TabLayout == "Top")
            if CustomTabEntry and CustomTabEntry.Underline then
                CustomTabEntry.Underline.Visible = Selected and WindowInfo.TabLayout == "Top" and not IconRail.Visible
            end
            local function TweenChildHolder(OwnerTab, Show: boolean)
                local Holder = OwnerTab and OwnerTab.SideChildHolder
                if not Holder then return end
                OwnerTab.SideAnimToken = (OwnerTab.SideAnimToken or 0) + 1
                local MyTok = OwnerTab.SideAnimToken
                local TargetH = 0
                if Show then
                    local Layout = Holder:FindFirstChildOfClass("UIListLayout")
                    local Pad = Holder:FindFirstChildOfClass("UIPadding")
                    local PTop = Pad and Pad.PaddingTop.Offset or 0
                    local PBot = Pad and Pad.PaddingBottom.Offset or 0
                    local Gap = Layout and Layout.Padding.Offset or 0
                    local N = 0
                    for _, Ch in ipairs(Holder:GetChildren()) do
                        if Ch:IsA("GuiObject") then
                            N += 1
                            local H = Ch.Size.Y.Offset
                            TargetH += (if H > 0 then H else 28)
                        end
                    end
                    if N > 1 then TargetH += Gap * (N - 1) end
                    TargetH += PTop + PBot
                end
                Holder.AutomaticSize = Enum.AutomaticSize.None
                Holder.ClipsDescendants = true
                if Show then
                    if not Holder.Visible then
                        Holder.Size = UDim2.new(1, 0, 0, 0)
                        Holder.Visible = true
                    end
                    local tw = TweenService:Create(Holder, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                        Size = UDim2.new(1, 0, 0, TargetH),
                    })
                    tw:Play()
                elseif Holder.Visible then
                    local tw = TweenService:Create(Holder, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                        Size = UDim2.new(1, 0, 0, 0),
                    })
                    tw.Completed:Once(function()
                        if OwnerTab.SideAnimToken == MyTok then
                            Holder.Visible = false
                        end
                    end)
                    tw:Play()
                end
            end

            if Tab.SideChildren and #Tab.SideChildren > 0 then
                local IsChildActive = false
                for _, c in ipairs(Tab.SideChildren) do
                    if Library.ActiveTab == c then IsChildActive = true break end
                end
                TweenChildHolder(Tab, Selected or IsChildActive)
            elseif Tab.SideParent and Tab.SideParent.SideChildHolder then
                if Selected then
                    TweenChildHolder(Tab.SideParent, true)
                else
                    task.defer(function()
                        local Act = Library.ActiveTab
                        local Keep = (Act == Tab.SideParent)
                        for _, c in ipairs(Tab.SideParent.SideChildren or {}) do
                            if Act == c then Keep = true break end
                        end
                        TweenChildHolder(Tab.SideParent, Keep)
                    end)
                end
            end
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = Pill and 0 or 1,
            }):Play()
            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = 1,
            }):Play()
            if TabBar then
                TabBar.Visible = false
            end
            if Selected and WindowInfo.TabLayout == "Side" and SidebarPanel then
                local Pill = SidebarPanel:FindFirstChild("SideActivePill")
                local AnchorBtn = TabButton
                if Pill and AnchorBtn then
                    local function GlidePill()
                        if not (Pill.Parent and AnchorBtn.Parent and SidebarPanel.Visible and Tab.Selected) then return end
                        local Scale = math.max(Library.DPIScale, 0.01)
                        local TargetY = ((AnchorBtn.AbsolutePosition.Y + AnchorBtn.AbsoluteSize.Y * 0.5) - SidebarPanel.AbsolutePosition.Y) / Scale
                        local TabsTop = (Tabs.AbsolutePosition.Y - SidebarPanel.AbsolutePosition.Y) / Scale
                        local TabsBot = TabsTop + (Tabs.AbsoluteSize.Y / Scale)
                        if TargetY >= (TabsTop - 2) and TargetY <= (TabsBot + 2) then
                            Pill.BackgroundColor3 = GetSchemeValue("AccentColor")
                            if not Pill.Visible then
                                Pill.Position = UDim2.fromOffset(0, TargetY)
                                Pill.Visible = true
                            else
                                TweenService:Create(Pill, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                    Position = UDim2.fromOffset(0, TargetY),
                                }):Play()
                            end
                        else
                            Pill.Visible = false
                        end
                    end
                    GlidePill()
                    task.delay(0.06, GlidePill)
                    task.delay(0.26, GlidePill)
                end
            end
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Selected and 0 or 0.45,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Selected and 0 or 0.45 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide(true)
            end

            Tab:SetSelected(true)
            Library:PlayTabAnimation(Tab, true)
            Window:ShowTabInfo(Name, Description)

            Library.ActiveTab = Tab
            SyncSubTabStrips()
        end

        function Tab:Hide(DeferNavigation)
            if CurrentMenu and CurrentMenu.Holder:IsDescendantOf(TabContainer) then
                CloseMenus(nil)
            end
            Tab:SetSelected(false)
            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
            if not DeferNavigation then
                SyncSubTabStrips()
            end
        end

        --// Expandable nested sidebar sub-tabs (BigFroot "Farm -> Farm / Bosses" tree)
        function Tab:AddSidebarTab(Info)
            if typeof(Info) == "string" then
                Info = { Name = Info }
            end
            Info = table.clone(Info or {})
            Info.Category = Category
            Info.SideChildOf = Tab
            if not Tab.SideChildren then
                Tab.SideChildren = {}
                local ParentList = TabButton.Parent
                local ChildHolder = New("Frame", {
                    Name = "SideChildHolder",
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    LayoutOrder = TabButton.LayoutOrder,
                    Size = UDim2.new(1, 0, 0, 0),
                    Visible = false,
                    Parent = ParentList,
                })
                New("UIListLayout", {
                    Padding = UDim.new(0, 1),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = ChildHolder,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 16),
                    PaddingTop = UDim.new(0, 1),
                    PaddingBottom = UDim.new(0, 3),
                    Parent = ChildHolder,
                })
                Tab.SideChildHolder = ChildHolder
            end

            --// Put child tab cleanly inside ChildHolder with indented style
            local ChildTab = Window:AddTab(Info)
            if ChildTab and ChildTab.Button then
                ChildTab.Button.Parent = Tab.SideChildHolder
                ChildTab.Button.Size = UDim2.new(1, 0, 0, 28)
                ChildTab.Button.LayoutOrder = #Tab.SideChildren + 1
                for _, d in ipairs(ChildTab.Button:GetDescendants()) do
                    if d:IsA("ImageLabel") then d.Size = UDim2.fromOffset(14, 14) end
                    if d:IsA("TextLabel") then d.TextSize = 13 end
                end
            end
            ChildTab.SideParent = Tab
            table.insert(Tab.SideChildren, ChildTab)

            local function SyncChildrenVis()
                if not Tab.SideChildHolder then return end
                --// Keep parent icon rose when one of its children is active
                if TabIcon then
                    TabIcon.ImageColor3 = GetSchemeValue("AccentColor")
                end
            end
            local OrigShow = ChildTab.Show
            function ChildTab:Show()
                OrigShow(ChildTab)
                SyncChildrenVis()
            end
            return ChildTab
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide(true)
                OpenNavigationFallback(nil)
            end
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            local Reopen = not Library.Unloaded and Library.ActiveTab == Tab
            Tab.Destroyed = true
            if Reopen then
                Tab:Hide(true)
            end

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
            if Reopen then
                OpenNavigationFallback(nil)
            elseif not Library.Unloaded then
                SyncSubTabStrips()
            end
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        table.insert(Tab.Connections, TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end))
        table.insert(Tab.Connections, TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end))
        table.insert(Tab.Connections, TabButton.MouseButton1Click:Connect(Tab.Show))

        Library.Tabs[Name] = Tab
        RegisterIconRail(Tab, TabButton, Name, Icon)

        return TabContainer, Tab
    end

    function Window:AddDialog(Idx, Info)
        Info = Library:Validate(Info, Templates.Dialog)

        local DialogFrame
        local DialogOverlay
        local DialogContainer
        local ButtonsHolder
        local FooterButtonsList = {}

        local DialogCorners = {}
        DialogOverlay = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Active = true,
            ZIndex = 9000 + #DialogStack * 10,
            Visible = true,
            Parent = MainFrame,
        })
        table.insert(DialogCorners, RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = DialogOverlay,
        }), false))
        TweenService:Create(DialogOverlay, Library.GlideTweenInfo, {
            BackgroundTransparency = 0.42,
        }):Play()

        DialogFrame = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "SurfaceColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(300, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 1,
            Parent = DialogOverlay,
        })
        New("UIGradient", {
            Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(238, 240, 246)),
            Rotation = 90,
            Parent = DialogFrame,
        })
        table.insert(DialogCorners, RegisterCorner(New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = DialogFrame,
        }), false))
        Library:AddOutline(DialogFrame, 0.14)

        local InnerContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 2,
            Parent = DialogFrame,
        })
        --// Settles in from slightly smaller, on the same glide curve as the rest of the UI
        local DialogScale = New("UIScale", {
            Scale = 0.94,
            Parent = DialogFrame,
        })
        TweenService:Create(DialogScale, Library.GlideTweenInfo, {
            Scale = 1
        }):Play()
        local _InnerPadding = New("UIPadding", {
            PaddingBottom = UDim.new(0, 18),
            PaddingLeft = UDim.new(0, 18),
            PaddingRight = UDim.new(0, 18),
            PaddingTop = UDim.new(0, 18),
            Parent = InnerContainer,
        })
        local _InnerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = InnerContainer,
        })

        local HeaderContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = HeaderContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = HeaderContainer,
        })

        local TitleRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = HeaderContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TitleRow,
        })

        if Info.Icon then
            local ParsedIcon = Library:GetCustomIcon(Info.Icon)
            if ParsedIcon then
                Library:CreateIcon(ParsedIcon, {
                    Size = UDim2.fromOffset(16, 16),
                    ImageColor3 = Info.TitleColor or "FontColor",
                    LayoutOrder = 1,
                    ZIndex = 2,
                    Parent = TitleRow,
                })
            end
        end

        local TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontBold",
            Size = UDim2.new(1, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Title,
            TextSize = 15,
            TextColor3 = Info.TitleColor or "FontColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = TitleRow,
        })

        local DescriptionLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Description,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Info.DescriptionColor or "MutedFontColor",
            TextWrapped = true,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = HeaderContainer,
        })

        DialogContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 4,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        local _DialogContainerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DialogContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = DialogContainer,
        })

        local _Sep2 = New("Frame", {
            BackgroundColor3 = "InlineColor",
            BackgroundTransparency = 0.35,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            LayoutOrder = 5,
            ZIndex = 2,
            Parent = InnerContainer,
        })

        ButtonsHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 6,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Wraps = true,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ButtonsHolder,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 4),
            Parent = ButtonsHolder,
        })

        local Dialog = {
            Destroyed = false,
            Elements = {},
            DependencyBoxes = {},
            Container = DialogContainer,
            OutsideClickDismiss = Info.OutsideClickDismiss,
        }

        function Dialog:Resize()
            if Dialog.Destroyed then
                return
            end
            local MaxWidth = math.max(240, (MainFrame.AbsoluteSize.X / math.max(Library.DPIScale, 0.01)) * 0.78)
            local MinWidth = math.min(380, MaxWidth)

            local TotalButtonWidth = 0
            local ButtonCount = 0
            local HasButtons = false

            for _, BtnWrap in FooterButtonsList do
                HasButtons = true
                ButtonCount = ButtonCount + 1
                TotalButtonWidth = TotalButtonWidth + BtnWrap.Container.Size.X.Offset
            end

            local TargetWidth = MinWidth
            if HasButtons then
                local RequiredWidth = TotalButtonWidth + ((ButtonCount - 1) * 8) + 36
                TargetWidth = math.clamp(RequiredWidth, MinWidth, MaxWidth)
            end

            DialogFrame.Size = UDim2.fromOffset(TargetWidth, 0)

            local _DescX, DescY = Library:GetTextBounds(DescriptionLabel.Text, DescriptionLabel.FontFace, DescriptionLabel.TextSize, math.max(120, TargetWidth - 36))
            DescriptionLabel.Size = UDim2.new(1, 0, 0, DescY)

            local HasElements = false
            for _, v in DialogContainer:GetChildren() do
                if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then
                    HasElements = true
                    break
                end
            end
            DialogContainer.Visible = HasElements

            ButtonsHolder.Visible = HasButtons
            _Sep2.Visible = HasButtons
        end

        function Dialog:SetTitle(Title)
            TitleLabel.Text = Title
            Dialog:Resize()
        end

        function Dialog:SetDescription(Description)
            DescriptionLabel.Text = Description
            Dialog:Resize()
        end

        function Dialog:Dismiss()
            if Dialog.Destroyed then
                return
            end

            Dialog.Destroyed = true

            local StackIdx = table.find(DialogStack, Dialog)
            if StackIdx then
                table.remove(DialogStack, StackIdx)
            end
            if Library.ActiveDialog == Dialog then
                Library.ActiveDialog = DialogStack[#DialogStack]
            end

            for Index = #Dialog.Elements, 1, -1 do
                local Element = Dialog.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(Dialog.Elements)

            for Index = #Dialog.DependencyBoxes, 1, -1 do
                local SubDepbox = Dialog.DependencyBoxes[Index]
                if SubDepbox and SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end
            table.clear(Dialog.DependencyBoxes)

            for _, Corner in DialogCorners do
                UnregisterCorner(Corner)
            end
            table.clear(DialogCorners)

            local CloseTween = TweenService:Create(DialogScale, Library.TweenInfo, { Scale = 0.94 })
            TweenService:Create(DialogOverlay, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            CloseTween:Play()

            task.delay(Library.TweenInfo.Time, function()
                if DialogOverlay then
                    DialogOverlay:Destroy()
                end
            end)
            Library.Dialogues[Idx] = nil
        end

        DialogOverlay.MouseButton1Click:Connect(function()
            if Info.OutsideClickDismiss then
                Dialog:Dismiss()
            end
        end)

        function Dialog:RemoveFooterButton(ButtonIdx)
            if FooterButtonsList[ButtonIdx] then
                FooterButtonsList[ButtonIdx].Container:Destroy()
                FooterButtonsList[ButtonIdx] = nil
            end
        end

        function Dialog:SetButtonDisabled(ButtonIdx, Disabled)
            if FooterButtonsList[ButtonIdx] and type(FooterButtonsList[ButtonIdx].SetDisabled) == "function" then
                FooterButtonsList[ButtonIdx]:SetDisabled(Disabled)
            end
        end

        function Dialog:SetButtonOrder(ButtonIdx, Order)
            if FooterButtonsList[ButtonIdx] and FooterButtonsList[ButtonIdx].Container then
                FooterButtonsList[ButtonIdx].Container.LayoutOrder = Order
            end
        end

        function Dialog:AddFooterButton(ButtonIdx, ButtonInfo)
            Dialog:RemoveFooterButton(ButtonIdx)

            local WaitTime = ButtonInfo.WaitTime or 0

            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 30),
                LayoutOrder = ButtonInfo.Order or 0,
                ZIndex = 2,
                Parent = ButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local StrokeTransparency = 0.22
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
                StrokeTransparency = 0.45
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
                StrokeTransparency = 0.2
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
                StrokeTransparency = 0.25
            elseif Variant == "Ghost" then
                BtnColor = "SurfaceColor"
                BtnOutline = "OutlineColor"
                StrokeTransparency = 0.45
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BackgroundTransparency = WaitTime > 0 and 0.5 or (Variant == "Ghost" and 0.4 or 0),
                Size = UDim2.fromOffset(0, 30),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = ButtonContainer,
            })
            New("UIStroke", {
                Color = BtnOutline,
                Transparency = StrokeTransparency,
                Parent = TextBtn,
            })
            table.insert(DialogCorners, RegisterCorner(New("UICorner", {
                CornerRadius = UDim.new(0, math.max(0, Library.CornerRadius / 2)),
                Parent = TextBtn
            }), true))

            local _BtnPadding = New("UIPadding", {
                PaddingLeft = UDim.new(0, 14),
                PaddingRight = UDim.new(0, 14),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = GetContrastInk(Library.Scheme.FontColor)
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or ButtonIdx,
                TextColor3 = TextColor,
                TextTransparency = WaitTime > 0 and 0.5 or 0,
                TextSize = 12,
                ZIndex = 2,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, BtnLabel.FontFace, 12, 250)
            ButtonContainer.Size = UDim2.fromOffset(math.max(68, LabelX + 30), 30)
            TextBtn.Size = UDim2.fromOffset(math.max(68, LabelX + 30), 30)

            local ProgressBar
            if WaitTime > 0 then
                ProgressBar = New("Frame", {
                    BackgroundColor3 = "AccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1, -2),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 2,
                    Parent = TextBtn,
                })
                table.insert(DialogCorners, RegisterCorner(New("UICorner", {
                    CornerRadius = UDim.new(0, math.max(0, Library.CornerRadius / 2)),
                    Parent = ProgressBar
                }), true))
            end

            local IsActive = WaitTime <= 0
            local RestAlpha = Variant == "Ghost" and 0.4 or 0

            local ButtonWrap = {
                Container = ButtonContainer,
                SetDisabled = function(_self, Disabled)
                    if Dialog.Destroyed then
                        return
                    end
                    IsActive = not Disabled
                    if Disabled then
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
                    else
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = RestAlpha }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0 }):Play()
                    end
                end
            }

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or GetSchemeValue(BtnColor)
            local HoverColor = if Variant == "Ghost"
                then GetSchemeValue("HoverColor")
                elseif Variant == "Primary" then ActiveColor:Lerp(Library.Scheme.BackgroundColor, 0.12)
                else Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor,
                    BackgroundTransparency = 0,
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor,
                    BackgroundTransparency = RestAlpha,
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if not IsActive then return end
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Dialog)
                end
                if Info.AutoDismiss then
                    Dialog:Dismiss()
                end
            end)

            if WaitTime > 0 then
                TweenService:Create(ProgressBar, TweenInfo.new(WaitTime, Enum.EasingStyle.Linear), {
                    Size = UDim2.new(1, 0, 0, 2)
                }):Play()

                task.delay(WaitTime, function()
                    if Dialog.Destroyed then
                        return
                    end
                    ButtonWrap:SetDisabled(false)
                    if ProgressBar and ProgressBar.Parent then
                        TweenService:Create(ProgressBar, Library.TweenInfo, {
                            BackgroundTransparency = 1
                        }):Play()
                    end
                end)
            end

            FooterButtonsList[ButtonIdx] = ButtonWrap
        end

        for BIdx, BInfo in Info.FooterButtons do
            if type(BIdx) == "number" and BInfo.Id then BIdx = BInfo.Id end
            Dialog:AddFooterButton(BIdx, BInfo)
        end

        setmetatable(Dialog, BaseGroupbox)
        Library.Dialogues[Idx] = Dialog
        table.insert(DialogStack, Dialog)

        Dialog:Resize()

        Library.ActiveDialog = Dialog
        return Dialog
    end

    local OpenPosition = MainFrame.Position
    local ToggleAnimToken = 0
    local TogglePosTween
    local OpenTweenInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

    local function StopWindowToggleTweens()
        if TogglePosTween then
            StopTween(TogglePosTween, true)
            TogglePosTween = nil
        end
    end
    Library:OnUnload(StopWindowToggleTweens)

    function Window:Toggle(Value: boolean?)
        local TargetToggled = if typeof(Value) == "boolean" then Value else not Library.Toggled
        if TargetToggled == Library.Toggled then
            return
        end

        if Library.ActiveLoading and TargetToggled == true then
            return
        end

        Library.Toggled = TargetToggled

        if not Library.Toggled and SetRailOpen then
            RailHoverToken += 1
            SetRailOpen(false, true)
        end

        SetWeatherShown(Library.Toggled)

        local ToggleScaleTween = nil
        local function CancelScaleTween()
            if ToggleScaleTween then
                pcall(function() ToggleScaleTween:Cancel() end)
                ToggleScaleTween = nil
            end
        end

        if Library.Animations and Library.Animations.ToggleWindow == true then
            ToggleAnimToken += 1
            local MyToken = ToggleAnimToken
            StopWindowToggleTweens()
            CancelScaleTween()

            --// Zero-layout-storm GPU-cheap MorphProxy (1 empty rectangle instead of scaling 3,500 descendants!)
            local RestScale = math.max(Library.DPIScale, 0.01)
            local IslandInst = Library.Island
            local IslandScale = IslandInst and IslandInst:FindFirstChildOfClass("UIScale")
            local HasPill = (IslandInst ~= nil and IslandInst.Visible and OverlayScreenGui ~= nil)
            local MorphProxy = OverlayScreenGui and OverlayScreenGui:FindFirstChild("FluffyMorphProxy")
            if OverlayScreenGui and not MorphProxy then
                MorphProxy = New("Frame", {
                    Name = "FluffyMorphProxy",
                    BackgroundColor3 = "SurfaceColor",
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Visible = false,
                    ZIndex = 90,
                    Parent = OverlayScreenGui,
                })
                New("UICorner", { CornerRadius = UDim.new(0, 12), Parent = MorphProxy })
            end
            local function PulsePill(PeakScale: number, Duration: number)
                if not IslandScale then return end
                TweenService:Create(IslandScale, TweenInfo.new(Duration * 0.42, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                    Scale = PeakScale,
                }):Play()
                task.delay(Duration * 0.42, function()
                    if IslandScale and IslandScale.Parent then
                        TweenService:Create(IslandScale, TweenInfo.new(Duration * 0.58, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                            Scale = 1.0,
                        }):Play()
                    end
                end)
            end
            local function WindowRect()
                local W = MainFrame.Size.X.Offset * RestScale
                local H = MainFrame.Size.Y.Offset * RestScale
                local OV = OverlayScreenGui.AbsolutePosition
                local AbsPos
                if MainFrame.Visible then
                    AbsPos = MainFrame.AbsolutePosition - OV
                else
                    local VP = OverlayScreenGui.AbsoluteSize
                    AbsPos = Vector2.new(
                        OpenPosition.X.Scale * VP.X + OpenPosition.X.Offset - OV.X,
                        OpenPosition.Y.Scale * VP.Y + OpenPosition.Y.Offset - OV.Y
                    )
                end
                return UDim2.fromOffset(AbsPos.X, AbsPos.Y), UDim2.fromOffset(W, H)
            end
            local function PillRect()
                local OV = OverlayScreenGui.AbsolutePosition
                local P = IslandInst.AbsolutePosition - OV
                local S = IslandInst.AbsoluteSize
                return UDim2.fromOffset(P.X, P.Y), UDim2.fromOffset(S.X, S.Y)
            end

            if Library.Toggled then
                MainScale.Scale = RestScale
                MainFrame.Position = OpenPosition
                if HasPill and MorphProxy then
                    local PPos, PSize = PillRect()
                    local WPos, WSize = WindowRect()
                    local Corner = MorphProxy:FindFirstChildOfClass("UICorner")
                    MorphProxy.BackgroundColor3 = GetSchemeValue("SurfaceColor")
                    MorphProxy.Position = PPos
                    MorphProxy.Size = PSize
                    MorphProxy.BackgroundTransparency = 0.08
                    if Corner then Corner.CornerRadius = UDim.new(0, 15) end
                    MorphProxy.Visible = true
                    PulsePill(0.93, 0.22)

                    local MorphIn = TweenInfo.new(0.22, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
                    TogglePosTween = TweenService:Create(MorphProxy, MorphIn, {
                        Position = WPos,
                        Size = WSize,
                        BackgroundTransparency = 0.04,
                    })
                    if Corner then
                        TweenService:Create(Corner, MorphIn, { CornerRadius = UDim.new(0, WindowInfo.CornerRadius) }):Play()
                    end
                    TogglePosTween.Completed:Once(function()
                        if ToggleAnimToken == MyToken and Library.Toggled then
                            ScreenGui.Enabled = true
                            MainFrame.Visible = true
                            local Fade = TweenService:Create(MorphProxy, TweenInfo.new(0.11, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                                BackgroundTransparency = 1,
                            })
                            Fade.Completed:Once(function()
                                if ToggleAnimToken == MyToken then MorphProxy.Visible = false end
                            end)
                            Fade:Play()
                        end
                    end)
                    TogglePosTween:Play()
                else
                    ScreenGui.Enabled = true
                    MainFrame.Visible = true
                end
            else
                if MainFrame.Visible then
                    OpenPosition = MainFrame.Position
                end
                if HasPill and MorphProxy then
                    local WPos, WSize = WindowRect()
                    local PPos, PSize = PillRect()
                    local Corner = MorphProxy:FindFirstChildOfClass("UICorner")
                    MorphProxy.BackgroundColor3 = GetSchemeValue("SurfaceColor")
                    MorphProxy.Position = WPos
                    MorphProxy.Size = WSize
                    MorphProxy.BackgroundTransparency = 0.04
                    if Corner then Corner.CornerRadius = UDim.new(0, WindowInfo.CornerRadius) end
                    MorphProxy.Visible = true

                    --// Hide heavy 3,500-descendant window immediately so morph runs locked 60-240 FPS
                    MainFrame.Visible = false
                    ScreenGui.Enabled = false

                    local MorphOut = TweenInfo.new(0.22, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
                    TogglePosTween = TweenService:Create(MorphProxy, MorphOut, {
                        Position = PPos,
                        Size = PSize,
                        BackgroundTransparency = 0.35,
                    })
                    if Corner then
                        TweenService:Create(Corner, MorphOut, { CornerRadius = UDim.new(0, 15) }):Play()
                    end
                    TogglePosTween.Completed:Once(function()
                        if ToggleAnimToken == MyToken and not Library.Toggled then
                            MorphProxy.Visible = false
                            PulsePill(1.09, 0.24)
                        end
                    end)
                    TogglePosTween:Play()
                else
                    MainFrame.Visible = false
                    ScreenGui.Enabled = false
                    MainScale.Scale = RestScale
                end
            end
        else
            StopWindowToggleTweens()
            CancelScaleTween()
            if not Library.Toggled then
                OpenPosition = MainFrame.Position
            end
            MainScale.Scale = Library.DPIScale
            MainFrame.Visible = Library.Toggled
            ScreenGui.Enabled = Library.Toggled
        end
        Fading = false

        if WindowInfo.UnlockMouseWhileOpen then
            ModalElement.Modal = Library.Toggled
        end

        if Library.Toggled and not Library.IsMobile then
            local ShowCursorBinding = Library.ShowCursorBinding
            Library.OriginalMouseIconEnabled = UserInputService.MouseIconEnabled

            pcall(function() RunService:UnbindFromRenderStep(ShowCursorBinding) end)
            RunService:BindToRenderStep(ShowCursorBinding, Enum.RenderPriority.Last.Value, function()
                UserInputService.MouseIconEnabled = true

                if Library.Unloaded == true or not (Library.Toggled and ScreenGui and ScreenGui.Parent) then
                    RestoreMouseIcon()
                end
            end)
        elseif not Library.Toggled then
            RestoreMouseIcon()
            TooltipLabel.Visible = false

            CloseMenus()
        end
    end

    function Library:Toggle(Value: boolean?)
        return Window:Toggle(Value)
    end

    if WindowInfo.EnableSidebarResize then
        local Threshold = (WindowInfo.MinSidebarWidth + WindowInfo.SidebarCompactWidth) * WindowInfo.SidebarCollapseThreshold
        local StartPos, StartWidth
        local Dragging = false
        local Changed

        local SidebarGrabber = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0, 8, 1, 0),
            Text = "",
            Parent = DividerLine,
        })
        SidebarGrabber.MouseEnter:Connect(function()
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end)
        SidebarGrabber.MouseLeave:Connect(function()
            if Dragging then
                return
            end
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.OutlineColor,
            }):Play()
        end)

        SidebarGrabber.InputBegan:Connect(function(Input: InputObject)
            if not IsClickInput(Input) then
                return
            end

            Library.CantDragForced = true

            StartPos = Input.Position
            StartWidth = Window:GetSidebarWidth()
            Dragging = true

            Changed = Input.Changed:Connect(function()
                if Input.UserInputState ~= Enum.UserInputState.End then
                    return
                end

                Library.CantDragForced = false
                TweenService:Create(DividerLine, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme.OutlineColor,
                }):Play()

                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end
            end)
        end)

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
            if not Library.Toggled or not (ScreenGui and ScreenGui.Parent) then
                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end

                return
            end

            if Dragging and IsHoverInput(Input) then
                local Delta = Input.Position - StartPos
                local Width = StartWidth + Delta.X

                if WindowInfo.DisableCompactingSnap then
                    Window:SetSidebarWidth(Width)
                    return
                end

                if Width > Threshold then
                    Window:SetSidebarWidth(math.max(Width, WindowInfo.MinSidebarWidth))
                else
                    Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
                end
            end
        end))
    end

    Window:SetAlwaysOnTop(WindowInfo.AlwaysOnTop)
    --// Username = true shows the local player's name
    Window:SetUsername(if WindowInfo.Username == true then LocalPlayer.Name else WindowInfo.Username)
    Window:SetBadge(WindowInfo.Badge)
    Window:SetTabLayout(WindowInfo.TabLayout)
    if WindowInfo.EnableCompacting and WindowInfo.SidebarCompacted then
        Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
    end
    if WindowInfo.AutoShow and not Library.ActiveLoading then
        task.spawn(Library.Toggle)
    end

    --// Floating round button that opens/closes the menu; draggable, works with touch and mouse
    do
        local ShowToggleButton = WindowInfo.ShowToggleButton
        if ShowToggleButton == nil then
            ShowToggleButton = Library.IsMobile and WindowInfo.ShowMobileButtons ~= false
        end

        local OnRight = WindowInfo.MobileButtonsSide == "Right"
        local ToggleButton = New("ImageButton", {
            AnchorPoint = Vector2.new(if OnRight then 1 else 0, 0.5),
            BackgroundColor3 = "BackgroundColor",
            Position = if OnRight then UDim2.new(1, -14, 0.5, 0) else UDim2.new(0, 14, 0.5, 0),
            Size = UDim2.fromOffset(44, 44),
            Visible = ShowToggleButton == true,
            ZIndex = 1,
            Parent = Floats,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = ToggleButton,
        })
        local ToggleButtonStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = ToggleButton,
        })
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = ToggleButton,
            })
        )

        local MenuIcon = Library:GetCustomIcon(WindowInfo.ToggleButtonIcon)
        local ToggleIcon = New("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            ImageColor3 = "FontColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(20, 20),
            Parent = ToggleButton,
        })
        if MenuIcon then
            Library:ApplyLucideIcon(ToggleIcon, MenuIcon)
        end

        Library:MakeDraggable(ToggleButton, ToggleButton, true)
        if not table.find(Library.DraggableElements, ToggleButton) then
            table.insert(Library.DraggableElements, ToggleButton)
        end

        --// A press that turned into a drag shouldn't also toggle the menu
        local PressPosition
        ToggleButton.InputBegan:Connect(function(Input: InputObject)
            if IsClickInput(Input) then
                PressPosition = ToggleButton.AbsolutePosition
                TweenService:Create(ToggleIcon, Library.PressTweenInfo, {
                    Size = UDim2.fromOffset(17, 17),
                }):Play()
            end
        end)
        ToggleButton.InputEnded:Connect(function(Input: InputObject)
            if IsMouseInput(Input) then
                TweenService:Create(ToggleIcon, Library.GlideTweenInfo, {
                    Size = UDim2.fromOffset(20, 20),
                }):Play()
            end
        end)
        ToggleButton.Activated:Connect(function()
            if PressPosition and (ToggleButton.AbsolutePosition - PressPosition).Magnitude > 6 then
                return
            end

            Library:Toggle()
        end)

        ToggleButton.MouseEnter:Connect(function()
            TweenService:Create(ToggleButton, Library.HoverTweenInfo, {
                BackgroundColor3 = GetSchemeValue("HoverColor"),
            }):Play()
            TweenService:Create(ToggleButtonStroke, Library.HoverTweenInfo, {
                Color = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end)
        ToggleButton.MouseLeave:Connect(function()
            TweenService:Create(ToggleButton, Library.HoverTweenInfo, {
                BackgroundColor3 = Library.Scheme.BackgroundColor,
            }):Play()
            TweenService:Create(ToggleButtonStroke, Library.HoverTweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end)

        Library.ToggleButton = ToggleButton
        WindowInfo.ShowToggleButton = ShowToggleButton == true
    end

    function Window:SetToggleButtonVisible(Visible: boolean)
        WindowInfo.ShowToggleButton = Visible == true
        Library.ToggleButton.Visible = WindowInfo.ShowToggleButton
    end

    function Library:SetToggleButtonVisible(Visible: boolean)
        Window:SetToggleButtonVisible(Visible)
    end

    --// Minimize: whenever the window is hidden (minimize button or the toggle keybind) it folds into a small,
    --// quiet "island" pill at the top of the screen. The island always stays clickable, so there's always a way back
    --// (on PC the floating toggle button is hidden by default, which used to leave nothing to reopen with).
    do
        local IslandGlide = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local IslandFade = TweenInfo.new(0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        local IslandOut = TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.In)

        local Island = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            AutoButtonColor = false,
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 1,
            ClipsDescendants = false,
            Position = UDim2.new(0.5, 0, 0, 10),
            Size = UDim2.fromOffset(0, 30),
            Text = "",
            Visible = false,
            ZIndex = 50,
            Parent = OverlayScreenGui,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Island,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 5),
            PaddingRight = UDim.new(0, 12),
            Parent = Island,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Island,
        })
        local IslandPopScale = New("UIScale", { Scale = 1, Parent = Island })
        table.insert(Library.Scales, IslandPopScale)

        --// 20x20 circular brand badge matching 1:1 pill spec
        local IslandBadge = New("Frame", {
            BackgroundColor3 = "AccentColor",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = 1,
            Size = UDim2.fromOffset(20, 20),
            ZIndex = 51,
            Parent = Island,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = IslandBadge })
        local IslandIcon = if WindowInfo.Icon then Library:CreateIcon(Library:GetCustomIcon(WindowInfo.Icon), {
            AnchorPoint = Vector2.new(0.5, 0.5),
            ImageTransparency = 1,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(1, 1),
            ZIndex = 52,
            Parent = IslandBadge,
        }) else nil
        if IslandIcon then
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = IslandIcon })
        end

        local IslandTitle = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = "FontBold",
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 20),
            Text = WindowInfo.Title or "",
            TextColor3 = "FontColor",
            TextSize = 12,
            TextTransparency = 1,
            ZIndex = 51,
            Parent = Island,
        })

        local IslandDot = New("Frame", {
            BackgroundColor3 = "AccentColor",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = 3,
            Size = UDim2.fromOffset(4, 4),
            ZIndex = 52,
            Parent = Island,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = IslandDot })

        local IslandPing = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = "Font",
            LayoutOrder = 4,
            Size = UDim2.fromOffset(0, 20),
            Text = "-- ms",
            TextColor3 = "MutedFontColor",
            TextSize = 12,
            TextTransparency = 1,
            ZIndex = 51,
            Parent = Island,
        })

        local Minimized = false
        local Hovering = false
        local BreatheTween = nil

        local function ReadPingMs(): string
            local Ok, Ms = pcall(function()
                local StatsSvc = game:GetService("Stats")
                local Item = StatsSvc.Network.ServerStatsItem["Data Ping"]
                return math.floor(tonumber(Item:GetValue()) + 0.5)
            end)
            if Ok and Ms and Ms >= 0 and Ms < 9999 then
                return tostring(Ms) .. " ms"
            end
            return "-- ms"
        end

        local function SetIslandTitle(State)
            IslandDot.BackgroundColor3 = if State == "Error"
                then Library.Scheme.RedColor
                else GetSchemeValue("AccentColor")
            IslandTitle.Text = WindowInfo.Title or ""
        end
        RenderIslandStatus = SetIslandTitle

        local function StartBreathing()
            if BreatheTween then
                pcall(function() BreatheTween:Cancel() end)
                BreatheTween = nil
            end
            IslandDot.BackgroundTransparency = 0.15
            BreatheTween = TweenService:Create(
                IslandDot,
                TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                { BackgroundTransparency = 0.72 }
            )
            BreatheTween:Play()
        end

        local function StopBreathing()
            if BreatheTween then
                pcall(function() BreatheTween:Cancel() end)
                BreatheTween = nil
            end
        end

        local function RefreshIsland()
            TweenService:Create(IslandPopScale, IslandGlide, { Scale = if Hovering then 1.05 else 1.0 }):Play()
            TweenService:Create(Island, IslandFade, {
                BackgroundColor3 = if Hovering then GetSchemeValue("HoverColor") else GetSchemeValue("BackgroundColor"),
                BackgroundTransparency = 0.04,
            }):Play()
        end

        task.spawn(function()
            while not Library.Unloaded do
                if Island.Visible then
                    IslandPing.Text = ReadPingMs()
                end
                task.wait(1)
            end
        end)

        local function ShowIsland()
            SetIslandTitle(ScriptStatus.Get().State)
            IslandPing.Text = ReadPingMs()
            Island.BackgroundTransparency = 1
            IslandBadge.BackgroundTransparency = 1
            if IslandIcon then SetIconProperties(IslandIcon, { ImageTransparency = 1 }) end
            IslandTitle.TextTransparency = 1
            IslandDot.BackgroundTransparency = 1
            IslandPing.TextTransparency = 1
            IslandPopScale.Scale = 0.88
            Island.Visible = true

            TweenService:Create(IslandPopScale, IslandGlide, { Scale = 1.0 }):Play()
            TweenService:Create(Island, IslandFade, { BackgroundTransparency = 0.04 }):Play()
            TweenService:Create(IslandBadge, IslandFade, { BackgroundTransparency = if IslandIcon then 1 else 0 }):Play()
            if IslandIcon then TweenIcon(IslandIcon, { ImageTransparency = 0 }) end
            TweenService:Create(IslandTitle, IslandFade, { TextTransparency = 0 }):Play()
            TweenService:Create(IslandPing, IslandFade, { TextTransparency = 0 }):Play()
            StartBreathing()
        end

        local function HideIsland()
            if not Island.Visible then
                return
            end
            StopBreathing()
            TweenService:Create(IslandTitle, IslandOut, { TextTransparency = 1 }):Play()
            TweenService:Create(IslandPing, IslandOut, { TextTransparency = 1 }):Play()
            TweenService:Create(IslandDot, IslandOut, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(IslandBadge, IslandOut, { BackgroundTransparency = 1 }):Play()
            if IslandIcon then TweenIcon(IslandIcon, { ImageTransparency = 1 }) end
            TweenService:Create(IslandPopScale, IslandOut, { Scale = 0.90 }):Play()
            local Tween = TweenService:Create(Island, IslandOut, { BackgroundTransparency = 1 })
            Tween.Completed:Once(function()
                if not Minimized then
                    Island.Visible = false
                end
            end)
            Tween:Play()
        end

        --// Keep the floating pill permanently visible so users can always click it to suck-in / pop-out the UI
        local BaseToggle = Window.Toggle
        function Window:Toggle(Value: boolean?)
            local Result = BaseToggle(Window, Value)
            if Library.Unloaded then
                return Result
            end

            Minimized = not Library.Toggled
            Library.Minimized = Minimized
            if not Island.Visible then
                ShowIsland()
            else
                RefreshIsland()
            end
            return Result
        end

        function Window:Minimize()
            Window:Toggle(false)
        end

        function Window:Restore()
            Window:Toggle(true)
        end

        function Library:Minimize()
            Window:Minimize()
        end

        function Library:Restore()
            Window:Restore()
        end

        Island.MouseEnter:Connect(function()
            Hovering = true
            RefreshIsland()
        end)
        Island.MouseLeave:Connect(function()
            Hovering = false
            RefreshIsland()
        end)
        --// Draggable like the toggle button; a press that turned into a drag doesn't toggle the UI
        Library:MakeDraggable(Island, Island, true)
        local IslandPressPosition
        Island.InputBegan:Connect(function(Input: InputObject)
            if IsClickInput(Input) then
                IslandPressPosition = Island.AbsolutePosition
            end
        end)
        Island.Activated:Connect(function()
            if IslandPressPosition and (Island.AbsolutePosition - IslandPressPosition).Magnitude > 6 then
                return
            end
            --// Tactile pill bounce on toggle click
            IslandPopScale.Scale = 0.88
            TweenService:Create(IslandPopScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Scale = if Hovering then 1.05 else 1.0,
            }):Play()
            Window:Toggle()
        end)

        Library.Island = Island
        task.defer(ShowIsland)
    end

    --// Built-in BigFroot-style Home tab template (changelog + Quick actions + 3-col KPI tiles + account)
    function Window:AddHomeTemplate(Info)
        Info = typeof(Info) == "table" and Info or {}
        local HomeTab = if Info.Category and typeof(Info.Category.AddTab) == "function"
            then Info.Category:AddTab({
                Name = Info.Name or "Home",
                Icon = Info.Icon or "home",
                Order = Info.Order or 1,
            })
            else Window:AddTab({
                Name = Info.Name or "Home",
                Icon = Info.Icon or "home",
                Order = Info.Order or 1,
            })
        local StartTime = os.clock()
        local GbNews = HomeTab:AddGroupbox({ Side = 1, Name = Info.ChangelogTitle or "Announcements", IconName = "bell" })
        local GbQuick = if Info.QuickActions ~= false then HomeTab:AddGroupbox({ Side = 1, Name = "Quick actions", IconName = "zap" }) else nil
        local GbStatus = HomeTab:AddGroupbox({ Side = 2, Name = "Status", IconName = "clock" })
        local GbStats = if Info.Stats ~= false then HomeTab:AddGroupbox({ Side = 2, Name = "Stats", IconName = "bar-chart-2" }) else nil
        local GbAccount = HomeTab:AddGroupbox({ Side = 2, Name = "Account", IconName = "key" })

        if GbQuick then
            local Grid = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = GbQuick.Container,
            })
            New("UIGridLayout", {
                CellPadding = UDim2.fromOffset(6, 6),
                CellSize = UDim2.new(0.5, -3, 0, 30),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = Grid,
            })
            local function MakeQuickBtn(ParentInst, LabelText, Order, FullWidth, OnClick)
                local Btn = New("TextButton", {
                    AutoButtonColor = false,
                    BackgroundColor3 = "MainColor",
                    BorderSizePixel = 0,
                    FontFace = "FontMedium",
                    LayoutOrder = Order,
                    Size = if FullWidth then UDim2.new(1, 0, 0, 30) else UDim2.fromScale(1, 1),
                    Text = LabelText,
                    TextColor3 = "FontColor",
                    TextSize = 12,
                    Parent = ParentInst,
                })
                New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = Btn })
                Btn.MouseEnter:Connect(function()
                    TweenService:Create(Btn, Library.HoverTweenInfo, { BackgroundColor3 = GetSchemeValue("HoverColor") }):Play()
                end)
                Btn.MouseLeave:Connect(function()
                    TweenService:Create(Btn, Library.HoverTweenInfo, { BackgroundColor3 = GetSchemeValue("MainColor") }):Play()
                end)
                Btn.Activated:Connect(function()
                    if typeof(OnClick) == "function" then
                        pcall(OnClick)
                    end
                end)
                return Btn
            end

            local Actions = typeof(Info.QuickActions) == "table" and Info.QuickActions or {
                {
                    Text = "Copy Discord",
                    Func = function()
                        local Url = tostring(Info.Discord or "https://github.com/bevankeren")
                        if typeof(setclipboard) == "function" then pcall(setclipboard, Url) end
                        if typeof(Library.Notify) == "function" then Library:Notify("Copied link", 2.5) end
                    end,
                },
                {
                    Text = "Load config",
                    Func = function()
                        if typeof(Info.OnLoadConfig) == "function" then
                            Info.OnLoadConfig()
                        elseif typeof(Library.Notify) == "function" then
                            Library:Notify("No autoload config", 2.5)
                        end
                    end,
                },
                {
                    Text = "Rejoin",
                    Func = function()
                        pcall(function()
                            game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer)
                        end)
                    end,
                },
                {
                    Text = "Server hop",
                    Func = function()
                        task.spawn(function()
                            local Http = game:GetService("HttpService")
                            local Ok, Raw = pcall(function()
                                return game:HttpGet(("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=50"):format(game.PlaceId))
                            end)
                            if not Ok then return end
                            local OkD, Data = pcall(Http.JSONDecode, Http, Raw)
                            if not (OkD and Data and typeof(Data.data) == "table") then return end
                            for _, Srv in ipairs(Data.data) do
                                if Srv.id ~= game.JobId and (Srv.playing or 0) < (Srv.maxPlayers or 0) then
                                    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, Srv.id, Players.LocalPlayer)
                                    return
                                end
                            end
                        end)
                    end,
                },
            }
            for i, Act in ipairs(Actions) do
                MakeQuickBtn(Grid, tostring(Act.Text or "Action"), i, false, Act.Func)
            end
            MakeQuickBtn(GbQuick.Container, "Minimize to pill", 99, true, function()
                Window:Minimize()
            end)
        end

        local VerText = tostring(Info.Version or WindowInfo.Version or "v1.0")
        GbNews:AddLabel("<b>" .. VerText .. "</b>")
        if Info.Date then
            GbNews:AddLabel("<font color='#" .. GetSchemeValue("MutedFontColor"):ToHex() .. "'>" .. tostring(Info.Date) .. "</font>")
        end
        if typeof(Info.Changes) == "table" and #Info.Changes > 0 then
            local Lines = {}
            for _, Entry in ipairs(Info.Changes) do
                table.insert(Lines, "+ " .. tostring(Entry))
            end
            GbNews:AddLabel(table.concat(Lines, "\n"), true)
        end

        local function MakeTileGrid(ParentBox, Count: number)
            local GridFrame = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = ParentBox.Container,
            })
            New("UIGridLayout", {
                CellPadding = UDim2.fromOffset(6, 6),
                CellSize = UDim2.new(1 / 3, -4, 0, 50),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = GridFrame,
            })
            local Tiles = {}
            for i = 1, Count do
                local Tile = New("Frame", {
                    BackgroundColor3 = "MainColor",
                    BorderSizePixel = 0,
                    LayoutOrder = i,
                    Parent = GridFrame,
                })
                New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Tile })
                local Val = New("TextLabel", {
                    BackgroundTransparency = 1,
                    FontFace = "FontBold",
                    Position = UDim2.fromOffset(9, 8),
                    Size = UDim2.new(1, -18, 0, 18),
                    Text = "-",
                    TextColor3 = "FontColor",
                    TextSize = 14,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Tile,
                })
                local Sub = New("TextLabel", {
                    BackgroundTransparency = 1,
                    FontFace = "Font",
                    Position = UDim2.fromOffset(9, 28),
                    Size = UDim2.new(1, -18, 0, 14),
                    Text = "",
                    TextColor3 = "MutedFontColor",
                    TextSize = 11,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Tile,
                })
                Tiles[i] = { Frame = Tile, Value = Val, Label = Sub }
            end
            return GridFrame, Tiles
        end

        local _, StatusTiles = MakeTileGrid(GbStatus, 6)
        local StatusNames = { "session", "features on", "fps", "ping", "players", "edition" }
        for i, n in ipairs(StatusNames) do
            StatusTiles[i].Label.Text = n
        end
        StatusTiles[6].Value.Text = tostring(Info.Edition or WindowInfo.Badge or "Free")

        local StatTiles = nil
        if GbStats then
            local _, ST = MakeTileGrid(GbStats, 6)
            StatTiles = ST
            for _, t in ipairs(StatTiles) do
                t.Frame.Visible = false
            end
        end

        local AccRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 22),
            Parent = GbAccount.Container,
        })
        New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "Font",
            Size = UDim2.new(0.5, 0, 1, 0),
            Text = "Status",
            TextColor3 = "MutedFontColor",
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = AccRow,
        })
        local AccVal = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0.5, 0, 1, 0),
            Text = tostring(Info.Edition or WindowInfo.Badge or "Active"),
            TextColor3 = "FontColor",
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = AccRow,
        })
        if typeof(Info.AccountButton) == "table" and Info.AccountButton.Text then
            GbAccount:AddButton(Info.AccountButton)
        end

        local FpsAvg = 60
        Library:GiveSignal(RunService.RenderStepped:Connect(function(dt)
            if dt > 0.001 then
                FpsAvg = FpsAvg * 0.92 + (1 / dt) * 0.08
            end
        end))

        local function UpdateStatusTiles()
            local Elapsed = math.floor(os.clock() - StartTime)
            local M, S = math.floor(Elapsed / 60), Elapsed % 60
            StatusTiles[1].Value.Text = if M >= 60
                then string.format("%dh %dm", math.floor(M / 60), M % 60)
                else string.format("%dm %ds", M, S)
            local OnCount = 0
            for _, t in pairs(Library.Toggles) do
                if typeof(t) == "table" and t.Value == true then OnCount += 1 end
            end
            StatusTiles[2].Value.Text = tostring(OnCount)
            StatusTiles[3].Value.Text = tostring(math.floor(FpsAvg + 0.5))
            local OkP, PingMs = pcall(function()
                return math.floor(tonumber(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()) + 0.5)
            end)
            StatusTiles[4].Value.Text = if OkP and PingMs then (tostring(PingMs) .. " ms") else "--"
            StatusTiles[5].Value.Text = tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers)
        end

        task.spawn(function()
            while not Library.Unloaded do
                pcall(UpdateStatusTiles)
                task.wait(1)
            end
        end)

        local Handle = {
            Tab = HomeTab,
            AccountValue = AccVal,
            SetStats = function(_, Items)
                if not StatTiles or typeof(Items) ~= "table" then return end
                for i, Tile in ipairs(StatTiles) do
                    local Entry = Items[i]
                    if typeof(Entry) == "table" then
                        Tile.Frame.Visible = true
                        Tile.Value.Text = tostring(Entry.Value or "-")
                        Tile.Label.Text = tostring(Entry.Label or "")
                    else
                        Tile.Frame.Visible = false
                    end
                end
            end,
        }
        return Handle
    end

    --// Built-in clean Settings tab template (no cluttered descriptions)
    function Window:AddSettingsTemplate(Info)
        Info = typeof(Info) == "table" and Info or {}
        local SettingsTab = Window:AddTab({
            Name = Info.Name or "Settings",
            Icon = Info.Icon or "settings",
            Order = Info.Order or 999,
        })
        local GbMenu = SettingsTab:AddGroupbox({ Side = 1, Name = "Menu", IconName = "sliders-horizontal" })
        local GbTheme = SettingsTab:AddGroupbox({ Side = 2, Name = "Theme & Configs", IconName = "palette" })

        GbMenu:AddLabel("Menu Keybind"):AddKeyPicker("MenuKeybind", {
            Default = Info.Keybind or "RightShift",
            NoUI = true,
            Text = "Menu Keybind",
        })
        if Library.Options and Library.Options.MenuKeybind then
            Library.ToggleKeybind = Library.Options.MenuKeybind
        end
        if typeof(Info.ExtraMenuFn) == "function" then
            Info.ExtraMenuFn(GbMenu)
        end
        GbMenu:AddButton({
            Text = "Unload",
            Risky = true,
            Func = function()
                if typeof(Info.OnUnload) == "function" then
                    Info.OnUnload()
                else
                    Library:Unload()
                end
            end,
        })
        if Info.ThemeManager and typeof(Info.ThemeManager.ApplyToGroupbox) == "function" then
            Info.ThemeManager:ApplyToGroupbox(GbTheme)
        end
        if Info.SaveManager and typeof(Info.SaveManager.BuildConfigSection) == "function" then
            Info.SaveManager:BuildConfigSection(SettingsTab)
        end
        return SettingsTab, GbMenu, GbTheme
    end

    --// Execution \\--
    Library:GiveSignal(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        Library:UpdateSearch(SearchBox.Text)
    end))

    Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject, GameProcessed: boolean)
        if Library.Unloaded then
            return
        end

        if not GameProcessed and Input.KeyCode == Enum.KeyCode.K and MainFrame.Visible and SearchBox.Visible
            and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            local Focused = UserInputService:GetFocusedTextBox()
            if not Focused or Focused == SearchBox then
                task.defer(function()
                    if SearchBox and SearchBox.Parent and SearchBox.Visible then
                        SearchBox:CaptureFocus()
                    end
                end)
                return
            end
        end

        if Input.KeyCode == Enum.KeyCode.Escape then
            -- Releasing focus from a text input takes priority and never toggles the window --
            local FocusedBox = UserInputService:GetFocusedTextBox()
            if FocusedBox then
                FocusedBox:ReleaseFocus()
                return
            end

            -- Dismiss the topmost dialog before closing any open menu --
            if Library.ActiveDialog and Library.ActiveDialog.OutsideClickDismiss ~= false then
                Library.ActiveDialog:Dismiss()
                return
            end

            if QuickMenu and QuickMenu.Visible then
                CloseQuickConfig()
                return
            end

            if TabPickerMenu and TabPickerMenu.Visible then
                CloseTabPicker()
                return
            end

            if CurrentMenu then
                CurrentMenu:Close()
                return
            end

            return
        end

        if UserInputService:GetFocusedTextBox() or Library.IsPicking then
            return
        end

        if Input.KeyCode == Library.ToggleKeybind then
            Library:Toggle()
        end
    end))

    Library:GiveSignal(UserInputService.WindowFocused:Connect(function()
        Library.IsRobloxFocused = true
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        Library.IsRobloxFocused = false
    end))

    Window.MainFrame = MainFrame
    Library.Window = Window

    return Window
end

function Library:CreateLoading(LoadingInfo)
    if Library.ActiveLoading then
        warn("Loading GUI already exists, you cannot create multiple Loading GUIs.")
        return Library.ActiveLoading
    end

    LoadingInfo = Library:Validate(LoadingInfo, Templates.Loading)

    local Loading = {
        CurrentStep = LoadingInfo.CurrentStep,
        TotalSteps = LoadingInfo.TotalSteps,

        ShowSidebar = LoadingInfo.ShowSidebar,
        AutoResizeHeight = LoadingInfo.AutoResizeHeight,
        AlwaysOnTop = LoadingInfo.AlwaysOnTop,

        IsError = false,
        Destroyed = false,

        WindowWidth = LoadingInfo.WindowWidth,
        WindowHeight = LoadingInfo.WindowHeight,
        BaseWindowHeight = LoadingInfo.WindowHeight,
        WindowErrorHeight = LoadingInfo.WindowHeight,

        ContentWidth = LoadingInfo.ContentWidth,
        SidebarWidth = LoadingInfo.SidebarWidth,
    }

    --// ScreenGui \\--
    local ScreenGui = New("ScreenGui", {
        Name = "ObsidianLoading",
        DisplayOrder = 999,
        ResetOnSpawn = false
    })
    ParentUI(ScreenGui)
    Loading.ScreenGui = ScreenGui
    SetAlwaysOnTop(ScreenGui, LoadingInfo.AlwaysOnTop)

    ScreenGui.DescendantRemoving:Connect(function(Instance)
        task.defer(function()
            if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
                return
            end

            Library:RemoveFromRegistry(Instance)
        end)
    end)

    --// Main Frame \\--
    local MainFrame = New("TextButton", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = function()
            return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
        end,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(Loading.ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth, Loading.WindowHeight),
        ClipsDescendants = true,
        Text = "",
        AutoButtonColor = false,
        Parent = ScreenGui,
    })
    Library:AddOutline(MainFrame)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = MainFrame }))

    local MainScale = New("UIScale", {
        Scale = Library.IsMobile and 0.8 or 1,
        Parent = MainFrame
    })
    table.insert(Library.Scales, MainScale)
    Library.ScalesOffset[MainScale] = Library.IsMobile and 0.2 or 0

    --// Layout Containers \\--
    local Container = New("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, Loading.ContentWidth, 1, 0),
        Parent = MainFrame,
    })

    local SideBar = New("Frame", {
        Name = "SideBar",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(Loading.ContentWidth, 0),
        Size = UDim2.new(0, Loading.ShowSidebar and Loading.SidebarWidth or 0, 1, 0),
        ClipsDescendants = true,
        Visible = Loading.ShowSidebar,
        Parent = MainFrame,
    })
    local SidebarCorner = New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = SideBar })
    table.insert(Library.Corners, SidebarCorner)

    Library:AddOutline(SideBar)

    local SidebarDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        Visible = Loading.ShowSidebar,
        Parent = SideBar,
    })

    --// Top Bar \\--
    local TopBar = New("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 48),
        ZIndex = 2,
        Parent = Container,
    })
    Library:MakeDraggable(MainFrame, TopBar, true, true)

    local TitleHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = TopBar,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = TitleHolder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        Parent = TitleHolder,
    })

    if LoadingInfo.Icon then
        Library:CreateIcon(Library:GetCustomIcon(LoadingInfo.Icon), {
            Size = LoadingInfo.IconSize,
            Parent = TitleHolder,
        })
    else
        New("TextLabel", {
            BackgroundTransparency = 1,
            Size = LoadingInfo.IconSize,
            Text = LoadingInfo.Title:sub(1, 1),
            TextScaled = true,
            Visible = false,
            Parent = TitleHolder,
        })
    end

    local LoadingIconWidth = LoadingInfo.Icon and (LoadingInfo.IconSize.X.Offset + 6) or 0
    local LoadingTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        FontFace = "FontBold",
        Size = UDim2.new(1, -(LoadingIconWidth + 24), 1, 0),
        Text = LoadingInfo.Title,
        TextSize = 18,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = TitleHolder,
    })
    local function RefreshLoadingTitleWidth()
        local HolderWidth = TitleHolder.AbsoluteSize.X / math.max(MainScale.Scale, 0.01)
        if HolderWidth <= 0 then
            HolderWidth = Loading.WindowWidth
        end
        local MaxW = math.max(40, HolderWidth - LoadingIconWidth - 24)
        LoadingTitle.Size = UDim2.new(0, MaxW, 1, 0)
    end
    RefreshLoadingTitleWidth()
    TitleHolder:GetPropertyChangedSignal("AbsoluteSize"):Connect(RefreshLoadingTitleWidth)

    Library:MakeLine(Container, {
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 0, 1),
    })

    --// Loading Content Elements \\--
    local InnerContent = New("Frame", {
        Name = "InnerContent",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        Parent = Container,
    })

    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 12),
        Parent = InnerContent,
    })

    local IconHolder = New("Frame", {
        Name = "IconHolder",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(64, 64),
        Parent = InnerContent,
    })

    local LoadingIcon = Library:CreateIcon(Library:GetCustomIcon(LoadingInfo.LoadingIcon), {
        Name = "LoaderIcon",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        ImageColor3 = LoadingInfo.LoadingIconColor or ((LoadingInfo.LoadingIcon == Templates.Loading.LoadingIcon) and "AccentColor" or "WhiteColor"),
        Parent = IconHolder,
    })

    local RotationTween
    if LoadingInfo.LoadingIconTweenTime > 0 then
        RotationTween = TweenService:Create(
            LoadingIcon,
            TweenInfo.new(LoadingInfo.LoadingIconTweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
            { Rotation = 360 }
        )
        RotationTween:Play()
    end

    local MessageLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 18,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    local DescriptionLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 14,
        TextTransparency = 0.5,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    --// Progress Bar \\--
    local SliderBar = New("Frame", {
        BackgroundColor3 = "MainColor",
        Size = UDim2.new(0.7, 0, 0, 15),
        Parent = InnerContent,
    })
    Library:AddOutline(SliderBar)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderBar }))

    local SliderFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1),
        Parent = SliderBar,
    })
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderFill }))

    local ProgressLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextSize = 14,
        ZIndex = 2,
        Parent = SliderBar,
    })
    New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
        Color = GetTextStrokeColor,
        LineJoinMode = Enum.LineJoinMode.Miter,
        Parent = ProgressLabel,
    })

    --// Sidebar Object \\--
    local SidebarScrolling = New("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Size = UDim2.fromScale(1, 1),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = "OutlineColor",
        Parent = SideBar,
    })
    local SidebarList = New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = SidebarScrolling,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 12),
        Parent = SidebarScrolling,
    })

    local SidebarObject = {
        Elements = {},
        DependencyBoxes = {},
        Tabboxes = {},

        BoxHolder = SidebarScrolling,
        Container = SidebarScrolling,

        Resize = function(_self)
            local Scale = math.max(MainScale.Scale, 0.01)
            SidebarScrolling.CanvasSize = UDim2.fromOffset(0, SidebarList.AbsoluteContentSize.Y / Scale + 24)
        end,
        Tab = {
            Elements = {},
            DependencyBoxes = {},
            DependencyGroupboxes = {},
            Tabboxes = {},
        },
    }

    SidebarList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        SidebarObject:Resize()
    end)

    setmetatable(SidebarObject, BaseGroupbox)
    Loading.Sidebar = SidebarObject

    --// Error Frame \\--
    local ErrorFrame = New("Frame", {
        Name = "Error",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        ClipsDescendants = true,
        Visible = false,
        Parent = Container,
    })

    local _ErrorTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 15),
        Size = UDim2.new(1, -30, 0, 18),
        Text = "Error",
        TextColor3 = "RedColor",
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = ErrorFrame,
    })

    local ErrorLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 39),
        Size = UDim2.new(1, -30, 1, -90),
        Text = "Error Message",
        TextSize = 14,
        TextTransparency = 0.2,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = ErrorFrame,
    })

    local ErrorButtonsDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, -48),
        Size = UDim2.new(1, -30, 0, 1),
        Visible = false,
        Parent = ErrorFrame,
    })

    local ErrorButtonsHolder = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 42),
        Visible = false,
        Parent = ErrorFrame,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ErrorButtonsHolder,
    })
    New("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15),
        Parent = ErrorButtonsHolder,
    })

    function Loading:UpdateLayout()
        if Loading.IsError then
            Loading:RecalculateErrorHeight()
        end

        local ShowSidebar = Loading.ShowSidebar
        local FinalWidth = ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth
        local FinalHeight = Loading.IsError and Loading.WindowErrorHeight or Loading.WindowHeight

        if ShowSidebar then
            SideBar.Visible = true
            SidebarDivider.Visible = true
        end

        TweenService:Create(MainFrame, Library.TweenInfo, { Size = UDim2.fromOffset(FinalWidth, FinalHeight) }):Play()
        TweenService:Create(SideBar, Library.TweenInfo, { Position = UDim2.fromOffset(Loading.ContentWidth, 0), Size = UDim2.new(0, ShowSidebar and Loading.SidebarWidth or 0, 1, 0) }):Play()
        TweenService:Create(Container, Library.TweenInfo, { Size = UDim2.new(0, ShowSidebar and Loading.ContentWidth or Loading.WindowWidth, 1, 0) }):Play()

        if not ShowSidebar then
            task.delay(Library.TweenInfo.Time, function()
                if not Loading.ShowSidebar then
                    SideBar.Visible = false
                    SidebarDivider.Visible = false
                end
            end)
        end
    end

    --// Content Page \\--
    function Loading:RecalculateLoadingHeight()
        if not Loading.AutoResizeHeight then
            return
        end

        local Scale = math.max(MainScale.Scale, 0.01)
        local RequiredHeight =
              49 -- TopBar
            + 48 -- Padding
            + (InnerContent.UIListLayout.AbsoluteContentSize.Y / Scale)

        Loading.WindowHeight = math.max(Loading.BaseWindowHeight, RequiredHeight)
    end

    function Loading:SetMessage(Text)
        MessageLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetDescription(Text)
        DescriptionLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetLoadingIcon(Icon)
        local IconData = Library:GetCustomIcon(Icon)
        assert(IconData, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        local Replacement = Library:ApplyIcon(LoadingIcon, IconData)
        if Replacement ~= LoadingIcon then
            LoadingIcon = Replacement
            Loading:SetLoadingIconTweenTime(LoadingInfo.LoadingIconTweenTime)
        end
    end

    function Loading:SetLoadingIconTweenTime(TweenTime)
        LoadingInfo.LoadingIconTweenTime = TweenTime

        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        if TweenTime > 0 then
            RotationTween = TweenService:Create(
                LoadingIcon,
                TweenInfo.new(TweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
                { Rotation = 360 }
            )
            RotationTween:Play()
        else
            LoadingIcon.Rotation = 0
        end
    end

    function Loading:SetLoadingIconColor(Color)
        SetIconProperties(LoadingIcon, { ImageColor3 = Color })
    end

    function Loading:SetCurrentStep(Step)
        local Total = math.max(0, tonumber(Loading.TotalSteps) or 0)
        Loading.CurrentStep = math.clamp(tonumber(Step) or 0, 0, Total)

        local Progress = if Total > 0 then (Loading.CurrentStep / Total) else 0
        TweenService:Create(SliderFill, Library.TweenInfo, { Size = UDim2.fromScale(Progress, 1) }):Play()

        ProgressLabel.Text = string.format("%d/%d", Loading.CurrentStep, Total)
    end

    function Loading:SetTotalSteps(Steps)
        Loading.TotalSteps = math.max(0, tonumber(Steps) or 0)
        Loading:SetCurrentStep(Loading.CurrentStep)
    end

    --// Size \\--
    function Loading:SetWindowHeight(Height)
        Loading.WindowHeight = Height
        Loading:UpdateLayout()
    end

    function Loading:SetWindowWidth(Width)
        Loading.WindowWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetContentWidth(Width)
        Loading.ContentWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetSidebarWidth(Width)
        Loading.SidebarWidth = Width
        Loading:UpdateLayout()
    end

    --// Sidebar \\--
    local SavedShowSidebar = Loading.ShowSidebar
    function Loading:ShowSidebarPage(Bool)
        Loading.ShowSidebar = Bool == true
        if not Loading.IsError then
            SavedShowSidebar = Loading.ShowSidebar
        end
        Loading:UpdateLayout()
    end

    --// Error Page \\--
    function Loading:ShowErrorPage(Enabled)
        Enabled = Enabled == true
        if Enabled and not Loading.IsError then
            SavedShowSidebar = Loading.ShowSidebar
        end
        Loading.IsError = Enabled
        InnerContent.Visible = not Enabled
        ErrorFrame.Visible = Enabled

        if Enabled then
            Loading.ShowSidebar = false
        else
            Loading.ShowSidebar = SavedShowSidebar
        end
        Loading:UpdateLayout()
    end

    function Loading:RecalculateErrorHeight()
        local TargetWidth = (Loading.ShowSidebar and Loading.ContentWidth or Loading.WindowWidth) - 30
        local _, ErrorY = Library:GetTextBounds(ErrorLabel.Text, Library.Scheme.Font, 14, TargetWidth)

        ErrorLabel.Size = UDim2.new(1, -30, 0, ErrorY)

        local HasButtons = ErrorButtonsHolder.Visible
        local RequiredHeight =
              49                        -- TopBar
            + 15                        -- Padding Top
            + 18                        -- Title Height
            + 6                         -- Padding between Title and Label
            + ErrorY                    -- Label Height
            + 15                        -- Padding between Label and Buttons
            + (HasButtons and 48 or 0)  -- Buttons Area

        Loading.WindowErrorHeight = RequiredHeight -- math.max(Loading.WindowHeight, RequiredHeight)
    end

    function Loading:SetErrorMessage(Text)
        ErrorLabel.Text = Text
        Loading:UpdateLayout()
    end

    function Loading:SetErrorButtons(Buttons)
        assert(typeof(Buttons) == "table", "Buttons must be a table")

        for _, button in ErrorButtonsHolder:GetChildren() do
            if button:IsA("Frame") then
                button:Destroy()
            end
        end

        local HasButtons = GetTableSize(Buttons) > 0
        ErrorButtonsHolder.Visible = HasButtons
        ErrorButtonsDivider.Visible = HasButtons

        for Idx, ButtonInfo in Buttons do
            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                Parent = ErrorButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BackgroundTransparency = if Variant == "Ghost" then 1 else 0,
                BorderSizePixel = 0,
                Size = UDim2.fromOffset(0, 28),
                Text = "",
                AutoButtonColor = false,
                Parent = ButtonContainer,
            })
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = BtnOutline,
                Thickness = 1,
                Transparency = if Variant == "Ghost" then 1 elseif Variant == "Secondary" then 0.25 else 0.1,
                Parent = TextBtn,
            })
            RegisterCorner(New("UICorner", {
                CornerRadius = UDim.new(0, math.max(0, Library.CornerRadius - 2)),
                Parent = TextBtn,
            }), false, -2)

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 14),
                PaddingRight = UDim.new(0, 14),
                Parent = TextBtn,
            })

            local TextColor: any = "FontColor"
            if Variant == "Primary" then
                TextColor = function()
                    return GetContrastInk(Library.Scheme.FontColor)
                end
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = if Variant == "Primary" or Variant == "Destructive" then "FontBold" else "FontMedium",
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or Idx,
                TextColor3 = TextColor,
                TextSize = 13,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 13, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 28)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 28)

            local function GetBaseColor()
                return typeof(BtnColor) == "Color3" and BtnColor or GetSchemeValue(BtnColor)
            end

            TextBtn.MouseEnter:Connect(function()
                local Base = GetBaseColor()
                local Hover = if Variant == "Ghost" then GetSchemeValue("HoverColor") else Library:GetBetterColor(Base, 10)
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = Hover,
                    BackgroundTransparency = if Variant == "Ghost" then 0.25 else 0,
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = GetBaseColor(),
                    BackgroundTransparency = if Variant == "Ghost" then 1 else 0,
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Loading)
                end
            end)
        end

        Loading:UpdateLayout()
    end

    --// Destroy/Continue \\--
    function Loading:Destroy()
        if Loading.Destroyed then
            return
        end
        Loading.Destroyed = true

        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        for Index = #SidebarObject.Elements, 1, -1 do
            local Element = SidebarObject.Elements[Index]
            if Element and Element.Destroy then
                Element:Destroy()
            end
        end
        table.clear(SidebarObject.Elements)

        for Index = #SidebarObject.DependencyBoxes, 1, -1 do
            local SubDepbox = SidebarObject.DependencyBoxes[Index]
            if SubDepbox and SubDepbox.Destroy then
                SubDepbox:Destroy()
            end
        end
        table.clear(SidebarObject.DependencyBoxes)

        UnregisterScale(MainScale)

        for Index = #Library.Corners, 1, -1 do
            local C = Library.Corners[Index]
            if not C or not C.Parent or C:IsDescendantOf(ScreenGui) then
                UnregisterCorner(C)
            end
        end

        ScreenGui:Destroy()
        Library.ActiveLoading = nil

        if Library.Toggle and Library.Toggled == false and Library.Unloaded ~= true then
            Library:Toggle(true)
        end
    end

    Loading.Continue = Loading.Destroy;

    if Library.Toggle and Library.Toggled and Library.Unloaded ~= true then
        Library:Toggle(false)
    end

    Loading:SetCurrentStep(Loading.CurrentStep)

    Library.ActiveLoading = Loading
    return Loading
end

local function OnPlayerChange()
    if Library.Unloaded then
        return
    end

    local PlayerList, ExcludedPlayerList = GetPlayers(), GetPlayers(true)
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Player" then
            Dropdown:SetValues(Dropdown.ExcludeLocalPlayer and ExcludedPlayerList or PlayerList)
        end
    end
end

local function OnTeamChange()
    if Library.Unloaded then
        return
    end

    local TeamList = GetTeams()
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Team" then
            Dropdown:SetValues(TeamList)
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(OnPlayerChange))
Library:GiveSignal(Players.PlayerRemoving:Connect(OnPlayerChange))

Library:GiveSignal(Teams.ChildAdded:Connect(OnTeamChange))
Library:GiveSignal(Teams.ChildRemoved:Connect(OnTeamChange))

function Library:Unload()
    Library.Unloaded = true

    --// Disconnect connections
    for Index = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Index)

        if Connection and Connection.Connected then
            Connection:Disconnect()
        end
    end

    --// Run Unload Callbacks
    for _ = 1, #Library.UnloadSignals do
        local Callback = table.remove(Library.UnloadSignals, 1)

        if Callback then
            Library:SafeCallback(Callback)
        end
    end

    RestoreMouseIcon()

    --// Destroy elements (Library.Tabs is a string-keyed dictionary!)
    for _, Tab in table.clone(Library.Tabs) do
        if typeof(Tab) == "table" and not Tab.Destroyed and Tab.Destroy then
            Library:SafeCallback(Tab.Destroy, Tab)
        end
    end

    for Index = #Tooltips, 1, -1 do
        local Tooltip = table.remove(Tooltips, Index)

        if Tooltip and Tooltip.Destroy then
            Library:SafeCallback(Tooltip.Destroy, Tooltip)
        end
    end

    for _, Dialog in table.clone(Library.Dialogues) do
        if Dialog and Dialog.Dismiss then
            Library:SafeCallback(Dialog.Dismiss, Dialog)
        end
    end

    if Library.ActiveLoading then
        Library.ActiveLoading:Destroy()
    end

    if Library.KeybindMenu then
        Library.KeybindMenu:Destroy()
    end

    if ScreenGui then
        ScreenGui:Destroy()
    end
    if OverlayScreenGui then
        OverlayScreenGui:Destroy()
    end

    --// Clear tables & module state
    table.clear(Library.Registry)

    table.clear(Options)
    table.clear(Toggles)
    table.clear(Buttons)
    table.clear(Labels)
    table.clear(Tooltips)

    table.clear(Library.Tabs)
    table.clear(Library.TabButtons)

    table.clear(Library.Scales)
    table.clear(Library.ScalesOffset)

    table.clear(Library.Corners)
    table.clear(Library.SpecificCorners)
    table.clear(Library.CornerMeta)
    table.clear(Library.SpecificCornerMeta)
    table.clear(Library.ContextMenus)

    table.clear(Library.Notifications)
    table.clear(NotifyOrder)
    table.clear(Library.Dialogues)
    table.clear(Library.DraggableElements)
    table.clear(Library.KeybindToggles)
    table.clear(Library.DependencyBoxes)

    table.clear(TransparencyCache)
    table.clear(ActiveTabTweens)
    table.clear(BaseTabZIndices)

    CurrentMenu = nil
    CurrentHoverInstance = nil
    ActiveModuleAccent = nil

    Library.Toggle = function(...) end
    Library.Toggled = false
    Library.ActiveTab = nil
    Library.PreviousTab = nil
    Library.ActiveDialog = nil
    Library.Window = nil
    Library.ToggleButton = nil
    Library.Island = nil
    Library.ScreenGui = nil
    Library.OverlayScreenGui = nil
    Library.Floats = nil
    Library.Overlay = nil
    Library.WindowContainer = nil
    Library.KeybindFrame = nil
    Library.KeybindContainer = nil
    Library.KeybindMenu = nil

    getgenv().Library = nil
end

getgenv().Library = Library
return Library
