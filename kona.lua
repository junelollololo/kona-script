-- // Executor compatibility shims
if type(LPH_NO_VIRTUALIZE) ~= "function" then LPH_NO_VIRTUALIZE = function(f) return f end end

-- // Authentication (key-only, no server call)
getgenv()['Kona'] = getgenv()['Kona'] or {}
getgenv()['Kona']['Key'] = getgenv()['Kona']['Key'] or ""
local KonaEnv = getgenv()['Kona']
local AUTH_KEY = KonaEnv['Key'] or ''

if AUTH_KEY == '' or AUTH_KEY:sub(1,5) ~= 'KONA-' then
    game:GetService('Players').LocalPlayer:Kick('[Kona] Invalid or missing key.')
    return
end

-- // Config
shared.Kona = {
        ['settings'] = {
            ['knock check'] = true,
            ['visible check'] = true,
            ['self knock check'] = true,
            ['knife check'] = true,
        },

        ['targeting'] = {
            ['mode'] = 'Select', -- Select // Automatic
        },

        ['binds'] = {
            ['silent aim'] = 'C',
            ['cam lock'] = 'X',
            ['triggerbot'] = 'V',
            ['super jump'] = 'B',
            ['esp'] = 'Y',
            ['speed'] = 'Z',
            ['toggle ui'] = 'RightShift',
            ['panic'] = 'End',
        },

        ['silent aimbot'] = {
            ['enabled'] = true,
            ['lock method'] = 'Auto', -- Auto // Index // Namecall
            ['mode'] = 'Toggle', -- Toggle // Hold
            ['hitpart'] = 'Closest Part', -- Closest Part // Part Name
            ['use prediction'] = true,
            ['prediction'] = {
                ['x'] = 0.155,
                ['y'] = 0,
                ['z'] = 0.155,
            },
            ['resolver'] = 'None', -- None // Recalculate // MoveDirection // LookVector

            ['fov'] = {
                ['enabled'] = true,
                ['visible'] = true,
                ['mode'] = '3D', -- 3D // 2D
                ['active color'] = Color3.fromRGB(0, 17, 255),
                ['size'] = {
                    ['x'] = 10,
                    ['y'] = 10,
                    ['z'] = 10,
                },
            },

            ['distance check'] = {
                ['enabled'] = true,
                ['max distance'] = 300,
            },
        },

        ['camera aimbot'] = {
            ['enabled'] = true,
            ['mode'] = 'Toggle', -- Toggle // Hold
            ['hitpart'] = 'Closest Part', -- Closest Part // Part Name
            ['smoothing'] = {
                ['x'] = 40,
                ['y'] = 40,
                ['z'] = 40,
            },
            ['use prediction'] = true,
            ['prediction'] = {
                ['x'] = 0.155,
                ['y'] = 0,
                ['z'] = 0.155,
            },
            ['resolver'] = 'None', -- None // Recalculate // MoveDirection // LookVector

            ['fov'] = {
                ['enabled'] = true,
                ['visible'] = true,
                ['mode'] = '3D', -- 3D // 2D
                ['active color'] = Color3.fromRGB(0, 17, 255),
                ['size'] = {
                    ['x'] = 10,
                    ['y'] = 10,
                    ['z'] = 10,
                },
            },

            ['distance check'] = {
                ['enabled'] = true,
                ['max distance'] = 300,
            },

            ['sticky'] = true,
        },

        ['trigger bot'] = {
            ['enabled'] = true,
            ['mode'] = 'Hold', -- Toggle // Hold
            ['delay'] = 0.01,
            ['require target'] = false,
            ['specific weapons'] = {
                ['enabled'] = false,
                ['weapons'] = {
                    '[Double-Barrel SG]',
                    '[Revolver]',
                    '[TacticalShotgun]',
                },
            },

            ['fov'] = {
                ['enabled'] = true,
                ['visible'] = true,
                ['mode'] = '3D', -- 3D // 2D
                ['active color'] = Color3.fromRGB(0, 17, 255),
                ['size'] = {
                    ['x'] = 10,
                    ['y'] = 10,
                    ['z'] = 10,
                },
            },

            ['distance check'] = {
                ['enabled'] = true,
                ['max distance'] = 300,
            },
        },

        ['spread modifications'] = {
            ['enabled'] = true,
            ['amount'] = 1, -- 1-100
            ['specific weapons'] = {
                ['enabled'] = false,
                ['weapons'] = {
                    '[Double-Barrel SG]',
                    '[TacticalShotgun]',
                },
            },
        },

        ['target line'] = {
            ['enabled'] = true,
            ['thickness'] = 2.2,
            ['transparency'] = 0.8,
            ['vulnerable'] = Color3.fromRGB(255, 85, 127),
            ['invulnerable'] = Color3.fromRGB(150, 150, 150),
        },

        ['super jump'] = {
            ['enabled'] = false,
            ['jump power'] = 200,
        },

        ['speed modifications'] = {
            ['enabled'] = true,
            ['multiplier'] = 35,
        },

        ['hitbox expander'] = {
            ['enabled'] = false,
            ['size'] = 5,
        },

        ['spiderman'] = { -- Wall Jump
            ['enabled'] = false,
            ['jumppower'] = 50,
            ['knifejumppower'] = 60,
        },

        ['esp'] = {
            ['enabled'] = true,
            ['color'] = Color3.fromRGB(255, 255, 255),
            ['target color'] = Color3.fromRGB(255, 0, 0),
            ['use display name'] = false,
            ['name above'] = false,
        },

        ['skins'] = { -- Client-sided skin changer
            ['enabled'] = false,
            ['weapons'] = {
                ['[Double-Barrel SG]'] = "Golden Age",
                ['[Revolver]'] = "Golden Age",
                ['[TacticalShotgun]'] = "Shadow",
                ['[Knife]'] = "Golden Age Tanto",
            },
        },

        ['headless'] = {
            ['enabled'] = false,
            ['remove face accessories'] = true,
        },
    }

local cfg = shared.Kona

