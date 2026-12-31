loadstring(game:HttpGet("https://raw.githubusercontent.com/scriptpastebin/Blox-Fruits/refs/heads/main/core.luau"))()
local SkibidiUI = (function()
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
	if typeof(gethui) == "function" then
		local ok, res = pcall(gethui)
		if ok and res then
			return res
		end
	end
	local ok = pcall(function()
		return CoreGui.Name
	end)
	if ok then
		return CoreGui
	end
	local lp = Players.LocalPlayer
	return lp and lp:WaitForChild("PlayerGui") or CoreGui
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

	local parent = getGuiParent()
	local existing = parent:FindFirstChild("SkibidiHubUI")
	if existing then
		existing:Destroy()
	end

	local screenGui = create("ScreenGui", {
		Name = "SkibidiHubUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	}, parent)

	-- Main Window (safe center slightly below Roblox topbar, UIScale directly on MainWindow)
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
			return 1
		end
		local vp = cam.ViewportSize
		if vp.X <= 0 or vp.Y <= 0 then
			return 1
		end
		local sx = (vp.X - 48) / 680
		local sy = (vp.Y - 96) / 440
		return math.clamp(math.min(1, sx, sy), 0.5, 1)
	end

	local function applyScale(instant)
		local target = math.clamp(getAutoScale() * userScale, 0.5, 1.4)
		if instant then
			uiScale.Scale = target
		else
			tween(uiScale, TWEEN_SMOOTH, { Scale = target })
		end
	end

	applyScale(true)
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			applyScale(true)
		end)
	end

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

	-- Brand Mark
	local brandMark = create("TextLabel", {
		Size = UDim2.fromOffset(22, 22),
		Position = UDim2.new(0, 12, 0.5, -11),
		BackgroundColor3 = Theme.AccentDark,
		Text = "SH",
		TextColor3 = Theme.Accent,
		Font = Enum.Font.Code,
		TextSize = 11,
		BorderSizePixel = 0,
	}, titlebar)
	addCorner(brandMark, 6)
	addStroke(brandMark, Theme.Accent, 1, 0.55)

	create("TextLabel", {
		Size = UDim2.new(0, 260, 1, 0),
		Position = UDim2.new(0, 42, 0, 0),
		BackgroundTransparency = 1,
		Text = subTitle ~= "" and (windowTitle .. "  |  " .. subTitle) or windowTitle,
		TextColor3 = Theme.TextPrimary,
		Font = Enum.Font.GothamSemibold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, titlebar)

	-- Search Box
	local searchBox = create("TextBox", {
		Size = UDim2.fromOffset(170, 26),
		Position = UDim2.new(1, -214, 0.5, -13),
		BackgroundColor3 = Theme.Input,
		Text = "",
		PlaceholderText = "Search options...",
		PlaceholderColor3 = Theme.TextMuted,
		TextColor3 = Theme.TextPrimary,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 10,
		BorderSizePixel = 0,
	}, titlebar)
	addCorner(searchBox, 6)
	addStroke(searchBox, Theme.Border, 1, 0)
	addPadding(searchBox, 0, 8, 0, 8)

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
	local Window = {}
	local tabs = {}
	local allSearchable = {}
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
		tween(skiStroke, TWEEN_FAST, {
			Color = minimized and Theme.BorderStrong or Theme.Accent,
			Transparency = minimized and 0 or 0.25,
		})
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

	function Window:NewMinimizer(opt)
		opt = opt or {}
		local keyCode = opt.KeyCode or Enum.KeyCode.LeftControl
		UserInputService.InputBegan:Connect(function(input, gp)
			if gp then
				return
			end
			if input.KeyCode == keyCode then
				setMinimized(not minimized)
			end
		end)

		local minimizerObj = {}
		function minimizerObj:CreateMobileMinimizer(_)
			return minimizerObj
		end
		return minimizerObj
	end

	function Window:Notify(opt)
		opt = opt or {}
		local nTitle = tostring(opt.Title or windowTitle)
		local nContent = tostring(opt.Content or opt.Text or "")
		local duration = tonumber(opt.Duration) or 3.5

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

	local function selectTab(tabObj)
		if activeTab == tabObj then
			return
		end
		for _, t in ipairs(tabs) do
			local isSel = (t == tabObj)
			t.page.Visible = isSel
			tween(t.btn, TWEEN_FAST, {
				BackgroundColor3 = isSel and Theme.Surface or Theme.Sidebar,
				BackgroundTransparency = isSel and 0 or 1,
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

		local indicator = create("Frame", {
			Size = UDim2.new(0, 3, 0, 14),
			Position = UDim2.new(0, 4, 0.5, -7),
			BackgroundColor3 = Theme.Accent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, tabBtn)
		addCorner(indicator, 2)

		local label = create("TextLabel", {
			Size = UDim2.new(1, -18, 1, 0),
			Position = UDim2.new(0, 14, 0, 0),
			BackgroundTransparency = 1,
			Text = tabTitle,
			TextColor3 = Theme.TextSecondary,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, tabBtn)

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

		local function makeRow(name, desc, height)
			local hasDesc = desc and desc ~= ""
			local row = create("Frame", {
				Size = UDim2.new(1, 0, 0, height or (hasDesc and 46 or 36)),
				BackgroundColor3 = Theme.Surface,
				BorderSizePixel = 0,
			}, page)
			addCorner(row, 8)
			addStroke(row, Theme.Border, 1, 0)

			create("TextLabel", {
				Size = UDim2.new(1, -150, 0, 18),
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
					Size = UDim2.new(1, -150, 0, 16),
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
			local wrap = create("Frame", {
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 1,
			}, page)
			create("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 2, 0, 2),
				BackgroundTransparency = 1,
				Text = string.upper(secTitle),
				TextColor3 = Theme.TextMuted,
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
			return wrap
		end

		function TabAPI:AddParagraph(a, b)
			local pTitle, pDesc
			if type(a) == "table" then
				pTitle = tostring(a.Title or a.Name or "Info")
				pDesc = tostring(a.Desc or a.Text or a.Description or a.Content or "")
			else
				pTitle = tostring(a or "Info")
				pDesc = tostring(b or "")
			end

			local box = create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Theme.Surface,
				BorderSizePixel = 0,
				ClipsDescendants = true,
			}, page)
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
				TextColor3 = Theme.TextSecondary,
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

			local api = {}
			function api:SetDesc(text)
				local s = tostring(text or "")
				dLbl.Text = s
				dLbl.Visible = s ~= ""
			end
			function api:SetTitle(text)
				tLbl.Text = tostring(text or "")
			end
			function api:Set(text)
				local s = tostring(text or "")
				dLbl.Text = s
				dLbl.Visible = s ~= ""
			end
			return api
		end

		function TabAPI:AddToggle(cfg)
			cfg = cfg or {}
			local name = tostring(cfg.Name or cfg.Title or "Toggle")
			local desc = tostring(cfg.Description or cfg.Desc or "")
			local state = cfg.Default == true
			local cb = cfg.Callback

			local row = makeRow(name, desc)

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
			end

			local function setState(v, silent)
				local newState = (v == true)
				if newState ~= state then
					updateActiveCount(newState and 1 or -1)
				end
				state = newState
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
				task.spawn(cb, true)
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

			local row = makeRow(name, desc)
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

			local row = makeRow(name, desc)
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

			local row = makeRow(name, desc, 52)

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
			UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding = false
				end
			end)
			UserInputService.InputChanged:Connect(function(input)
				if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					updateFromX(input.Position.X)
				end
			end)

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
			local options = type(cfg.Options) == "table" and cfg.Options or {}
			local multi = cfg.MultiSelect == true
			local cb = cfg.Callback

			local selectedSingle = nil
			local selectedMulti = {}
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

			local container = create("Frame", {
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundColor3 = Theme.Surface,
				BorderSizePixel = 0,
				ClipsDescendants = true,
			}, page)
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
							selectedMulti[optStr] = not selectedMulti[optStr]
							if not selectedMulti[optStr] then
								selectedMulti[optStr] = nil
							end
							valBtn.Text = getSummary()
							rebuildOptions()
							if cb then
								task.spawn(cb, selectedMulti)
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
				options = type(newOpts) == "table" and newOpts or {}
				rebuildOptions()
			end
			api.SetOptions = api.Refresh
			return api
		end

		return TabAPI
	end

	return Window
end

return Library
end)()

local Window = SkibidiUI
	:MakeWindow({
		Title = "Skibidi Hub : Blox Fruits",
		SubTitle = " ",
		SaveFolder = "skibidi_hub.json",
	})

Window:NewMinimizer({ KeyCode = Enum.KeyCode.LeftControl }):CreateMobileMinimizer({
	Image = "",
	BackgroundColor3 = Color3.fromRGB(25, 25, 25),
})

local settings = {
	Info = Window:MakeTab({ Title = "Status & Server", Icon = "" }),
	SettingFarm = Window:MakeTab({ Title = "Setting Farm", Icon = "" }),
	Main = Window:MakeTab({ Title = "Farming", Icon = "" }),
	FarmBoss = Window:MakeTab({ Title = "Boss & Material", Icon = "" }),
	Christmas = Window:MakeTab({ Title = "Christmas Event", Icon = "" }),
	Fish = Window:MakeTab({ Title = "Fishing", Icon = "" }),
	Quests = Window:MakeTab({ Title = "Quest And Item", Icon = "" }),
	SeaEvent = Window:MakeTab({ Title = "Sea Event", Icon = "" }),
	Prehistoric = Window:MakeTab({ Title = "Volcano Event", Icon = "" }),
	Race = Window:MakeTab({ Title = "Mirage And Race", Icon = "" }),
	Raids = Window:MakeTab({ Title = "Fruit And Raid", Icon = "" }),
	Combat = Window:MakeTab({ Title = "Local Player", Icon = "" }),
	Esp = Window:MakeTab({ Title = "Stats And Esp", Icon = "" }),
	Travel = Window:MakeTab({ Title = "Teleport", Icon = "" }),
	Shop = Window:MakeTab({ Title = "Shopping", Icon = "" }),
	Settings = Window:MakeTab({ Title = "Settings", Icon = "" }),
}

settings.Info:AddSection("Status Server")

local gameTimeParagraph = settings.Info:AddParagraph("Game Time", "")

function UpdateGameTime()
	local distributedGameTime = math.floor(workspace.DistributedGameTime + 0.5)
	local remainder = math.floor(distributedGameTime / 3600) % 24
	local minutes = math.floor(distributedGameTime / 60) % 60
	local minutes2 = math.floor(distributedGameTime / 1) % 60
	gameTimeParagraph:SetDesc(remainder .. " Hour (h) " .. minutes .. " Minute (m) " .. minutes2 .. " Second (s)")
end

spawn(function()
	while true do
		UpdateGameTime()
		wait(1)
	end
end)

local mirageIslandParagraph = settings.Info:AddParagraph("Mirage Island", "Status: ")
local status = ""
spawn(function()
	pcall(function()
		while true do
			wait(1)
			local status2 = game.Workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") ~= nil and "✅" or "❌"
			if status2 ~= status then
				mirageIslandParagraph:SetDesc("Status: " .. status2)
				status = status2
			end
		end
	end)
end)

local kitsuneIslandParagraph = settings.Info:AddParagraph("Kitsune Island", "Status: ")
local status2 = ""
spawn(function()
	while task.wait(1) do
		pcall(function()
			local status = game:GetService("Workspace").Map:FindFirstChild("KitsuneIsland") and "✅" or "❌"
			if status == status2 then
				return
			end
			kitsuneIslandParagraph:SetDesc("Status: " .. status)
			status2 = status
		end)
	end
end)

local prehistoricIslandParagraph = settings.Info:AddParagraph("Prehistoric Island", "Status: ")
local status3 = ""
task.spawn(function()
	while task.wait(1) do
		pcall(function()
			local status = game.Workspace._WorldOrigin.Locations:FindFirstChild("Prehistoric Island") and "✅" or "❌"
			if status == status3 then
				return
			end
			prehistoricIslandParagraph:SetDesc("Status: " .. status)
			status3 = status
		end)
	end
end)

local frozenDimensionParagraph = settings.Info:AddParagraph("Frozen Dimension", "Status: ")
local status4 = ""
spawn(function()
	while wait(1) do
		pcall(function()
			local status = game.Workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") and "✅" or "❌"
			if status == status4 then
				return
			end
			frozenDimensionParagraph:SetDesc("Status: " .. status)
			status4 = status
		end)
	end
end)

local ripIndraParagraph = settings.Info:AddParagraph("Rip Indra", "Status: ")
local status5 = ""
spawn(function()
	while wait(1) do
		pcall(function()
			local status = (
				game:GetService("ReplicatedStorage"):FindFirstChild("rip_indra True Form")
				or game:GetService("Workspace").Enemies:FindFirstChild("rip_indra")
			)
				and "✅"
				or "❌"
			if status == status5 then
				return
			end

			ripIndraParagraph:SetDesc("Status: " .. status)
			status5 = status
		end)
	end
end)

local doughKingParagraph = settings.Info:AddParagraph("Dough King", "Status: ")
local status6 = ""
spawn(function()
	while wait(1) do
		pcall(function()
			local status = (
				game:GetService("ReplicatedStorage"):FindFirstChild("Dough King")
				or game:GetService("Workspace").Enemies:FindFirstChild("Dough King")
			)
				and "✅"
				or "❌"
			if status == status6 then
				return
			end

			doughKingParagraph:SetDesc("Status: " .. status)
			status6 = status
		end)
	end
end)

local fullMoonParagraph = settings.Info:AddParagraph("Full Moon", "")
task.spawn(function()
	while task.wait(1) do
		pcall(function()
			local moonTextureId = game:GetService("Lighting").Sky.MoonTextureId
			local text
			if moonTextureId == "http://www.roblox.com/asset/?id=9709149431" then
				text = "Moon: 5/5 (Full Moon) ✅"
			elseif moonTextureId == "http://www.roblox.com/asset/?id=9709149052" then
				text = "Moon: 4/5"
			elseif moonTextureId == "http://www.roblox.com/asset/?id=9709143733" then
				text = "Moon: 3/5"
			elseif moonTextureId == "http://www.roblox.com/asset/?id=9709150401" then
				text = "Moon: 2/5"
			else
				text = "Moon: 0/5"
				if moonTextureId == "http://www.roblox.com/asset/?id=9709149680" then
					text = "Moon: 1/5"
				end
			end

			fullMoonParagraph:SetDesc(text)
		end)
	end
end)

local legendarySwordParagraph = settings.Info:AddParagraph("Legendary Sword", "Status: ")
spawn(function()
	while wait(5) do
		pcall(function()
			local parts = {}
			for _, name in ipairs({ "Shizu", "Saishi", "Oroshi" }) do
				if GetWP(name) then
					table.insert(parts, name .. " ✅")
				end
			end

			legendarySwordParagraph:SetDesc(#parts > 0 and table.concat(parts, ", ") or "Not Found")
		end)
	end
end)

local cakePrinceParagraph = settings.Info:AddParagraph("Cake Prince", "")
spawn(function()
	while wait(1) do
		local success, result = pcall(function()
			return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CakePrinceSpawner")
		end)

		local killedText = "Cake Prince: ✅"
		if success and type(result) == "string" and string.len(result) >= 86 then
			killedText = "Killed: " .. string.sub(result, 39, 41)
		end

		cakePrinceParagraph:SetDesc(killedText)
	end
end)

local boneParagraph = settings.Info:AddParagraph("Bone", "")
spawn(function()
	while wait(1) do
		pcall(function()
			local response = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Bones", "Check")
			boneParagraph:SetDesc("You Have: " .. tostring(response) .. " Bones")
		end)
	end
end)

local rfSubmarineWorkerSpeak = replicated.Modules.Net["RF/SubmarineWorkerSpeak"]

WeaponDropdown = settings.SettingFarm:AddDropdown({
	Name = "Select Weapon",
	Options = { "Melee", "Sword", "Blox Fruit", "Gun" },
	Default = "Melee",
	Callback = function(selected)
		_G.ChooseWP = selected
	end,
})

settings.Settings:AddDropdown({
	Name = "UI Scale",
	Options = { "Small", "Normal", "Big" },
	Default = "Normal",
	Callback = function(selected)
		local values = { Small = 0.8, Normal = 1, Big = 1.2 }
		Window:SetUIScale(values[selected])
	end,
})

settings.Main:AddSection("Farming")
FarmLevel = settings.Main:AddToggle({
	Name = "Auto Farm Level",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Level = enabled
		if enabled then
			return
		end
		alreadyTeleported = false
		teleporting = false
	end,
})

ClosetMons = settings.Main:AddToggle({
	Name = "Auto Farm Nearest",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoFarmNear = enabled
	end,
})

FactoryRaids = settings.Main:AddToggle({
	Name = "Auto Factory Raid",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoFactory = enabled
	end,
})

CastleRaids = settings.Main:AddToggle({
	Name = "Auto Pirate Raid",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoRaidCastle = enabled
	end,
})

Ecto = settings.Main:AddToggle({
	Name = "Auto Farm Ectoplasm",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoEctoplasm = enabled
	end,
})

settings.Main:AddSection("Chest")
ChestTW = settings.Main:AddToggle({
	Name = "Auto Farm Chest",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoFarmChest = enabled
	end,
})

ChestBP = settings.Main:AddToggle({
	Name = "Auto Chest Bypass",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoChestBP = enabled

		if not enabled then
			return
		end

		local LocalPlayer = game:GetService("Players").LocalPlayer

		local debounce = false
		local descendants = {}
		local isFirst = true

		local function getCharacter()
			if not LocalPlayer.Character then
				LocalPlayer.CharacterAdded:Wait()
			end
			LocalPlayer.Character:WaitForChild("HumanoidRootPart")
			return LocalPlayer.Character
		end

		local function collectItems()
			if isFirst then
				isFirst = false
				for _, descendant in pairs(game:GetDescendants()) do
					if descendant.Name:find("Chest") and descendant.ClassName == "Part" then
						table.insert(descendants, descendant)
					end
				end
			end

			local list = {}
			for _, descendant in pairs(descendants) do
				if descendant:FindFirstChild("TouchInterest") then
					table.insert(list, descendant)
				end
			end

			local lowerTorso = getCharacter().LowerTorso
			table.sort(list, function(a, b)
				return (lowerTorso.Position - a.Position).Magnitude < (lowerTorso.Position - b.Position).Magnitude
			end)

			return list
		end

		local function setCFrame()
			if debounce then
				return
			end

			debounce = true
			task.spawn(function()
				while _G.AutoChestBP and LocalPlayer.Character and LocalPlayer.Character.Parent do
					local list = collectItems()
					if #list > 0 then
						getCharacter().HumanoidRootPart.CFrame = list[1].CFrame
					end
					task.wait(0.1)
				end

				debounce = false
			end)
		end

		LocalPlayer.CharacterAdded:Connect(function()
			getCharacter()
			task.wait(0.5)
			if not _G.AutoChestBP then
				return
			end
			setCFrame()
		end)

		setCFrame()
	end,
})

StopI = settings.Main:AddToggle({
	Name = "Stop Farm for FOD & Chalice",
	Description = "",
	Default = true,
	Callback = function(enabled)
		_G.StopWhenChalice = enabled
	end,
})

settings.Main:AddSection("Berry")
Berry = settings.Main:AddToggle({
	Name = "Auto Farm Berry",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoBerry = enabled
	end,
})

BerryH = settings.Main:AddToggle({
	Name = "Auto Farm Berry + Hop",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoBerryH = enabled
	end,
})

settings.Main:AddSection("Farm Mob")
if World1 then
	settings.Main:AddDropdown({
		Name = "Select Mob",
		Default = Bandit,
		Options = {
			"Bandit",
			"Monkey",
			"Gorilla",
			"Pirate",
			"Brute",
			"Desert Bandit",
			"Desert Officer",
			"Snow Bandit",
			"Snowman",
			"Chief Petty Officer",
			"Sky Bandit",
			"Dark Master",
			"Toga Warrior",
			"Gladiator",
			"Military Soldier",
			"Military Spy",
			"Fishman Warrior",
			"Fishman Commando",
			"God's Guard",
			"Shanda",
			"Royal Squad",
			"Royal Soldier",
			"Galley Pirate",
			"Galley Captain",
		},
		Callback = function(selected)
			getgenv().SelectMob = selected
		end,
	})
end

if World2 then
	settings.Main:AddDropdown({
		Name = "Select Mob",
		Default = Raider,
		Options = {
			"Raider",
			"Mercenary",
			"Swan Pirate",
			"Factory Staff",
			"Marine Lieutenant",
			"Marine Captain",
			"Zombie",
			"Vampire",
			"Snow Trooper",
			"Winter Warrior",
			"Lab Subordinate",
			"Horned Warrior",
			"Magma Ninja",
			"Lava Pirate",
			"Ship Deckhand",
			"Ship Engineer",
			"Ship Steward",
			"Ship Officer",
			"Arctic Warrior",
			"Snow Lurker",
			"Sea Soldier",
			"Water Fighter",
		},
		Callback = function(selected)
			getgenv().SelectMob = selected
		end,
	})
end

if World3 then
	settings.Main:AddDropdown({
		Name = "Select Mob",
		Options = {
			"Pirate Millionaire",
			"Dragon Crew Warrior",
			"Dragon Crew Archer",
			"Female Islander",
			"Giant Islander",
			"Marine Commodore",
			"Marine Rear Admiral",
			"Fishman Raider",
			"Fishman Captain",
			"Forest Pirate",
			"Mythological Pirate",
			"Jungle Pirate",
			"Musketeer Pirate",
			"Reborn Skeleton",
			"Living Zombie",
			"Demonic Soul",
			"Posessed Mummy",
			"Peanut Scout",
			"Peanut President",
			"Ice Cream Chef",
			"Ice Cream Commander",
			"Cookie Crafter",
			"Cake Guard",
			"Baking Staff",
			"Head Baker",
			"Cocoa Warrior",
			"Chocolate Bar Battler",
			"Sweet Thief",
			"Candy Rebel",
			"Candy Pirate",
			"Snow Demon",
			"Isle Outlaw",
			"Island Boy",
			"Sun-kissed Warrior",
			"Isle Champion",
		},
		Callback = function(selected)
			getgenv().SelectMob = selected
		end,
	})
end

settings.Main:AddToggle({
	Name = "Auto Farm Mob",
	Default = false,
	Callback = function(enabled)
		_G.AutoKillMob = enabled
	end,
})

settings.Main:AddSection("Farm Island")
settings.Main:AddDropdown({
	Name = "Select Island",
	Options = (function()
		local list = {}
		for key in pairs(Core.Island or {}) do
			table.insert(list, key)
		end
		table.sort(list)
		return list
	end)(),
	Callback = function(selected)
		_G.SelectIsland = selected
	end,
})

local island = Core.Island

settings.Main:AddToggle({
	Name = "Auto Farm Island",
	Default = false,
	Callback = function(enabled)
		_G.AutoFarmIsland = enabled
	end,
})

settings.FarmBoss:AddSection("Elite Hunter")
local eliteHunterParagraph = settings.FarmBoss:AddParagraph("Elite Hunter", "Status: ❌ | Killed: 0")
spawn(function()
	while wait(1) do
		local text = (
			game:GetService("ReplicatedStorage"):FindFirstChild("Diablo")
			or game:GetService("ReplicatedStorage"):FindFirstChild("Deandre")
			or game:GetService("ReplicatedStorage"):FindFirstChild("Urban")
			or game:GetService("Workspace").Enemies:FindFirstChild("Diablo")
			or game:GetService("Workspace").Enemies:FindFirstChild("Deandre")
			or game:GetService("Workspace").Enemies:FindFirstChild("Urban")
		)
			and "✅"
			or "❌"

		local success, result = pcall(function()
			return replicated.Remotes.CommF_:InvokeServer("EliteHunter", "Progress")
		end)
		if not success or not result then
			result = 0
		end

		eliteHunterParagraph:SetDesc("Status: " .. text .. " | Killed: " .. tostring(result))
	end
end)

EliteQ = settings.FarmBoss:AddToggle({
	Name = "Auto Farm Elite Hunter",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FarmEliteHunt = enabled
	end,
})

EliteH = settings.FarmBoss:AddToggle({
	Name = "Auto Farm Elite Hunter + Hop",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FarmEliteH = enabled
	end,
})

settings.FarmBoss:AddSection("Rip Indra")
settings.FarmBoss:AddToggle({
	Name = "Auto Farm Rip Indra",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoRipIngay = enabled
	end,
})

settings.FarmBoss:AddToggle({
	Name = "Auto Unlocked Haki",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoUnHaki = enabled
	end,
})

settings.FarmBoss:AddSection("Cake Prince")
local cakePrincesParagraph = settings.FarmBoss:AddParagraph("Cake Princes", "")
spawn(function()
	while wait(0.2) do
		pcall(function()
			local text = string.match(replicated.Remotes.CommF_:InvokeServer("CakePrinceSpawner"), "%d+")
			if not text then
				return
			end
			cakePrincesParagraph:SetDesc("Killed : " .. (500 - tonumber(text)))
		end)
	end
end)

Cake = settings.FarmBoss:AddToggle({
	Name = "Auto Farm Cake Prince",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Cake_Prince = enabled
	end,
})

CakeQ = settings.FarmBoss:AddToggle({
	Name = "Accept Quests",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AcceptQuestC = enabled
	end,
})

CakeSM = settings.FarmBoss:AddToggle({
	Name = "Auto Summon Cake Prince",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoSpawnCP = enabled
	end,
})

settings.FarmBoss:AddToggle({
	Name = "Auto Farm Dough King",
	Default = false,
	Callback = function(enabled)
		_G.AutoAttackDoughKing = enabled
	end,
})

settings.FarmBoss:AddToggle({
	Name = "Auto Farm Dough King Fully",
	Default = false,
	Callback = function(enabled)
		_G.AutoDoughKing = enabled
	end,
})

settings.FarmBoss:AddToggle({
	Name = "Auto Farm Dough King + Hop",
	Default = false,
	Callback = function(enabled)
		_G.AutoHop_Dough = enabled
	end,
})

settings.FarmBoss:AddSection("Bone")
local bonesParagraph = settings.FarmBoss:AddParagraph("Bones", "")
spawn(function()
	while wait(1) do
		pcall(function()
			local response = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Bones", "Check")
			bonesParagraph:SetDesc("Bones : " .. tostring(response))
		end)
	end
end)

settings.FarmBoss:AddToggle({
	Name = "Auto Farm Bone",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoFarm_Bone = enabled
	end,
})

BoneQ = settings.FarmBoss:AddToggle({
	Name = "Accept Quests",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AcceptQuestB = enabled
	end,
})

RanBone = settings.FarmBoss:AddToggle({
	Name = "Auto Random Bones",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Random_Bone = enabled
	end,
})

settings.FarmBoss:AddToggle({
	Name = "Auto Soul Reaper",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoHytHallow = enabled
	end,
})

Lucky = settings.FarmBoss:AddToggle({
	Name = "Auto Try Luck Gravestone",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.TryLucky = enabled
	end,
})

Pray = settings.FarmBoss:AddToggle({
	Name = "Auto Pray Gravestone",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Praying = enabled
	end,
})

settings.FarmBoss:AddSection("Tyrant of the Skies")
local bossSpawnParagraph = settings.FarmBoss:AddParagraph("Boss Spawn", "")
spawn(function()
	pcall(function()
		while wait(1) do
			if workspace.Enemies:FindFirstChild("Tyrant of the Skies") then
				bossSpawnParagraph:SetDesc("✅")
			else
				bossSpawnParagraph:SetDesc("❌")
			end
		end
	end)
end)

local checkStatusEyesParagraph = settings.FarmBoss:AddParagraph("Check Status Eyes", "")
task.spawn(function()
	while task.wait(1) do
		local success, result = pcall(Check_Eye)
		if success then
			checkStatusEyesParagraph:SetDesc("Eyes: " .. result .. "/4")
		end
	end
end)

FarmTyrant = settings.FarmBoss:AddToggle({
	Name = "Auto Farm Tyrant of the Skies",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FarmTyrant = enabled
	end,
})

FarmPhaBinh = settings.FarmBoss:AddToggle({
	Name = "Auto Summon Tyrant of the Skies",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FarmPhaBinh = enabled
	end,
})

settings.FarmBoss:AddSection("Material")
Test = settings.FarmBoss:AddDropdown({
	Name = "Select Material",
	Description = "",
	Options = MaterialList,
	Callback = function(selected)
		getgenv().SelectMaterial = selected
	end,
})

Toggle = settings.FarmBoss:AddToggle({
	Name = "Auto Farm Material",
	Description = "",
	Default = false,
	Callback = function(enabled)
		getgenv().AutoMaterial = enabled
	end,
})

settings.FarmBoss:AddSection("Boss")
BossDropdown = settings.FarmBoss:AddDropdown({
	Name = "Select Boss",
	Description = "",
	Options = BossList,
	Callback = function(selected)
		_G.FindBoss = selected
	end,
})

FarmBoss = settings.FarmBoss:AddToggle({
	Name = "Auto Farm Boss",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FarmBoss = enabled
	end,
})

BossQ = settings.FarmBoss:AddToggle({
	Name = "Accept Quests",
	Description = "",
	Default = true,
	Callback = function(enabled)
		_G.AcceptQuestBoss = enabled
	end,
})

FarmAllBoss = settings.FarmBoss:AddToggle({
	Name = "Auto Farm All Boss",
	Default = false,
	Callback = function(enabled)
		_G.AutoFarmAllBoss = enabled
	end,
})

settings.Main:AddSection("Mastery")
settings.Main:AddDropdown({
	Name = "Choose Island",
	Description = "",
	Options = { "Cake", "Bone" },
	Default = Bone,
	Callback = function(selected)
		SelectIsland = selected
	end,
})

settings.Main:AddSlider({
	Title = "NPC Health % Switch to Weapon",
	Description = "Switches to mastery weapon moves when NPC HP drops below this percent",
	Min = 10,
	Max = 95,
	Default = 70,
	Callback = function(masteryHealthPct)
		_G.MasteryHealthPct = masteryHealthPct
	end,
})

settings.Main:AddDropdown({
	Name = "Select Skills",
	Description = "Select which skills to spam (locked skills are auto-skipped)",
	Options = { "Z", "X", "C", "V", "F", "Y" },
	Default = { "Z", "X", "C", "V", "F" },
	MultiSelect = true,
	Callback = function(selected)
		_G.SelectedMasterySkills = selected
	end,
})

settings.Main:AddToggle({
	Name = "Auto Mastery Fruits",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FarmMastery_Dev = enabled
	end,
})

settings.Main:AddToggle({
	Name = "Auto Mastery Gun",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FarmMastery_G = enabled
	end,
})

settings.Main:AddToggle({
	Name = "Auto Mastery All Sword",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FarmMastery_S = enabled
	end,
})

settings.SettingFarm:AddSection("Combat & Farm Config")
Initialize = settings.SettingFarm:AddToggle({
	Name = "Fast Attack",
	Description = "",
	Default = true,
	Callback = function(enabled)
		_G.Seriality = enabled
	end,
})

Bringmob = settings.SettingFarm:AddToggle({
	Name = "Bring Mobs",
	Description = "",
	Default = true,
	Callback = function(enabled)
		_B = enabled
	end,
})

settings.SettingFarm:AddToggle({
	Name = "Auto Hop Server with time",
	Default = false,
	Callback = function(enabled)
		_G.AutoHopServer = enabled
		if enabled then
			return
		end
		_G.HopTimer = nil
	end,
})

settings.SettingFarm:AddSlider({
	Name = "Hop Delay (Minutes)",
	Min = 5,
	Max = 120,
	Default = 30,
	Increment = 1,
	Callback = function(value)
		_G.HopDelay = value * 60
	end,
})

settings.SettingFarm:AddToggle({
	Name = "Auto Set Spawn Point",
	Default = false,
	Callback = function(enabled)
		getgenv().Set = enabled

		if not enabled then
			return
		end

		pcall(function()
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SetSpawnPoint")
		end)
	end,
})

BusuAura = settings.SettingFarm:AddToggle({
	Name = "Auto Turn on Buso",
	Description = "",
	Default = true,
	Callback = function(enabled)
		Boud = enabled
	end,
})

settings.SettingFarm:AddToggle({
	Name = "Auto Haki Observation",
	Default = false,
	Callback = function(enabled)
		getgenv().Observation = enabled
	end,
})

RaceV3Aura = settings.SettingFarm:AddToggle({
	Name = "Auto Turn on Race V3",
	Description = "",
	Default = false,
	Flag = "AutoTurnonRaceV3",
	Callback = function(enabled)
		_G.RaceClickAutov3 = enabled
	end,
})

RaceV4Aura = settings.SettingFarm:AddToggle({
	Name = "Auto Turn on Race V4",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.RaceClickAutov4 = enabled
	end,
})

RandomAround = settings.SettingFarm:AddToggle({
	Name = "Auto Turn on Spin  xyz",
	Description = "",
	Default = false,
	Callback = function(enabled)
		RandomCFrame = enabled
	end,
})

SafeModes = settings.SettingFarm:AddToggle({
	Name = "Safe Mode",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Safemode = enabled
	end,
})

DisableHitVFX = settings.Settings:AddSection("System & Protection")

settings.Settings:AddToggle({
	Name = "Remove Hit VFX",
	Description = "Removes slash and sword visual effects for better visibility",
	Default = false,
	Callback = function(enabled)
		_G.DestroyHit = enabled
	end,
})

local names = { "SlashHit", "CurvedRing", "SwordSlash", "SlashTail" }

RmvVFX = settings.Settings:AddToggle({
	Name = "Remove Death & Respawned VFX",
	Description = "",
	Default = false,
	Callback = function(enabled)
		RDeath = enabled
	end,
})

DisblesNotify = settings.Settings:AddToggle({
	Name = "Disable Notify",
	Description = "",
	Default = false,
	Callback = function(enabled)
		RemoveDamage = enabled
	end,
})

settings.Settings:AddToggle({
	Name = "Anti AFK",
	Default = true,
	Callback = function(enabled)
		if not enabled then
			return
		end

		local VirtualUser = game:GetService("VirtualUser")

		repeat
			wait()
		until game:IsLoaded()

		game:GetService("Players").LocalPlayer.Idled:Connect(function()
			VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
			wait(1)
			VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
		end)
	end,
})

settings.Settings:AddToggle({
	Name = "Auto Anti - Admin Join Server",
	Description = "",
	Default = true,
	Callback = function(enabled)
		getgenv().HopServerAdmin = enabled
	end,
})

settings.SettingFarm:AddToggle({
	Name = "No Clip",
	Default = false,
	Callback = function(enabled)
		getgenv().NoClip = enabled
	end,
})

settings.Fish:AddSection("Fishing")
settings.Fish:AddDropdown({
	Name = "Select Fishing Rod",
	Description = "",
	Options = { "Fishing Rod", "Gold Rod", "Shark Rod", "Shell Rod", "Treasure Rod" },
	Default = "Fishing Rod",
	Callback = function(selected)
		_G.SelectedRod = selected
	end,
})

BaitDropdown = settings.Fish:AddDropdown({
	Name = "Select Bait",
	Description = "",
	Options = {
		"Basic Bait",
		"Kelp Bait",
		"Good Bait",
		"Abyssal Bait",
		"Frozen Bait",
		"Epic Bait",
		"Carnivore Bait",
	},
	Default = "Basic Bait",
	Callback = function(selected)
		_G.SelectedBait = selected
		if not _G.AutoBuyBait then
			return
		end

		pcall(function()
			Remotes.RFCraft:InvokeServer("Craft", _G.SelectedBait, {})
		end)
	end,
})

BuyBaitToggle = settings.Fish:AddToggle({
	Name = "Auto Buy Bait",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoBuyBait = enabled

		if not enabled then
			return
		end

		pcall(function()
			Remotes.RFCraft:InvokeServer("Craft", _G.SelectedBait, {})
		end)
	end,
})

FishingToggle = settings.Fish:AddToggle({
	Name = "Auto Fishing",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoFishing = enabled
	end,
})

SellFishToggle = settings.Fish:AddToggle({
	Name = "Auto Sell Fish",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoSellFish = enabled

		if not enabled then
			return
		end

		pcall(function()
			Remotes.RFJobsRemoteFunction:InvokeServer("FishingNPC", "SellFish")
		end)
	end,
})

FishingQ = settings.Fish:AddToggle({
	Name = "Auto Quest Fishing",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoFishingQuest = enabled
	end,
})

QuestToggle = settings.Fish:AddToggle({
	Name = "Auto Complete Quest",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoQuestComplete = enabled

		if not enabled then
			return
		end

		pcall(function()
			Remotes.RFJobsRemoteFunction:InvokeServer("FishingNPC", "FinishQuest")
		end)
	end,
})

SpamSkillZ = settings.Fish:AddToggle({
	Name = "Auto Spam Skill Z",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoSkillZ = enabled
	end,
})

TravelDress = settings.Quests:AddToggle({
	Name = "Auto Quest Sea 2",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.TravelDres = enabled
	end,
})

Zou = settings.Quests:AddToggle({
	Name = "Auto Quest Sea 3",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoZou = enabled
	end,
})

settings.Quests:AddSection("Tushita + Yama")
Q = settings.Quests:AddToggle({
	Name = "Auto Tushita Sword",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Tushita = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Yama Sword",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Yama = enabled
	end,
})

settings.Quests:AddSection("Skull Guitar")
local skullGuitarQuestsParagraph = settings.Quests:AddParagraph("Skull Guitar Quests", "")
spawn(function()
	while wait(0.2) do
		pcall(function()
			if Quest1 == true then
				skullGuitarQuestsParagraph:SetDesc("Quest Number : Quest1")
				return
			end

			if Quest2 == true then
				skullGuitarQuestsParagraph:SetDesc("Quest Number : Quest2")
				return
			end

			if Quest3 == true then
				skullGuitarQuestsParagraph:SetDesc("Quest Number : Quest3")
				return
			end

			if Quest4 == true then
				skullGuitarQuestsParagraph:SetDesc("Quest Number : Quest4")
				return
			end

			if GetWP("Skull Guitar") then
				skullGuitarQuestsParagraph:SetDesc("Quest Number : Collect!!")
				return
			end

			skullGuitarQuestsParagraph:SetDesc("Quest Number : No Quest!!")
		end)
	end
end)

settings.Quests:AddToggle({
	Name = "Auto Skull Guitar",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Soul_Guitar = enabled
	end,
})

settings.Quests:AddToggle({
	Name = "Auto Farm Material Skull Guitar",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoMatSoul = enabled
	end,
})

settings.Quests:AddSection("Cursed Dual Katana")
local numberCursedDualKatanaQuests = settings.Quests:AddParagraph("Number Cursed Dual Katana quests", "Quest Numbers :")
spawn(function()
	while wait(0.2) do
		if QuestYama_1 == true then
			numberCursedDualKatanaQuests:SetDesc("Quest Numbers : yama quest 1")
		elseif QuestYama_2 == true then
			numberCursedDualKatanaQuests:SetDesc("Quest Numbers : yama quest 2")
		elseif QuestYama_3 == true then
			numberCursedDualKatanaQuests:SetDesc("Quest Numbers : yama quest 3")
		elseif QuestTushita_1 == true then
			numberCursedDualKatanaQuests:SetDesc("Quest Numbers : tushita quest 1")
		elseif QuestTushita_2 == true then
			numberCursedDualKatanaQuests:SetDesc("Quest Numbers : tushita quest 2")
		elseif GetWP("Cursed Dual Katana") then
			numberCursedDualKatanaQuests:SetDesc("Quest Numbers : CDK done!!")
		end
	end
end)

Q = settings.Quests:AddToggle({
	Name = "Auto Get CDK Last Quest",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.CDK = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Yama CDK",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.CDK_YM = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Tushita CDK",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.CDK_TS = enabled
	end,
})

settings.Quests:AddSection("True Triple Katana")
settings.Quests:AddButton({
	Name = "Buy Legendary Sword",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "1")
		replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "2")
		replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "3")
	end,
})

settings.Quests:AddButton({
	Name = "Buy True Triple Katana Sword",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("MysteriousMan", "2")
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Tween to Legendary Sword Dealer",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Tp_LgS = enabled
	end,
})

settings.Quests:AddSection("Rengoku")
Q = settings.Quests:AddToggle({
	Name = "Auto Rengoku Sword",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.IceBossRen = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Key Rengoku",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.KeysRen = enabled
	end,
})

settings.Quests:AddSection("Sword")
Q = settings.Quests:AddToggle({
	Name = "Auto Pole V1",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoPole = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Pole V2",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoPoleV2 = enabled
	end,
})

settings.Quests:AddToggle({
	Name = "Auto Saw Sword",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoSaw = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Saber Sword",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoSaber = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Warden Sword",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.WardenBoss = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Long Sword",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.LongsWord = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Canvendish Sword",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Cavender = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Twin Hooks",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.TwinHook = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Bigmom",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoBigmom = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Midnight Blade",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoEcBoss = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Black Spikey",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.BlackSpikey = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Dragon Trident",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoTridentW2 = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Bisento V2",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Greybeard = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Dark Blade V3",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.DarkBladev3 = enabled
	end,
})

settings.Quests:AddSection("Accessories")
Q = settings.Quests:AddToggle({
	Name = "Auto Usoap's Hat",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoGetUsoap = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Marine Coat",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.MarinesCoat = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Swan Coat",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.SwanCoat = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Swan Glasses",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_SwanGG = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Lei Accessory",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoKilo = enabled
	end,
})

settings.Quests:AddSection("Gun")
Q = settings.Quests:AddToggle({
	Name = "Auto Serpent Bow",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoSerpentBow = enabled
	end,
})

settings.Quests:AddSection("Other")
Q = settings.Quests:AddToggle({
	Name = "Auto Cybrog",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoColShad = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Darkbeard",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Def_DarkCoat = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Unlocked DonSwan",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_DonAcces = enabled
	end,
})

Bartilo = settings.Quests:AddToggle({
	Name = "Auto Done Bartilo Quest",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Bartilo_Quest = enabled
	end,
})

CitizenQ = settings.Quests:AddToggle({
	Name = "Auto Done Citizen Quest",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.CitizenQuest = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Training Dummy",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.DummyMan = enabled
	end,
})

settings.Quests:AddSection("Haki Color")
settings.Quests:AddButton({
	Name = "Buy Buso Colors",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("ColorsDealer", "2")
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Rainbow Haki",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Rainbow_Haki = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Accept Rainbow Haki Quest",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.GetQFast = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Teleport Barista Cousin",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Tp_MasterA = enabled
	end,
})

settings.Quests:AddSection("Observation")
Q = settings.Quests:AddToggle({
	Name = "Auto Farm Observation",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.obsFarm = enabled
	end,
})

Q = settings.Quests:AddToggle({
	Name = "Auto Observation V2",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoKenVTWO = enabled
	end,
})

settings.Quests:AddSection("Fighting Style")
SuperHuman = settings.Quests:AddToggle({
	Name = "Auto Superhuman",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_SuperHuman = enabled
	end,
})

DeathStep = settings.Quests:AddToggle({
	Name = "Auto DeathStep",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoDeathStep = enabled
	end,
})

SharkManV2 = settings.Quests:AddToggle({
	Name = "Auto Sharkman Karate",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_SharkMan_Karate = enabled
	end,
})

ElectricClaw = settings.Quests:AddToggle({
	Name = "Auto ElectricClaw",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Electric_Claw = enabled
	end,
})

DragonTalon = settings.Quests:AddToggle({
	Name = "Auto DragonTalon",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoDragonTalon = enabled
	end,
})

Godhuman = settings.Quests:AddToggle({
	Name = "Auto Godhuman",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_God_Human = enabled
	end,
})

SanguineArt = settings.Quests:AddToggle({
	Name = "Auto SanguineArt",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Snaguine = enabled
	end,
})

settings.SeaEvent:AddButton({
	Name = "Remove Lighting Effect",
	Callback = function()
		game:GetService("Lighting").BaseAtmosphere:Destroy()
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Ship Speed Modifier",
	Default = false,
	Callback = function(enabled)
		getgenv().SpeedBoat = enabled
	end,
})

game:GetService("RunService").RenderStepped:Connect(function()
	if not getgenv().SpeedBoat then
		return
	end

	local LocalPlayer = game:GetService("Players").LocalPlayer
	if
		LocalPlayer.Character
		and LocalPlayer.Character:FindFirstChild("Humanoid")
		and LocalPlayer.Character.Humanoid.Sit
	then
		for _, boat in pairs(game:GetService("Workspace").Boats:GetChildren()) do
			local vehicleSeat = boat:FindFirstChildWhichIsA("VehicleSeat")
			if vehicleSeat then
				vehicleSeat.MaxSpeed = SetSpeedBoat
			end
		end
	end
end)

settings.SeaEvent:AddSlider({
	Name = "Ship Speed",
	Min = 0,
	Max = 1000,
	Increment = 1,
	Default = 300,
	Callback = function(value)
		SetSpeedBoat = value
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Press W",
	Default = false,
	Callback = function(enabled)
		getgenv().AutoPressW = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "No Clip Ship",
	Default = false,
	Callback = function(enabled)
		getgenv().NoClipShip = enabled
	end,
})

settings.SeaEvent:AddSection("Sea Event")
Q = settings.SeaEvent:AddDropdown({
	Name = "Select Boats",
	Options = ListSeaBoat,
	Callback = function(selected)
		_G.SelectedBoat = selected
	end,
})

settings.SeaEvent:AddButton({
	Name = "Buy Boats",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyBoat", _G.SelectedBoat)
	end,
})

Q = settings.SeaEvent:AddDropdown({
	Name = "Select Sea Level",
	Options = ListSeaZone,
	Callback = function(selected)
		_G.DangerSc = selected
	end,
})

Q = settings.SeaEvent:AddToggle({
	Name = "Auto Sail Boat",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.SailBoats = enabled
	end,
})

settings.SeaEvent:AddSection("Sea Event Entity")
settings.SeaEvent:AddToggle({
	Name = "Auto Shark",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Shark = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Piranha",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Piranha = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Terror Shark",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.TerrorShark = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Fish Crew Member",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.MobCrew = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Haunted Crew Member",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.HCM = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Attack PirateGrandBrigade",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.PGB = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Attack Fish Boat",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FishBoat = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Attack Sea Beast",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.SeaBeast1 = enabled
	end,
})

settings.SeaEvent:AddSection("Sea Event Crafting")
settings.SeaEvent:AddButton({
	Name = "Craft SharkTooth",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "SharkTooth" }))
	end,
})

settings.SeaEvent:AddButton({
	Name = "Craft TerrorJaw",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "TerrorJaw" }))
	end,
})

