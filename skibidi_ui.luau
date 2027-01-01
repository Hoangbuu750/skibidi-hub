-- Skibidi Hub UI Library (Luau)
-- Minimalist dark monochrome + single locked accent (Emerald)
-- API-compatible drop-in replacement for Redz UI (MakeWindow, MakeTab, AddSection,
-- AddToggle, AddDropdown, AddSlider, AddButton, AddTextBox, AddParagraph, Notify,
-- SetUIScale, NewMinimizer / CreateMobileMinimizer)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local Theme = {
	Window = Color3.fromRGB(13, 14, 17),
	Sidebar = Color3.fromRGB(16, 18, 22),
	Surface = Color3.fromRGB(21, 23, 28),
	SurfaceHover = Color3.fromRGB(27, 30, 37),
	Input = Color3.fromRGB(11, 12, 15),
	Border = Color3.fromRGB(36, 39, 46),
	BorderStrong = Color3.fromRGB(52, 56, 66),
	TextPrimary = Color3.fromRGB(236, 238, 242),
	TextSecondary = Color3.fromRGB(140, 146, 160),
	TextMuted = Color3.fromRGB(92, 98, 112),
	Accent = Color3.fromRGB(56, 189, 248),
	AccentDark = Color3.fromRGB(14, 38, 52),
	ToggleOff = Color3.fromRGB(35, 39, 48),
	ThumbOff = Color3.fromRGB(156, 163, 175),
}

local TWEEN_FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_SMOOTH = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function withIdentity(fn, ...)
	return fn(...)
end