-- // UI
do
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local LP = Players.LocalPlayer
    local PG = LP:WaitForChild("PlayerGui")

    local COLORS = {
        bg = Color3.fromRGB(21, 21, 29),
        sidebar = Color3.fromRGB(26, 26, 36),
        content = Color3.fromRGB(28, 28, 38),
        section = Color3.fromRGB(32, 32, 44),
        accent = Color3.fromRGB(244, 119, 173),
        text = Color3.fromRGB(222, 217, 230),
        dim = Color3.fromRGB(140, 135, 155),
        toggle_on = Color3.fromRGB(244, 119, 173),
        toggle_off = Color3.fromRGB(60, 58, 72),
        tab_active = Color3.fromRGB(38, 38, 52),
        tab_inactive = Color3.fromRGB(28, 28, 38),
        input_bg = Color3.fromRGB(42, 40, 52),
        slider_bg = Color3.fromRGB(50, 48, 62),
        slider_fill = Color3.fromRGB(244, 119, 173),
    }
    local FONT = Font.fromEnum(Enum.Font.Gotham)
    local FONT_BOLD = Font.fromEnum(Enum.Font.GothamBold)
    local FONT_SEMI = Font.fromEnum(Enum.Font.GothamSemibold)

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "KonaUI"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.DisplayOrder = 999
    screenGui.Parent = PG

    local main = Instance.new("Frame")
    main.Name = "Main"
    main.Size = UDim2.new(0, 780, 0, 500)
    main.Position = UDim2.new(0.5, -390, 0.5, -250)
    main.BackgroundColor3 = COLORS.bg
    main.BorderSizePixel = 0
    main.Parent = screenGui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
    main.ClipsDescendants = true

    -- Dragging
    local dragging, dragStart, startPos
    main.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)
    main.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Sidebar
    local sidebar = Instance.new("Frame")
    sidebar.Name = "Sidebar"
    sidebar.Size = UDim2.new(0, 180, 1, 0)
    sidebar.BackgroundColor3 = COLORS.sidebar
    sidebar.BorderSizePixel = 0
    sidebar.Parent = main

    local titleFrame = Instance.new("Frame")
    titleFrame.Size = UDim2.new(1, 0, 0, 55)
    titleFrame.BackgroundTransparency = 1
    titleFrame.Parent = sidebar

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Text = "Kona"
    titleLabel.Size = UDim2.new(1, -20, 0, 25)
    titleLabel.Position = UDim2.new(0, 15, 0, 10)
    titleLabel.BackgroundTransparency = 1
    titleLabel.TextColor3 = COLORS.text
    titleLabel.FontFace = FONT_BOLD
    titleLabel.TextSize = 18
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = titleFrame

    local subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.Text = "for Roblox"
    subtitleLabel.Size = UDim2.new(1, -20, 0, 15)
    subtitleLabel.Position = UDim2.new(0, 15, 0, 33)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.TextColor3 = COLORS.dim
    subtitleLabel.FontFace = FONT
    subtitleLabel.TextSize = 11
    subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    subtitleLabel.Parent = titleFrame

    -- Sidebar sections
    local sidebarScroll = Instance.new("ScrollingFrame")
    sidebarScroll.Size = UDim2.new(1, 0, 1, -55)
    sidebarScroll.Position = UDim2.new(0, 0, 0, 55)
    sidebarScroll.BackgroundTransparency = 1
    sidebarScroll.ScrollBarThickness = 0
    sidebarScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    sidebarScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sidebarScroll.Parent = sidebar
    local sidebarLayout = Instance.new("UIListLayout", sidebarScroll)
    sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
    sidebarLayout.Padding = UDim.new(0, 2)

    -- Content area
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Size = UDim2.new(1, -180, 1, 0)
    content.Position = UDim2.new(0, 180, 0, 0)
    content.BackgroundColor3 = COLORS.content
    content.BorderSizePixel = 0
    content.Parent = main

    -- Status bar at bottom of sidebar
    local statusBar = Instance.new("Frame")
    statusBar.Size = UDim2.new(1, 0, 0, 45)
    statusBar.Position = UDim2.new(0, 0, 1, -45)
    statusBar.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
    statusBar.BorderSizePixel = 0
    statusBar.Parent = sidebar

    local subLabel = Instance.new("TextLabel")
    subLabel.Text = "Sub never expires"
    subLabel.Size = UDim2.new(1, -15, 0, 15)
    subLabel.Position = UDim2.new(0, 10, 0, 5)
    subLabel.BackgroundTransparency = 1
    subLabel.TextColor3 = Color3.fromRGB(100, 220, 100)
    subLabel.FontFace = FONT
    subLabel.TextSize = 11
    subLabel.TextXAlignment = Enum.TextXAlignment.Left
    subLabel.Parent = statusBar

    local sessionLabel = Instance.new("TextLabel")
    sessionLabel.Size = UDim2.new(1, -15, 0, 15)
    sessionLabel.Position = UDim2.new(0, 10, 0, 22)
    sessionLabel.BackgroundTransparency = 1
    sessionLabel.TextColor3 = COLORS.dim
    sessionLabel.FontFace = FONT
    sessionLabel.TextSize = 11
    sessionLabel.TextXAlignment = Enum.TextXAlignment.Left
    sessionLabel.Parent = statusBar
    local sessionStart = tick()
    task.spawn(function()
        while task.wait(1) do
            local elapsed = tick() - sessionStart
            local m = math.floor(elapsed / 60)
            local s = math.floor(elapsed % 60)
            sessionLabel.Text = string.format("Session duration: %d:%02d", m, s)
        end
    end)

    -- UI Builder helpers
    local pages = {}
    local currentPage = nil
    local sidebarButtons = {}

    local function addSectionLabel(parent, text, order)
        local lbl = Instance.new("TextLabel")
        lbl.Text = string.upper(text)
        lbl.Size = UDim2.new(1, -10, 0, 25)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = COLORS.dim
        lbl.FontFace = FONT_SEMI
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.LayoutOrder = order
        local pad = Instance.new("UIPadding", lbl)
        pad.PaddingLeft = UDim.new(0, 15)
        lbl.Parent = parent
        return lbl
    end

    local function addSidebarButton(parent, text, icon, order)
        local btn = Instance.new("TextButton")
        btn.Text = ""
        btn.Size = UDim2.new(1, -10, 0, 36)
        btn.BackgroundColor3 = COLORS.sidebar
        btn.BorderSizePixel = 0
        btn.LayoutOrder = order
        btn.AutoButtonColor = false
        btn.Parent = parent
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        local pad = Instance.new("UIPadding", btn)
        pad.PaddingLeft = UDim.new(0, 5)

        local iconLbl = Instance.new("TextLabel")
        iconLbl.Text = icon
        iconLbl.Size = UDim2.new(0, 30, 1, 0)
        iconLbl.Position = UDim2.new(0, 8, 0, 0)
        iconLbl.BackgroundTransparency = 1
        iconLbl.TextColor3 = COLORS.dim
        iconLbl.FontFace = FONT
        iconLbl.TextSize = 14
        iconLbl.Parent = btn

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Text = text
        nameLbl.Size = UDim2.new(1, -50, 1, 0)
        nameLbl.Position = UDim2.new(0, 40, 0, 0)
        nameLbl.BackgroundTransparency = 1
        nameLbl.TextColor3 = COLORS.text
        nameLbl.FontFace = FONT_SEMI
        nameLbl.TextSize = 13
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.Parent = btn

        return btn
    end

    local function showPage(name)
        if currentPage == name then return end
        for n, p in pairs(pages) do
            p.frame.Visible = (n == name)
        end
        for n, b in pairs(sidebarButtons) do
            b.BackgroundColor3 = (n == name) and COLORS.tab_active or COLORS.sidebar
        end
        currentPage = name
    end

    local function createPage(name)
        local page = Instance.new("Frame")
        page.Name = name
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.Visible = false
        page.Parent = content

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Text = name
        titleLbl.Size = UDim2.new(1, -30, 0, 40)
        titleLbl.Position = UDim2.new(0, 20, 0, 5)
        titleLbl.BackgroundTransparency = 1
        titleLbl.TextColor3 = COLORS.text
        titleLbl.FontFace = FONT_BOLD
        titleLbl.TextSize = 20
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.Parent = page

        local tabBar = Instance.new("Frame")
        tabBar.Name = "TabBar"
        tabBar.Size = UDim2.new(1, -30, 0, 30)
        tabBar.Position = UDim2.new(0, 15, 0, 42)
        tabBar.BackgroundTransparency = 1
        tabBar.Parent = page
        local tabLayout = Instance.new("UIListLayout", tabBar)
        tabLayout.FillDirection = Enum.FillDirection.Horizontal
        tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
        tabLayout.Padding = UDim.new(0, 5)

        local tabContent = Instance.new("Frame")
        tabContent.Name = "TabContent"
        tabContent.Size = UDim2.new(1, -20, 1, -80)
        tabContent.Position = UDim2.new(0, 10, 0, 76)
        tabContent.BackgroundTransparency = 1
        tabContent.ClipsDescendants = true
        tabContent.Parent = page

        pages[name] = {frame = page, tabBar = tabBar, tabContent = tabContent, tabs = {}, currentTab = nil}
        return pages[name]
    end

    local function createTab(pageName, tabName, order)
        local pg = pages[pageName]
        local tabBtn = Instance.new("TextButton")
        tabBtn.Text = tabName
        tabBtn.Size = UDim2.new(0, 0, 0, 26)
        tabBtn.AutomaticSize = Enum.AutomaticSize.X
        tabBtn.BackgroundColor3 = COLORS.tab_inactive
        tabBtn.BorderSizePixel = 0
        tabBtn.TextColor3 = COLORS.dim
        tabBtn.FontFace = FONT_SEMI
        tabBtn.TextSize = 12
        tabBtn.LayoutOrder = order or 0
        tabBtn.AutoButtonColor = false
        tabBtn.Parent = pg.tabBar
        Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 5)
        local btnPad = Instance.new("UIPadding", tabBtn)
        btnPad.PaddingLeft = UDim.new(0, 12)
        btnPad.PaddingRight = UDim.new(0, 12)

        local tabFrame = Instance.new("ScrollingFrame")
        tabFrame.Name = tabName
        tabFrame.Size = UDim2.new(1, 0, 1, 0)
        tabFrame.BackgroundTransparency = 1
        tabFrame.ScrollBarThickness = 3
        tabFrame.ScrollBarImageColor3 = COLORS.dim
        tabFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
        tabFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
        tabFrame.Visible = false
        tabFrame.Parent = pg.tabContent
        local tabLay = Instance.new("UIListLayout", tabFrame)
        tabLay.SortOrder = Enum.SortOrder.LayoutOrder
        tabLay.Padding = UDim.new(0, 8)

        pg.tabs[tabName] = {btn = tabBtn, frame = tabFrame}

        local function showTab()
            for tn, t in pairs(pg.tabs) do
                t.frame.Visible = (tn == tabName)
                t.btn.BackgroundColor3 = (tn == tabName) and COLORS.tab_active or COLORS.tab_inactive
                t.btn.TextColor3 = (tn == tabName) and COLORS.text or COLORS.dim
            end
            pg.currentTab = tabName
        end
        tabBtn.MouseButton1Click:Connect(showTab)
        return tabFrame, showTab
    end

    local function createSection(parent, title, order)
        local sec = Instance.new("Frame")
        sec.Size = UDim2.new(1, -10, 0, 0)
        sec.AutomaticSize = Enum.AutomaticSize.Y
        sec.BackgroundColor3 = COLORS.section
        sec.BorderSizePixel = 0
        sec.LayoutOrder = order or 0
        sec.Parent = parent
        Instance.new("UICorner", sec).CornerRadius = UDim.new(0, 8)
        local secPad = Instance.new("UIPadding", sec)
        secPad.PaddingTop = UDim.new(0, 10)
        secPad.PaddingBottom = UDim.new(0, 10)
        secPad.PaddingLeft = UDim.new(0, 12)
        secPad.PaddingRight = UDim.new(0, 12)
        local secLay = Instance.new("UIListLayout", sec)
        secLay.SortOrder = Enum.SortOrder.LayoutOrder
        secLay.Padding = UDim.new(0, 6)

        if title then
            local header = Instance.new("TextLabel")
            header.Text = title
            header.Size = UDim2.new(1, 0, 0, 20)
            header.BackgroundTransparency = 1
            header.TextColor3 = COLORS.dim
            header.FontFace = FONT_SEMI
            header.TextSize = 12
            header.TextXAlignment = Enum.TextXAlignment.Left
            header.LayoutOrder = 0
            header.Parent = sec
        end
        return sec
    end

    local function addToggle(parent, text, default, order, callback)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 24)
        row.BackgroundTransparency = 1
        row.LayoutOrder = order or 0
        row.Parent = parent

        local lbl = Instance.new("TextLabel")
        lbl.Text = text
        lbl.Size = UDim2.new(1, -40, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = COLORS.text
        lbl.FontFace = FONT
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local toggleBg = Instance.new("Frame")
        toggleBg.Size = UDim2.new(0, 20, 0, 20)
        toggleBg.Position = UDim2.new(1, -22, 0.5, -10)
        toggleBg.BackgroundColor3 = default and COLORS.toggle_on or COLORS.toggle_off
        toggleBg.BorderSizePixel = 0
        toggleBg.Parent = row
        Instance.new("UICorner", toggleBg).CornerRadius = UDim.new(0, 4)

        local check = Instance.new("TextLabel")
        check.Text = default and "✓" or ""
        check.Size = UDim2.new(1, 0, 1, 0)
        check.BackgroundTransparency = 1
        check.TextColor3 = Color3.new(1, 1, 1)
        check.FontFace = FONT_BOLD
        check.TextSize = 14
        check.Parent = toggleBg

        local state = default
        local btn = Instance.new("TextButton")
        btn.Text = ""
        btn.Size = UDim2.new(1, 0, 1, 0)
        btn.BackgroundTransparency = 1
        btn.Parent = row
        btn.MouseButton1Click:Connect(function()
            state = not state
            toggleBg.BackgroundColor3 = state and COLORS.toggle_on or COLORS.toggle_off
            check.Text = state and "✓" or ""
            if callback then callback(state) end
        end)
        return function() return state end
    end

    local function addSlider(parent, text, min, max, default, order, callback)
        local container = Instance.new("Frame")
        container.Size = UDim2.new(1, 0, 0, 38)
        container.BackgroundTransparency = 1
        container.LayoutOrder = order or 0
        container.Parent = parent

        local lbl = Instance.new("TextLabel")
        lbl.Text = text
        lbl.Size = UDim2.new(0.5, 0, 0, 16)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = COLORS.text
        lbl.FontFace = FONT_SEMI
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = container

        local valLbl = Instance.new("TextLabel")
        valLbl.Size = UDim2.new(0.5, 0, 0, 16)
        valLbl.Position = UDim2.new(0.5, 0, 0, 0)
        valLbl.BackgroundTransparency = 1
        valLbl.TextColor3 = COLORS.dim
        valLbl.FontFace = FONT
        valLbl.TextSize = 12
        valLbl.TextXAlignment = Enum.TextXAlignment.Right
        valLbl.Parent = container

        local track = Instance.new("Frame")
        track.Size = UDim2.new(1, 0, 0, 6)
        track.Position = UDim2.new(0, 0, 0, 24)
        track.BackgroundColor3 = COLORS.slider_bg
        track.BorderSizePixel = 0
        track.Parent = container
        Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

        local fill = Instance.new("Frame")
        fill.BackgroundColor3 = COLORS.slider_fill
        fill.BorderSizePixel = 0
        fill.Size = UDim2.new(math.clamp((default - min) / (max - min), 0, 1), 0, 1, 0)
        fill.Parent = track
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

        local value = default
        local function fmt(v)
            return (v == math.floor(v)) and tostring(math.floor(v)) or string.format("%.3f", v)
        end
        valLbl.Text = fmt(value)

        local slideDrag = false
        local sliderBtn = Instance.new("TextButton")
        sliderBtn.Text = ""
        sliderBtn.Size = UDim2.new(1, 0, 0, 16)
        sliderBtn.Position = UDim2.new(0, 0, 0, 18)
        sliderBtn.BackgroundTransparency = 1
        sliderBtn.Parent = container

        local function update(input)
            local pos = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            value = min + (max - min) * pos
            if max - min >= 10 and value == math.floor(value + 0.5) then value = math.floor(value + 0.5) end
            fill.Size = UDim2.new(pos, 0, 1, 0)
            valLbl.Text = fmt(value)
            if callback then callback(value) end
        end
        sliderBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then slideDrag = true; update(input) end
        end)
        sliderBtn.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then slideDrag = false end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if slideDrag and input.UserInputType == Enum.UserInputType.MouseMovement then update(input) end
        end)
    end

    local function addDropdown(parent, text, options, default, order, callback)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 24)
        row.BackgroundTransparency = 1
        row.LayoutOrder = order or 0
        row.Parent = parent

        local lbl = Instance.new("TextLabel")
        lbl.Text = text
        lbl.Size = UDim2.new(0.55, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = COLORS.text
        lbl.FontFace = FONT
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local dropBtn = Instance.new("TextButton")
        dropBtn.Text = default or options[1]
        dropBtn.Size = UDim2.new(0.42, 0, 0, 22)
        dropBtn.Position = UDim2.new(0.58, 0, 0, 1)
        dropBtn.BackgroundColor3 = COLORS.input_bg
        dropBtn.BorderSizePixel = 0
        dropBtn.TextColor3 = COLORS.dim
        dropBtn.FontFace = FONT
        dropBtn.TextSize = 12
        dropBtn.AutoButtonColor = false
        dropBtn.Parent = row
        Instance.new("UICorner", dropBtn).CornerRadius = UDim.new(0, 5)

        local idx = table.find(options, default) or 1
        dropBtn.MouseButton1Click:Connect(function()
            idx = idx % #options + 1
            dropBtn.Text = options[idx]
            if callback then callback(options[idx]) end
        end)
    end

    local function addKeybind(parent, text, default, order, callback)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 24)
        row.BackgroundTransparency = 1
        row.LayoutOrder = order or 0
        row.Parent = parent

        local lbl = Instance.new("TextLabel")
        lbl.Text = text
        lbl.Size = UDim2.new(1, -50, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = COLORS.dim
        lbl.FontFace = FONT
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local keyBtn = Instance.new("TextButton")
        keyBtn.Text = default
        keyBtn.Size = UDim2.new(0, 30, 0, 22)
        keyBtn.Position = UDim2.new(1, -32, 0, 1)
        keyBtn.BackgroundColor3 = COLORS.input_bg
        keyBtn.BorderSizePixel = 0
        keyBtn.TextColor3 = COLORS.text
        keyBtn.FontFace = FONT
        keyBtn.TextSize = 12
        keyBtn.AutoButtonColor = false
        keyBtn.Parent = row
        Instance.new("UICorner", keyBtn).CornerRadius = UDim.new(0, 4)

        local listening = false
        keyBtn.MouseButton1Click:Connect(function()
            listening = true
            keyBtn.Text = "..."
        end)
        UserInputService.InputBegan:Connect(function(input, gpe)
            if not listening then return end
            if input.UserInputType == Enum.UserInputType.Keyboard then
                local name = input.KeyCode.Name
                keyBtn.Text = name
                listening = false
                if callback then callback(name) end
            end
        end)
    end

    local function addLabel(parent, text, order)
        local lbl = Instance.new("TextLabel")
        lbl.Text = text
        lbl.Size = UDim2.new(1, 0, 0, 20)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = COLORS.text
        lbl.FontFace = FONT_SEMI
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.LayoutOrder = order or 0
        lbl.Parent = parent
        return lbl
    end

    -- ==================== PAGES ====================

    -- Combat
    local combat = createPage("Combat")

    -- Target Selection tab
    local tsFrame, tsShow = createTab("Combat", "Target Selection", 1)
    do
        local keySec = createSection(tsFrame, "Target Keys", 1)
        addKeybind(keySec, "Camlock", cfg['binds']['cam lock'], 1, function(v) cfg['binds']['cam lock'] = v end)
        addKeybind(keySec, "Silent Aim", cfg['binds']['silent aim'], 2, function(v) cfg['binds']['silent aim'] = v end)
        addKeybind(keySec, "Trigger Bot", cfg['binds']['triggerbot'], 3, function(v) cfg['binds']['triggerbot'] = v end)

        local filterSec = createSection(tsFrame, "Filters", 2)
        addToggle(filterSec, "Visible Check", cfg['settings']['visible check'], 1, function(v) cfg['settings']['visible check'] = v end)
        addToggle(filterSec, "Knock Check", cfg['settings']['knock check'], 2, function(v) cfg['settings']['knock check'] = v end)
        addToggle(filterSec, "Self Knock Check", cfg['settings']['self knock check'], 3, function(v) cfg['settings']['self knock check'] = v end)
        addToggle(filterSec, "Knife Check", cfg['settings']['knife check'], 4, function(v) cfg['settings']['knife check'] = v end)
        addDropdown(filterSec, "Targeting Mode", {"Select", "Automatic"}, cfg['targeting']['mode'], 5, function(v) cfg['targeting']['mode'] = v end)
    end
    tsShow()

    -- Camlock tab
    local clFrame = createTab("Combat", "Camlock", 2)
    do
        local sec = createSection(clFrame, "Camera Aimbot", 1)
        addToggle(sec, "Enabled", cfg['camera aimbot']['enabled'], 1, function(v) cfg['camera aimbot']['enabled'] = v end)
        addDropdown(sec, "Mode", {"Toggle", "Hold"}, cfg['camera aimbot']['mode'], 2, function(v) cfg['camera aimbot']['mode'] = v end)
        addDropdown(sec, "Hitpart", {"Closest Part", "Part Name"}, cfg['camera aimbot']['hitpart'], 3, function(v) cfg['camera aimbot']['hitpart'] = v end)
        addToggle(sec, "Use Prediction", cfg['camera aimbot']['use prediction'], 4, function(v) cfg['camera aimbot']['use prediction'] = v end)
        addToggle(sec, "Sticky", cfg['camera aimbot']['sticky'], 5, function(v) cfg['camera aimbot']['sticky'] = v end)

        local smoothSec = createSection(clFrame, "Smoothing", 2)
        addSlider(smoothSec, "X", 1, 100, cfg['camera aimbot']['smoothing']['x'], 1, function(v) cfg['camera aimbot']['smoothing']['x'] = v end)
        addSlider(smoothSec, "Y", 1, 100, cfg['camera aimbot']['smoothing']['y'], 2, function(v) cfg['camera aimbot']['smoothing']['y'] = v end)
        addSlider(smoothSec, "Z", 1, 100, cfg['camera aimbot']['smoothing']['z'], 3, function(v) cfg['camera aimbot']['smoothing']['z'] = v end)

        local predSec = createSection(clFrame, "Prediction", 3)
        addSlider(predSec, "X", 0, 1, cfg['camera aimbot']['prediction']['x'], 1, function(v) cfg['camera aimbot']['prediction']['x'] = v end)
        addSlider(predSec, "Y", 0, 1, cfg['camera aimbot']['prediction']['y'], 2, function(v) cfg['camera aimbot']['prediction']['y'] = v end)
        addSlider(predSec, "Z", 0, 1, cfg['camera aimbot']['prediction']['z'], 3, function(v) cfg['camera aimbot']['prediction']['z'] = v end)
        addDropdown(predSec, "Resolver", {"None", "Recalculate", "MoveDirection", "LookVector"}, cfg['camera aimbot']['resolver'], 4, function(v) cfg['camera aimbot']['resolver'] = v end)

        local fovSec = createSection(clFrame, "FOV", 4)
        addToggle(fovSec, "Enabled", cfg['camera aimbot']['fov']['enabled'], 1, function(v) cfg['camera aimbot']['fov']['enabled'] = v end)
        addToggle(fovSec, "Visible", cfg['camera aimbot']['fov']['visible'], 2, function(v) cfg['camera aimbot']['fov']['visible'] = v end)
        addDropdown(fovSec, "Mode", {"3D", "2D"}, cfg['camera aimbot']['fov']['mode'], 3, function(v) cfg['camera aimbot']['fov']['mode'] = v end)
        addSlider(fovSec, "Size", 1, 50, cfg['camera aimbot']['fov']['size']['x'], 4, function(v)
            cfg['camera aimbot']['fov']['size']['x'] = v
            cfg['camera aimbot']['fov']['size']['y'] = v
            cfg['camera aimbot']['fov']['size']['z'] = v
        end)

        local distSec = createSection(clFrame, "Distance", 5)
        addToggle(distSec, "Enabled", cfg['camera aimbot']['distance check']['enabled'], 1, function(v) cfg['camera aimbot']['distance check']['enabled'] = v end)
        addSlider(distSec, "Max Distance", 10, 1000, cfg['camera aimbot']['distance check']['max distance'], 2, function(v) cfg['camera aimbot']['distance check']['max distance'] = v end)
    end

    -- Silent Aim tab
    local saFrame = createTab("Combat", "Silent Aim", 3)
    do
        local sec = createSection(saFrame, "Silent Aimbot", 1)
        addToggle(sec, "Enabled", cfg['silent aimbot']['enabled'], 1, function(v) cfg['silent aimbot']['enabled'] = v end)
        addDropdown(sec, "Lock Method", {"Auto", "Index", "Namecall"}, cfg['silent aimbot']['lock method'], 2, function(v) cfg['silent aimbot']['lock method'] = v end)
        addDropdown(sec, "Mode", {"Toggle", "Hold"}, cfg['silent aimbot']['mode'], 3, function(v) cfg['silent aimbot']['mode'] = v end)
        addDropdown(sec, "Hitpart", {"Closest Part", "Part Name"}, cfg['silent aimbot']['hitpart'], 4, function(v) cfg['silent aimbot']['hitpart'] = v end)
        addToggle(sec, "Use Prediction", cfg['silent aimbot']['use prediction'], 5, function(v) cfg['silent aimbot']['use prediction'] = v end)
        local aimlbl = addLabel(sec, "Remote: searching...", 6)
        aimlbl.TextSize = 11
        aimlbl.TextWrapped = true
        aimlbl.TextYAlignment = Enum.TextYAlignment.Top
        aimlbl.Size = UDim2.new(1, 0, 0, 34)
        aimlbl.TextColor3 = COLORS.dim
        KonaEnv.aimStatusLabel = aimlbl

        local predSec = createSection(saFrame, "Prediction", 2)
        addSlider(predSec, "X", 0, 1, cfg['silent aimbot']['prediction']['x'], 1, function(v) cfg['silent aimbot']['prediction']['x'] = v end)
        addSlider(predSec, "Y", 0, 1, cfg['silent aimbot']['prediction']['y'], 2, function(v) cfg['silent aimbot']['prediction']['y'] = v end)
        addSlider(predSec, "Z", 0, 1, cfg['silent aimbot']['prediction']['z'], 3, function(v) cfg['silent aimbot']['prediction']['z'] = v end)
        addDropdown(predSec, "Resolver", {"None", "Recalculate", "MoveDirection", "LookVector"}, cfg['silent aimbot']['resolver'], 4, function(v) cfg['silent aimbot']['resolver'] = v end)

        local fovSec = createSection(saFrame, "FOV", 3)
        addToggle(fovSec, "Enabled", cfg['silent aimbot']['fov']['enabled'], 1, function(v) cfg['silent aimbot']['fov']['enabled'] = v end)
        addToggle(fovSec, "Visible", cfg['silent aimbot']['fov']['visible'], 2, function(v) cfg['silent aimbot']['fov']['visible'] = v end)
        addDropdown(fovSec, "Mode", {"3D", "2D"}, cfg['silent aimbot']['fov']['mode'], 3, function(v) cfg['silent aimbot']['fov']['mode'] = v end)
        addSlider(fovSec, "Size", 1, 50, cfg['silent aimbot']['fov']['size']['x'], 4, function(v)
            cfg['silent aimbot']['fov']['size']['x'] = v
            cfg['silent aimbot']['fov']['size']['y'] = v
            cfg['silent aimbot']['fov']['size']['z'] = v
        end)

        local distSec = createSection(saFrame, "Distance", 4)
        addToggle(distSec, "Enabled", cfg['silent aimbot']['distance check']['enabled'], 1, function(v) cfg['silent aimbot']['distance check']['enabled'] = v end)
        addSlider(distSec, "Max Distance", 10, 1000, cfg['silent aimbot']['distance check']['max distance'], 2, function(v) cfg['silent aimbot']['distance check']['max distance'] = v end)
    end

    -- Trigger Bot tab
    local tbFrame = createTab("Combat", "Trigger Bot", 4)
    do
        local sec = createSection(tbFrame, "Trigger Bot", 1)
        addToggle(sec, "Enabled", cfg['trigger bot']['enabled'], 1, function(v) cfg['trigger bot']['enabled'] = v end)
        addDropdown(sec, "Mode", {"Toggle", "Hold"}, cfg['trigger bot']['mode'], 2, function(v) cfg['trigger bot']['mode'] = v end)
        addSlider(sec, "Delay", 0, 1, cfg['trigger bot']['delay'], 3, function(v) cfg['trigger bot']['delay'] = v end)
        addToggle(sec, "Require Target", cfg['trigger bot']['require target'], 4, function(v) cfg['trigger bot']['require target'] = v end)

        local fovSec = createSection(tbFrame, "FOV", 2)
        addToggle(fovSec, "Enabled", cfg['trigger bot']['fov']['enabled'], 1, function(v) cfg['trigger bot']['fov']['enabled'] = v end)
        addToggle(fovSec, "Visible", cfg['trigger bot']['fov']['visible'], 2, function(v) cfg['trigger bot']['fov']['visible'] = v end)
        addDropdown(fovSec, "Mode", {"3D", "2D"}, cfg['trigger bot']['fov']['mode'], 3, function(v) cfg['trigger bot']['fov']['mode'] = v end)
        addSlider(fovSec, "Size", 1, 50, cfg['trigger bot']['fov']['size']['x'], 4, function(v)
            cfg['trigger bot']['fov']['size']['x'] = v
            cfg['trigger bot']['fov']['size']['y'] = v
            cfg['trigger bot']['fov']['size']['z'] = v
        end)

        local distSec = createSection(tbFrame, "Distance", 3)
        addToggle(distSec, "Enabled", cfg['trigger bot']['distance check']['enabled'], 1, function(v) cfg['trigger bot']['distance check']['enabled'] = v end)
        addSlider(distSec, "Max Distance", 10, 1000, cfg['trigger bot']['distance check']['max distance'], 2, function(v) cfg['trigger bot']['distance check']['max distance'] = v end)
    end

    -- Hitbox tab
    local hbFrame = createTab("Combat", "Hitbox", 5)
    do
        local sec = createSection(hbFrame, "Hitbox Expander", 1)
        addToggle(sec, "Enabled", cfg['hitbox expander']['enabled'], 1, function(v) cfg['hitbox expander']['enabled'] = v end)
        addSlider(sec, "Size", 1, 20, cfg['hitbox expander']['size'], 2, function(v) cfg['hitbox expander']['size'] = v end)
    end

    -- Visuals
    local visuals = createPage("Visuals")
    local espFrame, espShow = createTab("Visuals", "ESP", 1)
    do
        local sec = createSection(espFrame, "ESP", 1)
        addToggle(sec, "Enabled", cfg['esp']['enabled'], 1, function(v) cfg['esp']['enabled'] = v end)
        addToggle(sec, "Use Display Name", cfg['esp']['use display name'], 2, function(v) cfg['esp']['use display name'] = v end)
        addToggle(sec, "Name Above", cfg['esp']['name above'], 3, function(v) cfg['esp']['name above'] = v end)
        addKeybind(sec, "Toggle", cfg['binds']['esp'], 4, function(v) cfg['binds']['esp'] = v end)

        local lineSec = createSection(espFrame, "Target Line", 2)
        addToggle(lineSec, "Enabled", cfg['target line']['enabled'], 1, function(v) cfg['target line']['enabled'] = v end)
        addSlider(lineSec, "Thickness", 0.5, 5, cfg['target line']['thickness'], 2, function(v) cfg['target line']['thickness'] = v end)
        addSlider(lineSec, "Transparency", 0, 1, cfg['target line']['transparency'], 3, function(v) cfg['target line']['transparency'] = v end)
    end
    espShow()

    -- Player Mods
    local pmods = createPage("Player Mods")
    local movFrame, movShow = createTab("Player Mods", "Movement", 1)
    do
        local jumpSec = createSection(movFrame, "Super Jump", 1)
        addToggle(jumpSec, "Enabled", cfg['super jump']['enabled'], 1, function(v) cfg['super jump']['enabled'] = v end)
        addSlider(jumpSec, "Jump Power", 50, 500, cfg['super jump']['jump power'], 2, function(v) cfg['super jump']['jump power'] = v end)
        addKeybind(jumpSec, "Toggle", cfg['binds']['super jump'], 3, function(v) cfg['binds']['super jump'] = v end)

        local speedSec = createSection(movFrame, "Speed", 2)
        addToggle(speedSec, "Enabled", cfg['speed modifications']['enabled'], 1, function(v) cfg['speed modifications']['enabled'] = v end)
        addSlider(speedSec, "Multiplier", 10, 100, cfg['speed modifications']['multiplier'], 2, function(v) cfg['speed modifications']['multiplier'] = v end)
        addKeybind(speedSec, "Toggle", cfg['binds']['speed'], 3, function(v) cfg['binds']['speed'] = v end)

        local spiderSec = createSection(movFrame, "Spiderman", 3)
        addToggle(spiderSec, "Enabled", cfg['spiderman']['enabled'], 1, function(v) cfg['spiderman']['enabled'] = v end)
        addSlider(spiderSec, "Jump Power", 20, 150, cfg['spiderman']['jumppower'], 2, function(v) cfg['spiderman']['jumppower'] = v end)
        addSlider(spiderSec, "Knife Jump Power", 20, 150, cfg['spiderman']['knifejumppower'], 3, function(v) cfg['spiderman']['knifejumppower'] = v end)

        local headSec = createSection(movFrame, "Headless", 4)
        addToggle(headSec, "Enabled", cfg['headless']['enabled'], 1, function(v)
            cfg['headless']['enabled'] = v
            if not v and localplayer.Character then
                local head = localplayer.Character:FindFirstChild("Head")
                if head then
                    head.Transparency = 0
                    head.CanCollide = true
                    for _, desc in ipairs(head:GetDescendants()) do
                        if desc:IsA("Decal") or desc:IsA("Texture") or desc.Name == "face" then
                            desc.Transparency = 0
                        elseif desc:IsA("SpecialMesh") then
                            desc.Scale = Vector3.new(1, 1, 1)
                        end
                    end
                end
            end
        end)
        addToggle(headSec, "Remove Face Accessories", cfg['headless']['remove face accessories'], 2, function(v) cfg['headless']['remove face accessories'] = v end)
    end
    movShow()

    -- Weapon Mods
    local wmods = createPage("Weapon Mods")
    local modFrame, modShow = createTab("Weapon Mods", "Modifiers", 1)
    do
        local spreadSec = createSection(modFrame, "Spread Modifications", 1)
        addToggle(spreadSec, "Enabled", cfg['spread modifications']['enabled'], 1, function(v) cfg['spread modifications']['enabled'] = v end)
        addSlider(spreadSec, "Amount", 1, 100, cfg['spread modifications']['amount'], 2, function(v) cfg['spread modifications']['amount'] = v end)

        local skinSec = createSection(modFrame, "Skin Changer", 2)
        addToggle(skinSec, "Enabled", cfg['skins']['enabled'], 1, function(v) cfg['skins']['enabled'] = v end)

        local knifeSkinNames = {"None", "Golden Age Tanto", "GPO-Knife", "GPO-Knife Prestige", "Heaven", "Love Kukri", "Purple Dagger", "Blue Dagger", "Green Dagger", "Red Dagger", "Portal", "Emerald Butterfly", "Boy", "Girl", "Dragon", "Void", "Wild West", "Iced Out", "Reptile", "Emerald", "Ribbon"}
        local gunSkinNames = {"None", "Golden Age", "Shadow", "Diamond", "Neon", "Carbon Fiber", "Dragon", "Galaxy", "Ice", "Lava", "Toxic"}
        addDropdown(skinSec, "Knife Skin", knifeSkinNames, cfg['skins']['weapons']['[Knife]'] or "None", 2, function(v)
            cfg['skins']['weapons']['[Knife]'] = v ~= "None" and v or ""
        end)
        addDropdown(skinSec, "Revolver Skin", gunSkinNames, cfg['skins']['weapons']['[Revolver]'] or "None", 3, function(v)
            cfg['skins']['weapons']['[Revolver]'] = v ~= "None" and v or ""
        end)
        addDropdown(skinSec, "Shotgun Skin", gunSkinNames, cfg['skins']['weapons']['[Double-Barrel SG]'] or "None", 4, function(v)
            cfg['skins']['weapons']['[Double-Barrel SG]'] = v ~= "None" and v or ""
        end)
        addDropdown(skinSec, "Tac Shotgun Skin", gunSkinNames, cfg['skins']['weapons']['[TacticalShotgun]'] or "None", 5, function(v)
            cfg['skins']['weapons']['[TacticalShotgun]'] = v ~= "None" and v or ""
        end)
    end
    modShow()

    -- Settings
    local settings = createPage("Settings")
    local setFrame, setShow = createTab("Settings", "Settings", 1)
    do
        local sec = createSection(setFrame, "Keybinds", 1)
        addKeybind(sec, "Toggle UI", cfg['binds']['toggle ui'], 1, function(v) cfg['binds']['toggle ui'] = v end)
        addKeybind(sec, "Panic (Force Close)", cfg['binds']['panic'], 2, function(v) cfg['binds']['panic'] = v end)

        local infoSec = createSection(setFrame, "Info", 2)
        addLabel(infoSec, "Panic key destroys the UI and unhooks everything", 1)
    end
    setShow()

    -- Build sidebar
    addSectionLabel(sidebarScroll, "Cheats", 1)
    local combatBtn = addSidebarButton(sidebarScroll, "Combat", "⚔", 2)
    local visualsBtn = addSidebarButton(sidebarScroll, "Visuals", "👁", 3)
    local pmodsBtn = addSidebarButton(sidebarScroll, "Player Mods", "🏃", 4)
    local wmodsBtn = addSidebarButton(sidebarScroll, "Weapon Mods", "🔫", 5)
    addSectionLabel(sidebarScroll, "Settings", 6)
    local settingsBtn = addSidebarButton(sidebarScroll, "Settings", "⚙", 7)

    sidebarButtons["Combat"] = combatBtn
    sidebarButtons["Visuals"] = visualsBtn
    sidebarButtons["Player Mods"] = pmodsBtn
    sidebarButtons["Weapon Mods"] = wmodsBtn
    sidebarButtons["Settings"] = settingsBtn

    combatBtn.MouseButton1Click:Connect(function() showPage("Combat") end)
    visualsBtn.MouseButton1Click:Connect(function() showPage("Visuals") end)
    pmodsBtn.MouseButton1Click:Connect(function() showPage("Player Mods") end)
    wmodsBtn.MouseButton1Click:Connect(function() showPage("Weapon Mods") end)
    settingsBtn.MouseButton1Click:Connect(function() showPage("Settings") end)

    showPage("Combat")

    -- Toggle UI with configurable keybind
    UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        local ok, kc = pcall(function() return Enum.KeyCode[cfg['binds']['toggle ui']] end)
        if ok and input.KeyCode == kc then
            main.Visible = not main.Visible
        end
    end)