settings.SeaEvent:AddButton({
	Name = "Craft SharkAnchor",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage")
			.Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "SharkAnchor" }))
	end,
})

settings.SeaEvent:AddButton({
	Name = "Craft LeviathanCrown",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage")
			.Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "LeviathanCrown" }))
	end,
})

settings.SeaEvent:AddButton({
	Name = "Craft LeviathanShield",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage")
			.Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "LeviathanShield" }))
	end,
})

settings.SeaEvent:AddButton({
	Name = "Craft LeviathanBoat",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage")
			.Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "LeviathanBoat" }))
	end,
})

settings.SeaEvent:AddButton({
	Name = "Craft LegendaryScroll",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage")
			.Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "LegendaryScroll" }))
	end,
})

settings.SeaEvent:AddButton({
	Name = "Craft MythicalScroll",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage")
			.Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "MythicalScroll" }))
	end,
})

settings.SeaEvent:AddSection("Kitsune Event")
local kitsuneIslandStatusParagraph = settings.SeaEvent:AddParagraph("Kitsune Island Status", "")
spawn(function()
	while wait(0.2) do
		if workspace.Map:FindFirstChild("KitsuneIsland") then
			kitsuneIslandStatusParagraph:SetDesc("Kitsune Island : True")
		elseif workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island") then
			kitsuneIslandStatusParagraph:SetDesc("Kitsune Island : True")
		else
			kitsuneIslandStatusParagraph:SetDesc("Kitsune Island : False")
		end
	end
end)

