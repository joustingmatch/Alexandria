-- Alexandria example: a tour of every element, the header, theming and configs.
-- Point `repo` at your own fork if you host the files somewhere else.

local repo = "https://raw.githubusercontent.com/joustingmatch/Alexandria/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = Library.Options
local Toggles = Library.Toggles

--// Window \\--
local Window = Library:CreateWindow({
	Title = "Alexandria",
	Version = "0.0.0.2", -- muted line under the title; change later with Window:SetVersion
	TabLayout = "Side", -- tabs in a column under the search bar (default); "Top" puts them in the header
	Footer = "alexandria · example", -- centred
	FooterLeft = "discord.gg/example", -- optional corner texts; change later with
	FooterRight = "Build: dev", --         Window:SetFooterLeft / SetFooterRight

	-- Header, right side: a muted player name
	Username = true, -- true shows the local player's name; a string shows that text

	NotifySide = "Right",

	-- The Discord tab is built in: every window gets one, already filled in with
	-- discord.gg/synapsex and getalexandria.xyz from Library.Discord.
	-- Override any of it here, or set Discord = false to leave the tab out.
	-- Discord = { Invite = "https://discord.gg/synapsex" },

	-- Optional:
	-- Size = UDim2.fromOffset(580, 640),
	-- Center = true, AutoShow = true, Resizable = true,
	-- ShowToggleButton = true,       -- round menu button (shown on mobile by default)
	-- ToggleButtonIcon = "layout-grid",
	-- MobileButtonsSide = "Right",   -- which edge the round button starts on
	-- DisableSearch = true,          -- hides the header search box
	-- Animations = { ToggleWindow = false }, -- instant hide instead of the fade
})

-- Tip: create the UI first, then hook logic up with Toggles/Options.X:OnChanged(...)

--// Tabs \\--
-- Icons are Lucide names: https://lucide.dev/
-- Categories are collapsible headings in the sidebar; Category:AddTab takes the same arguments as Window:AddTab
local Main = Window:AddCategory("Main")
local Misc = Window:AddCategory({ Name = "Misc", Collapsed = false })

--[[
Layout defaults to "Dual". Use "Center" for full width or "Left"/"Right" for one half.
local Single = Main:AddTab({ Name = "Rerolls", Layout = "Center" })
local Box = Single:AddGroupbox({ Name = "Rerolls" })
Box:AddDropdown("RollOn", { Text = "Roll On", Values = { "Grade", "Trait" }, Default = 1 })
local Left, Right = Box:AddColumns()
Left:AddToggle("AutoGrade", { Text = "Auto Grade", Default = false })
Right:AddToggle("AutoTrait", { Text = "Auto Trait", Default = false })
Box:AddLabel("Equipped")
]]

local Tabs = {
	Home = Main:AddTab("Home", "house"),
	Pickers = Main:AddTab("Pickers", "list"),
	Layout = Main:AddTab("Layout", "layout-panel-left"),
	Settings = Misc:AddTab("Settings", "settings"),
}

-- Sidebar pages appear while their parent is active. Select Farm to return to its last page.
local Farm = Main:AddTab("Farm", "crown")
local FarmMain = Farm:AddTab("Main", "swords")
local Priority = Farm:AddTab("Priority", "layers")
local Craft = Farm:AddTab({ Name = "Craft & Shop", Icon = "wrench", Layout = "Center" })
FarmMain:AddLeftGroupbox("Harvest"):AddToggle("FarmHarvest", { Text = "Auto harvest", Default = false })
Priority:AddLeftGroupbox("Crops"):AddDropdown("FarmPriority", {
	Text = "Harvest first",
	Values = { "Wheat", "Carrots", "Pumpkins" },
	Default = "Wheat",
})
Craft:AddGroupbox({ Name = "Craft & Shop" }):AddLabel("Crafting recipes and shop items")

-- Sub-tabs sit in a strip above the content while their parent is open
local Extras = Misc:AddTab("Extras", "layers")
local ExtrasGeneral = Extras:AddSubTab("General", "sliders-horizontal")
local ExtrasMisc = Extras:AddSubTab("Misc", "shapes")