end

local players = game:GetService("Players")
local uis = game:GetService("UserInputService")
local runservice = game:GetService("RunService")
local workspace = game:GetService("Workspace")
local replicatedstorage = game:GetService("ReplicatedStorage")
local camera = workspace.CurrentCamera
local localplayer = players.LocalPlayer
local mouse = localplayer:GetMouse()

local konaKilled = false
local currenttarget = nil
local silentaimactive = false
local camlockactive = false
local triggerenabled = false
local esplabels = {}
local superjumpenabled = false
local speedenabled = false
local lastvisibletarget = nil
local lasttriggerclick = 0
local lasttargetscan = 0
local scanrate = 1 / 20
local aimframe = 0
local aimpredictioncache = {}
local aimresolvers = {}
local namecallready = false
local directready = false
local indexready = false

local haswalljumped = false
local walljumpconnection = nil

local rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.IgnoreWater = true

local knifedata = {}

local knifeskins = {
    ["Golden Age Tanto"] = {soundid = "rbxassetid://5917819099", animationid = "rbxassetid://13473404819", positionoffset = Vector3.new(0, -0.20, -1.2), rotationoffset = Vector3.new(90, 263.7, 180)},
    ["GPO-Knife"] = {soundid = "rbxassetid://4604390759", animationid = "rbxassetid://14014278925", positionoffset = Vector3.new(0.00, -0.32, -1.07), rotationoffset = Vector3.new(90, -97.4, 90)},
    ["GPO-Knife Prestige"] = {soundid = "rbxassetid://4604390759", animationid = "rbxassetid://14014278925", positionoffset = Vector3.new(0.00, -0.32, -1.07), rotationoffset = Vector3.new(90, -97.4, 90)},
    ["Heaven"] = {soundid = "rbxassetid://14489860007", animationid = "rbxassetid://14500266726", positionoffset = Vector3.new(-0.02, -0.82, 0.20), rotationoffset = Vector3.new(64.42, 3.79, 0.00)},
    ["Love Kukri"] = {soundid = "", animationid = "", positionoffset = Vector3.new(-0.14, 0.14, -1.62), rotationoffset = Vector3.new(-90.00, 180.00, -4.97), particle = true, textureid = "rbxassetid://12124159284"},
    ["Purple Dagger"] = {soundid = "rbxassetid://17822743153", animationid = "rbxassetid://17824999722", positionoffset = Vector3.new(-0.13, -0.24, -1.80), rotationoffset = Vector3.new(89.05, 96.63, 180.00)},
    ["Blue Dagger"] = {soundid = "rbxassetid://17822737046", animationid = "rbxassetid://17824995184", positionoffset = Vector3.new(-0.13, -0.24, -1.80), rotationoffset = Vector3.new(89.05, 96.63, 180.00)},
    ["Green Dagger"] = {soundid = "rbxassetid://17822741762", animationid = "rbxassetid://17825004320", positionoffset = Vector3.new(-0.13, -0.24, -1.07), rotationoffset = Vector3.new(89.05, 96.63, 180.00)},
    ["Red Dagger"] = {soundid = "rbxassetid://17822952417", animationid = "rbxassetid://17825008844", positionoffset = Vector3.new(-0.13, -0.24, -1.07), rotationoffset = Vector3.new(89.05, 96.63, 180.00)},
    ["Portal"] = {soundid = "rbxassetid://16058846352", animationid = "rbxassetid://16058633881", positionoffset = Vector3.new(-0.13, -0.35, -0.57), rotationoffset = Vector3.new(89.05, 96.63, 180.00)},
    ["Emerald Butterfly"] = {soundid = "rbxassetid://14931902491", animationid = "rbxassetid://14918231706", positionoffset = Vector3.new(-0.02, -0.30, -0.65), rotationoffset = Vector3.new(180.00, 90.95, 180.00)},
    ["Boy"] = {soundid = "rbxassetid://18765078331", animationid = "rbxassetid://18789158908", positionoffset = Vector3.new(-0.02, -0.09, -0.73), rotationoffset = Vector3.new(89.05, -88.11, 180.00)},
    ["Girl"] = {soundid = "rbxassetid://18765078331", animationid = "rbxassetid://18789162944", positionoffset = Vector3.new(-0.02, -0.16, -0.73), rotationoffset = Vector3.new(89.05, -88.11, 180.00)},
    ["Dragon"] = {soundid = "rbxassetid://14217789230", animationid = "rbxassetid://14217804400", positionoffset = Vector3.new(-0.02, -0.32, -0.98), rotationoffset = Vector3.new(89.05, 90.95, 180.00)},
    ["Void"] = {soundid = "rbxassetid://14756591763", animationid = "rbxassetid://14774699952", positionoffset = Vector3.new(-0.02, -0.22, -0.85), rotationoffset = Vector3.new(180.00, 90.95, 180.00)},
    ["Wild West"] = {soundid = "rbxassetid://16058689026", animationid = "rbxassetid://16058148839", positionoffset = Vector3.new(-0.02, -0.24, -1.15), rotationoffset = Vector3.new(-91.89, 90.95, 180.00)},
    ["Iced Out"] = {soundid = "rbxassetid://14924261405", animationid = "rbxassetid://18465353361", positionoffset = Vector3.new(0.02, -0.08, 0.99), rotationoffset = Vector3.new(180.00, -90.95, -180.00)},
    ["Reptile"] = {soundid = "rbxassetid://18765103349", animationid = "rbxassetid://18788955930", positionoffset = Vector3.new(-0.03, -0.06, -0.92), rotationoffset = Vector3.new(168.63, 90.00, -180.00)},
    ["Emerald"] = {soundid = "", animationid = "", positionoffset = Vector3.new(-0.03, -0.06, -0.92), rotationoffset = Vector3.new(168.63, 90.00, 108.00)},
    ["Ribbon"] = {soundid = "rbxassetid://130974579277249", animationid = "rbxassetid://124102609796063", positionoffset = Vector3.new(0.02, -0.25, -0.05), rotationoffset = Vector3.new(90.00, 0.00, 180.00)},
}