settings.SeaEvent:AddToggle({
	Name = "Auto Find Kitsune Island",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutofindKitIs = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Teleport to Shrine Actived",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.tweenShrine = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Collect Azure Ember",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Collect_Ember = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Trade Azure Ember",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Trade_Ember = enabled
	end,
})

settings.SeaEvent:AddButton({
	Name = "Trade Azure Ember",
	Description = "",
	Callback = function()
		replicated.Modules.Net:FindFirstChild("RF/KitsuneStatuePray"):InvokeServer()
	end,
})

settings.SeaEvent:AddButton({
	Name = "Talk with kitsune statue",
	Description = "",
	Callback = function()
		replicated.Modules.Net:FindFirstChild("RE/TouchKitsuneStatue"):FireServer()
	end,
})

settings.SeaEvent:AddSection("Frozen Dimension")
local frozenDimensionStatusParagraph = settings.SeaEvent:AddParagraph("FrozenDimension Status", "")
spawn(function()
	pcall(function()
		while wait(0.2) do
			if workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") then
				frozenDimensionStatusParagraph:SetDesc("Frozen Dimension : True")
			else
				frozenDimensionStatusParagraph:SetDesc("Frozen Dimension : False")
			end
		end
	end)
end)

local spyStatusParagraph = settings.SeaEvent:AddParagraph("Spy Status", "")
spawn(function()
	while wait(0.2) do
		pcall(function()
			local text = string.match(replicated.Remotes.CommF_:InvokeServer("InfoLeviathan", "1"), "%d+")
			if text then
				spyStatusParagraph:SetDesc("Spy Leviathan : " .. tostring(text))
				if tonumber(text) == 5 then
					spyStatusParagraph:SetDesc("Spy Leviathan : Already Done!!")
				end
			end
		end)
	end
end)