local function tween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local function create(className, props, parent)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function addCorner(parent, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function addStroke(parent, color, thickness, transparency)
	return create("UIStroke", {
		Color = color or Theme.Border,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function addPadding(parent, t, r, b, l)
	return create("UIPadding", {
		PaddingTop = UDim.new(0, t or 0),
		PaddingRight = UDim.new(0, r or t or 0),
		PaddingBottom = UDim.new(0, b or t or 0),
		PaddingLeft = UDim.new(0, l or r or t or 0),
	}, parent)
end

local function getGuiParent()
	local lp = Players.LocalPlayer
	if lp then
		local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
		if pg then
			return pg
		end
	end
	return CoreGui
end

local function makeDraggable(handle, target)
	handle.Active = true
	target.Active = true
	local dragging = false
	local activeInput = nil
	local dragStart = nil
	local startPos = nil

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			activeInput = input
			dragStart = input.Position
			startPos = target.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					if activeInput == input then
						dragging = false
						activeInput = nil
					end
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging or not dragStart or not startPos then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or (input.UserInputType == Enum.UserInputType.Touch and input == activeInput) then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input == activeInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
			activeInput = nil
		end
	end)
end

local Library = {}

function Library:MakeWindow(config)
	config = config or {}
	local windowTitle = config.Title or "Skibidi Hub"
	local subTitle = (config.SubTitle and config.SubTitle:match("%S")) and config.SubTitle or ""
	local saveFolder = config.SaveFolder or "skibidi_hub.json"

	local genv = typeof(getgenv) == "function" and getgenv() or _G
	if type(genv.__SkibidiUICleanup) == "function" then
		pcall(genv.__SkibidiUICleanup)
	end

	local parent = getGuiParent()
	local containers = { parent }
	pcall(function()
		if CoreGui and CoreGui ~= parent then
			table.insert(containers, CoreGui)
		end
	end)
	if typeof(gethui) == "function" then
		local okH, h = pcall(gethui)
		if okH and h and h ~= parent then
			table.insert(containers, h)
		end
	end
	for _, c in ipairs(containers) do
		pcall(function()
			for _, child in ipairs(c:GetChildren()) do
				if child.Name == "SkibidiHubUI" then
					child:Destroy()
				end
			end
		end)
	end

	local screenGui = create("ScreenGui", {
		Name = "SkibidiHubUI",
		ResetOnSpawn = false,
		AutoLocalize = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999999,
		IgnoreGuiInset = false,
	}, parent)

	local cleanupConns = {}
	genv.__SkibidiUICleanup = function()
		for _, conn in ipairs(cleanupConns) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(cleanupConns)
		pcall(function()
			if screenGui and screenGui.Parent then
				screenGui:Destroy()
			end
		end)
		if _activeWindow and _activeWindow._screenGui == screenGui then
			_activeWindow = nil
		end
	end

	-- Main Window (centered inside safe area below Roblox topbar on both PC and Mobile)
	local mainFrame = create("Frame", {
		Name = "MainWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(680, 440),
		Position = UDim2.new(0.5, 0, 0.54, 0),
		BackgroundColor3 = Theme.Window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
	}, screenGui)
	addCorner(mainFrame, 10)
	addStroke(mainFrame, Theme.BorderStrong, 1, 0)

	local uiScale = create("UIScale", { Scale = 1 }, mainFrame)
	local userScale = 1

	local function getAutoScale()
		local cam = workspace.CurrentCamera
		if not cam then
			return 1.12
		end
		local vp = cam.ViewportSize
		if vp.X <= 0 or vp.Y <= 0 then
			return 1.12
		end
		local sx = (vp.X - 28) / 680
		local sy = (vp.Y - 52) / 440
		return math.clamp(math.min(1.12, sx, sy), 0.65, 1.12)
	end

	local function applyScale(instant)
		local target = math.clamp(getAutoScale() * userScale, 0.6, 1.5)
		if instant then
			uiScale.Scale = target
		else
			tween(uiScale, TWEEN_SMOOTH, { Scale = target })
		end
	end

	applyScale(true)
	if workspace.CurrentCamera then
		table.insert(cleanupConns, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			applyScale(true)
		end))
	end

	-- Top Sky Blue accent hairline
	create("Frame", {
		Name = "TopAccentLine",
		Size = UDim2.new(1, 0, 0, 2),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, mainFrame)

	-- Titlebar
	local titlebar = create("Frame", {
		Name = "Titlebar",
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = Theme.Window,
		BorderSizePixel = 0,
		Active = true,
	}, mainFrame)

	-- Full-width drag hitzone across Titlebar (SearchBox & Minimize sit above at ZIndex 10)
	local dragZone = create("TextButton", {
		Name = "DragZone",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
	}, titlebar)

	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = Theme.Border,
		BorderSizePixel = 0,
	}, titlebar)

	-- Brand Mark (pure black SKI emblem, no v2)
	local brandMark = create("TextLabel", {
		Size = UDim2.fromOffset(28, 22),
		Position = UDim2.new(0, 12, 0.5, -11),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		Text = "SKI",
		TextColor3 = Theme.Accent,
		Font = Enum.Font.Code,
		TextSize = 10,
		BorderSizePixel = 0,
	}, titlebar)
	addCorner(brandMark, 5)
	addStroke(brandMark, Theme.Accent, 1, 0.45)

	create("TextLabel", {
		Size = UDim2.new(0, 250, 1, 0),
		Position = UDim2.new(0, 48, 0, 0),
		BackgroundTransparency = 1,
		Text = subTitle ~= "" and (windowTitle .. "  |  " .. subTitle) or windowTitle,
		TextColor3 = Theme.TextPrimary,
		Font = Enum.Font.GothamSemibold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, titlebar)

	-- Search Box (with Lucide search icon)
	local searchWrap = create("Frame", {
		Size = UDim2.fromOffset(174, 26),
		Position = UDim2.new(1, -218, 0.5, -13),
		BackgroundColor3 = Theme.Input,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, titlebar)
	addCorner(searchWrap, 6)
	addStroke(searchWrap, Theme.Border, 1, 0)

	create("ImageLabel", {
		Size = UDim2.fromOffset(13, 13),
		Position = UDim2.new(0, 8, 0.5, -6),
		BackgroundTransparency = 1,
		Image = "rbxassetid://10734943674",
		ImageColor3 = Theme.TextMuted,
		ZIndex = 11,
	}, searchWrap)

	local searchBox = create("TextBox", {
		Size = UDim2.new(1, -26, 1, 0),
		Position = UDim2.new(0, 24, 0, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Search options...",
		PlaceholderColor3 = Theme.TextMuted,
		TextColor3 = Theme.TextPrimary,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 11,
		BorderSizePixel = 0,
	}, searchWrap)

	-- Minimize Button
	local minBtn = create("TextButton", {
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(1, -36, 0.5, -13),
		BackgroundColor3 = Theme.Surface,
		Text = "-",
		TextColor3 = Theme.TextSecondary,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		AutoButtonColor = false,
		ZIndex = 10,
		BorderSizePixel = 0,
	}, titlebar)
	addCorner(minBtn, 6)
	addStroke(minBtn, Theme.Border, 1, 0)

	-- Single clean drag handler on DragZone (no duplicate listener fighting)
	makeDraggable(dragZone, mainFrame)

	-- Body Split
	local body = create("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 1, -70),
		Position = UDim2.new(0, 0, 0, 42),
		BackgroundTransparency = 1,
	}, mainFrame)

	-- Sidebar
	local sidebar = create("ScrollingFrame", {
		Name = "Sidebar",
		Size = UDim2.new(0, 168, 1, 0),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.BorderStrong,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, body)
	addPadding(sidebar, 8, 6, 8, 6)
	create("UIListLayout", {
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, sidebar)

	create("Frame", {
		Size = UDim2.new(0, 1, 1, 0),
		Position = UDim2.new(0, 168, 0, 0),
		BackgroundColor3 = Theme.Border,
		BorderSizePixel = 0,
	}, body)

	-- Content Area
	local contentArea = create("Frame", {
		Name = "ContentArea",
		Size = UDim2.new(1, -169, 1, 0),
		Position = UDim2.new(0, 169, 0, 0),
		BackgroundColor3 = Theme.Window,
		BorderSizePixel = 0,
	}, body)

	-- Footer (also acts as a full-width drag handle so you can drag from bottom too)
	local footer = create("Frame", {
		Name = "Footer",
		Size = UDim2.new(1, 0, 0, 28),
		Position = UDim2.new(0, 0, 1, -28),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		Active = true,
	}, mainFrame)
	local footerDrag = create("TextButton", {
		Name = "FooterDragZone",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
	}, footer)
	makeDraggable(footerDrag, mainFrame)
	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Border,
		BorderSizePixel = 0,
	}, footer)

	create("TextLabel", {
		Size = UDim2.new(0.5, -12, 1, 0),
		Position = UDim2.new(0, 12, 0, 0),
		BackgroundTransparency = 1,
		Text = "Ready  |  " .. tostring(saveFolder),
		TextColor3 = Theme.TextMuted,
		Font = Enum.Font.Code,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, footer)

	local activeCounterLabel = create("TextLabel", {
		Size = UDim2.new(0.5, -12, 1, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		BackgroundTransparency = 1,
		Text = "Active toggles: 0",
		TextColor3 = Theme.TextMuted,
		Font = Enum.Font.Code,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, footer)

	-- Floating SKI Toggle Logo (pure black background, always visible, drag or tap to toggle)
	local skiLogo = create("TextButton", {
		Name = "SkiToggleLogo",
		Size = UDim2.fromOffset(40, 40),
		Position = UDim2.new(0, 14, 0.5, -20),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		Text = "SKI",
		TextColor3 = Color3.fromRGB(240, 242, 245),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		AutoButtonColor = false,
		ZIndex = 20,
		BorderSizePixel = 0,
	}, screenGui)
	addCorner(skiLogo, 8)
	local skiStroke = addStroke(skiLogo, Theme.Accent, 1, 0.25)

	-- Toast Notification Stack
	local toastStack = create("Frame", {
		Name = "ToastStack",
		Size = UDim2.new(0, 260, 1, -40),
		Position = UDim2.new(1, -276, 0, 20),
		BackgroundTransparency = 1,
	}, screenGui)
	create("UIListLayout", {
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, toastStack)

	-- Window State
	local Window = { _screenGui = screenGui }
	local tabs = {}
	local allSearchable = {}
	local pendingParagraphs = {}
	local activeTab = nil
	local minimized = false
	local totalActiveToggles = 0

	local function updateActiveCount(delta)
		totalActiveToggles = math.max(0, totalActiveToggles + delta)
		activeCounterLabel.Text = "Active toggles: " .. tostring(totalActiveToggles)
	end

	local function setMinimized(state)
		minimized = state
		mainFrame.Visible = not minimized
		if not minimized then
			for _, flushFn in ipairs(pendingParagraphs) do
				pcall(flushFn)
			end
		end
		tween(skiStroke, TWEEN_FAST, {
			Color = minimized and Theme.BorderStrong or Theme.Accent,
			Transparency = minimized and 0 or 0.25,
		})
	end

	function Window:ToggleUI()
		setMinimized(not minimized)
	end

	minBtn.MouseButton1Click:Connect(function()
		setMinimized(true)
	end)

	-- Smart drag-vs-tap handler for SKI logo (tap < 6px toggles UI, drag moves logo)
	do
		local dragging = false
		local moved = false
		local dragStart, startPos

		skiLogo.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				moved = false
				dragStart = input.Position
				startPos = skiLogo.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						if dragging and not moved then
							setMinimized(not minimized)
						end
						dragging = false
					end
				end)
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if not dragging then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local delta = input.Position - dragStart
				if delta.Magnitude >= 6 then
					moved = true
					skiLogo.Position = UDim2.new(
						startPos.X.Scale,
						startPos.X.Offset + delta.X,
						startPos.Y.Scale,
						startPos.Y.Offset + delta.Y
					)
				end
			end
		end)
	end

	function Window:SetUIScale(scale)
		userScale = math.clamp(tonumber(scale) or 1, 0.65, 1.5)
		applyScale(false)
	end

	local minimizerConn = nil

	function Window:NewMinimizer(opt)
		opt = opt or {}
		local keyCode = opt.KeyCode or Enum.KeyCode.LeftControl
		if minimizerConn then
			minimizerConn:Disconnect()
			minimizerConn = nil
		end
		minimizerConn = UserInputService.InputBegan:Connect(function(input, _gp)
			if UserInputService:GetFocusedTextBox() then
				return
			end
			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			local isCtrl = (keyCode == Enum.KeyCode.LeftControl or keyCode == Enum.KeyCode.RightControl)
				and (input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl)
			if isCtrl or input.KeyCode == keyCode then
				withIdentity(function()
					setMinimized(not minimized)
				end)
			end
		end)
		table.insert(cleanupConns, minimizerConn)

		local minimizerObj = {}
		function minimizerObj:CreateMobileMinimizer(_)
			return minimizerObj
		end
		return minimizerObj
	end

	local lastToastKey = ""
	local lastToastTime = 0

	function Window:Notify(opt)
		opt = opt or {}
		local nTitle = tostring(opt.Title or windowTitle)
		local nContent = tostring(opt.Content or opt.Text or "")
		local duration = tonumber(opt.Duration) or 3.5

		-- Anti-spam & anti-freeze guard: deduplicate identical toasts within 2s and cap at 4 visible
		local now = os.clock()
		local key = nTitle .. "|" .. nContent
		if key == lastToastKey and (now - lastToastTime) < 2 then
			return
		end
		lastToastKey = key
		lastToastTime = now

		local activeToasts = {}
		for _, ch in ipairs(toastStack:GetChildren()) do
			if ch:IsA("Frame") then
				table.insert(activeToasts, ch)
			end
		end
		if #activeToasts >= 4 then
			activeToasts[1]:Destroy()
		end

		local toast = create("Frame", {
			Size = UDim2.new(1, 0, 0, 52),
			BackgroundColor3 = Theme.Window,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		}, toastStack)
		addCorner(toast, 8)
		local st = addStroke(toast, Theme.BorderStrong, 1, 1)

		create("Frame", {
			Size = UDim2.new(0, 3, 1, 0),
			BackgroundColor3 = Theme.Accent,
			BorderSizePixel = 0,
		}, toast)

		create("TextLabel", {
			Size = UDim2.new(1, -20, 0, 18),
			Position = UDim2.new(0, 12, 0, 7),
			BackgroundTransparency = 1,
			Text = nTitle,
			TextColor3 = Theme.TextPrimary,
			Font = Enum.Font.GothamSemibold,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, toast)

		create("TextLabel", {
			Size = UDim2.new(1, -20, 0, 18),
			Position = UDim2.new(0, 12, 0, 26),
			BackgroundTransparency = 1,
			Text = nContent,
			TextColor3 = Theme.TextSecondary,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, toast)

		tween(toast, TWEEN_SMOOTH, { BackgroundTransparency = 0 })
		tween(st, TWEEN_SMOOTH, { Transparency = 0 })

		task.delay(duration, function()
			if not toast or not toast.Parent then
				return
			end
			tween(toast, TWEEN_FAST, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0) })
			tween(st, TWEEN_FAST, { Transparency = 1 })
			task.wait(0.18)
			if toast and toast.Parent then
				toast:Destroy()
			end
		end)
	end

	-- Search filtering across active tab (or all controls)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local q = string.lower(searchBox.Text or "")
		for _, item in ipairs(allSearchable) do
			if q == "" then
				item.frame.Visible = true
			else
				item.frame.Visible = string.find(item.searchKey, q, 1, true) ~= nil
			end
		end
	end)

	local TAB_ICONS = {
		["info"] = "rbxassetid://10723415903",
		["status"] = "rbxassetid://10709752035",
		["status & server"] = "rbxassetid://10709752035",
		["status and server"] = "rbxassetid://10709752035",
		["hop"] = "rbxassetid://10734933222",
		["setting farm"] = "rbxassetid://10734963400",
		["farming"] = "rbxassetid://10734975486",
		["stack farming"] = "rbxassetid://10723424505",
		["farming other"] = "rbxassetid://10723424838",
		["boss & material"] = "rbxassetid://10734962068",
		["christmas event"] = "rbxassetid://10734964600",
		["fishing"] = "rbxassetid://10709811445",
		["quest and item"] = "rbxassetid://10734966248",
		["sea event"] = "rbxassetid://10747376931",
		["dungeon lair"] = "rbxassetid://10734951847",
		["volcano event"] = "rbxassetid://10734897956",
		["upgrade race"] = "rbxassetid://10709768432",
		["mirage and race"] = "rbxassetid://10709768432",
		["get and upgrade items"] = "rbxassetid://10709769406",
		["raid and fruit"] = "rbxassetid://10723376114",
		["fruit and raid"] = "rbxassetid://10723376114",
		["localplayer"] = "rbxassetid://10747373176",
		["local player"] = "rbxassetid://10747373176",
		["esp"] = "rbxassetid://10723346959",
		["stats and esp"] = "rbxassetid://10723346959",
		["pvp"] = "rbxassetid://10709818534",
		["teleport"] = "rbxassetid://10723434557",
		["shop"] = "rbxassetid://10734952273",
		["shopping"] = "rbxassetid://10734952273",
		["setting"] = "rbxassetid://10734950309",
		["settings"] = "rbxassetid://10734950309",
	}

	local function getTabIcon(title)
		local key = string.lower(tostring(title or ""))
		return TAB_ICONS[key] or "rbxassetid://10723404337"
	end

	local function selectTab(tabObj)
		if activeTab == tabObj then
			return
		end
		for _, t in ipairs(tabs) do
			local isSel = (t == tabObj)
			t.page.Visible = isSel
			tween(t.btn, TWEEN_FAST, {
				BackgroundColor3 = isSel and Color3.fromRGB(16, 28, 38) or Theme.Sidebar,
				BackgroundTransparency = isSel and 0 or 1,
			})
			tween(t.stroke, TWEEN_FAST, {
				Transparency = isSel and 0.65 or 1,
			})
			tween(t.iconImg, TWEEN_FAST, {
				ImageColor3 = isSel and Theme.Accent or Theme.TextMuted,
			})
			tween(t.label, TWEEN_FAST, {
				TextColor3 = isSel and Theme.TextPrimary or Theme.TextSecondary,
			})
			tween(t.indicator, TWEEN_FAST, {
				BackgroundTransparency = isSel and 0 or 1,
			})
		end
		activeTab = tabObj
	end

	function Window:MakeTab(tabCfg)
		tabCfg = tabCfg or {}
		local tabTitle = tostring(tabCfg.Title or tabCfg.Name or "Tab")

		local tabBtn = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundColor3 = Theme.Sidebar,
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
		}, sidebar)
		addCorner(tabBtn, 6)
		local tabStroke = addStroke(tabBtn, Theme.Accent, 1, 1)

		local indicator = create("Frame", {
			Size = UDim2.new(0, 3, 0, 14),
			Position = UDim2.new(0, 3, 0.5, -7),
			BackgroundColor3 = Theme.Accent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, tabBtn)
		addCorner(indicator, 2)

		-- Crisp 14x14 Lucide ImageLabel icon (matches HTML preview)
		local iconImg = create("ImageLabel", {
			Size = UDim2.fromOffset(14, 14),
			Position = UDim2.new(0, 11, 0.5, -7),
			BackgroundTransparency = 1,
			Image = getTabIcon(tabTitle),
			ImageColor3 = Theme.TextMuted,
			ScaleType = Enum.ScaleType.Fit,
		}, tabBtn)

		local label = create("TextLabel", {
			Size = UDim2.new(1, -56, 1, 0),
			Position = UDim2.new(0, 31, 0, 0),
			BackgroundTransparency = 1,
			Text = tabTitle,
			TextColor3 = Theme.TextSecondary,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, tabBtn)

		-- Per-tab active toggle count badge
		local tabBadge = create("TextLabel", {
			Size = UDim2.fromOffset(22, 16),
			Position = UDim2.new(1, -26, 0.5, -8),
			BackgroundColor3 = Theme.AccentDark,
			Text = "0",
			TextColor3 = Theme.Accent,
			Font = Enum.Font.Code,
			TextSize = 10,
			Visible = false,
			BorderSizePixel = 0,
		}, tabBtn)
		addCorner(tabBadge, 4)
		addStroke(tabBadge, Theme.Accent, 1, 0.6)

		local tabActiveCount = 0
		local function updateTabCount(delta)
			tabActiveCount = math.max(0, tabActiveCount + delta)
			tabBadge.Text = tostring(tabActiveCount)
			tabBadge.Visible = tabActiveCount > 0
		end

		local page = create("ScrollingFrame", {
			Name = "Page_" .. tabTitle,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = Theme.BorderStrong,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
		}, contentArea)
		addPadding(page, 12, 14, 16, 14)
		create("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, page)

		local tabObj = {
			btn = tabBtn,
			stroke = tabStroke,
			iconImg = iconImg,
			label = label,
			indicator = indicator,
			page = page,
		}
		table.insert(tabs, tabObj)

		tabBtn.MouseButton1Click:Connect(function()
			selectTab(tabObj)
		end)
		tabBtn.MouseEnter:Connect(function()
			if activeTab ~= tabObj then
				tween(tabBtn, TWEEN_FAST, { BackgroundColor3 = Theme.Surface, BackgroundTransparency = 0.55 })
			end
		end)
		tabBtn.MouseLeave:Connect(function()
			if activeTab ~= tabObj then
				tween(tabBtn, TWEEN_FAST, { BackgroundTransparency = 1 })
			end
		end)

		if #tabs == 1 then
			selectTab(tabObj)
		end

		local orderByParent = {}
		local function nextOrder(container)
			local n = (orderByParent[container] or 0) + 1
			orderByParent[container] = n
			return n
		end

		local function makeRow(name, desc, height, parentObj, rightPad)
			local targetParent = parentObj or page
			local hasDesc = desc and desc ~= ""
			local padRight = rightPad or 150
			local row = create("Frame", {
				Size = UDim2.new(1, 0, 0, height or (hasDesc and 46 or 36)),
				BackgroundColor3 = Theme.Surface,
				BorderSizePixel = 0,
				LayoutOrder = nextOrder(targetParent),
			}, targetParent)
			addCorner(row, 8)
			addStroke(row, Theme.Border, 1, 0)

			create("TextLabel", {
				Size = UDim2.new(1, -padRight, 0, 18),
				Position = UDim2.new(0, 12, 0, hasDesc and 6 or 9),
				BackgroundTransparency = 1,
				Text = name,
				TextColor3 = Theme.TextPrimary,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, row)

			if hasDesc then
				create("TextLabel", {
					Size = UDim2.new(1, -padRight, 0, 16),
					Position = UDim2.new(0, 12, 0, 24),
					BackgroundTransparency = 1,
					Text = desc,
					TextColor3 = Theme.TextSecondary,
					Font = Enum.Font.Gotham,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, row)
			end

			table.insert(allSearchable, {
				frame = row,
				searchKey = string.lower(name .. " " .. (desc or "")),
			})
			return row
		end

		local TabAPI = {}

		function TabAPI:AddSection(secCfg)
			local secTitle = type(secCfg) == "table" and (secCfg.Name or secCfg.Title or "Section") or tostring(secCfg or "Section")
			local secContainer = create("Frame", {
				Name = "Section_" .. secTitle,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = nextOrder(page),
			}, page)
			create("UIListLayout", {
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}, secContainer)

			local wrap = create("Frame", {
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 1,
				LayoutOrder = nextOrder(secContainer),
			}, secContainer)
			local bar = create("Frame", {
				Size = UDim2.new(0, 3, 0, 11),
				Position = UDim2.new(0, 0, 0.5, -5),
				BackgroundColor3 = Theme.Accent,
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
			}, wrap)
			addCorner(bar, 2)
			create("TextLabel", {
				Size = UDim2.new(1, -12, 1, 0),
				Position = UDim2.new(0, 10, 0, 1),
				BackgroundTransparency = 1,
				Text = string.upper(secTitle),
				TextColor3 = Theme.TextSecondary,
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, wrap)
			create("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				Position = UDim2.new(0, 0, 1, -1),
				BackgroundColor3 = Theme.Border,
				BackgroundTransparency = 0.4,
				BorderSizePixel = 0,
			}, wrap)
			return secContainer
		end

		function TabAPI:AddParagraph(a, b, parentObj)
			local pTitle, pDesc, targetParent
			if type(a) == "table" then
				pTitle = tostring(a.Title or a.Name or "Info")
				pDesc = tostring(a.Desc or a.Text or a.Description or a.Content or "")
				targetParent = a._parent or parentObj or page
			else
				pTitle = tostring(a or "Info")
				pDesc = tostring(b or "")
				targetParent = parentObj or page
			end

			local box = create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Color3.fromRGB(15, 19, 27),
				BorderSizePixel = 0,
				ClipsDescendants = true,
				LayoutOrder = nextOrder(targetParent),
			}, targetParent)
			addCorner(box, 8)
			addStroke(box, Theme.Border, 1, 0)
			addPadding(box, 8, 12, 8, 12)
			create("UIListLayout", {
				Padding = UDim.new(0, 3),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}, box)

			local tLbl = create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Text = pTitle,
				TextColor3 = Theme.TextPrimary,
				Font = Enum.Font.GothamSemibold,
				TextSize = 12,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				LayoutOrder = 1,
			}, box)

			local dLbl = create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Text = pDesc,
				TextColor3 = Theme.Accent,
				Font = Enum.Font.Code,
				TextSize = 11,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				Visible = pDesc ~= "",
				LayoutOrder = 2,
			}, box)

			table.insert(allSearchable, {
				frame = box,
				searchKey = string.lower(pTitle .. " " .. pDesc),
			})

			local latestTitle = pTitle
			local latestDesc = pDesc

			table.insert(pendingParagraphs, function()
				if tLbl.Text ~= latestTitle then
					tLbl.Text = latestTitle
				end
				if dLbl.Text ~= latestDesc then
					dLbl.Text = latestDesc
					dLbl.Visible = latestDesc ~= ""
				end
			end)

			local api = {}
			function api:SetDesc(text)
				local s = tostring(text or "")
				if latestDesc == s then
					return
				end
				latestDesc = s
				if not minimized then
					dLbl.Text = s
					dLbl.Visible = s ~= ""
				end
			end
			function api:SetTitle(text)
				local s = tostring(text or "")
				if latestTitle == s then
					return
				end
				latestTitle = s
				if not minimized then
					tLbl.Text = s
				end
			end
			function api:Set(text)
				local s = tostring(text or "")
				if latestDesc == s then
					return
				end
				latestDesc = s
				if not minimized then
					dLbl.Text = s
					dLbl.Visible = s ~= ""
				end
			end
			return api
		end

		function TabAPI:AddToggle(cfg)
			cfg = cfg or {}
			local name = tostring(cfg.Name or cfg.Title or "Toggle")
			local desc = tostring(cfg.Description or cfg.Desc or "")
			local state = cfg.Default == true
			local cb = cfg.Callback

			local row = makeRow(name, desc, nil, cfg._parent, 64)
			local rowStroke = row:FindFirstChildOfClass("UIStroke")
			local activeBar = create("Frame", {
				Size = UDim2.new(0, 2, 1, -10),
				Position = UDim2.new(0, 2, 0, 5),
				BackgroundColor3 = Theme.Accent,
				BackgroundTransparency = state and 0 or 1,
				BorderSizePixel = 0,
			}, row)
			addCorner(activeBar, 1)

			if state then
				row.BackgroundColor3 = Color3.fromRGB(16, 28, 38)
				if rowStroke then rowStroke.Color = Theme.AccentDark end
			end

			local switch = create("TextButton", {
				Size = UDim2.fromOffset(36, 20),
				Position = UDim2.new(1, -48, 0.5, -10),
				BackgroundColor3 = state and Theme.AccentDark or Theme.ToggleOff,
				Text = "",
				AutoButtonColor = false,
				BorderSizePixel = 0,
			}, row)
			addCorner(switch, 10)
			local swStroke = addStroke(switch, state and Theme.Accent or Theme.BorderStrong, 1, 0)

			local thumb = create("Frame", {
				Size = UDim2.fromOffset(14, 14),
				Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
				BackgroundColor3 = state and Theme.Accent or Theme.ThumbOff,
				BorderSizePixel = 0,
			}, switch)
			addCorner(thumb, 7)

			if state then
				updateActiveCount(1)
				updateTabCount(1)
			end

			local function setState(v, silent)
				local newState = (v == true)
				if newState ~= state then
					local d = newState and 1 or -1
					updateActiveCount(d)
					updateTabCount(d)
				end
				state = newState
				tween(row, TWEEN_FAST, { BackgroundColor3 = state and Color3.fromRGB(16, 28, 38) or Theme.Surface })
				if rowStroke then
					tween(rowStroke, TWEEN_FAST, { Color = state and Theme.AccentDark or Theme.Border })
				end
				tween(activeBar, TWEEN_FAST, { BackgroundTransparency = state and 0 or 1 })
				tween(switch, TWEEN_FAST, { BackgroundColor3 = state and Theme.AccentDark or Theme.ToggleOff })
				tween(swStroke, TWEEN_FAST, { Color = state and Theme.Accent or Theme.BorderStrong })
				tween(thumb, TWEEN_FAST, {
					Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
					BackgroundColor3 = state and Theme.Accent or Theme.ThumbOff,
				})
				if not silent and cb then
					task.spawn(cb, state)
				end
			end

			switch.MouseButton1Click:Connect(function()
				setState(not state, false)
			end)

			if state and cb then
				task.defer(cb, true)
			end

			local api = {}
			function api:Set(v)
				setState(v, false)
			end
			return api
		end

		function TabAPI:AddButton(cfg)
			cfg = cfg or {}
			local name = tostring(cfg.Name or cfg.Title or "Button")
			local desc = tostring(cfg.Description or cfg.Desc or "")
			local cb = cfg.Callback

			local row = makeRow(name, desc, nil, cfg._parent, 100)
			local btn = create("TextButton", {
				Size = UDim2.fromOffset(72, 24),
				Position = UDim2.new(1, -84, 0.5, -12),
				BackgroundColor3 = Theme.Input,
				Text = "Run",
				TextColor3 = Theme.TextPrimary,
				Font = Enum.Font.GothamMedium,
				TextSize = 11,
				AutoButtonColor = false,
				BorderSizePixel = 0,
			}, row)
			addCorner(btn, 6)
			local bStroke = addStroke(btn, Theme.BorderStrong, 1, 0)

			btn.MouseEnter:Connect(function()
				tween(btn, TWEEN_FAST, { BackgroundColor3 = Theme.AccentDark })
				tween(bStroke, TWEEN_FAST, { Color = Theme.Accent })
			end)
			btn.MouseLeave:Connect(function()
				tween(btn, TWEEN_FAST, { BackgroundColor3 = Theme.Input })
				tween(bStroke, TWEEN_FAST, { Color = Theme.BorderStrong })
			end)
			btn.MouseButton1Click:Connect(function()
				if cb then
					task.spawn(cb)
				end
			end)
			return btn
		end

		function TabAPI:AddTextBox(cfg)
			cfg = cfg or {}
			local name = tostring(cfg.Name or cfg.Title or "Input")
			local desc = tostring(cfg.Description or cfg.Desc or "")
			local ph = tostring(cfg.Placeholder or cfg.PlaceholderText or "Enter...")
			local cb = cfg.Callback

			local row = makeRow(name, desc, nil, cfg._parent, 172)
			local box = create("TextBox", {
				Size = UDim2.fromOffset(146, 24),
				Position = UDim2.new(1, -158, 0.5, -12),
				BackgroundColor3 = Theme.Input,
				Text = tostring(cfg.Default or ""),
				PlaceholderText = ph,
				PlaceholderColor3 = Theme.TextMuted,
				TextColor3 = Theme.TextPrimary,
				Font = Enum.Font.Code,
				TextSize = 11,
				ClearTextOnFocus = cfg.ClearOnFocus == true,
				BorderSizePixel = 0,
			}, row)
			addCorner(box, 6)
			addStroke(box, Theme.BorderStrong, 1, 0)
			addPadding(box, 0, 8, 0, 8)

			box.FocusLost:Connect(function()
				if cb then
					task.spawn(cb, box.Text)
				end
			end)
			return box
		end

		function TabAPI:AddSlider(cfg)
			cfg = cfg or {}
			local name = tostring(cfg.Name or cfg.Title or "Slider")
			local desc = tostring(cfg.Description or cfg.Desc or "")
			local minV = tonumber(cfg.Min) or 0
			local maxV = tonumber(cfg.Max) or 100
			local inc = tonumber(cfg.Increment) or (cfg.Rounding and (10 ^ -cfg.Rounding)) or 1
			local val = tonumber(cfg.Default) or minV
			local cb = cfg.Callback

			local hasDesc = desc ~= ""
			local row = makeRow(name, desc, hasDesc and 58 or 52, cfg._parent, 76)

			local valBadge = create("TextLabel", {
				Size = UDim2.fromOffset(48, 18),
				Position = UDim2.new(1, -60, 0, 7),
				BackgroundColor3 = Theme.AccentDark,
				Text = tostring(val),
				TextColor3 = Theme.Accent,
				Font = Enum.Font.Code,
				TextSize = 11,
				BorderSizePixel = 0,
			}, row)
			addCorner(valBadge, 4)

			local track = create("Frame", {
				Size = UDim2.new(1, -24, 0, 4),
				Position = UDim2.new(0, 12, 1, -12),
				BackgroundColor3 = Theme.ToggleOff,
				BorderSizePixel = 0,
			}, row)
			addCorner(track, 2)

			local pct = maxV > minV and math.clamp((val - minV) / (maxV - minV), 0, 1) or 0
			local fill = create("Frame", {
				Size = UDim2.new(pct, 0, 1, 0),
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
			}, track)
			addCorner(fill, 2)

			local hitArea = create("TextButton", {
				Size = UDim2.new(1, 0, 0, 18),
				Position = UDim2.new(0, 0, 0.5, -9),
				BackgroundTransparency = 1,
				Text = "",
			}, track)

			local sliding = false
			local function setVal(newVal, silent)
				local stepped = math.floor((newVal - minV) / inc + 0.5) * inc + minV
				val = math.clamp(stepped, minV, maxV)
				val = math.floor(val * 1000 + 0.5) / 1000
				local p = maxV > minV and math.clamp((val - minV) / (maxV - minV), 0, 1) or 0
				fill.Size = UDim2.new(p, 0, 1, 0)
				valBadge.Text = tostring(val)
				if not silent and cb then
					task.spawn(cb, val)
				end
			end

			local function updateFromX(x)
				local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
				setVal(minV + rel * (maxV - minV), false)
			end

			hitArea.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding = true
					updateFromX(input.Position.X)
				end
			end)
			table.insert(cleanupConns, UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding = false
				end
			end))
			table.insert(cleanupConns, UserInputService.InputChanged:Connect(function(input)
				if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					updateFromX(input.Position.X)
				end
			end))

			local api = {}
			function api:Set(v)
				setVal(tonumber(v) or minV, false)
			end
			return api
		end

		function TabAPI:AddDropdown(cfg)
			cfg = cfg or {}
			local name = tostring(cfg.Name or cfg.Title or "Dropdown")
			local desc = tostring(cfg.Description or cfg.Desc or "")
			local multi = cfg.MultiSelect == true
			local cb = cfg.Callback

			local selectedSingle = nil
			local selectedMulti = {}

			local function parseOptions(raw, mergeSelected)
				local list = {}
				if type(raw) ~= "table" then
					return list
				end
				if #raw > 0 then
					for i = 1, #raw do
						table.insert(list, raw[i])
					end
				else
					for k, v in pairs(raw) do
						local keyStr = tostring(k)
						table.insert(list, keyStr)
						if multi and mergeSelected and v == true then
							selectedMulti[keyStr] = true
						end
					end
					table.sort(list, function(a, b)
						return tostring(a) < tostring(b)
					end)
				end
				return list
			end

			local options = parseOptions(cfg.Options, true)
			if multi then
				if type(cfg.Default) == "table" then
					for k, v in pairs(cfg.Default) do
						if type(k) == "number" then
							selectedMulti[tostring(v)] = true
						elseif v then
							selectedMulti[tostring(k)] = true
						end
					end
				end
			else
				selectedSingle = cfg.Default ~= nil and tostring(cfg.Default) or (options[1] and tostring(options[1]) or "None")
			end

			local targetParent = cfg._parent or page
			local container = create("Frame", {
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundColor3 = Theme.Surface,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				LayoutOrder = nextOrder(targetParent),
			}, targetParent)
			addCorner(container, 8)
			addStroke(container, Theme.Border, 1, 0)

			table.insert(allSearchable, {
				frame = container,
				searchKey = string.lower(name .. " " .. desc),
			})

			local header = create("TextButton", {
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
			}, container)

			create("TextLabel", {
				Size = UDim2.new(1, -170, 1, 0),
				Position = UDim2.new(0, 12, 0, 0),
				BackgroundTransparency = 1,
				Text = name,
				TextColor3 = Theme.TextPrimary,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, header)

			local function getSummary()
				if multi then
					local list = {}
					for k, v in pairs(selectedMulti) do
						if v then
							table.insert(list, k)
						end
					end
					if #list == 0 then
						return "None"
					end
					return #list <= 2 and table.concat(list, ", ") or (#list .. " selected")
				end
				return tostring(selectedSingle or "None")
			end

			local valBtn = create("TextLabel", {
				Size = UDim2.fromOffset(146, 24),
				Position = UDim2.new(1, -158, 0.5, -12),
				BackgroundColor3 = Theme.Input,
				Text = getSummary(),
				TextColor3 = Theme.TextSecondary,
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BorderSizePixel = 0,
			}, header)
			addCorner(valBtn, 6)
			addStroke(valBtn, Theme.BorderStrong, 1, 0)

			local listFrame = create("ScrollingFrame", {
				Size = UDim2.new(1, -16, 0, 0),
				Position = UDim2.new(0, 8, 0, 40),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 3,
				ScrollBarImageColor3 = Theme.BorderStrong,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
			}, container)
			create("UIListLayout", {
				Padding = UDim.new(0, 3),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}, listFrame)

			local open = false
			local function rebuildOptions()
				for _, ch in ipairs(listFrame:GetChildren()) do
					if ch:IsA("TextButton") then
						ch:Destroy()
					end
				end
				for _, opt in ipairs(options) do
					local optStr = tostring(opt)
					local isSel = multi and (selectedMulti[optStr] == true) or (selectedSingle == optStr)
					local ob = create("TextButton", {
						Size = UDim2.new(1, 0, 0, 24),
						BackgroundColor3 = isSel and Theme.AccentDark or Theme.Input,
						Text = "  " .. optStr,
						TextColor3 = isSel and Theme.Accent or Theme.TextSecondary,
						Font = Enum.Font.Gotham,
						TextSize = 11,
						TextXAlignment = Enum.TextXAlignment.Left,
						AutoButtonColor = false,
						BorderSizePixel = 0,
					}, listFrame)
					addCorner(ob, 5)
					ob.MouseButton1Click:Connect(function()
						if multi then
							local nextState = not (selectedMulti[optStr] == true)
							if nextState then
								selectedMulti[optStr] = true
							else
								selectedMulti[optStr] = nil
							end
							valBtn.Text = getSummary()
							rebuildOptions()
							if cb then
								if cfg.MultiPairCallback then
									task.spawn(cb, optStr, nextState)
								else
									task.spawn(cb, selectedMulti)
								end
							end
						else
							selectedSingle = optStr
							valBtn.Text = getSummary()
							open = false
							tween(container, TWEEN_FAST, { Size = UDim2.new(1, 0, 0, 38) })
							listFrame.Size = UDim2.new(1, -16, 0, 0)
							rebuildOptions()
							if cb then
								task.spawn(cb, selectedSingle)
							end
						end
					end)
				end
			end

			rebuildOptions()

			header.MouseButton1Click:Connect(function()
				open = not open
				local listH = open and math.min(#options * 27, 135) or 0
				listFrame.Size = UDim2.new(1, -16, 0, listH)
				tween(container, TWEEN_FAST, { Size = UDim2.new(1, 0, 0, open and (46 + listH) or 38) })
			end)

			local api = {}
			function api:Set(v)
				if multi and type(v) == "table" then
					selectedMulti = v
				else
					selectedSingle = tostring(v)
				end
				valBtn.Text = getSummary()
				rebuildOptions()
				if cb then
					task.spawn(cb, multi and selectedMulti or selectedSingle)
				end
			end
			function api:Refresh(newOpts)
				options = parseOptions(newOpts, true)
				valBtn.Text = getSummary()
				rebuildOptions()
				if open then
					local listH = math.min(#options * 27, 135)
					listFrame.Size = UDim2.new(1, -16, 0, listH)
					tween(container, TWEEN_FAST, { Size = UDim2.new(1, 0, 0, 46 + listH) })
				end
			end
			api.SetOptions = api.Refresh
			api.GetNewList = api.Refresh
			api.ClearText = api.Set
			return api
		end

		return TabAPI
	end

	return Window
end

-- ============================================================================
-- Compatibility Adapter (CreateMain / CreatePage / CreateSection / ...)
-- ============================================================================
Library.Options = {}
local _activeWindow = nil

function Library.ToggleUI()
	return withIdentity(function()
		if _activeWindow and _activeWindow.ToggleUI then
			_activeWindow:ToggleUI()
		end
	end)
end

function Library.CreateNoti(opt)
	return withIdentity(function()
		opt = opt or {}
		if _activeWindow and _activeWindow.Notify then
			_activeWindow:Notify({
				Title = opt.Title or "Skibidi Hub",
				Content = opt.Desc or opt.Content or opt.Text or "",
				Duration = opt.ShowTime or opt.Duration or 4,
			})
		end
	end)
end

function Library.CreateMain(cfg)
	return withIdentity(function()
		cfg = cfg or {}
		local title = tostring(cfg.Title or "Skibidi Hub")
		local desc = tostring(cfg.Desc or "")
		local fullTitle = desc ~= "" and (title .. " " .. desc) or title

		local win = Library:MakeWindow({
			Title = fullTitle,
			SubTitle = "",
			SaveFolder = cfg.SaveFolder or "skibidi_hub.json",
		})
		_activeWindow = win
		win:NewMinimizer({ KeyCode = Enum.KeyCode.LeftControl })

		local MainAdapter = {}

		function MainAdapter.CreatePage(pageCfg)
			return withIdentity(function()
				pageCfg = pageCfg or {}
				local tabTitle = tostring(pageCfg.Page_Name or pageCfg.Page_Title or pageCfg.Title or "Tab")
				local tab = win:MakeTab({ Title = tabTitle })

				local PageAdapter = {}

				function PageAdapter.CreateSection(secTitle)
					return withIdentity(function()
						local secContainer = tab:AddSection(tostring(secTitle or "Section"))

						local SectionAdapter = {}

						function SectionAdapter.CreateToggle(tCfg, cb)
							return withIdentity(function()
								tCfg = tCfg or {}
								local ctrl = tab:AddToggle({
									Name = tCfg.Title or tCfg.Name or "Toggle",
									Description = tCfg.Desc or tCfg.Description or "",
									Default = tCfg.Default == true,
									Callback = cb,
									_parent = secContainer,
								})
								local key = tostring(tCfg.Title or tCfg.Name or "")
								local wrapper = { Value = tCfg.Default == true }
								local function setVal(v)
									return withIdentity(function()
										wrapper.Value = (v == true)
										ctrl:Set(wrapper.Value)
									end)
								end
								wrapper.Set = function(a, b)
									local v
									if a == wrapper then v = b else v = a end
									return setVal(v)
								end
								wrapper.SetValue = wrapper.Set
								wrapper.SetStage = wrapper.Set
								if key ~= "" then Library.Options[key] = wrapper end
								return wrapper
							end)
						end

						function SectionAdapter.CreateDropdown(dCfg, cb)
							return withIdentity(function()
								dCfg = dCfg or {}
								local opts = dCfg.List or dCfg.Options or {}
								local isMulti = (dCfg.Selected == true or dCfg.Multi == true or dCfg.MultiSelect == true)
								local ctrl = tab:AddDropdown({
									Name = dCfg.Title or dCfg.Name or "Dropdown",
									Description = dCfg.Desc or dCfg.Description or "",
									Options = opts,
									Default = dCfg.Default,
									MultiSelect = isMulti,
									MultiPairCallback = isMulti,
									Callback = cb,
									_parent = secContainer,
								})
								local curList = {}
								if type(opts) == "table" then
									if #opts > 0 then
										for i, v in ipairs(opts) do curList[i] = v end
									else
										for k, v in pairs(opts) do curList[k] = v end
									end
								end
								local wrapper = { Value = dCfg.Default }
								wrapper.Set = function(a, b)
									return withIdentity(function()
										local v
										if a == wrapper then v = b else v = a end
										wrapper.Value = v
										ctrl:Set(v)
									end)
								end
								wrapper.SetValue = wrapper.Set
								wrapper.Refresh = function(a, b)
									return withIdentity(function()
										local nl
										if a == wrapper then nl = b else nl = a end
										nl = type(nl) == "table" and nl or {}
										curList = {}
										if #nl > 0 then
											for i, v in ipairs(nl) do curList[i] = v end
										else
											for k, v in pairs(nl) do curList[k] = v end
										end
										ctrl:Refresh(curList)
									end)
								end
								wrapper.GetNewList = wrapper.Refresh
								wrapper.ClearText = function(a, b)
									return withIdentity(function()
										local v
										if a == wrapper then v = b else v = a end
										if v ~= nil then
											wrapper.Value = v
											ctrl:Set(v)
										else
											wrapper.Value = ""
											ctrl:Set("")
										end
									end)
								end
								wrapper.Clear = function()
									return withIdentity(function()
										curList = {}
										ctrl:Refresh(curList)
									end)
								end
								wrapper.Add = function(a, b)
									return withIdentity(function()
										local item
										if a == wrapper then item = b else item = a end
										table.insert(curList, item)
										ctrl:Refresh(curList)
									end)
								end
								local key = tostring(dCfg.Title or dCfg.Name or "")
								if key ~= "" then Library.Options[key] = wrapper end
								return wrapper
							end)
						end

						function SectionAdapter.CreateSlider(sCfg, cb)
							return withIdentity(function()
								sCfg = sCfg or {}
								local ctrl = tab:AddSlider({
									Name = sCfg.Title or sCfg.Name or "Slider",
									Description = sCfg.Desc or sCfg.Description or "",
									Min = sCfg.Min or 0,
									Max = sCfg.Max or 100,
									Default = sCfg.Default or sCfg.Min or 0,
									Increment = sCfg.Precise and 0.1 or (sCfg.Increment or 1),
									Callback = cb,
									_parent = secContainer,
								})
								local wrapper = { Value = sCfg.Default or sCfg.Min or 0 }
								wrapper.Set = function(a, b)
									return withIdentity(function()
										local v
										if a == wrapper then v = b else v = a end
										wrapper.Value = tonumber(v) or wrapper.Value
										ctrl:Set(wrapper.Value)
									end)
								end
								wrapper.SetValue = wrapper.Set
								local key = tostring(sCfg.Title or sCfg.Name or "")
								if key ~= "" then Library.Options[key] = wrapper end
								return wrapper
							end)
						end

						function SectionAdapter.CreateButton(bCfg, cb)
							return withIdentity(function()
								bCfg = bCfg or {}
								return tab:AddButton({
									Name = bCfg.Title or bCfg.Name or "Button",
									Description = bCfg.Desc or bCfg.Description or "",
									Callback = cb,
									_parent = secContainer,
								})
							end)
						end

						function SectionAdapter.CreateBox(xCfg, cb)
							return withIdentity(function()
								xCfg = xCfg or {}
								return tab:AddTextBox({
									Name = xCfg.Title or xCfg.Name or "Input",
									Description = xCfg.Desc or xCfg.Description or "",
									Placeholder = xCfg.Placeholder or xCfg.PlaceholderText or "Type here...",
									Default = xCfg.Default or "",
									ClearOnFocus = false,
									Callback = cb,
									_parent = secContainer,
								})
							end)
						end

						function SectionAdapter.CreateLabel(lCfg)
							return withIdentity(function()
								local titleStr, descStr
								if type(lCfg) == "table" then
									titleStr = tostring(lCfg.Title or lCfg.Name or "")
									descStr = tostring(lCfg.Desc or lCfg.Text or "")
								else
									titleStr = tostring(lCfg or "")
									descStr = ""
								end
								local para = tab:AddParagraph(titleStr, descStr, secContainer)
								local wrapper = {}
								wrapper.SetText = function(a, b)
									return withIdentity(function()
										local txt
										if a == wrapper then txt = b else txt = a end
										para:SetTitle(tostring(txt or ""))
									end)
								end
								wrapper.SetTitle = wrapper.SetText
								wrapper.SetDesc = function(a, b)
									return withIdentity(function()
										local txt
										if a == wrapper then txt = b else txt = a end
										para:SetDesc(tostring(txt or ""))
									end)
								end
								wrapper.Set = wrapper.SetText
								return wrapper
							end)
						end

						function SectionAdapter.CreateBind(kCfg, cb)
							return withIdentity(function()
								kCfg = kCfg or {}
								local keyCode = kCfg.Key or Enum.KeyCode.LeftControl
								local lbl = tab:AddParagraph(
									tostring(kCfg.Title or "Keybind"),
									"Key: " .. tostring(keyCode.Name or keyCode),
									secContainer
								)
								table.insert(cleanupConns, UserInputService.InputBegan:Connect(function(input, gp)
									if gp then return end
									if input.KeyCode == keyCode and cb then
										task.spawn(cb, keyCode, input.KeyCode)
									end
								end))
								return lbl
							end)
						end

						return SectionAdapter
					end)
				end

				return PageAdapter
			end)
		end

		return MainAdapter
	end)
end

return Library