local fovparts = {
    silentaim = Instance.new("Part"),
    camlock = Instance.new("Part"),
    triggerbot = Instance.new("Part"),
}

for name, part in pairs(fovparts) do
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.CastShadow = false
    part.Transparency = 1
    part.BrickColor = BrickColor.new("Grey")
    part.Material = Enum.Material.Neon
    part.Name = "fovoutline3d_" .. name
    part.Parent = workspace
end

local fov2dboxes = {
    silentaim = {},
    camlock = {},
    triggerbot = {},
}

for key in pairs(fov2dboxes) do
    for i = 1, 4 do
        local line = Drawing.new("Line")
        line.Thickness = 1.5
        line.Color = Color3.fromRGB(150, 150, 150)
        line.Visible = false
        line.ZIndex = 5
        fov2dboxes[key][i] = line
    end
end

local targetline = Drawing.new("Line")
targetline.Visible = false
targetline.Thickness = cfg['target line']['thickness']
targetline.Transparency = cfg['target line']['transparency']
targetline.ZIndex = 999

local function clearmesh(tool, exclude)
    local children = tool:GetChildren()
    for i = 1, #children do
        local v = children[i]
        if v:IsA("MeshPart") and v ~= exclude then
            v:Destroy()
        end
    end
end

local function applygun(tool, name)
    local orig = tool:FindFirstChildOfClass("MeshPart")
    if not orig then return end

    local skinmodules = replicatedstorage:FindFirstChild("SkinModules")
    if not skinmodules then return end

    local ok, skinmodulesreq = pcall(function()
        return require(skinmodules)
    end)
    if not ok or not skinmodulesreq then return end

    local info = skinmodulesreq[tool.Name] and skinmodulesreq[tool.Name][name]
    if not info then return end

    clearmesh(tool, orig)

    local skinpart = info.TextureID
    if typeof(skinpart) == "Instance" then
        local clone = skinpart:Clone()
        clone.Parent = tool
        clone.CFrame = orig.CFrame
        clone.Name = "CurrentSkin"

        local w = Instance.new("Weld")
        w.Part0 = clone
        w.Part1 = orig
        w.C0 = info.CFrame:Inverse()
        w.Parent = clone

        orig.Transparency = 1
    else
        orig.TextureID = skinpart
        orig.Transparency = 0
    end

    local handle = tool:FindFirstChild("Handle")
    if not handle then return end

    local shoot = handle:FindFirstChild("ShootSound")
    if shoot then
        local skinassets = replicatedstorage:FindFirstChild("SkinAssets")
        if skinassets then
            local gunsounds = skinassets:FindFirstChild("GunShootSounds")
            if gunsounds then
                local sounds = gunsounds:FindFirstChild(tool.Name)
                local obj = sounds and sounds:FindFirstChild(name)
                if obj then
                    shoot.SoundId = obj.Value
                end
            end
        end
    end

    local skinassets = replicatedstorage:FindFirstChild("SkinAssets")
    if skinassets then
        local particlefolder = skinassets:FindFirstChild("GunHandleParticle")
        if particlefolder then
            local particlesource = particlefolder:FindFirstChild(name)
            if particlesource then
                local pe = particlesource:FindFirstChild("ParticleEmitter")
                if pe then
                    for _, existing in ipairs(handle:GetChildren()) do
                        if existing:IsA("ParticleEmitter") then
                            existing:Destroy()
                        end
                    end
                    pe:Clone().Parent = handle
                end
            end
        end
    end

    handle:SetAttribute("SkinName", name)
end

local function cleanknife(tool)
    local data = knifedata[tool]
    if data then
        if data.track then
            data.track:Stop()
            data.track:Destroy()
            data.track = nil
        end
        if data.welds then
            for _, w in ipairs(data.welds) do
                if w then w:Destroy() end
            end
        end
        if data.sounds then
            for _, s in ipairs(data.sounds) do
                if s and s.Parent then s:Destroy() end
            end
        end
    end

    local mesh = tool:FindFirstChild("Default")
    if mesh then
        local children = mesh:GetChildren()
        for i = 1, #children do
            local v = children[i]
            if v.Name == "Handle.R" or v:IsA("Model") or (v:IsA("BasePart") and v.Name ~= "Default") then
                v:Destroy()
            end
        end
        mesh.Transparency = 0
    end

    knifedata[tool] = nil
end

local function applyknife(char, tool, skin)
    local skincfg = knifeskins[skin]
    if not skincfg then return end

    local hum = char:FindFirstChild("Humanoid")
    local rhand = char:FindFirstChild("RightHand")
    if not hum or not rhand then return end

    cleanknife(tool)
    knifedata[tool] = {track = nil, welds = {}, sounds = {}}
    local data = knifedata[tool]

    local mesh = tool:FindFirstChild("Default")
    if not mesh then return end
    mesh.Transparency = 1

    local skinmodules = replicatedstorage:FindFirstChild("SkinModules")
    if not skinmodules then return end
    local knives = skinmodules:FindFirstChild("Knives")
    if not knives then return end

    local skinmodel = knives:FindFirstChild(skin)
    if not skinmodel then return end
    local clone = skinmodel:Clone()
    clone.Name = skin

    local handr = Instance.new("Part")
    handr.Name = "Handle.R"
    handr.Transparency = 1
    handr.CanCollide = false
    handr.Anchored = false
    handr.Size = Vector3.new(0.001, 0.001, 0.001)
    handr.Massless = true
    handr.Parent = mesh

    local m6d = Instance.new("Motor6D")
    m6d.Name = "Handle.R"
    m6d.Part0 = rhand
    m6d.Part1 = handr
    m6d.Parent = handr

    local offset = CFrame.new(skincfg.positionoffset) * CFrame.Angles(math.rad(skincfg.rotationoffset.X), math.rad(skincfg.rotationoffset.Y), math.rad(skincfg.rotationoffset.Z))

    if clone:IsA("Model") then
        if not clone.PrimaryPart then
            local children = clone:GetChildren()
            for i = 1, #children do
                local c = children[i]
                if c:IsA("BasePart") then
                    clone.PrimaryPart = c
                    break
                end
            end
        end
        if clone.PrimaryPart then
            local descendants = clone:GetDescendants()
            for i = 1, #descendants do
                local p = descendants[i]
                if p:IsA("BasePart") then
                    p.CanCollide = false
                    p.Massless = true
                    p.Anchored = false
                    local w = Instance.new("Weld")
                    w.Part0 = handr
                    w.Part1 = p
                    w.C0 = offset
                    w.C1 = p.CFrame:ToObjectSpace(clone.PrimaryPart.CFrame)
                    w.Parent = p
                    table.insert(data.welds, w)
                end
            end
        end
        clone.Parent = mesh
    elseif clone:IsA("BasePart") then
        clone.CanCollide = false
        clone.Massless = true
        clone.Anchored = false

        if clone:IsA("MeshPart") and skincfg.textureid then
            clone.TextureID = skincfg.textureid
        end

        if skincfg.particle then
            local skinassets = replicatedstorage:FindFirstChild("SkinAssets")
            if skinassets then
                local particlefolder = skinassets:FindFirstChild("GunHandleParticle")
                if particlefolder then
                    local particlesource = particlefolder:FindFirstChild(skin)
                    if particlesource then
                        local pe = particlesource:FindFirstChild("ParticleEmitter")
                        if pe then
                            pe:Clone().Parent = clone
                        end
                    end
                end
            end
        end

        clone.Parent = mesh
        local w = Instance.new("Weld")
        w.Part0 = handr
        w.Part1 = clone
        w.C0 = offset
        w.Parent = clone
        table.insert(data.welds, w)
    end

    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = hum
    end
    if skincfg.animationid and skincfg.animationid ~= "" then
        local anim = Instance.new("Animation")
        anim.AnimationId = skincfg.animationid
        local track = animator:LoadAnimation(anim)
        track.Looped = false
        track:Play()
        data.track = track
        anim:Destroy()
        track.Ended:Once(function()
            if data.track == track then
                data.track = nil
            end
            track:Destroy()
        end)
    end
    if skincfg.soundid and skincfg.soundid ~= "" then
        local snd = Instance.new("Sound")
        snd.SoundId = skincfg.soundid
        snd.Parent = workspace
        snd:Play()
        table.insert(data.sounds, snd)
        snd.Ended:Connect(function()
            snd:Destroy()
        end)
    end

    tool:SetAttribute("CurrentKnifeSkin", skin)
