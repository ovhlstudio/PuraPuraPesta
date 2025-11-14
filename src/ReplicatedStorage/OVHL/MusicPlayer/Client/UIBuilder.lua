--[[
    UI BUILDER (Client) - EXACT MATCH FALLBACK
    Mirip 100% dengan struktur audit
]]

local ClientConfig = require(script.Parent.Parent.ClientConfig)
local Logger = require(game.ReplicatedStorage.OVHL.Core.Logger)

local UIBuilder = {}

-- ==================== HELPER FUNCTIONS ====================
local function createElement(className, props)
    local element = Instance.new(className)
    for prop, value in pairs(props) do
        element[prop] = value
    end
    return element
end

local function addToParent(parent, ...)
    for _, child in ipairs({ ... }) do
        if child then
            child.Parent = parent
        end
    end
    return parent
end

-- ==================== COMPONENT BUILDERS ====================
local function createSongTemplate(parent)
    local songTemplate = createElement("Frame", {
        Name = "SongTemplate",
        Size = UDim2.new(0.981086075, 0, 0.0503755398, 0),
        Position = UDim2.new(0, 0, 0, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.5,
        Visible = false,
    })

    local uiPadding = createElement("UIPadding", {})
    uiPadding.Parent = songTemplate

    local playButton = createElement("ImageButton", {
        Name = "PlayButton",
        Size = UDim2.new(0.0547015034, 0, 0.655012667, 0),
        Position = UDim2.new(0, 9, 0, 9),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Image = "rbxassetid://99826974586084",
        ScaleType = Enum.ScaleType.Fit,
    })

    local songInfo = createElement("TextLabel", {
        Name = "SongInfo",
        Size = UDim2.new(0, 535, 0, 50),
        Position = UDim2.new(0, 59, 0, 1),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Text = "Judul Lagu Disini - Nama Artis Disini - Genre",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 11,
        Font = Enum.Font.SourceSansBold,
    })

    local uiCorner = createElement("UICorner", {})
    uiCorner.Parent = songTemplate

    addToParent(songTemplate, playButton, songInfo)
    songTemplate.Parent = parent

    return songTemplate
end

local function createSongList(parent)
    local songList = createElement("ScrollingFrame", {
        Name = "SongList",
        Size = UDim2.new(0.954595804, 0, 0.634549916, 0),
        Position = UDim2.new(0.0141403871, 0, 0.249422312, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        Visible = true,
        CanvasSize = UDim2.new(0, 0, 2, 0),
        ScrollBarThickness = 12,
    })

    local uiPadding = createElement("UIPadding", {})
    uiPadding.Parent = songList

    -- Create template first
    createSongTemplate(songList)

    local listLayout = createElement("UIListLayout", {
        Name = "UIListLayout",
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 5),
    })
    listLayout.Parent = songList

    return songList
end

local function createManualInput(parent)
    local manualInput = createElement("Frame", {
        Name = "ManualInput",
        Size = UDim2.new(0.772556484, 0, 0.0745996982, 0),
        Position = UDim2.new(0.0141400713, 0, 0.912019074, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.5,
        Visible = true,
    })

    local manualInputBox = createElement("TextBox", {
        Name = "ManualInputBox",
        Size = UDim2.new(0.903685927, 0, 0.991173804, 0),
        Position = UDim2.new(0.0522017479, 0, -6.17439719e-06, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Text = "",
        TextColor3 = Color3.new(0, 0, 0),
        TextSize = 20,
        Font = Enum.Font.SourceSansBold,
    })

    manualInputBox.Parent = manualInput
    return manualInput
end

local function createRightSection(parent)
    local rightSection = createElement("Frame", {
        Name = "RightSection",
        Size = UDim2.new(0.555549145, 0, 0.969984472, 0),
        Position = UDim2.new(0.433247864, 0, 0, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.5,
        Visible = true,
    })

    local uiPadding = createElement("UIPadding", {})
    uiPadding.Parent = rightSection

    -- Banner
    local banner = createElement("ImageLabel", {
        Name = "Banner",
        Size = UDim2.new(0.953614891, 0, 0.214702725, 0),
        Position = UDim2.new(0.0141403871, 0, 0.0202525463, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Image = "rbxassetid://73927432322258",
        ScaleType = Enum.ScaleType.Fit,
    })

    -- Play Button
    local playButton = createElement("TextButton", {
        Name = "PlayButton",
        Size = UDim2.new(0.193461657, 0, 0.0757811293, 0),
        Position = UDim2.new(0.786696851, 0, 0.911331534, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0,
        Visible = true,
        Text = "PLAY",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 18,
        Font = Enum.Font.SourceSansBold,
    })

    local uiCorner = createElement("UICorner", {})
    uiCorner.Parent = playButton

    -- Song List
    local songList = createSongList(rightSection)

    -- Manual Input
    local manualInput = createManualInput(rightSection)

    addToParent(rightSection, banner, playButton, songList, manualInput)
    rightSection.Parent = parent

    return rightSection
end

local function createSeekFrame(parent)
    local seekFrame = createElement("Frame", {
        Name = "SeekFrame",
        Size = UDim2.new(0.888533711, 0, 0.070579119, 0),
        Position = UDim2.new(0.0381855406, 0, 0.528503358, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.fromRGB(85, 0, 0),
        BackgroundTransparency = 1,
        Visible = true,
    })

    local seekBar = createElement("Frame", {
        Name = "SeekBar",
        Size = UDim2.new(1.05353522, 0, 0.319041431, 0),
        Position = UDim2.new(0, 0, 0.113943368, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0,
        Visible = true,
    })

    local seekFill = createElement("Frame", {
        Name = "SeekFill",
        Size = UDim2.new(0.546728969, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.fromRGB(170, 0, 127),
        BackgroundTransparency = 0,
        Visible = true,
    })

    local seekCorner = createElement("UICorner", {})
    seekCorner.Parent = seekFill

    local barCorner = createElement("UICorner", {})
    barCorner.Parent = seekBar

    seekFill.Parent = seekBar

    local timeLabel = createElement("TextLabel", {
        Name = "TimeLabel",
        Size = UDim2.new(0.364859045, 0, 0.590908945, 0),
        Position = UDim2.new(0.312782943, 0, 0.539525568, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Text = "00:00/00:00",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 14,
        Font = Enum.Font.SourceSansBold,
    })

    addToParent(seekFrame, seekBar, timeLabel)
    return seekFrame
end

local function createControlsFrame(parent)
    local controlsFrame = createElement("Frame", {
        Name = "ControlsFrame",
        Size = UDim2.new(0.882828295, 0, 0.146337062, 0),
        Position = UDim2.new(0.0314331651, 0, 0.647987604, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.fromRGB(85, 0, 0),
        BackgroundTransparency = 1,
        Visible = true,
    })

    local prevButton = createElement("ImageButton", {
        Name = "PrevButton",
        Size = UDim2.new(0.166163474, 0, 0.735837162, 0),
        Position = UDim2.new(0.161033526, 0, 0.131893128, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Image = "rbxassetid://79670251694622",
        ScaleType = Enum.ScaleType.Fit,
    })

    local mainActionButton = createElement("ImageButton", {
        Name = "MainActionButton",
        Size = UDim2.new(0.232906252, 0, 1.03140032, 0),
        Position = UDim2.new(0.411254823, 0, -0.0109910946, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Image = "rbxassetid://115098700388769",
        ScaleType = Enum.ScaleType.Fit,
    })

    local nextButton = createElement("ImageButton", {
        Name = "NextButton",
        Size = UDim2.new(0.165215313, 0, 0.731638253, 0),
        Position = UDim2.new(0.720934689, 0, 0.142884225, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Image = "rbxassetid://90318609454611",
        ScaleType = Enum.ScaleType.Fit,
    })

    addToParent(controlsFrame, prevButton, mainActionButton, nextButton)
    return controlsFrame
end

local function createVolumeFrame(parent)
    local volumeFrame = createElement("Frame", {
        Name = "VolumeFrame",
        Size = UDim2.new(0.888533711, 0, 0.070579119, 0),
        Position = UDim2.new(0.0381855406, 0, 0.855894804, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.fromRGB(85, 0, 0),
        BackgroundTransparency = 1,
        Visible = true,
    })

    local volSlider = createElement("Frame", {
        Name = "VolSlider",
        Size = UDim2.new(0.548921406, 0, 0.319041431, 0),
        Position = UDim2.new(0.246153086, 0, 0.364618778, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0,
        Visible = true,
    })

    local volFill = createElement("Frame", {
        Name = "VolFill",
        Size = UDim2.new(0.632286966, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.fromRGB(170, 0, 127),
        BackgroundTransparency = 0,
        Visible = true,
    })

    local fillCorner = createElement("UICorner", {})
    fillCorner.Parent = volFill

    local sliderCorner = createElement("UICorner", {})
    sliderCorner.Parent = volSlider

    volFill.Parent = volSlider

    local volDown = createElement("ImageButton", {
        Name = "VolDown",
        Size = UDim2.new(0.106626496, 0, 1, 0),
        Position = UDim2.new(0, 32, 0, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Image = "rbxassetid://107958927873632",
        ScaleType = Enum.ScaleType.Fit,
    })

    local volUp = createElement("ImageButton", {
        Name = "VolUp",
        Size = UDim2.new(0.106626496, 0, 1, 0),
        Position = UDim2.new(0, 351, 0, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Image = "rbxassetid://89022457631617",
        ScaleType = Enum.ScaleType.Fit,
    })

    addToParent(volumeFrame, volSlider, volDown, volUp)
    return volumeFrame
end

local function createNowPlaying(parent)
    local nowPlaying = createElement("Frame", {
        Name = "NowPlaying",
        Size = UDim2.new(0.416721284, 0, 0.969984472, 0),
        Position = UDim2.new(0, 0, 0, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.5,
        Visible = true,
    })

    local uiPadding = createElement("UIPadding", {})
    uiPadding.Parent = nowPlaying

    -- Album Art
    local albumArt = createElement("ImageLabel", {
        Name = "AlbumArt",
        Size = UDim2.new(0.462788492, 0, 0.338711143, 0),
        Position = UDim2.new(0.252319783, 0, 0.0214960407, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Image = "rbxassetid://110187706327635",
        ScaleType = Enum.ScaleType.Fit,
    })

    -- Now Playing Title
    local nowPlayingTitle = createElement("TextLabel", {
        Name = "NowPlayingTitle",
        Size = UDim2.new(0.767089963, 0, 0.0743272975, 0),
        Position = UDim2.new(0.107585579, 0, 0.356076121, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Text = "Judul Lagu Ada Disini",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 14,
        Font = Enum.Font.SourceSansBold,
    })

    -- Song Artist
    local songArtist = createElement("TextLabel", {
        Name = "SongArtist",
        Size = UDim2.new(0.767090023, 0, 0.0477007292, 0),
        Position = UDim2.new(0.107585579, 0, 0.430854529, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
        Text = "Judul Lagu Ada Disini",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 14,
        Font = Enum.Font.SourceSansBold,
    })

    -- Seek Frame
    local seekFrame = createSeekFrame(nowPlaying)

    -- Controls Frame
    local controlsFrame = createControlsFrame(nowPlaying)

    -- Volume Frame
    local volumeFrame = createVolumeFrame(nowPlaying)

    local uiCorner = createElement("UICorner", {})
    uiCorner.Parent = nowPlaying

    addToParent(nowPlaying, albumArt, nowPlayingTitle, songArtist, seekFrame, controlsFrame, volumeFrame)
    nowPlaying.Parent = parent

    return nowPlaying
end

-- ==================== MAIN UI BUILDER ====================
function UIBuilder:CreateMusicPlayerUI()
    Logger:Info("UI", "🎨 Creating Exact Match Music Player UI (Fallback)...")

    local screenGui = createElement("ScreenGui", {
        Name = ClientConfig.UI.SCREEN_GUI_NAME,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 10,
        Enabled = ClientConfig.UI.START_VISIBLE,
    })

    local mainFrame = createElement("Frame", {
        Name = "MainFrame",
        Size = UDim2.new(0.589457989, 0, 0.613434792, 0),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Visible = true,
    })

    -- Build sections
    createNowPlaying(mainFrame)
    createRightSection(mainFrame)

    mainFrame.Parent = screenGui
    screenGui.Parent = game.Players.LocalPlayer.PlayerGui

    Logger:Info("UI", "✅ Exact Match Music Player UI created successfully")
    return screenGui
end

return UIBuilder