ExtrasGeneral:AddGroupbox({ Side = "Left", Name = "General" }):AddLabel("A page inside the Extras tab")
ExtrasMisc:AddGroupbox({ Side = "Left", Name = "Misc" }):AddLabel("Another page inside Extras")

--============================================================================--
--// Home: checkboxes, buttons, sliders, inputs, labels
--============================================================================--

local Combat = Tabs.Home:AddGroupbox({
	Side = "Left",
	Name = "Combat",
	IconName = "swords",
	Description = "Checkboxes, keybinds and color pickers.",
})

-- AddToggle and AddCheckbox both make a checkbox
Combat:AddToggle("AutoParry", {
	Text = "Auto Parry",
	Default = true,
	Tooltip = "Hover text works on almost every element",
	Hint = "Hint adds an (i) badge after the label; hover it for this text",
})

-- Keybinds and color pickers chain onto checkboxes and labels
Combat:AddCheckbox("SilentAim", {
	Text = "Silent Aim",
	Default = false,
}):AddKeyPicker("SilentAimKey", {
	Default = "Q",
	Mode = "Toggle", -- Always, Toggle, Hold, Press
	SyncToggleState = true, -- pressing Q flips the checkbox
	Text = "Silent Aim",
})

Combat:AddCheckbox("ShowFov", {
	Text = "Show FOV Circle",
	Default = true,
}):AddColorPicker("FovColor", {
	Default = Color3.fromRGB(232, 232, 236),
	Title = "FOV Color",
	Transparency = 0,
})

Combat:AddCheckbox("RiskyFeature", {
	Text = "Risky Feature",
	Risky = true, -- red label
})

Combat:AddCheckbox("LockedFeature", {
	Text = "Locked Feature",
	Disabled = true,
	DisabledTooltip = "Unlocks with the Premium badge",
})

local Movement = Tabs.Home:AddGroupbox({
	Side = "Left",
	Name = "Movement",
	IconName = "footprints",
})

-- Sliders: the fill glides, - / + step by one Rounding unit (hold to repeat),
-- right-click (double tap on mobile) to type a value
Movement:AddSlider("WalkSpeed", {
	Text = "Walk Speed",
	Default = 16,
	Min = 0,
	Max = 100,
	Rounding = 0,
	Suffix = " studs",
})

Movement:AddSlider("JumpPower", {
	Text = "Jump Power",
	Default = 50,
	Min = 0,
	Max = 200,
	Rounding = 0,
	HideMax = false, -- show "50/200" instead of just the value
})

Movement:AddSlider("Smoothing", {
	Text = "Aim Smoothing",
	Default = 0.4,
	Min = 0,
	Max = 1,
	Rounding = 2,
	FormatDisplayValue = function(_, Value)
		if Value == 0 then return "Instant" end
		return string.format("%d%%", Value * 100)
	end,
})

Movement:AddSlider("Compact", {
	Text = "Compact",
	Default = 3,
	Min = 1,
	Max = 10,
	Rounding = 0,
	Compact = true, -- single row, text inside the track
})

local Actions = Tabs.Home:AddGroupbox({
	Side = "Right",
	Name = "Actions",
	IconName = "mouse-pointer-click",
})

-- Buttons chain with :AddButton to sit side by side
Actions:AddButton("Teleport", function()
	Library:Notify("Teleported!", 3)
end):AddButton({
	Text = "Server Hop",
	DoubleClick = true, -- asks "Are you sure?" first
	Func = function()
		Library:Notify("Hopping servers...", 3)
	end,
})

Actions:AddButton({
	Text = "Reset Character",
	Risky = true,
	Func = function()
		print("Reset")
	end,
})

Actions:AddDivider()

Actions:AddInput("Webhook", {
	Text = "Webhook URL",
	Placeholder = "https://discord.com/api/webhooks/...",
	ClearTextOnFocus = false,
	Finished = true, -- callback only on Enter
})

Actions:AddInput("TargetFps", {
	Text = "Target FPS",
	Default = "60",
	Numeric = true,
	ClearTextOnFocus = false,
})

local Info = Tabs.Home:AddGroupbox({
	Side = "Right",
	Name = "Labels",
	IconName = "type",
})