end

local toolregistry = {}

local function setuptool(tool)
    if not tool:IsA("Tool") then return end
    if toolregistry[tool] then return end
    toolregistry[tool] = true

    tool.Equipped:Connect(function()
        if not cfg['skins']['enabled'] then return end

        local char = tool.Parent
        if char ~= localplayer.Character then return end

        local skin = cfg['skins']['weapons'][tool.Name]
        if not skin or skin == "" then return end

        if tool.Name == "[Knife]" then
            applyknife(char, tool, skin)
        else
            applygun(tool, skin)
        end
    end)

    tool.Unequipped:Connect(function()
        if tool.Name == "[Knife]" then
            local data = knifedata[tool]
            if not data then return end
            if data.welds then
                for _, w in ipairs(data.welds) do
                    if w then w:Destroy() end
                end
                data.welds = {}
            end
            if data.sounds then
                for _, s in ipairs(data.sounds) do
                    if s and s.Parent then s:Destroy() end
                end
                data.sounds = {}
            end
            local mesh = tool:FindFirstChild("Default")
            if mesh then
                local children = mesh:GetChildren()
                for i = 1, #children do
                    local v = children[i]
                    if v.Name == "Handle.R" or v:IsA("Model") or (v:IsA("MeshPart") and v.Name ~= "Default") then
                        v:Destroy()
                    end
                end
                mesh.Transparency = 0
            end
        end
    end)

    if tool.Parent == localplayer.Character then
        if not cfg['skins']['enabled'] then return end

        local skin = cfg['skins']['weapons'][tool.Name]
        if skin and skin ~= "" then
            if tool.Name == "[Knife]" then
                task.spawn(function()
                    applyknife(localplayer.Character, tool, skin)
                end)
            else
                task.spawn(function()
                    applygun(tool, skin)
                end)
            end
        end
    end
end

local function watchchar(char)
    if not char then return end
    local children = char:GetChildren()
    for i = 1, #children do
        local v = children[i]
        if v:IsA("Tool") then
            setuptool(v)
        end
    end
    char.ChildAdded:Connect(function(v)
        if v:IsA("Tool") then
            setuptool(v)
        end
    end)
end

local function applyheadless(char)
    if not cfg['headless']['enabled'] then return end
    if not char then return end

    local function hideHead()
        local head = char:FindFirstChild("Head")
        if not head then return end
        head.Transparency = 1
        head.CanCollide = false
        if head:IsA("MeshPart") then
            local td = head:FindFirstChildWhichIsA("TextureDecal") or head:FindFirstChildWhichIsA("SurfaceAppearance")
            if td then td.Transparency = 1 end
        end
        for _, desc in ipairs(head:GetDescendants()) do
            if desc:IsA("Decal") or desc:IsA("Texture") or desc.Name == "face" then
                desc.Transparency = 1
            elseif desc:IsA("SpecialMesh") then
                desc.Scale = Vector3.new(0, 0, 0)
            end
        end
        head.DescendantAdded:Connect(function(child)
            if not cfg['headless']['enabled'] then return end
            task.wait()
            if child:IsA("Decal") or child:IsA("Texture") or child.Name == "face" then
                child.Transparency = 1
            elseif child:IsA("SpecialMesh") then
                child.Scale = Vector3.new(0, 0, 0)
            end
        end)
    end

    hideHead()
    task.delay(0.5, hideHead)
    task.delay(1, hideHead)
    task.delay(2, hideHead)

    if cfg['headless']['remove face accessories'] then
        for _, accessory in ipairs(char:GetChildren()) do
            if accessory:IsA("Accessory") then
                if accessory.AccessoryType == Enum.AccessoryType.Face then
                    local handle = accessory:FindFirstChild("Handle")
                    if handle then
                        handle.Transparency = 1
                        handle.CanCollide = false
                    end
                end
            end
        end
    end

    char.ChildAdded:Connect(function(child)
        if not cfg['headless']['enabled'] then return end
        if child:IsA("Accessory") and child.AccessoryType == Enum.AccessoryType.Face then
            if not cfg['headless']['remove face accessories'] then return end
            local handle = child:FindFirstChild("Handle")
            if not handle then
                handle = child:WaitForChild("Handle", 5)
            end
            if handle then
                handle.Transparency = 1
                handle.CanCollide = false
            end
        end
    end)
end

local function elasticout(t)
    local p = 0.3
    return math.pow(2, -10 * t) * math.sin((t - p / 4) * (2 * math.pi) / p) + 1
end

local function sineinout(t)
    return -(math.cos(math.pi * t) - 1) / 2
end

local function holdingknife()
    if not cfg['settings']['knife check'] then return false end

    local char = localplayer.Character
    if not char then return false end

    local tool = char:FindFirstChildOfClass("Tool")
    if tool and tool.Name == "[Knife]" then return true end

    return false
end

local function playerknocked(player)
    if not cfg['settings']['knock check'] then return false end

    if player.Character then
        local bodyeffects = player.Character:FindFirstChild("BodyEffects")
        if bodyeffects then
            local ko = bodyeffects:FindFirstChild("K.O")
            if ko and ko.Value == true then return true end

            local knocked = bodyeffects:FindFirstChild("Knocked")
            if knocked and knocked.Value == true then return true end
        end
    end

    return false
end

local function selfknocked()
    if not cfg['settings']['self knock check'] then return false end

    if localplayer.Character then
        local bodyeffects = localplayer.Character:FindFirstChild("BodyEffects")
        if bodyeffects then
            local ko = bodyeffects:FindFirstChild("K.O")
            if ko and ko.Value == true then return true end

            local knocked = bodyeffects:FindFirstChild("Knocked")
            if knocked and knocked.Value == true then return true end
        end
    end
    return false
end

local function cansee(part)
    if not cfg['settings']['visible check'] then return true end
    if not part or not part.Parent then return false end

    local char = part.Parent
    local origin = camera.CFrame.Position
    local dir = (part.Position - origin).Unit * (part.Position - origin).Magnitude

    rayparams.FilterDescendantsInstances = {localplayer.Character, char, fovparts.silentaim, fovparts.camlock, fovparts.triggerbot}

    local result = workspace:Raycast(origin, dir, rayparams)

    return result == nil or result.Instance:IsDescendantOf(char)
end

local function withindistance(part, distcfg)
    if not distcfg or not distcfg['enabled'] then return true end
    if not part or not part.Parent then return false end

    local char = localplayer.Character
    if not char then return false end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    return (hrp.Position - part.Position).Magnitude <= distcfg['max distance']
end

local function getbodyparts(char)
    return {
        char:FindFirstChild("Head"),
        char:FindFirstChild("UpperTorso"),
        char:FindFirstChild("HumanoidRootPart"),
        char:FindFirstChild("LowerTorso"),
        char:FindFirstChild("LeftUpperArm"),
        char:FindFirstChild("RightUpperArm"),
        char:FindFirstChild("LeftLowerArm"),
        char:FindFirstChild("RightLowerArm"),
        char:FindFirstChild("LeftHand"),
        char:FindFirstChild("RightHand"),
        char:FindFirstChild("LeftUpperLeg"),
        char:FindFirstChild("RightUpperLeg"),
        char:FindFirstChild("LeftLowerLeg"),
        char:FindFirstChild("RightLowerLeg"),
        char:FindFirstChild("LeftFoot"),
        char:FindFirstChild("RightFoot"),
    }
end

local function closestbodypart(char)
    local closestpart = nil
    local shortestdist = math.huge

    local bodyparts = getbodyparts(char)
    local mousepos = uis:GetMouseLocation()

    for _, part in pairs(bodyparts) do
        if part then
            local screenpos, onscreen = camera:WorldToViewportPoint(part.Position)

            if onscreen then
                local dist = math.sqrt(
                    (screenpos.X - mousepos.X)^2 +
                    (screenpos.Y - mousepos.Y)^2
                )

                if dist < shortestdist then
                    shortestdist = dist
                    closestpart = part
                end
            end
        end
    end

    return closestpart
end

local function mouseinfov3d(fovpart)
    if not fovpart.Parent then return false end

    local mpos = uis:GetMouseLocation()
    local ray = camera:ViewportPointToRay(mpos.X, mpos.Y)

    local cf = fovpart.CFrame
    local size = fovpart.Size / 2

    local localorigin = cf:PointToObjectSpace(ray.Origin)
    local localdir = cf:VectorToObjectSpace(ray.Direction * 1000)

    local tmin, tmax = -math.huge, math.huge

    for _, axis in ipairs({"X", "Y", "Z"}) do
        local o = localorigin[axis]
        local d = localdir[axis]
        local s = size[axis]

        if math.abs(d) < 1e-8 then
            if o < -s or o > s then return false end
        else
            local t1 = (-s - o) / d
            local t2 = ( s - o) / d
            if t1 > t2 then t1, t2 = t2, t1 end
            tmin = math.max(tmin, t1)
            tmax = math.min(tmax, t2)
            if tmin > tmax then return false end
        end
    end

    return tmax > 0
end

local function partinfov3d(part, fovcfg)
    if not fovcfg['enabled'] then return true end

    local char = part.Parent
    if not char then return false end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    local sx = fovcfg['size']['x']
    local sy = fovcfg['size']['y']
    local sz = fovcfg['size']['z']

    local fovsize = hrp.Size + Vector3.new(sx, sy, sz)
    local fovcf = hrp.CFrame

    local mpos = uis:GetMouseLocation()
    local ray = camera:ViewportPointToRay(mpos.X, mpos.Y)

    local cf = fovcf
    local size = fovsize / 2

    local localorigin = cf:PointToObjectSpace(ray.Origin)
    local localdir = cf:VectorToObjectSpace(ray.Direction * 1000)

    local tmin, tmax = -math.huge, math.huge

    for _, axis in ipairs({"X", "Y", "Z"}) do
        local o = localorigin[axis]
        local d = localdir[axis]
        local s = size[axis]

        if math.abs(d) < 1e-8 then
            if o < -s or o > s then return false end
        else
            local t1 = (-s - o) / d
            local t2 = ( s - o) / d
            if t1 > t2 then t1, t2 = t2, t1 end
            tmin = math.max(tmin, t1)
            tmax = math.min(tmax, t2)
            if tmin > tmax then return false end
        end
    end

    return tmax > 0
end

local function mouseinfovconfig(fovcfg, targetpart)
    if not fovcfg['enabled'] then return true end
    if not targetpart or not targetpart.Parent then return false end
    if fovcfg['mode'] == '2D' then
        local char = targetpart.Parent
        if not char then return false end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        local sx = (hrp.Size.X + fovcfg['size']['x']) / 2
        local sy = (hrp.Size.Y + fovcfg['size']['y']) / 2
        local sz = (hrp.Size.Z + fovcfg['size']['z']) / 2
        local cf = hrp.CFrame
        local offsets = {
            Vector3.new( sx,  sy,  sz), Vector3.new(-sx,  sy,  sz),
            Vector3.new( sx, -sy,  sz), Vector3.new(-sx, -sy,  sz),
            Vector3.new( sx,  sy, -sz), Vector3.new(-sx,  sy, -sz),
            Vector3.new( sx, -sy, -sz), Vector3.new(-sx, -sy, -sz),
        }
        local minx, miny =  math.huge,  math.huge
        local maxx, maxy = -math.huge, -math.huge
        local valid = false
        for _, offset in ipairs(offsets) do
            local screen = camera:WorldToViewportPoint(cf:PointToWorldSpace(offset))
            if screen.Z > 0 then
                valid = true
                if screen.X < minx then minx = screen.X end
                if screen.Y < miny then miny = screen.Y end
                if screen.X > maxx then maxx = screen.X end
                if screen.Y > maxy then maxy = screen.Y end
            end
        end
        if not valid then return false end
        local mpos = uis:GetMouseLocation()
        return mpos.X >= minx and mpos.X <= maxx and mpos.Y >= miny and mpos.Y <= maxy
    end
    return partinfov3d(targetpart, fovcfg)
end

local function getscreenbounds2d(hrp, fovcfg)
    local sx = (hrp.Size.X + fovcfg['size']['x']) / 2
    local sy = (hrp.Size.Y + fovcfg['size']['y']) / 2
    local sz = (hrp.Size.Z + fovcfg['size']['z']) / 2
    local cf = hrp.CFrame
    local offsets = {
        Vector3.new( sx,  sy,  sz), Vector3.new(-sx,  sy,  sz),
        Vector3.new( sx, -sy,  sz), Vector3.new(-sx, -sy,  sz),
        Vector3.new( sx,  sy, -sz), Vector3.new(-sx,  sy, -sz),
        Vector3.new( sx, -sy, -sz), Vector3.new(-sx, -sy, -sz),
    }
    local minx, miny =  math.huge,  math.huge
    local maxx, maxy = -math.huge, -math.huge
    local valid = false
    for _, offset in ipairs(offsets) do
        local screen = camera:WorldToViewportPoint(cf:PointToWorldSpace(offset))
        if screen.Z > 0 then
            valid = true
            if screen.X < minx then minx = screen.X end
            if screen.Y < miny then miny = screen.Y end
            if screen.X > maxx then maxx = screen.X end
            if screen.Y > maxy then maxy = screen.Y end
        end
    end
    if not valid then return nil, nil end
    return Vector2.new(minx, miny), Vector2.new(maxx, maxy)
end

local function setbox2d(lines, tl, br, color)
    lines[1].From = tl
    lines[1].To   = Vector2.new(br.X, tl.Y)
    lines[2].From = Vector2.new(tl.X, br.Y)
    lines[2].To   = br
    lines[3].From = tl
    lines[3].To   = Vector2.new(tl.X, br.Y)
    lines[4].From = Vector2.new(br.X, tl.Y)
    lines[4].To   = br
    for _, l in ipairs(lines) do
        l.Color   = color
        l.Visible = true
    end
end

local function hidebox2d(lines)
    for _, l in ipairs(lines) do
        l.Visible = false
    end
end