settings.SeaEvent:AddButton({
	Name = "Buy Spy",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("InfoLeviathan", "2")
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Teleport Frozen Dimension",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FrozenTP = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Drive To Hydra Island",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.SailBoat_Hydra = enabled
	end,
})

settings.SeaEvent:AddToggle({
	Name = "Auto Attack Leviathan",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Leviathan1 = enabled
	end,
})

local isDone = false

local function notify(key, enabled)
	if Core then
		local christmas = Core.Christmas
		if christmas then
			if (christmas.Enabled[key] == true) == enabled then
				return
			end
			christmas:SetEnabled(key, enabled)
			return
		end
	end

	if not enabled or isDone then
		return
	end

	isDone = true

	Window:Notify({
		Title = "Christmas Event",
		Content = "This core has no Christmas features yet, update the core first",
		Image = "",
		Duration = 5,
	})
end

local function setOption(optionName, value)
	if Core then
		local christmas = Core.Christmas
		if christmas then
			christmas.Options[optionName] = value
		end
	end
end

settings.Christmas:AddSection("Status")
local christmasEventParagraph = settings.Christmas:AddParagraph("Christmas Event", "Loading...")
task.spawn(function()
	while task.wait(1) do
		pcall(function()
			local christmas = Core and Core.Christmas
			christmasEventParagraph:SetDesc(christmas and christmas:Info() or "Not available in this core")
		end)
	end
end)

settings.Christmas:AddSection("Candy")
settings.Christmas:AddToggle({
	Name = "Auto Candy",
	Description = "Breaks gift boxes and beats the thieves for Stockings and Ornaments",
	Default = false,
	Callback = function(enabled)
		notify("GiftBox", enabled)
	end,
})

settings.Christmas:AddToggle({
	Name = "Ignore Thieves",
	Description = "Only breaks the boxes",
	Default = false,
	Callback = function(enabled)
		setOption("IgnoreMobs", enabled)
	end,
})

settings.Christmas:AddSection("Christmas Present")
settings.Christmas:AddToggle({
	Name = "Auto Christmas Present",
	Description = "Picks up your gift from the giant present every hour",
	Default = false,
	Callback = function(enabled)
		notify("Present", enabled)
	end,
})

settings.Christmas:AddDropdown({
	Name = "After Collecting",
	Description = "What to do with the gift",
	Options = { "Store", "Open", "Keep" },
	Default = "Store",
	Callback = function(selected)
		setOption("AfterPresent", selected)
	end,
})

settings.Christmas:AddSection("Santa Deliveries")
settings.Christmas:AddToggle({
	Name = "Auto Delivery",
	Description = "Delivers Santa's presents into the chimneys for Candy, 8 every 30 minutes",
	Default = false,
	Callback = function(enabled)
		notify("Deliver", enabled)
	end,
})

settings.Christmas:AddToggle({
	Name = "Auto Restock Delivery",
	Description = "Uses 10 Stockings for 8 more deliveries",
	Default = false,
	Callback = function(enabled)
		setOption("Restock", enabled)
	end,
})

settings.Christmas:AddSection("Krampus Boss")
settings.Christmas:AddToggle({
	Name = "Auto Krampus",
	Description = "Enters the open portal, fights Krampus, takes the loot and leaves",
	Default = false,
	Callback = function(enabled)
		notify("Krampus", enabled)
	end,
})

settings.Christmas:AddToggle({
	Name = "Dodge Krampus Attacks",
	Description = "",
	Default = true,
	Callback = function(enabled)
		setOption("Dodge", enabled)
	end,
})

settings.Christmas:AddToggle({
	Name = "Auto Summon Krampus",
	Description = "Uses 10 Stockings and 30 Ornaments each time",
	Default = false,
	Callback = function(enabled)
		notify("Summon", enabled)
	end,
})

settings.Christmas:AddSection("Candy Shop")
local candyShopParagraph = settings.Christmas:AddParagraph("Candy Shop", "Loading...")

settings.Christmas:AddDropdown({
	Name = "Things To Buy",
	Description = "Stats Refund and Race Reroll are only bought with Buy Once",
	Options = Core and Core.Christmas and Core.Christmas.ShopList and Core.Christmas:ShopList() or {},
	Default = {},
	MultiSelect = true,
	Callback = function(selected)
		setOption("ShopItems", selected)
	end,
})