Info:AddLabel("A plain label")
Info:AddLabel("Wrapped labels keep going onto the next line when the text is too long for one.", true)
Info:AddLabel("StatusLabel", {
	Text = "Status: idle",
	DoesWrap = false,
})
Info:AddDivider("Section")
Info:AddLabel("Keybind"):AddKeyPicker("PanicKey", {
	Default = "End",
	Mode = "Press",
	Text = "Panic",
	Callback = function()
		Library.Labels.StatusLabel:SetText("Status: panic pressed")
	end,
})

--============================================================================--
--// Pickers: dropdowns, list box, color pickers
--============================================================================--

local Dropdowns = Tabs.Pickers:AddGroupbox({
	Side = "Left",
	Name = "Dropdowns",
	IconName = "chevrons-up-down",
})

Dropdowns:AddDropdown("Hitpart", {
	Text = "Hit Part",
	Values = { "Head", "Torso", "Left Arm", "Right Arm", "Legs" },
	Default = "Head",
})

-- RichText defaults to true for the title, list and selection. Set it to false to show literal tags.
-- Searchable: the search box is focused as soon as the list opens
Dropdowns:AddDropdown("Weapon", {
	Text = "Weapon (searchable)",
	Values = {
		Library:DropdownDivider("Melee"),
		"Katana", "Spear", "Longsword", "Dagger", "Scythe", "Halberd", "Mace", "Rapier", "Greatsword", "Flail",
		Library:DropdownDivider("Ranged"),
		"Bow", "Crossbow",
	},
	Default = "Katana",
	AutoWidth = true,
	FormatValue = function(Value)
		return Value == "Katana" and "<b>Katana</b>" or Value
	end,
	Searchable = true,
	MaxVisibleDropdownItems = 6,
})

Dropdowns:AddDropdown("Esp", {
	Text = "ESP Options (multi)",
	Values = { "Boxes", "Names", "Health", "Distance", "Tracers" },
	Multi = true,
	Default = { "Boxes", "Names" },
})

-- Dictionary values: keys are stored in .Value, labels are what you see
Dropdowns:AddDropdown("Region", {
	Text = "Region",
	Values = { us = "North America", eu = "Europe", asia = "Asia" },
	Default = "eu",
	DisabledValues = { "asia" },
})

Dropdowns:AddDropdown("Target", {
	Text = "Target Player",
	SpecialType = "Player",
	ExcludeLocalPlayer = true,
})

local Lists = Tabs.Pickers:AddGroupbox({
	Side = "Right",
	Name = "List Box",
	IconName = "list-checks",
	Description = "An always-open list; click a row to select it.",
})

Lists:AddListBox("Waypoint", {
	Text = "Waypoints",
	Values = { "Spawn", "Shop", "Boss Arena", "Secret Cave", "Docks", "Village", "Summit" },
	Height = 130,
	Placeholder = "No waypoints yet",
})

Lists:AddButton("Go To Waypoint", function()
	local Waypoint = Options.Waypoint.Value
	Library:Notify(Waypoint and ("Going to " .. Waypoint) or "Pick a waypoint first", 3)
end)

local Priority = Tabs.Pickers:AddGroupbox({
	Side = "Left",
	Name = "Priority List",
	IconName = "list-ordered",
	Description = "Drag rows (or use the arrows) to set priority order.",
})

Priority:AddPriorityList("TaskOrder", {
	Text = "Task Order",
	Description = "Top task runs first",
	AddDropdown = true, -- Right-click or tap ... to move or remove. ContextMenu = false hides the menu.
	Values = { "Collect", "Upgrade", "Sell", "Claim Rewards", "Craft", "Restock" },
	Default = { "Collect", "Upgrade", "Sell", "Claim Rewards" },
	MaxRows = 6,
	Callback = function(Order)
		print("Task order:", table.concat(Order, " > "))
	end,
})

local Rules = Tabs.Pickers:AddGroupbox({
	Side = "Left",
	Name = "Auto-Buy Rules",
	IconName = "list-checks",
	Description = "Card list, inline callout, collapsible sections and a data table.",
})

local RulePreview = Rules:AddCallout("RulePreview", {
	Type = "Info",
	Title = "Preview",
	Text = "Add a rule to see what it will match.",
})