local function findtarget(fovcfg, distcfg, knifecheck)
    if knifecheck and holdingknife() then return nil end

    local besttarget = nil
    local bestdist = math.huge
    local mpos = uis:GetMouseLocation()

    for _, player in pairs(players:GetPlayers()) do
        if player ~= localplayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            if not playerknocked(player) then
                local char = player.Character
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hrp then continue end

                local screenpos, onscreen = camera:WorldToViewportPoint(hrp.Position)
                if not onscreen then continue end

                if fovcfg and fovcfg['enabled'] and not mouseinfovconfig(fovcfg, hrp) then continue end
                if not cansee(hrp) then continue end
                if not withindistance(hrp, distcfg) then continue end

                local dist = math.sqrt(
                    (screenpos.X - mpos.X)^2 +
                    (screenpos.Y - mpos.Y)^2
                )

                if dist < bestdist then
                    bestdist = dist
                    besttarget = hrp
                end
            end
        end
    end

    if besttarget then
        return closestbodypart(besttarget.Parent) or besttarget
    end

    return nil
end

local function isfinitevector(v)
    return v.X == v.X and v.Y == v.Y and v.Z == v.Z
        and math.abs(v.X) ~= math.huge
        and math.abs(v.Y) ~= math.huge
        and math.abs(v.Z) ~= math.huge
end

local function finitenumber(v, fallback)
    v = tonumber(v)
    if not v or v ~= v or math.abs(v) == math.huge then return fallback end
    return v
end

-- Predicted aim point. Mirrors Static.cc/Celex:
--   pos + Vector3.new(vel.X * h, vel.Y * v, vel.Z * h)
-- Cached once per frame per config/part and rejects NaN/inf.
local function predictedpos(part, config)
    if not part then return nil end
    if not config['use prediction'] then return part.Position end

    local cache = aimpredictioncache[config]
    if not cache then
        cache = {frame = -1, part = nil, position = nil}
        aimpredictioncache[config] = cache
    end
    if cache.frame == aimframe and cache.part == part then
        return cache.position
    end

    local position = part.Position
    local velocity = part.AssemblyLinearVelocity
    if typeof(velocity) ~= "Vector3" or not isfinitevector(velocity) then
        velocity = Vector3.zero
    end

    local state = aimresolvers[config]
    if not state then
        state = {part = nil, position = nil, velocity = Vector3.zero, time = 0}
        aimresolvers[config] = state
    end
    if state.part ~= part then
        state.part = part
        state.position = nil
        state.velocity = velocity
        state.time = 0
    end

    local resolver = config['resolver']
    if resolver == "Recalculate" then
        local now = os.clock()
        local delta = now - state.time
        if state.position and delta >= 1 / 240 then
            local measured = (position - state.position) / delta
            if isfinitevector(measured) then state.velocity = measured end
        end
        velocity = state.velocity
        if not state.position or delta >= 1 / 240 then
            state.position = position
            state.time = now
        end
    elseif resolver == "MoveDirection" or resolver == "LookVector" then
        local character = part.Parent
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            if resolver == "MoveDirection" then
                local movement = humanoid.MoveDirection * humanoid.WalkSpeed
                velocity = Vector3.new(movement.X, velocity.Y, movement.Z)
            else
                velocity = part.CFrame.LookVector * humanoid.WalkSpeed
            end
        end
    end

    local prediction = config['prediction']
    local px, py, pz
    if type(prediction) == "table" then
        px = finitenumber(prediction['x'], 0.155)
        py = finitenumber(prediction['y'], 0)
        pz = finitenumber(prediction['z'], 0.155)
    else
        local v = finitenumber((prediction == 0) and 0.155 or prediction, 0.155)
        px, py, pz = v, 0, v
    end

    local predicted = position + Vector3.new(
        velocity.X * px,
        velocity.Y * py,
        velocity.Z * pz
    )
    if not isfinitevector(predicted) then
        cache.frame = aimframe
        cache.part = part
        cache.position = nil
        return nil
    end

    cache.frame = aimframe
    cache.part = part
    cache.position = predicted
    return predicted
end

local function getcamlocktarget()
    if camlockactive and currenttarget then
        local player = players:GetPlayerFromCharacter(currenttarget.Parent)
        if player and not playerknocked(player) then
            local targetpart = nil

            if cfg['camera aimbot']['hitpart'] == 'Closest Part' then
                local now = tick()
                if now - lasttargetscan >= scanrate then
                    lasttargetscan = now
                    targetpart = closestbodypart(currenttarget.Parent)
                    if targetpart then
                        currenttarget = targetpart
                    end
                else
                    targetpart = currenttarget
                end
            else
                targetpart = currenttarget.Parent:FindFirstChild(cfg['camera aimbot']['hitpart'])
            end

            if targetpart then
                local inRange = withindistance(targetpart, cfg['camera aimbot']['distance check'])
                local visible = cansee(targetpart)
                if visible and inRange then
                    lastvisibletarget = targetpart
                    return targetpart
                elseif cfg['camera aimbot']['sticky'] and inRange then
                    return targetpart
                else
                    return nil
                end
            end
        else
            currenttarget = nil
            camlockactive = false
            lastvisibletarget = nil
            targetline.Visible = false
            return nil
        end

        return nil
    else
        return findtarget(cfg['camera aimbot']['fov'], cfg['camera aimbot']['distance check'], true)
    end
end

local function applycamlock()
    if not camlockactive then return end

    if selfknocked() then
        currenttarget = nil
        camlockactive = false
        lastvisibletarget = nil
        targetline.Visible = false
        return
    end

    if holdingknife() then return end

    if cfg['camera aimbot']['fov']['enabled'] and currenttarget and not mouseinfovconfig(cfg['camera aimbot']['fov'], currenttarget) then
        return
    end

    local target = getcamlocktarget()

    if target then
        local targetpos = predictedpos(target, cfg['camera aimbot']) or target.Position

        local camcf = camera.CFrame
        local targetcf = CFrame.new(camcf.Position, targetpos)

        local smoothcfg = cfg['camera aimbot']['smoothing']
        local sx = math.clamp(1 / smoothcfg['x'], 0, 1)
        local sy = math.clamp(1 / smoothcfg['y'], 0, 1)
        local sz = math.clamp(1 / smoothcfg['z'], 0, 1)
        local smoothAlpha = math.clamp((sx + sy + sz) / 3, 0.05, 1)

        camera.CFrame = camcf:Lerp(targetcf, smoothAlpha)
    else
        if lastvisibletarget then
            local player = players:GetPlayerFromCharacter(lastvisibletarget.Parent)
            if player and not playerknocked(player) then
                local tp = lastvisibletarget
                if tp and cansee(tp) and withindistance(tp, cfg['camera aimbot']['distance check']) then
                    currenttarget = lastvisibletarget
                end
            end
        end
    end
end

local function updatefovbox(fovpart, lines2d, fovcfg, isactive)
    if not fovcfg['enabled'] then
        fovpart.Transparency = 1
        hidebox2d(lines2d)
        return
    end

    if isactive and currenttarget and currenttarget.Parent then
        local char = currenttarget.Parent
        local hrp = char:FindFirstChild("HumanoidRootPart")

        if hrp then
            local sx = fovcfg['size']['x']
            local sy = fovcfg['size']['y']
            local sz = fovcfg['size']['z']

            if fovcfg['mode'] == '2D' then
                fovpart.Transparency = 1
                if fovcfg['visible'] then
                    local tl, br = getscreenbounds2d(hrp, fovcfg)
                    if tl and br then
                        local mpos = uis:GetMouseLocation()
                        local inside = mpos.X >= tl.X and mpos.X <= br.X
                                   and mpos.Y >= tl.Y and mpos.Y <= br.Y
                        local color = inside and fovcfg['active color'] or Color3.fromRGB(150, 150, 150)
                        setbox2d(lines2d, tl, br, color)
                    else
                        hidebox2d(lines2d)
                    end
                else
                    hidebox2d(lines2d)
                end
            else
                hidebox2d(lines2d)
                fovpart.Size = hrp.Size + Vector3.new(sx, sy, sz)
                fovpart.CFrame = hrp.CFrame

                if fovcfg['visible'] then
                    fovpart.Transparency = 0.85
                    if mouseinfov3d(fovpart) then
                        fovpart.BrickColor = BrickColor.new(fovcfg['active color'])
                    else
                        fovpart.BrickColor = BrickColor.new("Grey")
                    end
                else
                    fovpart.Transparency = 1
                end
            end
        else
            fovpart.Transparency = 1
            hidebox2d(lines2d)
        end
    else
        fovpart.Transparency = 1
        hidebox2d(lines2d)
    end
end

local function updatetargetline()
    if not cfg['target line']['enabled'] then
        targetline.Visible = false
        return
    end

    if not currenttarget or not currenttarget.Parent or (not silentaimactive and not camlockactive) then
        targetline.Visible = false
        return
    end

    local char = currenttarget.Parent
    local hrp = char:FindFirstChild("HumanoidRootPart")

    if not hrp then
        targetline.Visible = false
        return
    end

    local screenpos, onscreen = camera:WorldToViewportPoint(hrp.Position)

    if onscreen and screenpos.Z > 0 then
        local mpos = uis:GetMouseLocation()

        targetline.From = Vector2.new(mpos.X, mpos.Y)
        targetline.To = Vector2.new(screenpos.X, screenpos.Y)
        targetline.Thickness = cfg['target line']['thickness']
        targetline.Transparency = cfg['target line']['transparency']

        if cansee(currenttarget) then
            targetline.Color = cfg['target line']['vulnerable']
        else
            targetline.Color = cfg['target line']['invulnerable']
        end

        targetline.Visible = true
    else
        targetline.Visible = false
    end
end

local function triggerbot()
    if not cfg['trigger bot']['enabled'] then return end
    if not triggerenabled then return end
    if holdingknife() then return end
    if tick() - lasttriggerclick < cfg['trigger bot']['delay'] then return end

    local target = currenttarget
    if not target then
        if cfg['trigger bot']['require target'] then return end
        local mouseTarget = mouse.Target
        if mouseTarget then
            local char = mouseTarget:FindFirstAncestorOfClass("Model")
            if char then
                local p = players:GetPlayerFromCharacter(char)
                if p and p ~= localplayer then
                    target = char:FindFirstChild("HumanoidRootPart")
                end
            end
        end
    end

    if not target then return end

    local char = target.Parent
    if not char then return end
    local player = players:GetPlayerFromCharacter(char)
    if not player then return end
    if playerknocked(player) then return end
    if not cansee(target) then return end
    if not withindistance(target, cfg['trigger bot']['distance check']) then return end
    if cfg['trigger bot']['fov']['enabled'] and not mouseinfovconfig(cfg['trigger bot']['fov'], target) then return end

    local tool = localplayer.Character and localplayer.Character:FindFirstChildOfClass("Tool")
    if not tool then return end

    if cfg['trigger bot']['specific weapons']['enabled'] then
        local valid = false
        for _, wname in pairs(cfg['trigger bot']['specific weapons']['weapons']) do
            local clean = wname:gsub("%[", ""):gsub("%]", "")
            if tool.Name == wname or tool.Name:find(clean) then
                valid = true
                break
            end
        end
        if not valid then return end
    end

    if mouse1click then
        mouse1click()
    else
        tool:Activate()
    end
    lasttriggerclick = tick()
end

local function refreshesp()
    if not cfg['esp']['enabled'] then
        for userid, esp in pairs(esplabels) do
            esp.nametag:Remove()
            esplabels[userid] = nil
        end
        return
    end

    for userid, esp in pairs(esplabels) do
        local player = esp.player
        if not player or not player.Parent then
            esp.nametag.Visible = false
            esp.nametag:Remove()
            esplabels[userid] = nil
            continue
        end

        if player.Character and player.Character.Parent and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Head") then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if not hum or hum.Health <= 0 then
                esp.nametag.Visible = false
                continue
            end

            local head = player.Character.Head
            local hrp = player.Character.HumanoidRootPart

            local worldpos
            if cfg['esp']['name above'] then
                worldpos = head.Position + Vector3.new(0, 1.5, 0)
            else
                worldpos = hrp.Position - Vector3.new(0, 2.8, 0)
            end

            local esppos, onscreen = camera:WorldToViewportPoint(worldpos)

            if onscreen and esppos.Z > 0 then
                local newpos = Vector2.new(esppos.X, esppos.Y)
                local cur = esp.nametag.Position
                if math.abs(newpos.X - cur.X) > 0.5 or math.abs(newpos.Y - cur.Y) > 0.5 then
                    esp.nametag.Position = newpos
                end

                if cfg['esp']['use display name'] then
                    esp.nametag.Text = player.DisplayName
                else
                    esp.nametag.Text = player.Name
                end

                if currenttarget and currenttarget.Parent == player.Character then
                    esp.nametag.Color = cfg['esp']['target color']
                else
                    esp.nametag.Color = cfg['esp']['color']
                end

                esp.nametag.Visible = true
            else
                esp.nametag.Visible = false
            end
        else
            esp.nametag.Visible = false
        end
    end
end

local function touchingwall()
    local char = localplayer.Character
    if not char then return false end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    local params = RaycastParams.new()
    local exclude = {char}
    for _, p in pairs(players:GetPlayers()) do
        if p.Character then table.insert(exclude, p.Character) end
    end
    params.FilterDescendantsInstances = exclude
    params.FilterType = Enum.RaycastFilterType.Exclude

    local dirs = {
        hrp.CFrame.LookVector * 2.5,
        -hrp.CFrame.LookVector * 2.5,
        hrp.CFrame.RightVector * 2.5,
        -hrp.CFrame.RightVector * 2.5
    }

    for _, dir in pairs(dirs) do
        if workspace:Raycast(hrp.Position, dir, params) then
            return true
        end
    end

    return false
end

local function getjumppower()
    local char = localplayer.Character
    if not char then return cfg['spiderman']['jumppower'] end

    local tool = char:FindFirstChildOfClass("Tool")
    if tool and tool.Name == "[Knife]" then
        return cfg['spiderman']['knifejumppower']
    end

    return cfg['spiderman']['jumppower']
end

local function setupwalljumpreset()
    if walljumpconnection then
        walljumpconnection:Disconnect()
        walljumpconnection = nil
    end

    haswalljumped = false

    local char = localplayer.Character
    if not char then return end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then
        task.wait(0.5)
        hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
    end

    walljumpconnection = hum.StateChanged:Connect(function(old, new)
        if new == Enum.HumanoidStateType.Landed or
           new == Enum.HumanoidStateType.Running or
           new == Enum.HumanoidStateType.RunningNoPhysics or
           new == Enum.HumanoidStateType.Jumping then
            haswalljumped = false
        end
    end)
end

local function oncharspiderman(char)
    haswalljumped = false
    task.wait(0.1)
    setupwalljumpreset()
end