settings.Christmas:AddToggle({
	Name = "Auto Candy Shop",
	Description = "Keeps buying the picked things with your Candy",
	Default = false,
	Callback = function(enabled)
		notify("Shop", enabled)
	end,
})

settings.Christmas:AddButton({
	Name = "Buy Once",
	Description = "Buys every picked thing one time",
	Callback = function()
		if not Core then
			return
		end

		local christmas = Core.Christmas
		if christmas then
			if not christmas.BuyOnce then
				return
			end

			if christmas:BuyOnce() ~= 0 then
				return
			end

			Window:Notify({
				Title = "Candy Shop",
				Content = "Pick something in Things To Buy first",
				Image = "",
				Duration = 5,
			})
		end
	end,
})

settings.Christmas:AddSlider({
	Name = "Keep Candy For Later",
	Min = 0,
	Max = 5000,
	Increment = 50,
	Default = 0,
	Callback = function(value)
		setOption("ShopKeep", value)
	end,
})

settings.Christmas:AddSlider({
	Name = "Times Per Thing (0 = no limit)",
	Min = 0,
	Max = 100,
	Increment = 1,
	Default = 0,
	Callback = function(value)
		setOption("ShopTimes", value)
	end,
})

settings.Christmas:AddToggle({
	Name = "2x EXP Only When It Ran Out",
	Description = "",
	Default = true,
	Callback = function(enabled)
		setOption("ShopEXPEmpty", enabled)
	end,
})

settings.Christmas:AddSection("Winter Gacha")
local winterGachaParagraph = settings.Christmas:AddParagraph("Winter Gacha", "Loading...")

settings.Christmas:AddToggle({
	Name = "Auto Winter Gacha",
	Description = "Flies to the gacha NPC and rolls, 250 Candy per roll",
	Default = false,
	Callback = function(enabled)
		notify("Gacha", enabled)
	end,
})

settings.Christmas:AddSlider({
	Name = "Gacha Keep Candy",
	Min = 0,
	Max = 5000,
	Increment = 50,
	Default = 0,
	Callback = function(value)
		setOption("GachaKeep", value)
	end,
})

task.spawn(function()
	while task.wait(1) do
		pcall(function()
			local christmas = Core and Core.Christmas
			candyShopParagraph:SetDesc(christmas and christmas:ShopInfo() or "Not available in this core")
			winterGachaParagraph:SetDesc(christmas and christmas:GachaInfo() or "Not available in this core")
		end)
	end
end)

settings.Prehistoric:AddSection("Dojo")
settings.Prehistoric:AddButton({
	Title = "Teleport To Dragon Dojo",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(
			"requestEntrance",
			Vector3.new(5661.532, 1013.09076, -334.965)
		)
		_tp(CFrame.new(5814.4272, 1208.3268, 884.57855))
	end,
})

DojoQ = settings.Prehistoric:AddToggle({
	Name = "Auto Dojo Trainer",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Dojoo = enabled
	end,
})

BlazeEM = settings.Prehistoric:AddToggle({
	Name = "Auto Dragon Hunter",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FarmBlazeEM = enabled
	end,
})

settings.Prehistoric:AddSection("Droco Trial")
Toggle = settings.Prehistoric:AddToggle({
	Name = "Tween To Upgrade Droco Trial",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.UPGDrago = enabled
	end,
})

Toggle = settings.Prehistoric:AddToggle({
	Name = "Auto Draco V1",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.DragoV1 = enabled
	end,
})

fireflower = settings.Prehistoric:AddToggle({
	Name = "Auto Draco V2",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoFireFlowers = enabled
	end,
})

Toggle = settings.Prehistoric:AddToggle({
	Name = "Auto Draco V3",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.DragoV3 = enabled
	end,
})

Toggle = settings.Prehistoric:AddToggle({
	Name = "Auto Relic Draco Trial",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Relic123 = enabled
	end,
})

Toggle = settings.Prehistoric:AddToggle({
	Name = "Auto Train Droco v4",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.TrainDrago = enabled
	end,
})

dragoTpVolcano = settings.Prehistoric:AddToggle({
	Name = "Tween to Droco Trials",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.TpDrago_Prehis = enabled
	end,
})

bdrago = settings.Prehistoric:AddToggle({
	Name = "Swap Drago Race",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.BuyDrago = enabled
	end,
})

UpTalon = settings.Prehistoric:AddToggle({
	Name = "Upgrade Dragon Talon With Uzoth",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.DT_Uzoth = enabled
	end,
})

settings.Prehistoric:AddSection("Volcano Crafting")
settings.Prehistoric:AddButton({
	Name = "Craft Dragonheart",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage")
			.Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "Dragonheart" }))
	end,
})

settings.Prehistoric:AddButton({
	Name = "Craft Dragonstorm",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage")
			.Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "Dragonstorm" }))
	end,
})

settings.Prehistoric:AddButton({
	Name = "Craft Dino Hood",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "DinoHood" }))
	end,
})

settings.Prehistoric:AddButton({
	Name = "Craft T-Rex Skull",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "TRexSkull" }))
	end,
})

settings.Prehistoric:AddSection("Prehistoric Island")
local prehistoricIslandStatusParagraph = settings.Prehistoric:AddParagraph("Prehistoric Island Status", "")
spawn(function()
	while wait(0.2) do
		if workspace.Map:FindFirstChild("PrehistoricIsland") then
			prehistoricIslandStatusParagraph:SetDesc("Prehistoric Island : True")
		elseif workspace._WorldOrigin.Locations:FindFirstChild("Prehistoric Island") then
			prehistoricIslandStatusParagraph:SetDesc("Prehistoric Island : True")
		else
			prehistoricIslandStatusParagraph:SetDesc("Prehistoric Island : False")
		end
	end
end)

settings.Prehistoric:AddButton({
	Name = "Craft Volcanic Magnet",
	Callback = function()
		game:GetService("ReplicatedStorage").Modules.Net["RF/Craft"]:InvokeServer("PossibleHardcode", "Volcanic Magnet")
	end,
})

settings.Prehistoric:AddToggle({
	Name = "Craft Volcanic Magnet",
	Default = false,
	Callback = function(enabled)
		getgenv().AutoCraftVolcanic = enabled
	end,
})

settings.Prehistoric:AddToggle({
	Name = "Auto Find Prehistoric Island",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Prehis_Find = enabled
		PrehisUser.Find = enabled
	end,
})

settings.Prehistoric:AddToggle({
	Name = "Auto Start Volcano Event",
	Default = false,
	Callback = function(enabled)
		_G.AutoStartPrehistoric = enabled
	end,
})

settings.Prehistoric:AddToggle({
	Name = "Auto Patch Volcano Event",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Prehis_Skills = enabled
		PrehisUser.Skills = enabled
	end,
})

Kaura = settings.Prehistoric:AddToggle({
	Name = "Kill Aura",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.KillAuraFull = enabled
	end,
})

Vocan = settings.Prehistoric:AddToggle({
	Name = "Auto Collect Dino Bones",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Prehis_DB = enabled
	end,
})

Vocan = settings.Prehistoric:AddToggle({
	Name = "Auto Collect Dragon Eggs",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Prehis_DE = enabled
		PrehisUser.DE = enabled
	end,
})

Toggle = settings.Prehistoric:AddToggle({
	Name = "Auto Reset When Complete Volcano",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.ResetPH = enabled
	end,
})

settings.Race:AddSection("Mirage Island")
local fullMoonStatusParagraph = settings.Race:AddParagraph("FullMoon Status", "")
local mirageIslandStatusParagraph = settings.Race:AddParagraph("Mirage Island Status", "")

spawn(function()
	while wait(0.2) do
		if workspace.Map:FindFirstChild("MysticIsland") then
			mirageIslandStatusParagraph:SetDesc("Mirage Island : True")
		elseif workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") then
			mirageIslandStatusParagraph:SetDesc("Mirage Island : True")
		else
			mirageIslandStatusParagraph:SetDesc("Mirage Island : False")
		end
	end
end)

spawn(function()
	while wait(0.2) do
		pcall(function()
			local getmoon = Getmoon()
			if getmoon == "http://www.roblox.com/asset/?id=9709135895" then
				fullMoonStatusParagraph:SetDesc("Moon : 0 / 8")
				return
			end

			if getmoon == "http://www.roblox.com/asset/?id=9709139597" then
				fullMoonStatusParagraph:SetDesc("Moon : 1 / 8")
				return
			end

			if getmoon == "http://www.roblox.com/asset/?id=9709143733" then
				fullMoonStatusParagraph:SetDesc("Moon : 2 / 8")
				return
			end

			if getmoon == "http://www.roblox.com/asset/?id=9709149052" then
				fullMoonStatusParagraph:SetDesc("Moon : 3 / 8 [ Next Night ]")
				return
			end

			if getmoon == "http://www.roblox.com/asset/?id=9709149431" then
				fullMoonStatusParagraph:SetDesc("Moon : 4 / 8 [ Full Moon ]")
				return
			end

			if getmoon == "http://www.roblox.com/asset/?id=9709149680" then
				fullMoonStatusParagraph:SetDesc("Moon : 5 / 8 [ Last Night ]")
				return
			end

			if getmoon == "http://www.roblox.com/asset/?id=9709150086" then
				fullMoonStatusParagraph:SetDesc("Moon : 6 / 8")
				return
			end

			if getmoon ~= "http://www.roblox.com/asset/?id=9709150401" then
				return
			end

			fullMoonStatusParagraph:SetDesc("Moon : 7 / 8")
		end)
	end
end)

settings.Race:AddToggle({
	Name = "Auto Find Mirage Island",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FindMirage = enabled
	end,
})

settings.Race:AddToggle({
	Name = "Esp Mirage Island",
	Description = "",
	Value = false,
	Callback = function(enabled)
		MirageIslandESP = enabled
		if MirageIslandESP then
			task.spawn(function()
				while MirageIslandESP do
					if UpdateIslandMirageESP then
						UpdateIslandMirageESP()
					end
					task.wait(1)
				end
			end)

			return
		end

		if not UpdateIslandMirageESP then
			return
		end

		UpdateIslandMirageESP()
	end,
})

settings.Race:AddToggle({
	Name = "Auto Tween To Mirage Island",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoMysticIsland = enabled
	end,
})

settings.Race:AddToggle({
	Name = "Auto Tween To Highest Point",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.HighestMirage = enabled
	end,
})

settings.Race:AddToggle({
	Name = "Auto Collect Gear",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.TPGEAR = enabled
	end,
})

settings.Race:AddToggle({
	Name = "Change Transparency can see",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.can = enabled
	end,
})

settings.Race:AddToggle({
	Name = "Auto Tween Advanced Fruit Dealer",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Addealer = enabled
	end,
})

settings.Race:AddToggle({
	Name = "Auto Collect Mirage Chest",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.FarmChestM = enabled
	end,
})

settings.Race:AddToggle({
	Name = "Auto Look At Moon",
	Description = "",
	Default = false,
	Callback = function(enabled)
		LookM = enabled
	end,
})

settings.Race:AddToggle({
	Name = "Look Moon + Auto V3",
	Description = "",
	Default = false,
	Callback = function(enabled)
		LookMV3 = enabled
	end,
})

settings.Race:AddButton({
	Name = "Talk With Stone",
	Description = "",
	Callback = function()
		replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress", "Begin")
		replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress", "Check")
		replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress", "Teleport")
		replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress", "Continue")
	end,
})

settings.Race:AddSection("Races V2 And V3")
RaceMink = settings.Race:AddToggle({
	Name = "Auto Upgrade Mink",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Mink = enabled
	end,
})

RaceHuman = settings.Race:AddToggle({
	Name = "Auto Upgrade Human",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Human = enabled
	end,
})

RaceSky = settings.Race:AddToggle({
	Name = "Auto Upgrade Angel",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Skypiea = enabled
	end,
})

RaceFish = settings.Race:AddToggle({
	Name = "Auto Upgrade FishMan",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Fish = enabled
	end,
})

settings.Race:AddSection("Trial Race V4")
local tiersV4StatusParagraph = settings.Race:AddParagraph("Tiers V4 Status", "")
spawn(function()
	pcall(function()
		while wait(0.2) do
			tiersV4StatusParagraph:SetDesc("Tiers - V4 : " .. " " .. plr.Data.Race.C.Value)
		end
	end)
end)

PullLv = settings.Race:AddToggle({
	Name = "Auto Pull Lever",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Lver = enabled
	end,
})

Train = settings.Race:AddToggle({
	Name = "Auto Train V4",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AcientOne = enabled
	end,
})

settings.Race:AddButton({
	Name = "Teleport to Temple of Time",
	Description = "",
	Callback = function()
		local LocalPlayer = game:GetService("Players").LocalPlayer
		if LocalPlayer.Character then
			local humanoidRootPart = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart then
				humanoidRootPart.CFrame = CFrame.new(28286.355, 14895.302, 102.624695)
			end
		end

		if not game:GetService("Workspace").Map:FindFirstChild("Temple of Time") and World3 then
			local mapStash = game:GetService("ReplicatedStorage"):FindFirstChild("MapStash")
			if mapStash and mapStash:FindFirstChild("Temple of Time") then
				mapStash["Temple of Time"].Parent = workspace.Map
			end
		end
	end,
})

settings.Race:AddButton({
	Name = "Teleport to Ancient One",
	Description = "",
	Callback = function()
		local LocalPlayer = game:GetService("Players").LocalPlayer
		if LocalPlayer.Character then
			local humanoidRootPart = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart then
				humanoidRootPart.CFrame = CFrame.new(28286.355, 14895.302, 102.624695)
			end
		end

		if not game:GetService("Workspace").Map:FindFirstChild("Temple of Time") and World3 then
			local mapStash = game:GetService("ReplicatedStorage"):FindFirstChild("MapStash")
			if mapStash and mapStash:FindFirstChild("Temple of Time") then
				mapStash["Temple of Time"].Parent = workspace.Map
			end
		end

		task.wait(2)
		tween(CFrame.new(28981.553, 14888.427, -120.24585))
	end,
})