local Filters = Rules:AddSection("Filters", { Hint = "name / rarity" })
Filters:AddInput("RuleName", {
	Text = "Item Name",
	Placeholder = "e.g. Golden Egg",
	ClearTextOnFocus = false,
})
Filters:AddDropdown("RuleRarity", {
	Text = "Min Rarity",
	Values = { "Common", "Rare", "Epic", "Legendary" },
	Default = "Rare",
})

local Limits = Rules:AddSection({ Text = "Limits", Collapsed = true })
Limits:AddSlider("RuleMaxPrice", {
	Text = "Max Price",
	Default = 500,
	Min = 0,
	Max = 5000,
	Rounding = 0,
})

local RuleList
local function RefreshPreview()
	local Items = RuleList:Get()
	local Active = 0
	local Seen, Duplicate = {}, nil
	for _, Item in Items do
		if Item.Enabled then
			Active += 1
			local Key = string.lower(Item.Title)
			if Seen[Key] then
				Duplicate = Item.Title
			end
			Seen[Key] = true
		end
	end

	if Duplicate then
		RulePreview:Set("Warning", ("Two active rules target '%s'; the higher one wins."):format(Duplicate), "Filter conflict")
	elseif Active == 0 then
		RulePreview:Set("Info", "No active rules - nothing will be bought.", "Preview")
	else
		RulePreview:Set("Success", ("%d active rule(s) will run top to bottom."):format(Active), "Preview")
	end
end

RuleList = Rules:AddRuleList("BuyRules", {
	Text = "Rules",
	Description = "Top rule wins; toggle, reorder, edit or delete inline",
	MaxRows = 4,
	Items = {
		{ Title = "Golden Egg", Summary = "Legendary+ | max 2,500", Rarity = "Legendary", MaxPrice = 2500 },
		{ Title = "Dragon Pet", Summary = "Epic+ | max 900", Rarity = "Epic", MaxPrice = 900, Enabled = false },
	},
	OnEdit = function(Item)
		Options.RuleName:SetValue(Item.Title)
		Options.RuleRarity:SetValue(Item.Rarity or "Rare")
		Options.RuleMaxPrice:SetValue(Item.MaxPrice or 500)
		Filters:SetExpanded(true)
	end,
	OnDelete = function(Item)
		Library:Notify("Removed rule: " .. Item.Title, 2)
	end,
	Callback = RefreshPreview,
})

Rules:AddButton("Add / Update Rule", function()
	local Name = Options.RuleName.Value
	if Name == "" then
		RulePreview:Set("Error", "Enter an item name first.", "Can't add rule")
		return
	end

	local Rarity = Options.RuleRarity.Value
	local MaxPrice = Options.RuleMaxPrice.Value
	local Patch = {
		Title = Name,
		Summary = ("%s+ | max %d"):format(Rarity, MaxPrice),
		Rarity = Rarity,
		MaxPrice = MaxPrice,
	}

	for _, Item in RuleList:Get() do
		if Item.Title == Name then
			RuleList:UpdateItem(Item, Patch)
			return
		end
	end
	RuleList:AddItem(Patch)
end)

RefreshPreview()

local WonList = Rules:AddTable("WonList", {
	Text = "Won List",
	Columns = {
		{ Name = "Item", Key = "Item" },
		{ Name = "Price", Key = "Price", Width = 56, Align = "Right" },
		{
			Name = "Status",
			Key = "Status",
			Width = 58,
			Color = function(Value)
				return if Value == "Won" then Color3.fromRGB(34, 197, 94) else nil
			end,
		},
	},
	Rows = {
		{ Item = "Golden Egg", Price = 2300, Status = "Won" },
		{ Item = "Dragon Pet", Price = 880, Status = "Skipped" },
	},
	MaxRows = 5,
	MaxEntries = 100,
	AutoScroll = true,
	OnRowClick = function(Row)
		print("Clicked", Row.Item)
	end,
	Action = {
		Icon = "x",
		Risky = true,
		Tooltip = "Remove entry",
		Callback = function(_, Index)
			Options.WonList:RemoveRow(Index)
		end,
	},
})

Rules:AddButton("Simulate Scan", function()
	WonList:AddRow({ Item = "Mystery Box", Price = math.random(50, 900), Status = if math.random() > 0.5 then "Won" else "Skipped" })
end)