-- ==================== Silent aim routing ====================
-- Mirrors the current Da Hood weapon flow (Static.cc / Celex):
--   aim updates: command, Vector3 / CFrame / table with a named hit field
--   shots:       ShootGun(command, handle, origin, hitPoint, hitPart, normal)
-- Shots replace only hitPoint/hitPart; handle, origin and normal are preserved.
-- Lock methods:
--   Auto     = packet routing (namecall + direct FireServer); falls back to a
--              scoped Index hook only when no packet hook could be installed.
--   Namecall = packet routing only.
--   Index    = scoped mouse.Hit / mouse.Target / mouse.UnitRay spoof for the
--              equipped weapon's own scripts only (shop/UI keep the real mouse).
local MainEvent = nil
local aimcommands = {
    UpdateMousePos = true, GetMousePos = true, MousePos = true, MOUSE = true,
    MousePosUpdate = true, UpdateMousePosI2 = true, UpdateMousePosI = true,
    UpdateAim = true, MouseUpdatedPos = true, MoonUpdateMousePos = true, Mouse = true,
}
local shotcommands = {Shoot = true, ShootGun = true, FireGun = true}
local aimremotenames = {"MainEvent", "MAINEVENT", "MainRemoteEvent", "Bullets", ".gg/untitledhood", "Remote"}
local aimremoteset = {}
for _, name in ipairs(aimremotenames) do
    aimremoteset[name] = true
end

local function discoveraimremote()
    if MainEvent and MainEvent.Parent then return MainEvent end
    MainEvent = nil
    for _, name in ipairs(aimremotenames) do
        local remote = replicatedstorage:FindFirstChild(name, true)
        if remote and remote:IsA("RemoteEvent") then
            MainEvent = remote
            return remote
        end
    end
    return nil
end
discoveraimremote()
replicatedstorage.DescendantAdded:Connect(function(remote)
    if not MainEvent and remote:IsA("RemoteEvent") and aimremoteset[remote.Name] then
        MainEvent = remote
    end
end)

local aimstatus = "No confirmed shot"
local redirectedpackets = 0
local weaponpackets = 0
local packethistory = {}
local lastpacket = nil
local lastaimcommand = nil

local function isaimremote(remote)
    if not remote or not MainEvent then return false end
    if remote == MainEvent then return true end
    if type(compareinstances) == "function" then
        local ok, equal = pcall(compareinstances, remote, MainEvent)
        return ok and equal == true
    end
    return false
end

local function describeaimpacket(...)
    local fields = {}
    for index = 1, math.min(select("#", ...), 8) do
        local value = select(index, ...)
        local kind = typeof(value)
        if index == 1 and type(value) == "string" then kind = value:sub(1, 60) end
        if type(value) == "table" then
            local keys = {}
            for key, entry in pairs(value) do
                if #keys >= 6 then break end
                table.insert(keys, tostring(key):sub(1, 24) .. ":" .. typeof(entry))
            end
            table.sort(keys)
            kind = "table{" .. table.concat(keys, ",") .. "}"
        end
        table.insert(fields, kind)
    end
    return table.concat(fields, " / ")
end