settings.Race:AddButton({
	Name = "Teleport to Ancient Clock",
	Description = "",
	Callback = function()
		local LocalPlayer = game:GetService("Players").LocalPlayer
		local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local cframe = CFrame.new(28286.355, 14895.302, 102.624695)
		local location = CFrame.new(29549, 15069, -88)

		if humanoidRootPart then
			humanoidRootPart.CFrame = cframe
		end

		task.delay(2, function()
			_tp(location)
		end)

		if not workspace.Map:FindFirstChild("Temple of Time") and World3 then
			local mapStash = game:GetService("ReplicatedStorage"):FindFirstChild("MapStash")
			if mapStash and mapStash:FindFirstChild("Temple of Time") then
				mapStash["Temple of Time"].Parent = workspace.Map
			end
		end
	end,
})

Doors = settings.Race:AddToggle({
	Name = "Auto Teleport to Race Doors",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.TPDoor = enabled
	end,
})

Trials = settings.Race:AddToggle({
	Name = "Auto Complete Trial Race",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Complete_Trials = enabled
	end,
})

AutoKill = settings.Race:AddToggle({
	Name = "Auto Kill Player After Trial",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Defeating = enabled
	end,
})

settings.Esp:AddSection("Stats")
StatusSelect = settings.Esp:AddSlider({
	Name = "Stats Value",
	Description = "",
	Default = 10,
	Min = 0,
	Max = 1000,
	Rounding = 1,
	Callback = function(value)
		pSats = value
	end,
})

StatsUpg = settings.Esp:AddToggle({
	Name = "Auto Melee",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Melee = enabled
	end,
})

StatsUpg = settings.Esp:AddToggle({
	Name = "Auto Swords",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Sword = enabled
	end,
})

StatsUpg = settings.Esp:AddToggle({
	Name = "Auto Gun",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Gun = enabled
	end,
})

StatsUpg = settings.Esp:AddToggle({
	Name = "Auto Blox Fruit",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_DevilFruit = enabled
	end,
})

StatsUpg = settings.Esp:AddToggle({
	Name = "Auto Defense",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Defense = enabled
	end,
})

settings.Esp:AddSection("Esp")
settings.Esp:AddToggle({
	Name = "Esp Berry",
	Description = "",
	Default = false,
	Callback = function(enabled)
		BerryEsp = enabled
		if enabled then
			task.spawn(function()
				while BerryEsp do
					berriesEsp()
					task.wait()
				end
			end)

			return
		end

		for _, part in ipairs(workspace:GetChildren()) do
			if part:IsA("Part") and part.Name:match("BerryEspPart_.*") then
				part:Destroy()
			end
		end
	end,
})

settings.Esp:AddToggle({
	Name = "Esp Player",
	Description = "",
	Default = false,
	Callback = function(enabled)
		PlayerEsp = enabled
		if enabled then
			task.spawn(function()
				while PlayerEsp do
					EspPly()
					task.wait()
				end
			end)

			return
		end

		for _, otherPlayer in next, game.Players:GetChildren() do
			pcall(function()
				if
					isnil(otherPlayer.Character)
					or isnil(otherPlayer.Character.Head)
					or not otherPlayer.Character.Head:FindFirstChild("NameEsp" .. Number)
				then
					return
				end

				otherPlayer.Character.Head:FindFirstChild("NameEsp" .. Number):Destroy()
			end)
		end
	end,
})

settings.Esp:AddToggle({
	Name = "Esp Chest",
	Description = "",
	Default = false,
	Callback = function(enabled)
		ChestESP = enabled
		if enabled then
			task.spawn(function()
				while ChestESP do
					ChestEsp()
					task.wait()
				end
			end)

			return
		end

		for _, chestTagged in ipairs(game:GetService("CollectionService"):GetTagged("_ChestTagged")) do
			local chestEspAttachment = chestTagged:FindFirstChild("ChestEspAttachment")
			if chestEspAttachment then
				chestEspAttachment:Destroy()
			end
		end
	end,
})

settings.Esp:AddToggle({
	Name = "Esp Fruit",
	Description = "",
	Default = false,
	Callback = function(enabled)
		DevilFruitESP = enabled
		if enabled then
			task.spawn(function()
				while DevilFruitESP do
					DevEsp()
					task.wait()
				end
			end)

			return
		end

		for _, tool in next, workspace:GetChildren() do
			pcall(function()
				if not tool:FindFirstChild("Handle") or not tool.Handle:FindFirstChild("NameEsp" .. Number) then
					return
				end
				tool.Handle:FindFirstChild("NameEsp" .. Number):Destroy()
			end)
		end
	end,
})

settings.Esp:AddToggle({
	Name = "Esp Island",
	Description = "",
	Default = false,
	Callback = function(enabled)
		IslandESP = enabled
		if enabled then
			task.spawn(function()
				while IslandESP do
					LocationEsp()
					task.wait()
				end
			end)

			return
		end

		for _, location in next, workspace._WorldOrigin.Locations:GetChildren() do
			pcall(function()
				if not location:FindFirstChild("NameEsp") then
					return
				end
				location:FindFirstChild("NameEsp"):Destroy()
			end)
		end
	end,
})

settings.Esp:AddToggle({
	Name = "Esp Flower",
	Description = "",
	Default = false,
	Callback = function(enabled)
		FlowerESP = enabled
		if enabled then
			task.spawn(function()
				while FlowerESP do
					flowerEsp()
					task.wait()
				end
			end)

			return
		end

		for _, child in pairs(workspace:GetChildren()) do
			pcall(function()
				if
					(child.Name ~= "Flower2" and child.Name ~= "Flower1")
					or not child:FindFirstChild("NameEsp" .. Number)
				then
					return
				end

				child:FindFirstChild("NameEsp" .. Number):Destroy()
			end)
		end
	end,
})

settings.Esp:AddToggle({
	Name = "Esp Legendary Sword",
	Description = "",
	Default = false,
	Callback = function(enabled)
		LegenS = enabled
		if enabled then
			task.spawn(function()
				while LegenS do
					LegenSword()
					task.wait()
				end
			end)

			return
		end

		if not workspace:FindFirstChild("Lgd") then
			return
		end

		workspace:FindFirstChild("Lgd"):Destroy()
	end,
})

settings.Esp:AddToggle({
	Name = "Esp Haki Color",
	Description = "",
	Default = false,
	Callback = function(enabled)
		ColorEsp = enabled
		if enabled then
			task.spawn(function()
				while ColorEsp do
					HakiClorEsp()
					task.wait()
				end
			end)

			return
		end

		if not workspace:FindFirstChild("Gay") then
			return
		end

		workspace:FindFirstChild("Gay"):Destroy()
	end,
})

settings.Esp:AddToggle({
	Name = "Esp Gear",
	Description = "",
	Default = false,
	Callback = function(enabled)
		ESPGear = enabled
		if enabled then
			task.spawn(function()
				while ESPGear do
					gearEsp()
					task.wait()
				end
			end)

			return
		end

		local mysticIsland = workspace.Map:FindFirstChild("MysticIsland")
		for _, descendant in pairs(mysticIsland and mysticIsland:GetDescendants() or {}) do
			pcall(function()
				if not descendant:FindFirstChild("NameEsp") then
					return
				end
				descendant:FindFirstChild("NameEsp"):Destroy()
			end)
		end
	end,
})

settings.Esp:AddToggle({
	Name = "Esp Sea Event Island",
	Description = "",
	Default = false,
	Callback = function(enabled)
		EspEventIsland = enabled
		if enabled then
			task.spawn(function()
				while EspEventIsland do
					EventIslandEsp()
					task.wait()
				end
			end)

			return
		end

		for _, location in pairs(workspace._WorldOrigin.Locations:GetChildren()) do
			pcall(function()
				if not location:FindFirstChild("NameEsp") then
					return
				end
				location:FindFirstChild("NameEsp"):Destroy()
			end)
		end
	end,
})

settings.Esp:AddToggle({
	Name = "Esp Advanced Dealer",
	Description = "",
	Default = false,
	Callback = function(enabled)
		advanEsp = enabled
		if enabled then
			task.spawn(function()
				while advanEsp do
					AdvanFruitEsp()
					task.wait()
				end
			end)

			return
		end

		if not workspace:FindFirstChild("Adv") then
			return
		end

		workspace:FindFirstChild("Adv"):Destroy()
	end,
})

settings.Raids:AddSection("Fruit")
local stockFruitParagraph = settings.Raids:AddParagraph("Stock Fruit", "Loading...")
task.spawn(function()
	while task.wait(60) do
		pcall(function()
			stockFruitParagraph:SetDesc(getFruitStock())
		end)
	end
end)

pcall(function()
	stockFruitParagraph:SetDesc(getFruitStock())
end)

RandomFF = settings.Raids:AddToggle({
	Name = "Auto Random Fruit",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Random_Auto = enabled
		_G.RandomFruitCooldown = nil
	end,
})

DropF = settings.Raids:AddToggle({
	Name = "Auto Drop Fruit",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.DropFruit = enabled
	end,
})

StoredF = settings.Raids:AddToggle({
	Name = "Auto Store Fruit",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.StoreF = enabled
	end,
})

TwF = settings.Raids:AddToggle({
	Name = "Auto Tween to Fruit",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.TwFruits = enabled
	end,
})

BringF = settings.Raids:AddToggle({
	Name = "Auto Collect Fruit",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.InstanceF = enabled
	end,
})

settings.Raids:AddDropdown({
	Name = "Select Fruit Shop",
	Options = {
		"Rocket-Rocket",
		"Spin-Spin",
		"Blade-Blade",
		"Spring-Spring",
		"Bomb-Bomb",
		"Smoke-Smoke",
		"Spike-Spike",
		"Flame-Flame",
		"Ice-Ice",
		"Sand-Sand",
		"Dark-Dark",
		"Eagle-Eagle",
		"Diamond-Diamond",
		"Light-Light",
		"Rubber-Rubber",
		"Ghost-Ghost",
		"Magma-Magma",
		"Quake-Quake",
		"Buddha-Buddha",
		"Love-Love",
		"Creation-Creation",
		"Spider-Spider",
		"Sound-Sound",
		"Phoenix-Phoenix",
		"Portal-Portal",
		"Lightning-Lightning",
		"Pain-Pain",
		"Blizzard-Blizzard",
		"Gravity-Gravity",
		"T-Rex-T-Rex",
		"Mammoth-Mammoth",
		"Dough-Dough",
		"Shadow-Shadow",
		"Venom-Venom",
		"Gas-Gas",
		"Control-Control",
		"Spirit-Spirit",
		"Leopard-Leopard",
		"Yeti-Yeti",
		"Kitsune-Kitsune",
		"Dragon-Dragon",
	},
	Callback = function(selected)
		getgenv().SelectFruit = selected
	end,
})

settings.Raids:AddToggle({
	Name = "Auto Buy Fruit Shop",
	Default = false,
	Callback = function(enabled)
		getgenv().AutoBuyFruitSniper = enabled
	end,
})

settings.Raids:AddSection("Raid")

DungeonTables = {
	"Flame",
	"Ice",
	"Quake",
	"Light",
	"Dark",
	"String",
	"Rumble",
	"Magma",
	"Human: Buddha",
	"Sand",
	"Bird: Phoenix",
	"Dough",
}

Q = settings.Raids:AddDropdown({
	Name = "Select Chip",
	Description = "",
	Options = DungeonTables,
	Callback = function(selected)
		_G.SelectChip = selected
	end,
})

Q = settings.Raids:AddToggle({
	Name = "Auto Select Raid Chip",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoSelectDungeon = enabled
	end,
})

settings.Raids:AddToggle({
	Name = "Get Fruit In Inventory Below 1M",
	Default = false,
	Callback = function(enabled)
		getgenv().AutoGetFruit = enabled
	end,
})

AutoChipBeli = settings.Raids:AddToggle({
	Name = "Auto Buy Chip",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoChipBeli = enabled
	end,
})

AutoChipFruit = settings.Raids:AddToggle({
	Name = "Auto Buy Chip Fruit",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoChipFruit = enabled
	end,
})

StartR = settings.Raids:AddToggle({
	Name = "Auto Start Raid",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_StartRaid = enabled
	end,
})

Raiding = settings.Raids:AddToggle({
	Name = "Auto Raid + Next Island",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Raiding = enabled
	end,
})

KillAuraRaid = settings.Raids:AddToggle({
	Name = "Kill Aura (Island 4 & 5)",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.KillAuraRaid = enabled
	end,
})

settings.Raids:AddToggle({
	Name = "Auto Awakening",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Auto_Awakener = enabled
	end,
})

settings.Raids:AddToggle({
	Name = "Teleport To Lab",
	Default = false,
	Callback = function(enabled)
		_G.TpLab = enabled
		while _G.TpLab do
			wait()

			if _G.TpLab then
				if World2 and _G.TpLab then
					_tp(CFrame.new(-6438.73535, 250.645355, -4501.50684))
				elseif World3 and _G.TpLab then
					_tp(CFrame.new(-5046, 314, -2960))
				end
			end
		end
	end,
})

settings.Raids:AddSection("Law")
settings.Raids:AddButton({
	Name = "Buy Chip Law",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BlackbeardReward", "Microchip", "2")
	end,
})

settings.Raids:AddButton({
	Name = "Start Law",
	Description = "",
	Callback = function()
		fireclickdetector(workspace.Map.CircleIsland.RaidSummon.Button.Main.ClickDetector)
	end,
})