local Colors = Tabs.Pickers:AddGroupbox({
	Side = "Right",
	Name = "Colors",
	IconName = "palette",
})

Colors:AddLabel("Enemy Color"):AddColorPicker("EnemyColor", {
	Default = Color3.fromRGB(255, 80, 80),
})
Colors:AddLabel("Team Color"):AddColorPicker("TeamColor", {
	Default = Color3.fromRGB(80, 200, 255),
	Transparency = 0.25, -- adds a transparency slider
})

--============================================================================--
--// Layout: tabbox, scrolling and collapsed groupboxes, notifications, dialogs
--============================================================================--

local Feedback = Tabs.Layout:AddGroupbox({
	Side = "Left",
	Name = "Notifications & Dialogs",
	IconName = "bell",
})

-- Live Status Window. Supply a different Sections array per game.PlaceId.
-- Update accepts a value or a partial row, e.g. Status:Update({ Health = { Value = 75, Max = 120 } }).
do
	local Player = game:GetService("Players").LocalPlayer
	local Started = os.clock()
	local Places = {
		-- Replace the sample ID and attribute names with your game's data.
		[123456789] = {
			Title = "Dungeon run",
			Section = { Title = "Run rewards", Icon = "trophy", Rows = {
				{ Id = "Gold", Label = "Gold" },
				{ Id = "XP", Type = "Bar", Label = "XP", Color = Color3.fromRGB(245, 191, 66) },
			} },
			Read = function()
				return {
					Gold = Player:GetAttribute("Gold") or 0,
					XP = { Value = Player:GetAttribute("XP") or 0, Max = Player:GetAttribute("NextLevelXP") or 100 },
				}
			end,
		},
	}
	local Profile = Places[game.PlaceId]
	local Config = {
		Title = if Profile then Profile.Title else "Live Status",
		Subtitle = "Waiting for character",
		Visible = false,
		Sections = {
			{ Title = "Player", Icon = "user", Rows = {
				{ Type = "Profile", Label = Player.DisplayName, Value = "@" .. Player.Name,
					Image = "rbxthumb://type=AvatarHeadShot&id=" .. Player.UserId .. "&w=150&h=150" },
				{ Id = "Health", Type = "Bar", Label = "Health", Color = Color3.fromRGB(98, 214, 132) },
				{ Id = "Tools", Type = "Icons", Icons = {} },
			} },
			{ Title = "This session", Icon = "clock", Rows = {
				-- Update either side independently with Status:Update({ Session = { Left = "Paused" } }).
				{ Id = "Session", Type = "SideBySide", RightColor = Color3.fromRGB(98, 214, 132) },
				{ Id = "Equipped", Label = "Equipped" },
			} },
		},
	}
	if Profile then table.insert(Config.Sections, Profile.Section) end
	local Status = Library:CreateStatusWindow(Config)
	local Enabled = false
	Feedback:AddToggle("ShowLiveStatus", {
		Text = "Live Status Window",
		Default = false,
		Callback = function(Value)
			Enabled = Value
			Status:SetVisible(Value)
		end,
	})
	task.spawn(function()
		local Players = game:GetService("Players")
		while not Status.Destroyed do
			if Enabled then
				local Character = Player.Character
				local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
				local Tool = Character and Character:FindFirstChildOfClass("Tool")
				local Seconds = math.floor(os.clock() - Started)
				Status:SetSubtitle(if Humanoid and Humanoid.Health > 0 then "In game" else "Waiting for character")
				Status:Update({
					Health = { Value = if Humanoid then math.round(Humanoid.Health) else 0, Max = if Humanoid then math.round(Humanoid.MaxHealth) else 0 },
					Tools = { Icons = if Tool and Tool.TextureId ~= "" then { Tool.TextureId } else {} },
					Session = {
						Left = string.format("Time %02d:%02d:%02d", Seconds // 3600, Seconds // 60 % 60, Seconds % 60),
						Right = string.format("Players %d / %d", #Players:GetPlayers(), Players.MaxPlayers),
					},
					Equipped = if Tool then Tool.Name else "None",
				})
				if Profile then Status:Update(Profile.Read()) end
			end
			task.wait(1)
		end
	end)
end

Feedback:AddButton("Notify", function()
	Library:Notify({
		Title = "Config saved",
		Description = "Your settings were written to disk.",
		Time = 4,
	})
end):AddButton("Progress", function()
	local Steps = 5
	local Note = Library:Notify({
		Title = "Downloading assets",
		Description = "Step 0 of " .. Steps,
		Steps = Steps,
		Persist = true,
	})

	task.spawn(function()
		for Step = 1, Steps do
			task.wait(0.6)
			Note:ChangeStep(Step)
			Note:ChangeDescription("Step " .. Step .. " of " .. Steps)
		end
		task.wait(0.8)
		Note:Destroy()
	end)
end)

-- Use LiveActivity = true to mirror a tracker automatically from creation until completion.
-- This demo starts an independent island activity only when you click the button.
local DemoRunning = false
local Tracker = Feedback:AddProgressTracker({
	Text = "Asset download",
	Max = 20,
	Milestones = { 5, 10, 15 },
	OnMilestone = function(Value)
		Library:Notify(string.format("%d of 20 assets ready", Value), 2)
	end,
})
local ActivityStyle = Feedback:AddDropdown("ActivityStyle", {
	Text = "Live activity style",
	Values = { "Progress", "Status", "Counter", "Timer", "Loading" },
	Default = 1,
})
Feedback:AddButton("Start live activity", function()
	if DemoRunning then return end
	DemoRunning = true
	Tracker:Reset()
	local Activity = Library:CreateActivity({ Title = "Downloading assets", Icon = "download", Style = ActivityStyle.Value })
	task.spawn(function()
		for Step = 1, 20 do
			task.wait(0.5)
			if Tracker.Destroyed or Library.Unloaded then
				Activity:Cancel()
				DemoRunning = false
				return
			end
			Tracker:Advance()
			if Activity.Style == "Counter" then
				Activity:SetValue(string.format("%d / 20", Step))
			else
				Activity:SetDescription(string.format("%d of 20 assets", Step))
			end
			Activity:SetProgress(Tracker.Progress)
		end
		Activity:Complete("Download complete")
		DemoRunning = false
	end)
end)

Feedback:AddButton("Open Dialog", function()
	Window:AddDialog("ExampleDialog", {
		Title = "Delete config?",
		Description = "This removes the config file permanently. You can't undo this.",
		FooterButtons = {
			Cancel = {
				Title = "Cancel",
				Variant = "Secondary",
				Order = 1,
				Callback = function(Dialog)
					Dialog:Dismiss()
				end,
			},
			Delete = {
				Title = "Delete",
				Variant = "Destructive",
				Order = 2,
				Callback = function(Dialog)
					Dialog:Dismiss()
					Library:Notify("Deleted", 2)
				end,
			},
		},
	})
end)

-- MaxHeight caps the box; anything past it scrolls inside
local Scrolling = Tabs.Layout:AddGroupbox({
	Side = "Left",
	Name = "Scrolling Groupbox",
	IconName = "scroll-text",
	MaxHeight = 140,
})

for Index, Name in { "No Fog", "No Blur", "No Shadows", "Full Bright", "No Particles", "No Sun Damage", "No Fall Damage", "No Stun" } do
	Scrolling:AddCheckbox("Removal" .. Index, { Text = Name })
end

local Collapsed = Tabs.Layout:AddGroupbox({
	Side = "Left",
	Name = "Collapsed Groupbox",
	IconName = "eye-off",
	Collapsed = true, -- click the arrow to expand
})
Collapsed:AddLabel("Hidden until you expand me.", true)

-- PoppedOut starts the box outside the window, at its own screen position
local Floating = Tabs.Layout:AddGroupbox({
	Side = "Left",
	Name = "Floating Groupbox",
	IconName = "picture-in-picture-2",
	PoppedOut = true,
	PopOutPosition = UDim2.fromOffset(40, 200),
	PopOutWidth = 240,
})
Floating:AddLabel("Drag me back into the window to dock me.", true)

-- Tabboxes hold several pages in one box
local Tabbox = Tabs.Layout:AddTabbox({ Side = "Right" })

local Aimbot = Tabbox:AddTab("Aimbot")
Aimbot:AddCheckbox("AimbotEnabled", { Text = "Enabled" })
Aimbot:AddSlider("AimbotFov", { Text = "FOV", Default = 120, Min = 10, Max = 360, Rounding = 0 })

local Visuals = Tabbox:AddTab("Visuals")
Visuals:AddCheckbox("Chams", { Text = "Chams" })
Visuals:AddCheckbox("Tracers", { Text = "Tracers" })

local Header = Tabs.Layout:AddGroupbox({
	Side = "Right",
	Name = "Header",
	IconName = "panel-top",
})

Header:AddInput("TitleText", {
	Text = "Title",
	Default = "Alexandria",
	ClearTextOnFocus = false,
	Callback = function(Value)
		Window:ChangeTitle(Value)
	end,
})

--============================================================================--
--// Settings: menu, theming, configs
--============================================================================--

local MenuGroup = Tabs.Settings:AddGroupbox({
	Side = "Left",
	Name = "Menu",
	IconName = "wrench",
})

MenuGroup:AddCheckbox("KeybindMenuOpen", {
	Text = "Open Keybind Menu",
	Default = Library.KeybindFrame.Visible,
	Callback = function(Value)
		Library.KeybindFrame.Visible = Value
	end,
})
MenuGroup:AddCheckbox("KeybindMenuVisibilityControl", {
	Text = "Keybind Menu Visibility",
	Default = false,
	Callback = function(Value)
		Library.KeybindMenu:SetVisibilityControl(Value)
	end,
})
MenuGroup:AddDropdown("TabLayout", {
	Text = "Tab Layout",
	Values = { "Top", "Side" },
	Default = Window:GetTabLayout(),
	Callback = function(Value)
		Window:SetTabLayout(Value)
	end,
})
MenuGroup:AddCheckbox("AlwaysOnTop", {
	Text = "Always On Top",
	Default = false,
	Callback = function(Value)
		Window:SetAlwaysOnTop(Value)
	end,
})
MenuGroup:AddDropdown("NotificationSide", {
	Text = "Notification Side",
	Values = { "Left", "Right", "TopLeft", "TopRight", "BottomLeft", "BottomRight" },
	Default = "Right",
	Callback = function(Value)
		Library:SetNotifySide(Value)
	end,
})
MenuGroup:AddSlider("UICornerSlider", {
	Text = "Corner Radius",
	Default = Library.CornerRadius,
	Min = 0,
	Max = 20,
	Rounding = 0,
	Callback = function(Value)
		Window:SetCornerRadius(Value)
	end,
})

MenuGroup:AddDivider()
MenuGroup:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", {
	Default = "RightShift",
	NoUI = true,
	Text = "Menu keybind",
})
MenuGroup:AddButton("Unload", function()
	Library:Unload()
end)