local function recordaimpacket(...)
    local signature = describeaimpacket(...)
    if packethistory[#packethistory] ~= signature then
        table.insert(packethistory, signature)
        if #packethistory > 4 then table.remove(packethistory, 1) end
    end
    lastpacket = signature
end

local function getaimreport()
    local lockmethod = cfg['silent aimbot']['lock method']
    local targetplayer = nil
    if currenttarget and currenttarget.Parent then
        targetplayer = players:GetPlayerFromCharacter(currenttarget.Parent)
    end
    local hooks = {}
    if namecallready then table.insert(hooks, "namecall") end
    if directready then table.insert(hooks, "direct") end
    if indexready then table.insert(hooks, "index") end
    return table.concat({
        "Kona aim diagnostics (client routing; no confirmed server hit)",
        "place=" .. tostring(game.PlaceId) .. " | lock method=" .. tostring(lockmethod),
        "enabled=" .. tostring(cfg['silent aimbot']['enabled']) .. " | active=" .. tostring(silentaimactive),
        "target=" .. (targetplayer and targetplayer.DisplayName or "none") .. " | part=" .. tostring(currenttarget and currenttarget.Name),
        "remote=" .. (MainEvent and MainEvent:GetFullName() or "not found"),
        "hooks=" .. (#hooks > 0 and table.concat(hooks, "+") or "none"),
        "client rewrites=" .. tostring(redirectedpackets) .. " | weapon rewrites=" .. tostring(weaponpackets),
        "last command=" .. tostring(lastaimcommand or "none") .. " | last outgoing=" .. (lastpacket or "none observed"),
        "state=" .. tostring(aimstatus),
        "recent packets=" .. (#packethistory > 0 and table.concat(packethistory, " ; ") or "none"),
    }, "\n")
end
KonaEnv.getAimReport = getaimreport

local function getaimshortstatus()
    local hooks = {}
    if namecallready then table.insert(hooks, "namecall") end
    if directready then table.insert(hooks, "direct") end
    if indexready then table.insert(hooks, "index") end
    return string.format(
        "Remote: %s | hooks: %s\nRewrites: %d (weapon %d) | State: %s",
        MainEvent and MainEvent.Name or "not found",
        #hooks > 0 and table.concat(hooks, "+") or "none",
        redirectedpackets,
        weaponpackets,
        aimstatus
    )
end

local function getsilentposition()
    if konaKilled then return nil, nil end
    if not cfg['silent aimbot']['enabled'] then return nil, nil end
    if not silentaimactive and cfg['targeting']['mode'] ~= 'Automatic' then return nil, nil end
    if not currenttarget or not currenttarget.Parent then
        currenttarget = nil
        if cfg['targeting']['mode'] == 'Automatic' then
            currenttarget = findtarget(cfg['silent aimbot']['fov'], cfg['silent aimbot']['distance check'], false)
        end
        if not currenttarget then return nil, nil end
    end

    local targetpart = currenttarget
    local char = targetpart.Parent
    if not char then return nil, nil end

    local player = players:GetPlayerFromCharacter(char)
    if not player then return nil, nil end

    if playerknocked(player) then return nil, nil end
    if not cansee(targetpart) then return nil, nil end
    if not withindistance(targetpart, cfg['silent aimbot']['distance check']) then return nil, nil end

    if cfg['silent aimbot']['fov']['enabled'] and not mouseinfovconfig(cfg['silent aimbot']['fov'], targetpart) then
        return nil, nil
    end

    local position = predictedpos(targetpart, cfg['silent aimbot'])
    if not position then return nil, nil end
    return position, targetpart
end

local function routeaimpacket(remote, ...)
    local command = select(1, ...)
    local isshot = shotcommands[command]
    lastaimcommand = command

    local lockmethod = cfg['silent aimbot']['lock method']
    if not cfg['silent aimbot']['enabled'] or konaKilled or lockmethod == 'Index' then return nil end

    local position, targetpart = getsilentposition()
    if not position then
        aimstatus = "Select a living target"
        return nil
    end

    if isshot then
        local payload = select(2, ...)
        if typeof(payload) == "Instance" and payload:IsA("BasePart")
            and typeof(select(3, ...)) == "Vector3" and typeof(select(4, ...)) == "Vector3" then
            if not targetpart or not targetpart:IsA("BasePart") then return nil end
            local args = table.pack(...)
            args[4] = position
            args[5] = targetpart
            aimstatus = "Redirecting weapon hit: " .. command
            redirectedpackets = redirectedpackets + 1
            weaponpackets = weaponpackets + 1
            return args
        end
    end

    local payload = select(2, ...)
    local kind = typeof(payload)
    local replacement
    if kind == "Vector3" then
        replacement = position
    elseif kind == "CFrame" then
        replacement = CFrame.new(position)
    elseif type(payload) == "table" then
        -- Only named hit coordinates; origins, normals and spread stay untouched.
        for _, key in ipairs({"MousePos", "MousePosition", "HitPosition", "Hit", "Position"}) do
            local vtype = typeof(payload[key])
            if vtype == "Vector3" or vtype == "CFrame" then
                replacement = replacement or table.clone(payload)
                replacement[key] = vtype == "CFrame" and CFrame.new(position) or position
            end
        end
    end

    if replacement == nil then
        aimstatus = "Unsupported aim payload: " .. command
        return nil
    end

    aimstatus = "Redirecting: " .. command
    redirectedpackets = redirectedpackets + 1
    if isshot then weaponpackets = weaponpackets + 1 end
    return table.pack(command, replacement, select(3, ...))
end

local aimrouting = false
local function routeaim(remote, ...)
    if konaKilled or aimrouting then return nil end
    if not MainEvent then discoveraimremote() end
    if not isaimremote(remote) then return nil end
    recordaimpacket(...)

    local command = select(1, ...)
    if type(command) ~= "string" then return nil end
    if not aimcommands[command] and not shotcommands[command] then return nil end

    aimrouting = true
    local result = table.pack(pcall(routeaimpacket, remote, ...))
    aimrouting = false
    if not result[1] then
        aimstatus = "Router error: " .. tostring(result[2])
        return nil
    end
    return result[2]
end

-- Hook wrappers: every hook is optional and installed independently under pcall,
-- so one unsupported executor hook cannot abort the rest of the script.
local function wrapcclosure(callback)
    if type(newcclosure) == "function" then
        local ok, wrapped = pcall(newcclosure, callback)
        if ok and type(wrapped) == "function" then return wrapped end
    end
    return callback
end

local namecallhookfn = nil
local namecallprevious = nil
local function installnamecall()
    if type(getnamecallmethod) ~= "function" then return false end
    local previous
    local callback = wrapcclosure(LPH_NO_VIRTUALIZE(function(self, ...)
        if konaKilled then return previous(self, ...) end
        if getnamecallmethod() == "FireServer" then
            local redirected = routeaim(self, ...)
            if redirected then return previous(self, table.unpack(redirected, 1, redirected.n)) end
        end
        return previous(self, ...)
    end))
    if type(hookmetamethod) == "function" then
        previous = hookmetamethod(game, "__namecall", callback)
    elseif type(getrawmetatable) == "function" and type(setreadonly) == "function" then
        local metatable = getrawmetatable(game)
        previous = metatable.__namecall
        setreadonly(metatable, false)
        metatable.__namecall = callback
        setreadonly(metatable, true)
    else
        return false
    end
    if type(previous) ~= "function" then return false end
    namecallprevious = previous
    namecallhookfn = callback
    return true
end
local namecallok, namecallresult = pcall(installnamecall)
namecallready = namecallok and namecallresult == true
if not namecallready then
    warn("[Kona] __namecall hook unavailable in this executor")
end

local directhookfn = nil
local directprevious = nil
local directtarget = nil
local function installdirectfire()
    if type(hookfunction) ~= "function" then return false end
    local probe = Instance.new("RemoteEvent")
    local fire = probe.FireServer
    probe:Destroy()
    if type(fire) ~= "function" then return false end
    local previous
    local callback = wrapcclosure(LPH_NO_VIRTUALIZE(function(self, ...)
        if konaKilled then return previous(self, ...) end
        local redirected = routeaim(self, ...)
        if redirected then return previous(self, table.unpack(redirected, 1, redirected.n)) end
        return previous(self, ...)
    end))
    previous = hookfunction(fire, callback)
    if type(previous) ~= "function" then return false end
    directprevious = previous
    directhookfn = callback
    directtarget = fire
    return true
end
local directok, directresult = pcall(installdirectfire)
directready = directok and directresult == true
if not directready then
    warn("[Kona] direct FireServer hook unavailable in this executor")
end

-- Index hook: scoped fallback for Index mode (and Auto when no packet hook exists).
-- Only scripts inside the equipped weapon tool can see redirected
-- mouse.Hit / mouse.Target / mouse.UnitRay, so shop and UI code keeps the real mouse.
local indexguard = false
local indexhookfn = nil
local indexprevious = nil
local grm = nil
local rawindexinstalled = false

local function isweaponcaller(caller)
    local character = localplayer.Character
    local tool = character and character:FindFirstChildOfClass("Tool")
    if not caller or not tool or not tool:FindFirstChild("Handle") then return false end
    return caller:IsDescendantOf(tool)
end

local function canredirectmouse(caller)
    if konaKilled or not cfg['silent aimbot']['enabled'] then return false end
    local lockmethod = cfg['silent aimbot']['lock method']
    if lockmethod == 'Index' then
        -- explicit Index mode
    elseif lockmethod == 'Auto' and not namecallready and not directready then
        -- Auto only falls back to Index when no packet hook is available
    else
        return false
    end
    if type(getcallingscript) ~= "function" then return false end
    return isweaponcaller(caller)
end

local function indexcallback(self, key)
    if not indexprevious then return nil end
    if konaKilled or indexguard or self ~= mouse then return indexprevious(self, key) end
    if key ~= "Hit" and key ~= "Target" and key ~= "UnitRay" then return indexprevious(self, key) end
    if not canredirectmouse(getcallingscript()) then return indexprevious(self, key) end

    indexguard = true
    local ok, position, targetpart = pcall(getsilentposition)
    indexguard = false
    if ok and position then
        if key == "Hit" then
            return CFrame.new(position)
        elseif key == "Target" then
            if targetpart then return targetpart end
        elseif key == "UnitRay" and Ray and Ray.new then
            local cam = workspace.CurrentCamera or camera
            local origin = cam and cam.CFrame.Position
            if origin then
                local direction = position - origin
                if direction.Magnitude > 0 then
                    return Ray.new(origin, direction.Unit)
                end
            end
        end
    end
    return indexprevious(self, key)
end

local function installindex()
    local callback = wrapcclosure(LPH_NO_VIRTUALIZE(indexcallback))
    if type(hookmetamethod) == "function" then
        local ok, previous = pcall(hookmetamethod, game, "__index", callback)
        if ok and type(previous) == "function" then
            indexprevious = previous
            indexhookfn = callback
            return true
        end
    end
    if type(getrawmetatable) == "function" and type(setreadonly) == "function" then
        local metatable = getrawmetatable(game)
        local previous = metatable and metatable.__index
        if type(previous) ~= "function" then return false end
        setreadonly(metatable, false)
        metatable.__index = callback
        setreadonly(metatable, true)
        grm = metatable
        rawindexinstalled = true
        indexprevious = previous
        indexhookfn = callback
        return true
    end
    return false
end
local indexok, indexresult = pcall(installindex)
indexready = indexok and indexresult == true
if not indexready then
    warn("[Kona] __index hook unavailable in this executor")
end

-- Spread modifier hook
local randomorigin = math.random
local oldrandom = nil
local randomhookfn = LPH_NO_VIRTUALIZE(function(...)
    if konaKilled or not oldrandom then return randomorigin(...) end
    local args = {...}
    local count = select("#", ...)

    if (count == 0 or count == 2) and (count == 0 or (args[1] == -0.05 and args[2] == 0.05) or (args[1] == -0.1 and args[2] == 0.1)) then
        if cfg['spread modifications']['enabled'] then
            if cfg['spread modifications']['specific weapons']['enabled'] then
                local tool = localplayer.Character and localplayer.Character:FindFirstChildOfClass("Tool")
                if tool then
                    local wname = tool.Name
                    local found = false

                    for _, weapon in pairs(cfg['spread modifications']['specific weapons']['weapons']) do
                        if wname == weapon then
                            found = true
                            break
                        end
                    end

                    if found then
                        return oldrandom(...) * (cfg['spread modifications']['amount'] / 100)
                    end
                end
            else
                return oldrandom(...) * (cfg['spread modifications']['amount'] / 100)
            end
        end
    end

    return oldrandom(...)
end)
local randomok, randomresult = pcall(hookfunction, math.random, randomhookfn)
if randomok and type(randomresult) == "function" then
    oldrandom = randomresult
else
    randomhookfn = nil
    warn("[Kona] spread hook unavailable in this executor")
end

local function restorehooks()
    if type(restorefunction) == "function" then
        if directhookfn then pcall(restorefunction, directhookfn) end
        if directtarget then pcall(restorefunction, directtarget) end
        if randomhookfn then pcall(restorefunction, randomhookfn) end
        pcall(restorefunction, math.random)
    end
    if type(getrawmetatable) == "function" and type(setreadonly) == "function" then
        pcall(function()
            local metatable = grm or getrawmetatable(game)
            if not metatable then return end
            local writable = false
            if indexhookfn and metatable.__index == indexhookfn and indexprevious then
                setreadonly(metatable, false)
                writable = true
                metatable.__index = indexprevious
            end
            if namecallhookfn and metatable.__namecall == namecallhookfn and namecallprevious then
                if not writable then setreadonly(metatable, false); writable = true end
                metatable.__namecall = namecallprevious
            end
            if writable or rawindexinstalled then
                setreadonly(metatable, true)
            end
        end)
    end
end

local function addesp(player)
    if player == localplayer then return end
    if not cfg['esp']['enabled'] then return end

    local esp = {
        player = player,
        nametag = Drawing.new("Text"),
    }

    esp.nametag.Size = 14
    esp.nametag.Center = true
    esp.nametag.Outline = true
    esp.nametag.OutlineColor = Color3.fromRGB(0, 0, 0)
    esp.nametag.Color = cfg['esp']['color']
    esp.nametag.Font = Drawing.Fonts.Plex
    esp.nametag.Visible = false
    esp.nametag.ZIndex = 1000

    esplabels[player.UserId] = esp
end

local function removeesp(player)
    local esp = esplabels[player.UserId]
    if esp then
        esp.nametag:Remove()
        esplabels[player.UserId] = nil
    end
end

for _, player in pairs(players:GetPlayers()) do
    if player ~= localplayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        addesp(player)
    end

    player.CharacterAdded:Connect(function(char)
        removeesp(player)
        char:WaitForChild("HumanoidRootPart")
        task.wait(0.1)
        addesp(player)
    end)

    player.CharacterRemoving:Connect(function()
        removeesp(player)
    end)
end

players.PlayerAdded:Connect(function(player)
    if player ~= localplayer then
        player.CharacterAdded:Connect(function(char)
            removeesp(player)
            char:WaitForChild("HumanoidRootPart")
            task.wait(0.1)
            addesp(player)
        end)

        player.CharacterRemoving:Connect(function()
            removeesp(player)
        end)
    end
end)

players.PlayerRemoving:Connect(function(player)
    removeesp(player)
end)

if localplayer.Character then
    watchchar(localplayer.Character)
    oncharspiderman(localplayer.Character)
    applyheadless(localplayer.Character)
end

localplayer.CharacterAdded:Connect(function(char)
    speedenabled = false
    watchchar(char)
    oncharspiderman(char)
    task.defer(function()
        applyheadless(char)
    end)
end)

local backpacktools = localplayer.Backpack:GetChildren()
for i = 1, #backpacktools do
    local v = backpacktools[i]
    if v:IsA("Tool") then
        setuptool(v)
    end
end

localplayer.Backpack.ChildAdded:Connect(function(v)
    if v:IsA("Tool") then
        setuptool(v)
    end
end)

task.spawn(function()
    while task.wait(2) do
        if localplayer.Character then
            local hum = localplayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and not walljumpconnection then
                setupwalljumpreset()
            end
        end
    end
end)

uis.InputBegan:Connect(function(input, processed)
    if processed then return end

    -- Panic key: destroy UI and clean up
    local panicOk, panicKey = pcall(function() return Enum.KeyCode[cfg['binds']['panic']] end)
    if panicOk and input.KeyCode == panicKey then
        konaKilled = true
        silentaimactive = false
        camlockactive = false
        triggerenabled = false
        superjumpenabled = false
        speedenabled = false
        currenttarget = nil
        aimstatus = "Disabled (panic)"
        pcall(restorehooks)
        if KonaEnv.aimStatusLabel then
            KonaEnv.aimStatusLabel.Text = "Panic: hooks disabled"
        end

        local pg = localplayer:FindFirstChild("PlayerGui")
        if pg then
            local sg = pg:FindFirstChild("KonaUI")
            if sg then sg:Destroy() end
        end
        for _, part in pairs(fovparts) do
            if part and part.Parent then part:Destroy() end
        end
        for _, lines in pairs(fov2dboxes) do
            for _, line in pairs(lines) do
                if line.Remove then line:Remove() end
            end
        end
        if targetline then targetline:Remove() end
        if type(espdata) == "table" then
            for _, data in pairs(espdata) do
                if data.text then data.text:Remove() end
                if data.line then data.line:Remove() end
            end
        end
        for userid, esp in pairs(esplabels) do
            if esp.nametag then esp.nametag:Remove() end
            esplabels[userid] = nil
        end
        local hum = localplayer.Character and localplayer.Character:FindFirstChild("Humanoid")
        if hum then
            hum.UseJumpPower = false
            hum.WalkSpeed = 16
            hum.JumpPower = 50
        end
        cfg['hitbox expander']['enabled'] = false
        cfg['silent aimbot']['enabled'] = false
        cfg['camera aimbot']['enabled'] = false
        cfg['trigger bot']['enabled'] = false
        cfg['esp']['enabled'] = false
        cfg['super jump']['enabled'] = false
        cfg['speed modifications']['enabled'] = false
        cfg['spiderman']['enabled'] = false
        cfg['headless']['enabled'] = false
        cfg['spread modifications']['enabled'] = false
        for _, player in pairs(players:GetPlayers()) do
            if player ~= localplayer and player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then hrp.Size = Vector3.new(2, 2, 1); hrp.Transparency = 1; hrp.CanCollide = true end
            end
        end
        return
    end

    if input.KeyCode == Enum.KeyCode.Space then
        if cfg['spiderman']['enabled'] then
            local char = localplayer.Character
            if char then
                local hum = char:FindFirstChild("Humanoid")
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hum and hrp then
                    local state = hum:GetState()
                    if state == Enum.HumanoidStateType.Freefall and touchingwall() and not haswalljumped then
                        haswalljumped = true
                        local power = getjumppower()
                        hum:ChangeState(Enum.HumanoidStateType.Jumping)
                        local elapsed = 0
                        task.spawn(function()
                            while elapsed < 0.1 do
                                local dt = task.wait()
                                elapsed = elapsed + dt
                                if hrp and hrp.Parent then
                                    hrp.AssemblyLinearVelocity = Vector3.new(
                                        hrp.AssemblyLinearVelocity.X,
                                        power,
                                        hrp.AssemblyLinearVelocity.Z
                                    )
                                end
                            end
                        end)
                    end
                end
            end
        end
    end

    if input.KeyCode == Enum.KeyCode[cfg['binds']['silent aim']] then
        if cfg['targeting']['mode'] == 'Select' then
            if cfg['silent aimbot']['mode'] == 'Toggle' then
                silentaimactive = not silentaimactive
                if not silentaimactive then
                    if not camlockactive then
                        currenttarget = nil
                        lastvisibletarget = nil
                        targetline.Visible = false
                    end
                else
                    local target = findtarget(cfg['silent aimbot']['fov'], cfg['silent aimbot']['distance check'], false)
                    if target then
                        currenttarget = target
                        lastvisibletarget = target
                        updatefovbox(fovparts.silentaim, fov2dboxes.silentaim, cfg['silent aimbot']['fov'], true)
                    end
                end
            elseif cfg['silent aimbot']['mode'] == 'Hold' then
                local target = findtarget(cfg['silent aimbot']['fov'], cfg['silent aimbot']['distance check'], false)
                if target then
                    currenttarget = target
                    lastvisibletarget = target
                    silentaimactive = true
                    updatefovbox(fovparts.silentaim, fov2dboxes.silentaim, cfg['silent aimbot']['fov'], true)
                end
            end
        end
    end

    if input.KeyCode == Enum.KeyCode[cfg['binds']['cam lock']] then
        if cfg['camera aimbot']['mode'] == 'Toggle' then
            if camlockactive then
                camlockactive = false
                if not silentaimactive and cfg['targeting']['mode'] ~= 'Automatic' then
                    currenttarget = nil
                    lastvisibletarget = nil
                    targetline.Visible = false
                end
            else
                local target = findtarget(cfg['camera aimbot']['fov'], cfg['camera aimbot']['distance check'], true)
                if target then
                    currenttarget = target
                    lastvisibletarget = target
                    camlockactive = true
                    updatefovbox(fovparts.camlock, fov2dboxes.camlock, cfg['camera aimbot']['fov'], true)
                end
            end
        elseif cfg['camera aimbot']['mode'] == 'Hold' then
            local target = findtarget(cfg['camera aimbot']['fov'], cfg['camera aimbot']['distance check'], true)
            if target then
                currenttarget = target
                lastvisibletarget = target
                camlockactive = true
                updatefovbox(fovparts.camlock, fov2dboxes.camlock, cfg['camera aimbot']['fov'], true)
            end
        end
    end

    if input.KeyCode == Enum.KeyCode[cfg['binds']['triggerbot']] then
        if cfg['trigger bot']['mode'] == 'Toggle' then
            triggerenabled = not triggerenabled
        elseif cfg['trigger bot']['mode'] == 'Hold' then
            triggerenabled = true
        end
    end

    if input.KeyCode == Enum.KeyCode[cfg['binds']['super jump']] then
        if cfg['super jump']['enabled'] then
            superjumpenabled = not superjumpenabled
        end
    end

    if input.KeyCode == Enum.KeyCode[cfg['binds']['esp']] then
        cfg['esp']['enabled'] = not cfg['esp']['enabled']
        if cfg['esp']['enabled'] then
            for _, player in pairs(players:GetPlayers()) do
                if player ~= localplayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    if not esplabels[player.UserId] then
                        addesp(player)
                    end
                end
            end
        end
    end

    if input.KeyCode == Enum.KeyCode[cfg['binds']['speed']] then
        if cfg['speed modifications']['enabled'] then
            speedenabled = not speedenabled
        end
    end
end)

uis.InputEnded:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode[cfg['binds']['silent aim']] then
        if cfg['targeting']['mode'] == 'Select' then
            if cfg['silent aimbot']['mode'] == 'Hold' then
                silentaimactive = false
                if not camlockactive then
                    currenttarget = nil
                    lastvisibletarget = nil
                    targetline.Visible = false
                end
            end
        end
    end

    if input.KeyCode == Enum.KeyCode[cfg['binds']['cam lock']] then
        if cfg['camera aimbot']['mode'] == 'Hold' then
            camlockactive = false
            if not silentaimactive and cfg['targeting']['mode'] ~= 'Automatic' then
                currenttarget = nil
                lastvisibletarget = nil
                targetline.Visible = false
            end
        end
    end

    if input.KeyCode == Enum.KeyCode[cfg['binds']['triggerbot']] then
        if cfg['trigger bot']['mode'] == 'Hold' then
            triggerenabled = false
        end
    end
end)

runservice.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function(dt)
    if konaKilled then return end
    aimframe = aimframe + 1
    if KonaEnv.aimStatusLabel then
        local now = tick()
        if now - (KonaEnv._lastAimStatusUpdate or 0) >= 0.25 then
            KonaEnv._lastAimStatusUpdate = now
            KonaEnv.aimStatusLabel.Text = getaimshortstatus()
        end
    end
    if cfg['targeting']['mode'] == 'Automatic' then
        local now = tick()
        if now - lasttargetscan >= scanrate then
            lasttargetscan = now
            currenttarget = findtarget(cfg['silent aimbot']['fov'], cfg['silent aimbot']['distance check'], false)
        end
        silentaimactive = currenttarget ~= nil
    end

    if selfknocked() then
        currenttarget = nil
        silentaimactive = false
        camlockactive = false
        lastvisibletarget = nil
        targetline.Visible = false
    end

    triggerbot()

    local hum = localplayer.Character and localplayer.Character:FindFirstChild("Humanoid")
    if hum then
        if superjumpenabled and cfg['super jump']['enabled'] then
            hum.UseJumpPower = true
            if hum.JumpPower ~= cfg['super jump']['jump power'] then
                hum.JumpPower = cfg['super jump']['jump power']
            end
        else
            if hum.JumpPower ~= 50 then
                hum.UseJumpPower = false
                hum.JumpPower = 50
            end
        end

        if cfg['speed modifications']['enabled'] and speedenabled then
            hum.WalkSpeed = 16 * cfg['speed modifications']['multiplier']
        else
            if hum.WalkSpeed ~= 16 then
                hum.WalkSpeed = 16
            end
        end
    end

    for _, player in pairs(players:GetPlayers()) do
        if player ~= localplayer and player.Character then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if cfg['hitbox expander']['enabled'] then
                    hrp.Size = Vector3.new(cfg['hitbox expander']['size'], cfg['hitbox expander']['size'], cfg['hitbox expander']['size'])
                    hrp.CanCollide = false
                    if cfg['hitbox expander']['Visualize'] then
                        hrp.Transparency = 0.7
                        hrp.BrickColor = BrickColor.new("Really blue")
                        hrp.Material = "Neon"
                    else
                        hrp.Transparency = 1
                    end
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                    hrp.CanCollide = true
                end
            end
        end
    end

    updatefovbox(fovparts.silentaim, fov2dboxes.silentaim, cfg['silent aimbot']['fov'], silentaimactive)
    updatefovbox(fovparts.camlock, fov2dboxes.camlock, cfg['camera aimbot']['fov'], camlockactive)
    updatefovbox(fovparts.triggerbot, fov2dboxes.triggerbot, cfg['trigger bot']['fov'], triggerenabled)

    updatetargetline()
    refreshesp()

    if cfg['camera aimbot']['enabled'] then
        applycamlock()
    end
end))