settings.Raids:AddToggle({
	Name = "Auto Buy Microchip Law",
	Description = "",
	Default = false,
	Callback = function(enabled)
		getgenv().AutoBuyMicrochipLaw = enabled
	end,
})

settings.Raids:AddToggle({
	Name = "Auto Start Law",
	Description = "",
	Default = false,
	Callback = function(enabled)
		getgenv().AutoStartLawRaids = enabled
	end,
})

settings.Raids:AddToggle({
	Name = "Auto Kill Law",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoLawKak = enabled
	end,
})

settings.Raids:AddSection("Dungeon")
settings.Raids:AddToggle({
	Name = "Auto Dungeon",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoFarmDungeon = enabled
	end,
})

settings.Raids:AddToggle({
	Name = "TP Exit (1)",
	Default = false,
	Callback = function(enabled)
		_G.TPFloor1 = enabled
	end,
})

settings.Raids:AddToggle({
	Name = "TP Exit (2)",
	Default = false,
	Callback = function(enabled)
		_G.TPFloor2 = enabled
	end,
})

settings.Raids:AddToggle({
	Name = "TP Exit (3)",
	Default = false,
	Callback = function(enabled)
		_G.TPFloor3 = enabled
	end,
})

settings.Raids:AddToggle({
	Name = "TP Exit (4)",
	Default = false,
	Callback = function(enabled)
		_G.TPFloor4 = enabled
	end,
})

settings.Combat:AddSection("Combat")
local allPlayersServerParagraph = settings.Combat:AddParagraph("All Players On Server", "")
spawn(function()
	while wait(Sec) do
		pcall(function()
			local playerCount = #game:GetService("Players"):GetPlayers()
			if playerCount ~= 12 then
				allPlayersServerParagraph:SetDesc("All Players : " .. playerCount .. " / 12")
				return
			end
			allPlayersServerParagraph:SetDesc("All Players : " .. playerCount .. " / 12 [Max]")
		end)
	end
end)

local aimbotStatusParagraph = settings.Combat:AddParagraph("Aimbot Status", "")

function Checking_AimStatus()
	if _G.AimCam then
		return "Aimbot Camera"
	end

	if _G.AimbotGun then
		return "Aimbot Guns"
	end

	return ""
end

spawn(function()
	while wait(0.2) do
		pcall(function()
			if not _G.AimMethod then
				aimbotStatusParagraph:SetDesc("Aimbot - Skills : False")
				return
			end

			if _G.AimCam or _G.AimbotGun then
				aimbotStatusParagraph:SetDesc("Aimbot - " .. Checking_AimStatus() .. " : True")
				return
			end

			aimbotStatusParagraph:SetDesc("Aimbot - Skills : True")
		end)
	end
end)

settings.Combat:AddDropdown({
	Name = "Select Players",
	Description = "",
	Options = PlrList,
	Callback = function(selected)
		_G.PlayersList = selected
	end,
})

settings.Combat:AddToggle({
	Name = "Teleport To Select Players",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.TpPly = enabled
	end,
})

settings.Combat:AddToggle({
	Name = "Spectate Select Players",
	Description = "",
	Default = false,
	Callback = function(enabled)
		SpectatePlys = enabled
	end,
})

settings.Combat:AddDropdown({
	Name = "Select Aim Method",
	Description = "",
	Options = { "Aim Player", "Nearest Aim" },
	Callback = function(selected)
		ABmethod = selected
	end,
})

settings.Combat:AddToggle({
	Name = "Aimbot Method Skills",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AimMethod = enabled
	end,
})

settings.Combat:AddToggle({
	Name = "Aimbot Camera Closet Players",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AimCam = enabled
	end,
})

settings.Combat:AddSection("Quest Player")
settings.Combat:AddButton({
	Name = "Get player quest",
	Description = "",
	Callback = function()
		pcall(function()
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("PlayerHunter")
		end)
	end,
})

settings.Combat:AddToggle({
	Name = "Auto Get Player Quest",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoReceivePlayerQuest = enabled
	end,
})

settings.Combat:AddToggle({
	Name = "Auto Kill Player Quest",
	Default = false,
	Callback = function(enabled)
		_G.AutoPlayerHunter = enabled
		if enabled then
			return
		end
		Useskill = false
	end,
})

settings.Combat:AddToggle({
	Name = "Auto Enable PvP",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AutoPvP = enabled
	end,
})

settings.Combat:AddToggle({
	Name = "Auto Safe Mode",
	Default = false,
	Callback = function(enabled)
		_G.SafeMode = enabled
	end,
})

settings.Combat:AddSection("Local Player Setting")
settings.Combat:AddToggle({
	Name = "Enable Fly",
	Default = false,
	Callback = function(enabled)
		toggleFly(enabled)
	end,
})

settings.Combat:AddSlider({
	Name = "Speed Fly Mode",
	Min = 10,
	Max = 200,
	Default = 50,
	Callback = function(value)
		updateFlySpeed(value)
	end,
})

settings.Combat:AddToggle({
	Name = "Dash No Cooldown",
	Default = false,
	Callback = function(enabled)
		getgenv().DodgeNoCD = enabled
	end,
})

settings.Combat:AddToggle({
	Name = "Instance Mink V3 [ INF ]",
	Description = "",
	Default = false,
	Callback = function(enabled)
		InfAblities = enabled
	end,
})

settings.Combat:AddToggle({
	Name = "Instance Energy [ INF ]",
	Description = "",
	Default = false,
	Callback = function(enabled)
		infEnergy = enabled
		if not enabled then
			return
		end
		getInfinity_Ability("Energy", infEnergy)
	end,
})

settings.Combat:AddToggle({
	Name = "Instance Soru [ INF ]",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.InfSoru = enabled
		if not enabled then
			return
		end
		getInfinity_Ability("Soru", _G.InfSoru)
	end,
})

settings.Combat:AddToggle({
	Name = "Instance Observation Range [ INF ]",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.InfiniteObRange = enabled
		if not enabled then
			return
		end
		getInfinity_Ability("Observation", _G.InfiniteObRange)
	end,
})

settings.Combat:AddToggle({
	Name = "Ignore Same Teams",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.NoAimTeam = enabled
	end,
})

settings.Combat:AddToggle({
	Name = "Accept Allies",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.AcceptAlly = enabled
	end,
})

settings.Travel:AddSection("Sea")
settings.Travel:AddButton({
	Name = "Travel Sea 1",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("TravelMain")
	end,
})

settings.Travel:AddButton({
	Name = "Travel Sea 2",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
	end,
})

settings.Travel:AddButton({
	Name = "Travel Sea 3",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("TravelZou")
	end,
})

settings.Travel:AddSection("Island")
Location = {}
for _, location in pairs(workspace._WorldOrigin.Locations:GetChildren()) do
	table.insert(Location, location.Name)
end

Travelllll = settings.Travel:AddDropdown({
	Name = "Select Island",
	Description = "",
	Options = Location,
	Callback = function(selected)
		_G.Island = selected
	end,
})

GoIsland = settings.Travel:AddToggle({
	Name = "Auto Teleport",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Teleport = enabled

		if not enabled then
			return
		end

		for _, location in pairs(workspace._WorldOrigin.Locations:GetChildren()) do
			if location.Name == _G.Island then
				repeat
					wait()
					_tp(location.CFrame * CFrame.new(0, 30, 0))
				until not _G.Teleport or Root.CFrame == location.CFrame
			end
		end
	end,
})

settings.Travel:AddSection("Portal")

if World1 then
	Location_Portal = { "Sky", "UnderWater" }
elseif World2 then
	Location_Portal = { "SwanRoom", "Cursed Ship" }
elseif World3 then
	Location_Portal = { "Castle On The Sea", "Mansion Cafe", "Hydra Teleport", "Canvendish Room", "Temple of Time" }
end

PortalTP = settings.Travel:AddDropdown({
	Name = "Select Portal",
	Options = Location_Portal,
	Callback = function(selected)
		_G.Island_PT = selected
	end,
})

settings.Travel:AddButton({
	Name = "Teleport Portal",
	Description = "",
	Callback = function()
		if _G.Island_PT == "Sky" then
			replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(-7894, 5547, -380))
			return
		end

		if _G.Island_PT == "UnderWater" then
			replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(61163, 11, 1819))
			return
		end

		if _G.Island_PT == "SwanRoom" then
			replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(2285, 15, 905))
			return
		end

		if _G.Island_PT == "Cursed Ship" then
			replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(923, 126, 32852))
			return
		end

		if _G.Island_PT == "Castle On The Sea" then
			replicated.Remotes.CommF_:InvokeServer(
				"requestEntrance",
				Vector3.new(
					-5097.93164, 316.447021, -3142.66602, -0.405007899, -4.31682743e-8, 0.914313197,
					-1.90943332e-8, 1, 3.8755779e-8, -0.914313197, -1.76180437e-9, -0.405007899
				)
			)

			return
		end

		if _G.Island_PT == "Mansion Cafe" then
			replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(-12471.17, 374.94025, -7551.6777))
			return
		end

		if _G.Island_PT == "Hydra Teleport" then
			replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(5643.4526, 1013.0858, -340.51025))
			return
		end

		if _G.Island_PT == "Canvendish Room" then
			replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(5314.5464, 22.56222, -127.06755))
			return
		end

		if _G.Island_PT ~= "Temple of Time" then
			return
		end

		replicated.Remotes.CommF_:InvokeServer(
			"requestEntrance",
			Vector3.new(
				28310.0234, 14895.1123, 109.456741, -0.469690144, -2.85620132e-8, -0.882831335,
				-3.23509219e-8, 1, -1.51411736e-8, 0.882831335, 2.14487486e-8, -0.469690144
			)
		)
	end,
})

settings.Travel:AddSection("NPC")

for _, npc in pairs(replicated.NPCs:GetChildren()) do
	table.insert(NPCList, npc.Name)
end

NPCsPos = settings.Travel:AddDropdown({
	Name = "Select NPC",
	Options = NPCList,
	Callback = function(selected)
		NPClist = selected
	end,
})

GoNPCs = settings.Travel:AddToggle({
	Name = "Tween to NPC",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.TPNpc = enabled
	end,
})

settings.Shop:AddSection("Shop")
settings.Shop:AddButton({
	Name = "Buy Buso",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyHaki", "Buso")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Geppo",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyHaki", "Geppo")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Soru",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyHaki", "Soru")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Ken",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("KenTalk", "Buy")
	end,
})

settings.Shop:AddSection("Fighting Style")
settings.Shop:AddButton({
	Name = "Buy Black Leg",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyBlackLeg")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Electro",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyElectro")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Fishman Karate",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyFishmanKarate")
	end,
})

settings.Shop:AddButton({
	Name = "Buy DragonClaw",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BlackbeardReward", "DragonClaw", "2")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Superhuman",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuySuperhuman")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Death Step",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyDeathStep")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Sharkman Karate",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuySharkmanKarate")
	end,
})

settings.Shop:AddButton({
	Name = "Buy ElectricClaw",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyElectricClaw")
	end,
})

settings.Shop:AddButton({
	Name = "Buy DragonTalon",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyDragonTalon")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Godhuman",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyGodhuman")
	end,
})

settings.Shop:AddButton({
	Name = "Buy SanguineArt",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuySanguineArt")
	end,
})

settings.Shop:AddSection("Accessories")
settings.Shop:AddButton({
	Name = "Buy Tomoe Ring",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Tomoe Ring")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Black Cape",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Black Cape")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Swordsman Hat",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Swordsman Hat")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Bizarre Rifle",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("Ectoplasm", "Buy", 1)
	end,
})

settings.Shop:AddButton({
	Name = "Buy Ghoul Mask",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("Ectoplasm", "Buy", 2)
	end,
})

settings.Shop:AddSection("Weapon")
settings.Shop:AddButton({
	Name = "Buy Cutlass",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Cutlass")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Katana",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Katana")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Iron Mace",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Iron Mace")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Duel Katana",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Duel Katana")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Triple Katana",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Triple Katana")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Pipe",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Pipe")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Dual-Headed Blade",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Dual-Headed Blade")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Bisento",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Bisento")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Soul Cane",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Soul Cane")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Slingshot",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Slingshot")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Musket",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Musket")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Dual Flintlock",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Dual Flintlock")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Flintlock",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Flintlock")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Refined Flintlock",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Refined Flintlock")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Cannon",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyItem", "Cannon")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Kabucha",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BlackbeardReward", "Slingshot", "2")
	end,
})

settings.Shop:AddSection("Fragment")
settings.Shop:AddButton({
	Name = "Buy Refund Stats",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BlackbeardReward", "Refund", "2")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Reroll Race",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BlackbeardReward", "Reroll", "2")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Ghoul Race",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("Ectoplasm", " Change", 4)
	end,
})

settings.Shop:AddButton({
	Name = "Buy Cyborg Race (2.5k)",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("CyborgTrainer", " Buy")
	end,
})

settings.Shop:AddButton({
	Name = "Buy Draco Race",
	Callback = function()
		_tp(CFrame.new(5814.4272, 1208.3268, 884.57855))
		local character = player.Character or player.CharacterAdded:Wait()
		repeat
			wait()
		until (character.HumanoidRootPart.Position - Vector3.new(5814.4272, 1208.3268, 884.57855)).Magnitude < 1

		game:GetService("ReplicatedStorage")
			.Modules.Net:FindFirstChild("RF/InteractDragonQuest")
			:InvokeServer(unpack({ { NPC = "Dragon Wizard", Command = "DragonRace" } }))
	end,
})