Library.ToggleKeybind = Options.MenuKeybind

-- Managers
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)

SaveManager:IgnoreThemeSettings() -- configs shouldn't carry theme colors
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })

-- Themes live in a shared folder, configs per game (and per place if you want)
ThemeManager:SetFolder("Alexandria")
SaveManager:SetFolder("Alexandria/example-game")

-- Optional per-mode configs: replace the next call with the two commented lines below.
SaveManager:BuildConfigSection(Tabs.Settings) -- right side
-- local SeparateConfigs = loadstring(game:HttpGet(repo .. "addons/SeparateConfigs.lua"))()
-- SeparateConfigs:BuildConfigSection(SaveManager, Tabs.Settings, game.PlaceId == 123456789 and "Lobby" or "Game")
ThemeManager:ApplyToTab(Tabs.Settings) -- left side, under Menu

SaveManager:LoadAutoloadConfig()

--// Logic \\--
-- Hook behaviour up after the UI exists
Toggles.AutoParry:OnChanged(function(Value)
	Library.Labels.StatusLabel:SetText("Status: auto parry " .. (Value and "on" or "off"))
end)

Options.WalkSpeed:OnChanged(function(Value)
	local Humanoid = Library.LocalPlayer.Character and Library.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if Humanoid then
		Humanoid.WalkSpeed = Value
	end
end)

Library:OnUnload(function()
	print("Alexandria unloaded")
end)
