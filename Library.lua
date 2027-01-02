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

    --// Spoiler: hides your username/display name behind dots. On by default.
    Spoiler = true,
    SpoilerLabels = {},
    SpoilerButton = nil :: any,
    RefreshSpoilerButton = nil :: (() -> ())?,

    --// Avatar privacy: blanks every avatar image the library shows. Off by default.
    HideAvatar = false,
    AvatarImages = {},

    --// Session: when this load happened, and how many loads this executor has seen
    LoadedAt = os.clock(),
    ExecCount = 1,
    IsRobloxFocused = true,

    --// Device \\--
    DevicePlatform = nil,
    IsMobile = false,

    --// Minimize island \\--
    IslandEnabled = true,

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

    --// Animations \\--
    TweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    HoverTweenInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    TabSelectTweenInfo = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    PressTweenInfo = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    GlideTweenInfo = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),

    TabTransitionInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    TabSwipeOffset = 26,
    TabSwipeFrom = "bottom",

    WindowAnimationInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    WindowSlideOffset = 10,

    --// Weather backdrop
    Weather = "None",
    WeatherMode = "Screen", --// "Screen" fills the display, "Window" keeps it inside the UI

    --// Screen dim behind the window while it is open
    BackgroundDim = true,
    BackgroundDimAmount = 0.5, --// backdrop transparency while the dim is on (lower = darker)

    --// Scaling: the slider's own value, and the automatic factor on top of it
    UserScale = 1,
    AdaptiveSize = false,
    AdaptiveScale = 1,
    AdaptiveBaseSize = Vector2.new(580, 640), --// the window size the adaptive fit is measured against
    DropdownTransitionInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    KeyPickerTransitionInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    ColorPickerTransitionInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    GroupboxTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    RotatingChevronTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),

    Animations = {
        ToggleWindow = false,
        TabSwitch = false,
        Groupbox = false,
        Dropdown = true,
        KeyPicker = true,
        ColorPicker = true,
    },

    --// States \\--
    Toggled = false,
    Unloaded = false,

    --// Elements \\--
    Labels = Labels,
    Callouts = {},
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
    AdaptiveConnection = nil,

    OriginalMinSize = Vector2.new(480, 360),
    MinSize = Vector2.new(480, 360),
    DPIScale = 1,
    CornerRadius = 6,

    --// Built-in Discord tab \\--
    --// Edit these once and every window ships with the tab filled in.
    --// Set Library.Discord.Enabled = false (or Discord = false on CreateWindow) to leave it out.
    Discord = {
        Enabled = true,
        Name = "Discord",
        Icon = "message-circle",
        Description = "Our server",

        Title = "Ouroboros",
        Image = "129540701419485",
        Invite = "https://discord.gg/synapsex",
        Text = "Get release notes, ask for help, and meet the community.",
        Links = {
            { Text = "Website", Url = "https://getalexandria.xyz/" },
        },

        Fetch = true,
        Order = 9999,
    },

    --// Scheme \\--
    --// SurfaceColor, MutedFontColor, HoverColor, InlineColor, DarkAccentColor, ToggleOffColor,
    --// FontMedium and FontBold are derived from these when a theme omits them
    IsLightTheme = false,
    Scheme = {
        BackgroundColor = Color3.fromRGB(14, 14, 15),
        MainColor = Color3.fromRGB(20, 20, 22),
        AccentColor = Color3.fromRGB(232, 232, 236),
        OutlineColor = Color3.fromRGB(36, 36, 39),
        FontColor = Color3.fromRGB(236, 236, 240),
        Font = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),

        RedColor = Color3.fromRGB(255, 50, 50),
        DestructiveColor = Color3.fromRGB(220, 38, 38),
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
        Title = "No Title",
        Footer = "No Footer",
        Version = nil, --// shown under the title, e.g. "0.0.0.2" -> "Version: 0.0.0.2"

        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(580, 640),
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

        CornerRadius = 6,
        NotifySide = "Right",

        Font = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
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
            TabSwitch = false,
            Groupbox = false,
            Dropdown = true,
            KeyPicker = true,
            ColorPicker = true,
        },

        TabTransitionTime = 0.22,
        TabSwipeOffset = 26,
        TabSwipeFrom = "bottom",
        TabLayout = "Side", --// "Side" column left of the content (default), or "Top" strip in the header
        SideTabsWidth = 180, --// matches the header search bar so the column lines up
        TabButtonsStyle = {
            Gap = 0,
            Padding = 0,
            CornerRadius = 0,
            Indicator = false,
            IndicatorWidth = 2,
            IndicatorHeight = 20,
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
        PoppedOut = false, --// starts popped out of the window
        PopOutPosition = nil, --// where it sits on screen when popped out by default or through SetPoppedOut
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
        Title = "mspaint",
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
        RichText = true,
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
    PriorityList = {
        Values = {},
        MaxRows = 6,
        Numbered = true,
        Arrows = true,
        Placeholder = "Nothing to order",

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
local SchemeDerived = {
    SurfaceColor = function()
        return Library.Scheme.BackgroundColor:Lerp(Library.Scheme.MainColor, 0.3)
    end,
    MutedFontColor = function()
        return Library.Scheme.FontColor:Lerp(Library.Scheme.BackgroundColor, 0.45)
    end,
    --// Raised fill for hovered buttons, the active tab and selected rows
    HoverColor = function()
        return Library.Scheme.MainColor:Lerp(Library.Scheme.FontColor, 0.06)
    end,
    --// Hairlines inside boxes (header rule, dividers)
    InlineColor = function()
        return Library.Scheme.OutlineColor:Lerp(Library.Scheme.BackgroundColor, 0.35)
    end,
    --// Lower half of the slider sheen
    DarkAccentColor = function()
        return Library.Scheme.AccentColor:Lerp(Library.Scheme.BackgroundColor, 0.3)
    end,
    --// Unchecked checkbox / switch track
    ToggleOffColor = function()
        return Library.Scheme.MainColor
    end,
    FontMedium = function()
        return WithWeight(Enum.FontWeight.SemiBold)
    end,
    FontBold = function()
        return WithWeight(Enum.FontWeight.Bold)
    end,
}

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
        return math.floor(Value)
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

local SpoilerWriting = false

--// Registers a label whose text should be dotted out while spoiler mode is on.
--// Anything that writes Label.Text directly is picked up too, so the real name never slips through.
function Library:AddSpoilerLabel(Label: any)
    Library.SpoilerLabels[Label] = Label.Text
    Library:ApplySpoiler(Label)

    Library:GiveSignal(Label:GetPropertyChangedSignal("Text"):Connect(function()
        if SpoilerWriting then
            return
        end

        Library.SpoilerLabels[Label] = Label.Text
        Library:ApplySpoiler(Label)
    end))

    return Label
end

--// Updates the real (unmasked) text of a registered label
function Library:SetSpoilerText(Label: any, Text: string)
    Library.SpoilerLabels[Label] = Text
    Library:ApplySpoiler(Label)
end

function Library:ApplySpoiler(Label: any)
    local Real = Library.SpoilerLabels[Label]
    if Real == nil then
        return
    end

    SpoilerWriting = true
    Label.Text = if Library.Spoiler then Library:MaskText(Real) else Real
    SpoilerWriting = false
end

function Library:MaskText(Text: string): string
    local Start = if Text:sub(1, 1) == "@" then 2 else 1
    local Length = utf8.len(Text, Start)
    if not Length then
        return string.rep("\u{2022}", math.clamp(#Text, 3, 12))
    end
    if Length <= 2 then return Text end

    local Third = utf8.offset(Text, 3, Start)
    return Text:sub(1, Third - 1) .. string.rep("\u{2022}", math.min(Length - 2, 10))
end

function Library:RefreshSpoilers()
    for Label, Real in Library.SpoilerLabels do
        if typeof(Label) ~= "Instance" or not Label.Parent then
            Library.SpoilerLabels[Label] = nil
            continue
        end

        Library:ApplySpoiler(Label)
    end
end

function Library:SetSpoiler(Enabled: boolean)
    Library.Spoiler = Enabled and true or false
    Library:RefreshSpoilers()

    if Library.RefreshSpoilerButton then
        Library.RefreshSpoilerButton()
    end

    if Library.HomeTab and Library.HomeTab.NameChip then
        Library.HomeTab.NameChip.Set(Library.Spoiler)
    end
end

function Library:ToggleSpoiler()
    Library:SetSpoiler(not Library.Spoiler)
end

--// Registers an avatar image so it can be blanked along with every other one.
--// There is no image blur in Roblox, so a cover sits over the picture instead.
function Library:AddAvatarImage(Image: any)
    if typeof(Image) ~= "Instance" then
        return Image
    end

    local Cover = Instance.new("Frame") :: Frame
    Cover.Name = "AvatarCover"
    Cover.BackgroundColor3 = GetSchemeValue("MainColor")
    Cover.BorderSizePixel = 0
    Cover.Size = UDim2.fromScale(1, 1)
    Cover.Visible = Library.HideAvatar
    Cover.ZIndex = (Image :: any).ZIndex + 1
    Cover.Parent = Image
    Library:AddToRegistry(Cover, { BackgroundColor3 = "MainColor" })

    local ImageCorner = Image:FindFirstChildOfClass("UICorner")
    local CoverCorner = Instance.new("UICorner")
    CoverCorner.CornerRadius = if ImageCorner then ImageCorner.CornerRadius else UDim.new(0, Library.CornerRadius)
    CoverCorner.Parent = Cover
    if not ImageCorner then
        table.insert(Library.Corners, CoverCorner)
    end

    local Glyph = Library:CreateIcon(Library:GetIcon("user"), {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ImageColor3 = "MutedFontColor",
        ImageTransparency = 0.35,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.4, 0.4),
        SizeConstraint = Enum.SizeConstraint.RelativeYY,
        ZIndex = Cover.ZIndex + 1,
        Parent = Cover,
    })
    if Glyph then
        Glyph.Name = "AvatarCoverGlyph"
    end

    Library.AvatarImages[Image] = Cover

    return Image
end

function Library:SetAvatarHidden(Hidden: boolean?)
    Library.HideAvatar = Hidden == true

    for Image, Cover in Library.AvatarImages do
        if typeof(Image) ~= "Instance" or not Image.Parent then
            Library.AvatarImages[Image] = nil
            continue
        end

        if typeof(Cover) == "Instance" and Cover.Parent then
            local Frame = Cover :: Frame
            Frame.BackgroundColor3 = GetSchemeValue("MainColor")
            Frame.Visible = Library.HideAvatar
        end
    end

    if Library.HomeTab and Library.HomeTab.AvatarChip then
        Library.HomeTab.AvatarChip.Set(Library.HideAvatar)
    end
end

function Library:ToggleAvatarHidden()
    Library:SetAvatarHidden(not Library.HideAvatar)
end

-- Coalesce layout work before rendering. Dependency changes can queue more boxes.
local PendingBoxes = {}
local DependenciesPending = false
local LayoutConnection

local function ScheduleLayout()
    if LayoutConnection or Library.Unloaded then return end
    LayoutConnection = RunService.RenderStepped:Once(function()
        if DependenciesPending then
            Library:UpdateDependencyBoxes(true)
        end

        local Batch = PendingBoxes
        PendingBoxes = {}
        LayoutConnection = nil
        for Box in Batch do
            if not Box.Destroyed then
                Box.ApplyResize(false)
            end
        end
    end)
end

function Library:UpdateDependencyBoxes(Immediate: boolean?)
    if not Immediate then
        DependenciesPending = true
        ScheduleLayout()
        return
    end

    DependenciesPending = false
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

    --// Sections: matching the section header reveals everything inside it
    if not ForceVisible and Box.SearchName and TryFuzzyMatch(Box.SearchName, Search) then
        ForceVisible = true
        BestScore = FuzzyMatchScore(Box.SearchName, Search)
    end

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

        --// Check if Search matches Element's Name and if Element is Visible
        if ElementInfo.Text and MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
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
    if Box.SetSearchExpanded then
        --// Open collapsed sections that contain matches while searching
        Box:SetSearchExpanded(VisibleElements > 0)
    end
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

    if Box.SetSearchExpanded then
        Box:SetSearchExpanded(false, true)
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
local function ApplySearchToTab(Tab, Search)
    if not Tab then
        return false, 0
    end

    local HasVisible = false
    local BestScore = 0

    --// If the Tab itself matches Search (by name/description), don't filter out its contents -- pull everything in the Tab along with it \\--
    local TabMatches = TryFuzzyMatch(Tab.Name, Search) or TryFuzzyMatch(Tab.Description, Search)
    BestScore = math.max(BestScore, FuzzyMatchScore(Tab.Name, Search), FuzzyMatchScore(Tab.Description, Search))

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
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
                else
                    ElementInfo.Base.Visible = false
                end

                if MatchesSearch(ElementInfo.SubButton, Search, GroupboxMatches) and ElementInfo.SubButton.Visible then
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

            --// Check if Search matches Element's Name and if Element is Visible
            if ElementInfo.Text and MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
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
                        local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.Base.Visible = false
                    end

                    if MatchesSearch(ElementInfo.SubButton, Search, SubTabMatches) and ElementInfo.SubButton.Visible then
                        Visible = true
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

                --// Check if Search matches Element's Name and if Element is Visible
                if ElementInfo.Text and MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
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
    if not Tab or typeof(Tab.Groupboxes) ~= "table" or typeof(Tab.Tabboxes) ~= "table" then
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

function Library:UpdateSearch(SearchText)
    Library.SearchText = SearchText

    local TabsToSearch = {}
    for _, Tab in Library.Tabs do
        --// Only searchable tabs: built-ins like Home or Discord carry no groupboxes
        if
            typeof(Tab) == "table"
            and not Tab.IsHomeTab
            and not Tab.IsCustomTab
            and not Tab.IsDiscordTab
            and typeof(Tab.Groupboxes) == "table"
            and typeof(Tab.Tabboxes) == "table"
        then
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

    if not Library.GlobalSearch then
        for _, Tab in TabsToSearch do
            if Tab ~= BestTab then
                ResetTab(Tab)
            end
        end
    end

    local StayOnActive = ActiveHasVisible and ActiveScore >= BestScore
    if StayOnActive and Library.ActiveTab then
        Library.ActiveTab:RefreshSides()
    elseif BestTab then
        local SearchMarker = SearchText
        task.defer(function()
            if Library.SearchText ~= SearchMarker then
                return
            end

            if Library.ActiveTab ~= BestTab then
                BestTab:Show()
            elseif Library.ActiveTab then
                Library.ActiveTab:RefreshSides()
            end
        end)
    end

    Library.LastSearchTab = nil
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

--// Adaptive size: one factor that fits the window to whatever screen it is on.
--// It is measured against AdaptiveBaseSize, so a display that cannot fit the window
--// at 1:1 scales down and a display with room to spare scales up with its density.
function Library:GetAdaptiveScale(): number
    local Camera = workspace.CurrentCamera
    local Viewport = if Camera and Camera.ViewportSize.X > 5 then Camera.ViewportSize else Vector2.new(1920, 1080)
    local Base = Library.AdaptiveBaseSize

    --// Leave a tenth of the screen as breathing room around the window
    local Fit = math.min(Viewport.X * 0.9 / Base.X, Viewport.Y * 0.9 / Base.Y)

    --// On a bigger-than-1080p display the UI grows with the screen instead of
    --// staying a small island in the middle of it
    local Density = math.min(Viewport.X / 1920, Viewport.Y / 1080)

    return math.clamp(math.min(Fit, math.max(Density, 1)), 0.5, 2)
end

--// Pushes UserScale and the adaptive factor to the library as one DPI value
function Library:RefreshScale()
    Library.AdaptiveScale = if Library.AdaptiveSize then Library:GetAdaptiveScale() else 1
    Library:SetDPIScale(Library.UserScale * Library.AdaptiveScale * 100)
end

--// The scale the user picked; the adaptive factor still applies on top of it
function Library:SetUserScale(Percent: number)
    Library.UserScale = math.clamp(Percent, 25, 300) / 100
    Library:RefreshScale()
end

function Library:SetAdaptiveSize(Enabled: boolean?)
    Library.AdaptiveSize = Enabled == true

    --// Follow the screen while it is on: rotating a phone or resizing a window re-fits
    if Library.AdaptiveSize and not Library.AdaptiveCameraConnection then
        local function BindCamera()
            if Library.AdaptiveConnection then
                Library.AdaptiveConnection:Disconnect()
                Library.AdaptiveConnection = nil
            end

            local Camera = workspace.CurrentCamera
            if Camera then
                Library.AdaptiveConnection = Library:GiveSignal(
                    Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                        if Library.AdaptiveSize then
                            Library:RefreshScale()
                        end
                    end)
                )
            end
        end

        BindCamera()
        Library.AdaptiveCameraConnection = Library:GiveSignal(
            workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(BindCamera)
        )
    end

    Library:RefreshScale()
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

function Library:ApplyIcon(Target: GuiObject, Icon: Icon?): GuiObject
    if not (Target:IsA("ImageLabel") or Target:IsA("ImageButton")) then
        return Target
    end

    if Icon then
        Library:ApplyLucideIcon(Target, Icon)
    else
        local FontLabel = Target:FindFirstChild("__IconFont")
        if FontLabel then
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

            ImageGui:GetPropertyChangedSignal("ImageColor3"):Connect(SyncLabel)
            ImageGui:GetPropertyChangedSignal("ImageTransparency"):Connect(SyncLabel)
            ImageGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(SyncTextSize)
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

ScreenGui.DescendantRemoving:Connect(function(Instance)
    task.defer(function()
        if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
            return
        end

        Library:RemoveFromRegistry(Instance)
    end)
end)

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
    Parent = ScreenGui,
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
        ClipsDescendants = true,
        GroupTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 0,
        Parent = Backdrop,
    })

    --// Screen mode draws into the full-screen backdrop; Window mode moves the same
    --// layer into the window so the weather falls inside the UI instead
    local function ApplyWeatherMode()
        local Window = Library.Window
        local MainFrame = Window and Window.MainFrame
        local InWindow = Library.WeatherMode == "Window" and MainFrame ~= nil

        local Corner = ParticleLayer:FindFirstChildOfClass("UICorner")
        if InWindow then
            ParticleLayer.Parent = MainFrame
            ParticleLayer.ZIndex = (MainFrame :: any).ZIndex + 50
            if not Corner then
                Corner = Instance.new("UICorner")
                Corner.Parent = ParticleLayer
                table.insert(Library.Corners, Corner)
            end
            Corner.CornerRadius = UDim.new(0, Library.CornerRadius)
        else
            ParticleLayer.Parent = Backdrop
            ParticleLayer.ZIndex = 0
            if Corner then
                local CornerIndex = table.find(Library.Corners, Corner)
                if CornerIndex then
                    table.remove(Library.Corners, CornerIndex)
                end
                Corner:Destroy()
            end
        end
    end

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

        local Bounds = ParticleLayer.AbsoluteSize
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
        local Bounds = ParticleLayer.AbsoluteSize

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

    --// The backdrop darkens the screen for the dim only. Weather never dims anything;
    --// it just draws its particles over whatever is there.
    local function GetBackdropTransparency(): number?
        if not Shown or not Library.BackgroundDim then
            return nil
        end

        return Library.BackgroundDimAmount
    end

    local BackdropTween, ParticleTween

    local function Apply()
        local Active = Shown and Library.Weather ~= "None" and #Particles > 0
        local Target = GetBackdropTransparency()

        if Active or Target then
            --// Stretch up under Roblox's top bar; the inset isn't known until the client is ready
            local Inset = GuiService:GetGuiInset().Y
            Backdrop.Position = UDim2.fromOffset(0, -Inset)
            Backdrop.Size = UDim2.new(1, 0, 1, Inset)
            Backdrop.Visible = true
        end

        if Active and not StepConnection then
            StepConnection = Library:GiveSignal(RunService.RenderStepped:Connect(Step))
        end

        StopTween(BackdropTween, true)
        BackdropTween = TweenService:Create(Backdrop, Library.WindowAnimationInfo, {
            BackgroundTransparency = Target or 1,
        })
        BackdropTween:Play()

        StopTween(ParticleTween, true)
        ParticleTween = TweenService:Create(ParticleLayer, Library.WindowAnimationInfo, {
            GroupTransparency = if Active then 0 else 1,
        })
        ParticleTween:Play()

        if not Active and StepConnection then
            StepConnection:Disconnect()
            StepConnection = nil
        end

        if not (Target or Active) then
            task.delay(Library.WindowAnimationInfo.Time, function()
                if GetBackdropTransparency() or (Shown and Library.Weather ~= "None" and #Particles > 0) then
                    return
                end

                Backdrop.Visible = false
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

    --// Where the weather falls: over the whole screen, or inside the window only
    function Library:SetWeatherMode(Mode: string?)
        Library.WeatherMode = if Mode == "Window" then "Window" else "Screen"
        ApplyWeatherMode()

        --// Bounds changed, so the particles are respawned to suit the new area
        if Library.Weather ~= "None" then
            BuildParticles(Library.Weather)
        end

        Apply()
    end

    function Library:GetWeatherModes(): { string }
        return { "Screen", "Window" }
    end

    --// Dims the whole screen behind the window while it is open
    function Library:SetBackgroundDim(Enabled: boolean?, Amount: number?)
        if typeof(Amount) == "number" then
            Library.BackgroundDimAmount = math.clamp(Amount, 0, 1)
        end

        Library.BackgroundDim = Enabled == true
        Apply()
    end
end

local function RestoreMouseIcon()
    pcall(function() 
        RunService:UnbindFromRenderStep(Library.ShowCursorBinding)
        RunService.RenderStepped:Wait()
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
        Parent = ScreenGui,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = NotificationArea,
        })
    )
end

--// Icons \\--
local CheckIcon, ArrowIcon, ResizeIcon, PopOutIcon, CloseIcon, SettingsIcon, MinimizeIcon
function Library:SetIconModule(module: IconModule)
    FetchIcons = true
    Icons = module

    CheckIcon = Library:GetIcon("check")
    ArrowIcon = Library:GetIcon("chevron-up")
    ResizeIcon = Library:GetIcon("move-diagonal-2")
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

function Library:GetTextBounds(Text: string, Font: Font, Size: number, Width: number?, RichText: boolean?): (number, number)
    local Scale = Library.DPIScale
    local Params = Instance.new("GetTextBoundsParams")
    Params.Text = Text
    Params.RichText = RichText ~= false
    Params.Font = Font or Library.Scheme.Font
    Params.Size = Size * Scale
    if Width then
        Params.Width = Width * Scale
    else
        Params.Width = workspace.CurrentCamera.ViewportSize.X - 32
    end

    local Bounds = TextService:GetTextBoundsAsync(Params)
    return math.ceil(Bounds.X / Scale), math.ceil(Bounds.Y / Scale)
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:IsInsideFrame(ParentFrame: GuiObject, Frame: GuiObject)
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
                local ViewportSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                local Distance = SnapConfig.Distance or 28
                local Margin = SnapConfig.Margin or 8

                local AbsX = FramePos.X.Scale * ViewportSize.X + NewX
                local AbsY = FramePos.Y.Scale * ViewportSize.Y + NewY

                local ElemSize = UI.AbsoluteSize
                local TargetsX, TargetsY = GetSnapEdges(ElemSize, ViewportSize, Margin, SnapConfig.AvoidCoreGui ~= false)
                local SnappedX, SnappedXName = GetClosestSnapTarget(AbsX, TargetsX, Distance)
                local SnappedY, SnappedYName = GetClosestSnapTarget(AbsY, TargetsY, Distance)

                if SnappedX then
                    NewX = SnappedX - FramePos.X.Scale * ViewportSize.X
                end
                if SnappedY then
                    NewY = SnappedY - FramePos.Y.Scale * ViewportSize.Y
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
            local Delta = Input.Position - StartPos
            UI.Size = UDim2.new(
                FrameSize.X.Scale,
                math.clamp(FrameSize.X.Offset + Delta.X, Library.MinSize.X, math.huge),
                FrameSize.Y.Scale,
                math.clamp(FrameSize.Y.Offset + Delta.Y, Library.MinSize.Y, math.huge)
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

function Library:AddOutline(Frame: GuiObject)
    local OutlineStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        ZIndex = 2,
        Parent = Frame,
    })
    local ShadowStroke = New("UIStroke", {
        Color = "DarkColor",
        Thickness = 1.5,
        Transparency = 0.65,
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

    local BaseZIndex = TabContainer.ZIndex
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
    PopOutPosition: UDim2?,
})
    Box.PoppedOut = false
    Box.PopOutEnabled = Options.Enabled ~= false
    Box.PopOutFloat = nil
    Box.PopOutPlaceholder = nil
    Box.PopOutMaxHeight = if typeof(Options.MaxPopOutHeight) == "number" then Options.MaxPopOutHeight else nil
    Box.PopOutWidth = if typeof(Options.PopOutWidth) == "number" then Options.PopOutWidth else nil
    Box.PopOutPosition = Options.PopOutPosition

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
            local NeedsDockedWidth = DockedWidth < 50
            if NeedsDockedWidth then
                DockedWidth = 200
            end
            Box.PopOutDockedWidth = math.max(50, math.floor(DockedWidth + 0.5))

            local Width = GetPopOutWidth()

            local AbsolutePosition = Holder.AbsolutePosition
            Placeholder = CreatePlaceholder()
            Box.PopOutPlaceholder = Placeholder

            Float = New("Frame", {
                Active = true,
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Position = FloatPosition or Box.PopOutPosition or UDim2.fromOffset(
                    AbsolutePosition.X / Library.DPIScale,
                    AbsolutePosition.Y / Library.DPIScale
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

            --// Popped out before the column was laid out: take its real width once it is known
            if NeedsDockedWidth then
                local CurrentFloat = Float
                local WidthChanged; WidthChanged = Placeholder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                    if Float ~= CurrentFloat or not Placeholder then
                        return
                    end

                    local ColumnWidth = Placeholder.AbsoluteSize.X / Library.DPIScale
                    if ColumnWidth < 50 then
                        return
                    end

                    WidthChanged:Disconnect()
                    Box.PopOutDockedWidth = math.floor(ColumnWidth + 0.5)
                    ApplyPopOutWidth()
                end)
            end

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

            --// Start from the docked spot so the box stays under the cursor
            Box:SetPoppedOut(true, UDim2.fromOffset(
                Holder.AbsolutePosition.X / Library.DPIScale,
                Holder.AbsolutePosition.Y / Library.DPIScale
            ))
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
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner + 1),
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner),
            Parent = Outline,
        })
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
        IconSize = select(2, ...)
        Func = select(3, ...)
        ExcludeScaling = select(4, ...)
        ExcludeDragging = select(5, ...)
    end

    local DraggableImageButton = {}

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

        Library:SafeCallback(Func, DraggableImageButton)
    end)

    function DraggableImageButton:SetIcon(NewIcon: string)
        Icon = NewIcon or Icon

        local CustomIcon = Library:GetCustomIcon(Icon)
        assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        IconImage = Library:ApplyIcon(IconImage, CustomIcon)
    end

    function DraggableImageButton:SetIconSize(NewSize: number)
        IconSize = NewSize
        IconImage.Size = UDim2.fromOffset(IconSize, IconSize)
        Button.Size = UDim2.fromOffset(IconSize + 12, IconSize + 12)
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableImageButton:SetIcon(Icon)
    DraggableImageButton.Button = Button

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

-- Accessing the public menu field directly should work even before the first click.
local function BindLazyMenu(Owner, Field, Create)
    setmetatable(Owner, {
        __index = function(Object, Key)
            if Key == Field and not Object.Destroyed then
                return Create()
            end
        end,
    })
end

function Library:AddContextMenu(
    Holder: GuiObject,
    Size: UDim2 | () -> (),
    Offset: { [number]: number } | () -> {},
    List: number?,
    ActiveCallback: (Active: boolean) -> ()?,
    IgnoreCornerRadius: boolean?,
    SpecificCornersOnly: ("top" | "bottom" | "no_left" | "no_top_left")?, -- stupid way of doing this
    AnimationType: ("Dropdown" | "KeyPicker" | "ColorPicker" | "none")?
)
    local Menu
    local HolderGui = Holder:FindFirstAncestorOfClass("ScreenGui")
    local ParentGui = Overlay
    if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
        ParentGui = HolderGui
    end

    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = "BackgroundColor",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = 0,
            Size = typeof(Size) == "function" and UDim2.new() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = typeof(Size) == "function" and UDim2.new() or Size,
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    end
    local MenuScale = New("UIScale", {
        Scale = Library.DPIScale,
        Parent = Menu,
    })
    table.insert(Library.Scales, MenuScale)

    New("UIStroke", {
        Color = "OutlineColor",
        Parent = Menu,
    })

    local Corner;
    if IgnoreCornerRadius ~= true then
        if SpecificCornersOnly == "top" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "bottom" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_top_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        else
            Corner = New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.Corners, Corner)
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
        SizeSignal = nil,
        Offset = Offset,

        Size = Size,
        AutoSizeY = List == 1,
        DefaultClipsDescendants = Menu.ClipsDescendants,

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

    local function PositionMenu()
        local Delta = if typeof(Table.Offset) == "function" then Table.Offset() else Table.Offset
        Menu.Position = UDim2.fromOffset(
            math.floor(Holder.AbsolutePosition.X + Delta[1]),
            math.floor(Holder.AbsolutePosition.Y + Delta[2])
        )
    end

    local function TargetMenuSize()
        return if typeof(Table.Size) == "function" then Table.Size() else Table.Size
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
        Menu.ZIndex = NestedParent and NestedParent.Menu.ZIndex + 1 or 1

        local TargetParent = if ParentGui == Overlay then Overlay else ParentGui
        Menu.Parent = nil
        Menu.Parent = TargetParent

        PositionMenu()
        local TargetSize = TargetMenuSize()

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if List == 2 then
            Menu.ScrollBarImageTransparency = if IsAnimated then 1 else 0
        end
        if IsAnimated == true then
            local OpenSize = TargetSize
            if Table.AutoSizeY then
                Menu.AutomaticSize = Enum.AutomaticSize.Y
                Menu.Size = TargetSize
                local FullHeight = Menu.AbsoluteSize.Y / Library.DPIScale

                Menu.AutomaticSize = Enum.AutomaticSize.None
                OpenSize = UDim2.new(TargetSize.X.Scale, TargetSize.X.Offset, 0, FullHeight)
            end

            --// Clipped while it unfurls, so the rows are revealed instead of spilling out
            Menu.ClipsDescendants = true

            Menu.Size = UDim2.new(OpenSize.X.Scale, OpenSize.X.Offset, 0, 0)
            Menu.Visible = true

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = OpenSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function()
                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    Menu.ClipsDescendants = Table.DefaultClipsDescendants
                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                    Menu.Size = TargetMenuSize()
                    if List == 2 and Table.Active then
                        Menu.ScrollBarImageTransparency = 0
                    end
                end
            end)

            Tween:Play()
        else
            if Table.AutoSizeY then
                Menu.AutomaticSize = Enum.AutomaticSize.Y
            end
            Menu.ClipsDescendants = Table.DefaultClipsDescendants
            Menu.Size = TargetSize
            Menu.Visible = true
        end

        Table.SizeSignal = Holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            PositionMenu()
            if not Table.OpenCloseTween then
                Menu.Size = TargetMenuSize()
            end
        end)
        Table.Signal = Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            PositionMenu()

            local HolderAllowed = Table.ParentMenu ~= nil or Library:IsInsideFrame(Library.WindowContainer, Holder)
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
        if CurrentMenu ~= Table then
            return
        end

        if Table.SizeSignal then
            Table.SizeSignal:Disconnect()
            Table.SizeSignal = nil
        end
        if Table.Signal then
            Table.Signal:Disconnect()
            Table.Signal = nil
        end

        Table.Active = false
        if List == 2 then
            Menu.ScrollBarImageTransparency = 1
        end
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

            Menu.ClipsDescendants = true

            local CurrentSize = Menu.Size
            local CollapsedSize = UDim2.new(CurrentSize.X.Scale, CurrentSize.X.Offset, 0, 0)

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = CollapsedSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function()
                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    Menu.Visible = false
                    Menu.ClipsDescendants = Table.DefaultClipsDescendants
                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end)

            Tween:Play()
        else
            Menu.ClipsDescendants = Table.DefaultClipsDescendants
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

    function Table:SetPosition(NewOffset)
        Table.Offset = NewOffset
        if Table.Active then
            PositionMenu()
        end
    end

    function Table:SetSize(Size)
        Table.Size = Size
        if typeof(Size) ~= "function" or Table.Active then
            Menu.Size = TargetMenuSize()
        end
        if Table.Active then
            PositionMenu()
        end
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

        local ScaleIndex = table.find(Library.Scales, MenuScale)
        if ScaleIndex then
            table.remove(Library.Scales, ScaleIndex)
        end
        if Corner then
            local Corners = if SpecificCornersOnly then Library.SpecificCorners else Library.Corners
            local CornerIndex = table.find(Corners, Corner)
            if CornerIndex then
                table.remove(Corners, CornerIndex)
            end
        end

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
    Parent = ScreenGui,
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
    Parent = TooltipLabel,
})
table.insert(
    Library.Corners,
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
        Parent = TooltipLabel,
    })
)

local TooltipMeasureId = 0
local LastTooltipText = ""
local LastTooltipMaxWidth = 0

local function UpdateTooltipSize(Force: boolean?)
    if Library.Unloaded or not TooltipLabel.Visible then
        return
    end

    local MaxWidth = math.max(
        40,
        (workspace.CurrentCamera.ViewportSize.X - TooltipLabel.AbsolutePosition.X - 8) / Library.DPIScale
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

TooltipLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
    UpdateTooltipSize(false)
end)

local CurrentHoverInstance
function Library:AddTooltip(InfoStr: string, DisabledInfoStr: string, HoverInstance: GuiObject)
    local TooltipTable = {
        Disabled = false,
        Hovering = false,
        Signals = {},
    }

    local function DoHover()
        if
            CurrentHoverInstance == HoverInstance
            or Library.ActiveDialog
            or (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
        then
            return
        end
        CurrentHoverInstance = HoverInstance

        local HolderGui = HoverInstance:FindFirstAncestorOfClass("ScreenGui")
        if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
            TooltipLabel.Parent = HolderGui
        else
            TooltipLabel.Parent = ScreenGui
        end

        local function CursorAnchor()
            return Vector2.new(Mouse.X + 14, Mouse.Y + 12)
        end

        --// Fade in from slightly below the cursor, then trail it with a little easing
        local Current = CursorAnchor() + Vector2.new(0, 4)
        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        TooltipLabel.Position = UDim2.fromOffset(Current.X, Current.Y)
        TooltipLabel.BackgroundTransparency = 1
        TooltipLabel.TextTransparency = 1
        TooltipStroke.Transparency = 1
        TooltipLabel.Visible = true
        UpdateTooltipSize(true)

        TweenService:Create(TooltipLabel, Library.HoverTweenInfo, {
            BackgroundTransparency = 0,
            TextTransparency = 0,
        }):Play()
        TweenService:Create(TooltipStroke, Library.HoverTweenInfo, {
            Transparency = 0,
        }):Play()

        while
            (Library.Toggled or Library.ActiveLoading)
            and not Library.ActiveDialog
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
        do
            local DeltaTime = RunService.RenderStepped:Wait()
            Current = Current:Lerp(CursorAnchor(), math.clamp(DeltaTime * 22, 0, 1))
            TooltipLabel.Position = UDim2.fromOffset(Current.X, Current.Y)
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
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
            if TooltipLabel then
                TooltipLabel.Visible = false
            end

            CurrentHoverInstance = nil
        end
    end

    table.insert(Tooltips, TooltipLabel)
    return TooltipTable
end

--// Hint: a small (i) badge drawn right after a label's text; hovering it shows the text as a tooltip.
--// Parented beside the label (not inside it) so label list layouts, e.g. toggle addons, are untouched.
function Library:AddHint(Label: TextLabel, Text: string)
    local InfoIcon = Library:GetIcon("info")
    local Badge = New("TextButton", {
        AnchorPoint = Vector2.new(0, 0.5),
        AutoButtonColor = false,
        BackgroundColor3 = "FontColor",
        BackgroundTransparency = if InfoIcon then 1 else 0.88,
        FontFace = "FontBold",
        Size = UDim2.fromOffset(14, 14),
        Text = if InfoIcon then "" else "i",
        TextColor3 = "FontColor",
        TextSize = 10,
        TextTransparency = 0.4,
        ZIndex = Label.ZIndex + 1,
        Parent = Label.Parent,
    })
    New("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = Badge,
    })

    --// Prefer the lucide info glyph; the soft filled circle is only a fallback when icons are unavailable
    local Glyph = if InfoIcon
        then Library:CreateIcon(InfoIcon, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(13, 13),
            ZIndex = Badge.ZIndex,
            Parent = Badge,
        })
        else nil

    local function SetHover(Hovering: boolean)
        if Glyph then
            TweenService:Create(Glyph, Library.HoverTweenInfo, { ImageTransparency = if Hovering then 0 else 0.5 }):Play()
        else
            TweenService:Create(Badge, Library.HoverTweenInfo, {
                TextTransparency = if Hovering then 0 else 0.4,
                BackgroundTransparency = if Hovering then 0.8 else 0.88,
            }):Play()
        end
    end

    local Hint = {
        Text = Text,
        Badge = Badge,
        Connections = {},
    }

    local function Reposition()
        local TextWidth = math.min(Label.TextBounds.X, Label.AbsoluteSize.X)
        Badge.Position = Label.Position
            + UDim2.new(0, TextWidth + 4, Label.Size.Y.Scale * 0.5, Label.Size.Y.Offset * 0.5)
        Badge.Visible = Label.Visible and Label.Text ~= ""
    end

    table.insert(Hint.Connections, Label:GetPropertyChangedSignal("TextBounds"):Connect(Reposition))
    table.insert(Hint.Connections, Label:GetPropertyChangedSignal("AbsoluteSize"):Connect(Reposition))
    table.insert(Hint.Connections, Label:GetPropertyChangedSignal("Visible"):Connect(Reposition))
    table.insert(Hint.Connections, Badge.MouseEnter:Connect(function()
        SetHover(true)
    end))
    table.insert(Hint.Connections, Badge.MouseLeave:Connect(function()
        SetHover(false)
    end))
    Reposition()

    local TooltipTable = Library:AddTooltip(Text, nil :: any, Badge)

    function Hint:SetText(NewText: string?)
        TooltipTable:Destroy()
        Hint.Text = NewText
        if typeof(NewText) ~= "string" or NewText == "" then
            Badge.Visible = false
            return
        end
        TooltipTable = Library:AddTooltip(NewText, nil :: any, Badge)
        Reposition()
    end

    function Hint:Destroy()
        TooltipTable:Destroy()
        for _, Connection in Hint.Connections do
            Connection:Disconnect()
        end
        Badge:Destroy()
    end

    return Hint
end

function Library:OnUnload(Callback)
    table.insert(Library.UnloadSignals, Callback)
end

-- Standalone HUD. Game adapters supply the layout once and push only changed rows.
function Library:CreateStatusWindow(Info)
    Info = Info or {}
    local Panel = { Destroyed = false, Collapsed = Info.Collapsed == true }
    local Updates, Tweens = {}, {}
    local Sections = Info.Sections or {}
    local Seen = {}
    for _, Section in Sections do
        for _, Row in Section.Rows do
            if Row.Id then
                assert(not Seen[Row.Id], "Duplicate status row: " .. Row.Id)
                Seen[Row.Id] = true
            end
        end
    end

    local function Frame(Parent, X, Y, Width, Height, Color, Radius)
        local Box = New("Frame", {
            BackgroundTransparency = if Color then 0 else 1,
            BackgroundColor3 = Color or "MainColor",
            Position = UDim2.fromOffset(X, Y),
            Size = UDim2.new(if Width <= 0 then 1 else 0, Width, 0, Height),
            Parent = Parent,
        })
        if Radius then New("UICorner", { CornerRadius = UDim.new(0, Radius), Parent = Box }) end
        return Box
    end

    local function Label(Parent, Text, X, Y, Size, Bold, Right)
        return New("TextLabel", {
            BackgroundTransparency = 1, RichText = false,
            Text = tostring(Text or ""), TextSize = Size,
            FontFace = if Bold then "FontBold" else "FontMedium",
            TextColor3 = if Bold then "FontColor" else "MutedFontColor",
            TextXAlignment = if Right then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.fromOffset(X, Y), Size = UDim2.new(1, -X, 0, 18),
            Parent = Parent,
        })
    end

    local function Icon(Parent, Asset, X, Y, Size, Color)
        return Library:CreateIcon(Library:GetCustomIcon(Asset), {
            Position = UDim2.fromOffset(X, Y), Size = UDim2.fromOffset(Size, Size),
            ImageColor3 = Color or "WhiteColor", Parent = Parent,
        })
    end

    local Root = Frame(ScreenGui, 12, 16, 280, 52, "BackgroundColor", 12)
    Root.Name = "LiveStatusWindow"
    Root.Position = Info.Position or Root.Position
    Root.ZIndex = 25
    Root.Visible = Info.Visible ~= false
    New("UIStroke", { Color = "OutlineColor", Parent = Root })
    local Scale = New("UIScale", { Scale = Library.DPIScale, Parent = Root })
    table.insert(Library.Scales, Scale)
    local Header = Frame(Root, 0, 0, -40, 52)
    Library:MakeDraggable(Root, Header, true)
    Icon(Header, Info.Icon or "activity", 13, 16, 20, "AccentColor")
    local Title = Label(Header, Info.Title or "Live Status", 42, 8, 14, true)
    local Subtitle = Label(Header, Info.Subtitle, 42, 26, 11, false)
    function Panel:SetSubtitle(Text)
        if self.Destroyed then return end
        Subtitle.Text = Text or ""
        Title.Position = UDim2.fromOffset(42, if Subtitle.Text == "" then 17 else 8)
    end
    Panel:SetSubtitle(Info.Subtitle)
    local Fold = New("TextButton", {
        BackgroundTransparency = 1, Text = "", Size = UDim2.fromOffset(40, 52),
        Position = UDim2.new(1, -40, 0, 0), Parent = Root,
    })
    local Chevron = Icon(Fold, "chevron-down", 11, 18, 16, "MutedFontColor")
    local Body = New("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = "OutlineColor", ScrollingDirection = Enum.ScrollingDirection.Y,
        Position = UDim2.fromOffset(0, 52), Parent = Root,
    })

    local Cards = {}
    local LayoutDirty = false
    local function MakeRow(Card, Row)
        local Kind = Row.Type or "Stat"
        local Height = if Kind == "Profile" then 54 elseif Kind == "Bar" then 36 elseif Kind == "Icons" then 38 else 21
        local Line = Frame(Card, 10, 0, -20, Height)
        local State = table.clone(Row)
        local Render
        if Kind == "Profile" then
            local Tile = Frame(Line, 0, 2, 46, 46, "BackgroundColor", 8)
            local Portrait = Icon(Tile, State.Image or "user", 3, 3, 40)
            New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = Portrait })
            local Name = Label(Line, "", 56, 5, 14, true)
            local Detail = Label(Line, "", 56, 25, 12, false)
            Render = function(Patch)
                Name.Text = State.Label or ""
                Detail.Text = tostring(State.Value or "")
                FillInstance({ TextColor3 = State.Color or "MutedFontColor" }, Detail)
                if Patch.Image then Library:ApplyIcon(Portrait, Library:GetCustomIcon(Patch.Image)) end
            end
        elseif Kind == "SideBySide" then
            local Left = Label(Line, "", 0, 0, 12, true)
            local Right = Label(Line, "", 0, 0, 12, true, true)
            Left.Size = UDim2.new(0.5, -4, 0, 18)
            Right.Position = UDim2.new(0.5, 4, 0, 0)
            Right.Size = Left.Size
            Render = function(Patch, Instant)
                Left.Text = tostring(State.Left or "")
                Right.Text = tostring(State.Right or "")
                if Instant or Patch.LeftColor or Patch.Color then
                    FillInstance({ TextColor3 = State.LeftColor or State.Color or "FontColor" }, Left)
                end
                if Instant or Patch.RightColor or Patch.Color then
                    FillInstance({ TextColor3 = State.RightColor or State.Color or "FontColor" }, Right)
                end
            end
        elseif Kind == "Icons" then
            local Slots = {}
            Render = function()
                local Icons = State.Icons or {}
                if Line.Visible ~= (#Icons > 0) then
                    Line.Visible = #Icons > 0
                    LayoutDirty = true
                end
                for Index, Asset in Icons do
                    local Slot = Slots[Index]
                    if not Slot then
                        Slot = Icon(Line, Asset, 0, 4, 28)
                        Slots[Index] = Slot
                    else
                        Library:ApplyIcon(Slot, Library:GetCustomIcon(Asset))
                    end
                    Slot.Visible = true
                    Slot.Position = UDim2.new((Index - 1) / #Icons, 0, 0, 4)
                    Slot.Size = UDim2.new(1 / #Icons, -4, 0, 28)
                end
                for Index = #Icons + 1, #Slots do Slots[Index].Visible = false end
            end
        else
            local Bar = Kind == "Bar"
            local Caption = Label(Line, State.Label, 0, 0, 12, false)
            local Value = Label(Line, "", 0, 0, 12, true, true)
            local Split = if Bar then 0.37 else 0.46
            Caption.Size = UDim2.new(Split, -4, 0, 18)
            Value.Position = UDim2.fromScale(Split, 0)
            Value.Size = UDim2.new(1 - Split, 0, 0, 18)
            local Fill
            if Bar then
                local Track = Frame(Line, 0, 23, 0, 5, "OutlineColor", 3)
                Fill = Frame(Track, 0, 0, 0, 5, State.Color or "AccentColor", 3)
            end
            Render = function(Patch, Instant)
                Caption.Text = State.Label or ""
                if not Fill then
                    Value.Text = tostring(State.Value or "")
                    if Instant or Patch.Color then FillInstance({ TextColor3 = State.Color or "FontColor" }, Value) end
                    return
                end
                local Current, Max = tonumber(State.Value) or 0, tonumber(State.Max) or 0
                local Fraction = if Max > 0 then math.clamp(Current / Max, 0, 1) else 0
                Value.Text = string.format("%g / %g   %d%%", Current, Max, math.round(Fraction * 100))
                if Instant or Patch.Color then
                    FillInstance({ TextColor3 = State.Color or "AccentColor" }, Value)
                    FillInstance({ BackgroundColor3 = State.Color or "AccentColor" }, Fill)
                end
                local Size = UDim2.fromScale(Fraction, 1)
                StopTween(Tweens[Fill], true)
                Tweens[Fill] = nil
                if Fill.Size == Size or Instant or Panel.Collapsed or not Root.Visible then
                    Fill.Size = Size
                else
                    local Tween = TweenService:Create(Fill, Library.TweenInfo, { Size = Size })
                    Tweens[Fill] = Tween
                    Tween:Play()
                end
            end
        end
        Render({}, true)
        if Row.Id then
            Updates[Row.Id] = function(Change)
                local Patch = if typeof(Change) == "table" then Change else { Value = Change }
                for Key, Value in Patch do State[Key] = Value end
                Render(Patch, false)
            end
        end
        return { Line = Line, Height = Height }
    end

    for _, Section in Sections do
        local Card = Frame(Body, 7, 0, -14, 0, "MainColor", 8)
        local Y = 8
        if Section.Title then
            if Section.Icon then Icon(Card, Section.Icon, 10, 10, 15, "MutedFontColor") end
            Label(Card, Section.Title, if Section.Icon then 32 else 10, 8, 12, true)
            Y = 34
        end
        local Rows = {}
        for _, Row in Section.Rows do table.insert(Rows, MakeRow(Card, Row)) end
        table.insert(Cards, { Frame = Card, Start = Y, Rows = Rows })
    end

    local function Resize()
        LayoutDirty = false
        local ContentHeight = 0
        for _, Card in Cards do
            local Y = Card.Start
            for _, Row in Card.Rows do
                if Row.Line.Visible then
                    Row.Line.Position = UDim2.fromOffset(10, Y)
                    Y += Row.Height
                end
            end
            Card.Frame.Position = UDim2.fromOffset(7, ContentHeight)
            Card.Frame.Size = UDim2.new(1, -14, 0, Y + 6)
            ContentHeight += Y + 13
        end
        Body.CanvasSize = UDim2.fromOffset(0, ContentHeight)
        local View = ScreenGui.AbsoluteSize / Scale.Scale
        local Width = math.min(math.max(Info.Width or 280, 200), math.max(1, View.X - 24))
        local Height = math.min(ContentHeight, math.max(0, (Info.MaxHeight or 640) - 52), math.max(0, View.Y - 84))
        Root.Size = UDim2.fromOffset(Width, 52 + (if Panel.Collapsed then 0 else Height))
        Body.Size = UDim2.new(1, 0, 0, Height)
        Body.Visible = not Panel.Collapsed
        Chevron.Rotation = if Panel.Collapsed then 0 else 180
    end
    local ViewSignal = ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(Resize)
    Scale:GetPropertyChangedSignal("Scale"):Connect(Resize)
    Resize()

    function Panel:SetCollapsed(Collapsed)
        if self.Destroyed then return end
        self.Collapsed = Collapsed
        Resize()
    end
    Fold.Activated:Connect(function() Panel:SetCollapsed(not Panel.Collapsed) end)
    function Panel:SetVisible(Visible)
        if not self.Destroyed then Root.Visible = Visible end
    end
    function Panel:Update(Changes)
        if self.Destroyed then return end
        for Id, Change in Changes do
            if Updates[Id] then Updates[Id](Change) end
        end
        if LayoutDirty then Resize() end
    end
    local function OnUnload() Panel:Destroy() end
    function Panel:Destroy()
        if self.Destroyed then return end
        self.Destroyed = true
        ViewSignal:Disconnect()
        for _, Tween in Tweens do StopTween(Tween, true) end
        table.clear(Tweens)
        table.clear(Updates)
        local Index = table.find(Library.Scales, Scale)
        if Index then table.remove(Library.Scales, Index) end
        local Hook = table.find(Library.UnloadSignals, OnUnload)
        if Hook then table.remove(Library.UnloadSignals, Hook) end
        Root:Destroy()
    end
    Library:OnUnload(OnUnload)
    return Panel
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
            BackgroundColor3 = "MainColor",
            FontFace = "FontMedium",
            Size = UDim2.fromOffset(18, 18),
            Text = (IsForButton and SlideOverflow) and "" or KeyPicker.Value,
            TextSize = 12,
            TextTransparency = 0.35,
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
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = Picker,
            })
        end

        local PickerStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Picker,
        })

        local PickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Picker,
        }); table.insert(Library.SpecificCorners, PickerCorner)

        local KeyLabel = SlidingLabel or Picker
        local PickerHoverTween, KeyFade, PendingKeyText
        local RestTransparency = 0.4
        local DisplayVersion = 0

        local function CancelKeyFade()
            local Previous = KeyFade
            PendingKeyText = nil
            KeyFade = nil
            StopTween(Previous, true)
        end

        local function ApplyPickerTextTransparency(Transparency: number)
            RestTransparency = Transparency
            StopTween(PickerHoverTween, true)
            PickerHoverTween = nil
            if not KeyFade then
                KeyLabel.TextTransparency = Transparency
            end
        end

        local function ShowKeyText(Text, Immediate)
            local Animated = not Immediate and not ParentObj.Disabled and Library.Animations and Library.Animations.KeyPicker
            if Animated and PendingKeyText == Text then return end
            CancelKeyFade()
            StopTween(PickerHoverTween, true)
            PickerHoverTween = nil
            if not Animated or KeyLabel.Text == Text then
                KeyLabel.Text = Text
                KeyLabel.TextTransparency = RestTransparency
                return
            end

            local FadeOut = TweenService:Create(KeyLabel, Library.KeyPickerTransitionInfo, { TextTransparency = 1 })
            PendingKeyText = Text
            KeyFade = FadeOut
            FadeOut.Completed:Once(function(State)
                if KeyFade ~= FadeOut then return end
                if Library.Unloaded or State ~= Enum.PlaybackState.Completed then
                    KeyFade, PendingKeyText = nil, nil
                    return
                end
                KeyLabel.Text = Text
                local FadeIn = TweenService:Create(KeyLabel, Library.KeyPickerTransitionInfo, {
                    TextTransparency = RestTransparency,
                })
                KeyFade = FadeIn
                FadeIn.Completed:Once(function()
                    if KeyFade == FadeIn then
                        KeyFade, PendingKeyText = nil, nil
                        KeyLabel.TextTransparency = RestTransparency
                    end
                end)
                FadeIn:Play()
            end)
            FadeOut:Play()
        end

        local function TweenPickerTextTransparency(Transparency: number)
            RestTransparency = Transparency
            if not KeyFade then
                StopTween(PickerHoverTween, true)
                PickerHoverTween = TweenService:Create(KeyLabel, Library.HoverTweenInfo, {
                    TextTransparency = Transparency,
                })
                PickerHoverTween:Play()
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
        local function EnsureModeMenu()
            if MenuTable then return MenuTable end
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
                    Button.BackgroundTransparency = 0
                    Button.TextTransparency = 0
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

            return MenuTable
        end
        BindLazyMenu(KeyPicker, "Menu", EnsureModeMenu)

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

            DisplayVersion += 1
            local Version = DisplayVersion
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

                if Version ~= DisplayVersion or KeyPicker.Destroyed then return end
                ShowKeyText(DisplayText, PickerText ~= nil)
                LastDisplayText = DisplayText

                if Picking then
                    Picker.Size = UDim2.new(1, 0, 1, 0)
                    RunService.RenderStepped:Wait()
                    if Version ~= DisplayVersion or KeyPicker.Destroyed then return end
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
                if Version ~= DisplayVersion or KeyPicker.Destroyed then return end
                ShowKeyText(DisplayText, PickerText ~= nil)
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
                if MenuTable and MenuTable.Active then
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
            elseif not MenuTable and Mode and table.find(Info.Modes, Mode) then
                KeyPicker.Mode = Mode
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
                DisplayVersion += 1
                ShowKeyText("...", true)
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
                if UserInputService:GetFocusedTextBox() ~= nil then
                    SetPickingState(false)
                    return
                end

                if IsValidInput(InputObj) then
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
                    if IsValidInput(InputObj) then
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
                until Released or NextInput or UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded

                if BeganConn then BeganConn:Disconnect() end
                if EndedConn then EndedConn:Disconnect() end

                if UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded then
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
            until not IsInputDown(CurrentInput) or UserInputService:GetFocusedTextBox()

            SetPickingState(false)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            EnsureModeMenu():Toggle()
        end))

        table.insert(KeyPicker.Connections, UserInputService.InputBegan:Connect(function(Input: InputObject)
            if Library.Unloaded then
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
                if KeyPicker.Mode == "Toggle" then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Hold" then
                    InputChanged = Input.Changed:Connect(function()
                        if KeyPicker:GetState() then
                            return
                        end

                        KeyPicker:Update()
                        if InputChanged and InputChanged.Connected then
                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end

                KeyPicker:Update()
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
            CancelKeyFade()
            StopTween(PickerHoverTween, true)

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
            Size = UDim2.fromOffset(21, 21),
            Text = "",
            Parent = ToggleLabel,
        })

        local HolderStroke = New("UIStroke", {
            Color = Library:GetDarkerColor(ColorPicker.Value),
            Parent = Holder,
        })

        local ColorPickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Holder,
        }); table.insert(Library.SpecificCorners, ColorPickerCorner)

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
            end, false, "no_top_left", "ColorPicker")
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
            ClipsDescendants = true,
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

                local MaxWidth = (ViewportSize.X - ColorMenu.Menu.AbsolutePosition.X - ScreenMargin) / Library.DPIScale
                local MaxHeight = (ViewportSize.Y - ColorMenu.Menu.AbsolutePosition.Y - ScreenMargin) / Library.DPIScale - FixedVerticalOverhead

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
                AnchorPoint = Vector2.new(1, 1),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -Library.CornerRadius / 4, 1, -1),
                Size = if Library.IsMobile then UDim2.fromScale(1, 1) else UDim2.fromScale(0.8, 0.8),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = FooterBackground,
            })
            Library:CreateIcon(ResizeIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.new(1, -2, 1, -2),
                Size = UDim2.fromOffset(14, 14),
                Parent = ResizeGrabber,
            })

            table.insert(ColorPicker.Connections, ResizeGrabber.InputBegan:Connect(function(Input: InputObject)
                if not IsDragInput(Input) then return end
                Library.CantDragForced = true
                local StartMouse = Vector2.new(Mouse.X, Mouse.Y)
                local StartWidth = ColorPicker.MapWidth
                local StartHeight = ColorPicker.MapHeight

                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Delta = (Vector2.new(Mouse.X, Mouse.Y) - StartMouse) / Library.DPIScale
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
        local function EnsureContextMenu()
            if ContextMenu then return ContextMenu end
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

            return ContextMenu
        end
        BindLazyMenu(ColorPicker, "ContextMenu", EnsureContextMenu)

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

                if ContextMenu and ContextMenu.Active then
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
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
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

            EnsureContextMenu():Toggle()
        end))

        table.insert(ColorPicker.Connections, SatVipMap.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local MinX = SatVipMap.AbsolutePosition.X
                local MaxX = MinX + SatVipMap.AbsoluteSize.X
                local LocationX = math.clamp(Mouse.X, MinX, MaxX)

                local MinY = SatVipMap.AbsolutePosition.Y
                local MaxY = MinY + SatVipMap.AbsoluteSize.Y
                local LocationY = math.clamp(Mouse.Y, MinY, MaxY)

                local OldSat = ColorPicker.Sat
                local OldVib = ColorPicker.Vib
                ColorPicker.Sat = (LocationX - MinX) / (MaxX - MinX)
                ColorPicker.Vib = 1 - ((LocationY - MinY) / (MaxY - MinY))

                if ColorPicker.Sat ~= OldSat or ColorPicker.Vib ~= OldVib then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        table.insert(ColorPicker.Connections, HueSelector.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local Min = HueSelector.AbsolutePosition.Y
                local Max = Min + HueSelector.AbsoluteSize.Y
                local Location = math.clamp(Mouse.Y, Min, Max)

                local OldHue = ColorPicker.Hue
                ColorPicker.Hue = (Location - Min) / (Max - Min)

                if ColorPicker.Hue ~= OldHue then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        if TransparencySelector then
            table.insert(ColorPicker.Connections, TransparencySelector.InputBegan:Connect(function(Input: InputObject)
                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Min = TransparencySelector.AbsolutePosition.Y
                    local Max = TransparencySelector.AbsolutePosition.Y + TransparencySelector.AbsoluteSize.Y
                    local Location = math.clamp(Mouse.Y, Min, Max)

                    local OldTransparency = ColorPicker.Transparency
                    ColorPicker.Transparency = (Location - Min) / (Max - Min)

                    if ColorPicker.Transparency ~= OldTransparency then
                        ColorPicker:Update()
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
                ColorPicker:SetHSVFromRGB(Color3.fromRGB(R, G, B))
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
        local IsBare = not (IsForButton or IsForContainer) --// toggles and labels get just the icon, no box

        local Gear = New("TextButton", {
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = IsBare and 1 or 0,
            Size = UDim2.fromOffset(18, 18),
            Text = "",
        })

        if not IsBare then
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Gear,
            })
        end

        local GearCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Gear,
        }); table.insert(Library.SpecificCorners, GearCorner)

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 3),
            PaddingRight = UDim.new(0, 3),
            PaddingTop = UDim.new(0, 3),
            Parent = Gear,
        })

        local Icon = Library:CreateIcon(Library:GetIcon("settings-2") or SettingsIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Size = UDim2.fromScale(1, 1),
            Parent = Gear,
        })

        if IsForButton then
            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.None,
                Parent = Gear,
            })

            Gear.LayoutOrder = ParentObj.Base.LayoutOrder + 1
            Gear.Size = UDim2.new(0, 21, 1, 0)
            Gear.Parent = ParentObj.Base.Parent
        elseif IsForContainer then
            local Height = ParentContainer.Size.Y.Offset
            ParentContainer.Size = UDim2.new(1, -(Height + 6), 0, Height)

            Gear.AnchorPoint = Vector2.new(1, 1)
            Gear.Position = UDim2.fromScale(1, 1)
            Gear.Size = UDim2.fromOffset(Height, Height)
            Gear.Parent = ParentObj.Holder
        else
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
            if IsBare then
                --// Right edges line up, so the panel stays over its own groupbox
                return { Gear.AbsoluteSize.X - GetMenuSize().X.Offset * Library.DPIScale, Gear.AbsoluteSize.Y + 4 }
            end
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
                MenuCorner.TopLeftRadius = if IsBare then Half else Zero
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

            if ParentContainer and ParentContainer.Parent then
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

            if ParentObj.Settings == Settings then
                ParentObj.Settings = nil
            end
        end

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, Settings)
        ParentObj.Settings = Settings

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

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 6 + MarginTop + MarginBottom),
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

        if Text then
            local TextLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Text = Text,
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = InnerHolder,
            })

            local X, _ = Library:GetTextBounds(Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X / Library.DPIScale)
            local SizeX = X // 2 + 10

            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "InlineColor",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 1),
                Parent = InnerHolder,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "InlineColor",
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 1),
                Parent = InnerHolder,
            })
        else
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "InlineColor",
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
            Data.Size = Params.Size or 14
            Data.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
            Data.Idx = typeof(Second) == "table" and First or nil
        else
            Data.Text = First or ""
            Data.DoesWrap = Second or false
            Data.Size = 14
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
            TextXAlignment = Enum.TextXAlignment.Left,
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
            Label.Text = Text
            TextLabel.Text = Text

            Label:Display()
            Groupbox:Resize()
        end

        if Label.DoesWrap then
            Label:Display()

            local Last = TextLabel.AbsoluteSize
            table.insert(Label.Connections, TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if TextLabel.AbsoluteSize == Last then
                    return
                end

                Label:Display()
                Last = TextLabel.AbsoluteSize

                Groupbox:Resize()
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
                Info.Idx = typeof(Second) == "table" and First or nil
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
            Size = UDim2.new(1, 0, 0, 24),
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
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Content,
                })

                Button.IconImage.Visible = true
                SetIconProperties(Button.IconImage, {
                    ImageColor3 = if Button.Risky then "RedColor" elseif ParsedIcon.Custom then "WhiteColor" else "FontColor",
                    ImageTransparency = Button.Disabled and 0.8 or 0.4,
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

            local Stroke = New("UIStroke", {
                Color = "OutlineColor",
                Transparency = Button.Disabled and 0.5 or 0,
                Parent = Base,
            })

            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Base,
                })
            )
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
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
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
                TextSize = 13,
                TextTransparency = Button.Disabled and 0.8 or 0.15,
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
                    TextTransparency = Hovered and 0 or 0.15,
                })
                Button.Tween:Play()

                TweenService:Create(Button.Base, Library.HoverTweenInfo, {
                    BackgroundColor3 = Hovered and GetSchemeValue("HoverColor") or Library.Scheme.MainColor,
                }):Play()
                TweenService:Create(Button.Stroke, Library.HoverTweenInfo, {
                    Color = Hovered and Library:GetLighterColor(Library.Scheme.OutlineColor) or Library.Scheme.OutlineColor,
                }):Play()

                if Button.IconImage and Button.IconImage.Visible then
                    TweenService:Create(Button.IconImage, Library.HoverTweenInfo, {
                        ImageTransparency = Hovered and 0 or 0.4,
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
                SubButton.Label.TextTransparency = SubButton.Disabled and 0.8 or 0.4
                SubButton.Stroke.Transparency = SubButton.Disabled and 0.5 or 0

                if SubButton.IconImage and SubButton.IconImage.Visible then
                    SetIconProperties(SubButton.IconImage, { ImageTransparency = SubButton.Disabled and 0.8 or 0.4 })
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
            Button.Label.TextTransparency = Button.Disabled and 0.8 or 0.4
            Button.Stroke.Transparency = Button.Disabled and 0.5 or 0

            if Button.IconImage and Button.IconImage.Visible then
                SetIconProperties(Button.IconImage, { ImageTransparency = Button.Disabled and 0.8 or 0.4 })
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

    function Funcs:AddCheckbox(Idx, Info)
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

            Variant = "Checkbox",
            Type = "Toggle",

            Parent = Groupbox,
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(22, 0),
            Size = UDim2.new(1, -22, 1, 0),
            Text = Toggle.Text,
            TextSize = 13,
            TextTransparency = 0.45,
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
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = "ToggleOffColor",
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.fromOffset(14, 14),
            Parent = Button,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Checkbox,
            })
        )
        local CheckboxScale = New("UIScale", {
            Parent = Checkbox,
        })

        local CheckboxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Checkbox,
        })

        --// No tick: the box itself fills with the accent, with a soft top-to-bottom sheen
        New("UIGradient", {
            Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(196, 196, 200)),
            Rotation = 90,
            Parent = Checkbox,
        })

        local Interaction = BindInteraction(Button, {
            Scale = CheckboxScale,
            PressScale = 0.86,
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

            local Fill = Toggle.Value and "AccentColor" or "ToggleOffColor"
            local Edge = Toggle.Value and "AccentColor" or "OutlineColor"
            Library.Registry[Checkbox].BackgroundColor3 = Fill
            Library.Registry[CheckboxStroke].Color = Edge

            if Toggle.Disabled then
                Label.TextTransparency = 0.8

                Checkbox.BackgroundColor3 = GetSchemeValue(Fill)
                Checkbox.BackgroundTransparency = 0.6
                CheckboxStroke.Color = GetSchemeValue(Edge)
                CheckboxStroke.Transparency = 0.6

                return
            end

            local Hovering = Interaction.IsHovering()

            TweenService:Create(Label, Library.HoverTweenInfo, {
                TextTransparency = if Toggle.Value then 0 elseif Hovering then 0.2 else 0.45,
            }):Play()
            TweenService:Create(Checkbox, Library.HoverTweenInfo, {
                BackgroundColor3 = GetSchemeValue(Fill),
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(CheckboxStroke, Library.HoverTweenInfo, {
                Color = if not Toggle.Value and Hovering then Library:GetLighterColor(Library.Scheme.OutlineColor) else GetSchemeValue(Edge),
                Transparency = 0,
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

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if typeof(Info.Hint) == "string" then
            Toggle.Hint = Library:AddHint(Label, Info.Hint)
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

    --// Toggles always render as checkboxes; AddToggle stays as the familiar entry point
    function Funcs:AddToggle(Idx, Info)
        return Funcs.AddCheckbox(self, Idx, Info)
    end

    -- Allow intermediate input such as "-", "1e" and "2.5e-" while typing.
    local function IsNumberPrefix(Text: string)
        return Text ~= "" and tonumber(Text .. "0") ~= nil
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
            Size = UDim2.new(1, 0, 0, 41),
            Visible = Input.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Size = UDim2.new(1, 0, 0, 14),
            Text = Input.Text,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local Box = New("TextBox", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus,
            PlaceholderText = Input.Placeholder,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 23),
            Text = Input.Value,
            TextEditable = not Input.Disabled,
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            Parent = Box,
        })

        local BoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )

        --// Focus glow: the edge eases toward the accent while typing
        local function SetFocusStyle(Focused: boolean)
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = Focused and "AccentColor" or "OutlineColor"
            TweenService:Create(BoxStroke, Library.HoverTweenInfo, {
                Color = Focused and Library.Scheme.AccentColor or Library.Scheme.OutlineColor,
                Transparency = Focused and 0.55 or 0,
            }):Play()
            TweenService:Create(Box, Library.HoverTweenInfo, {
                BackgroundColor3 = Focused and Library:GetBetterColor(Library.Scheme.MainColor, 4) or Library.Scheme.MainColor,
            }):Play()
        end
        table.insert(Input.Connections, Box.Focused:Connect(function()
            SetFocusStyle(true)
        end))
        table.insert(Input.Connections, Box.FocusLost:Connect(function()
            SetFocusStyle(false)
        end))

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Input.Disabled and 0.8 or 0
            Box.TextTransparency = Input.Disabled and 0.8 or 0
            BoxStroke.Transparency = Input.Disabled and 0.5 or 0

            Box.BackgroundColor3 = Input.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Box].BackgroundColor3 = Input.Disabled and "BackgroundColor" or "MainColor"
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
            if not Input.AllowEmpty and Trim(Text) == "" then
                Text = Input.EmptyReset
            end

            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end

            if Input.Numeric then
                if #tostring(Text) > 0 and not tonumber(Text) then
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
                if Input.Numeric and not tonumber(Box.Text) and IsNumberPrefix(Box.Text) then return end

                Input:SetValue(Box.Text)
            end))
        end

        table.insert(Input.Connections, Box.Focused:Connect(function()
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = "AccentColor"
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        table.insert(Input.Connections, Box.FocusLost:Connect(function()
            if Input.Numeric and not Input.Finished and Box.Text ~= Input.Value then
                Box.Text = Input.Value
            end
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = "OutlineColor"
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        if typeof(Info.Hint) == "string" then
            Input.Hint = Library:AddHint(Label, Info.Hint)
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
            Released = Info.Released,

            --// True only while the track is being dragged. A callback that resizes the
            --// UI has to wait for the drag to end, or the track moves under the cursor
            Dragging = false,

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
            Size = UDim2.new(1, 0, 0, Info.Compact and 16 or 12),
            Text = "",
            Parent = Holder,
        })

        local Track = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.new(1, 0, 0, Info.Compact and 16 or 9),
            Parent = Bar,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Track,
        })
        local TrackStroke = New("UIStroke", {
            Color = "OutlineColor",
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

        --// Fill is a glossy pill: a soft top-to-bottom sheen over the accent
        local Fill = New("Frame", {
            BackgroundColor3 = "AccentColor",
            Size = UDim2.fromScale(0.5, 1),
            ZIndex = Bar.ZIndex + 1,
            Parent = Track,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Fill,
        })
        New("UIGradient", {
            --// Gradients multiply the fill colour, so the bottom stop is DarkAccent / Accent per channel
            Color = function()
                local Accent = Library.Scheme.AccentColor
                local Dark = GetSchemeValue("DarkAccentColor")
                local function Ratio(A: number, B: number): number
                    return if A > 0 then math.clamp(B / A, 0, 1) else 1
                end

                return ColorSequence.new(
                    Color3.new(1, 1, 1),
                    Color3.new(Ratio(Accent.R, Dark.R), Ratio(Accent.G, Dark.G), Ratio(Accent.B, Dark.B))
                )
            end,
            Rotation = 90,
            Parent = Fill,
        })

        local FillTween

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SliderLabel.TextTransparency = Slider.Disabled and 0.8 or 0
            end
            DisplayLabel.TextTransparency = Slider.Disabled and 0.8 or 0

            if Info.AllowRightClickInput then
                InputTextBox.TextTransparency = Slider.Disabled and 0.8 or 0
            end
            if MinusButton then
                MinusButton.TextTransparency = Slider.Disabled and 0.8 or 0
                PlusButton.TextTransparency = Slider.Disabled and 0.8 or 0
            end

            TrackStroke.Transparency = Slider.Disabled and 0.6 or 0
            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or Library.Scheme.AccentColor
            Library.Registry[Fill].BackgroundColor3 = Slider.Disabled and "OutlineColor" or "AccentColor"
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
            local X = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)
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

            Slider:SetValue(math.clamp(Slider.Value, Slider.Min, Value))
            Slider.Max = Value
            Slider:Display()
        end

        function Slider:SetMin(Value)
            assert(Value < Slider.Max, "Min value cannot be greater than the current max value.")

            Slider:SetValue(math.clamp(Slider.Value, Value, Slider.Max))
            Slider.Min = Value
            Slider:Display()
        end

        function Slider:RunChanged()
            if Slider.Disabled then
                return
            end

            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)
        end

        --// Fired once the track is let go, for work too heavy to do every frame
        function Slider:RunReleased()
            if Slider.Disabled or Slider.Destroyed then
                return
            end

            Library:SafeCallback(Slider.Released, Slider.Value)
        end

        function Slider:OnReleased(Func)
            Slider.Released = Func
            return Slider
        end

        function Slider:SetValue(Str)
            local Num = tonumber(Str)
            if not Num or Num == Slider.Value then
                return
            end

            Num = math.clamp(Num, Slider.Min, Slider.Max)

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
                if #Text > 0 and not IsNumberPrefix(Text) then
                    InputTextBox.Text = LastValidText
                else
                    if Slider.Rounding == 0 and Text:find("%.") then
                        InputTextBox.Text = LastValidText
                        return
                    end

                    local Decimals = Text:match("%.(%d*)")
                    if Decimals and #Decimals > Slider.Rounding then
                        InputTextBox.Text = LastValidText
                        return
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

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = false
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = false
            end

            Slider.Dragging = true

            while IsDragInput(Input) and not Slider.Destroyed do
                local Location = Mouse.X
                local Scale = math.clamp((Location - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)

                local OldValue = Slider.Value
                Slider.Value = Round(Slider.Min + ((Slider.Max - Slider.Min) * Scale), Slider.Rounding)

                Slider:Display()
                if Slider.Value ~= OldValue then
                    Slider:RunChanged()
                end

                RunService.RenderStepped:Wait()
            end

            Slider.Dragging = false
            Slider:RunReleased()

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = true
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = true
            end
        end))

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        if typeof(Info.Hint) == "string" and SliderLabel then
            Slider.Hint = Library:AddHint(SliderLabel, Info.Hint)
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

    local function StripRichText(Text: string): string
        return (Text:gsub("<[^>]->", ""))
    end

    local function IsDropdownDivider(Value)
        return typeof(Value) == "table" and Value.DropdownDivider == true
    end

    function Library:DropdownDivider(Title: string?)
        return { DropdownDivider = true, Title = Title }
    end

    function Funcs:AddDropdown(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Dropdown)

        local Groupbox = self
        local Container = Groupbox.Container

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
            AutoWidth = Info.AutoWidth == true,
            FormatValue = Info.FormatValue,
            FormatDisplayValue = Info.FormatDisplayValue,
            FormatListValue = Info.FormatListValue,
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
            Size = UDim2.new(1, 0, 0, Dropdown.Text and 41 or 23),
            Visible = Dropdown.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Size = UDim2.new(1, 0, 0, 14),
            RichText = Info.RichText,
            Text = Dropdown.Text,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not not Info.Text,
            ZIndex = 3,
            Parent = Holder,
        })

        local DisplayContainer = New("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 23),
            Text = "",
            TextTransparency = 1,
            ZIndex = 2,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 4),
            Parent = DisplayContainer,
        })

        local DisplayStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = DisplayContainer,
        })

        local DropdownCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = DisplayContainer,
        }); table.insert(Library.SpecificCorners, DropdownCorner)

        local DisplayImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(0, -4, 0.5, 0),
            Size = UDim2.fromOffset(16, 16),
            ImageTransparency = 1,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local DisplayButton = New("TextButton", {
            Active = not Dropdown.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -18, 1, 0),
            RichText = Info.RichText,
            Text = "---",
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local ArrowImage = Library:CreateIcon(ArrowIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.new(1, -2, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            Parent = DisplayContainer,
        })
        if ArrowIcon then
            Library:ApplyLucideIcon(ArrowImage, ArrowIcon, 180)
        end

        --// Field hover: the edge lifts so the whole field reads as clickable
        local DropdownOpen = false
        local function SetFieldHover(Hovered: boolean)
            if Dropdown.Disabled or DropdownOpen then
                return
            end
            TweenService:Create(DisplayStroke, Library.HoverTweenInfo, {
                Color = Hovered and Library:GetLighterColor(Library.Scheme.OutlineColor) or Library.Scheme.OutlineColor,
            }):Play()
            TweenService:Create(ArrowImage, Library.HoverTweenInfo, {
                ImageTransparency = Hovered and 0.2 or 0.5,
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
                Position = UDim2.fromOffset(-8, 0),
                Size = UDim2.new(1, 6, 1, 0),
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = DisplayButton,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                Parent = SearchBox,
            })

            table.insert(Dropdown.Connections, SearchBox.Focused:Connect(function()
                Library.Registry[DisplayStroke].Color = "AccentColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(Dropdown.Connections, SearchBox.FocusLost:Connect(function()
                Library.Registry[DisplayStroke].Color = "OutlineColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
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

        local MenuTable
        local ItemHeight = 22
        --// Multi dropdowns reserve the top row of the list for Select All / Deselect
        local HeaderHeight = Info.Multi and ItemHeight or 0
        local PoolSize = math.max(1, Info.MaxVisibleDropdownItems + 2)
        local Pool = {}
        local FilteredEntries = {}
        local ContentWidth = 0
        local WidthCache = {}
        local BuildVersion = 0

        function Dropdown:RecalculateListSize(Count)
            if not MenuTable then return end
            local ItemCount = Count or #FilteredEntries
            local Y = math.clamp(ItemCount * ItemHeight, 0, Info.MaxVisibleDropdownItems * ItemHeight) + HeaderHeight

            MenuTable.Menu.ScrollBarThickness = if ItemCount > Info.MaxVisibleDropdownItems then 2 else 0
            MenuTable.Menu.CanvasSize = UDim2.fromOffset(0, ItemCount * ItemHeight + HeaderHeight)

            MenuTable:SetSize(function()
                -- Match both physical edges even when the logical width is fractional.
                local X = DisplayContainer.AbsolutePosition.X
                local Pixels = math.floor(X + DisplayContainer.AbsoluteSize.X + 0.5) - math.floor(X + 0.5)
                local Width = math.max(Pixels / Library.DPIScale, ContentWidth)
                if Dropdown.AutoWidth then
                    Width = math.min(Width, MenuTable.Menu.Parent.AbsoluteSize.X / Library.DPIScale)
                end
                local Whole = math.floor(Width)
                local ParentWidth = MenuTable.Menu.Parent.AbsoluteSize.X
                local Fraction = if ParentWidth > 0 then (Width - Whole) / ParentWidth else 0
                return UDim2.new(Fraction, Whole, 0, Y)
            end)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.8 or 0
            DisplayButton.TextTransparency = Dropdown.Disabled and 0.8 or 0
            SetIconProperties(DisplayImage, { ImageTransparency = Dropdown.Disabled and 0.8 or 0 })
            SetIconProperties(ArrowImage, { ImageTransparency = Dropdown.Disabled and 0.8 or DropdownOpen and 0 or 0.5 })
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Format = Dropdown.FormatDisplayValue or Dropdown.FormatValue
            local Str = ""
            local ValueImage = nil
            local IsDictionary = not IsSequentialArray(Dropdown.Values)

            if Info.Multi then
                for Key, RawValue in Dropdown.Values do
                    local Value = IsDictionary and Key or RawValue

                    if not IsDropdownDivider(RawValue) and Dropdown.Value[Value] then
                        if not ValueImage then
                            ValueImage = GetValueImage(Value, RawValue)
                        end

                        Str = Str
                            .. (Format and tostring(Format(RawValue)) or tostring(RawValue))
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

                if Str ~= "" and Format then
                    Str = tostring(Format(if Dropdown.FormatDisplayValue then Str else DisplayValue))
                end
            end

            DisplayButton.Text = if Str == "" then (Dropdown.Placeholder or "---") else Str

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

            local Format = Dropdown.FormatListValue or Dropdown.FormatValue
            local Pending, Dividers = {}, {}
            local Group = 0

            for Key, RawValue in Values do
                if IsDropdownDivider(RawValue) then
                    if not IsDictionary then
                        Group += 1
                        Dividers[Group] = {
                            IsDivider = true,
                            IsDisabled = true,
                            FormattedValue = tostring(RawValue.Title or ""),
                        }
                    end
                    continue
                end
                local Value = IsDictionary and Key or RawValue

                local FormattedValue = tostring(Format and Format(RawValue) or RawValue)

                local MatchScore = 0
                if IsSearching then
                    local SearchText = if Info.RichText then StripRichText(FormattedValue) else FormattedValue
                    local Matched, Score = FuzzyScore(LowerText(SearchText), SearchQuery)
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
                    Group = Group,
                    MatchScore = MatchScore,
                    Order = #Pending + 1,
                }

                table.insert(Pending, Entry)
            end

            -- Keep disabled items and fuzzy matches inside their original section.
            if IsSearching or #DisabledValues > 0 then
                table.sort(Pending, function(A, B)
                    if A.Group ~= B.Group then
                        return A.Group < B.Group
                    end
                    if not Dropdown.KeepDisabledValuePosition and A.IsDisabled ~= B.IsDisabled then
                        return not A.IsDisabled
                    end
                    if A.MatchScore ~= B.MatchScore then
                        return A.MatchScore > B.MatchScore
                    end
                    return A.Order < B.Order
                end)
            end

            local Entries = {}
            local PreviousGroup = 0
            for _, Entry in Pending do
                if Entry.Group ~= PreviousGroup then
                    table.insert(Entries, Dividers[Entry.Group])
                    PreviousGroup = Entry.Group
                end
                table.insert(Entries, Entry)
            end
            return Entries
        end

        local function MeasureEntries(Entries)
            local Width = 0
            for _, Entry in Entries do
                if not Dropdown.AutoWidth and not Entry.IsDivider then continue end
                local Text = Entry.FormattedValue
                local TextWidth = WidthCache[Text]
                if not TextWidth then
                    TextWidth = Library:GetTextBounds(Text, Library.Scheme.Font, 15, nil, Info.RichText)
                    WidthCache[Text] = TextWidth
                end
                if Entry.IsDivider then
                    Entry.TextWidth = TextWidth
                end
                if Dropdown.AutoWidth then
                    local Padding = if Entry.IsDivider then 60 elseif Entry.ValueImage then 40 else 22
                    Width = math.max(Width, TextWidth + Padding)
                end
            end
            return Width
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

        function Dropdown:RefreshPool()
            if not MenuTable then return end
            local Total = #FilteredEntries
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
                Row.Button.TextXAlignment = if Entry.IsDivider then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left
                if Entry.IsDivider and not Row.Lines then
                    Row.Lines = {}
                    for _, Edge in { 0, 1 } do
                        local Line = New("Frame", {
                            AnchorPoint = Vector2.new(Edge, 0.5),
                            BackgroundColor3 = "OutlineColor",
                            Position = UDim2.new(Edge, Edge == 0 and 9 or -9, 0.5, 0),
                            Parent = Row.Container,
                        })
                        New("UISizeConstraint", { Parent = Line })
                        table.insert(Row.Lines, Line)
                    end
                end
                if Row.Lines then
                    for _, Line in Row.Lines do
                        Line.Visible = Entry.IsDivider == true
                        if Entry.IsDivider then
                            local Gap = if Entry.FormattedValue == "" then 0 else math.ceil(Entry.TextWidth / 2) + 6
                            Line.Size = UDim2.new(0.5, -9 - Gap, 0, 1)
                        end
                    end
                end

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

        local function CreatePoolRow()
            local Row = {
                Entry = nil,
                Index = nil
            }

            local Container = New("Frame", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Visible = false,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Container,
            }); table.insert(Library.SpecificCorners, Corner)

            local Image = Library:CreateIcon(nil, {
                ImageTransparency = 0.5,
                Size = UDim2.fromOffset(16, 16),
                Position = UDim2.fromOffset(4, 3),
                Visible = false,
                Parent = Container,
            })

            local Button = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Text = "",
                RichText = Info.RichText,
                TextSize = 15,
                TextTransparency = 0.5,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Container,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 9),
                PaddingRight = UDim.new(0, 9),
                Parent = Button,
            })

            Row.Container = Container
            Row.Corner = Corner
            Row.Image = Image
            Row.Button = Button

            function Row:UpdateButton()
                local Entry = Row.Entry
                if not Entry then
                    return
                end

                if Entry.IsDivider then
                    Row.Selected = false
                    Container.BackgroundTransparency = 1
                    Button.TextTransparency = 0.35
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                Row.Selected = Selected and true or false

                Container.BackgroundTransparency = Selected and 0 or 1
                Button.TextTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5

                if Entry.ValueImage then
                    SetIconProperties(Row.Image, { ImageTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5 })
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
                if not (Dropdown:GetActiveValues(true) == 1 and not Try and not Info.AllowNull) then
                    Selected = Try
                    if Info.Multi then
                        Dropdown.Value[Entry.Value] = Selected and true or nil
                    else
                        Dropdown.Value = Selected and Entry.Value or nil
                    end

                    for _, OtherRow in Pool do
                        OtherRow:UpdateButton()
                    end
                end

                Row:UpdateButton()
                Dropdown:Display()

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
                    BackgroundTransparency = 0.6,
                }):Play()
                TweenService:Create(Button, Library.HoverTweenInfo, {
                    TextTransparency = 0.15,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.25 })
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
                    TextTransparency = 0.5,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.5 })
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
                    if FilteredEntry.IsDivider then continue end
                    DragInitialValues[FilteredEntry.Value] = Dropdown.Value[FilteredEntry.Value]
                end

                UpdateDrag(Row.Index)

                if DragInputEndedConn then DragInputEndedConn:Disconnect() end
                if DragInputChangedConn then DragInputChangedConn:Disconnect() end

                DragInputChangedConn = Library:GiveSignal(UserInputService.InputChanged:Connect(function(ChangeInput)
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
                end))

                DragInputEndedConn = Library:GiveSignal(UserInputService.InputEnded:Connect(function(EndInput)
                    if EndInput ~= StartInput and not (IsMouseInput(EndInput) and EndInput.UserInputType == StartInput.UserInputType) then
                        return
                    end

                    Dropdown:Display()
                    Library:UpdateDependencyBoxes()
                    Dropdown:RunChanged()

                    StopDragSelect()
                end))

                table.insert(Dropdown.Connections, DragInputEndedConn)
                table.insert(Dropdown.Connections, DragInputChangedConn)
            end))

            return Row
        end

        function Dropdown:BuildDropdownList()
            if not MenuTable or Dropdown.Destroyed then return end
            StopDragSelect()

            BuildVersion += 1
            local Version = BuildVersion
            local Entries = RecomputeFilteredEntries()
            -- Text measurement may yield while another filter or value update runs.
            local Width = MeasureEntries(Entries)
            if Version ~= BuildVersion or Dropdown.Destroyed then return end
            FilteredEntries = Entries
            ContentWidth = Width

            MenuTable.Menu.CanvasPosition = Vector2.new(0, 0)

            Dropdown:RefreshPool()
            Dropdown:RecalculateListSize(#FilteredEntries)
        end

        local function EnsureMenu()
            if MenuTable then return MenuTable end

            MenuTable = Library:AddContextMenu(
                DisplayContainer,
                UDim2.new(),
                function()
                    local OffsetX = 0.5
                    if Dropdown.AutoWidth then
                        local Parent = MenuTable.Menu.Parent
                        local Available = Parent.AbsoluteSize.X - DisplayContainer.AbsolutePosition.X
                        OffsetX += math.min(0, Available - math.min(Parent.AbsoluteSize.X, ContentWidth * Library.DPIScale))
                    end
                    return { OffsetX, DisplayContainer.AbsoluteSize.Y + 4 }
                end,
                2,
                function(Active: boolean)
                    DropdownOpen = Active
                    DisplayButton.TextTransparency = (Active and SearchBox) and 1 or 0

                    TweenService:Create(ArrowImage, Library.GlideTweenInfo, {
                        ImageTransparency = Active and 0 or 0.5,
                        Rotation = Active and 0 or 180,
                    }):Play()
                    TweenService:Create(DisplayStroke, Library.HoverTweenInfo, {
                        Color = Active and Library:GetLighterColor(Library.Scheme.OutlineColor) or Library.Scheme.OutlineColor,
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
                end,
                false,
                "bottom",
                "Dropdown"
            )
            Dropdown.Menu = MenuTable

            for _ = 1, PoolSize do
                table.insert(Pool, CreatePoolRow())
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

            Dropdown:BuildDropdownList()
            return MenuTable
        end

        BindLazyMenu(Dropdown, "Menu", EnsureMenu)

        local function ValueExists(Val)
            if IsDropdownDivider(Val) then return false end
            if IsSequentialArray(Dropdown.Values) then
                for _, Existing in Dropdown.Values do
                    if Existing == Val then
                        return true
                    end
                end

                return false
            end

            return Dropdown.Values[Val] ~= nil and not IsDropdownDivider(Dropdown.Values[Val])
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
            table.clear(WidthCache)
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
            if IsDropdownDivider(Values) then
                if IsDictionary then return end
                table.insert(Dropdown.Values, Values)
            elseif IsDictionary then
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

            if MenuTable then
                MenuTable:Close()
            end
            DisplayButton.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()
            Library:UpdateAddons(Dropdown)

            Library:UpdateDependencyBoxes()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible

            Holder.Visible = Dropdown.Visible
            Groupbox:Resize()
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text
            Holder.Size = UDim2.new(1, 0, 0, Text and 41 or 23)

            Label.Text = Text and Text or ""
            Label.Visible = not not Text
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

            EnsureMenu():Toggle()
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
                return if ValueExists(Candidate) then Candidate else nil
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

            elseif Dropdown.Values[Default] ~= nil and not IsDropdownDivider(Dropdown.Values[Default]) then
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

        if typeof(Info.Hint) == "string" then
            Dropdown.Hint = Library:AddHint(Label, Info.Hint)
        end

        Dropdown:UpdateColors()
        Dropdown:Display()
        Groupbox:Resize()

        Dropdown.Holder = Holder
        Dropdown.Label = Label
        Dropdown.Container = DisplayContainer

        Dropdown.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Dropdown)

        Dropdown.Default = Defaults
        Dropdown.DefaultValues = Dropdown.Values

        if Idx ~= nil then
            Options[Idx] = Dropdown
        end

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
            if Idx ~= nil then
                Options[Idx] = nil
            end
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
            Size = UDim2.new(1, 0, 0, 14),
            Text = Info.Text or "",
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = Info.Text ~= nil,
            Parent = Holder,
        })

        local Box = New("ScrollingFrame", {
            AnchorPoint = Vector2.new(0, 1),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "MainColor",
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromScale(0, 1),
            ScrollBarImageColor3 = "FontColor",
            ScrollBarImageTransparency = 0.6,
            ScrollBarThickness = 2,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Parent = Holder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 4),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 2),
            Parent = Box,
        })

        local EmptyLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 22),
            Text = Info.Placeholder,
            TextColor3 = "MutedFontColor",
            TextSize = 12,
            Visible = false,
            Parent = Box,
        })

        local Rows = {}

        local function StyleRow(Row, Hovered: boolean?)
            local Selected = ListBox.Value == Row.Value

            TweenService:Create(Row.Button, Library.HoverTweenInfo, {
                BackgroundTransparency = if Selected then 0 elseif Hovered then 0.5 else 1,
                TextTransparency = if ListBox.Disabled then 0.8 elseif Selected then 0 elseif Hovered then 0.2 else 0.45,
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
                    Size = UDim2.new(1, 0, 0, 22),
                    Text = Text,
                    TextSize = 12,
                    TextTransparency = 0.45,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Box,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 8),
                    Parent = Button,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                        Parent = Button,
                    })
                )

                local Row = { Button = Button, Value = Value }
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

            if ListBox.Value ~= nil and not table.find(ListBox.Values, ListBox.Value) then
                ListBox.Value = nil
            end
            ListBox:Display()
        end

        function ListBox:SetDisabled(Disabled: boolean)
            ListBox.Disabled = Disabled
            Box.ScrollingEnabled = not Disabled
            Label.TextTransparency = Disabled and 0.8 or 0
            ListBox:Display()
        end

        function ListBox:SetVisible(Visible: boolean)
            ListBox.Visible = Visible
            Holder.Visible = Visible
            Groupbox:Resize()
        end

        function ListBox:SetText(Text: string)
            ListBox.Text = Text
            Label.Text = Text
        end

        function ListBox:Destroy()
            ListBox.Destroyed = true

            for _, Connection in ListBox.Connections do
                Connection:Disconnect()
            end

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

    --// Always-open reorderable priority list: drag a row (by its grip on touch) or use the
    --// up/down arrows to set priority order. Value is the ordered array of items.
    function Funcs:AddPriorityList(Idx, Info)
        if self.Destroyed then return nil end

        if typeof(Info) == "table" then
            if Info.Values == nil and typeof(Info.Items) == "table" then
                Info.Values = Info.Items
            end
            if Info.Placeholder == nil and typeof(Info.EmptyText) == "string" then
                Info.Placeholder = Info.EmptyText
            end
        end

        Info = Library:Validate(Info, Templates.PriorityList)

        local Groupbox = self
        local Container = Groupbox.Container

        local PriorityList = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Description = Info.Description,
            Values = {},
            Value = {},
            MaxRows = math.max(tonumber(Info.MaxRows) or 6, 1),
            Numbered = Info.Numbered ~= false,
            Arrows = Info.Arrows ~= false,
            Placeholder = Info.Placeholder,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            FormatListValue = Info.FormatListValue,

            Dragging = false,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "PriorityList",
        }

        local PickerInfo = if typeof(Info.AddDropdown) == "table" then Info.AddDropdown else {}
        local Editable = Info.AddDropdown == true or typeof(Info.AddDropdown) == "table"
        local QuickMenu = Info.ContextMenu ~= false
        local Catalog, Known = {}, {}
        local Picker, RowMenu, MenuRow
        local MenuButtons = {}
        local function Remember(Values)
            for _, Value in Values do
                if not Known[Value] and not IsDropdownDivider(Value) then
                    Known[Value] = true
                    table.insert(Catalog, Value)
                end
            end
        end

        local RowHeight = 26
        local RowGap = 3
        local RowPitch = RowHeight + RowGap
        local BoxPad = 4
        local SlideTweenInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

        local HasText = Info.Text ~= nil and Info.Text ~= ""
        local HasDesc = typeof(Info.Description) == "string" and Info.Description ~= ""
        local HeaderHeight = (if HasText then 16 else 0) + (if HasDesc then 14 else 0) + (if HasText or HasDesc then 4 else 0)

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, HeaderHeight + RowHeight + BoxPad * 2),
            Visible = PriorityList.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.new(1, 0, 0, 14),
            Text = Info.Text or "",
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = HasText,
            Parent = Holder,
        })

        local DescLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "Font",
            Position = UDim2.fromOffset(0, if HasText then 15 else 0),
            Size = UDim2.new(1, 0, 0, 13),
            Text = Info.Description or "",
            TextColor3 = "MutedFontColor",
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = HasDesc,
            Parent = Holder,
        })

        if Editable then
            -- The picker belongs to this control. Only the ordered list is saved and searched.
            local Host = { Container = Holder, Elements = {}, Resize = function() end }
            Picker = Funcs.AddDropdown(Host, nil, {
                Values = {},
                Searchable = PickerInfo.Searchable ~= false,
                MaxVisibleDropdownItems = PickerInfo.MaxVisibleDropdownItems or 6,
                FormatValue = PriorityList.FormatListValue,
                AllowNull = true,
                Callback = function(Value)
                    if Value == nil or PriorityList.Destroyed then return end
                    Picker.Value = nil
                    if rawget(Picker, "Menu") then Picker.Menu:Close() end
                    if not PriorityList.Disabled and not PriorityList.Dragging then
                        PriorityList:AddItem(Value)
                    end
                    Picker:Display()
                end,
            })
            Picker.Holder.Position = UDim2.new(0, 0, 1, -23)
            HeaderHeight += 29
        end

        local function RefreshPicker()
            if not Picker then return end
            local Used, Available = {}, {}
            for _, Value in PriorityList.Value do Used[Value] = true end
            for _, Value in Catalog do
                if not Used[Value] then table.insert(Available, Value) end
            end
            Picker.Placeholder = if #Available == 0 then "All items added" else PickerInfo.Placeholder or "+ Add item"
            Picker:SetValues(Available)
            local Disabled = PriorityList.Disabled or #Available == 0
            if Picker.Disabled ~= Disabled then Picker:SetDisabled(Disabled) end
        end

        local Box = New("ScrollingFrame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            CanvasSize = UDim2.fromOffset(0, 0),
            ClipsDescendants = true,
            Position = UDim2.new(0, 0, 1, Editable and -29 or 0),
            ScrollBarImageColor3 = "FontColor",
            ScrollBarImageTransparency = 0.6,
            ScrollBarThickness = 2,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Size = UDim2.new(1, 0, 0, RowHeight + BoxPad * 2),
            Parent = Holder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )

        local ItemsFrame = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(BoxPad, BoxPad),
            Size = UDim2.new(1, -(BoxPad * 2 + 2), 0, RowHeight),
            Parent = Box,
        })

        local EmptyLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, RowHeight),
            Text = PriorityList.Placeholder,
            TextColor3 = "MutedFontColor",
            TextSize = 12,
            Visible = false,
            Parent = ItemsFrame,
        })

        if typeof(Info.Tooltip) == "string" or typeof(Info.DisabledTooltip) == "string" then
            PriorityList.TooltipTable = Library:AddTooltip(Info.Tooltip, Info.DisabledTooltip, Holder)
        end

        --// Rows are positioned explicitly so non-dragged rows slide smoothly out of the way
        local Rows = {}
        local RowConnections = {}
        local PendingOrder: { any } = {}
        local ActiveDragRow = nil

        local function CloneList(List: { any }): { any }
            local Copy = table.create(#List)
            for Index, Item in List do
                Copy[Index] = Item
            end
            return Copy
        end

        local function ListsEqual(A: { any }, B: { any }): boolean
            if #A ~= #B then
                return false
            end
            for Index = 1, #A do
                if A[Index] ~= B[Index] then
                    return false
                end
            end
            return true
        end

        local function UpdateBoxHeight()
            local Count = #Rows
            local VisibleRows = math.clamp(Count, 1, PriorityList.MaxRows)
            local VisibleHeight = VisibleRows * RowPitch - RowGap + BoxPad * 2
            local ContentHeight = math.max(Count, 1) * RowPitch - RowGap

            Box.Size = UDim2.new(1, 0, 0, VisibleHeight)
            Box.CanvasSize = UDim2.fromOffset(0, ContentHeight + BoxPad * 2)
            ItemsFrame.Size = UDim2.new(1, -(BoxPad * 2 + (if Count > PriorityList.MaxRows then 4 else 0)), 0, ContentHeight)
            Holder.Size = UDim2.new(1, 0, 0, HeaderHeight + VisibleHeight)
            Groupbox:Resize()
        end

        local function StyleRow(Row, Hovered: boolean?, Dragging: boolean?)
            if not Row or not Row.Frame or not Row.Frame.Parent then
                return
            end

            local Disabled = PriorityList.Disabled == true
            local BgColor = if Dragging
                then GetSchemeValue("HoverColor")
                elseif Hovered and not Disabled then Library:GetBetterColor(Library.Scheme.BackgroundColor, 6)
                else Library.Scheme.BackgroundColor
            local StrokeColor = if Dragging
                then Library.Scheme.AccentColor
                elseif Hovered and not Disabled then Library:GetLighterColor(Library.Scheme.OutlineColor)
                else Library.Scheme.OutlineColor
            local StrokeAlpha = if Dragging then 0 elseif Hovered and not Disabled then 0.2 else 0.45

            TweenService:Create(Row.Frame, Library.HoverTweenInfo, {
                BackgroundColor3 = BgColor,
            }):Play()
            TweenService:Create(Row.Stroke, Library.HoverTweenInfo, {
                Color = StrokeColor,
                Transparency = StrokeAlpha,
            }):Play()

            Row.NameLabel.TextTransparency = if Disabled then 0.7 else 0
            if Row.More then
                Row.More.TextTransparency = if Disabled then 0.8 elseif Hovered then 0 else 0.35
            end
            if Row.RankLabel then
                Row.RankLabel.TextTransparency = if Disabled then 0.75 else 0.15
            end
            if Row.GripIcon then
                SetIconProperties(Row.GripIcon, {
                    ImageTransparency = if Disabled then 0.8 elseif Dragging then 0 elseif Hovered then 0.15 else 0.45,
                })
            end
        end

        local function SyncRowRanksAndArrows()
            local Count = #Rows
            for Index, Row in Rows do
                Row.Index = Index
                if Row.RankLabel then
                    Row.RankLabel.Text = tostring(Index)
                end
                if Row.UpIcon then
                    local CanUp = not PriorityList.Disabled and Index > 1
                    SetIconProperties(Row.UpIcon, {
                        ImageTransparency = if CanUp then 0.2 else 0.78,
                    })
                end
                if Row.DownIcon then
                    local CanDown = not PriorityList.Disabled and Index < Count
                    SetIconProperties(Row.DownIcon, {
                        ImageTransparency = if CanDown then 0.2 else 0.78,
                    })
                end
            end
        end

        local function LayoutRows(Animate: boolean?, SkipRow: any?)
            for Index, Row in Rows do
                if Row == SkipRow then
                    continue
                end

                local TargetPos = UDim2.fromOffset(0, (Index - 1) * RowPitch)
                StopTween(Row.SlideTween, true)
                Row.SlideTween = nil

                if Animate then
                    local Tween = TweenService:Create(Row.Frame, SlideTweenInfo, { Position = TargetPos })
                    Row.SlideTween = Tween
                    Tween:Play()
                else
                    Row.Frame.Position = TargetPos
                end
            end
            SyncRowRanksAndArrows()
        end

        local function SyncValueFromRows()
            local Ordered = table.create(#Rows)
            for Index, Row in Rows do
                Ordered[Index] = Row.Value
            end
            PriorityList.Value = Ordered
            PriorityList.Values = CloneList(Ordered)
        end

        local function MoveRow(FromIndex: number, ToIndex: number, Animate: boolean?, SkipRow: any?)
            if #Rows ~= #PriorityList.Value then return false end
            if FromIndex == ToIndex or FromIndex < 1 or FromIndex > #Rows or ToIndex < 1 or ToIndex > #Rows then
                return false
            end

            local Row = table.remove(Rows, FromIndex)
            table.insert(Rows, ToIndex, Row)
            SyncValueFromRows()
            LayoutRows(Animate, SkipRow)
            return true
        end

        local function MergeOrder(TargetOrder: { any }, Items: { any }): { any }
            local Available = {}
            for _, Item in Items do
                Available[Item] = (Available[Item] or 0) + 1
            end

            local Result = {}
            local Missing = {}

            for _, Item in TargetOrder do
                if Available[Item] and Available[Item] > 0 then
                    table.insert(Result, Item)
                    Available[Item] -= 1
                else
                    table.insert(Missing, Item)
                end
            end

            for _, Item in Items do
                if Available[Item] and Available[Item] > 0 then
                    table.insert(Result, Item)
                    Available[Item] -= 1
                end
            end

            PendingOrder = Missing
            return Result
        end

        function PriorityList:Display()
            if Library.Unloaded then
                return
            end

            for _, Row in Rows do
                StyleRow(Row, Row.Hovered, Row == ActiveDragRow)
            end
            SyncRowRanksAndArrows()
        end

        function PriorityList:UpdateColors()
            PriorityList:Display()
        end

        function PriorityList:OnChanged(Func)
            PriorityList.Changed = Func
            return PriorityList
        end

        function PriorityList:RunChanged()
            local Snapshot = CloneList(PriorityList.Value)
            Library:SafeCallback(PriorityList.Callback, Snapshot)
            Library:SafeCallback(PriorityList.Changed, Snapshot)
        end

        function PriorityList:Get(): { any }
            return CloneList(PriorityList.Value)
        end

        local function CloseRowMenu()
            if RowMenu and RowMenu.Active then RowMenu:Close() end
            MenuRow = nil
        end

        local function Reveal(Index)
            local Top = (Index - 1) * RowPitch
            local Low = math.max(0, Top - (PriorityList.MaxRows - 1) * RowPitch)
            local Scale = Library.DPIScale
            Box.CanvasPosition = Vector2.new(0, math.clamp(Box.CanvasPosition.Y, Low * Scale, Top * Scale))
        end

        function PriorityList:Move(From, To)
            if PriorityList.Destroyed or PriorityList.Dragging then return false end
            CloseRowMenu()
            if not Rows[From] or not Rows[To] or not MoveRow(From, To, true) then return false end
            Reveal(To)
            PriorityList:RunChanged()
            return true
        end

        function PriorityList:AddItem(Value)
            if PriorityList.Destroyed or PriorityList.Dragging or Value == nil or IsDropdownDivider(Value)
                or table.find(PriorityList.Value, Value) then return false end
            local Values = PriorityList:Get()
            table.insert(Values, Value)
            PriorityList:SetValues(Values, false, true)
            if #Rows > 0 then Reveal(#Rows) end
            PriorityList:RunChanged()
            return true
        end

        function PriorityList:RemoveItem(Index)
            if PriorityList.Destroyed or PriorityList.Dragging or PriorityList.Value[Index] == nil then return false end
            local Values = PriorityList:Get()
            table.remove(Values, Index)
            PriorityList:SetValues(Values, false)
            return true
        end

        -- Reuse one lazily built menu per list, including after rows are rebuilt.
        local function OpenRowMenu(Row)
            if PriorityList.Disabled or PriorityList.Dragging or PriorityList.Destroyed then return end
            local ToggleOff = RowMenu and RowMenu.Active and MenuRow == Row
            CloseRowMenu()
            if ToggleOff then return end
            MenuRow = Row
            if not RowMenu then
                local Height = if Editable then 140 else 112
                RowMenu = Library:AddContextMenu(Box, UDim2.fromOffset(144, Height), function()
                    local Scale = Library.DPIScale
                    local View = ScreenGui.AbsoluteSize
                    if not MenuRow then return { 0, 0 } end
                    local Bottom = MenuRow.Frame.AbsolutePosition.Y + MenuRow.Frame.AbsoluteSize.Y
                    local Y = if Bottom + (Height + 4) * Scale <= View.Y then Bottom + 3
                        else MenuRow.Frame.AbsolutePosition.Y - Height * Scale - 3
                    local X = math.clamp(Box.AbsolutePosition.X + Box.AbsoluteSize.X - 144 * Scale, 0, math.max(0, View.X - 144 * Scale))
                    return { X - Box.AbsolutePosition.X, math.max(0, Y) - Box.AbsolutePosition.Y }
                end)
                local Actions = { "Move to top", "Move up", "Move down", "Move to bottom" }
                if Editable then table.insert(Actions, "Remove") end
                for Index, Text in Actions do
                    local Button = New("TextButton", {
                        BackgroundTransparency = 1,
                        Position = UDim2.fromOffset(0, (Index - 1) * 28),
                        Size = UDim2.new(1, 0, 0, 28),
                        BackgroundColor3 = "AccentColor",
                        Text = Text,
                        TextSize = 13,
                        TextColor3 = if Index == 5 then "RedColor" else "FontColor",
                        Parent = RowMenu.Menu,
                    })
                    MenuButtons[Index] = Button
                    table.insert(PriorityList.Connections, Button.MouseEnter:Connect(function()
                        if Button.TextTransparency == 0 then Button.BackgroundTransparency = 0.87 end
                    end))
                    table.insert(PriorityList.Connections, Button.MouseLeave:Connect(function()
                        Button.BackgroundTransparency = 1
                    end))
                    table.insert(PriorityList.Connections, Button.Activated:Connect(function()
                        if Button.TextTransparency > 0 then return end
                        local Target = MenuRow
                        CloseRowMenu()
                        if not Target or PriorityList.Disabled or Rows[Target.Index] ~= Target then return end
                        local From = Target.Index
                        if Index == 5 then
                            PriorityList:RemoveItem(From)
                        else
                            local Destinations = { 1, From - 1, From + 1, #Rows }
                            PriorityList:Move(From, Destinations[Index])
                        end
                    end))
                end
                table.insert(PriorityList.Connections, Box:GetPropertyChangedSignal("CanvasPosition"):Connect(CloseRowMenu))
            end
            for Index, Button in MenuButtons do
                local Blocked = (Index <= 2 and Row.Index == 1) or (Index >= 3 and Index <= 4 and Row.Index == #Rows)
                Button.BackgroundTransparency = 1
                Button.TextTransparency = if Blocked then 0.65 else 0
            end
            RowMenu:Open()
        end

        local function BeginDrag(Row, Input: InputObject)
            CloseRowMenu()
            if PriorityList.Disabled or PriorityList.Destroyed or PriorityList.Dragging or #Rows <= 1 then
                return
            end

            PriorityList.Dragging = true
            ActiveDragRow = Row

            local StartIndex = Row.Index
            local IsTouch = Input.UserInputType == Enum.UserInputType.Touch
            local StartPointerY = if IsTouch then Input.Position.Y else Mouse.Y
            local GrabOffsetY = StartPointerY - Row.Frame.AbsolutePosition.Y

            --// Keep the page and parent scrolling frames still while dragging a row
            local LockedScrollers = {}
            local function LockScroller(Scroller)
                if Scroller and Scroller:IsA("ScrollingFrame") and Scroller.ScrollingEnabled then
                    Scroller.ScrollingEnabled = false
                    table.insert(LockedScrollers, Scroller)
                end
            end

            LockScroller(Box)
            if Library.ActiveTab and Library.ActiveTab.Sides then
                for _, Side in Library.ActiveTab.Sides do
                    LockScroller(Side)
                end
            end
            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                LockScroller(Library.ActiveLoading.Sidebar.Container)
            end
            LockScroller(Container)

            StopTween(Row.SlideTween, true)
            Row.SlideTween = nil
            Row.Frame.ZIndex = 10
            StyleRow(Row, true, true)

            local MaxY = math.max((#Rows - 1) * RowPitch, 0)
            local EdgeZone = 24
            local ScrollSpeed = 180

            while IsDragInput(Input) and not PriorityList.Destroyed and not Library.Unloaded and not PriorityList.Disabled do
                local DeltaTime = RunService.RenderStepped:Wait()
                if not Row.Frame.Parent then
                    break
                end

                local PointerY = if IsTouch then Input.Position.Y else Mouse.Y
                local BoxTop = Box.AbsolutePosition.Y
                local BoxBottom = BoxTop + Box.AbsoluteSize.Y

                --// Auto-scroll when holding a dragged row near the top or bottom edge
                if #Rows > PriorityList.MaxRows then
                    local MaxCanvasY = math.max(Box.CanvasSize.Y.Offset - Box.AbsoluteSize.Y, 0)
                    if PointerY < BoxTop + EdgeZone then
                        local Factor = math.clamp((BoxTop + EdgeZone - PointerY) / EdgeZone, 0, 1)
                        Box.CanvasPosition = Vector2.new(0, math.clamp(Box.CanvasPosition.Y - ScrollSpeed * Factor * DeltaTime, 0, MaxCanvasY))
                    elseif PointerY > BoxBottom - EdgeZone then
                        local Factor = math.clamp((PointerY - (BoxBottom - EdgeZone)) / EdgeZone, 0, 1)
                        Box.CanvasPosition = Vector2.new(0, math.clamp(Box.CanvasPosition.Y + ScrollSpeed * Factor * DeltaTime, 0, MaxCanvasY))
                    end
                end

                local LocalY = math.clamp(
                    PointerY - BoxTop + Box.CanvasPosition.Y - BoxPad - GrabOffsetY,
                    0,
                    MaxY
                )
                Row.Frame.Position = UDim2.fromOffset(0, LocalY)

                local TargetIndex = math.clamp(math.floor((LocalY + RowHeight * 0.5) / RowPitch) + 1, 1, #Rows)
                if TargetIndex ~= Row.Index then
                    MoveRow(Row.Index, TargetIndex, true, Row)
                end
            end

            for _, Scroller in LockedScrollers do
                if Scroller.Parent then
                    Scroller.ScrollingEnabled = true
                end
            end

            PriorityList.Dragging = false
            ActiveDragRow = nil

            if Row.Frame and Row.Frame.Parent then
                Row.Frame.ZIndex = 1
                LayoutRows(true)
                StyleRow(Row, Row.Hovered, false)
            end

            if Row.Index ~= StartIndex and not PriorityList.Destroyed and not Library.Unloaded then
                PriorityList:RunChanged()
            end
        end

        local function ClearRows()
            CloseRowMenu()
            for _, Conn in RowConnections do
                Conn:Disconnect()
            end
            table.clear(RowConnections)

            for _, Row in Rows do
                StopTween(Row.SlideTween, true)
                local CornerIndex = table.find(Library.Corners, Row.Corner)
                if CornerIndex then table.remove(Library.Corners, CornerIndex) end
                if Row.Frame then
                    Row.Frame:Destroy()
                end
            end
            table.clear(Rows)
        end

        local function BuildRows(OrderedValues: { any })
            ClearRows()

            local GripIconAsset = Library:GetIcon("grip-vertical")
            local UpIconAsset = Library:GetIcon("chevron-up")
            local DownIconAsset = Library:GetIcon("chevron-down")

            for Index, Value in OrderedValues do
                local DisplayText = tostring(Value)
                if typeof(PriorityList.FormatListValue) == "function" then
                    local Ok, Formatted = pcall(PriorityList.FormatListValue, Value)
                    if Ok then
                        DisplayText = tostring(Formatted)
                    else
                        warn("[Alexandria] PriorityList", Idx, "formatter failed at row", Index, Formatted)
                    end
                end

                local Frame = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Position = UDim2.fromOffset(0, (Index - 1) * RowPitch),
                    Size = UDim2.new(1, 0, 0, RowHeight),
                    ZIndex = 1,
                    Parent = ItemsFrame,
                })
                -- Track the frame before creating children so cleanup includes partial rows.
                local Row = { Frame = Frame, Value = Value, Index = Index, Hovered = false }
                table.insert(Rows, Row)
                local Stroke = New("UIStroke", {
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Color = "OutlineColor",
                    Transparency = 0.45,
                    Parent = Frame,
                })
                local Corner = New("UICorner", {
                    CornerRadius = UDim.new(0, math.max(Library.CornerRadius / 2, 3)),
                    Parent = Frame,
                })
                Row.Corner = Corner
                table.insert(Library.Corners, Corner)

                --// Left grip handle: on touch devices only this starts a drag so swipes still scroll
                local GripHit = New("TextButton", {
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(2, 0),
                    Size = UDim2.fromOffset(20, RowHeight),
                    Text = "",
                    ZIndex = 2,
                    Parent = Frame,
                })
                local GripIcon = Library:CreateIcon(GripIconAsset, {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundTransparency = 1,
                    ImageColor3 = "MutedFontColor",
                    ImageTransparency = 0.45,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(12, 12),
                    ZIndex = 2,
                    Parent = GripHit,
                })

                local LeftX = 22
                local RankLabel = nil
                if PriorityList.Numbered then
                    RankLabel = New("TextLabel", {
                        BackgroundTransparency = 1,
                        FontFace = "FontMedium",
                        Position = UDim2.fromOffset(LeftX, 0),
                        Size = UDim2.fromOffset(18, RowHeight),
                        Text = tostring(Index),
                        TextColor3 = "MutedFontColor",
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Center,
                        ZIndex = 2,
                        Parent = Frame,
                    })
                    LeftX += 20
                end

                local RightPad = (if PriorityList.Arrows then 46 else 8) + (if QuickMenu then 24 else 0)
                local NameLabel = New("TextLabel", {
                    BackgroundTransparency = 1,
                    FontFace = "Font",
                    Position = UDim2.fromOffset(LeftX, 0),
                    Size = UDim2.new(1, -(LeftX + RightPad), 1, 0),
                    Text = DisplayText,
                    TextColor3 = "FontColor",
                    TextSize = 12,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 2,
                    Parent = Frame,
                })

                Row.Stroke = Stroke
                Row.GripIcon = GripIcon
                Row.RankLabel = RankLabel
                Row.NameLabel = NameLabel

                if QuickMenu then
                    Row.More = New("TextButton", {
                        AnchorPoint = Vector2.new(1, 0.5),
                        BackgroundTransparency = 1,
                        Position = UDim2.new(1, PriorityList.Arrows and -45 or -3, 0.5, 0),
                        Size = UDim2.fromOffset(23, RowHeight),
                        TextColor3 = "FontColor",
                        Text = "⋯",
                        TextSize = 17,
                        ZIndex = 3,
                        Parent = Frame,
                    })
                    table.insert(RowConnections, Row.More.Activated:Connect(function()
                        OpenRowMenu(Row)
                    end))
                end

                --// Up / Down step buttons
                if PriorityList.Arrows then
                    local function MakeArrow(IconAsset, OffsetX, Delta)
                        local Btn = New("TextButton", {
                            AnchorPoint = Vector2.new(1, 0.5),
                            AutoButtonColor = false,
                            BackgroundColor3 = "HoverColor",
                            BackgroundTransparency = 1,
                            Position = UDim2.new(1, OffsetX, 0.5, 0),
                            Size = UDim2.fromOffset(19, 19),
                            Text = "",
                            ZIndex = 3,
                            Parent = Frame,
                        })
                        New("UICorner", {
                            CornerRadius = UDim.new(0, 4),
                            Parent = Btn,
                        })
                        local IconObj = Library:CreateIcon(IconAsset, {
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            BackgroundTransparency = 1,
                            ImageColor3 = "FontColor",
                            ImageTransparency = 0.2,
                            Position = UDim2.fromScale(0.5, 0.5),
                            Size = UDim2.fromOffset(12, 12),
                            ZIndex = 3,
                            Parent = Btn,
                        })

                        table.insert(RowConnections, Btn.MouseEnter:Connect(function()
                            if PriorityList.Disabled then return end
                            if (Delta < 0 and Row.Index <= 1) or (Delta > 0 and Row.Index >= #Rows) then return end
                            TweenService:Create(Btn, Library.HoverTweenInfo, { BackgroundTransparency = 0.4 }):Play()
                        end))
                        table.insert(RowConnections, Btn.MouseLeave:Connect(function()
                            TweenService:Create(Btn, Library.HoverTweenInfo, { BackgroundTransparency = 1 }):Play()
                        end))
                        table.insert(RowConnections, Btn.MouseButton1Click:Connect(function()
                            if PriorityList.Disabled or PriorityList.Dragging then return end
                            if MoveRow(Row.Index, Row.Index + Delta, true) then
                                PriorityList:RunChanged()
                            end
                        end))

                        return IconObj
                    end

                    Row.UpIcon = MakeArrow(UpIconAsset, -24, -1)
                    Row.DownIcon = MakeArrow(DownIconAsset, -4, 1)
                end

                --// Hover & drag bindings
                table.insert(RowConnections, Frame.MouseEnter:Connect(function()
                    Row.Hovered = true
                    if not PriorityList.Dragging then
                        StyleRow(Row, true, false)
                    end
                end))
                table.insert(RowConnections, Frame.MouseLeave:Connect(function()
                    Row.Hovered = false
                    if not PriorityList.Dragging then
                        StyleRow(Row, false, false)
                    end
                end))

                --// Touch drags from grip only; mouse drags from anywhere on the row
                table.insert(RowConnections, GripHit.InputBegan:Connect(function(Input: InputObject)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        task.spawn(BeginDrag, Row, Input)
                    end
                end))
                table.insert(RowConnections, Frame.InputBegan:Connect(function(Input: InputObject)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                        if (PriorityList.Arrows or QuickMenu) and Input.Position.X >= Frame.AbsolutePosition.X + Frame.AbsoluteSize.X - RightPad * Library.DPIScale then
                            return
                        end
                        task.spawn(BeginDrag, Row, Input)
                    elseif QuickMenu and Input.UserInputType == Enum.UserInputType.MouseButton2 then
                        OpenRowMenu(Row)
                    end
                end))
            end

            EmptyLabel.Text = PriorityList.Placeholder
            EmptyLabel.Visible = #Rows == 0
            LayoutRows(false)
            UpdateBoxHeight()
            RefreshPicker()
            PriorityList:Display()
        end

        local function RenderOrder(Merged, ReuseRows)
            if not ReuseRows or #Rows ~= #Merged or #Rows == 0 then
                BuildRows(Merged)
                return
            end

            --// Reorder existing Row objects in-place so we don't rebuild UI unnecessarily
            local Pool = {}
            for _, Row in Rows do
                local Bucket = Pool[Row.Value]
                if not Bucket then
                    Bucket = {}
                    Pool[Row.Value] = Bucket
                end
                table.insert(Bucket, Row)
            end

            local NewRows = table.create(#Merged)
            for _, Item in Merged do
                local Bucket = Pool[Item]
                if Bucket and #Bucket > 0 then
                    table.insert(NewRows, table.remove(Bucket, 1))
                end
            end

            if #NewRows == #Merged then
                Rows = NewRows
                LayoutRows(true)
            else
                BuildRows(Merged)
            end
        end

        local function ShowRenderError()
            ClearRows()
            EmptyLabel.Text = "Could not display list"
            EmptyLabel.Visible = true
            UpdateBoxHeight()
        end

        local function ApplyOrder(Ordered, ReuseRows, SkipCallback)
            -- Commit the order independently of row creation and layout.
            local Previous = PriorityList.Value
            PriorityList.Value = Ordered
            PriorityList.Values = CloneList(Ordered)

            local Ok, Err = pcall(RenderOrder, Ordered, ReuseRows)
            if not Ok then
                warn("[Alexandria] PriorityList", Idx, "render failed:", Err)
                local Cleaned, CleanupError = pcall(ShowRenderError)
                if not Cleaned then
                    warn("[Alexandria] PriorityList", Idx, "cleanup failed:", CleanupError)
                end
            end
            if not SkipCallback and not ListsEqual(Previous, Ordered) then
                PriorityList:RunChanged()
            end
        end

        function PriorityList:SetValue(Order: { any }, SkipCallback: boolean?)
            if typeof(Order) ~= "table" then
                return
            end

            if Editable then
                -- Saved orders include membership. Removed items must stay out on reload.
                local Selected, Seen = {}, {}
                for _, Value in Order do
                    if Known[Value] and not Seen[Value] then
                        table.insert(Selected, Value)
                        Seen[Value] = true
                    end
                end
                PriorityList:SetValues(Selected, false, SkipCallback)
                return
            end

            ApplyOrder(MergeOrder(Order, PriorityList.Values), true, SkipCallback)
        end
        PriorityList.Set = PriorityList.SetValue

        function PriorityList:SetValues(Values: { any }, KeepOrder: boolean?, SkipCallback: boolean?)
            local Incoming = if typeof(Values) == "table" then CloneList(Values) else {}

            if Editable then
                Remember(Incoming)
                local Unique, Seen = {}, {}
                for _, Value in Incoming do
                    if Known[Value] and not Seen[Value] then
                        Seen[Value] = true
                        table.insert(Unique, Value)
                    end
                end
                Incoming = Unique
            end
            local Ordered
            if KeepOrder == false then
                PendingOrder = {}
                Ordered = Incoming
            else
                local Preferred = CloneList(PriorityList.Value)
                for _, Item in PendingOrder do
                    table.insert(Preferred, Item)
                end
                Ordered = MergeOrder(Preferred, Incoming)
            end

            ApplyOrder(Ordered, false, SkipCallback)
        end
        PriorityList.Refresh = PriorityList.SetValues

        function PriorityList:SetDisabled(Disabled: boolean)
            PriorityList.Disabled = Disabled == true
            if PriorityList.Disabled then CloseRowMenu() end
            if Picker then Picker:SetDisabled(PriorityList.Disabled or #Picker.Values == 0) end
            Box.ScrollingEnabled = not PriorityList.Disabled
            Label.TextTransparency = if PriorityList.Disabled then 0.8 else 0
            DescLabel.TextTransparency = if PriorityList.Disabled then 0.8 else 0
            if PriorityList.TooltipTable then
                PriorityList.TooltipTable.Disabled = PriorityList.Disabled
            end
            PriorityList:Display()
        end

        function PriorityList:SetVisible(Visible: boolean)
            PriorityList.Visible = Visible == true
            if not PriorityList.Visible then
                CloseRowMenu()
                if Picker and rawget(Picker, "Menu") then Picker.Menu:Close() end
            end
            Holder.Visible = PriorityList.Visible
            Groupbox:Resize()
        end

        function PriorityList:SetText(Text: string)
            PriorityList.Text = Text
            Label.Text = Text or ""
            Label.Visible = Text ~= nil and Text ~= ""
        end

        function PriorityList:SetTooltip(Tooltip: string?, DisabledTooltip: string?)
            PriorityList.Tooltip = Tooltip
            PriorityList.DisabledTooltip = DisabledTooltip
            if PriorityList.TooltipTable then
                PriorityList.TooltipTable:Destroy()
                PriorityList.TooltipTable = nil
            end
            if typeof(Tooltip) == "string" or typeof(DisabledTooltip) == "string" then
                PriorityList.TooltipTable = Library:AddTooltip(Tooltip, DisabledTooltip, Holder)
                PriorityList.TooltipTable.Disabled = PriorityList.Disabled
            end
        end

        function PriorityList:Destroy()
            PriorityList.Destroyed = true
            PriorityList.Dragging = false
            ActiveDragRow = nil
            ClearRows()
            if RowMenu then RowMenu:Destroy() end
            if Picker then Picker:Destroy() end

            for _, Connection in PriorityList.Connections do
                Connection:Disconnect()
            end

            if PriorityList.TooltipTable then
                PriorityList.TooltipTable:Destroy()
                PriorityList.TooltipTable = nil
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, PriorityList)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        if Editable then
            Remember(PickerInfo.Values or Info.Values)
            Remember(Info.Values)
        end
        local Initial = if Info.AddDropdown == true then {} else Info.Values
        if Editable and Info.Default then Initial = Info.Default end
        PriorityList:SetValues(Initial, false, true)
        PriorityList:SetDisabled(PriorityList.Disabled)

        PriorityList.Holder = Holder
        table.insert(Groupbox.Elements, PriorityList)

        PriorityList.Default = CloneList(PriorityList.Value)
        Options[Idx] = PriorityList

        return PriorityList
    end

    Funcs.AddOrderList = Funcs.AddPriorityList

    --// Shared helpers for Callout / Section / Table / RuleList \\--
    local function FindIcon(Names: { string }): any
        for _, Name in Names do
            local Icon = Library:GetIcon(Name)
            if Icon then
                return Icon
            end
        end

        return nil
    end

    local function RemoveFromParentList(Parent: any, ListName: string, Object: any)
        --// The parent clears its own lists while destroying, so only detach when it survives
        if Parent.Destroyed then
            return
        end

        local List = Parent[ListName]
        local Index = List and table.find(List, Object)
        if Index then
            table.remove(List, Index)
        end
    end

    -- Activities share one island. The oldest unfinished task owns it until dismissed.
    local Activities = {}
    Library.Activities = Activities
    local function RefreshActivity()
        if Library.RenderActivity and not Library.Unloaded then
            Library.RenderActivity(Activities[1], #Activities)
        end
    end

    local ActivityStyles = { Progress = true, Status = true, Counter = true, Timer = true, Loading = true }

    function Library:CreateActivity(Info)
        Info = Info or {}
        local Activity = {
            Title = Info.Title or "Activity",
            Style = if ActivityStyles[Info.Style] then Info.Style else "Progress",
            Value = Info.Value or 0,
            StartedAt = os.clock(),
            Description = Info.Description or "",
            Icon = Info.Icon or "activity",
            Progress = math.clamp(Info.Progress or 0, 0, 1),
            Completed = false,
            Destroyed = false,
        }

        function Activity:SetStyle(Style)
            if Activity.Completed or Activity.Destroyed or not ActivityStyles[Style] then return end
            Activity.Style = Style
            if Activities[1] == Activity then RefreshActivity() end
        end

        function Activity:SetValue(Value)
            if Activity.Completed or Activity.Destroyed then return end
            Activity.Value = Value
            if Activities[1] == Activity then RefreshActivity() end
        end

        function Activity:SetProgress(Value)
            if Activity.Completed or Activity.Destroyed then return end
            Activity.Progress = math.clamp(Value, 0, 1)
            if Activities[1] == Activity then RefreshActivity() end
        end

        function Activity:SetDescription(Text)
            if Activity.Completed or Activity.Destroyed then return end
            Activity.Description = Text
            if Activities[1] == Activity then RefreshActivity() end
        end

        function Activity:Destroy()
            if Activity.Destroyed then return end
            Activity.Destroyed = true
            local Index = table.find(Activities, Activity)
            if Index then
                table.remove(Activities, Index)
                RefreshActivity()
            end
        end
        Activity.Cancel = Activity.Destroy

        function Activity:Complete(Message)
            if Activity.Completed or Activity.Destroyed then return end
            Activity.Completed = true
            Activity.CompletedAt = os.clock()
            Activity.Progress = 1
            Activity.Description = Message or "Complete"
            if Activities[1] == Activity then
                RefreshActivity()
                task.delay(1.5, Activity.Destroy, Activity)
            else
                Activity:Destroy()
            end
            Library:SafeCallback(Info.OnComplete, Activity)
        end

        table.insert(Activities, Activity)
        RefreshActivity()
        return Activity
    end

    Library:OnUnload(function()
        Library.RenderActivity = nil
        for _, Activity in Activities do
            Activity.Destroyed = true
        end
        table.clear(Activities)
    end)

    function Funcs:AddProgressTracker(Info)
        if self.Destroyed then return nil end
        Info = Info or {}
        local Parent = self
        local Maximum = Info.Max or 1
        assert(Maximum > 0, "Progress tracker Max must be positive")
        local Tracker = {
            Type = "ProgressTracker",
            Text = Info.Text or "Progress",
            Description = Info.Description or "",
            Max = Maximum,
            Value = 0,
            Progress = 0,
            Visible = Info.Visible ~= false,
            Completed = false,
            Destroyed = false,
        }
        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 48),
            Visible = Tracker.Visible,
            Parent = Parent.Container,
        })
        Tracker.Holder = Holder
        local function Label(Y, Width, Right)
            return New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(Right and 1 or 0, Right and -Width or 0, 0, Y),
                Size = UDim2.new(Right and 0 or 1, Right and Width or -Width, 0, 16),
                Text = "",
                TextSize = Y == 0 and 13 or 12,
                TextColor3 = Y == 0 and "FontColor" or "MutedFontColor",
                TextXAlignment = Right and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                RichText = false,
                Parent = Holder,
            })
        end
        local Title, Percent = Label(0, 48, false), Label(0, 46, true)
        local Detail, Remaining = Label(31, 94, false), Label(31, 92, true)
        Title.Text = Tracker.Text
        local Track = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            Position = UDim2.fromOffset(0, 21),
            Size = UDim2.new(1, 0, 0, 6),
            Parent = Holder,
        })
        local Fill = New("Frame", {
            BackgroundColor3 = "AccentColor",
            Size = UDim2.fromScale(0, 1),
            Parent = Track,
        })
        for _, Frame in { Track, Fill } do
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Frame })
        end
        local Marks = {}
        for _, Mark in Info.Milestones or {} do
            if Mark > 0 and Mark <= Maximum and not table.find(Marks, Mark) then
                table.insert(Marks, Mark)
                if Mark < Maximum then
                    New("Frame", {
                        BackgroundColor3 = "BackgroundColor",
                        Position = UDim2.new(Mark / Maximum, -1, 0, 0),
                        Size = UDim2.new(0, 2, 1, 0),
                        ZIndex = 2,
                        Parent = Track,
                    })
                end
            end
        end
        table.sort(Marks)
        local Started, Initial, Activity, FillTween
        local Reached = {}

        local function Render(Instant)
            local Fraction = Tracker.Progress
            Percent.Text = tostring(math.floor(Fraction * 100)) .. "%"
            Detail.Text = if Tracker.Description ~= "" then Tracker.Description
                elseif Maximum ~= 1 then string.format("%g / %g", Tracker.Value, Maximum) else ""
            Remaining.Text = ""
            if Tracker.Completed then
                Remaining.Text = "Complete"
            elseif Info.ShowETA ~= false and Tracker.Value > Initial then
                local ETA = (os.clock() - Started) * (Maximum - Tracker.Value) / (Tracker.Value - Initial)
                Remaining.Text = string.format("%d:%02d left", math.floor(ETA / 60), math.floor(ETA % 60))
            end
            StopTween(FillTween, true)
            FillTween = nil
            local Size = UDim2.fromScale(Fraction, 1)
            if Instant then
                Fill.Size = Size
            else
                FillTween = TweenService:Create(Fill, Library.TweenInfo, { Size = Size })
                FillTween:Play()
            end
            if Activity then
                if Activity.Style == "Counter" then
                    Activity:SetValue(Tracker.Value)
                end
                Activity:SetDescription(if Activity.Style == "Counter" then Tracker.Description else Detail.Text)
                if Tracker.Completed then
                    Activity:Complete("Complete")
                else
                    Activity:SetProgress(Fraction)
                end
            end
        end

        function Tracker:SetValue(Value)
            if Tracker.Destroyed or Tracker.Completed then return end
            Tracker.Value = math.clamp(Value, 0, Maximum)
            Tracker.Progress = Tracker.Value / Maximum
            Tracker.Completed = Tracker.Value == Maximum
            Render(false)
            local Finished = Tracker.Completed
            for _, Mark in Marks do
                if Tracker.Value >= Mark and not Reached[Mark] then
                    Reached[Mark] = true
                    Library:SafeCallback(Info.OnMilestone, Mark, Tracker)
                end
            end
            if Finished then Library:SafeCallback(Info.OnComplete, Tracker) end
        end

        function Tracker:SetProgress(Fraction)
            Tracker:SetValue(Fraction * Maximum)
        end

        function Tracker:Advance(Amount)
            Tracker:SetValue(Tracker.Value + (Amount or 1))
        end

        function Tracker:Complete()
            Tracker:SetValue(Maximum)
        end

        function Tracker:SetDescription(Text)
            if Tracker.Destroyed then return end
            Tracker.Description = Text
            Render(true)
        end

        function Tracker:Reset(Value)
            if Tracker.Destroyed then return end
            if Activity then Activity:Destroy() end
            Initial = math.clamp(Value or 0, 0, Maximum)
            Started = os.clock()
            Tracker.Value = Initial
            Tracker.Progress = Initial / Maximum
            Tracker.Completed = Initial == Maximum
            table.clear(Reached)
            for _, Mark in Marks do
                if Mark <= Initial then Reached[Mark] = true end
            end
            if Info.LiveActivity then
                Activity = Library:CreateActivity({
                    Title = Tracker.Text, Icon = Info.Icon,
                    Style = if Info.LiveActivity == true then "Progress" else Info.LiveActivity,
                })
            end
            Render(true)
        end

        function Tracker:SetVisible(Visible)
            Tracker.Visible = Visible
            Holder.Visible = Visible
            Parent:Resize()
        end

        function Tracker:Destroy()
            if Tracker.Destroyed then return end
            Tracker.Destroyed = true
            if Activity then Activity:Destroy() end
            StopTween(FillTween, true)
            Holder:Destroy()
            RemoveFromParentList(Parent, "Elements", Tracker)
            if not Parent.Destroyed then Parent:Resize() end
        end

        table.insert(Parent.Elements, Tracker)
        Tracker:Reset(Info.Value)
        Parent:Resize()
        return Tracker
    end

    --// Inline Callout: compact Info / Success / Warning / Error tinted box inside a groupbox \\--
    local CalloutVariants = {
        info = {
            Name = "Info",
            Icons = { "info", "circle-alert" },
            Color = function(): Color3
                return Library.Scheme.AccentColor
            end,
        },
        success = {
            Name = "Success",
            Icons = { "circle-check", "check-circle", "check" },
            Color = function(): Color3
                return Color3.fromRGB(34, 197, 94)
            end,
        },
        warning = {
            Name = "Warning",
            Icons = { "triangle-alert", "alert-triangle", "circle-alert" },
            Color = function(): Color3
                return Color3.fromRGB(245, 158, 11)
            end,
        },
        error = {
            Name = "Error",
            Icons = { "circle-x", "x-circle", "octagon-alert", "x" },
            Color = function(): Color3
                return Library.Scheme.RedColor
            end,
        },
    }
    local CalloutAliases = {
        note = "info",
        tip = "info",
        ok = "success",
        warn = "warning",
        caution = "warning",
        danger = "error",
        fail = "error",
        failure = "error",
    }

    local function ResolveCalloutVariant(Kind: any)
        local Key = if typeof(Kind) == "string" then string.lower(Kind) else "info"
        Key = CalloutAliases[Key] or Key
        return CalloutVariants[Key] or CalloutVariants.info
    end

    function Funcs:AddCallout(...)
        if self.Destroyed then return nil end

        local First, Second = ...
        local Idx = nil
        local Info
        if typeof(First) == "string" and typeof(Second) == "table" then
            Idx = First
            Info = Second
        elseif typeof(First) == "table" then
            Info = First
        else
            Info = { Text = First, Type = Second }
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Callout = {
            Connections = {},
            Destroyed = false,

            Title = if typeof(Info.Title) == "string" and Info.Title ~= "" then Info.Title else nil,
            Text = if Info.Text ~= nil then tostring(Info.Text) else "",
            Variant = ResolveCalloutVariant(Info.Type or Info.Variant or Info.Kind).Name,
            Color = if typeof(Info.Color) == "Color3" then Info.Color else nil,
            Icon = Info.Icon,
            RichText = Info.RichText == true,

            Visible = Info.Visible ~= false,
            Type = "Callout",

            Parent = Groupbox,
        }

        local PadX = 9
        local IconSize = 14
        local IconGap = 7

        local function GetTint(): Color3
            return Callout.Color or ResolveCalloutVariant(Callout.Variant).Color()
        end
        local function GetBackground(): Color3
            return Library.Scheme.MainColor:Lerp(GetTint(), 0.1)
        end
        local function GetOutline(): Color3
            return Library.Scheme.OutlineColor:Lerp(GetTint(), 0.5)
        end

        local Holder = New("Frame", {
            BackgroundColor3 = GetBackground,
            Size = UDim2.new(1, 0, 0, 30),
            Visible = Callout.Visible,
            Parent = Container,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Holder,
            })
        )
        local Stroke = New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = GetOutline,
            Parent = Holder,
        })

        local TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Size = UDim2.new(1, 0, 0, 14),
            Text = Callout.Title or "",
            TextColor3 = GetTint,
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local BodyLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "Font",
            RichText = Callout.RichText,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Callout.Text,
            TextColor3 = "FontColor",
            TextSize = 12,
            TextTransparency = 0.15,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            Parent = Holder,
        })

        local IconObj: GuiObject? = nil

        local function BuildIcon()
            if IconObj then
                IconObj:Destroy()
                IconObj = nil
            end

            if Callout.Icon == false then
                return
            end

            local Asset = nil
            if typeof(Callout.Icon) == "string" and Callout.Icon ~= "" then
                Asset = Library:GetCustomIcon(Callout.Icon)
            end
            if not Asset then
                Asset = FindIcon(ResolveCalloutVariant(Callout.Variant).Icons)
            end
            if not Asset then
                return
            end

            IconObj = Library:CreateIcon(Asset, {
                BackgroundTransparency = 1,
                ImageColor3 = GetTint,
                Position = UDim2.fromOffset(PadX, 8),
                Size = UDim2.fromOffset(IconSize, IconSize),
                Parent = Holder,
            })
        end

        --// Re-apply tint-derived colors right away (registry handles later theme changes)
        local function Paint()
            local Tint = GetTint()
            Holder.BackgroundColor3 = GetBackground()
            Stroke.Color = GetOutline()
            TitleLabel.TextColor3 = Tint
            if IconObj then
                SetIconProperties(IconObj, { ImageColor3 = GetTint })
            end
        end

        function Callout:Display()
            if Callout.Destroyed then
                return
            end

            local HasTitle = Callout.Title ~= nil
            local HasBody = Callout.Text ~= ""
            local TextX = if IconObj then PadX + IconSize + IconGap else PadX
            local TextWidth = Holder.AbsoluteSize.X / Library.DPIScale - TextX - PadX

            TitleLabel.Visible = HasTitle
            TitleLabel.Text = Callout.Title or ""
            TitleLabel.Position = UDim2.fromOffset(TextX, 8)
            TitleLabel.Size = UDim2.new(1, -(TextX + PadX), 0, 14)

            local BodyY = if HasTitle then 25 else 8
            local BodyHeight = 0
            if HasBody then
                if TextWidth > 0 then
                    local Measure = if Callout.RichText then StripRichText(Callout.Text) else Callout.Text
                    local _, Y = Library:GetTextBounds(Measure, BodyLabel.FontFace, BodyLabel.TextSize, TextWidth)
                    BodyHeight = math.max(Y, 14)
                else
                    BodyHeight = 14
                end
            end

            BodyLabel.Visible = HasBody
            BodyLabel.Text = Callout.Text
            BodyLabel.Position = UDim2.fromOffset(TextX, BodyY)
            BodyLabel.Size = UDim2.new(1, -(TextX + PadX), 0, BodyHeight)

            local Height = if HasBody then BodyY + BodyHeight + 8 else 30
            Holder.Size = UDim2.new(1, 0, 0, math.max(Height, 30))

            if IconObj then
                IconObj.Position = UDim2.fromOffset(PadX, 8)
            end
        end

        function Callout:SetText(Text: string?)
            Callout.Text = if Text ~= nil then tostring(Text) else ""
            Callout:Display()
            Groupbox:Resize()
        end

        function Callout:SetTitle(Title: string?)
            Callout.Title = if typeof(Title) == "string" and Title ~= "" then Title else nil
            Callout:Display()
            Groupbox:Resize()
        end

        function Callout:SetVariant(Kind: string)
            Callout.Variant = ResolveCalloutVariant(Kind).Name
            BuildIcon()
            Paint()
            Callout:Display()
            Groupbox:Resize()
        end
        Callout.SetType = Callout.SetVariant

        function Callout:SetColor(Color: Color3?)
            Callout.Color = if typeof(Color) == "Color3" then Color else nil
            Paint()
        end

        function Callout:SetIcon(Icon: string | boolean | nil)
            Callout.Icon = Icon
            BuildIcon()
            Paint()
            Callout:Display()
            Groupbox:Resize()
        end

        --// One call for live previews: Callout:Set("Warning", "Rule overlaps 'Sell'", "Conflict")
        function Callout:Set(Kind: string?, Text: string?, Title: string?)
            if Kind ~= nil then
                Callout.Variant = ResolveCalloutVariant(Kind).Name
                BuildIcon()
                Paint()
            end
            if Text ~= nil then
                Callout.Text = tostring(Text)
            end
            if Title ~= nil then
                Callout.Title = if Title ~= "" then Title else nil
            end
            Callout:Display()
            Groupbox:Resize()
        end

        function Callout:SetVisible(Visible: boolean)
            Callout.Visible = Visible == true
            Holder.Visible = Callout.Visible
            if Callout.Visible then
                Callout:Display()
            end
            Groupbox:Resize()
        end

        function Callout:Destroy()
            if Callout.Destroyed then
                return
            end
            Callout.Destroyed = true

            for _, Connection in Callout.Connections do
                Connection:Disconnect()
            end

            if Holder then
                Holder:Destroy()
            end

            RemoveFromParentList(Groupbox, "Elements", Callout)
            if Idx and Library.Callouts[Idx] == Callout then
                Library.Callouts[Idx] = nil
            end

            if not Groupbox.Destroyed then
                Groupbox:Resize()
            end
        end

        BuildIcon()
        Callout:Display()

        local LastWidth = Holder.AbsoluteSize.X
        table.insert(Callout.Connections, Holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if Holder.AbsoluteSize.X == LastWidth then
                return
            end
            LastWidth = Holder.AbsoluteSize.X

            Callout:Display()
            Groupbox:Resize()
        end))

        Groupbox:Resize()

        Callout.Holder = Holder
        table.insert(Groupbox.Elements, Callout)

        if Idx then
            Library.Callouts[Idx] = Callout
        end

        return Callout
    end

    Funcs.AddAlert = Funcs.AddCallout

    --// Inline collapsible section: a header inside a groupbox that hides/shows its own elements \\--
    function Funcs:AddSection(...)
        if self.Destroyed then return nil end

        local First, Second = ...
        local Info
        if typeof(First) == "table" then
            Info = First
        else
            Info = if typeof(Second) == "table" then Second else {}
            Info.Text = Info.Text or First
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Expanded = true
        if typeof(Info.Expanded) == "boolean" then
            Expanded = Info.Expanded
        elseif typeof(Info.Collapsed) == "boolean" then
            Expanded = not Info.Collapsed
        elseif typeof(Info.Default) == "boolean" then
            Expanded = Info.Default
        end

        local HeaderHeight = 24
        local ContentGap = 6
        local Indent = math.max(tonumber(Info.Indent) or 8, 0)
        local ChevronTweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, HeaderHeight),
            Parent = Container,
        })

        local Header = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "MainColor",
            Size = UDim2.new(1, 0, 0, HeaderHeight),
            Text = "",
            Parent = Holder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Header,
            })
        )
        local HeaderStroke = New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = "OutlineColor",
            Parent = Header,
        })

        local Chevron = Library:CreateIcon(Library:GetIcon("chevron-down"), {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            ImageColor3 = "FontColor",
            ImageTransparency = 0.25,
            Position = UDim2.new(0, 14, 0.5, 0),
            Rotation = if Expanded then 0 else -90,
            Size = UDim2.fromOffset(12, 12),
            Parent = Header,
        })

        local TextX = 26
        if typeof(Info.Icon) == "string" and Info.Icon ~= "" then
            local Asset = Library:GetCustomIcon(Info.Icon)
            if Asset then
                Library:CreateIcon(Asset, {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundTransparency = 1,
                    ImageColor3 = "FontColor",
                    ImageTransparency = 0.2,
                    Position = UDim2.new(0, TextX, 0.5, 0),
                    Size = UDim2.fromOffset(13, 13),
                    Parent = Header,
                })
                TextX += 19
            end
        end

        local TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.fromOffset(TextX, 0),
            Size = UDim2.new(1, -(TextX + 8), 1, 0),
            Text = tostring(Info.Text or Info.Name or Info.Title or "Section"),
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Header,
        })

        --// Optional short right-aligned hint, e.g. "3 active"
        local HintLabel = New("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundTransparency = 1,
            FontFace = "Font",
            Position = UDim2.new(1, -8, 0, 0),
            Size = UDim2.new(0.45, 0, 1, 0),
            Text = "",
            TextColor3 = "MutedFontColor",
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Right,
            Visible = false,
            Parent = Header,
        })

        local Guide = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(math.floor(Indent / 2) - 1, HeaderHeight + ContentGap),
            Size = UDim2.new(0, 1, 0, 0),
            Visible = Indent >= 4,
            Parent = Holder,
        })

        local Content = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(Indent, HeaderHeight + ContentGap),
            Size = UDim2.new(1, -Indent, 0, 0),
            Parent = Holder,
        })
        local ContentList = New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Content,
        })

        local Section = {
            Type = "Section",

            Connections = {},
            Destroyed = false,

            Text = TitleLabel.Text,
            SearchName = TitleLabel.Text,
            Hint = nil,
            Expanded = Expanded,
            SearchExpanded = false,
            Callback = Info.Callback,

            --// Depbox-compatible fields so search, dependency boxes and nested elements just work
            Visible = Info.Visible ~= false,
            Holder = Holder,
            Container = Content,
            Tab = Groupbox.Tab,
            BoxHolder = Groupbox.BoxHolder,
            RefreshBoxHolderLayout = Groupbox.RefreshBoxHolderLayout,

            Elements = {},
            DependencyBoxes = {},

            Parent = Groupbox,
        }

        Holder.Visible = Section.Visible

        local ChevronTween = nil
        local function SyncChevron(Animate: boolean?)
            local Open = Section.Expanded or Section.SearchExpanded
            local Target = if Open then 0 else -90
            if ChevronTween then
                StopTween(ChevronTween, true)
                ChevronTween = nil
            end
            if Animate then
                ChevronTween = TweenService:Create(Chevron, ChevronTweenInfo, { Rotation = Target })
                ChevronTween:Play()
            else
                Chevron.Rotation = Target
            end
        end

        function Section:Resize()
            if Section.Destroyed then
                return
            end

            local Open = Section.Expanded or Section.SearchExpanded
            local ContentHeight = ContentList.AbsoluteContentSize.Y / Library.DPIScale
            local ShowBody = Open and ContentHeight > 0

            Content.Visible = Open
            Content.Size = UDim2.new(1, -Indent, 0, ContentHeight)
            Guide.Size = UDim2.new(0, 1, 0, ContentHeight)
            Guide.Visible = ShowBody and Indent >= 4
            Holder.Size = UDim2.new(1, 0, 0, HeaderHeight + (if ShowBody then ContentGap + ContentHeight else 0))

            Groupbox:Resize()
        end

        function Section:SetExpanded(State: boolean, SkipCallback: boolean?)
            State = State == true
            if Section.Expanded == State then
                return
            end

            Section.Expanded = State
            SyncChevron(true)
            Section:Resize()
            --// Layout of freshly shown children settles a frame later
            task.defer(Section.Resize, Section)

            if not SkipCallback then
                Library:SafeCallback(Section.Callback, State)
            end
        end

        function Section:SetCollapsed(State: boolean, SkipCallback: boolean?)
            Section:SetExpanded(not State, SkipCallback)
        end

        function Section:Toggle()
            Section:SetExpanded(not Section.Expanded)
        end

        function Section:IsExpanded(): boolean
            return Section.Expanded
        end

        function Section:OnToggled(Func)
            Section.Callback = Func
            return Section
        end

        --// Search temporarily opens a collapsed section that holds matches (see CheckDepbox)
        function Section:SetSearchExpanded(State: boolean, NoResize: boolean?)
            State = State == true
            if Section.SearchExpanded == State then
                return
            end

            Section.SearchExpanded = State
            SyncChevron(false)
            if not NoResize then
                Section:Resize()
            end
        end

        function Section:SetText(Text: string)
            Section.Text = tostring(Text or "")
            Section.SearchName = Section.Text
            TitleLabel.Text = Section.Text
        end
        Section.SetTitle = Section.SetText

        function Section:SetHint(Hint: string?)
            Section.Hint = if typeof(Hint) == "string" and Hint ~= "" then Hint else nil
            HintLabel.Text = Section.Hint or ""
            HintLabel.Visible = Section.Hint ~= nil
            TitleLabel.Size = UDim2.new(if Section.Hint then 0.55 else 1, -(TextX + 8), 1, 0)
        end

        function Section:SetVisible(Visible: boolean)
            Section.Visible = Visible == true
            Holder.Visible = Section.Visible
            Section:Resize()
        end

        --// Dependency-box style refresh hook; sections have no dependencies of their own
        function Section:Update()
            Section:Resize()
        end

        table.insert(Section.Connections, Header.MouseButton1Click:Connect(function()
            Section:SetExpanded(not Section.Expanded)
        end))
        table.insert(Section.Connections, Header.MouseEnter:Connect(function()
            TweenService:Create(Header, Library.HoverTweenInfo, {
                BackgroundColor3 = GetSchemeValue("HoverColor"),
            }):Play()
            TweenService:Create(HeaderStroke, Library.HoverTweenInfo, {
                Color = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end))
        table.insert(Section.Connections, Header.MouseLeave:Connect(function()
            TweenService:Create(Header, Library.HoverTweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
            TweenService:Create(HeaderStroke, Library.HoverTweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))
        table.insert(Section.Connections, ContentList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            Section:Resize()
        end))

        setmetatable(Section, BaseGroupbox)

        function Section:Destroy()
            if Section.Destroyed then
                return
            end
            Section.Destroyed = true

            if ChevronTween then
                StopTween(ChevronTween, true)
                ChevronTween = nil
            end

            for _, Connection in Section.Connections do
                Connection:Disconnect()
            end

            for _, Element in Section.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(Section.Elements)

            for _, SubBox in Section.DependencyBoxes do
                if SubBox.Destroy then
                    SubBox:Destroy()
                end
            end
            table.clear(Section.DependencyBoxes)

            if Holder then
                Holder:Destroy()
            end

            RemoveFromParentList(Groupbox, "DependencyBoxes", Section)
            if not Groupbox.Destroyed then
                Groupbox:Resize()
            end
        end

        if typeof(Info.Hint) == "string" then
            Section:SetHint(Info.Hint)
        end

        --// Sections live in the parent's DependencyBoxes so search descends into them
        table.insert(Groupbox.DependencyBoxes, Section)
        SyncChevron(false)
        Section:Resize()

        return Section
    end

    Funcs.AddAccordion = Funcs.AddSection

    --// Scrollable data table: column headers, optional row click and per-row action button \\--
    function Funcs:AddTable(Idx, Info)
        if self.Destroyed then return nil end

        if typeof(Idx) == "table" and Info == nil then
            Info = Idx
            Idx = nil
        end
        Info = if typeof(Info) == "table" then Info else {}

        local Groupbox = self
        local Container = Groupbox.Container

        local RowHeight = math.max(tonumber(Info.RowHeight) or 22, 16)
        local HeaderRowHeight = 22
        local CellPad = 6

        local DataTable = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Description = Info.Description,
            Columns = {},
            Rows = {},
            MaxRows = math.max(tonumber(Info.MaxRows) or 6, 1),
            MaxEntries = if tonumber(Info.MaxEntries) then math.max(math.floor(tonumber(Info.MaxEntries) :: number), 1) else nil,
            Placeholder = tostring(Info.Placeholder or Info.EmptyText or "No entries"),
            AutoScroll = Info.AutoScroll == true,
            Striped = Info.Striped ~= false,
            ShowHeader = Info.ShowHeader ~= false,
            Wrap = Info.Wrap ~= false,
            OnRowClick = Info.OnRowClick or Info.Callback,
            Action = if typeof(Info.Action) == "table" then Info.Action else nil,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Disabled = Info.Disabled == true,
            Visible = Info.Visible ~= false,

            Type = "Table",
        }

        local HasText = typeof(Info.Text) == "string" and Info.Text ~= ""
        local HasDesc = typeof(Info.Description) == "string" and Info.Description ~= ""
        local function GetTitleHeight(): number
            return (if HasText then 16 else 0) + (if HasDesc then 14 else 0) + (if HasText or HasDesc then 4 else 0)
        end

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 60),
            Visible = DataTable.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Size = UDim2.new(1, 0, 0, 14),
            Text = Info.Text or "",
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = HasText,
            Parent = Holder,
        })

        local DescLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "Font",
            Position = UDim2.fromOffset(0, if HasText then 15 else 0),
            Size = UDim2.new(1, 0, 0, 13),
            Text = Info.Description or "",
            TextColor3 = "MutedFontColor",
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = HasDesc,
            Parent = Holder,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 40),
            Parent = Holder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )

        local HeaderFrame = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0.5,
            Size = UDim2.new(1, 0, 0, HeaderRowHeight),
            Parent = Box,
        })
        local HeaderLine = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "InlineColor",
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 1),
            Parent = HeaderFrame,
        })

        local Scroller = New("ScrollingFrame", {
            BackgroundTransparency = 1,
            CanvasSize = UDim2.fromOffset(0, 0),
            Position = UDim2.fromOffset(0, HeaderRowHeight),
            ScrollBarImageColor3 = "FontColor",
            ScrollBarImageTransparency = 0.6,
            ScrollBarThickness = 2,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Size = UDim2.new(1, 0, 0, RowHeight),
            Parent = Box,
        })

        local EmptyLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, RowHeight),
            Text = DataTable.Placeholder,
            TextColor3 = "MutedFontColor",
            TextSize = 12,
            Visible = true,
            Parent = Scroller,
        })

        if typeof(Info.Tooltip) == "string" or typeof(Info.DisabledTooltip) == "string" then
            DataTable.TooltipTable = Library:AddTooltip(Info.Tooltip, Info.DisabledTooltip, Holder)
        end

        local Entries = {}
        local HeaderCells = {}
        local ActionWidth = 0

        local function NormalizeColumns(Columns: any): { any }
            local Result = {}
            if typeof(Columns) ~= "table" then
                return Result
            end

            for Index, Column in Columns do
                if typeof(Column) == "string" then
                    Column = { Name = Column }
                end
                if typeof(Column) ~= "table" then
                    continue
                end

                local Name = tostring(Column.Name or Column.Text or Column.Title or Column.Key or ("Column " .. tostring(Index)))
                local Align = if typeof(Column.Align) == "string" then string.lower(Column.Align) else "left"

                table.insert(Result, {
                    Name = Name,
                    Key = if Column.Key ~= nil then Column.Key else Name,
                    Index = #Result + 1,
                    Width = if tonumber(Column.Width) then math.max(tonumber(Column.Width) :: number, 12) else nil,
                    Weight = math.max(tonumber(Column.Weight) or 1, 0.01),
                    Align = if Align == "right"
                        then Enum.TextXAlignment.Right
                        elseif Align == "center" then Enum.TextXAlignment.Center
                        else Enum.TextXAlignment.Left,
                    Format = if typeof(Column.Format) == "function" then Column.Format else nil,
                    Color = Column.Color,
                    PosScale = 0,
                    PosOffset = 0,
                    SizeScale = 0,
                    SizeOffset = 0,
                })
            end

            return Result
        end

        local function ComputeActionWidth()
            local Action = DataTable.Action
            if not Action then
                ActionWidth = 0
                return
            end

            if typeof(Action.Width) == "number" then
                ActionWidth = Action.Width
            elseif typeof(Action.Text) == "string" and Action.Text ~= "" then
                local X = Library:GetTextBounds(Action.Text, Library.Scheme.Font, 11)
                ActionWidth = math.ceil(X) + 16
            else
                ActionWidth = 26
            end
        end

        --// Fixed-width columns take pixels, the rest share what's left by Weight (pure UDim math, no resize hooks)
        local function ComputeGeometry()
            local FixedTotal = ActionWidth
            local WeightTotal = 0
            for _, Column in DataTable.Columns do
                if Column.Width then
                    FixedTotal += Column.Width
                else
                    WeightTotal += Column.Weight
                end
            end

            local Scale, Offset = 0, 0
            for _, Column in DataTable.Columns do
                local WidthScale, WidthOffset = 0, 0
                if Column.Width then
                    WidthOffset = Column.Width
                elseif WeightTotal > 0 then
                    local Fraction = Column.Weight / WeightTotal
                    WidthScale = Fraction
                    WidthOffset = -FixedTotal * Fraction
                end

                Column.PosScale, Column.PosOffset = Scale, Offset
                Column.SizeScale, Column.SizeOffset = WidthScale, WidthOffset
                Scale += WidthScale
                Offset += WidthOffset
            end
        end

        local function CellPosition(Column): UDim2
            return UDim2.new(Column.PosScale, Column.PosOffset + CellPad, 0, 0)
        end
        local function CellSize(Column): UDim2
            return UDim2.new(Column.SizeScale, Column.SizeOffset - CellPad * 2, 1, 0)
        end

        local function GetCellValue(Row: any, Column): any
            if typeof(Row) ~= "table" then
                return if Column.Index == 1 then Row else nil
            end

            local Value = Row[Column.Key]
            if Value == nil then
                Value = Row[Column.Index]
            end
            return Value
        end

        local function FormatCell(Row: any, Column): (string, any)
            local Value = GetCellValue(Row, Column)
            local Text
            if Column.Format then
                Text = Library:SafeCallback(Column.Format, Value, Row)
            end
            if Text == nil then
                Text = if Value == nil then "" else Value
            end

            local Color = "FontColor"
            if typeof(Column.Color) == "Color3" then
                Color = Column.Color
            elseif typeof(Column.Color) == "function" then
                local Result = Library:SafeCallback(Column.Color, Value, Row)
                if typeof(Result) == "Color3" then
                    Color = Result
                end
            end

            return tostring(Text), Color
        end

        local function BuildHeader()
            for _, Cell in HeaderCells do
                Cell:Destroy()
            end
            table.clear(HeaderCells)

            for _, Column in DataTable.Columns do
                table.insert(HeaderCells, New("TextLabel", {
                    BackgroundTransparency = 1,
                    FontFace = "FontMedium",
                    Position = CellPosition(Column),
                    Size = CellSize(Column),
                    Text = Column.Name,
                    TextColor3 = "MutedFontColor",
                    TextSize = 11,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Column.Align,
                    Parent = HeaderFrame,
                }))
            end
        end

        local TotalHeight = 0
        local function UpdateHeight()
            local Count = #Entries
            local ScrollHeight = math.clamp(if Count == 0 then RowHeight else TotalHeight, RowHeight, DataTable.MaxRows * RowHeight)
            local HeaderSize = if DataTable.ShowHeader then HeaderRowHeight else 0
            local BoxHeight = HeaderSize + ScrollHeight

            HeaderFrame.Visible = DataTable.ShowHeader
            Scroller.Position = UDim2.fromOffset(0, HeaderSize)
            Scroller.Size = UDim2.new(1, 0, 0, ScrollHeight)
            Scroller.CanvasSize = UDim2.fromOffset(0, math.max(TotalHeight, RowHeight))
            Box.Size = UDim2.new(1, 0, 0, BoxHeight)
            Holder.Size = UDim2.new(1, 0, 0, GetTitleHeight() + BoxHeight)
            EmptyLabel.Visible = Count == 0

            Groupbox:Resize()
        end

        --// Wrapped rows grow to fit their tallest cell
        local function MeasureEntry(Entry)
            if not DataTable.Wrap then
                Entry.Height = RowHeight
                return
            end

            local BoxWidth = Box.AbsoluteSize.X / math.max(Library.DPIScale, 0.01)
            if BoxWidth <= 0 then
                BoxWidth = 300
            end
            BoxWidth -= 2

            local Tallest = 0
            for Index, Column in DataTable.Columns do
                local Cell = Entry.Cells[Index]
                if not Cell or Cell.Text == "" then
                    continue
                end

                local CellWidth = math.max(Column.SizeScale * BoxWidth + Column.SizeOffset - CellPad * 2, 8)
                local Ok, _, Height = pcall(Library.GetTextBounds, Library, Cell.Text, Cell.FontFace, Cell.TextSize, CellWidth)
                if Ok then
                    Tallest = math.max(Tallest, Height)
                end
            end

            Entry.Height = math.max(RowHeight, Tallest + 8)
        end

        local function StyleEntry(Entry, Hovered: boolean?)
            local Striped = DataTable.Striped and Entry.Index % 2 == 0
            local Clickable = typeof(DataTable.OnRowClick) == "function" and not DataTable.Disabled
            local Transparency = if Hovered and Clickable then 0 elseif Striped then 0.55 else 1

            TweenService:Create(Entry.Frame, Library.HoverTweenInfo, {
                BackgroundColor3 = if Hovered and Clickable then GetSchemeValue("HoverColor") else Library.Scheme.BackgroundColor,
                BackgroundTransparency = Transparency,
            }):Play()

            for _, Cell in Entry.Cells do
                Cell.TextTransparency = if DataTable.Disabled then 0.6 else 0
            end
        end

        local function LayoutEntries()
            local Y = 0
            for Index, Entry in Entries do
                Entry.Index = Index
                Entry.Frame.Position = UDim2.fromOffset(0, Y)
                Entry.Frame.Size = UDim2.new(1, -2, 0, Entry.Height or RowHeight)
                Y += Entry.Height or RowHeight
                StyleEntry(Entry, Entry.Hovered)
            end
            TotalHeight = Y
        end

        local function FillEntry(Entry)
            for Index, Column in DataTable.Columns do
                local Cell = Entry.Cells[Index]
                if not Cell then
                    continue
                end

                local Text, Color = FormatCell(Entry.Data, Column)
                Cell.Text = Text
                FillInstance({ TextColor3 = Color }, Cell)
            end
            MeasureEntry(Entry)
        end

        local function DestroyEntry(Entry)
            for _, Connection in Entry.Connections do
                Connection:Disconnect()
            end
            if Entry.Frame then
                Entry.Frame:Destroy()
            end
        end

        local function CreateEntry(Data: any)
            local Clickable = typeof(DataTable.OnRowClick) == "function"
            local Frame = New(if Clickable then "TextButton" else "Frame", {
                BackgroundColor3 = "BackgroundColor",
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -2, 0, RowHeight),
                Parent = Scroller,
            })
            if Clickable then
                Frame.AutoButtonColor = false
                Frame.Text = ""
            end

            local Entry = {
                Data = Data,
                Frame = Frame,
                Cells = {},
                Connections = {},
                Hovered = false,
                Index = 0,
            }

            for _, Column in DataTable.Columns do
                table.insert(Entry.Cells, New("TextLabel", {
                    BackgroundTransparency = 1,
                    FontFace = "Font",
                    Position = CellPosition(Column),
                    Size = CellSize(Column),
                    Text = "",
                    TextSize = 12,
                    TextTruncate = if DataTable.Wrap then Enum.TextTruncate.None else Enum.TextTruncate.AtEnd,
                    TextWrapped = DataTable.Wrap,
                    TextXAlignment = Column.Align,
                    Parent = Frame,
                }))
            end
            FillEntry(Entry)

            if Clickable then
                table.insert(Entry.Connections, Frame.MouseEnter:Connect(function()
                    Entry.Hovered = true
                    StyleEntry(Entry, true)
                end))
                table.insert(Entry.Connections, Frame.MouseLeave:Connect(function()
                    Entry.Hovered = false
                    StyleEntry(Entry, false)
                end))

                table.insert(Entry.Connections, (Frame :: TextButton).MouseButton1Click:Connect(function()
                    if DataTable.Disabled or DataTable.Destroyed then
                        return
                    end
                    Library:SafeCallback(DataTable.OnRowClick, Entry.Data, Entry.Index)
                end))
            end

            local Action = DataTable.Action
            if Action then
                local IsRisky = Action.Risky == true
                local ActionButton = New("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    AutoButtonColor = false,
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -3, 0.5, 0),
                    Size = UDim2.fromOffset(ActionWidth - 6, RowHeight - 6),
                    Text = if typeof(Action.Text) == "string" and not Action.Icon then Action.Text else "",
                    TextColor3 = if IsRisky then "RedColor" else "FontColor",
                    TextSize = 11,
                    ZIndex = 3,
                    Parent = Frame,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(0, 4),
                    Parent = ActionButton,
                })
                local ActionStroke = New("UIStroke", {
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Color = "OutlineColor",
                    Transparency = 0.4,
                    Parent = ActionButton,
                })

                if typeof(Action.Icon) == "string" then
                    local Asset = Library:GetCustomIcon(Action.Icon)
                    if Asset then
                        Library:CreateIcon(Asset, {
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            BackgroundTransparency = 1,
                            ImageColor3 = if IsRisky then "RedColor" else "FontColor",
                            ImageTransparency = 0.15,
                            Position = UDim2.fromScale(0.5, 0.5),
                            Size = UDim2.fromOffset(12, 12),
                            ZIndex = 3,
                            Parent = ActionButton,
                        })
                    end
                end

                if typeof(Action.Tooltip) == "string" then
                    local ActionTooltip = Library:AddTooltip(Action.Tooltip, nil :: any, ActionButton)
                    table.insert(Entry.Connections, {
                        Disconnect = function()
                            ActionTooltip:Destroy()
                        end,
                    } :: any)
                end

                table.insert(Entry.Connections, ActionButton.MouseEnter:Connect(function()
                    if DataTable.Disabled then return end
                    TweenService:Create(ActionButton, Library.HoverTweenInfo, { BackgroundTransparency = 0 }):Play()
                    TweenService:Create(ActionStroke, Library.HoverTweenInfo, { Transparency = 0 }):Play()
                end))
                table.insert(Entry.Connections, ActionButton.MouseLeave:Connect(function()
                    TweenService:Create(ActionButton, Library.HoverTweenInfo, { BackgroundTransparency = 1 }):Play()
                    TweenService:Create(ActionStroke, Library.HoverTweenInfo, { Transparency = 0.4 }):Play()
                end))
                table.insert(Entry.Connections, ActionButton.MouseButton1Click:Connect(function()
                    if DataTable.Disabled or DataTable.Destroyed then
                        return
                    end
                    Library:SafeCallback(Action.Callback, Entry.Data, Entry.Index)
                end))
            end

            return Entry
        end

        local function IsNearBottom(): boolean
            local MaxY = math.max(Scroller.AbsoluteCanvasSize.Y - Scroller.AbsoluteWindowSize.Y, 0)
            return Scroller.CanvasPosition.Y >= MaxY - RowHeight * Library.DPIScale
        end

        local function TrimEntries(FromTop: boolean)
            local Limit = DataTable.MaxEntries
            if not Limit then
                return
            end

            while #Entries > Limit do
                local Index = if FromTop then 1 else #Entries
                DestroyEntry(table.remove(Entries, Index))
                table.remove(DataTable.Rows, Index)
            end
        end

        local function Rebuild()
            local Canvas = Scroller.CanvasPosition
            for _, Entry in Entries do
                DestroyEntry(Entry)
            end
            table.clear(Entries)

            for _, Row in DataTable.Rows do
                table.insert(Entries, CreateEntry(Row))
            end

            LayoutEntries()
            UpdateHeight()
            Scroller.CanvasPosition = Canvas
        end

        --// Re-measure wrapped rows once the real width is known or the window changes
        if DataTable.Wrap then
            local LastWidth = -1
            local Pending = false
            table.insert(DataTable.Connections, Box:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                local Width = Box.AbsoluteSize.X
                if Width == LastWidth or Pending then
                    return
                end
                LastWidth = Width
                Pending = true
                task.defer(function()
                    Pending = false
                    if DataTable.Destroyed then
                        return
                    end
                    for _, Entry in Entries do
                        MeasureEntry(Entry)
                    end
                    LayoutEntries()
                    UpdateHeight()
                end)
            end))
        end

        function DataTable:SetColumns(Columns: { any })
            DataTable.Columns = NormalizeColumns(Columns)
            ComputeActionWidth()
            ComputeGeometry()
            BuildHeader()
            Rebuild()
        end

        function DataTable:SetRows(Rows: { any })
            DataTable.Rows = if typeof(Rows) == "table" then table.clone(Rows) else {}
            local Limit = DataTable.MaxEntries
            if Limit then
                while #DataTable.Rows > Limit do
                    table.remove(DataTable.Rows)
                end
            end
            Rebuild()
        end
        DataTable.SetValue = DataTable.SetRows
        DataTable.SetValues = DataTable.SetRows
        DataTable.Refresh = DataTable.SetRows

        --// Append a row (or prepend with AtTop); with MaxEntries the oldest row on the other end is dropped
        function DataTable:AddRow(Row: any, AtTop: boolean?)
            if Row == nil then
                return
            end

            local FollowBottom = DataTable.AutoScroll and not AtTop and IsNearBottom()
            local Entry = CreateEntry(Row)
            if AtTop then
                table.insert(DataTable.Rows, 1, Row)
                table.insert(Entries, 1, Entry)
            else
                table.insert(DataTable.Rows, Row)
                table.insert(Entries, Entry)
            end
            TrimEntries(not AtTop)

            LayoutEntries()
            UpdateHeight()

            if FollowBottom then
                DataTable:ScrollToBottom()
            elseif AtTop and DataTable.AutoScroll then
                Scroller.CanvasPosition = Vector2.zero
            end
        end
        DataTable.Push = DataTable.AddRow

        function DataTable:RemoveRow(Index: number)
            if typeof(Index) ~= "number" or not Entries[Index] then
                return nil
            end

            DestroyEntry(table.remove(Entries, Index))
            local Removed = table.remove(DataTable.Rows, Index)
            LayoutEntries()
            UpdateHeight()

            return Removed
        end

        function DataTable:UpdateRow(Index: number, Row: any)
            local Entry = Entries[Index]
            if not Entry then
                return
            end

            if Row ~= nil then
                Entry.Data = Row
                DataTable.Rows[Index] = Row
            end
            FillEntry(Entry)
            LayoutEntries()
            UpdateHeight()
        end

        function DataTable:FindRow(Predicate: (Row: any, Index: number) -> boolean): (any, number?)
            for Index, Row in DataTable.Rows do
                if Predicate(Row, Index) then
                    return Row, Index
                end
            end
            return nil, nil
        end

        function DataTable:GetRow(Index: number): any
            return DataTable.Rows[Index]
        end

        function DataTable:GetRows(): { any }
            return table.clone(DataTable.Rows)
        end
        DataTable.Get = DataTable.GetRows

        function DataTable:Clear()
            DataTable:SetRows({})
        end

        function DataTable:ScrollToBottom()
            task.defer(function()
                if DataTable.Destroyed then
                    return
                end
                local MaxY = math.max(Scroller.AbsoluteCanvasSize.Y - Scroller.AbsoluteWindowSize.Y, 0)
                Scroller.CanvasPosition = Vector2.new(0, MaxY)
            end)
        end

        function DataTable:ScrollToTop()
            Scroller.CanvasPosition = Vector2.zero
        end

        function DataTable:SetPlaceholder(Text: string)
            DataTable.Placeholder = tostring(Text or "")
            EmptyLabel.Text = DataTable.Placeholder
        end

        function DataTable:SetText(Text: string?)
            DataTable.Text = Text
            HasText = typeof(Text) == "string" and Text ~= ""
            Label.Text = Text or ""
            Label.Visible = HasText
            DescLabel.Position = UDim2.fromOffset(0, if HasText then 15 else 0)
            UpdateHeight()
        end

        function DataTable:SetDescription(Description: string?)
            DataTable.Description = Description
            HasDesc = typeof(Description) == "string" and Description ~= ""
            DescLabel.Text = Description or ""
            DescLabel.Visible = HasDesc
            UpdateHeight()
        end

        function DataTable:SetDisabled(Disabled: boolean)
            DataTable.Disabled = Disabled == true
            Label.TextTransparency = if DataTable.Disabled then 0.8 else 0
            DescLabel.TextTransparency = if DataTable.Disabled then 0.8 else 0
            if DataTable.TooltipTable then
                DataTable.TooltipTable.Disabled = DataTable.Disabled
            end
            LayoutEntries()
        end

        function DataTable:SetVisible(Visible: boolean)
            DataTable.Visible = Visible == true
            Holder.Visible = DataTable.Visible
            Groupbox:Resize()
        end

        function DataTable:SetTooltip(Tooltip: string?, DisabledTooltip: string?)
            DataTable.Tooltip = Tooltip
            DataTable.DisabledTooltip = DisabledTooltip
            if DataTable.TooltipTable then
                DataTable.TooltipTable:Destroy()
                DataTable.TooltipTable = nil
            end
            if typeof(Tooltip) == "string" or typeof(DisabledTooltip) == "string" then
                DataTable.TooltipTable = Library:AddTooltip(Tooltip :: any, DisabledTooltip :: any, Holder)
                DataTable.TooltipTable.Disabled = DataTable.Disabled
            end
        end

        function DataTable:Destroy()
            if DataTable.Destroyed then
                return
            end
            DataTable.Destroyed = true

            for _, Entry in Entries do
                DestroyEntry(Entry)
            end
            table.clear(Entries)

            for _, Connection in DataTable.Connections do
                Connection:Disconnect()
            end

            if DataTable.TooltipTable then
                DataTable.TooltipTable:Destroy()
                DataTable.TooltipTable = nil
            end

            if Holder then
                Holder:Destroy()
            end

            RemoveFromParentList(Groupbox, "Elements", DataTable)
            if not Groupbox.Destroyed then
                Groupbox:Resize()
            end
            if Idx and Options[Idx] == DataTable then
                Options[Idx] = nil
            end
        end

        DataTable.Columns = NormalizeColumns(Info.Columns)
        ComputeActionWidth()
        ComputeGeometry()
        BuildHeader()
        DataTable:SetRows(Info.Rows or Info.Values or {})
        DataTable:SetDisabled(DataTable.Disabled)

        DataTable.Holder = Holder
        DataTable.HeaderLine = HeaderLine
        table.insert(Groupbox.Elements, DataTable)

        if Idx then
            Options[Idx] = DataTable
        end

        return DataTable
    end

    Funcs.AddDataTable = Funcs.AddTable

    --// Interactive card list: each row has title + summary, an On/Off switch, reorder (arrows + drag),
    --// Edit and Delete. Value is the ordered array of item tables ({ Title, Summary, Enabled, ... }).
    function Funcs:AddRuleList(Idx, Info)
        if self.Destroyed then return nil end

        if typeof(Idx) == "table" and Info == nil then
            Info = Idx
            Idx = nil
        end
        Info = if typeof(Info) == "table" then Info else {}

        local Groupbox = self
        local Container = Groupbox.Container

        local RuleList = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Description = Info.Description,
            Value = {},
            MaxRows = math.max(tonumber(Info.MaxRows) or 5, 1),
            Placeholder = tostring(Info.Placeholder or Info.EmptyText or "No rules yet"),

            Toggleable = Info.Toggleable ~= false,
            Reorderable = Info.Reorderable ~= false,
            Draggable = Info.Draggable ~= false,
            Deletable = Info.Deletable ~= false,
            ConfirmDelete = Info.ConfirmDelete ~= false,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = if typeof(Info.Callback) == "function" then Info.Callback else function() end,
            Changed = if typeof(Info.Changed) == "function" then Info.Changed else function() end,
            OnEdit = Info.OnEdit,
            OnDelete = Info.OnDelete,
            OnToggle = Info.OnToggle,
            FormatTitle = Info.FormatTitle,
            FormatSummary = Info.FormatSummary,

            Dragging = false,
            Disabled = Info.Disabled == true,
            Visible = Info.Visible ~= false,

            Type = "RuleList",
        }

        local RowHeight = 40
        local RowGap = 4
        local RowPitch = RowHeight + RowGap
        local BoxPad = 4
        local SlideTweenInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local ConfirmWindow = 2.5

        local HasText = typeof(Info.Text) == "string" and Info.Text ~= ""
        local HasDesc = typeof(Info.Description) == "string" and Info.Description ~= ""
        local function GetTitleHeight(): number
            return (if HasText then 16 else 0) + (if HasDesc then 14 else 0) + (if HasText or HasDesc then 4 else 0)
        end

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, GetTitleHeight() + RowHeight + BoxPad * 2),
            Visible = RuleList.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Size = UDim2.new(1, 0, 0, 14),
            Text = Info.Text or "",
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = HasText,
            Parent = Holder,
        })

        local DescLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "Font",
            Position = UDim2.fromOffset(0, if HasText then 15 else 0),
            Size = UDim2.new(1, 0, 0, 13),
            Text = Info.Description or "",
            TextColor3 = "MutedFontColor",
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = HasDesc,
            Parent = Holder,
        })

        local Box = New("ScrollingFrame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            CanvasSize = UDim2.fromOffset(0, 0),
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            ScrollBarImageColor3 = "FontColor",
            ScrollBarImageTransparency = 0.6,
            ScrollBarThickness = 2,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Size = UDim2.new(1, 0, 0, RowHeight + BoxPad * 2),
            Parent = Holder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )

        local ItemsFrame = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(BoxPad, BoxPad),
            Size = UDim2.new(1, -(BoxPad * 2), 0, RowHeight),
            Parent = Box,
        })

        local EmptyLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, RowHeight),
            Text = RuleList.Placeholder,
            TextColor3 = "MutedFontColor",
            TextSize = 12,
            Visible = false,
            Parent = ItemsFrame,
        })

        if typeof(Info.Tooltip) == "string" or typeof(Info.DisabledTooltip) == "string" then
            RuleList.TooltipTable = Library:AddTooltip(Info.Tooltip, Info.DisabledTooltip, Holder)
        end

        local Rows = {}
        local ActiveDragRow = nil

        --// Right-side control strip, laid out right-to-left
        local ControlSize = 20
        local ControlGap = 3
        local SwitchWidth, SwitchHeight = 26, 14

        local function HasEdit(): boolean
            return typeof(RuleList.OnEdit) == "function"
        end

        local function GetControlsWidth(): number
            local Width = 4
            if RuleList.Deletable then
                Width += ControlSize + ControlGap
            end
            if HasEdit() then
                Width += ControlSize + ControlGap
            end
            if RuleList.Reorderable then
                Width += 16 + ControlGap
            end
            if RuleList.Toggleable then
                Width += SwitchWidth + ControlGap + 2
            end
            return Width
        end

        local function NormalizeItem(Item: any): any
            if typeof(Item) ~= "table" then
                Item = { Title = tostring(Item) }
            end
            if Item.Enabled == nil then
                Item.Enabled = true
            end
            return Item
        end

        local function GetTitle(Item: any): string
            if typeof(RuleList.FormatTitle) == "function" then
                local Result = Library:SafeCallback(RuleList.FormatTitle, Item)
                if Result ~= nil then
                    return tostring(Result)
                end
            end
            return tostring(Item.Title or Item.Name or Item.Text or "Untitled")
        end

        local function GetSummary(Item: any): string
            if typeof(RuleList.FormatSummary) == "function" then
                local Result = Library:SafeCallback(RuleList.FormatSummary, Item)
                if Result ~= nil then
                    return tostring(Result)
                end
            end
            local Summary = Item.Summary or Item.Description or Item.Subtitle
            return if Summary ~= nil then tostring(Summary) else ""
        end

        local function SnapshotValue(): { any }
            local Snapshot = table.create(#Rows)
            for Index, Row in Rows do
                Snapshot[Index] = Row.Item
            end
            return Snapshot
        end

        local function SyncValue()
            RuleList.Value = SnapshotValue()
        end

        function RuleList:RunChanged()
            local Snapshot = SnapshotValue()
            Library:SafeCallback(RuleList.Callback, Snapshot)
            Library:SafeCallback(RuleList.Changed, Snapshot)
        end

        function RuleList:OnChanged(Func)
            RuleList.Changed = Func
            return RuleList
        end

        local function UpdateBoxHeight()
            local Count = #Rows
            local VisibleRows = math.clamp(Count, 1, RuleList.MaxRows)
            local VisibleHeight = VisibleRows * RowPitch - RowGap + BoxPad * 2
            local ContentHeight = math.max(Count, 1) * RowPitch - RowGap
            local NeedsScroll = Count > RuleList.MaxRows

            Box.Size = UDim2.new(1, 0, 0, VisibleHeight)
            Box.CanvasSize = UDim2.fromOffset(0, ContentHeight + BoxPad * 2)
            ItemsFrame.Size = UDim2.new(1, -(BoxPad * 2 + (if NeedsScroll then 4 else 0)), 0, ContentHeight)
            Holder.Size = UDim2.new(1, 0, 0, GetTitleHeight() + VisibleHeight)
            EmptyLabel.Visible = Count == 0
            Groupbox:Resize()
        end

        local function PaintSwitch(Row, Animate: boolean?)
            if not Row.Track then
                return
            end

            local On = Row.Item.Enabled == true
            local TrackKey = if On then "AccentColor" else "OutlineColor"
            local KnobKey = if On then "BackgroundColor" else "MutedFontColor"
            local KnobPos = UDim2.new(0, if On then SwitchWidth - SwitchHeight + 2 else 2, 0.5, 0)

            if Library.Registry[Row.Track] then
                Library.Registry[Row.Track].BackgroundColor3 = TrackKey
            end
            if Library.Registry[Row.Knob] then
                Library.Registry[Row.Knob].BackgroundColor3 = KnobKey
            end

            local TrackColor = GetSchemeValue(TrackKey)
            local KnobColor = GetSchemeValue(KnobKey)
            if Animate then
                TweenService:Create(Row.Track, Library.TweenInfo, { BackgroundColor3 = TrackColor }):Play()
                TweenService:Create(Row.Knob, Library.TweenInfo, { BackgroundColor3 = KnobColor, Position = KnobPos }):Play()
            else
                Row.Track.BackgroundColor3 = TrackColor
                Row.Knob.BackgroundColor3 = KnobColor
                Row.Knob.Position = KnobPos
            end
        end

        local function StyleRow(Row, Hovered: boolean?, Dragging: boolean?)
            if not Row or not Row.Frame or not Row.Frame.Parent then
                return
            end

            local Disabled = RuleList.Disabled
            local Off = Row.Item.Enabled ~= true
            local BgColor = if Dragging
                then GetSchemeValue("HoverColor")
                elseif Hovered and not Disabled then Library:GetBetterColor(Library.Scheme.BackgroundColor, 6)
                else Library.Scheme.BackgroundColor
            local StrokeColor = if Dragging
                then Library.Scheme.AccentColor
                elseif Hovered and not Disabled then Library:GetLighterColor(Library.Scheme.OutlineColor)
                else Library.Scheme.OutlineColor
            local StrokeAlpha = if Dragging then 0 elseif Hovered and not Disabled then 0.2 else 0.45

            TweenService:Create(Row.Frame, Library.HoverTweenInfo, { BackgroundColor3 = BgColor }):Play()
            TweenService:Create(Row.Stroke, Library.HoverTweenInfo, {
                Color = StrokeColor,
                Transparency = StrokeAlpha,
            }):Play()

            Row.TitleLabel.TextTransparency = if Disabled then 0.7 elseif Off then 0.45 else 0
            Row.SummaryLabel.TextTransparency = if Disabled then 0.75 elseif Off then 0.4 else 0
            if Row.Track then
                Row.Track.BackgroundTransparency = if Disabled then 0.6 else 0
                Row.Knob.BackgroundTransparency = if Disabled then 0.6 else 0
            end
            if Row.GripIcon then
                SetIconProperties(Row.GripIcon, {
                    ImageTransparency = if Disabled then 0.8 elseif Dragging then 0 elseif Hovered then 0.15 else 0.45,
                })
            end
        end

        local function SyncRowState()
            local Count = #Rows
            for Index, Row in Rows do
                Row.Index = Index
                if Row.UpIcon then
                    SetIconProperties(Row.UpIcon, {
                        ImageTransparency = if not RuleList.Disabled and Index > 1 then 0.2 else 0.78,
                    })
                end
                if Row.DownIcon then
                    SetIconProperties(Row.DownIcon, {
                        ImageTransparency = if not RuleList.Disabled and Index < Count then 0.2 else 0.78,
                    })
                end
            end
        end

        local function LayoutRows(Animate: boolean?, SkipRow: any?)
            for Index, Row in Rows do
                if Row == SkipRow then
                    continue
                end

                local TargetPos = UDim2.fromOffset(0, (Index - 1) * RowPitch)
                StopTween(Row.SlideTween, true)
                Row.SlideTween = nil

                if Animate then
                    local Tween = TweenService:Create(Row.Frame, SlideTweenInfo, { Position = TargetPos })
                    Row.SlideTween = Tween
                    Tween:Play()
                else
                    Row.Frame.Position = TargetPos
                end
            end
            SyncRowState()
        end

        local function MoveRow(FromIndex: number, ToIndex: number, Animate: boolean?, SkipRow: any?): boolean
            if FromIndex == ToIndex or FromIndex < 1 or FromIndex > #Rows or ToIndex < 1 or ToIndex > #Rows then
                return false
            end

            local Row = table.remove(Rows, FromIndex)
            table.insert(Rows, ToIndex, Row)
            SyncValue()
            LayoutRows(Animate, SkipRow)
            return true
        end

        local function RefreshRowText(Row)
            local Summary = GetSummary(Row.Item)
            local HasSummary = Summary ~= ""

            Row.TitleLabel.Text = GetTitle(Row.Item)
            Row.SummaryLabel.Text = Summary
            Row.SummaryLabel.Visible = HasSummary
            Row.TitleLabel.Position = UDim2.fromOffset(Row.TextX, if HasSummary then 5 else 0)
            Row.TitleLabel.Size = UDim2.new(1, -(Row.TextX + Row.RightPad), if HasSummary then 0 else 1, if HasSummary then 15 else 0)
        end

        local function ResetDeleteConfirm(Row)
            Row.PendingDelete = false
            if Row.DeleteButton then
                TweenService:Create(Row.DeleteButton, Library.HoverTweenInfo, { BackgroundTransparency = 1 }):Play()
            end
            if Row.DeleteIcon then
                SetIconProperties(Row.DeleteIcon, { ImageColor3 = "FontColor", ImageTransparency = 0.2 })
            end
        end

        local ClearRows

        local function RemoveRowAt(Index: number, Notify: boolean?)
            local Row = Rows[Index]
            if not Row then
                return nil
            end

            table.remove(Rows, Index)
            for _, Conn in Row.Connections do
                Conn:Disconnect()
            end
            StopTween(Row.SlideTween, true)
            Row.Frame:Destroy()

            SyncValue()
            LayoutRows(true)
            UpdateBoxHeight()

            if Notify then
                Library:SafeCallback(RuleList.OnDelete, Row.Item, Index)
                RuleList:RunChanged()
            end

            return Row.Item
        end

        local function BeginDrag(Row, Input: InputObject)
            if RuleList.Disabled or RuleList.Destroyed or RuleList.Dragging or #Rows <= 1 then
                return
            end

            RuleList.Dragging = true
            ActiveDragRow = Row

            local StartIndex = Row.Index
            local IsTouch = Input.UserInputType == Enum.UserInputType.Touch
            local StartPointerY = if IsTouch then Input.Position.Y else Mouse.Y
            local GrabOffsetY = StartPointerY - Row.Frame.AbsolutePosition.Y

            --// Keep the page and parent scrolling frames still while dragging a card
            local LockedScrollers = {}
            local function LockScroller(Scroller)
                if Scroller and Scroller:IsA("ScrollingFrame") and Scroller.ScrollingEnabled then
                    Scroller.ScrollingEnabled = false
                    table.insert(LockedScrollers, Scroller)
                end
            end

            LockScroller(Box)
            if Library.ActiveTab and Library.ActiveTab.Sides then
                for _, Side in Library.ActiveTab.Sides do
                    LockScroller(Side)
                end
            end
            LockScroller(Container)

            StopTween(Row.SlideTween, true)
            Row.SlideTween = nil
            Row.Frame.ZIndex = 10
            StyleRow(Row, true, true)

            local MaxY = math.max((#Rows - 1) * RowPitch, 0)
            local EdgeZone = 24
            local ScrollSpeed = 200

            while IsDragInput(Input) and not RuleList.Destroyed and not Library.Unloaded and not RuleList.Disabled do
                local DeltaTime = RunService.RenderStepped:Wait()
                if not Row.Frame.Parent then
                    break
                end

                local Scale = Library.DPIScale
                local PointerY = if IsTouch then Input.Position.Y else Mouse.Y
                local BoxTop = Box.AbsolutePosition.Y
                local BoxBottom = BoxTop + Box.AbsoluteSize.Y

                --// Auto-scroll when holding a dragged card near the top or bottom edge
                if #Rows > RuleList.MaxRows then
                    local MaxCanvasY = math.max(Box.AbsoluteCanvasSize.Y - Box.AbsoluteWindowSize.Y, 0)
                    if PointerY < BoxTop + EdgeZone then
                        local Factor = math.clamp((BoxTop + EdgeZone - PointerY) / EdgeZone, 0, 1)
                        Box.CanvasPosition = Vector2.new(0, math.clamp(Box.CanvasPosition.Y - ScrollSpeed * Factor * DeltaTime, 0, MaxCanvasY))
                    elseif PointerY > BoxBottom - EdgeZone then
                        local Factor = math.clamp((PointerY - (BoxBottom - EdgeZone)) / EdgeZone, 0, 1)
                        Box.CanvasPosition = Vector2.new(0, math.clamp(Box.CanvasPosition.Y + ScrollSpeed * Factor * DeltaTime, 0, MaxCanvasY))
                    end
                end

                --// Pointer math happens in screen pixels; row offsets are in unscaled UI units
                local LocalY = math.clamp(
                    (PointerY - BoxTop + Box.CanvasPosition.Y - GrabOffsetY) / Scale - BoxPad,
                    0,
                    MaxY
                )
                Row.Frame.Position = UDim2.fromOffset(0, LocalY)

                local TargetIndex = math.clamp(math.floor((LocalY + RowHeight * 0.5) / RowPitch) + 1, 1, #Rows)
                if TargetIndex ~= Row.Index then
                    MoveRow(Row.Index, TargetIndex, true, Row)
                end
            end

            for _, Scroller in LockedScrollers do
                if Scroller.Parent then
                    Scroller.ScrollingEnabled = true
                end
            end

            RuleList.Dragging = false
            ActiveDragRow = nil

            if Row.Frame and Row.Frame.Parent then
                Row.Frame.ZIndex = 1
                LayoutRows(true)
                StyleRow(Row, Row.Hovered, false)
            end

            if Row.Index ~= StartIndex and not RuleList.Destroyed and not Library.Unloaded then
                RuleList:RunChanged()
            end
        end

        local function MakeIconButton(Parent: GuiObject, IconName: string, Position: UDim2, Size: number)
            local Button = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                AutoButtonColor = false,
                BackgroundColor3 = "HoverColor",
                BackgroundTransparency = 1,
                Position = Position,
                Size = UDim2.fromOffset(Size, Size),
                Text = "",
                ZIndex = 3,
                Parent = Parent,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, 4),
                Parent = Button,
            })
            local IconObj = Library:CreateIcon(Library:GetIcon(IconName), {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                ImageColor3 = "FontColor",
                ImageTransparency = 0.2,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(12, 12),
                ZIndex = 3,
                Parent = Button,
            })
            return Button, IconObj
        end

        local function CreateRow(Item: any)
            local ControlsWidth = GetControlsWidth()
            local ShowGrip = RuleList.Reorderable and RuleList.Draggable

            local Frame = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Size = UDim2.new(1, 0, 0, RowHeight),
                ZIndex = 1,
                Parent = ItemsFrame,
            })
            local Stroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = "OutlineColor",
                Transparency = 0.45,
                Parent = Frame,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, math.max(Library.CornerRadius / 2, 3)),
                    Parent = Frame,
                })
            )

            local Row = {
                Item = Item,
                Frame = Frame,
                Stroke = Stroke,
                Connections = {},
                Index = 0,
                Hovered = false,
                SlideTween = nil,
                PendingDelete = false,
                ConfirmToken = 0,
                TextX = if ShowGrip then 22 else 9,
                RightPad = ControlsWidth,
                GripIcon = nil,
                TitleLabel = nil :: any,
                SummaryLabel = nil :: any,
                Track = nil,
                Knob = nil,
                UpIcon = nil,
                DownIcon = nil,
                DeleteButton = nil,
                DeleteIcon = nil,
            }

            local GripHit = nil
            if ShowGrip then
                --// Left grip: on touch only this starts a drag so swipes still scroll the list
                GripHit = New("TextButton", {
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(2, 0),
                    Size = UDim2.new(0, 18, 1, 0),
                    Text = "",
                    ZIndex = 2,
                    Parent = Frame,
                })
                Row.GripIcon = Library:CreateIcon(Library:GetIcon("grip-vertical"), {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundTransparency = 1,
                    ImageColor3 = "MutedFontColor",
                    ImageTransparency = 0.45,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(12, 12),
                    ZIndex = 2,
                    Parent = GripHit,
                })
            end

            Row.TitleLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Text = "",
                TextColor3 = "FontColor",
                TextSize = 12,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 2,
                Parent = Frame,
            })
            Row.SummaryLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "Font",
                Position = UDim2.fromOffset(Row.TextX, 21),
                Size = UDim2.new(1, -(Row.TextX + ControlsWidth), 0, 13),
                Text = "",
                TextColor3 = "MutedFontColor",
                TextSize = 11,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 2,
                Parent = Frame,
            })
            RefreshRowText(Row)

            --// Controls, right to left: Delete, Edit, Up/Down, Switch
            local RightX = -4

            if RuleList.Deletable then
                local Button, IconObj = MakeIconButton(Frame, "trash-2", UDim2.new(1, RightX, 0.5, 0), ControlSize)
                Row.DeleteButton = Button
                Row.DeleteIcon = IconObj
                RightX -= ControlSize + ControlGap

                table.insert(Row.Connections, Button.MouseEnter:Connect(function()
                    if RuleList.Disabled or Row.PendingDelete then return end
                    TweenService:Create(Button, Library.HoverTweenInfo, { BackgroundTransparency = 0.4 }):Play()
                end))
                table.insert(Row.Connections, Button.MouseLeave:Connect(function()
                    if Row.PendingDelete then return end
                    TweenService:Create(Button, Library.HoverTweenInfo, { BackgroundTransparency = 1 }):Play()
                end))
                table.insert(Row.Connections, Button.MouseButton1Click:Connect(function()
                    if RuleList.Disabled or RuleList.Dragging or RuleList.Destroyed then return end

                    if RuleList.ConfirmDelete and not Row.PendingDelete then
                        --// First click arms the delete; a second click within the window confirms it
                        Row.PendingDelete = true
                        Row.ConfirmToken += 1
                        local Token = Row.ConfirmToken
                        SetIconProperties(IconObj, { ImageColor3 = "RedColor", ImageTransparency = 0 })
                        TweenService:Create(Button, Library.HoverTweenInfo, { BackgroundTransparency = 0.4 }):Play()

                        task.delay(ConfirmWindow, function()
                            if Row.PendingDelete and Row.ConfirmToken == Token and Row.Frame.Parent then
                                ResetDeleteConfirm(Row)
                            end
                        end)
                        return
                    end

                    local Index = table.find(Rows, Row)
                    if Index then
                        RemoveRowAt(Index, true)
                    end
                end))
            end

            if HasEdit() then
                local Button = MakeIconButton(Frame, "pencil", UDim2.new(1, RightX, 0.5, 0), ControlSize)
                RightX -= ControlSize + ControlGap

                table.insert(Row.Connections, Button.MouseEnter:Connect(function()
                    if RuleList.Disabled then return end
                    TweenService:Create(Button, Library.HoverTweenInfo, { BackgroundTransparency = 0.4 }):Play()
                end))
                table.insert(Row.Connections, Button.MouseLeave:Connect(function()
                    TweenService:Create(Button, Library.HoverTweenInfo, { BackgroundTransparency = 1 }):Play()
                end))
                table.insert(Row.Connections, Button.MouseButton1Click:Connect(function()
                    if RuleList.Disabled or RuleList.Dragging or RuleList.Destroyed then return end
                    Library:SafeCallback(RuleList.OnEdit, Row.Item, Row.Index)
                end))
            end

            if RuleList.Reorderable then
                local function MakeArrow(IconName: string, OffsetY: number, Delta: number)
                    local Button, IconObj = MakeIconButton(Frame, IconName, UDim2.new(1, RightX, 0.5, OffsetY), 16)

                    table.insert(Row.Connections, Button.MouseEnter:Connect(function()
                        if RuleList.Disabled then return end
                        if (Delta < 0 and Row.Index <= 1) or (Delta > 0 and Row.Index >= #Rows) then return end
                        TweenService:Create(Button, Library.HoverTweenInfo, { BackgroundTransparency = 0.4 }):Play()
                    end))
                    table.insert(Row.Connections, Button.MouseLeave:Connect(function()
                        TweenService:Create(Button, Library.HoverTweenInfo, { BackgroundTransparency = 1 }):Play()
                    end))
                    table.insert(Row.Connections, Button.MouseButton1Click:Connect(function()
                        if RuleList.Disabled or RuleList.Dragging or RuleList.Destroyed then return end
                        if MoveRow(Row.Index, Row.Index + Delta, true) then
                            RuleList:RunChanged()
                        end
                    end))

                    return IconObj
                end

                Row.UpIcon = MakeArrow("chevron-up", -9, -1)
                Row.DownIcon = MakeArrow("chevron-down", 9, 1)
                RightX -= 16 + ControlGap
            end

            if RuleList.Toggleable then
                local SwitchHit = New("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, RightX, 0.5, 0),
                    Size = UDim2.fromOffset(SwitchWidth + 4, RowHeight - 8),
                    Text = "",
                    ZIndex = 3,
                    Parent = Frame,
                })
                local Track = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundColor3 = "OutlineColor",
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(SwitchWidth, SwitchHeight),
                    ZIndex = 3,
                    Parent = SwitchHit,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = Track,
                })
                local Knob = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = "MutedFontColor",
                    Position = UDim2.new(0, 2, 0.5, 0),
                    Size = UDim2.fromOffset(SwitchHeight - 4, SwitchHeight - 4),
                    ZIndex = 3,
                    Parent = Track,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = Knob,
                })
                Row.Track = Track
                Row.Knob = Knob
                PaintSwitch(Row, false)

                table.insert(Row.Connections, SwitchHit.MouseButton1Click:Connect(function()
                    if RuleList.Disabled or RuleList.Dragging or RuleList.Destroyed then return end
                    RuleList:SetEnabled(Row.Index, not Row.Item.Enabled)
                end))
            end

            --// Hover & drag bindings
            table.insert(Row.Connections, Frame.MouseEnter:Connect(function()
                Row.Hovered = true
                if not RuleList.Dragging then
                    StyleRow(Row, true, false)
                end
            end))
            table.insert(Row.Connections, Frame.MouseLeave:Connect(function()
                Row.Hovered = false
                if not RuleList.Dragging then
                    StyleRow(Row, false, false)
                end
            end))

            if ShowGrip then
                table.insert(Row.Connections, (GripHit :: TextButton).InputBegan:Connect(function(Input: InputObject)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        task.spawn(BeginDrag, Row, Input)
                    end
                end))
                --// Mouse can also drag from the card body, but never from the control strip
                table.insert(Row.Connections, Frame.InputBegan:Connect(function(Input: InputObject)
                    if Input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                        return
                    end
                    local ControlsLeft = Frame.AbsolutePosition.X + Frame.AbsoluteSize.X - Row.RightPad * Library.DPIScale
                    if Input.Position.X >= ControlsLeft then
                        return
                    end
                    task.spawn(BeginDrag, Row, Input)
                end))
            end

            return Row
        end

        ClearRows = function()
            for _, Row in Rows do
                for _, Conn in Row.Connections do
                    Conn:Disconnect()
                end
                StopTween(Row.SlideTween, true)
                if Row.Frame then
                    Row.Frame:Destroy()
                end
            end
            table.clear(Rows)
        end

        local function BuildRows(Items: { any })
            ClearRows()
            for _, Item in Items do
                table.insert(Rows, CreateRow(Item))
            end

            SyncValue()
            LayoutRows(false)
            UpdateBoxHeight()
            RuleList:Display()
        end

        local function ResolveIndex(IndexOrItem: any): number?
            if typeof(IndexOrItem) == "number" then
                return if Rows[IndexOrItem] then IndexOrItem else nil
            end
            for Index, Row in Rows do
                if Row.Item == IndexOrItem then
                    return Index
                end
            end
            return nil
        end

        function RuleList:Display()
            if Library.Unloaded then
                return
            end

            for _, Row in Rows do
                StyleRow(Row, Row.Hovered, Row == ActiveDragRow)
            end
            SyncRowState()
        end

        function RuleList:UpdateColors()
            for _, Row in Rows do
                PaintSwitch(Row, false)
            end
            RuleList:Display()
        end

        function RuleList:Get(): { any }
            return SnapshotValue()
        end
        RuleList.GetItems = RuleList.Get

        function RuleList:GetItem(Index: number): any
            local Row = Rows[Index]
            return Row and Row.Item
        end

        function RuleList:SetValue(Items: { any }, SkipCallback: boolean?)
            local Normalized = {}
            if typeof(Items) == "table" then
                for _, Item in Items do
                    table.insert(Normalized, NormalizeItem(Item))
                end
            end

            local Canvas = Box.CanvasPosition
            BuildRows(Normalized)
            Box.CanvasPosition = Canvas

            if not SkipCallback then
                RuleList:RunChanged()
            end
        end
        RuleList.Set = RuleList.SetValue
        RuleList.SetItems = RuleList.SetValue
        RuleList.SetValues = RuleList.SetValue

        function RuleList:AddItem(Item: any, Position: number?, SkipCallback: boolean?)
            if Item == nil then
                return nil
            end

            Item = NormalizeItem(Item)
            local Index = if typeof(Position) == "number" then math.clamp(math.floor(Position), 1, #Rows + 1) else #Rows + 1
            local Row = CreateRow(Item)
            Row.Frame.Position = UDim2.fromOffset(0, (Index - 1) * RowPitch)
            table.insert(Rows, Index, Row)

            SyncValue()
            LayoutRows(true)
            UpdateBoxHeight()
            RuleList:Display()

            if Index == #Rows and #Rows > RuleList.MaxRows then
                task.defer(function()
                    if RuleList.Destroyed then return end
                    Box.CanvasPosition = Vector2.new(0, math.max(Box.AbsoluteCanvasSize.Y - Box.AbsoluteWindowSize.Y, 0))
                end)
            end

            if not SkipCallback then
                RuleList:RunChanged()
            end
            return Item
        end
        RuleList.Add = RuleList.AddItem

        function RuleList:RemoveItem(IndexOrItem: any, SkipCallback: boolean?)
            local Index = ResolveIndex(IndexOrItem)
            if not Index then
                return nil
            end

            local Removed = RemoveRowAt(Index, false)
            if not SkipCallback then
                RuleList:RunChanged()
            end
            return Removed
        end
        RuleList.Remove = RuleList.RemoveItem

        --// Merge fields into an item (or replace it with a new table) and redraw that card
        function RuleList:UpdateItem(IndexOrItem: any, Patch: any, SkipCallback: boolean?)
            local Index = ResolveIndex(IndexOrItem)
            if not Index then
                return nil
            end

            local Row = Rows[Index]
            if typeof(Patch) == "table" and Patch ~= Row.Item then
                for Key, Value in Patch do
                    Row.Item[Key] = Value
                end
            end
            NormalizeItem(Row.Item)

            RefreshRowText(Row)
            PaintSwitch(Row, true)
            StyleRow(Row, Row.Hovered, Row == ActiveDragRow)

            if not SkipCallback then
                RuleList:RunChanged()
            end
            return Row.Item
        end

        --// Redraw cards after mutating item tables directly (e.g. from OnEdit)
        function RuleList:RefreshItems()
            for _, Row in Rows do
                NormalizeItem(Row.Item)
                RefreshRowText(Row)
                PaintSwitch(Row, false)
            end
            RuleList:Display()
        end

        function RuleList:MoveItem(IndexOrItem: any, ToIndex: number, SkipCallback: boolean?)
            local Index = ResolveIndex(IndexOrItem)
            if not Index or typeof(ToIndex) ~= "number" then
                return false
            end

            local Moved = MoveRow(Index, math.clamp(math.floor(ToIndex), 1, #Rows), true)
            if Moved and not SkipCallback then
                RuleList:RunChanged()
            end
            return Moved
        end

        function RuleList:SetEnabled(IndexOrItem: any, Enabled: boolean, SkipCallback: boolean?)
            local Index = ResolveIndex(IndexOrItem)
            if not Index then
                return
            end

            local Row = Rows[Index]
            Enabled = Enabled == true
            if Row.Item.Enabled == Enabled then
                return
            end

            Row.Item.Enabled = Enabled
            PaintSwitch(Row, true)
            StyleRow(Row, Row.Hovered, false)

            if not SkipCallback then
                Library:SafeCallback(RuleList.OnToggle, Row.Item, Index, Enabled)
                RuleList:RunChanged()
            end
        end

        function RuleList:Clear(SkipCallback: boolean?)
            RuleList:SetValue({}, SkipCallback)
        end

        function RuleList:SetDisabled(Disabled: boolean)
            RuleList.Disabled = Disabled == true
            Box.ScrollingEnabled = not RuleList.Disabled
            Label.TextTransparency = if RuleList.Disabled then 0.8 else 0
            DescLabel.TextTransparency = if RuleList.Disabled then 0.8 else 0
            if RuleList.TooltipTable then
                RuleList.TooltipTable.Disabled = RuleList.Disabled
            end
            if RuleList.Disabled then
                for _, Row in Rows do
                    if Row.PendingDelete then
                        ResetDeleteConfirm(Row)
                    end
                end
            end
            RuleList:Display()
        end

        function RuleList:SetVisible(Visible: boolean)
            RuleList.Visible = Visible == true
            Holder.Visible = RuleList.Visible
            Groupbox:Resize()
        end

        function RuleList:SetText(Text: string?)
            RuleList.Text = Text
            HasText = typeof(Text) == "string" and Text ~= ""
            Label.Text = Text or ""
            Label.Visible = HasText
            DescLabel.Position = UDim2.fromOffset(0, if HasText then 15 else 0)
            UpdateBoxHeight()
        end

        function RuleList:SetDescription(Description: string?)
            RuleList.Description = Description
            HasDesc = typeof(Description) == "string" and Description ~= ""
            DescLabel.Text = Description or ""
            DescLabel.Visible = HasDesc
            UpdateBoxHeight()
        end

        function RuleList:SetPlaceholder(Text: string)
            RuleList.Placeholder = tostring(Text or "")
            EmptyLabel.Text = RuleList.Placeholder
        end

        function RuleList:SetTooltip(Tooltip: string?, DisabledTooltip: string?)
            RuleList.Tooltip = Tooltip
            RuleList.DisabledTooltip = DisabledTooltip
            if RuleList.TooltipTable then
                RuleList.TooltipTable:Destroy()
                RuleList.TooltipTable = nil
            end
            if typeof(Tooltip) == "string" or typeof(DisabledTooltip) == "string" then
                RuleList.TooltipTable = Library:AddTooltip(Tooltip :: any, DisabledTooltip :: any, Holder)
                RuleList.TooltipTable.Disabled = RuleList.Disabled
            end
        end

        function RuleList:Destroy()
            if RuleList.Destroyed then
                return
            end
            RuleList.Destroyed = true
            RuleList.Dragging = false
            ActiveDragRow = nil
            ClearRows()

            for _, Connection in RuleList.Connections do
                Connection:Disconnect()
            end

            if RuleList.TooltipTable then
                RuleList.TooltipTable:Destroy()
                RuleList.TooltipTable = nil
            end

            if Holder then
                Holder:Destroy()
            end

            RemoveFromParentList(Groupbox, "Elements", RuleList)
            if not Groupbox.Destroyed then
                Groupbox:Resize()
            end
            if Idx ~= nil and Options[Idx] == RuleList then
                Options[Idx] = nil
            end
        end

        RuleList:SetValue(Info.Items or Info.Rules or Info.Values or {}, true)
        RuleList:SetDisabled(RuleList.Disabled)

        RuleList.Holder = Holder
        table.insert(Groupbox.Elements, RuleList)

        RuleList.Default = SnapshotValue()
        if Idx ~= nil then
            Options[Idx] = RuleList
        end

        return RuleList
    end

    Funcs.AddCardList = Funcs.AddRuleList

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

        local Viewport = {
            Connections = {},
            Destroyed = false,

            Object = ViewportObject :: PVInstance,
            Camera = if not Info.Camera then Instance.new("Camera") else Info.Camera,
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
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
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

        table.insert(Viewport.Connections, ViewportFrame.MouseEnter:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = false
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.MouseLeave:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = true
            end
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
            if Library.Unloaded then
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
            if Library.Unloaded then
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
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Library:MouseIsOverFrame(ViewportFrame, touchPositions[1]) then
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

            if Clone then
                Object = Object:Clone()
            end

            if Viewport.Object then
                Viewport.Object:Destroy()
            end

            Viewport.Object = Object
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
        table.insert(Groupbox.Elements, Viewport)

        Options[Idx] = Viewport

        function Viewport:Destroy()
            Viewport.Destroyed = true

            if Viewport.Connections then
                for _, Connection in Viewport.Connections do
                    Connection:Disconnect()
                end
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
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = Image.BackgroundTransparency,
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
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
        FillInstance(ImageContent(Icon), ImageLabel)

        function Image:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Image.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Image:SetImage(NewImage: string)
            assert(typeof(NewImage) == "string", "Image must be a string.")

            local Icon = Library:GetCustomIcon(NewImage)
            assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            Image.RectOffset = Icon.ImageRectOffset
            Image.RectSize = Icon.ImageRectSize

            FillInstance(ImageContent(Icon), ImageLabel)
            Image.Image = Icon.Url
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
        table.insert(Groupbox.Elements, Image)

        Options[Idx] = Image

        function Image:Destroy()
            Image.Destroyed = true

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
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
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

    local function CreateDependencyBox(Groupbox, Row, Right)
        if Groupbox.Destroyed then return nil end

        local Container = Row or Groupbox.Container
        local Width = if Row then UDim.new(0.5, -8) else UDim.new(1, 0)

        local DepboxContainer
        local DepboxList

        do
            DepboxContainer = New("Frame", {
                BackgroundTransparency = 1,
                Position = if Right then UDim2.new(0.5, 8, 0, 0) else UDim2.new(),
                Size = UDim2.new(Width, UDim.new(0, 0)),
                Visible = Row ~= nil,
                Parent = Container,
            })

            DepboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepboxContainer,
            })
        end

        local Depbox = {
            Tab = Groupbox.Tab,
            Connections = {},
            Destroyed = false,

            Visible = Row ~= nil,
            Dependencies = {},

            Holder = DepboxContainer,
            Container = DepboxContainer,

            Elements = {},
            DependencyBoxes = {}
        }

        function Depbox:Resize()
            DepboxContainer.Size = UDim2.new(Width, UDim.new(0, DepboxList.AbsoluteContentSize.Y / Library.DPIScale))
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

            local WasVisible = Depbox.Visible
            Depbox.Visible = true
            DepboxContainer.Visible = true
            if not WasVisible and not Library.Searching then
                Depbox:Resize()
            elseif Library.Searching and not CancelSearch then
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
        if not Row then
            table.insert(Library.DependencyBoxes, Depbox)
        end

        function Depbox:Destroy()
            Depbox.Destroyed = true

            if Depbox.Connections then
                for _, Connection in Depbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in Depbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in Depbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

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

    function Funcs:AddDependencyBox()
        return CreateDependencyBox(self)
    end

    function Funcs:AddColumns()
        if self.Destroyed then return nil end

        -- The taller stack sets the row height, so subsequent controls span the full width again.
        local Row = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = self.Container,
        })
        local Left = CreateDependencyBox(self, Row, false)
        local Right = CreateDependencyBox(self, Row, true)
        local function RefreshRow()
            Row.Visible = Left.Holder.Visible or Right.Holder.Visible
        end
        for _, Column in { Left, Right } do
            table.insert(Column.Connections, Column.Holder:GetPropertyChangedSignal("Visible"):Connect(RefreshRow))
        end
        return Left, Right
    end

    function Funcs:AddDependencyGroupbox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Tab = Groupbox.Tab
        local BoxHolder = Groupbox.BoxHolder

        local DepGroupboxContainer
        local DepGroupboxList

        do
            DepGroupboxContainer = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Size = UDim2.fromScale(1, 0),
                Visible = false,
                Parent = BoxHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = DepGroupboxContainer,
                })
            )
            Library:AddOutline(DepGroupboxContainer)

            DepGroupboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepGroupboxContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 7),
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                PaddingTop = UDim.new(0, 7),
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
            DepGroupboxContainer.Size = UDim2.new(1, 0, 0, (DepGroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 18)
            if Groupbox.RefreshBoxHolderLayout then
                Groupbox.RefreshBoxHolderLayout()
            end
        end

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

            for _, Element in DepGroupbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in DepGroupbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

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

local function GetNotifySide(): (boolean, boolean)
    local Side = Library.NotifySide:lower()
    return Side:find("left", 1, true) ~= nil, Side:find("bottom", 1, true) ~= nil
end

function Library:UpdateNotificationPositions(Snap: boolean?)
    local IsLeft, IsBottom = GetNotifySide()
    local XScale = IsLeft and 0 or 1
    local RunningY = 0

    for _, FakeBackground in NotifyOrder do
        local Data = Library.Notifications[FakeBackground]
        if not (Data and FakeBackground.Parent) then continue end

        local Target = UDim2.new(XScale, 0, IsBottom and 1 or 0, IsBottom and -RunningY or RunningY)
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

    local IsLeft, IsBottom = GetNotifySide()
    local Anchor = Vector2.new(IsLeft and 0 or 1, IsBottom and 1 or 0)
    NotificationArea.AnchorPoint = Anchor
    NotificationArea.Position = UDim2.new(Anchor.X, IsLeft and 6 or -6, Anchor.Y, IsBottom and -6 or 6)

    for FakeBackground in Library.Notifications do
        if not (FakeBackground and FakeBackground.Parent) then continue end
        FakeBackground.AnchorPoint = Anchor
    end

    if Library.UpdateNotificationPositions then
        Library:UpdateNotificationPositions(true)
    end
end

function Library:Notify(...)
    local Data = {}
    local Info = select(1, ...)

    if typeof(Info) == "table" then
        Data.Title = tostring(Info.Title)
        Data.TitleColor = Info.TitleColor

        Data.Description = tostring(Info.Description)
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

    local IsLeft, IsBottom = GetNotifySide()
    local FakeBackground = New("Frame", {
        AnchorPoint = Vector2.new(IsLeft and 0 or 1, IsBottom and 1 or 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 0),
        Visible = false,
        Parent = NotificationArea,
    })

    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "SurfaceColor",
        Position = IsLeft and UDim2.new(-1, -8, 0, 0) or UDim2.new(1, 8, 0, 0),
        Size = UDim2.new(1, 0, 0, 0),
        ZIndex = 5,
        Parent = FakeBackground,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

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
                Position = GetNotifySide() and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
            })
            :Play()

        task.delay(Library.NotifyTweenInfo.Time, function()
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
        end)
    end

    --// Timer: a hairline pill that drains toward the left
    local TimerHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 5),
        Visible = (Data.Persist ~= true and typeof(Data.Time) ~= "Instance") or typeof(Data.Steps) == "number",
        Parent = ContentHolder,
    })
    local TimerBar = New("Frame", {
        BackgroundColor3 = "MainColor",
        Position = UDim2.fromOffset(0, 2),
        Size = UDim2.new(1, 0, 0, 3),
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

    if typeof(Data.Time) == "Instance" then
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

function Library:CreateWindow(WindowInfo)
    WindowInfo = Library:Validate(WindowInfo, Templates.Window)
    local ViewportSize: Vector2 = workspace.CurrentCamera.ViewportSize
    if RunService:IsStudio() and ViewportSize.X <= 5 and ViewportSize.Y <= 5 then
        repeat
            ViewportSize = workspace.CurrentCamera.ViewportSize
            task.wait()
        until ViewportSize.X > 5 and ViewportSize.Y > 5
    end

    local MaxX = ViewportSize.X - 64
    local MaxY = ViewportSize.Y - 64

    Library.OriginalMinSize =
        Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), math.min(Library.OriginalMinSize.Y, MaxY))
    Library.MinSize = Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), Library.OriginalMinSize.Y)

    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )

    --// What the adaptive fit measures itself against: this window at 1:1
    Library.AdaptiveBaseSize = Vector2.new(WindowInfo.Size.X.Offset, WindowInfo.Size.Y.Offset)
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font :: any)
    end
    WindowInfo.CornerRadius = math.min(WindowInfo.CornerRadius, 20)

    local TabButtonsStyle = WindowInfo.TabButtonsStyle

    --// Shell layout: header, tab strip, content, footer
    local WindowPadding = 10
    --// Side layout header: [title / version | sub-tabs | search + minimize]
    --// Top layout header: [title / version | tabs | minimize] over [search]
    local HeaderRowHeight = 56
    local TabBarHeight = 30
    local FooterHeight = 28
    local SearchWidth = math.max(120, tonumber(WindowInfo.SideTabsWidth) or 180) --// sidebar column width
    local SidebarWidth = WindowPadding * 2 + SearchWidth
    local HeaderRightX = SidebarWidth + 12
    local ContentTop = HeaderRowHeight + 24 --// top layout: leaves room for the search box
    local SideContentTop = HeaderRowHeight + 1 --// side layout: groupboxes line up with the sidebar box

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
    local DividerLine
    local TitleHolder
    local WindowTitle
    local VersionLabel
    local WindowIcon
    local RightWrapper
    local UsernameLabel
    local BadgeLabel
    local SearchBox
    local CurrentTabInfo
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
    local SidebarPanel
    local ProfileCard
    local ProfileHeight = 52
    local TabsBox
    local HomeSlot --// fixed sidebar row above the tab box, home of the built-in Home tab
    local PinnedSlot --// fixed sidebar row just above the profile card, home of the built-in Discord tab
    local LayoutHeader
    local WindowSnapConfig = {
        Enabled = WindowInfo.Snapping,
        Distance = WindowInfo.SnapDistance,
        Margin = WindowInfo.SnapMargin,
        AvoidCoreGui = WindowInfo.SnapAvoidCoreGui,
    }

    local RefreshWindowTitleSize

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
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = MainFrame,
            })
        )
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = MainFrame,
            })
        )
        Library:AddOutline(MainFrame)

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
            ScaleType = Enum.ScaleType.Stretch,
            ZIndex = Overlay.ZIndex + 1,
            BackgroundTransparency = 1,
            ImageTransparency = 0.75,
            Visible = false,
            Parent = ScreenGui,
        })
        FillInstance(ImageContent(BackgroundIcon), BackgroundImage)

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = BackgroundImage,
            })
        )

        Library:GiveSignal(RunService.RenderStepped:Connect(function()
            if not (BackgroundImage and MainFrame) then
                return
            end

            local ShouldShow = HasBackgroundImage and MainFrame.Visible
            BackgroundImage.Visible = ShouldShow

            if not ShouldShow then
                return
            end

            BackgroundImage.Position = UDim2.fromOffset(
                MainFrame.AbsolutePosition.X,
                MainFrame.AbsolutePosition.Y
            )
            BackgroundImage.Size = UDim2.fromOffset(
                MainFrame.AbsoluteSize.X,
                MainFrame.AbsoluteSize.Y
            )
        end))

        if WindowInfo.Center then
            MainFrame.Position = UDim2.new(0.5, -MainFrame.Size.X.Offset / 2, 0.5, -MainFrame.Size.Y.Offset / 2)
        end

        --// Sidebar panel: a slightly lifted column behind the title, search and side tabs
        SidebarPanel = New("Frame", {
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 0.45,
            Size = UDim2.new(0, SidebarWidth, 1, 0),
            Parent = MainFrame,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = SidebarPanel,
            })
        )
        --// Squares off the panel's right corners so only the window's outer corners stay round
        New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.new(0, 20, 1, 0),
            Parent = SidebarPanel,
        })
        New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = "OutlineColor",
            BorderSizePixel = 0,
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.new(0, 1, 1, 0),
            Parent = SidebarPanel,
        })

        --// Box behind the tab list; LayoutTabsBox keeps it hugging the tabs
        TabsBox = New("Frame", {
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromOffset(WindowPadding, HeaderRowHeight + 8),
            Size = UDim2.fromOffset(SearchWidth, 0),
            Parent = SidebarPanel,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = TabsBox,
            })
        )
        New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 0.4,
            Parent = TabsBox,
        })

        --// Pinned row above the tab box for the built-in Home tab
        HomeSlot = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(WindowPadding + 3, HeaderRowHeight + 8),
            Size = UDim2.fromOffset(SearchWidth - 6, TabBarHeight),
            Visible = false,
            Parent = SidebarPanel,
        })

        --// Pinned row above the profile card; the built-in Discord tab lives here so it
        --// never scrolls away with the rest of the sidebar
        PinnedSlot = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.new(0, WindowPadding, 1, -WindowPadding),
            Size = UDim2.new(0, SearchWidth - 6, 0, TabBarHeight),
            Visible = false,
            Parent = SidebarPanel,
        })

        --// Profile card at the bottom of the sidebar: avatar headshot in a circle, display name, current game
        ProfileCard = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.new(0, WindowPadding, 1, -WindowPadding),
            Size = UDim2.new(0, SearchWidth, 0, ProfileHeight),
            Parent = SidebarPanel,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = ProfileCard,
            })
        )
        local AvatarCircle = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = "OutlineColor",
            Position = UDim2.new(0, 8, 0.5, 0),
            Size = UDim2.fromOffset(32, 32),
            Parent = ProfileCard,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = AvatarCircle,
        })
        local AvatarHeadshot = New("ImageLabel", {
            BackgroundTransparency = 1,
            Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId),
            Size = UDim2.fromScale(1, 1),
            Parent = AvatarCircle,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = AvatarHeadshot,
        })
        Library:AddAvatarImage(AvatarCircle)
        local ProfileName = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontBold",
            Position = UDim2.new(0, 50, 0.5, -15),
            Size = UDim2.new(1, -58, 0, 15),
            Text = LocalPlayer.DisplayName,
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = ProfileCard,
        })
        local ProfileGame = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.new(0, 50, 0.5, 1),
            Size = UDim2.new(1, -58, 0, 14),
            Text = "",
            TextColor3 = "MutedFontColor",
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = ProfileCard,
        })
        Library.ProfileName = ProfileName
        Library.ProfileGame = ProfileGame
        Library:AddSpoilerLabel(ProfileName)

        --// The name is hidden or shown from the Home tab's Name chip now, so the card
        --// itself carries no control of its own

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

        --// Title \\--
        TitleHolder = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(WindowPadding + 2, 0),
            Size = UDim2.fromOffset(SearchWidth - 2, HeaderRowHeight),
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 7),
            Parent = TitleHolder,
        })

        if WindowInfo.Icon then
            WindowIcon = Library:CreateIcon(Library:GetCustomIcon(WindowInfo.Icon), {
                Size = WindowInfo.IconSize,
                Parent = TitleHolder,
            })
        else
            WindowIcon = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = WindowInfo.IconSize,
                Text = WindowInfo.Title:sub(1, 1),
                TextScaled = true,
                Visible = false,
                Parent = TitleHolder,
            })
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
            Size = UDim2.new(1, 0, 0, 16),
            Text = WindowInfo.Title,
            TextSize = 15,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Parent = TitleStack,
        })

        VersionLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 12),
            Text = "",
            TextColor3 = "MutedFontColor",
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = false,
            Parent = TitleStack,
        })

        RefreshWindowTitleSize = function()
            local IconWidth = 0
            if WindowIcon and WindowIcon.Visible then
                IconWidth = WindowIcon.Size.X.Offset + 7
            end

            local Width = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - IconWidth)
            TitleStack.Size = UDim2.fromOffset(Width, 0)
        end
        RefreshWindowTitleSize()
        Library:GiveSignal(TitleHolder:GetPropertyChangedSignal("AbsoluteSize"):Connect(RefreshWindowTitleSize))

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
        local MinimizeButton = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 1,
            LayoutOrder = 4,
            Size = UDim2.fromOffset(30, 30),
            Text = "",
            Parent = RightWrapper,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = MinimizeButton,
        })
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
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 0,
            ClearTextOnFocus = false,
            LayoutOrder = 1,
            PlaceholderText = "Search",
            Position = UDim2.fromOffset(WindowPadding, HeaderRowHeight),
            Size = UDim2.fromOffset(SearchWidth, 34),
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not WindowInfo.DisableSearch,
            Parent = TopBar,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = SearchBox,
            })
        )
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 32),
            PaddingRight = UDim.new(0, 8),
            Parent = SearchBox,
        })
        local SearchBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 1,
            Parent = SearchBox,
        })

        Library:GiveSignal(SearchBox.Focused:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "AccentColor"
            TweenService:Create(SearchBoxStroke, Library.HoverTweenInfo, {
                Color = Library.Scheme.AccentColor,
                Transparency = 0.5,
            }):Play()
        end))

        Library:GiveSignal(SearchBox.FocusLost:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "OutlineColor"
            TweenService:Create(SearchBoxStroke, Library.HoverTweenInfo, {
                Color = Library.Scheme.OutlineColor,
                Transparency = 1,
            }):Play()
        end))

        local SearchIcon = Library:GetIcon("search")
        if SearchIcon then
            local SearchIconImage = New("ImageLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                ImageColor3 = "MutedFontColor",
                Position = UDim2.new(0, -22, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                Parent = SearchBox,
            })
            Library:ApplyLucideIcon(SearchIconImage, SearchIcon)
        end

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

        --// Fades out the bottom of the box while there are more tabs to scroll down to
        local TabsFade = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(SearchWidth, 36),
            Visible = false,
            ZIndex = 3,
            Parent = MainFrame,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = TabsFade,
            })
        )
        New("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.8, 0.1),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Parent = TabsFade,
        })

        --// Small arrow on the fade: says "more below", and scrolls down when clicked
        local TabsArrow = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 1),
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            Position = UDim2.new(0.5, 0, 1, -1),
            Size = UDim2.fromOffset(20, 20),
            Text = "",
            ZIndex = 4,
            Parent = TabsFade,
        })
        local TabsArrowIcon = New("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            ImageColor3 = "FontColor",
            ImageTransparency = 0.35,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(14, 14),
            ZIndex = 5,
            Parent = TabsArrow,
        })
        local TabsArrowGlyph = Library:GetIcon("chevron-down")
        if TabsArrowGlyph then
            Library:ApplyLucideIcon(TabsArrowIcon, TabsArrowGlyph)
        end
        Library:GiveSignal(TabsArrow.MouseButton1Click:Connect(function()
            local Max = math.max(0, Tabs.AbsoluteCanvasSize.Y - Tabs.AbsoluteWindowSize.Y)
            local Target = math.min(Max, Tabs.CanvasPosition.Y + Tabs.AbsoluteWindowSize.Y * 0.6)
            TweenService:Create(Tabs, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                CanvasPosition = Vector2.new(0, Target),
            }):Play()
        end))

        local function LayoutTabsBox()
            local Scale = Library.DPIScale
            local Wanted = TabsListLayout.AbsoluteContentSize.Y / Scale + 6
            local Room = Tabs.AbsoluteSize.Y / Scale
            TabsBox.Size = UDim2.fromOffset(SearchWidth, math.ceil(math.min(Wanted, Room)))
            TabsBox.Visible = Wanted > 6

            local Below = Wanted - Room - Tabs.CanvasPosition.Y / Scale
            TabsFade.Position = UDim2.fromOffset(WindowPadding, TabsBox.Position.Y.Offset + math.floor(Room))
            TabsFade.Visible = WindowInfo.TabLayout == "Side" and Tabs.Visible and Below > 4
        end
        Library:GiveSignal(Tabs:GetPropertyChangedSignal("CanvasPosition"):Connect(LayoutTabsBox))
        Library:GiveSignal(Tabs:GetPropertyChangedSignal("Visible"):Connect(LayoutTabsBox))
        Library:GiveSignal(TabsListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(LayoutTabsBox))
        Library:GiveSignal(Tabs:GetPropertyChangedSignal("AbsoluteSize"):Connect(LayoutTabsBox))

        --// Container \\--
        --// Header layout: side puts the search box in the right cluster and sub-tabs on its left;
        --// top keeps search under the title and gives the tab strip what the right cluster leaves
        LayoutHeader = function()
            local Side = WindowInfo.TabLayout == "Side"
            if Side then
                --// Shrinks on narrow windows so the sub-tabs keep some room
                local HeaderWidth = TopBar.AbsoluteSize.X / Library.DPIScale - HeaderRightX - WindowPadding
                SearchBox.Size = UDim2.fromOffset(math.clamp(math.floor(HeaderWidth * 0.3), 110, 190), 30)
                SearchBox.Parent = RightWrapper
            else
                SearchBox.Parent = TopBar
                SearchBox.Position = UDim2.fromOffset(WindowPadding, HeaderRowHeight)
                SearchBox.Size = UDim2.fromOffset(SearchWidth, 34)
            end

            local RightWidth = RightWrapper.AbsoluteSize.X / Library.DPIScale
            local StripPosition = UDim2.fromOffset(HeaderRightX, (HeaderRowHeight - TabBarHeight) / 2)
            local StripSize = UDim2.new(1, -HeaderRightX - WindowPadding - (if RightWidth > 0 then RightWidth + 10 else 0), 0, TabBarHeight)
            if not Side then
                Tabs.Position = StripPosition
                Tabs.Size = StripSize
            end

            for _, Tab in Library.Tabs do
                if Tab.SubTabStrip then
                    --// A relayout wins over a running resize; fades are left to finish
                    if Tab.StripSizeTween then
                        Tab.StripSizeTween:Cancel()
                        Tab.StripSizeTween = nil
                    end
                    Tab.SubTabStroke.Enabled = Side
                    if Tab.StripSide ~= Side then
                        Tab.StripSide = Side
                        Tab.SubTabStrip.BackgroundTransparency = if Side then 0 else 1
                    end
                    Tab.SubTabPadding.PaddingLeft = UDim.new(0, if Side then 3 else 2)
                    Tab.SubTabPadding.PaddingRight = UDim.new(0, if Side then 3 else 2)

                    local HolderTop = TabBarHeight + 6
                    if Side then
                        --// The box hugs its pills beside the search bar, or takes its own row above the
                        --// content when they don't all fit there
                        local Height = TabBarHeight + 2
                        local HeaderRoom = (TopBar.AbsoluteSize.X - RightWrapper.AbsoluteSize.X) / Library.DPIScale - HeaderRightX - WindowPadding - 10
                        local Wanted = math.ceil(Tab.SubTabLayout.AbsoluteContentSize.X / Library.DPIScale) + 6
                        if Wanted <= HeaderRoom then
                            HolderTop = 0
                            Tab.SubTabStrip.Parent = TopBar
                            Tab.SubTabStrip.Position = UDim2.fromOffset(HeaderRightX, (HeaderRowHeight - Height) / 2)
                            Tab.SubTabStrip.Size = UDim2.fromOffset(Wanted, Height)
                        else
                            local RowRoom = TopBar.AbsoluteSize.X / Library.DPIScale - Container.Position.X.Offset - WindowPadding - 4
                            HolderTop = Height + 6
                            Tab.SubTabStrip.Parent = Container
                            Tab.SubTabStrip.Position = UDim2.fromOffset(2, 1)
                            Tab.SubTabStrip.Size = UDim2.fromOffset(math.min(Wanted, math.max(RowRoom, 0)), Height)
                        end
                    else
                        Tab.SubTabStrip.Parent = Container
                        Tab.SubTabStrip.Position = UDim2.fromOffset(0, 0)
                        Tab.SubTabStrip.Size = UDim2.new(1, 0, 0, TabBarHeight)
                    end
                    Tab.StripSize = Tab.SubTabStrip.Size
                    Tab.SubHolder.Position = UDim2.fromOffset(0, HolderTop)
                    Tab.SubHolder.Size = UDim2.new(1, 0, 1, -HolderTop)
                end
            end
        end
        Library:GiveSignal(RightWrapper:GetPropertyChangedSignal("AbsoluteSize"):Connect(LayoutHeader))
        Library:GiveSignal(TopBar:GetPropertyChangedSignal("AbsoluteSize"):Connect(LayoutHeader))

        Container = New("Frame", {
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Name = "Container",
            Position = UDim2.fromOffset(WindowPadding, ContentTop),
            Size = UDim2.new(1, -WindowPadding * 2, 1, -ContentTop - FooterHeight),
            Parent = MainFrame,
        })
        LayoutHeader()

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
            TextSize = 12,
            Parent = BottomBar,
        })

        --// Optional corner texts either side of the centred footer (e.g. a link and a build stamp)
        FooterLeftLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.fromOffset(WindowPadding + 2, 0),
            Size = UDim2.new(0.5, -WindowPadding - 2, 1, 0),
            Text = WindowInfo.FooterLeft or "",
            TextColor3 = "MutedFontColor",
            TextSize = 12,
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
            TextSize = 12,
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
                    Tab:Resize(true)
                end
            end)

            local WindowResizeIcon = New("ImageLabel", {
                ImageColor3 = "MutedFontColor",
                ImageTransparency = 0.4,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = ResizeButton,
            })
            if ResizeIcon then
                Library:ApplyLucideIcon(WindowResizeIcon, ResizeIcon)
            end
        end

        Library.WindowContainer = Container
    end

    --// Window Table \\--
    local Window = { Discord = (nil :: any), Home = (nil :: any) } --// the built-in tabs, filled in at the end
    local Fading = false

    local function SetUICorner(UICorner, Corner, HalfValue)
        local Current = UICorner[Corner]
        if Current.Offset == 0 and Current.Scale == 0 then
            return
        end

        UICorner[Corner] = HalfValue
    end

    function Window:ChangeTitle(title)
        assert(typeof(title) == "string", "Expected string for title got: " .. typeof(title))

        WindowTitle.Text = title
        WindowInfo.Title = title
        RefreshWindowTitleSize()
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

    function Window:SetBackgroundImage(Image: string)
        local ValidIcon = false

        if typeof(Image) == "string" then
            local BackgroundIcon = Library:GetCustomIcon(Image)

            if BackgroundIcon then
                ValidIcon = true

                FillInstance(ImageContent(BackgroundIcon), BackgroundImage)
            elseif Image:match("http://") or Image:match("https://") then
                local RawFileName = Image:match("(.+)%..+$")
                local _, Domain = Image:match("^(https?://)([^/]+)");

                if RawFileName and Domain then
                    local Extention = string.sub(Image, #RawFileName + 1, #Image)
                    local FileNamePos = RawFileName:gsub("\\", "/"):find("/[^/]*$")
                    local FileName = FileNamePos and Image:sub(FileNamePos + 1) or nil

                    if FileName then
                        ValidIcon = true

                        local AssetName = Domain .. FileName
                        if #AssetName > 255 then
                            local NewLength = 255 - #Domain - #Extention
                            if NewLength < 0 then
                                AssetName = Domain .. Extention
                            else
                                AssetName = Domain .. string.sub(FileName:sub(1, #FileName - #Extention), 1, NewLength) .. Extention
                            end
                        end

                        if CustomImageManagerAssets[FileName] == nil then
                            CustomImageManager.AddAsset(FileName, 0, Image)
                        else
                            CustomImageManager.DownloadAsset(FileName, true)
                        end

                        FillInstance(ImageContent({ Url = CustomImageManager.GetAsset(FileName) }), BackgroundImage)
                    end
                end
            end
        end

        if not ValidIcon then
            FillInstance(ImageContent(nil), BackgroundImage)
        end

        HasBackgroundImage = ValidIcon
        WindowInfo.BackgroundImage = Image
    end

    --// Muted text left of the badge; nil hides it
    function Window:SetUsername(Username: string?)
        WindowInfo.Username = Username
        Library:SetSpoilerText(UsernameLabel, Username or "")
        UsernameLabel.Visible = typeof(Username) == "string" and Username ~= ""
    end

    --// Filled pill at the far right of the header (e.g. a tier or build name); nil hides it
    function Window:SetBadge(Badge: string?)
        WindowInfo.Badge = Badge
        BadgeLabel.Text = Badge or ""
        BadgeLabel.Visible = typeof(Badge) == "string" and Badge ~= ""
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
        Radius = math.min(Radius, 20)

        local RadiusHalf = UDim.new(0, Radius / 2)
        local RadiusUDim = UDim.new(0, Radius)
        local HalfCurrent = Library.CornerRadius / 2

        for _, UICorner in Library.Corners do
            if math.abs(UICorner.CornerRadius.Offset - HalfCurrent) < 0.001 then
                UICorner.CornerRadius = RadiusHalf
            else
                UICorner.CornerRadius = RadiusUDim
            end
        end

        for _, UICorner in Library.SpecificCorners do
            SetUICorner(UICorner, "TopRightRadius", RadiusHalf)
            SetUICorner(UICorner, "TopLeftRadius", RadiusHalf)
            SetUICorner(UICorner, "BottomRightRadius", RadiusHalf)
            SetUICorner(UICorner, "BottomLeftRadius", RadiusHalf)
        end

        Library.CornerRadius = Radius
        WindowInfo.CornerRadius = Radius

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
            if not Tab.Tabboxes then continue end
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

        local Side = WindowInfo.TabLayout == "Side"
        Entry.Button.AutomaticSize = if Side then Enum.AutomaticSize.None else Enum.AutomaticSize.X
        Entry.Button.Size = if Side then UDim2.new(1, 0, 0, TabBarHeight) else UDim2.fromOffset(0, TabBarHeight - 4)
        Entry.Padding.PaddingLeft = UDim.new(0, if Side then 10 else 11)
        if Entry.Tree then
            local Tree = Entry.Tree
            Tree.Layout.FillDirection = if Side then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
            Tree.ItemsLayout.FillDirection = Tree.Layout.FillDirection
            Tree:ResetLayout()
        end
        if Entry.Indent then
            Entry.Indent.Visible = Side
            Entry.Label.TextSize = if Side then 12 else 13
            if Side then
                Entry.Padding.PaddingLeft = UDim.new(0, 2)
            end
        end
        Entry.Gradient.Enabled = Side
        Entry.Stroke.Enabled = not Side
        Entry.Button.BackgroundColor3 = Library.Registry[Entry.Button].BackgroundColor3()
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

    --// Swaps the tab buttons between the top strip and a column left of the content
    function Window:SetTabLayout(Layout: string)
        Layout = if typeof(Layout) == "string" and string.lower(Layout) == "side" then "Side" else "Top"
        WindowInfo.TabLayout = Layout

        --// Side column starts a gap below the header so the first button's outline isn't clipped
        local SideTop = HeaderRowHeight + 8
        local Side = Layout == "Side"
        local SidebarShown = Side and not Window.SidebarHidden
        SidebarPanel.Visible = SidebarShown
        --// The profile card takes the footer's left corner while the sidebar is showing
        ProfileCard.Visible = WindowInfo.ShowProfile ~= false
        FooterLeftLabel.Visible = not (SidebarShown and ProfileCard.Visible)
        LayoutHeader()
        Tabs.Visible = not Side or SidebarShown
        if Side then
            Tabs.AutomaticCanvasSize = Enum.AutomaticSize.Y
            Tabs.ScrollingDirection = Enum.ScrollingDirection.Y

            --// Home gets its own row above the tab box
            local HomeButton = Window.Home and not Window.Home.Destroyed and Window.Home.Button
            HomeSlot.Visible = HomeButton ~= nil and HomeButton ~= false and HomeButton.Visible
            if HomeButton then
                HomeButton.Parent = HomeSlot
            end
            if HomeSlot.Visible then
                SideTop += TabBarHeight + 6
            end

            TabsBox.Position = UDim2.fromOffset(WindowPadding, SideTop)
            Tabs.Position = UDim2.fromOffset(WindowPadding, SideTop)
            local ShowProfile = ProfileCard.Visible
            local ProfileSpace = if ShowProfile then ProfileHeight + WindowPadding + 8 else FooterHeight

            --// The pinned row sits between the tab list and the profile card
            local PinnedButton = Window.Discord and Window.Discord.Button
            PinnedSlot.Visible = PinnedButton ~= nil and PinnedButton.Visible
            if PinnedButton then
                PinnedButton.Parent = PinnedSlot
            end
            if PinnedSlot.Visible then
                PinnedSlot.Position = UDim2.new(0, WindowPadding + 3, 1, -ProfileSpace)
                ProfileSpace += TabBarHeight + 6
            end

            Tabs.Size = UDim2.new(0, SearchWidth, 1, -SideTop - ProfileSpace)
            TabsListLayout.FillDirection = Enum.FillDirection.Vertical
            TabsListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
            TabsPadding.PaddingTop = UDim.new(0, 3)
            TabsPadding.PaddingBottom = UDim.new(0, 3)
            TabsPadding.PaddingLeft = UDim.new(0, 3)
            TabsPadding.PaddingRight = UDim.new(0, 3)
            local Left = if SidebarShown then HeaderRightX else WindowPadding
            Container.Position = UDim2.fromOffset(Left, SideContentTop)
            Container.Size = UDim2.new(1, -Left - WindowPadding, 1, -SideContentTop - FooterHeight)
        else
            local PinnedButton = Window.Discord and Window.Discord.Button
            if PinnedButton then
                PinnedButton.Parent = Tabs
            end
            PinnedSlot.Visible = false
            local HomeButton = Window.Home and not Window.Home.Destroyed and Window.Home.Button
            if HomeButton then
                HomeButton.Parent = Tabs
            end
            HomeSlot.Visible = false

            Tabs.AutomaticCanvasSize = Enum.AutomaticSize.X
            Tabs.ScrollingDirection = Enum.ScrollingDirection.X
            TabsListLayout.FillDirection = Enum.FillDirection.Horizontal
            TabsListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
            TabsPadding.PaddingTop = UDim.new(0, 0)
            TabsPadding.PaddingBottom = UDim.new(0, 0)
            TabsPadding.PaddingLeft = UDim.new(0, 1)
            TabsPadding.PaddingRight = UDim.new(0, 1)
            Container.Position = UDim2.fromOffset(WindowPadding, ContentTop)
            Container.Size = UDim2.new(1, -WindowPadding * 2, 1, -ContentTop - FooterHeight)
        end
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

        for _, Tab in Library.Tabs do
            Tab:Resize(true)
        end
    end

    function Window:GetTabLayout(): string
        return WindowInfo.TabLayout
    end

    --// Hides the side column so the content gets the full width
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
                    Library:SetSpoilerText(Library.ProfileName, tostring(Info.Name))
                end
                if Info.Game then
                    Library.ProfileGame.Text = tostring(Info.Game)
                end
            end
        end
        Window:SetTabLayout(WindowInfo.TabLayout)
    end

    --// The quick config menu was removed; kept as a no-op for scripts and addons that still call it
    function Window:SetQuickConfig(_Provider: any) end

    function Window:IsSidebarVisible(): boolean
        return not Window.SidebarHidden
    end

    function Window:ShowTabInfo(_Name, Description)
        CurrentTabDescription.Text = Description or ""
        RefreshWindowTitleSize()
    end

    function Window:HideTabInfo() end

    --// The active tab's label goes bold in the sidebar and in sub-tab boxes
    local function SetTabWeight(Label, Selected: boolean, Sub: boolean?)
        local Weight = if Selected and (Sub or WindowInfo.TabLayout == "Side") then "FontBold" else "FontMedium"
        Library.Registry[Label].FontFace = Weight
        Label.FontFace = GetSchemeValue(Weight)
    end

    --// Tab strip pill: icon + label, filled and outlined while active
    local function CreateTabButton(Name, Icon, Order, Parent, ButtonParent)
        local TabButton = New("TextButton", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = function()
                if Parent or WindowInfo.TabLayout == "Side" then
                    return Library.Scheme.OutlineColor:Lerp(Library.Scheme.FontColor, 0.1)
                end
                return Library.Scheme.MainColor
            end,
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, TabBarHeight - 4),
            Text = "",
            LayoutOrder = Order,
            Parent = Parent or ButtonParent or Tabs,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = TabButton,
            })
        )
        --// Sidebar and sub-tab pills are raised: lighter along the top, fading darker towards the bottom
        local TabGradient = New("UIGradient", {
            Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 150)),
            Rotation = 90,
            Parent = TabButton,
        })
        local TabStroke = New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 1,
            Parent = TabButton,
        })

        local ButtonPadding = New("UIPadding", {
            PaddingLeft = UDim.new(0, 11),
            PaddingRight = UDim.new(0, 12),
            Parent = TabButton,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 9),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = TabButton,
        })

        local TabIcon
        if Icon then
            TabIcon = New("ImageLabel", {
                ImageColor3 = Icon.Custom and "WhiteColor" or "FontColor",
                ImageTransparency = 0.5,
                ScaleType = Enum.ScaleType.Fit,
                Size = UDim2.fromOffset(14, 14),
                Parent = TabButton,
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
            TextSize = 13,
            TextTransparency = 0.5,
            Parent = TabButton,
        })
        if Parent then
            --// An invisible bold copy holds the width, so going bold never resizes the box
            local Sizer = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = "FontBold",
                LayoutOrder = 1,
                Size = UDim2.fromScale(0, 1),
                Text = Name,
                TextSize = 13,
                TextTransparency = 1,
                Parent = TabButton,
            })
            TabLabel.AutomaticSize = Enum.AutomaticSize.None
            TabLabel.Size = UDim2.fromScale(1, 1)
            TabLabel.Parent = Sizer
        end

        local Entry = {
            Button = TabButton,
            Label = TabLabel,
            Padding = ButtonPadding,
            Icon = TabIcon,
            Gradient = TabGradient,
            Stroke = TabStroke,
            Sub = Parent ~= nil,
        }
        table.insert(Library.TabButtons, Entry)
        ApplyTabButtonLayout(Entry)

        return TabButton, TabLabel, TabIcon, TabStroke, Entry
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
            Size = UDim2.new(1, 0, 0, 30),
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
            Position = UDim2.fromOffset(8, 0),
            Size = UDim2.new(1, -34, 1, 0),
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
            TweenService:Create(Header, Library.HoverTweenInfo, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(HeaderLabel, Library.HoverTweenInfo, { TextColor3 = Library.Scheme.MutedFontColor }):Play()
            TweenService:Create(Chevron, Library.HoverTweenInfo, { ImageColor3 = Library.Scheme.MutedFontColor }):Play()
        end))
        Library:GiveSignal(Header.MouseButton1Click:Connect(function()
            Category:Toggle()
        end))

        table.insert(Categories, Category)
        ApplyCategoryLayout(Category)
        return Category
    end

    --// Slides the pill behind the active sub-tab; Instant places it without a tween
    local function MoveSubTabPill(Tab, Instant: boolean?)
        local Pill, Row = Tab.SubTabPill, Tab.SubTabRow
        local Active = Tab.ActiveSubTab
        local Button = Active and not Active.Destroyed and Active.Button
        if not (Button and Button.Visible) then
            Pill.Visible = false
            return
        end

        local Width = Button.AbsoluteSize.X / Library.DPIScale
        if Width <= 0 then
            return
        end

        local Goal = {
            Position = UDim2.new(0, (Button.AbsolutePosition.X - Row.AbsolutePosition.X) / Library.DPIScale, 0.5, 0),
            Size = UDim2.fromOffset(Width, TabBarHeight - 4),
        }
        if Tab.PillTween then
            Tab.PillTween:Cancel()
            Tab.PillTween = nil
        end
        if Instant or not Pill.Visible then
            Pill.Position = Goal.Position
            Pill.Size = Goal.Size
        else
            Tab.PillTween = TweenService:Create(Pill, Library.TabSelectTweenInfo, Goal)
            Tab.PillTween:Play()
        end
        Pill.Visible = true
    end

    --// Everything inside a sub-tab box that fades, with the transparency it rests at
    local function GetStripFades(Tab, WithBox: boolean)
        local Fades = {}
        for _, SubTab in Tab.SubTabs do
            local Rest = if SubTab.Selected then 0 else 0.5
            table.insert(Fades, { SubTab.Label, "TextTransparency", Rest })
            if SubTab.Icon then
                table.insert(Fades, { SubTab.Icon, "ImageTransparency", Rest })
            end
        end
        table.insert(Fades, { Tab.SubTabPill, "BackgroundTransparency", 0 })
        if WithBox and WindowInfo.TabLayout == "Side" then
            table.insert(Fades, { Tab.SubTabStrip, "BackgroundTransparency", 0 })
            table.insert(Fades, { Tab.SubTabStroke, "Transparency", 0.6 })
        end
        return Fades
    end

    local function OpenStrip(Tab, FromWidth: number?)
        local Strip = Tab.SubTabStrip
        Tab.StopStripTweens()
        Tab.StripOpen = true
        Strip.CanvasPosition = Vector2.zero
        Strip.Size = Tab.StripSize
        Strip.Visible = true
        MoveSubTabPill(Tab, true)

        local Info = Library.TabSelectTweenInfo
        --// Taking over from another tab's box: start at its width so it reads as one box resizing
        if FromWidth then
            Strip.Size = UDim2.new(0, FromWidth, 0, Strip.Size.Y.Offset)
            Tab.StripSizeTween = TweenService:Create(Strip, Info, { Size = Tab.StripSize })
            Tab.StripSizeTween:Play()
            --// This box may have faded out on an earlier switch, and a handover doesn't fade it back in
            Strip.BackgroundTransparency = 0
            Tab.SubTabStroke.Transparency = 0.6
        end
        for _, Fade in GetStripFades(Tab, FromWidth == nil) do
            Fade[1][Fade[2]] = 1
            table.insert(Tab.StripTweens, TweenService:Create(Fade[1], Info, { [Fade[2]] = Fade[3] }))
        end
        for _, Tween in Tab.StripTweens do
            Tween:Play()
        end
    end

    local function CloseStrip(Tab, Instant: boolean)
        Tab.StopStripTweens()
        Tab.StripOpen = false
        if Instant then
            Tab.SubTabStrip.Visible = false
            return
        end

        local Info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        for _, Fade in GetStripFades(Tab, true) do
            local Tween = TweenService:Create(Fade[1], Info, { [Fade[2]] = 1 })
            table.insert(Tab.StripTweens, Tween)
            Tween:Play()
        end
        --// Reopening bumps the token, so a late finish can't hide a box that is showing again
        local Token = Tab.StripToken
        task.delay(Info.Time, function()
            if Tab.StripToken == Token and not Tab.Destroyed and not Library.Unloaded then
                Tab.SubTabStrip.Visible = false
            end
        end)
    end

    --// Parents with sub-tabs show their strip and stay lit while one of their sub-tabs is active
    local function SyncSubTabStrips()
        local Active = Library.ActiveTab
        local Opening = Active and Active.ParentTab
        if Opening and (not Opening.SubTabStrip or Opening.StripOpen) then
            Opening = nil
        end

        local FromWidth
        for _, Tab in Library.Tabs do
            if not Tab.SubTabStrip then
                continue
            end

            local Open = Active ~= nil and Active.ParentTab == Tab
            Tab.SubHolder.Visible = Open
            Tab:SetSelected(Open)
            if Open then
                if Tab.StripOpen then
                    MoveSubTabPill(Tab)
                end
            elseif Tab.StripOpen then
                local InHeader = Tab.SubTabStrip.Parent == TopBar
                local HandsOver = Opening ~= nil and Opening.SubTabStrip.Parent == Tab.SubTabStrip.Parent
                if HandsOver and WindowInfo.TabLayout == "Side" then
                    FromWidth = Tab.SubTabStrip.AbsoluteSize.X / Library.DPIScale
                end
                CloseStrip(Tab, HandsOver or not InHeader)
            elseif Opening and Tab.SubTabStrip.Visible then
                --// Still fading out from an earlier switch: don't leave two boxes overlapping
                CloseStrip(Tab, true)
            end
        end

        if Opening then
            OpenStrip(Opening, FromWidth)
        end
    end

    function Window:AddTab(...)
        local Name = nil
        local ParentTab = nil
        local SidebarParent = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil
        local Category = nil
        local Layout = "Dual"

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or Info.Title or "Tab"
            Layout = Info.Layout or "Dual"
            assert(Layout == "Dual" or Layout == "Center" or Layout == "Left" or Layout == "Right", "Invalid tab layout")
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
            ParentTab = Info.ParentTab
            SidebarParent = Info.SidebarParent
            Category = if Info.ParentTab then nil else Info.Category
        else
            Name = select(1, ...)
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #(if ParentTab then ParentTab.SubTabRow elseif Category then Category.Items else Tabs):GetChildren()
        end

        -- Both navigation styles use hierarchical keys, but only strip tabs share a content holder.
        local Owner = ParentTab or SidebarParent
        local TabKey = if Owner then Owner.Key .. "/" .. Name else Name

        local TabButton: TextButton
        local TabLabel
        local TabIcon
        local TabStroke
        local _TabEntry

        local TabContainer
        local ColumnWidth = if Layout == "Center" then UDim.new(1, 0) else UDim.new(0.5, -4)
        local TabLeft
        local TabRight

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton, TabLabel, TabIcon, TabStroke, _TabEntry =
                CreateTabButton(Name, Icon, Order, ParentTab and ParentTab.SubTabRow,
                    if SidebarParent then SidebarParent.Tree.Items else Category and Category.Items)
            if SidebarParent then
                _TabEntry.Indent = New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Size = UDim2.fromOffset(14 + 14 * SidebarParent.Depth, 18),
                    Parent = TabButton,
                })
                ApplyTabButtonLayout(_TabEntry)
            end

            --// Tab Container \\--
            TabContainer = New("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = if ParentTab then ParentTab.SubHolder else Container,
            })

            local function CreateColumn(X)
                local Side = New("ScrollingFrame", {
                    AnchorPoint = Vector2.new(X, 0),
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    CanvasSize = UDim2.fromScale(0, 0),
                    Position = UDim2.fromScale(X, 0),
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    Size = UDim2.new(ColumnWidth, UDim.new(1, 0)),
                    Parent = TabContainer,
                })
                New("UIListLayout", {
                    Padding = UDim.new(0, 2),
                    Parent = Side,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 2),
                    PaddingLeft = UDim.new(0, 2),
                    PaddingRight = UDim.new(0, 2),
                    PaddingTop = UDim.new(0, 2),
                    Parent = Side,
                })
                do
                    New("Frame", {
                        BackgroundTransparency = 1,
                        LayoutOrder = -1,
                        Parent = Side,
                    })
                    New("Frame", {
                        BackgroundTransparency = 1,
                        LayoutOrder = 1,
                        Parent = Side,
                    })
                end
                return Side
            end

            TabLeft = CreateColumn(if Layout == "Right" then 1 else 0)
            if Layout == "Dual" then
                TabRight = CreateColumn(1)
            end
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            Button = TabButton,
            Container = TabContainer,
            Layout = Layout,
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

            Key = TabKey,
            Depth = if SidebarParent then SidebarParent.Depth + 1 else 0,
            SidebarParent = SidebarParent,
            ChildTabs = {},
            ParentTab = ParentTab,
            Category = Category,
            SubTabs = {},
            ActiveSubTab = nil,
            Label = TabLabel,
            Icon = TabIcon,
            SubTabStrip = nil :: ScrollingFrame?,
            SubTabRow = nil :: Frame?,
            SubTabPill = nil :: Frame?,
            PillTween = nil :: Tween?,
            StripOpen = false,
            StripSide = nil :: boolean?,
            StripSize = UDim2.fromOffset(0, 0),
            StripSizeTween = nil :: Tween?,
            StripToken = 0,
            StripTweens = {} :: { Tween },
            StopStripTweens = nil :: (() -> ())?,
            SubTabLayout = nil :: UIListLayout?,
            SubTabPadding = nil :: UIPadding?,
            SubTabStroke = nil :: UIStroke?,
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
            for _, Side in Tab.Sides do
                Side.Position = UDim2.new(Side.Position.X.Scale, 0, 0, Offset)
                Side.Size = UDim2.new(ColumnWidth, UDim.new(1, -Offset))
            end
        end
        table.insert(Tab.Connections, TabContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Tab:RefreshSides() end))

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
                Parent = if IsNested then ParentObj.Container else (Info.Side == 2 and TabRight or TabLeft),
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
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = TabboxHolder,
                    })
                )
                Library:AddOutline(TabboxHolder)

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
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0,
                    Size = UDim2.fromOffset(0, 34),
                    Text = "",
                    Parent = TabboxButtons,
                })

                local ButtonCorner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
                    TopRightRadius = UDim.new(0, WindowInfo.CornerRadius),
                    BottomRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, 0),
                    Parent = Button,
                }); table.insert(Library.SpecificCorners, ButtonCorner)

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
                    Padding = UDim.new(0, 8),
                    Parent = ButtonContent,
                })

                local ButtonIcon
                local BoxIcon = Library:GetCustomIcon(IconName)
                if BoxIcon then
                    ButtonIcon = Library:CreateIcon(BoxIcon, {
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        ImageTransparency = 0.5,
                        Size = IsNameEmpty and UDim2.fromOffset(16, 16) or UDim2.fromOffset(18, 18),
                        Parent = ButtonContent,
                    })
                end

                local ButtonLabel
                if not IsNameEmpty then
                    ButtonLabel = New("TextLabel", {
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        Size = UDim2.fromOffset(0, 16),
                        Text = Name,
                        TextSize = 15,
                        TextTransparency = 0.5,
                        Parent = ButtonContent,
                    })
                end

                local Line = Library:MakeLine(Button, {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                local Container = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    Position = UDim2.fromOffset(0, 35),
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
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
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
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

                    Container.Visible = true

                    Tabbox.ActiveTab = Tab
                    Tab:Resize()
                    Tabbox:RefreshPopOutPlaceholder()
                end

                function Tab:Hide()
                    Button.BackgroundTransparency = 0

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0.5
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0.5 })
                    end
                    Line.Visible = true
                    Container.Visible = false

                    Tabbox.ActiveTab = nil
                end

                function Tab:Resize()
                    if Tabbox.ActiveTab ~= Tab then
                        return
                    end

                    local ContentSize = (List.AbsoluteContentSize.Y / Library.DPIScale) + 14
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
                    TabboxHolder.Size = UDim2.new(1, 0, 0, FrameSize + 35)

                    if IsNested then
                        ParentObj:Resize()
                    end
                end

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

                    ButtonCorner.TopLeftRadius = UDim.new(0, TabIndex == FirstTab and Radius or 0)
                    ButtonCorner.TopRightRadius = UDim.new(0, TabIndex == LastTab and Radius or 0)
                end

                function Tab:Destroy()
                    Tab.Destroyed = true

                    if Tab.Connections then
                        for _, Connection in Tab.Connections do
                            Connection:Disconnect()
                        end
                    end

                    for _, Element in Tab.Elements do
                        if Element.Destroy then
                            Element:Destroy()
                        end
                    end

                    for _, SubDepbox in Tab.DependencyBoxes do
                        if SubDepbox.Destroy then
                            SubDepbox:Destroy()
                        end
                    end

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

                for _, Tab in Tabbox.Tabs do
                    if Tab.Destroy then
                        Tab:Destroy()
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
            assert(Info.PopOutPosition == nil or typeof(Info.PopOutPosition) == "UDim2", "PopOutPosition must be a UDim2 or nil")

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
                Parent = Info.Side == 2 and TabRight or TabLeft,
            })
            local BoxHolderList = New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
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

            do
                GroupboxHolder = New("Frame", {
                    BackgroundColor3 = "SurfaceColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = GroupboxHolder,
                    })
                )
                New("UIListLayout", {
                    Parent = GroupboxHolder,
                })
                Library:AddOutline(GroupboxHolder)

                GroupboxTop = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 8),
                    PaddingTop = UDim.new(0, 7),
                    Parent = GroupboxTop,
                })

                local BoxIcon = Library:GetCustomIcon(Info.IconName)
                if BoxIcon then
                    Library:CreateIcon(BoxIcon, {
                        AnchorPoint = Vector2.new(0, 0.5),
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "FontColor",
                        Position = UDim2.fromScale(0, 0.5),
                        Size = UDim2.fromOffset(14, 14),
                        Parent = GroupboxTop,
                    })
                end

                local RightInset = if Info.DisableCollapsing ~= true then 18 else 0
                local IconInset = BoxIcon and 22 or 0
                local TextsFrame = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(IconInset, 0),
                    Size = UDim2.new(1, -RightInset - IconInset, 0, 0),
                    Parent = GroupboxTop,
                })
                New("UIListLayout", {
                    Padding = UDim.new(0, 2),
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 1),
                    PaddingTop = UDim.new(0, 1),
                    Parent = TextsFrame,
                })

                GroupboxLabel = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    FontFace = "FontBold",
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Name,
                    TextSize = 13,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 1),
                    Parent = GroupboxLabel,
                })

                GroupboxDescription = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Description or "",
                    TextColor3 = "MutedFontColor",
                    TextSize = 12,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Visible = (Info.Description ~= nil),
                    Parent = TextsFrame,
                })

                GroupboxCollapseArrow = Library:CreateIcon(ArrowIcon, {
                    Visible = Info.DisableCollapsing ~= true,
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundTransparency = 1,
                    ImageColor3 = "MutedFontColor",
                    Position = UDim2.fromScale(1, 0.5),
                    Size = UDim2.fromOffset(16, 16),
                    Parent = GroupboxTop,
                }, true)

                GroupboxLine = Library:MakeLine(GroupboxHolder, {
                    LayoutOrder = 1,
                    Size = UDim2.new(1, 0, 0, 1),
                })
                Library.Registry[GroupboxLine].BackgroundColor3 = "InlineColor"
                GroupboxLine.BackgroundColor3 = GetSchemeValue("InlineColor")

                GroupboxContainer = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    LayoutOrder = 2,
                    ScrollBarImageColor3 = "FontColor",
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 2,
                    ScrollingEnabled = false,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })

                GroupboxList = New("UIListLayout", {
                    Padding = UDim.new(0, 7),
                    Parent = GroupboxContainer,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 9),
                    PaddingLeft = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 10),
                    PaddingTop = UDim.new(0, 8),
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

            local function RefreshBoxHolderLayout()
                BoxHolder.AutomaticSize = Enum.AutomaticSize.None
                BoxHolder.Size = UDim2.new(1, 0, 0, BoxHolderList.AbsoluteContentSize.Y / Library.DPIScale + 8)
                BoxHolder.AutomaticSize = Enum.AutomaticSize.Y
            end
            Groupbox.RefreshBoxHolderLayout = RefreshBoxHolderLayout

            local function CanResize()
                return Groupbox.Visible and (Groupbox.PoppedOut or Library.ActiveTab == Tab)
            end

            function Groupbox:Resize(Instant: boolean?)
                if Groupbox.Destroyed then return end
                if Instant then
                    PendingBoxes[Groupbox] = nil
                    Groupbox.ApplyResize(true)
                elseif CanResize() then
                    PendingBoxes[Groupbox] = true
                    ScheduleLayout()
                else
                    Groupbox.NeedsResize = true
                end
            end

            function Groupbox.ApplyResize(Instant)
                if not Instant and not CanResize() then
                    Groupbox.NeedsResize = true
                    return
                end
                Groupbox.NeedsResize = nil
                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                local TopSize = (GroupboxTop.AbsoluteSize.Y / Library.DPIScale)
                local ContentSize = (GroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 17
                local ContainerSize = ContentSize
                if Groupbox.PoppedOut then
                    ContainerSize = math.min(ContainerSize, GetPopOutBodyMaxHeight(Groupbox, TopSize + 1))
                elseif typeof(Info.MaxHeight) == "number" then
                    ContainerSize = math.min(ContainerSize, Info.MaxHeight)
                end

                local NeedsScroll = ContentSize > ContainerSize + 1
                GroupboxContainer.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                GroupboxContainer.ScrollingEnabled = NeedsScroll
                GroupboxContainer.ScrollBarImageTransparency = if NeedsScroll then 0.5 else 1

                local TargetSize = UDim2.new(1, 0, 0, if Groupbox.Collapsed then TopSize else (TopSize + 1 + ContainerSize))
                GroupboxContainer.Size = UDim2.new(1, 0, 0, ContainerSize)
                GroupboxLine.Visible = not Groupbox.Collapsed

                if not Instant and GroupboxHolder.Size ~= TargetSize and BoxHolder.Visible
                    and (Groupbox.PoppedOut or TabContainer.Visible) and Library.Toggled
                    and Library.Animations and Library.Animations.Groupbox then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxHolder, TweenInfo, { Size = TargetSize })
                    ResizeTween = Tween

                    Tween.Completed:Once(function()
                        if ResizeTween == Tween and not Groupbox.Destroyed then
                            ResizeTween = nil
                            RefreshBoxHolderLayout()
                        end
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
                PopOutPosition = Info.PopOutPosition,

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
                PendingBoxes[Groupbox] = nil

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

                for _, Element in Groupbox.Elements do
                    if Element.Destroy then
                        Element:Destroy()
                    end
                end
                table.clear(Groupbox.Elements)

                for _, SubDepbox in Groupbox.DependencyBoxes do
                    if SubDepbox.Destroy then
                        SubDepbox:Destroy()
                    end
                end
                table.clear(Groupbox.DependencyBoxes)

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
                if Visible then
                    Groupbox:Resize()
                end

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

            if Info.PoppedOut == true then
                --// The column may not be laid out yet, so there is no docked spot to fall back to
                Groupbox:SetPoppedOut(true, Info.PopOutPosition or UDim2.fromOffset(6, 6))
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
            if (Tab.ActiveChild and WindowInfo.TabLayout == "Side") or Library.ActiveTab == Tab or (Library.ActiveTab and Library.ActiveTab.ParentTab == Tab) then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        local SelectionTweens = {}

        function Tab:SetSelected(Selected: boolean)
            Tab.Selected = Selected == true
            if Tab.Tree then
                Tab.Tree:SetExpanded(Tab.Selected or Tab.ActiveChild ~= nil)
            end

            --// One tween set per switch: the old one is cancelled so a fast click-through
            --// picks up from where the last switch got to instead of snapping
            for Index, Tween in SelectionTweens do
                StopTween(Tween, true)
                SelectionTweens[Index] = nil
            end

            local Info = Library.TabSelectTweenInfo or Library.TweenInfo
            local function Tween(Object, Properties)
                if not Object then
                    return
                end

                local NewTween = TweenService:Create(Object, Info, Properties)
                table.insert(SelectionTweens, NewTween)
                NewTween:Play()
            end

            --// Sub-tabs share one sliding pill instead of each filling their own button
            Tween(TabButton, { BackgroundTransparency = if Selected and not ParentTab then 0 else 1 })
            Tween(TabStroke, { Transparency = if Selected and not ParentTab then 0 else 1 })
            local Highlight = Selected or (WindowInfo.TabLayout == "Side" and Tab.ActiveChild ~= nil)
            SetTabWeight(TabLabel, Highlight, ParentTab ~= nil)
            Tween(TabLabel, { TextTransparency = Highlight and 0 or 0.5 })
            Tween(TabIcon, { ImageTransparency = Highlight and 0 or 0.5 })
            if TabIcon and not Icon.Custom and (SidebarParent or Tab.Tree) then
                local Accent = WindowInfo.TabLayout == "Side" and Highlight
                FillInstance({ ImageColor3 = if Accent then "AccentColor" else "FontColor" }, TabIcon)
            end

            if SidebarParent then
                if Selected or Tab.ActiveChild then
                    SidebarParent.ActiveChild = Tab
                    SidebarParent.LastChild = Tab
                elseif SidebarParent.ActiveChild == Tab then
                    SidebarParent.ActiveChild = nil
                else
                    return
                end
                SidebarParent:SetSelected(false)
            end
        end

        function Tab:Show()
            if #Tab.ChildTabs > 0 and not next(Tab.Groupboxes) and not next(Tab.Tabboxes) then
                local Child = Tab.LastChild
                if Child and Child.Button.Visible then
                    Child:Show()
                    return
                end
                for _, Page in Tab.ChildTabs do
                    if Page.Button.Visible then
                        Page:Show()
                        return
                    end
                end
            end
            --// A parent opens its last used (or first visible) sub-tab instead of its own page
            if #Tab.SubTabs > 0 then
                local SubTab = Tab.ActiveSubTab
                if not (SubTab and SubTab.Button.Visible) then
                    SubTab = Tab.SubTabs[1]
                    for _, Candidate in Tab.SubTabs do
                        if Candidate.Button.Visible then
                            SubTab = Candidate
                            break
                        end
                    end
                end
                SubTab:Show()
                return
            end

            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            Tab:SetSelected(true)

            Window:ShowTabInfo(Name, Description)

            Library:PlayTabAnimation(Tab, true)
            Tab:RefreshSides()

            Library.ActiveTab = Tab
            for _, Box in Tab.Groupboxes do
                if Box.Visible and (Box.NeedsResize or PendingBoxes[Box]) then
                    Box:Resize(true)
                end
            end
            if ParentTab then
                ParentTab.ActiveSubTab = Tab
            end
            SyncSubTabStrips()

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            Tab:SetSelected(false)

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        -- Sidebar children are independent pages. Keep their buttons together when the layout changes.
        function Tab:AddTab(...)
            assert(not ParentTab and not Tab.SubTabStrip, "Use a normal tab as the sidebar parent")
            local ChildInfo
            if typeof((...)) == "table" then
                ChildInfo = table.clone((...))
            else
                local ChildName, ChildIcon, ChildDescription, ChildOrder = ...
                ChildInfo = { Name = ChildName, Icon = ChildIcon, Description = ChildDescription, Order = ChildOrder }
            end
            if not Tab.Tree then
                local Holder = New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = Order,
                    Visible = TabButton.Visible,
                    Parent = TabButton.Parent,
                })
                local List = New("UIListLayout", {
                    Padding = UDim.new(0, math.max(TabButtonsStyle.Gap, 2)),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = Holder,
                })
                local Items = New("Frame", { BackgroundTransparency = 1, Parent = Holder })
                local ItemsLayout = New("UIListLayout", {
                    Padding = List.Padding,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = Items,
                })
                Tab.Tree = { Holder = Holder, Layout = List, Items = Items, ItemsLayout = ItemsLayout, Expanded = Tab.Selected }
                local Tree = Tab.Tree

                -- Include the gap below the parent in the reveal. Counting visible rows
                -- also works before Roblox lays out a previously hidden branch.
                local function BranchHeight(Page)
                    local Height = TabBarHeight
                    if Page.Tree and Page.Tree.Expanded then
                        for _, Child in Page.ChildTabs do
                            if Child.Button.Visible then
                                Height += math.max(TabButtonsStyle.Gap, 2) + BranchHeight(Child)
                            end
                        end
                    end
                    return Height
                end

                function Tree:ResetLayout()
                    local Previous = self.Tween
                    self.Tween = nil
                    StopTween(Previous, true)
                    local Side = WindowInfo.TabLayout == "Side"
                    Holder.ClipsDescendants = false
                    Holder.AutomaticSize = if Side then Enum.AutomaticSize.Y else Enum.AutomaticSize.X
                    Holder.Size = if Side then UDim2.new(1, 0, 0, 0) else UDim2.fromOffset(0, TabBarHeight)
                    Items.AutomaticSize = Holder.AutomaticSize
                    Items.Size = Holder.Size
                    Items.Visible = not Side or self.Expanded == true
                end

                function Tree:SetExpanded(Expanded)
                    if self.Expanded == Expanded then return end
                    self.Expanded = Expanded
                    if WindowInfo.TabLayout ~= "Side" or not (Library.Animations and Library.Animations.TabSwitch) then
                        self:ResetLayout()
                        return
                    end

                    -- A sibling switch deselects and reselects this branch in the same turn.
                    -- Coalesce both changes before measuring or interrupting a running tween.
                    if self.Pending then return end
                    self.Pending = true
                    task.defer(function()
                        self.Pending = nil
                        if Tab.Destroyed or Library.Unloaded or WindowInfo.TabLayout ~= "Side" then return end
                        local Opening = self.Expanded
                        if self.Tween and self.Opening == Opening then return end
                        if not self.Tween and Items.Visible == Opening then return end

                        local Height = if Items.Visible then math.max(TabBarHeight,
                            Holder.AbsoluteSize.Y / math.max(Library.DPIScale, 0.01)) else TabBarHeight
                        local Previous = self.Tween
                        self.Tween = nil
                        StopTween(Previous, true)

                        -- Keep the rows at their natural size and move the rest of the
                        -- sidebar continuously, including the first and last pixels.
                        Holder.ClipsDescendants = true
                        Holder.AutomaticSize = Enum.AutomaticSize.None
                        Holder.Size = UDim2.new(1, 0, 0, Height)
                        Items.Visible = true
                        local Target = BranchHeight(Tab)
                        local Distance = math.abs(Target - Height)
                        if Distance < 0.5 then
                            self:ResetLayout()
                            return
                        end
                        local Duration = if Opening then 0.32 else 0.26
                        if Previous then
                            Duration *= math.clamp(Distance / (TabBarHeight * 2), 0.4, 1)
                        end
                        local Info = TweenInfo.new(Duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                        local Tween = TweenService:Create(Holder, Info, {
                            Size = UDim2.new(1, 0, 0, Target),
                        })
                        self.Opening = Opening
                        self.Tween = Tween
                        Tween.Completed:Once(function()
                            if self.Tween == Tween then self:ResetLayout() end
                        end)
                        Tween:Play()
                    end)
                end

                _TabEntry.Tree = Tab.Tree
                TabButton.LayoutOrder = -2147483648
                TabButton.Parent = Holder
                ApplyTabButtonLayout(_TabEntry)
            end
            ChildInfo.SidebarParent = Tab
            ChildInfo.Category = Category
            ChildInfo.Order = ChildInfo.Order or (#Tab.ChildTabs + 1)
            local Page = Window:AddTab(ChildInfo)
            table.insert(Tab.ChildTabs, Page)
            if Library.ActiveTab == Tab then
                Tab:Show()
            end
            return Page
        end

        function Tab:AddSubTab(...)
            assert(not Tab.Tree, "Use AddTab for children of a sidebar parent")
            if not Tab.SubTabStrip then
                Tab.SubTabStrip = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = function()
                        return Library.Scheme.BackgroundColor:Lerp(Color3.new(), 0.35)
                    end,
                    BackgroundTransparency = 1,
                    CanvasSize = UDim2.fromScale(0, 0),
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    ScrollingDirection = Enum.ScrollingDirection.X,
                    Size = UDim2.new(1, 0, 0, TabBarHeight),
                    Visible = false,
                    Parent = Container,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = Tab.SubTabStrip,
                    })
                )
                Tab.SubTabStroke = New("UIStroke", {
                    Color = "OutlineColor",
                    Enabled = false,
                    Transparency = 0.6,
                    Parent = Tab.SubTabStrip,
                })

                --// The pill sits outside the list so it can slide freely behind the labels
                Tab.SubTabPill = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = function()
                        return Library.Scheme.OutlineColor:Lerp(Library.Scheme.AccentColor, 0.24)
                    end,
                    BorderSizePixel = 0,
                    Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.fromOffset(0, TabBarHeight - 4),
                    Visible = false,
                    Parent = Tab.SubTabStrip,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = Tab.SubTabPill,
                    })
                )
                New("UIGradient", {
                    Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 150)),
                    Rotation = 90,
                    Parent = Tab.SubTabPill,
                })
                Tab.SubTabRow = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(0, 1),
                    Parent = Tab.SubTabStrip,
                })
                Tab.StopStripTweens = function()
                    Tab.StripToken += 1
                    for _, Tween in Tab.StripTweens do
                        Tween:Cancel()
                    end
                    table.clear(Tab.StripTweens)
                    if Tab.StripSizeTween then
                        Tab.StripSizeTween:Cancel()
                        Tab.StripSizeTween = nil
                    end
                end

                Tab.SubTabLayout = New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 2),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Parent = Tab.SubTabRow,
                })
                Tab.SubTabPadding = New("UIPadding", {
                    PaddingLeft = UDim.new(0, 2),
                    PaddingRight = UDim.new(0, 2),
                    Parent = Tab.SubTabStrip,
                })

                table.insert(
                    Tab.Connections,
                    Tab.SubTabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                        LayoutHeader()
                        MoveSubTabPill(Tab, true)
                    end)
                )

                Tab.SubHolder = New("Frame", {
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    Position = UDim2.fromOffset(0, TabBarHeight + 6),
                    Size = UDim2.new(1, 0, 1, -TabBarHeight - 6),
                    Visible = false,
                    Parent = Container,
                })
            end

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
            Info.ParentTab = Tab

            local SubTab = Window:AddTab(Info)
            table.insert(Tab.SubTabs, SubTab)
            LayoutHeader()

            --// The parent was showing its own (empty) page; move onto the new sub-tab
            if Library.ActiveTab == Tab then
                SubTab:Show()
            end

            return SubTab
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible
            if Tab.Tree then
                Tab.Tree.Holder.Visible = Visible
            end
            if not Visible and (Tab.Selected or Tab.ActiveChild) and Library.ActiveTab then
                Library.ActiveTab:Hide()
                if SidebarParent then
                    SidebarParent:Show()
                end
            end
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            local Item = if Tab.Tree then Tab.Tree.Holder else TabButton
            Item.LayoutOrder = Order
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
            if Tab.Destroyed then return end
            Tab.Destroyed = true
            local WasActive = Library.ActiveTab == Tab or Tab.ActiveChild ~= nil or Tab.Selected == true
            if Library.ActiveTab == Tab then
                Tab:Hide()
            end
            for _, Child in table.clone(Tab.ChildTabs) do
                Child:Destroy()
            end
            if SidebarParent then
                local Index = table.find(SidebarParent.ChildTabs, Tab)
                if Index then
                    table.remove(SidebarParent.ChildTabs, Index)
                end
                if SidebarParent.LastChild == Tab then
                    SidebarParent.LastChild = nil
                end
                if WasActive and not SidebarParent.Destroyed and not Library.Unloaded then
                    SidebarParent:Show()
                end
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

            for _, Groupbox in Tab.Groupboxes do
                if Groupbox.Destroy then
                    Groupbox:Destroy()
                end
            end
            table.clear(Tab.Groupboxes)

            for _, Tabbox in Tab.Tabboxes do
                if Tabbox.Destroy then
                    Tabbox:Destroy()
                end
            end
            table.clear(Tab.Tabboxes)

            for _, DepGroupbox in Tab.DependencyGroupboxes do
                if DepGroupbox.Destroy then
                    DepGroupbox:Destroy()
                end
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

            if Tab.Tree then
                Tab.Tree:ResetLayout()
                Tab.Tree.Holder:Destroy()
            end
            Library.Tabs[TabKey] = nil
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

        return Tab
    end

    --// A baked-in Home tab: who you are, how the session is running, the place you're
    --// in and where to find us. Every window gets one, pinned above all tabs and categories.
    function Window:AddHomeTab(...)
        local Info

        if select("#", ...) == 1 and typeof(...) == "table" then
            Info = select(1, ...)
        else
            Info = { Name = select(1, ...) }
        end
        Info = Info or {}

        local Name = Info.Name or "Home"
        local Description = Info.Description
        local Tooltip = Info.Tooltip
        local Icon = Info.Icon or "house"

        --// Always above every tab and every category, whatever order they were added in
        local Order = tonumber(Info.Order) or -1000

        local MarketplaceService = cloneref(game:GetService("MarketplaceService"))
        local TeleportService = cloneref(game:GetService("TeleportService"))
        local HttpService = cloneref(game:GetService("HttpService"))

        local TabButton: TextButton
        local TabLabel
        local TabIcon
        local TabStroke
        local TabContainer

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton, TabLabel, TabIcon, TabStroke = CreateTabButton(Name, Icon, Order)

            TabContainer = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarThickness = 0,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 10),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingTop = UDim.new(0, 6),
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                PaddingBottom = UDim.new(0, 6),
                Parent = TabContainer,
            })
        end

        local Tab = {
            Name = Name,
            Description = Description,
            IsHomeTab = true,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            Button = TabButton,
            Container = TabContainer,
            Sides = {},

            Elements = {},
            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},
        }

        --// Shared bits \\--
        local function Corner(Parent, Radius)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Radius or Library.CornerRadius),
                    Parent = Parent,
                })
            )
        end

        local function Card(LayoutOrder, Height, Parent)
            local Frame = New("Frame", {
                BackgroundColor3 = "MainColor",
                LayoutOrder = LayoutOrder,
                Size = if typeof(Height) == "number" then UDim2.new(1, -2, 0, Height) else Height,
                Parent = Parent or TabContainer,
            })
            Corner(Frame)
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = "OutlineColor",
                Parent = Frame,
            })

            return Frame
        end

        local function Eyebrow(Text, Parent, LayoutOrder)
            return New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                LayoutOrder = LayoutOrder or 0,
                Size = UDim2.new(1, 0, 0, 12),
                Text = Text,
                TextColor3 = "MutedFontColor",
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Parent,
            })
        end

        local function Tile(Parent, LayoutOrder, Size)
            local Frame = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                LayoutOrder = LayoutOrder,
                Size = Size,
                Parent = Parent,
            })
            Corner(Frame, math.max(Library.CornerRadius - 2, 4))
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = "OutlineColor",
                Transparency = 0.4,
                Parent = Frame,
            })

            return Frame
        end

        local function Notify(Title, Body)
            Library:Notify({ Title = Title, Description = Body, Time = 4 })
        end

        local function Copy(Value, Title)
            if not setclipboard then
                Notify(Title, Value)
                return
            end

            setclipboard(Value)
            Notify(Title, "Copied to your clipboard.")
        end

        ----------------------------------------------------------------------
        --// Profile card \\--
        ----------------------------------------------------------------------
        local Profile = Card(0, 132)
        Profile.ClipsDescendants = true

        local AvatarImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 1),
            BackgroundTransparency = 1,
            Image = string.format("rbxthumb://type=AvatarBust&id=%d&w=420&h=420", LocalPlayer.UserId),
            ImageTransparency = 1,
            Position = UDim2.new(1, 6, 1, 0),
            ScaleType = Enum.ScaleType.Fit,
            Size = UDim2.new(0, 150, 1, 0),
            Parent = Profile,
        })

        --// Soft edge: the picture dissolves into the card on its left instead of ending
        --// on a hard line against it
        New("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.32, 0.55),
                NumberSequenceKeypoint.new(0.62, 0),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Parent = AvatarImage,
        })

        Library:AddAvatarImage(AvatarImage)

        --// Fades up once the thumbnail is actually loaded, so it never pops in
        task.spawn(function()
            local Ok = pcall(function()
                cloneref(game:GetService("ContentProvider")):PreloadAsync({ AvatarImage })
            end)

            if not AvatarImage.Parent then
                return
            end

            if not Ok then
                AvatarImage.ImageTransparency = 0
                return
            end

            TweenService:Create(AvatarImage, Library.GlideTweenInfo, {
                ImageTransparency = 0,
            }):Play()
        end)

        local ProfileText = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(16, 14),
            Size = UDim2.new(1, -180, 1, -28),
            Parent = Profile,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 2),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ProfileText,
        })

        Eyebrow("WELCOME BACK", ProfileText, 0)

        local DisplayLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontBold",
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 26),
            Text = LocalPlayer.DisplayName,
            TextSize = 22,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = ProfileText,
        })

        local HandleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 16),
            Text = "@" .. LocalPlayer.Name,
            TextColor3 = "MutedFontColor",
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = ProfileText,
        })

        --// Both name labels go through the spoiler system, so the sidebar card and this
        --// one are always hiding or showing the same thing
        Library:AddSpoilerLabel(DisplayLabel)
        Library:AddSpoilerLabel(HandleLabel)

        local ChipRow = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 16, 1, -14),
            Size = UDim2.new(1, -180, 0, 26),
            Parent = Profile,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = ChipRow,
        })

        --// A chip reads as on (accent) or off (muted); the caller owns the state
        local function Chip(Text, IconName, LayoutOrder, Active, OnClick)
            local Button = New("TextButton", {
                AutoButtonColor = false,
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = "BackgroundColor",
                LayoutOrder = LayoutOrder,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                Parent = ChipRow,
            })
            Corner(Button, 13)
            local Stroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = "OutlineColor",
                Parent = Button,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 9),
                PaddingRight = UDim.new(0, 11),
                Parent = Button,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = Button,
            })

            local ChipIcon = Library:CreateIcon(Library:GetIcon(IconName), {
                BackgroundTransparency = 1,
                ImageColor3 = "MutedFontColor",
                LayoutOrder = 0,
                Size = UDim2.fromOffset(13, 13),
                Parent = Button,
            })

            local ChipLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                LayoutOrder = 1,
                Size = UDim2.fromOffset(0, 26),
                Text = Text,
                TextColor3 = "MutedFontColor",
                TextSize = 12,
                Parent = Button,
            })

            local State = Active == true
            local function SetRegistryKey(Object, Property, Key)
                if Object and Library.Registry[Object] then
                    Library.Registry[Object][Property] = Key
                end
            end
            local function Paint()
                local Accent = Library.Scheme.AccentColor
                local BgKey = if State then "DarkAccentColor" else "BackgroundColor"
                local StrokeKey = if State then "AccentColor" else "OutlineColor"
                local TextKey = if State then "AccentColor" else "MutedFontColor"

                SetRegistryKey(Button, "BackgroundColor3", BgKey)
                SetRegistryKey(Stroke, "Color", StrokeKey)
                SetRegistryKey(ChipLabel, "TextColor3", TextKey)
                SetRegistryKey(ChipIcon, "ImageColor3", TextKey)

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundColor3 = if State then GetSchemeValue("DarkAccentColor") else Library.Scheme.BackgroundColor,
                }):Play()
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = if State then Accent else Library.Scheme.OutlineColor,
                }):Play()
                TweenService:Create(ChipLabel, Library.TweenInfo, {
                    TextColor3 = if State then Accent else GetSchemeValue("MutedFontColor"),
                }):Play()
                SetIconProperties(ChipIcon, {
                    ImageColor3 = if State then Accent else GetSchemeValue("MutedFontColor"),
                })
            end

            Button.MouseButton1Click:Connect(function()
                State = not State
                Paint()
                OnClick(State)
            end)

            Paint()

            return {
                Button = Button,
                Set = function(Value: boolean)
                    State = Value == true
                    Paint()
                end,
            }
        end

        --// Name hides both name labels here and the one in the sidebar card; on by default
        local NameChip
        NameChip = Chip("Name", "eye-off", 0, Library.Spoiler, function(State)
            Library:SetSpoiler(State)
        end)

        --// Avatar blanks every avatar image the library shows; off by default
        local AvatarChip
        AvatarChip = Chip("Avatar", "user", 1, Library.HideAvatar, function(State)
            Library:SetAvatarHidden(State)
        end)

        Tab.NameChip = NameChip
        Tab.AvatarChip = AvatarChip

        ----------------------------------------------------------------------
        --// Performance card: FPS and ping, each with a live history \\--
        ----------------------------------------------------------------------
        local Perf = Card(1, 152)
        New("UIPadding", {
            PaddingTop = UDim.new(0, 14),
            PaddingBottom = UDim.new(0, 12),
            PaddingLeft = UDim.new(0, 16),
            PaddingRight = UDim.new(0, 16),
            Parent = Perf,
        })

        local Graphs = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 78),
            Parent = Perf,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 26),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Graphs,
        })

        local BarCount = 44
        local GoodColor = Color3.fromRGB(126, 201, 155)
        local LiveColor = Color3.fromRGB(165, 231, 193)

        --// One metric: title, min/avg/max, the current reading, and a bar history
        local function Graph(Title, Unit, LayoutOrder)
            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                LayoutOrder = LayoutOrder,
                Size = UDim2.new(0.5, -13, 1, 0),
                Parent = Graphs,
            })

            local Head = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 13),
                Parent = Holder,
            })

            New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Size = UDim2.new(0.5, 0, 1, 0),
                Text = Title,
                TextColor3 = "MutedFontColor",
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Head,
            })

            local Range = New("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0.7, 0, 1, 0),
                Text = "",
                TextColor3 = "MutedFontColor",
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = Head,
            })

            local ValueLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontBold",
                Position = UDim2.fromOffset(0, 18),
                Size = UDim2.new(1, 0, 0, 22),
                Text = "--",
                TextSize = 20,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })

            local UnitLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Position = UDim2.fromOffset(0, 22),
                Size = UDim2.new(1, 0, 0, 14),
                Text = Unit,
                TextColor3 = "MutedFontColor",
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })

            local Bars = New("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.new(1, 0, 0, 24),
                Parent = Holder,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 2),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Bottom,
                Parent = Bars,
            })

            local BarList = {}
            for Index = 1, BarCount do
                local Bar = New("Frame", {
                    BackgroundColor3 = GoodColor,
                    BackgroundTransparency = 0.45,
                    BorderSizePixel = 0,
                    LayoutOrder = Index,
                    Size = UDim2.new(1 / BarCount, -2, 0.12, 0),
                    Parent = Bars,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(0, 1),
                    Parent = Bar,
                })

                table.insert(BarList, Bar)
            end

            return {
                Value = ValueLabel,
                Unit = UnitLabel,
                Range = Range,
                Bars = BarList,
                History = {},
                Min = math.huge,
                Max = 0,
                Total = 0,
                Samples = 0,
                Warmup = true,
            }
        end

        local FpsGraph = Graph("FPS", "fps", 0)
        local PingGraph = Graph("Ping", "ms", 1)

        --// The unit sits right after the number, so it follows the number's width
        local function PlaceUnit(Graph, Text: string)
            if Graph.LastText == Text then
                return
            end
            Graph.LastText = Text
            Graph.Value.Text = Text
            local Width = Library:GetTextBounds(Text, Graph.Value.FontFace, 20)
            Graph.Unit.Position = UDim2.fromOffset(math.ceil(Width) + 5, 22)
        end

        local function PushSample(Graph, Value: number, Ceiling: number)
            --// The first reading lands while the UI is still being built, so skip it
            --// completely rather than polluting min/avg/max or the bar history
            if Graph.Warmup then
                Graph.Warmup = false
                return
            end

            table.insert(Graph.History, Value)
            if #Graph.History > BarCount then
                table.remove(Graph.History, 1)
            end

            Graph.Min = math.min(Graph.Min, Value)
            Graph.Max = math.max(Graph.Max, Value)
            Graph.Total += Value
            Graph.Samples += 1

            local Average = Graph.Total / math.max(Graph.Samples, 1)
            Graph.Range.Text = string.format(
                "min %d   avg %d   max %d",
                math.round(Graph.Min),
                math.round(Average),
                math.round(Graph.Max)
            )

            --// Bars are scaled against the busiest reading on screen, never a flat line
            local Peak = math.max(Ceiling, Graph.Max, 1)
            local Count = #Graph.History
            for Index, Bar in Graph.Bars do
                local Sample = Graph.History[Index - (BarCount - Count)]
                if Sample == nil then
                    Bar.Size = UDim2.new(1 / BarCount, -2, 0.1, 0)
                    Bar.BackgroundTransparency = 0.8
                    continue
                end

                local Newest = Index == BarCount
                Bar.Size = UDim2.new(1 / BarCount, -2, math.clamp(Sample / Peak, 0.1, 1), 0)
                Bar.BackgroundColor3 = if Newest then LiveColor else GoodColor
                Bar.BackgroundTransparency = if Newest then 0.1 else 0.45
            end
        end

        ----------------------------------------------------------------------
        --// Session row: players, executions, uptime \\--
        ----------------------------------------------------------------------
        New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 1, -44),
            Size = UDim2.new(1, 0, 0, 1),
            Parent = Perf,
        })

        local SessionRow = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 34),
            Parent = Perf,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = SessionRow,
        })

        local function SessionStat(Title, LayoutOrder)
            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                LayoutOrder = LayoutOrder,
                Size = UDim2.new(1 / 3, 0, 1, 0),
                Parent = SessionRow,
            })

            local ValueLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontBold",
                Size = UDim2.new(1, 0, 0, 17),
                Text = "--",
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })

            New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Position = UDim2.fromOffset(0, 18),
                Size = UDim2.new(1, 0, 0, 14),
                Text = Title,
                TextColor3 = "MutedFontColor",
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })

            return ValueLabel
        end

        local PlayersValue = SessionStat("Players", 0)
        local ExecsValue = SessionStat("Execs", 1)
        local SessionValue = SessionStat("Session", 2)

        ExecsValue.Text = tostring(Library.ExecCount or 1)

        ----------------------------------------------------------------------
        --// Bottom row: the place you're in, and where to find us \\--
        ----------------------------------------------------------------------
        local BottomRow = New("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Size = UDim2.new(1, -2, 0, 186),
            Parent = TabContainer,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = BottomRow,
        })

        local GameCard = Card(0, UDim2.new(0.5, -5, 1, 0), BottomRow)
        New("UIPadding", {
            PaddingTop = UDim.new(0, 14),
            PaddingBottom = UDim.new(0, 12),
            PaddingLeft = UDim.new(0, 14),
            PaddingRight = UDim.new(0, 14),
            Parent = GameCard,
        })

        local GameIcon = New("ImageLabel", {
            BackgroundColor3 = "BackgroundColor",
            ImageTransparency = 1,
            Size = UDim2.fromOffset(44, 44),
            Parent = GameCard,
        })
        Corner(GameIcon, math.max(Library.CornerRadius - 2, 4))

        --// rbxthumb GameIcon is keyed by the universe id (game.GameId), not the place id.
        --// Don't gate on ImageLabel.IsLoaded: Roblox leaves IsLoaded false while ImageTransparency == 1.
        local function TryGameIcon(Url: string): boolean
            if not GameIcon.Parent then
                return false
            end

            local Status = nil
            local Ok = pcall(function()
                cloneref(game:GetService("ContentProvider")):PreloadAsync({ Url }, function(_, FetchStatus)
                    Status = FetchStatus
                end)
            end)

            if not GameIcon.Parent then
                return false
            end

            if Ok and Status == Enum.AssetFetchStatus.Failure then
                return false
            end

            GameIcon.Image = Url
            TweenService:Create(GameIcon, Library.GlideTweenInfo, {
                ImageTransparency = 0,
            }):Play()

            return true
        end

        local GameName = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontBold",
            Position = UDim2.fromOffset(54, 2),
            Size = UDim2.new(1, -54, 0, 18),
            Text = "Loading place...",
            TextSize = 14,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = GameCard,
        })

        local GameMeta = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.fromOffset(54, 22),
            Size = UDim2.new(1, -54, 0, 15),
            Text = "",
            TextColor3 = "MutedFontColor",
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = GameCard,
        })

        --// Server actions \\--
        local Actions = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 60),
            Size = UDim2.new(1, 0, 0, 56),
            Parent = GameCard,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Actions,
        })

        local function Action(Text, IconName, LayoutOrder, OnClick)
            local Button = New("TextButton", {
                AutoButtonColor = false,
                BackgroundColor3 = "BackgroundColor",
                LayoutOrder = LayoutOrder,
                Size = UDim2.new(0.25, -5, 1, 0),
                Text = "",
                Parent = Actions,
            })
            Corner(Button, math.max(Library.CornerRadius - 2, 4))
            local ActionStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = "OutlineColor",
                Transparency = 0.4,
                Parent = Button,
            })

            local ActionIcon = Library:CreateIcon(Library:GetIcon(IconName), {
                AnchorPoint = Vector2.new(0.5, 0),
                BackgroundTransparency = 1,
                ImageColor3 = "MutedFontColor",
                ImageTransparency = 0.15,
                Position = UDim2.new(0.5, 0, 0, 13),
                Size = UDim2.fromOffset(17, 17),
                Parent = Button,
            })

            local ActionLabel = New("TextLabel", {
                AnchorPoint = Vector2.new(0.5, 1),
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Position = UDim2.new(0.5, 0, 1, -9),
                Size = UDim2.new(1, -4, 0, 13),
                Text = Text,
                TextColor3 = "MutedFontColor",
                TextSize = 11,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = Button,
            })

            --// Hover lifts the whole tile to full contrast and warms the outline, so it
            --// reads as a control rather than a flat panel
            local Scale = New("UIScale", { Parent = Button })
            BindInteraction(Button, {
                Scale = Scale,
                PressScale = 0.97,
                OnHover = function(Hovering)
                    TweenService:Create(Button, Library.HoverTweenInfo, {
                        BackgroundColor3 = if Hovering
                            then Library:GetBetterColor(Library.Scheme.BackgroundColor, 10)
                            else Library.Scheme.BackgroundColor,
                    }):Play()
                    TweenService:Create(ActionStroke, Library.HoverTweenInfo, {
                        Color = if Hovering
                            then Library:GetLighterColor(Library.Scheme.OutlineColor)
                            else Library.Scheme.OutlineColor,
                        Transparency = if Hovering then 0 else 0.4,
                    }):Play()
                    TweenService:Create(ActionLabel, Library.HoverTweenInfo, {
                        TextColor3 = if Hovering then Library.Scheme.FontColor else GetSchemeValue("MutedFontColor"),
                    }):Play()
                    TweenIcon(ActionIcon, {
                        ImageColor3 = if Hovering then Library.Scheme.FontColor else GetSchemeValue("MutedFontColor"),
                        ImageTransparency = if Hovering then 0 else 0.15,
                    })
                end,
            })

            Button.MouseButton1Click:Connect(OnClick)

            return Button
        end

        --// The public server list is an executor http call; without one, only rejoin works
        local function FetchServers(SortOrder: string?): { any }?
            local Request = (syn and syn.request) or (http and http.request) or http_request or request
            local Order = if SortOrder == "Desc" then "Desc" else "Asc"
            local Url = string.format(
                "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100",
                game.PlaceId,
                Order
            )

            local Body
            if typeof(Request) == "function" then
                local Ok, Response = pcall(Request, { Url = Url, Method = "GET" })
                if Ok and typeof(Response) == "table" then
                    Body = Response.Body
                end
            end

            if Body == nil then
                local Ok, Response = pcall(function()
                    return game:HttpGet(Url)
                end)
                if Ok then
                    Body = Response
                end
            end

            if typeof(Body) ~= "string" then
                return nil
            end

            local Ok, Decoded = pcall(HttpService.JSONDecode, HttpService, Body)
            if not (Ok and typeof(Decoded) == "table" and typeof(Decoded.data) == "table") then
                return nil
            end

            return Decoded.data
        end

        local Joining = false

        local function JoinServer(SortOrder: string, Pick: (({ any }) -> any))
            if Joining then
                return
            end
            Joining = true

            task.spawn(function()
                local Servers = FetchServers(SortOrder)
                if not Servers then
                    Joining = false
                    Notify("Server list", "This executor can't read the server list.")
                    return
                end

                local Choice = Pick(Servers)
                if not Choice then
                    Joining = false
                    Notify("Server list", "No other server to join right now.")
                    return
                end

                local Ok, Error = pcall(function()
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, Choice.id, LocalPlayer)
                end)

                if not Ok then
                    Joining = false
                    Notify("Teleport failed", tostring(Error))
                else
                    task.delay(3, function()
                        Joining = false
                    end)
                end
            end)
        end

        Action("Rejoin", "rotate-cw", 0, function()
            local Ok, Error = pcall(function()
                TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
            end)

            if not Ok then
                Notify("Rejoin failed", tostring(Error))
            end
        end)

        Action("Hop", "shuffle", 1, function()
            JoinServer("Desc", function(Servers)
                local Candidates = {}
                for _, Server in Servers do
                    if Server.id ~= game.JobId and (Server.playing or 0) < (Server.maxPlayers or 0) then
                        table.insert(Candidates, Server)
                    end
                end

                return Candidates[math.random(1, math.max(#Candidates, 1))]
            end)
        end)

        Action("Lowest", "users", 2, function()
            JoinServer("Asc", function(Servers)
                local Best, BestCount = nil, math.huge
                for _, Server in Servers do
                    local Playing = Server.playing or 0
                    if Server.id ~= game.JobId and Playing < BestCount and Playing < (Server.maxPlayers or 0) then
                        Best, BestCount = Server, Playing
                    end
                end

                return Best
            end)
        end)

        Action("Job ID", "copy", 3, function()
            Copy(game.JobId, "Job ID")
        end)

        do
            local Export = New("TextButton", {
                BackgroundColor3 = "MainColor",
                FontFace = "FontMedium",
                LayoutOrder = 3,
                Size = UDim2.new(1, -2, 0, 36),
                Text = "Export Console",
                TextColor3 = "FontColor",
                TextSize = 13,
                Parent = TabContainer,
            })
            Corner(Export)
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = "OutlineColor",
                Parent = Export,
            })
            Export.MouseButton1Click:Connect(function()
                local Title = "Export Console"
                if not setclipboard then
                    Notify(Title, "Clipboard access is unavailable.")
                    return
                end

                local Success, History = pcall(function()
                    return game:GetService("LogService"):GetLogHistory()
                end)
                if not Success or type(History) ~= "table" then
                    Notify(Title, "Could not read the console history.")
                    return
                end
                if #History == 0 then
                    Notify(Title, "The console is empty.")
                    return
                end

                local Lines = table.create(#History)
                for Index, Entry in ipairs(History) do
                    Lines[Index] = Entry.message
                end
                local Copied, Result = pcall(setclipboard, table.concat(Lines, "\n"))
                if Copied and Result ~= false then
                    Notify(Title, string.format("Copied %d console messages to your clipboard.", #History))
                else
                    Notify(Title, "Could not copy the console history.")
                end
            end)
        end

        local GameFooter = New("TextLabel", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 14),
            Text = "",
            TextColor3 = "MutedFontColor",
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = GameCard,
        })

        do
            local Job = tostring(game.JobId)
            local Short = if #Job > 12 then Job:sub(1, 8) .. "..." .. Job:sub(-4) else Job
            GameFooter.Text = string.format("Job %s  ·  Place %d", Short, game.PlaceId)
        end

        ----------------------------------------------------------------------
        --// Links \\--
        ----------------------------------------------------------------------
        local LinksCard = Card(1, UDim2.new(0.5, -5, 1, 0), BottomRow)
        New("UIPadding", {
            PaddingTop = UDim.new(0, 14),
            PaddingBottom = UDim.new(0, 12),
            PaddingLeft = UDim.new(0, 14),
            PaddingRight = UDim.new(0, 14),
            Parent = LinksCard,
        })

        Eyebrow("LINKS", LinksCard, 0)

        local LinkList = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 22),
            Size = UDim2.new(1, 0, 1, -22),
            Parent = LinksCard,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = LinkList,
        })

        local function LinkRow(Title, Subtitle, IconName, LayoutOrder, Value)
            local Row = Tile(LinkList, LayoutOrder, UDim2.new(1, 0, 0, 46))

            Library:CreateIcon(Library:GetIcon(IconName), {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundTransparency = 1,
                ImageColor3 = "MutedFontColor",
                Position = UDim2.new(0, 12, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                Parent = Row,
            })

            New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontBold",
                Position = UDim2.new(0, 38, 0.5, -15),
                Size = UDim2.new(1, -86, 0, 15),
                Text = Title,
                TextSize = 13,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Row,
            })

            New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontMedium",
                Position = UDim2.new(0, 38, 0.5, 2),
                Size = UDim2.new(1, -86, 0, 14),
                Text = Subtitle,
                TextColor3 = "MutedFontColor",
                TextSize = 12,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Row,
            })

            local CopyButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                AutoButtonColor = false,
                BackgroundColor3 = "MainColor",
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(30, 30),
                Text = "",
                Parent = Row,
            })
            Corner(CopyButton, math.max(Library.CornerRadius - 3, 4))
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = "OutlineColor",
                Transparency = 0.4,
                Parent = CopyButton,
            })
            Library:CreateIcon(Library:GetIcon("copy"), {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                ImageColor3 = "MutedFontColor",
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(14, 14),
                Parent = CopyButton,
            })

            local Scale = New("UIScale", { Parent = CopyButton })
            BindInteraction(CopyButton, {
                Scale = Scale,
                PressScale = 0.94,
                OnHover = function(Hovering)
                    TweenService:Create(CopyButton, Library.TweenInfo, {
                        BackgroundColor3 = if Hovering
                            then Library:GetBetterColor(Library.Scheme.MainColor, 8)
                            else Library.Scheme.MainColor,
                    }):Play()
                end,
            })

            CopyButton.MouseButton1Click:Connect(function()
                Copy(Value, Title)
            end)

            return Row
        end

        --// Defaults come from Library.Discord so a script that already set its invite
        --// and site gets them here too
        local DiscordInfo = Library.Discord or {}
        local Invite = Info.Invite or DiscordInfo.Invite or ""
        local InviteCode = Invite:match("([%w%-]+)%s*$") or ""
        local InviteLink = if Invite:match("^https?://") then Invite else string.format("https://discord.gg/%s", InviteCode)

        local Website = Info.Website
        if not Website and typeof(DiscordInfo.Links) == "table" then
            for _, Link in DiscordInfo.Links do
                if typeof(Link) == "table" and Link.Url then
                    Website = Link.Url
                    break
                end
            end
        end
        Website = Website or ""

        if Invite ~= "" then
            LinkRow(
                Info.CommunityName or "Community",
                if InviteCode ~= "" then "discord.gg/" .. InviteCode else InviteLink,
                "message-circle",
                0,
                InviteLink
            )
        end

        if Website ~= "" then
            LinkRow(
                Info.WebsiteName or "Website",
                (Website:gsub("^https?://", ""):gsub("/$", "")),
                "globe",
                1,
                Website
            )
        end

        ----------------------------------------------------------------------
        --// Live updates: only while the tab is the one on screen \\--
        ----------------------------------------------------------------------
        local StepConnection, SampleThread
        local FrameTime = 1 / 60

        local function ReadPing(): number
            local Ok, Value = pcall(function()
                local Network = game:GetService("Stats"):FindFirstChild("Network")
                local Items = Network and Network:FindFirstChild("ServerStatsItem")
                local Ping = Items and Items:FindFirstChild("Data Ping")
                return Ping and (Ping :: any):GetValue()
            end)

            if not Ok or typeof(Value) ~= "number" then
                return 0
            end

            return Value
        end

        local function FormatSession(Seconds: number): string
            local Total = math.max(math.floor(Seconds), 0)
            local Hours = math.floor(Total / 3600)
            local Minutes = math.floor((Total % 3600) / 60)
            local Secs = Total % 60

            if Hours > 0 then
                return string.format("%dh %dm", Hours, Minutes)
            end

            return string.format("%dm %ds", Minutes, Secs)
        end

        local PlaceCreator = nil

        local function PlayerCount(): string
            return string.format("%d/%d", #Players:GetPlayers(), math.max(Players.MaxPlayers, 1))
        end

        local function RefreshSession()
            local Count = PlayerCount()
            PlayersValue.Text = Count
            SessionValue.Text = FormatSession(os.clock() - (Library.LoadedAt or os.clock()))

            if GameMeta.Parent then
                GameMeta.Text = if PlaceCreator
                    then string.format("by %s  ·  %s players", PlaceCreator, Count)
                    else string.format("%s players", Count)
            end
        end

        local function StartLive()
            if Tab.Destroyed or Library.Unloaded or not Library.Toggled then
                return
            end

            if not StepConnection then
                StepConnection = RunService.RenderStepped:Connect(function(DeltaTime: number)
                    if ActiveTask and ActiveTask.Style == "Loading" and not ActiveTask.Completed then
                    local Phase = (os.clock() - ActiveTask.StartedAt) * 6
                    for Index, Dot in LoadingDots do
                        local Lift = math.max(0, math.sin(Phase - Index * 0.9))
                        Dot.Position = UDim2.new(1, -23 + (Index - 1) * 9, 0.5, -4 * Lift)
                        Dot.BackgroundTransparency = 0.55 * (1 - Lift)
                    end
                end
                FrameTime += (DeltaTime - FrameTime) * 0.1
                    PlaceUnit(FpsGraph, tostring(math.clamp(math.round(1 / math.max(FrameTime, 1e-4)), 0, 999)))
                end)
            end

            if not SampleThread then
                SampleThread = task.spawn(function()
                    while Library.ActiveTab == Tab and Library.Toggled and not Tab.Destroyed and not Library.Unloaded do
                        PushSample(FpsGraph, math.clamp(1 / math.max(FrameTime, 1e-4), 0, 999), 60)

                        local Ping = ReadPing()
                        if Ping > 0 then
                            PushSample(PingGraph, Ping, 100)
                            PlaceUnit(PingGraph, tostring(math.round(Ping)))
                        else
                            PlaceUnit(PingGraph, "--")
                            PingGraph.Range.Text = "no data"
                        end

                        RefreshSession()
                        task.wait(0.5)
                    end

                    SampleThread = nil
                end)
            end
        end

        local function StopLive()
            if StepConnection then
                StepConnection:Disconnect()
                StepConnection = nil
            end

            if SampleThread then
                pcall(task.cancel, SampleThread)
                SampleThread = nil
            end
        end

        function Tab:RefreshLive()
            if Library.ActiveTab == Tab and Library.Toggled and not Tab.Destroyed and not Library.Unloaded then
                StartLive()
            else
                StopLive()
            end
        end

        --// Place details come in late, so they are filled when they arrive
        task.spawn(function()
            local IconLoaded = false
            if game.GameId and game.GameId > 0 then
                IconLoaded = TryGameIcon(string.format("rbxthumb://type=GameIcon&id=%d&w=150&h=150", game.GameId))
            end

            local Ok, Product = pcall(function()
                return MarketplaceService:GetProductInfo(game.PlaceId)
            end)

            if not (Ok and typeof(Product) == "table") then
                if not IconLoaded and game.PlaceId and game.PlaceId > 0 then
                    TryGameIcon(string.format("rbxthumb://type=Asset&id=%d&w=150&h=150", game.PlaceId))
                end
                GameName.Text = "This place"
                return
            end

            --// Fallback: the place's own icon asset, then place thumbnail
            if not IconLoaded and GameIcon.Parent then
                local IconAsset = tonumber(Product.IconImageAssetId) or 0
                if IconAsset > 0 then
                    IconLoaded = TryGameIcon(string.format("rbxassetid://%d", IconAsset))
                end
                if not IconLoaded and game.PlaceId and game.PlaceId > 0 then
                    TryGameIcon(string.format("rbxthumb://type=Asset&id=%d&w=150&h=150", game.PlaceId))
                end
            end

            if GameName.Parent then
                GameName.Text = tostring(Product.Name or "This place")
            end

            if typeof(Product.Creator) == "table" and Product.Creator.Name then
                PlaceCreator = tostring(Product.Creator.Name)
            end

            RefreshSession()
        end)

        RefreshSession()
        PlaceUnit(FpsGraph, "--")
        PlaceUnit(PingGraph, "--")

        ----------------------------------------------------------------------
        --// Tab plumbing: same contract as the other built-in tabs \\--
        ----------------------------------------------------------------------
        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        local SelectionTweens = {}

        function Tab:SetSelected(Selected: boolean)
            Tab.Selected = Selected == true

            for Index, Tween in SelectionTweens do
                StopTween(Tween, true)
                SelectionTweens[Index] = nil
            end

            local Info = Library.TabSelectTweenInfo or Library.TweenInfo
            local function Tween(Object, Properties)
                if not Object then
                    return
                end

                local NewTween = TweenService:Create(Object, Info, Properties)
                table.insert(SelectionTweens, NewTween)
                NewTween:Play()
            end

            Tween(TabButton, { BackgroundTransparency = Selected and 0 or 1 })
            Tween(TabStroke, { Transparency = Selected and 0 or 1 })
            SetTabWeight(TabLabel, Selected)

            Tween(TabLabel, { TextTransparency = Selected and 0 or 0.5 })
            if TabIcon then
                Tween(TabIcon, { ImageTransparency = Selected and 0 or 0.5 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            Tab:SetSelected(true)
            Library:PlayTabAnimation(Tab, true)
            Window:ShowTabInfo(Name, Description)

            Library.ActiveTab = Tab
            SyncSubTabStrips()
            StartLive()
        end

        function Tab:Hide()
            Tab:SetSelected(false)
            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            StopLive()
            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end

            if Window.Home == Tab then
                Window:SetTabLayout(Window:GetTabLayout())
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
            Tab.Destroyed = true
            StopLive()

            for _, Connection in Tab.Connections do
                Connection:Disconnect()
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if Library.ActiveTab == Tab then
                Tab:Hide()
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

            Library.Tabs[Tab.Key or Name] = nil
            if Library.HomeTab == Tab then
                Library.HomeTab = nil
            end
            if Window.Home == Tab and not Library.Unloaded then
                Window:SetTabLayout(Window:GetTabLayout())
            end
        end

        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(function()
            Tab:Show()
        end)

        Tab.Container = TabContainer

        --// Keyed apart from the script's own tabs: a script is free to have a tab called
        --// "Home" too, and neither should stand on the other
        local TabKey = Info.Key or "__Home"
        Tab.Key = TabKey
        Library.Tabs[TabKey] = Tab
        Library.HomeTab = Tab

        if Info.AutoShow ~= false then
            Tab:Show()
        end

        return Tab
    end

    --// A baked-in Discord tab: server card, live counts and one-click invite copy
    function Window:AddDiscordTab(...)
        local Info

        if select("#", ...) == 1 and typeof(...) == "table" then
            Info = select(1, ...)
        elseif select("#", ...) > 1 then
            Info = { Name = select(1, ...), Invite = select(2, ...) }
        else
            Info = { Invite = select(1, ...) }
        end
        Info = Info or {}

        local Name = Info.Name or "Discord"
        local Description = Info.Description
        local Tooltip = Info.Tooltip
        local Order = Info.Order
        local Icon = Info.Icon or "message-circle"

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        --// Invite may be a bare code, discord.gg/code or a full url \\--
        local Invite = if typeof(Info.Invite) == "string" then Info.Invite else ""
        local InviteCode = Invite:match("([%w%-]+)%s*$") or ""
        local InviteLink = if Invite:match("^https?://") then Invite else string.format("https://discord.gg/%s", InviteCode)

        local TabButton: TextButton
        local TabLabel
        local TabIcon
        local TabStroke
        local TabContainer

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton, TabLabel, TabIcon, TabStroke = CreateTabButton(Name, Icon, Order)

            --// Tab Container \\--
            TabContainer = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarThickness = 0,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
            New("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 8),
                VerticalAlignment = Enum.VerticalAlignment.Top,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 8),
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                Parent = TabContainer,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Description = Description,
            IsDiscordTab = true,

            Invite = InviteLink,
            InviteCode = InviteCode,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Elements = {},

            Window = Window,
            Button = TabButton,
            Container = TabContainer,
        }

        local function Corner(Parent, Radius)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Radius or Library.CornerRadius),
                    Parent = Parent,
                })
            )
        end

        --// Card \\--
        local Card = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            Size = UDim2.new(1, -16, 0, 0),
            Parent = TabContainer,
        })
        New("UISizeConstraint", {
            MaxSize = Vector2.new(464, 100000),
            Parent = Card,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Card,
        })
        Corner(Card)
        New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = Card })

        -- Center short cards, but keep the banner reachable when the content scrolls.
        local Layout = TabContainer:FindFirstChildOfClass("UIListLayout")
        local function AlignCard()
            Layout.VerticalAlignment = if Card.AbsoluteSize.Y + 16 * Library.DPIScale < TabContainer.AbsoluteSize.Y
                then Enum.VerticalAlignment.Center else Enum.VerticalAlignment.Top
        end
        Card:GetPropertyChangedSignal("AbsoluteSize"):Connect(AlignCard)
        TabContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(AlignCard)

        -- A self-contained orbital illustration. No extra image requests.
        local Banner = New("Frame", {
            BackgroundColor3 = Color3.new(1, 1, 1),
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 96),
            Parent = Card,
        })
        Corner(Banner)
        New("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 31, 85)),
                ColorSequenceKeypoint.new(0.64, Color3.fromRGB(79, 78, 205)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 103, 239)),
            }),
            Rotation = 16,
            Parent = Banner,
        })

        local function Disc(Position, Diameter, Color, Transparency)
            local Shape = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = Color,
                BackgroundTransparency = Transparency or 0,
                Position = Position,
                Size = UDim2.fromOffset(Diameter, Diameter),
                Parent = Banner,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Shape })
            return Shape
        end

        local White = Color3.new(1, 1, 1)
        local Orbit = UDim2.new(1, -78, 0, 66)
        for _, Diameter in { 122, 190, 278 } do
            local Ring = Disc(Orbit, Diameter, White, 1)
            New("UIStroke", { Color = White, Transparency = 0.81, Parent = Ring })
        end
        for Index = 1, 18 do
            local X, Y = (Index * 37 % 97) / 100, (Index * 53 % 79) + 8
            Disc(UDim2.new(X, 0, 0, Y), Index % 4 == 0 and 3 or 2, White, 0.28 + Index % 3 * 0.2)
        end
        Disc(UDim2.new(1, -165, 0, 28), 8, Color3.fromRGB(255, 196, 159))
        Disc(UDim2.new(1, -28, 0, 31), 5, White)
        local Planet = Disc(Orbit, 86, White)
        New("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(251, 219, 255)),
                ColorSequenceKeypoint.new(0.44, Color3.fromRGB(167, 151, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(70, 48, 175)),
            }),
            Rotation = 58,
            Parent = Planet,
        })
        Library:CreateIcon(Library:GetCustomIcon("message-circle"), {
            Position = UDim2.fromOffset(20, 17),
            Size = UDim2.fromOffset(16, 16),
            Parent = Banner,
        })
        New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontBold",
            Position = UDim2.fromOffset(42, 16),
            Size = UDim2.fromOffset(72, 18),
            Text = "Discord",
            TextColor3 = White,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Banner,
        })

        local Body = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Size = UDim2.fromScale(1, 0),
            ZIndex = 2,
            Parent = Card,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 20),
            PaddingLeft = UDim.new(0, 20),
            PaddingRight = UDim.new(0, 20),
            PaddingTop = UDim.new(0, 10),
            Parent = Body,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 12),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Body,
        })
        local Header = New("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 46),
            Parent = Body,
        })

        local ServerName = Info.Title or Info.Server or Name

        --// A file on disk goes through getcustomasset; anything else (asset id, lucide
        --// name, url) takes the library's usual icon path
        local AvatarIcon
        if typeof(Info.Image) == "string" and Info.Image ~= "" then
            if getcustomasset and Info.Image:match("%.%a+$") and not Info.Image:match("^%a+://") then
                local Success, Asset = pcall(getcustomasset, Info.Image)
                if Success and typeof(Asset) == "string" then
                    AvatarIcon = { Url = Asset, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero, Custom = true }
                end
            end

            AvatarIcon = AvatarIcon or Library:GetCustomIcon(Info.Image)
        end

        local Avatar = New("Frame", {
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromOffset(0, -39),
            Size = UDim2.fromOffset(72, 72),
            Parent = Header,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 20), Parent = Avatar })
        New("UIStroke", { Color = "BackgroundColor", Thickness = 4, Parent = Avatar })

        local InitialsLabel
        local function UpdateInitials()
            if not InitialsLabel then return end
            local Initials = ""
            for Word in ServerName:gmatch("[%w]+") do
                Initials ..= Word:sub(1, 1):upper()
                if #Initials == 2 then break end
            end
            InitialsLabel.Text = if Initials ~= "" then Initials else "D"
        end

        if AvatarIcon then
            local Image = Library:CreateIcon(AvatarIcon, {
                Size = UDim2.fromScale(1, 1),
                Parent = Avatar,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 20), Parent = Image })
        else
            InitialsLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                FontFace = "FontBold",
                Size = UDim2.fromScale(1, 1),
                Text = "",
                TextColor3 = "AccentColor",
                TextSize = 26,
                Parent = Avatar,
            })
            UpdateInitials()
        end

        local Titles = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(86, 0),
            Size = UDim2.new(1, -86, 1, 0),
            Parent = Header,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 2),
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = Titles,
        })

        local NameLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontBold",
            Size = UDim2.new(1, 0, 0, 25),
            Text = ServerName,
            TextSize = 21,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Titles,
        })

        local HandleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 15),
            Text = if InviteCode ~= "" then "discord.gg/" .. InviteCode else (Info.Subtitle or ""),
            TextColor3 = "MutedFontColor",
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Titles,
        })
        HandleLabel.Visible = HandleLabel.Text ~= ""

        local Stats = New("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 18),
            Parent = Body,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 16),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Stats,
        })

        local function Presence(OrderIndex, Color)
            local Holder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                LayoutOrder = OrderIndex,
                Size = UDim2.fromScale(0, 1),
                Parent = Stats,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 6),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = Holder,
            })
            local Dot = New("Frame", {
                BackgroundColor3 = Color,
                Size = UDim2.fromOffset(8, 8),
                Parent = Holder,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Dot })
            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                TextColor3 = "MutedFontColor",
                TextSize = 13,
                Parent = Holder,
            })
            return Holder, Label
        end

        local OnlinePill, OnlineLabel = Presence(0, Color3.fromRGB(54, 199, 126))
        local MembersPill, MembersLabel = Presence(1, "MutedFontColor")

        --// Blurb \\--
        local Blurb = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 4,
            Size = UDim2.fromScale(1, 0),
            Text = Info.Text or "Get release notes, ask for help, and meet the community.",
            TextColor3 = "MutedFontColor",
            TextSize = 14,
            LineHeight = 1.15,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Body,
        })

        Blurb.Visible = Blurb.Text ~= ""

        --// Buttons \\--
        local function MakeButton(ButtonText, Primary, Parent, ButtonOrder)
            local BgKey = if Primary then Color3.fromRGB(83, 95, 224) else "MainColor"
            local Button = New("TextButton", {
                BackgroundColor3 = BgKey,
                FontFace = "FontBold",
                LayoutOrder = ButtonOrder,
                Text = ButtonText,
                TextColor3 = if Primary then White else "FontColor",
                TextTruncate = Enum.TextTruncate.AtEnd,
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
                OnHover = function(Hovering)
                    local Base = if Primary then BgKey else Library.Scheme.MainColor
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundColor3 = if Hovering then Library:GetBetterColor(Base, if Primary then -12 else 8) else Base,
                    }):Play()
                end,
            })

            return Button
        end

        local function RunAction(Action, Copied)
            if typeof(Action) == "function" then
                Action()
            elseif typeof(Action) == "string" then
                if setclipboard then
                    setclipboard(Action)
                end
                Library:Notify({
                    Title = Copied,
                    Description = if setclipboard then "Link copied to clipboard." else Action,
                    Time = 3,
                })
            end
        end

        local Actions = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 5,
            Size = UDim2.fromScale(1, 0),
            Parent = Body,
        })
        local Grid = New("UIGridLayout", {
            CellPadding = UDim2.fromOffset(8, 8),
            CellSize = UDim2.new(1, 0, 0, 38),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Actions,
        })
        local JoinText = Info.ButtonText or "Copy invite"
        local JoinButton = MakeButton(JoinText, true, Actions, 0)
        JoinButton.Visible = InviteCode ~= "" or Info.Callback ~= nil

        JoinButton.MouseButton1Click:Connect(function()
            if Info.Callback then
                Info.Callback(InviteLink)
            end

            if setclipboard then
                setclipboard(InviteLink)

                JoinButton.Text = "Copied"
                task.delay(1.4, function()
                    if JoinButton.Parent then
                        JoinButton.Text = JoinText
                    end
                end)
            end

            Library:Notify({
                Title = ServerName,
                Description = if setclipboard then InviteLink .. " copied to clipboard." else InviteLink,
                Time = 4,
            })
        end)

        --// Extra links: { { Text = "Website", Url = "https://..." }, ... } \\--
        local Links = Info.Links
        local LinkCount = if typeof(Links) == "table" then #Links else 0
        if LinkCount > 0 then
            for Index, Entry in Links do
                local LinkText = Entry.Text or Entry[1] or "Link"
                local Action = Entry.Action or Entry.Url or Entry[2]
                local Button = MakeButton(LinkText, false, Actions, Index)

                Button.MouseButton1Click:Connect(function()
                    RunAction(Action, LinkText)
                end)
            end
        end

        local function LayoutActions()
            local Count = LinkCount + (JoinButton.Visible and 1 or 0)
            Actions.Visible = Count > 0
            local Width = Body.AbsoluteSize.X / Library.DPIScale - 40
            local Columns = math.clamp(math.floor((Width + 8) / 132), 1, math.max(1, math.min(Count, 3)))
            Grid.CellSize = UDim2.new(1 / Columns, -math.ceil(8 * (Columns - 1) / Columns), 0, 38)
        end
        Body:GetPropertyChangedSignal("AbsoluteSize"):Connect(LayoutActions)
        LayoutActions()

        local Footer = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 7,
            Size = UDim2.fromScale(1, 0),
            Text = Info.Footer or "",
            TextColor3 = "MutedFontColor",
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Body,
        })
        Footer.Visible = Footer.Text ~= ""

        --// Counts \\--
        local function Format(Number)
            if typeof(Number) ~= "number" then
                return nil
            end

            if Number >= 1000000 then
                return (string.format("%.1fM", Number / 1000000):gsub("%.0M", "M"))
            elseif Number >= 1000 then
                return (string.format("%.1fK", Number / 1000):gsub("%.0K", "K"))
            end

            return tostring(math.floor(Number))
        end

        function Tab:SetCounts(Online: number?, Members: number?)
            local OnlineText = Format(Online)
            local MembersText = Format(Members)

            OnlinePill.Visible = OnlineText ~= nil
            MembersPill.Visible = MembersText ~= nil
            Stats.Visible = OnlinePill.Visible or MembersPill.Visible

            OnlineLabel.Text = if OnlineText then OnlineText .. " online" else ""
            MembersLabel.Text = if MembersText then MembersText .. " members" else ""
        end

        Tab:SetCounts(Info.Online, Info.Members)

        --// Live invite lookup, when the executor can make requests \\--
        function Tab:Refresh()
            if InviteCode == "" then
                return
            end

            local Request = (syn and syn.request) or (http and http.request) or http_request or request
            if typeof(Request) ~= "function" then
                return
            end

            task.spawn(function()
                local Success, Response = pcall(Request, {
                    Url = string.format("https://discord.com/api/v10/invites/%s?with_counts=true", InviteCode),
                    Method = "GET",
                })
                if not Success or typeof(Response) ~= "table" or typeof(Response.Body) ~= "string" then
                    return
                end

                local Decoded
                Success, Decoded = pcall(function()
                    return cloneref(game:GetService("HttpService")):JSONDecode(Response.Body)
                end)
                if not Success or typeof(Decoded) ~= "table" then
                    return
                end

                if not Info.Title and typeof(Decoded.guild) == "table" and typeof(Decoded.guild.name) == "string" then
                    ServerName = Decoded.guild.name
                    NameLabel.Text = ServerName
                    UpdateInitials()
                end

                Tab:SetCounts(Decoded.approximate_presence_count, Decoded.approximate_member_count)
            end)
        end

        if Info.Fetch ~= false then
            Tab:Refresh()
        end

        function Tab:SetInvite(NewInvite: string)
            Invite = if typeof(NewInvite) == "string" then NewInvite else ""
            InviteCode = Invite:match("([%w%-]+)%s*$") or ""
            InviteLink = if Invite:match("^https?://") then Invite else string.format("https://discord.gg/%s", InviteCode)

            Tab.Invite = InviteLink
            Tab.InviteCode = InviteCode

            HandleLabel.Text = if InviteCode ~= "" then "discord.gg/" .. InviteCode else ""
            HandleLabel.Visible = HandleLabel.Text ~= ""
            JoinButton.Visible = InviteCode ~= "" or Info.Callback ~= nil
            LayoutActions()
        end

        function Tab:SetServerName(NewName: string)
            ServerName = NewName or Name
            NameLabel.Text = ServerName
            UpdateInitials()
        end

        function Tab:SetText(NewText: string)
            Blurb.Text = NewText or ""
            Blurb.Visible = Blurb.Text ~= ""
        end

        function Tab:Destroy()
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
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:RefreshSides()
            AlignCard()
            LayoutActions()
        end
        function Tab:Resize()
            Tab:RefreshSides()
        end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = if Hovering then 0.25 else 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = if Hovering then 0.25 else 0.5 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = 0,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()
            SetTabWeight(TabLabel, true)

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0 })
            end

            Library:PlayTabAnimation(Tab, true)

            Window:ShowTabInfo(Name, Description)

            Tab:RefreshSides()

            Library.ActiveTab = Tab
            SyncSubTabStrips()

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()
            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = 1,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()
            SetTabWeight(TabLabel, false)

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0.5 })
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end

            if Window.Discord == Tab then
                Window:SetTabLayout(Window:GetTabLayout())
            end
        end

        function Tab:SetTooltip(TooltipText: string?)
            Tab.Tooltip = TooltipText

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(TooltipText) == "string" then
                Tab.TooltipTable = Library:AddTooltip(TooltipText, nil, TabButton)
            end
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if Info.AutoShow == false then
            --// The built-in tab never steals the opening page; it only shows if nothing else claims it
            task.defer(function()
                if not Library.ActiveTab and TabButton.Parent then
                    Tab:Show()
                end
            end)
        elseif not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Tab.Card = Card
        Tab.Container = TabContainer
        setmetatable(Tab, BaseGroupbox)

        Library.Tabs[Name] = Tab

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

        local TabContainer

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton, TabLabel, TabIcon, TabStroke = CreateTabButton(Name, Icon, Order)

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
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()

            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = 0,
            }):Play()

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()
            SetTabWeight(TabLabel, true)

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0 })
            end

            Library:PlayTabAnimation(Tab, true)

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = 1,
            }):Play()

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()
            SetTabWeight(TabLabel, false)

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0.5 })
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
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
            Tab.Destroyed = true

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if Library.ActiveTab == Tab then
                Tab:Hide()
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

        return TabContainer, Tab
    end

    function Window:AddDialog(Idx, Info)
        Info = Library:Validate(Info, Templates.Dialog)

        local DialogFrame
        local DialogOverlay
        local DialogContainer
        local ButtonsHolder
        local FooterButtonsList = {}

        DialogOverlay = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Active = false,
            ZIndex = 9000,
            Visible = true,
            Parent = MainFrame,
        })
        TweenService:Create(DialogOverlay, Library.GlideTweenInfo, {
            BackgroundTransparency = 0.45,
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
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = DialogFrame,
            })
        )
        Library:AddOutline(DialogFrame)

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
            PaddingBottom = UDim.new(0, 15),
            PaddingLeft = UDim.new(0, 15),
            PaddingRight = UDim.new(0, 15),
            PaddingTop = UDim.new(0, 15),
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
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0,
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
            PaddingTop = UDim.new(0, 5),
            Parent = ButtonsHolder,
        })

        local Dialog = {
            Destroyed = false,
            Elements = {},
            Container = DialogContainer,
            OutsideClickDismiss = Info.OutsideClickDismiss,
        }

        function Dialog:Resize()
            local MaxWidth = (MainFrame.AbsoluteSize.X / Library.DPIScale) * 0.75
            local MinWidth = 400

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
                local RequiredWidth = TotalButtonWidth + ((ButtonCount - 1) * 8) + 30
                TargetWidth = math.max(MinWidth, math.min(RequiredWidth, MaxWidth))
            end

            DialogFrame.Size = UDim2.fromOffset(TargetWidth, 0)

            local _DescX, DescY = Library:GetTextBounds(DescriptionLabel.Text, DescriptionLabel.FontFace, DescriptionLabel.TextSize, TargetWidth - 30)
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

            if Library.ActiveDialog == Dialog then
                Library.ActiveDialog = nil
            end

            for Index = #Dialog.Elements, 1, -1 do
                local Element = Dialog.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(Dialog.Elements)

            local CloseTween = TweenService:Create(DialogScale, Library.TweenInfo, { Scale = 0.94 })
            TweenService:Create(DialogOverlay, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            CloseTween:Play()

            task.delay(Library.TweenInfo.Time, function()
                DialogOverlay:Destroy()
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
                Size = UDim2.fromOffset(0, 26),
                LayoutOrder = ButtonInfo.Order or 0,
                ZIndex = 2,
                Parent = ButtonsHolder,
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
                BorderColor3 = BtnOutline,
                BackgroundTransparency = WaitTime > 0 and 0.5 or 0,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            local _BtnPadding = New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or ButtonIdx,
                TextColor3 = TextColor,
                TextTransparency = WaitTime > 0 and 0.5 or 0,
                TextSize = 14,
                ZIndex = 2,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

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
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius),
                        Parent = ProgressBar
                    })
                )
            end

            local IsActive = WaitTime <= 0

            local ButtonWrap = {
                Container = ButtonContainer,
                SetDisabled = function(self, Disabled)
                    IsActive = not Disabled
                    if Disabled then
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
                    else
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0 }):Play()
                    end
                end
            }

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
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
                    ButtonWrap:SetDisabled(false)
                    if ProgressBar then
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

        Dialog:Resize()

        Library.ActiveDialog = Dialog
        return Dialog
    end

    local GuiProperties = { "BackgroundTransparency" }
    local ImageProperties = { "BackgroundTransparency", "ImageTransparency" }
    local TextProperties = { "BackgroundTransparency", "TextTransparency" }
    local StrokeProperties = { "Transparency" }

    local OpenPosition = MainFrame.Position

    local function FadeInstance(Desc, Properties)
        local Cache = TransparencyCache[Desc]
        if not Cache then
            Cache = {}
            TransparencyCache[Desc] = Cache
        end

        for _, Prop in Properties do
            if not Library.Toggled then
                Cache[Prop] = Desc[Prop]
            end

            if Cache[Prop] ~= nil and Cache[Prop] ~= 1 then
                TweenService:Create(Desc, Library.WindowAnimationInfo, {
                    [Prop] = Library.Toggled and Cache[Prop] or 1,
                }):Play()
            end
        end
    end

    function Window:Toggle(Value: boolean?)
        if Fading then
            return
        end

        if Library.ActiveLoading then
            if Value == true then
                return
            end

            if not Library.Toggled then
                return
            end
        end

        if typeof(Value) == "boolean" then
            Library.Toggled = Value
        else
            Library.Toggled = not Library.Toggled
        end

        SetWeatherShown(Library.Toggled)

        if Library.Animations and Library.Animations.ToggleWindow == true then
            local FadeTime = Library.WindowAnimationInfo.Time
            Fading = true

            --// Everything fades together while the window drifts a few pixels down (out) or up (in)
            local Drift = UDim2.fromOffset(0, Library.WindowSlideOffset)
            if Library.Toggled then
                MainFrame.Position = OpenPosition + Drift
                MainFrame.Visible = true

                TweenService:Create(MainFrame, Library.WindowAnimationInfo, {
                    Position = OpenPosition,
                }):Play()
            else
                OpenPosition = MainFrame.Position

                TweenService:Create(MainFrame, Library.WindowAnimationInfo, {
                    Position = OpenPosition + Drift,
                }):Play()
            end

            FadeInstance(MainFrame, { "BackgroundTransparency" })

            for _, Instance in MainFrame:GetDescendants() do
                if Instance == TopBar then
                    continue
                end

                if Instance:IsA("GuiObject") then
                    local ClassName = Instance.ClassName
                    if ClassName == "ImageLabel" or ClassName == "ImageButton" then
                        FadeInstance(Instance, ImageProperties)
                    elseif ClassName == "TextLabel" or ClassName == "TextBox" or ClassName == "TextButton" then
                        FadeInstance(Instance, TextProperties)
                    else
                        FadeInstance(Instance, GuiProperties)
                    end
                elseif Instance.ClassName == "UIStroke" then
                    FadeInstance(Instance, StrokeProperties)
                end
            end

            task.delay(FadeTime, function()
                MainFrame.Visible = Library.Toggled
                if not Library.Toggled then
                    MainFrame.Position = OpenPosition
                end
                Fading = false
            end)
        else
            MainFrame.Visible = Library.Toggled
        end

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
            if IsClickInput(Input) then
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

    --// Minimized window: live frame times, rotating readings and an expanded session summary.
    do
        local IslandColor = Color3.fromRGB(14, 14, 16)
        local IslandText = Color3.fromRGB(235, 235, 240)
        local IslandMuted = Color3.fromRGB(178, 180, 194)
        local IslandGlide = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local IslandFade = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        local IslandOut = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In)

        local RestHeight, HoverHeight = 40, 72
        local SeedSize = UDim2.fromOffset(90, 30)

        local Island = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            AutoButtonColor = false,
            BackgroundColor3 = IslandColor,
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Position = UDim2.new(0.5, 0, 0, 4),
            Size = SeedSize,
            Text = "",
            Visible = false,
            ZIndex = 50,
            Parent = ScreenGui,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Island,
        })
        local IslandStroke = New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = "AccentColor",
            Transparency = 1,
            Parent = Island,
        })
        table.insert(Library.Scales, New("UIScale", { Parent = Island }))

        local StatWidth = 82
        local StatRise = 14
        local IslandRow = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, -36, 0, 20),
            ZIndex = 51,
            Parent = Island,
        })

        -- Each bar represents the slowest frame in a quarter-second sample.
        local Bars = {}
        for Index = 1, 9 do
            local Bar = New("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset((Index - 1) * 4, 18),
                Size = UDim2.fromOffset(2, 3),
                ZIndex = 52,
                Parent = IslandRow,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Bar })
            Bars[Index] = Bar
        end

        local IslandTitle = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontBold",
            Position = UDim2.fromOffset(45, 0),
            Size = UDim2.new(1, -45 - StatWidth - 6, 1, 0),
            Text = WindowInfo.Title or "",
            TextColor3 = IslandText,
            TextSize = 15,
            TextTransparency = 1,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 51,
            Parent = IslandRow,
        })

        local StatHolder = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(StatWidth, 18),
            ZIndex = 51,
            Parent = IslandRow,
        })

        local function MakeStatLabel()
            return New("TextLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundTransparency = 1,
                FontFace = "FontBold",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromScale(1, 1),
                Text = "",
                TextColor3 = IslandMuted,
                TextSize = 14,
                TextTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 51,
                Parent = StatHolder,
            })
        end

        local FPSLabel, PingLabel = MakeStatLabel(), MakeStatLabel()
        local StatFront, StatBack = FPSLabel, PingLabel

        -- Keep the glyph attached to the reading as it slides through the clipped row.
        local function AddStatIcon(Label, IconName)
            local Glyph = Library:GetCustomIcon(IconName)
            if not Glyph then return end
            local Image = Library:CreateIcon(Glyph, {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(15, 15),
                ImageColor3 = "AccentColor",
                ImageTransparency = Label.TextTransparency,
                ZIndex = 52,
                Parent = Label,
            })
            Label:GetPropertyChangedSignal("TextTransparency"):Connect(function()
                Image.ImageTransparency = Label.TextTransparency
            end)
        end
        AddStatIcon(FPSLabel, "activity")
        AddStatIcon(PingLabel, "wifi")

        local IslandHint = New("TextLabel", {
            BackgroundTransparency = 1,
            FontFace = "FontBold",
            Size = UDim2.fromScale(1, 1),
            Text = "Open  ↗",
            TextColor3 = "AccentColor",
            TextSize = 14,
            TextTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 52,
            Parent = StatHolder,
        })

        local Summary = New("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            FontFace = "FontMedium",
            Position = UDim2.new(0.5, 0, 0.5, 26),
            Size = UDim2.new(1, -36, 0, 18),
            Text = "",
            TextColor3 = IslandMuted,
            TextSize = 13,
            TextTransparency = 1,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 51,
            Parent = Island,
        })

        local ActiveTask
        local TaskRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -40, 1, 0),
            Position = UDim2.fromOffset(20, 0),
            Visible = false,
            ZIndex = 54,
            Parent = Island,
        })
        local TaskIcon = Library:CreateIcon(nil, {
            ImageColor3 = "AccentColor", Position = UDim2.fromOffset(0, 12),
            Size = UDim2.fromOffset(18, 18), Parent = TaskRow,
        })
        local function TaskLabel(X, Y, Width, Bold)
            return New("TextLabel", {
                BackgroundTransparency = 1, RichText = false,
                Position = UDim2.new(X < 0 and 1 or 0, X, 0, Y),
                Size = UDim2.new(Width > 0 and 0 or 1, Width, 0, 18),
                FontFace = Bold and "FontBold" or "FontMedium",
                TextSize = Bold and 14 or 12, Text = "",
                TextColor3 = Bold and IslandText or IslandMuted,
                TextXAlignment = X < 0 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, Parent = TaskRow,
            })
        end
        local TaskTitle = TaskLabel(26, 5, -80, true)
        local TaskDetail = TaskLabel(26, 24, -36, false)
        local TaskHeight = 62
        local TaskMetric = TaskLabel(-52, 5, 52, true)
        local LoadingDots = {}
        for Index = 1, 3 do
            local Dot = New("Frame", {
                BackgroundColor3 = "AccentColor", BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(1, -23 + (Index - 1) * 9, 0.5, 0),
                Size = UDim2.fromOffset(5, 5), Visible = false, Parent = TaskRow,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Dot })
            LoadingDots[Index] = Dot
        end

        local function UpdateTaskMetric(Activity)
            if Activity.Style == "Timer" then
                local Seconds = math.floor((Activity.CompletedAt or os.clock()) - Activity.StartedAt)
                TaskMetric.Text = string.format("%02d:%02d:%02d", Seconds // 3600, Seconds // 60 % 60, Seconds % 60)
            elseif Activity.Style == "Counter" then
                TaskMetric.Text = tostring(Activity.Value)
            elseif Activity.Style == "Progress" then
                TaskMetric.Text = string.format("%d%%", math.floor(Activity.Progress * 100))
            end
        end
        local TaskTrack = New("Frame", {
            BackgroundColor3 = Color3.fromRGB(61, 61, 68),
            Size = UDim2.new(1, -26, 0, 4), Position = UDim2.fromOffset(26, 48),
            Parent = TaskRow,
        })
        local TaskFill = New("Frame", {
            BackgroundColor3 = "AccentColor", Size = UDim2.fromScale(0, 1), Parent = TaskTrack,
        })
        for _, Bar in { TaskTrack, TaskFill } do
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Bar })
        end

        local Minimized = false
        local Hovering = false

        --// Live readings: FPS is measured here, ping comes from Stats when the
        --// executor exposes it
        local StatConnection
        local StatIndex = 1
        local FrameTime = 1 / 60

        local function ReadFPS(): string
            return string.format("%d FPS", math.clamp(math.round(1 / math.max(FrameTime, 1e-4)), 0, 999))
        end

        local function ReadPing(): string
            local Ok, Value = pcall(function()
                --// Looked up by name: the Network tree is not part of the Stats type
                local Network = game:GetService("Stats"):FindFirstChild("Network")
                local Items = Network and Network:FindFirstChild("ServerStatsItem")
                local Ping = Items and Items:FindFirstChild("Data Ping")
                return Ping and (Ping :: any):GetValue()
            end)

            if not Ok or typeof(Value) ~= "number" then
                return "-- ms"
            end

            return string.format("%d ms", math.clamp(math.round(Value), 0, 9999))
        end

        local StatReaders = { ReadFPS, ReadPing }

        local function CurrentStatText(): string
            return StatReaders[StatIndex]()
        end

        --// The swap: the old reading lifts away while the new one rises into its place
        local function SwapStat()
            StatIndex = if StatIndex >= #StatReaders then 1 else StatIndex + 1

            StatBack.Text = CurrentStatText()
            StatBack.Position = UDim2.new(0, 0, 0.5, StatRise)
            StatBack.TextTransparency = 1

            TweenService:Create(StatFront, IslandFade, {
                Position = UDim2.new(0, 0, 0.5, -StatRise),
                TextTransparency = 1,
            }):Play()
            TweenService:Create(StatBack, IslandGlide, {
                Position = UDim2.fromScale(0, 0.5),
                TextTransparency = if Hovering then 1 else 0,
            }):Play()

            StatFront, StatBack = StatBack, StatFront
        end

        local function UpdateSummary()
            local Seconds = math.max(0, math.floor(os.clock() - Library.LoadedAt))
            Summary.Text = string.format("%s    ·    %s    ·    %02d:%02d:%02d",
                ReadFPS(), ReadPing(), Seconds // 3600, Seconds // 60 % 60, Seconds % 60)
        end

        local function StartStats()
            if StatConnection then return end
            local Elapsed, RotateElapsed, Peak = 0, 0, 0
            StatIndex = 1
            StatFront, StatBack = FPSLabel, PingLabel
            StatFront.Text = CurrentStatText()
            StatFront.Position = UDim2.fromScale(0, 0.5)
            StatBack.Text = ""
            for _, Bar in Bars do
                Bar.Size = UDim2.fromOffset(2, 3)
            end

            StatConnection = RunService.RenderStepped:Connect(function(DeltaTime: number)
                if ActiveTask and ActiveTask.Style == "Loading" and not ActiveTask.Completed then
                    local Phase = (os.clock() - ActiveTask.StartedAt) * 6
                    for Index, Dot in LoadingDots do
                        local Lift = math.max(0, math.sin(Phase - Index * 0.9))
                        Dot.Position = UDim2.new(1, -23 + (Index - 1) * 9, 0.5, -4 * Lift)
                        Dot.BackgroundTransparency = 0.55 * (1 - Lift)
                    end
                end
                FrameTime += (DeltaTime - FrameTime) * 0.1
                Peak = math.max(Peak, DeltaTime)
                Elapsed += DeltaTime
                if Elapsed < 0.25 then return end

                for Index = 1, #Bars - 1 do
                    Bars[Index].Size = Bars[Index + 1].Size
                end
                Bars[#Bars].Size = UDim2.fromOffset(2, math.clamp(math.round(Peak * 480), 3, 17))
                if ActiveTask then
                    if ActiveTask.Style == "Timer" and not ActiveTask.Completed then UpdateTaskMetric(ActiveTask) end
                    Peak, Elapsed = 0, 0
                    return
                end
                if Hovering then
                    UpdateSummary()
                else
                    RotateElapsed += Elapsed
                    if RotateElapsed >= 3 then
                        RotateElapsed = 0
                        SwapStat()
                    else
                        StatFront.Text = CurrentStatText()
                    end
                end
                Peak, Elapsed = 0, 0
            end)
        end

        local function StopStats()
            if StatConnection then
                StatConnection:Disconnect()
                StatConnection = nil
            end
        end
        Library:OnUnload(StopStats)

        local TitleWidth = 80
        local function RefreshIsland()
            local Width = math.clamp(TitleWidth + 177, 214, 360)
            if ActiveTask then
                Width = Hovering and 350 or 310
            elseif Hovering then
                Width = math.max(Width + 24, 284)
                UpdateSummary()
            else
                StatFront.Text = CurrentStatText()
            end
            local Available = ScreenGui.AbsoluteSize.X / Library.DPIScale - 12
            if Available > 0 then
                Width = math.min(Width, Available)
            end
            TweenService:Create(Island, IslandGlide, {
                Size = UDim2.fromOffset(Width, ActiveTask and TaskHeight or (Hovering and HoverHeight or RestHeight)),
                BackgroundColor3 = IslandColor:Lerp(Library.Scheme.AccentColor, Hovering and 0.12 or 0.035),
            }):Play()
            TweenService:Create(IslandStroke, IslandFade, { Transparency = Hovering and 0.28 or 0.68 }):Play()
            TweenService:Create(IslandRow, IslandGlide, {
                Position = UDim2.new(0.5, 0, 0.5, Hovering and -12 or 0),
            }):Play()
            TweenService:Create(StatFront, IslandFade, { TextTransparency = Hovering and 1 or 0 }):Play()
            TweenService:Create(IslandHint, IslandFade, { TextTransparency = Hovering and 0 or 1 }):Play()
            TweenService:Create(Summary, IslandGlide, {
                Position = UDim2.new(0.5, 0, 0.5, Hovering and 13 or 26),
                TextTransparency = Hovering and 0 or 1,
            }):Play()
        end

        Library.RenderActivity = function(Activity, Count)
            local Changed = ActiveTask ~= Activity
            ActiveTask = Activity
            TaskRow.Visible = Activity ~= nil
            IslandRow.Visible = not Activity
            Summary.Visible = not Activity
            if Activity then
                if Changed then
                    TaskIcon = Library:ApplyIcon(TaskIcon, Library:GetCustomIcon(Activity.Icon))
                end
                local Style = Activity.Style
                local Progress = Style == "Progress"
                local Loading = Style == "Loading" and not Activity.Completed
                local Detail = Activity.Description
                if Detail == "" and Progress then Detail = "In progress" end
                if Count > 1 then
                    Detail = string.format("+%d queued", Count - 1) .. (if Detail ~= "" then "  ·  " .. Detail else "")
                end
                local Height = if Progress then 62 elseif Detail ~= "" then 48 else RestHeight
                Changed = Changed or Height ~= TaskHeight
                TaskHeight = Height
                local Reserve = if Progress then 52 elseif Style == "Counter" then 94
                    elseif Style == "Timer" then 74 elseif Loading then 28 else 0
                local Y = if Progress then 5 elseif Detail ~= "" then 6 else (Height - 18) / 2
                TaskIcon.Position = UDim2.fromOffset(0, if Progress then 12 else (Height - 18) / 2)
                TaskTitle.Text = Activity.Title
                TaskTitle.Position = UDim2.fromOffset(26, Y)
                TaskTitle.Size = UDim2.new(1, -(26 + Reserve + 6), 0, 18)
                TaskDetail.Visible = Detail ~= ""
                TaskDetail.Text = Detail
                TaskDetail.Size = UDim2.new(1, if Progress then -36 else -(26 + Reserve + 6), 0, 18)
                TaskMetric.Visible = Progress or Style == "Counter" or Style == "Timer"
                TaskMetric.Position = UDim2.new(1, -Reserve, 0, if Progress then 5 else (Height - 18) / 2)
                TaskMetric.Size = UDim2.fromOffset(Reserve, 18)
                UpdateTaskMetric(Activity)
                for _, Dot in LoadingDots do Dot.Visible = Loading end
                TaskTrack.Visible = Progress
                TaskFill.Size = UDim2.fromScale(Activity.Progress, 1)
            end
            if Changed and Minimized and Island.Visible then RefreshIsland() end
        end
        Library.RenderActivity(Library.Activities[1], #Library.Activities)

        local function ShowIsland()
            --// The island can be turned off in the interface settings; the window then just hides
            if Library.IslandEnabled == false then
                return
            end

            IslandTitle.Text = WindowInfo.Title or ""
            Island.Size = SeedSize
            Island.BackgroundTransparency = 1
            IslandStroke.Transparency = 1
            IslandTitle.TextTransparency = 1
            Summary.TextTransparency = 1
            StatFront.TextTransparency = 1
            StatBack.TextTransparency = 1
            IslandHint.TextTransparency = 1
            Island.Visible = true

            StartStats()
            for Index, Bar in Bars do
                TweenService:Create(Bar, IslandFade, { BackgroundTransparency = (#Bars - Index) * 0.08 }):Play()
            end
            TweenService:Create(IslandTitle, IslandFade, { TextTransparency = 0 }):Play()
            TweenService:Create(Island, IslandGlide, { BackgroundTransparency = 0 }):Play()
            RefreshIsland()

            -- Text measurement may yield. Keep the restore control usable in the meantime.
            local Width = Library:GetTextBounds(IslandTitle.Text, IslandTitle.FontFace, 15)
            if Width ~= TitleWidth and Minimized and Library.IslandEnabled and not Library.Unloaded then
                TitleWidth = Width
                RefreshIsland()
            end
        end

        local function HideIsland()
            StopStats()

            if not Island.Visible then
                return
            end

            TweenService:Create(IslandTitle, IslandOut, { TextTransparency = 1 }):Play()
            TweenService:Create(Summary, IslandOut, { TextTransparency = 1 }):Play()
            for _, Bar in Bars do
                TweenService:Create(Bar, IslandOut, { BackgroundTransparency = 1 }):Play()
            end
            TweenService:Create(StatFront, IslandOut, { TextTransparency = 1 }):Play()
            TweenService:Create(StatBack, IslandOut, { TextTransparency = 1 }):Play()
            TweenService:Create(IslandHint, IslandOut, { TextTransparency = 1 }):Play()
            TweenService:Create(IslandStroke, IslandOut, { Transparency = 1 }):Play()
            local Tween = TweenService:Create(Island, IslandOut, {
                BackgroundTransparency = 1,
                Size = SeedSize,
            })
            Tween.Completed:Once(function()
                if not Minimized then
                    Island.Visible = false
                end
            end)
            Tween:Play()
        end

        --// Every hide/show goes through Window:Toggle (minimize button, keybind, toggle button), so sync the island here
        local BaseToggle = Window.Toggle
        function Window:Toggle(Value: boolean?)
            local Result = BaseToggle(Window, Value)
            if Library.Unloaded then
                return Result
            end

            if not Library.Toggled and not Minimized then
                Minimized = true
                Library.Minimized = true
                ShowIsland()
            elseif Library.Toggled and Minimized then
                Minimized = false
                Library.Minimized = false
                Hovering = false
                HideIsland()
            end

            if Window.Home and Window.Home.RefreshLive then
                Window.Home:RefreshLive()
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

        --// Turning the island off while it is up folds it away; turning it back on
        --// brings it up straight away if the window is still minimized
        function Window:SetIslandEnabled(Enabled: boolean)
            local Value = Enabled ~= false
            if Library.IslandEnabled == Value then
                return
            end

            Library.IslandEnabled = Value

            if not Minimized then
                return
            end

            if Value then
                ShowIsland()
            else
                Hovering = false
                HideIsland()
                Island.Visible = false
            end
        end

        function Library:SetIslandEnabled(Enabled: boolean)
            Window:SetIslandEnabled(Enabled)
        end

        Island.MouseEnter:Connect(function()
            Hovering = true
            if Minimized then
                RefreshIsland()
            end
        end)
        Island.MouseLeave:Connect(function()
            Hovering = false
            if Minimized then
                RefreshIsland()
            end
        end)
        --// Draggable like the toggle button; a press that turned into a drag doesn't reopen the UI
        Library:MakeDraggable(Island, Island, true)
        local IslandPressPosition
        Island.InputBegan:Connect(function(Input: InputObject)
            if IsClickInput(Input) then
                IslandPressPosition = Island.Position
            end
        end)
        Island.Activated:Connect(function()
            local Delta = Island.Position - (IslandPressPosition or Island.Position)
            IslandPressPosition = nil
            if Vector2.new(Delta.X.Offset, Delta.Y.Offset).Magnitude > 6 then
                return
            end
            Window:Restore()
        end)

        Library.Island = Island
    end

    --// Execution \\--
    Library:GiveSignal(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        Library:UpdateSearch(SearchBox.Text)
    end))

    Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
        if Library.Unloaded then
            return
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

            if CurrentMenu then
                CurrentMenu:Close()
                return
            end

            return
        end

        if UserInputService:GetFocusedTextBox() then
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

    --// Baked-in Home tab: every window gets one, above all tabs and categories, with no
    --// call needed from the script. Pass Home = false to leave it out.
    do
        local Config = WindowInfo.Home
        if typeof(Config) ~= "table" then
            Config = {}
        end

        if WindowInfo.Home ~= false and Config.Enabled ~= false then
            local DiscordConfig = WindowInfo.Discord
            if typeof(DiscordConfig) == "string" then
                DiscordConfig = { Invite = DiscordConfig }
            elseif typeof(DiscordConfig) ~= "table" then
                DiscordConfig = {}
            end

            local Info = {}
            for Key, Value in Config do
                Info[Key] = Value
            end

            --// The links default to whatever the Discord tab is already pointed at
            Info.Invite = Info.Invite or DiscordConfig.Invite
            if not Info.Website and typeof(DiscordConfig.Links) == "table" then
                for _, Link in DiscordConfig.Links do
                    if typeof(Link) == "table" and Link.Url then
                        Info.Website = Link.Url
                        break
                    end
                end
            end
            Info.Enabled = nil

            Window.Home = Window:AddHomeTab(Info)

            --// Re-run the layout so the pinned row picks the tab button up
            Window:SetTabLayout(Window:GetTabLayout())
        end
    end

    --// Baked-in Discord tab: every window gets one unless it is turned off \\--
    do
        local Config = WindowInfo.Discord
        if typeof(Config) == "string" then
            Config = { Invite = Config }
        elseif typeof(Config) ~= "table" then
            Config = {}
        end

        local Enabled = WindowInfo.Discord ~= false
            and Config.Enabled ~= false
            and Library.Discord.Enabled ~= false

        if Enabled then
            local Info = {}
            for Key, Value in Library.Discord do
                Info[Key] = Value
            end
            for Key, Value in Config do
                Info[Key] = Value
            end

            Info.Enabled = nil
            Info.AutoShow = false

            Window.Discord = Window:AddDiscordTab(Info)

            --// Re-run the layout so the pinned row picks the tab button up
            Window:SetTabLayout(Window:GetTabLayout())
        end
    end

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
    local LoadingMaxWidth = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - LoadingIconWidth - 12)
    local LoadingTitleWidth = math.min(
        Library:GetTextBounds(LoadingInfo.Title, Library.Scheme.Font, 20),
        LoadingMaxWidth
    )
    local _WindowTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, LoadingTitleWidth, 1, 0),
        Text = LoadingInfo.Title,
        TextSize = 20,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = TitleHolder,
    })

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

        Resize = function(self)
            SidebarScrolling.CanvasSize = UDim2.fromOffset(0, SidebarList.AbsoluteContentSize.Y + 24)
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

        local RequiredHeight =
              49 -- TopBar
            + 48 -- Padding
            + InnerContent.UIListLayout.AbsoluteContentSize.Y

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
        Loading.CurrentStep = math.clamp(Step, 0, Loading.TotalSteps)

        local Progress = Loading.CurrentStep / Loading.TotalSteps
        TweenService:Create(SliderFill, Library.TweenInfo, { Size = UDim2.fromScale(Progress, 1) }):Play()

        ProgressLabel.Text = string.format("%d/%d", Loading.CurrentStep, Loading.TotalSteps)
    end

    function Loading:SetTotalSteps(Steps)
        Loading.TotalSteps = Steps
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
    function Loading:ShowSidebarPage(Bool)
        Loading.ShowSidebar = Bool
        Loading:UpdateLayout()
    end

    --// Error Page \\--
    function Loading:ShowErrorPage(Enabled)
        Loading.IsError = Enabled
        InnerContent.Visible = not Enabled
        ErrorFrame.Visible = Enabled

        if Loading.ShowSidebar then
            Loading:ShowSidebarPage(not Enabled)
        else
            Loading:UpdateLayout()
        end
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
                BorderColor3 = BtnOutline,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or Idx,
                TextColor3 = TextColor,
                TextSize = 14,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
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
        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        ScreenGui:Destroy()
        Loading.Destroyed = true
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
    if LayoutConnection then
        LayoutConnection:Disconnect()
        LayoutConnection = nil
    end
    table.clear(PendingBoxes)
    DependenciesPending = false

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

    --// Destroy elements
    for Key, Tab in Library.Tabs do
        Library.Tabs[Key] = nil

        if Tab and Tab.Destroy then
            Library:SafeCallback(Tab.Destroy, Tab)
        end
    end
    Library.ActiveTab = nil
    Library.PreviousTab = nil
    Library.HomeTab = nil

    for Index = #Tooltips, 1, -1 do
        local Tooltip = table.remove(Tooltips, Index)

        if Tooltip and Tooltip.Destroy then
            Library:SafeCallback(Tooltip.Destroy, Tooltip)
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

    --// Clear tables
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
    table.clear(Library.ContextMenus)

    table.clear(Library.Notifications)
    table.clear(Library.Dialogues)
    table.clear(Library.DraggableElements)
    table.clear(Library.KeybindToggles)
    table.clear(Library.DependencyBoxes)

    table.clear(TransparencyCache)
    table.clear(ActiveTabTweens)

    Library.Toggle = function(...) end
    Library.ScreenGui = nil
    Library.Floats = nil
    Library.Overlay = nil
    Library.WindowContainer = nil
    Library.KeybindFrame = nil
    Library.KeybindContainer = nil
    Library.KeybindMenu = nil

    getgenv().Library = nil
end

--// How many times this executor has loaded the library this session; the Home tab
--// shows it as "Execs"
do
    local Shared = getgenv()
    Shared.__AlexandriaExecs = (tonumber(Shared.__AlexandriaExecs) or 0) + 1
    Library.ExecCount = Shared.__AlexandriaExecs
end

getgenv().Library = Library
return Library