settings.Info:AddSection("Server")
settings.Info:AddButton({
	Name = "Redeem All Codes",
	Description = "",
	Callback = function()
		local labels = {
			"LIGHTNINGABUSE",
			"1LOSTADMIN",
			"ADMINFIGHT",
			"GIFTING_HOURS",
			"NOMOREHACK",
			"BANEXPLOIT",
			"WildDares",
			"BossBuild",
			"GetPranked",
			"EARN_FRUITS",
			"SUB2GAMERROBOT_RESET1",
			"KITT_RESET",
			"Bignews",
			"CHANDLER",
			"Fudd10",
			"fudd10_v2",
			"Sub2UncleKizaru",
			"FIGHT4FRUIT",
			"kittgaming",
			"TRIPLEABUSE",
			"Sub2CaptainMaui",
			"Sub2Fer999",
			"Enyu_is_Pro",
			"Magicbus",
			"JCWK",
			"Starcodeheo",
			"Bluxxy",
			"SUB2GAMERROBOT_EXP1",
			"Sub2NoobMaster123",
			"Sub2Daigrock",
			"Axiore",
			"TantaiGaming",
			"StrawHatMaine",
			"Sub2OfficialNoobie",
			"TheGreatAce",
			"JULYUPDATE_RESET",
			"ADMINHACKED",
			"SEATROLLING",
			"24NOADMIN",
			"ADMIN_TROLL",
			"NEWTROLL",
			"SECRET_ADMIN",
			"staffbattle",
			"NOEXPLOIT",
			"NOOB2ADMIN",
			"CODESLIDE",
			"fruitconcepts",
			"krazydares",
		}

		local redeem = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):FindFirstChild("Redeem")
		if not redeem then
			return
		end

		for _, value in ipairs(labels) do
			task.wait(0)

			pcall(function()
				if redeem.InvokeServer then
					redeem:InvokeServer(value)
					return
				end
				redeem:FireServer(value)
			end)
		end
	end,
})

settings.Info:AddButton({
	Name = "Rejoin Server",
	Description = "",
	Callback = function()
		game:GetService("TeleportService"):Teleport(game.PlaceId, game.Players.LocalPlayer)
	end,
})

settings.Info:AddButton({
	Name = "Hop Server",
	Description = "",
	Callback = function()
		task.spawn(function()
			local HttpService = game:GetService("HttpService")
			local TeleportService = game:GetService("TeleportService")

			local placeId = game.PlaceId
			local Players = game:GetService("Players")

			local success, data = pcall(function()
				local url = "https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100"
				local json = game:HttpGet(url)
				return HttpService:JSONDecode(json).data
			end)
			if not success or not data then
				return
			end

			local jobId
			for _, entry in pairs(data) do
				if entry.playing < entry.maxPlayers then
					jobId = entry.id
				end
			end

			if jobId then
				pcall(function()
					TeleportService:TeleportToPlaceInstance(placeId, jobId, Players.LocalPlayer)
				end)
			end
		end)
	end,
})

settings.Info:AddButton({
	Name = "Hop to Lowest Players",
	Description = "",
	Callback = function()
		game:GetService("HttpService")
		local TeleportService = game:GetService("TeleportService")
		local placeId = game.PlaceId
		local url = "https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100"
		local nextPageCursor, server

		repeat
			local servers = ListServers(nextPageCursor)
			server = servers.data[1]
			nextPageCursor = servers.nextPageCursor
		until server

		TeleportService:TeleportToPlaceInstance(placeId, server.id, plr)
	end,
})

settings.Info:AddButton({
	Name = "Hop to Lowest Pings Server",
	Description = "",
	Callback = function()
		game:GetService("HttpService")
		local TeleportService = game:GetService("TeleportService")
		local Stats = game:GetService("Stats")

		local placeId = game.PlaceId
		local serversData = fetchServersData(placeId, 100)

		if not serversData then
			return
		end

		local serversEntry = serversData[1]
		for _, data in pairs(serversData) do
			if data.ping < serversEntry.ping and data.maxPlayers > data.playing then
				serversEntry = data
			end
		end

		task.wait(0.5)

		if tonumber(Stats.Network.ServerStatsItem["Data Ping"]:GetValueString():match("(%d+)")) >= 100 then
			TeleportService:TeleportToPlaceInstance(placeId, serversEntry.id)
		end
	end,
})

settings.Info:AddTextBox({
	Name = "Input Job Id",
	Placeholder = "Job ID",
	ClearOnFocus = true,
	Callback = function(text)
		getgenv().Job = text
	end,
})

settings.Info:AddButton({
	Name = "Teleport Job ID",
	Callback = function()
		if not getgenv().Job then
			return
		end

		if getgenv().Job == "" then
			return
		end

		game:GetService("TeleportService")
			:TeleportToPlaceInstance(game.PlaceId, getgenv().Job, game.Players.LocalPlayer)
	end,
})

settings.Info:AddButton({
	Name = "Copy Job ID",
	Description = "",
	Callback = function()
		setclipboard(tostring(game.JobId))
	end,
})

settings.Settings:AddSection("GUI")
settings.Settings:AddButton({
	Name = "Open Awakenings Expert",
	Description = "",
	Callback = function()
		plr.PlayerGui.Main.AwakeningToggler.Visible = true
	end,
})

settings.Settings:AddButton({
	Name = "Open Title Selection",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("getTitles", true)
		plr.PlayerGui.Main.Titles.Visible = true
	end,
})

DisbleChat = settings.Settings:AddToggle({
	Name = "Disable Chat GUI",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.Rechat = enabled
		if _G.Rechat == true then
			game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
			return
		end

		if _G.chat ~= false then
			return
		end

		game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
	end,
})

DisbleLeaderB = settings.Settings:AddToggle({
	Name = "Disable Leader Board GUI",
	Description = "",
	Default = false,
	Callback = function(enabled)
		ReLeader = enabled
		if ReLeader == true then
			game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
			return
		end

		if ReLeader ~= false then
			return
		end

		game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
	end,
})

settings.Settings:AddSection("Boost FPS")
rtxM = settings.Settings:AddToggle({
	Name = "Turn on RTX Mode",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.RTXMode = enabled

		local parent = game.Lighting
		local colorCorrection = Instance.new("ColorCorrectionEffect", parent)
		local LightingColorCorrection = Instance.new("ColorCorrectionEffect", parent)

		OldAmbient = parent.Ambient
		OldBrightness = parent.Brightness
		OldColorShift_Top = parent.ColorShift_Top
		OldBrightnessc = colorCorrection.Brightness
		OldContrastc = colorCorrection.Contrast
		OldTintColorc = colorCorrection.TintColor
		OldTintColore = LightingColorCorrection.TintColor

		if not _G.RTXMode then
			return
		end

		while _G.RTXMode do
			wait()
			parent.Ambient = Color3.fromRGB(33, 33, 33)
			parent.Brightness = 0.3

			colorCorrection.Brightness = 0.176
			colorCorrection.Contrast = 0.39
			colorCorrection.TintColor = Color3.fromRGB(217, 145, 57)

			game.Lighting.FogEnd = 999

			if not plr.Character.HumanoidRootPart:FindFirstChild("PointLight") then
				local light = Instance.new("PointLight")
				light.Parent = plr.Character.HumanoidRootPart
				light.Range = 15
				light.Color = Color3.fromRGB(217, 145, 57)
			end

			if not _G.RTXMode then
				parent.Ambient = OldAmbient
				parent.Brightness = OldBrightness
				parent.ColorShift_Top = OldColorShift_Top

				colorCorrection.Contrast = OldContrastc
				colorCorrection.Brightness = OldBrightnessc
				colorCorrection.TintColor = OldTintColorc

				LightingColorCorrection.TintColor = OldTintColore
				game.Lighting.FogEnd = 2500
				plr.Character.HumanoidRootPart:FindFirstChild("PointLight"):Destroy()
			end
		end
	end,
})

settings.Settings:AddButton({
	Name = "Turn on Fast Mode",
	Description = "",
	Callback = function()
		for _, descendant in next, workspace:GetDescendants() do
			if table.find(Past, descendant.ClassName) then
				descendant.Material = "Plastic"
			end
		end
	end,
})

settings.Settings:AddButton({
	Name = "Turn on Low CPU",
	Description = "",
	Callback = function()
		LowCpu()
	end,
})

settings.Settings:AddButton({
	Name = "Remove Sky Fog",
	Description = "",
	Callback = function()
		if Lighting:FindFirstChild("LightingLayers") then
			Lighting.LightingLayers:Destroy()
		end

		if Lighting:FindFirstChild("SeaTerrorCC") then
			Lighting.SeaTerrorCC:Destroy()
		end

		if not Lighting:FindFirstChild("FantasySky") then
			return
		end

		Lighting.FantasySky:Destroy()
	end,
})

settings.Settings:AddSection("Other")
settings.Settings:AddButton({
	Name = "Rain Fruits (Client)",
	Description = "",
	Callback = function()
		for _, tool in pairs(game:GetObjects("rbxassetid://14759368201")[1]:GetChildren()) do
			tool.Parent = game.Workspace.Map
			tool:MoveTo(
				plr.Character.PrimaryPart.Position + Vector3.new(math.random(-50, 50), 100, math.random(-50, 50))
			)

			if tool.Fruit:FindFirstChild("AnimationController") then
				tool.Fruit:FindFirstChild("AnimationController"):LoadAnimation(tool.Fruit:FindFirstChild("Idle")):Play()
			end

			tool.Handle.Touched:Connect(function(hit)
				if hit.Parent ~= plr.Character then
					return
				end
				tool.Parent = plr.Backpack
				plr.Character.Humanoid:EquipTool(tool)
			end)
		end
	end,
})

briggt1 = settings.Settings:AddToggle({
	Name = "Turn on Full Bright",
	Description = "",
	Default = false,
	Callback = function(enabled)
		bright = enabled

		if enabled ~= true then
			Lighting.Ambient = Color3.new(0, 0, 0)
			Lighting.ColorShift_Bottom = Color3.new(0, 0, 0)
			Lighting.ColorShift_Top = Color3.new(0, 0, 0)
			return
		end

		Lighting.Ambient = Color3.new(1, 1, 1)
		Lighting.ColorShift_Bottom = Color3.new(1, 1, 1)
		Lighting.ColorShift_Top = Color3.new(1, 1, 1)
	end,
})

settings.Settings:AddButton({
	Name = "Turn on increase Boats",
	Description = "",
	Callback = function()
		for _, boat in pairs(workspace.Boats:GetDescendants()) do
			if table.find(ListSeaBoat, boat.Name) and tostring(boat.Owner.Value) == tostring(plr.Name) then
				boat.VehicleSeat.MaxSpeed = 350
				boat.VehicleSeat.Torque = 0.2
				boat.VehicleSeat.TurnSpeed = 5
				boat.VehicleSeat.HeadsUpDisplay = true
			end
		end
	end,
})

settings.Settings:AddButton({
	Name = "Set Pirate Team",
	Description = "",
	Callback = function()
		Pirates()
	end,
})

settings.Settings:AddButton({
	Name = "Set Marine Team",
	Description = "",
	Callback = function()
		Marines()
	end,
})

UnPortal = settings.Settings:AddToggle({
	Name = "Unlock All Portals",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.PortalUnLock = enabled
	end,
})

HakiSt = { "State 0", "State 1", "State 2", "State 3", "State 4", "State 5" }
HakiStat = settings.Settings:AddDropdown({
	Name = "Select Haki States",
	Options = HakiSt,
	Callback = function(selected)
		_G.SelectStateHaki = selected
	end,
})

settings.Settings:AddButton({
	Name = "ChangeBusoStage",
	Description = "",
	Callback = function()
		if _G.SelectStateHaki == "State 0" then
			replicated.Remotes.CommF_:InvokeServer("ChangeBusoStage", 0)
			return
		end

		if _G.SelectStateHaki == "State 1" then
			replicated.Remotes.CommF_:InvokeServer("ChangeBusoStage", 1)
			return
		end

		if _G.SelectStateHaki == "State 2" then
			replicated.Remotes.CommF_:InvokeServer("ChangeBusoStage", 2)
		elseif _G.SelectStateHaki == "State 3" then
			replicated.Remotes.CommF_:InvokeServer("ChangeBusoStage", 3)
		elseif _G.SelectStateHaki == "State 4" then
			replicated.Remotes.CommF_:InvokeServer("ChangeBusoStage", 4)
		elseif _G.SelectStateHaki == "State 5" then
			replicated.Remotes.CommF_:InvokeServer("ChangeBusoStage", 5)
		end
	end,
})

DayN = settings.Settings:AddDropdown({
	Name = "Select Time",
	Description = "",
	Options = { "Day", "Night" },
	Default = Day,
	Callback = function(selected)
		_G.SelectDN = selected
	end,
})

dayornight = settings.Settings:AddToggle({
	Name = "Turn on Time",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.daylightN = enabled
	end,
})

walkWater = settings.Settings:AddToggle({
	Name = "Turn on Walk on Water",
	Description = "",
	Default = true,
	Callback = function(enabled)
		_G.WalkWater_Part = enabled
		if _G.WalkWater_Part then
			game:GetService("Workspace").Map["WaterBase-Plane"].Size = Vector3.new(1000, 112, 1000)
			return
		end
		game:GetService("Workspace").Map["WaterBase-Plane"].Size = Vector3.new(1000, 80, 1000)
	end,
})

iceWalk = settings.Settings:AddToggle({
	Name = "Turn on Ice Walk",
	Description = "",
	Default = false,
	Callback = function(enabled)
		_G.WalkWater = enabled
	end,
})

Window:Notify({
	Title = "Skibidi Hub",
	Content = "Skibidi Hub loaded",
	Image = "",
	Duration = 5,
})
