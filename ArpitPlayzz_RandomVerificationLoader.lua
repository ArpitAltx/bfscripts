--// ArpitPlayzz - Random Verification Loader
--// Place in a LocalScript / execute in your client environment.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--// TIMING
local LOADING_TIME = 240 -- 4 minutes
local STUCK_TIME = 180   -- 3 minutes at 96%
local TOTAL_TIME = 420   -- 7 minutes

--// CLEANUP
local old = playerGui:FindFirstChild("ArpitVerification")
if old then
    old:Destroy()
end

--// RESTORE GAME CONTROLS
local controls
pcall(function()
    local playerModule = require(
        player.PlayerScripts:WaitForChild("PlayerModule")
    )
    controls = playerModule:GetControls()
    controls:Disable()
end)

--// HELPERS
local function create(className, properties, parent)
    local object = Instance.new(className)

    for property, value in pairs(properties) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function tween(object, duration, properties, style, direction)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(
            duration,
            style or Enum.EasingStyle.Quad,
            direction or Enum.EasingDirection.Out
        ),
        properties
    )

    animation:Play()
    return animation
end

local function corner(parent, radius)
    return create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, parent)
end

local function stroke(parent, color, thickness, transparency)
    return create("UIStroke", {
        Color = color,
        Thickness = thickness,
        Transparency = transparency or 0
    }, parent)
end

--// COLORS
local GREEN = Color3.fromRGB(65, 255, 145)
local DARK = Color3.fromRGB(9, 12, 15)
local PANEL = Color3.fromRGB(15, 19, 23)
local MUTED = Color3.fromRGB(135, 145, 150)

--// GUI
local gui = create("ScreenGui", {
    Name = "ArpitVerification",
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

--// BACKGROUND DIM
local dim = create("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
    ZIndex = 1
}, gui)

--// INPUT SHIELD
-- Keeps ordinary underlying game GUI buttons from receiving clicks.
-- Roblox's system menu remains accessible.
local shield = create("TextButton", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "",
    Active = true,
    AutoButtonColor = false,
    ZIndex = 2
}, gui)

--// PARTICLES
local particleLayer = create("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 2
}, gui)

task.spawn(function()
    while gui.Parent do
        local particle = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(
                math.random(0, 100) / 100,
                math.random(0, 100) / 100
            ),
            Size = UDim2.fromOffset(
                math.random(2, 4),
                math.random(2, 4)
            ),
            BackgroundColor3 = GREEN,
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
            ZIndex = 2
        }, particleLayer)

        corner(particle, 20)

        local duration = math.random(25, 60) / 10

        tween(particle, duration, {
            Position = UDim2.fromScale(
                math.clamp(particle.Position.X.Scale +
                    math.random(-15, 15) / 100, 0, 1),
                math.clamp(particle.Position.Y.Scale +
                    math.random(-15, 15) / 100, 0, 1)
            ),
            BackgroundTransparency = 1
        }, Enum.EasingStyle.Sine)

        task.delay(duration, function()
            if particle then
                particle:Destroy()
            end
        end)

        task.wait(math.random(15, 45) / 100)
    end
end)

--// MAIN PANEL
local panel = create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(0.78, 0, 0.78, 0),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    ZIndex = 3
}, gui)

local panelLimit = create("UISizeConstraint", {
    MinSize = Vector2.new(300, 250),
    MaxSize = Vector2.new(850, 700)
}, panel)

corner(panel, 14)

local panelStroke = stroke(panel, GREEN, 1.5, 0.25)

panel.Size = UDim2.fromScale(0.65, 0.65)

tween(panel, 0.65, {
    Size = UDim2.new(0.78, 0, 0.78, 0)
}, Enum.EasingStyle.Back)

--// BORDER GLOW
task.spawn(function()
    while gui.Parent do
        tween(panelStroke, 1.5, {
            Transparency = 0.65
        })
        task.wait(1.5)

        tween(panelStroke, 1.5, {
            Transparency = 0.15
        })
        task.wait(1.5)
    end
end)

--// HEADER
local header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 75),
    BackgroundTransparency = 1,
    ZIndex = 4
}, panel)

local title = create("TextLabel", {
    Position = UDim2.fromOffset(22, 12),
    Size = UDim2.new(1, -44, 0, 30),
    BackgroundTransparency = 1,
    Text = "Security Verification",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 23,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4
}, header)

local subtitle = create("TextLabel", {
    Position = UDim2.fromOffset(23, 43),
    Size = UDim2.new(1, -46, 0, 20),
    BackgroundTransparency = 1,
    Text = "Complete the verification process to continue.",
    TextColor3 = MUTED,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4
}, header)

--// DIVIDER
create("Frame", {
    Position = UDim2.new(0, 0, 0, 75),
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = Color3.fromRGB(40, 48, 53),
    BorderSizePixel = 0,
    ZIndex = 4
}, panel)

--// CAPTCHA BUTTON
local captcha = create("TextButton", {
    Position = UDim2.new(0, 22, 0, 92),
    Size = UDim2.new(1, -44, 0, 48),
    BackgroundColor3 = Color3.fromRGB(24, 30, 34),
    Text = "",
    AutoButtonColor = false,
    ZIndex = 4
}, panel)

corner(captcha, 7)
stroke(captcha, Color3.fromRGB(55, 67, 72), 1)

local checkbox = create("Frame", {
    Position = UDim2.fromOffset(13, 12),
    Size = UDim2.fromOffset(23, 23),
    BackgroundColor3 = Color3.fromRGB(10, 14, 17),
    BorderSizePixel = 0,
    ZIndex = 5
}, captcha)

corner(checkbox, 4)
stroke(checkbox, MUTED, 1)

local checkText = create("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = GREEN,
    TextSize = 19,
    Font = Enum.Font.GothamBold,
    ZIndex = 6
}, checkbox)

local captchaText = create("TextLabel", {
    Position = UDim2.fromOffset(49, 0),
    Size = UDim2.new(1, -60, 1, 0),
    BackgroundTransparency = 1,
    Text = "I'm not a robot",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 5
}, captcha)

--// TERMINAL
local terminal = create("Frame", {
    Position = UDim2.new(0, 22, 0, 154),
    Size = UDim2.new(1, -44, 1, -235),
    BackgroundColor3 = DARK,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 4
}, panel)

corner(terminal, 8)
stroke(terminal, Color3.fromRGB(40, 55, 48), 1)

--// TERMINAL TOP BAR
local terminalTop = create("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Color3.fromRGB(19, 25, 27),
    BorderSizePixel = 0,
    ZIndex = 5
}, terminal)

local consoleTitle = create("TextLabel", {
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.new(0.6, 0, 1, 0),
    BackgroundTransparency = 1,
    Text = "SYSTEM CONSOLE",
    TextColor3 = Color3.fromRGB(180, 190, 185),
    TextSize = 10,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 6
}, terminalTop)

local liveDot = create("Frame", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -14, 0.5, 0),
    Size = UDim2.fromOffset(7, 7),
    BackgroundColor3 = GREEN,
    BorderSizePixel = 0,
    ZIndex = 6
}, terminalTop)

corner(liveDot, 20)

task.spawn(function()
    while gui.Parent do
        tween(liveDot, 0.6, {
            BackgroundTransparency = 0.8
        })
        task.wait(0.6)

        tween(liveDot, 0.6, {
            BackgroundTransparency = 0
        })
        task.wait(0.6)
    end
end)

--// LOG AREA
local logArea = create("ScrollingFrame", {
    Position = UDim2.fromOffset(12, 43),
    Size = UDim2.new(1, -24, 1, -55),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = GREEN,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ZIndex = 5
}, terminal)

local logLayout = create("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
}, logArea)

local function addLog(message, color)
    local label = create("TextLabel", {
        Size = UDim2.new(1, -5, 0, 17),
        BackgroundTransparency = 1,
        Text = "> " .. message,
        TextColor3 = color or Color3.fromRGB(100, 210, 140),
        TextSize = 11,
        Font = Enum.Font.Code,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = false,
        ZIndex = 6
    }, logArea)

    label.LayoutOrder = #logArea:GetChildren()

    task.defer(function()
        logArea.CanvasPosition = Vector2.new(
            0,
            math.max(0, logLayout.AbsoluteContentSize.Y)
        )
    end)
end

--// PROGRESS SECTION
local progressBackground = create("Frame", {
    Position = UDim2.new(0, 22, 1, -68),
    Size = UDim2.new(1, -44, 0, 8),
    BackgroundColor3 = Color3.fromRGB(35, 43, 46),
    BorderSizePixel = 0,
    ZIndex = 5
}, panel)

corner(progressBackground, 10)

local progressFill = create("Frame", {
    Size = UDim2.new(0.01, 0, 1, 0),
    BackgroundColor3 = GREEN,
    BorderSizePixel = 0,
    ZIndex = 6
}, progressBackground)

corner(progressFill, 10)

local percentText = create("TextLabel", {
    Position = UDim2.new(0, 22, 1, -91),
    Size = UDim2.new(1, -44, 0, 18),
    BackgroundTransparency = 1,
    Text = "0%",
    TextColor3 = GREEN,
    TextSize = 12,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 5
}, panel)

local statusText = create("TextLabel", {
    Position = UDim2.new(0, 22, 1, -49),
    Size = UDim2.new(1, -44, 0, 16),
    BackgroundTransparency = 1,
    Text = "WAITING FOR VERIFICATION",
    TextColor3 = MUTED,
    TextSize = 10,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 5
}, panel)

--// CREDIT
local credit = create("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -7),
    Size = UDim2.new(1, -20, 0, 15),
    BackgroundTransparency = 1,
    Text = "Made By ArpitPlayzz",
    TextColor3 = Color3.fromRGB(100, 115, 110),
    TextSize = 10,
    Font = Enum.Font.Gotham,
    ZIndex = 5
}, panel)

--// RANDOM LOG MESSAGES
local messages = {
    "Initializing verification modules...",
    "Preparing session environment...",
    "Checking connection status...",
    "Loading verification components...",
    "Analyzing session parameters...",
    "Establishing secure session...",
    "Synchronizing client interface...",
    "Preparing system resources...",
    "Checking environment response...",
    "Loading authentication interface...",
    "Validating session state...",
    "Refreshing temporary cache...",
    "Processing verification stage...",
    "Waiting for system response...",
    "Rechecking session parameters...",
    "Synchronizing verification data...",
    "Preparing final stage...",
    "Updating internal status...",
    "Session response received.",
    "Verification process continuing...",
    "Checking module availability...",
    "Rebuilding session context...",
    "Refreshing system status...",
    "Waiting for additional response...",
    "Processing pending tasks...",
    "Almost there...",
    "Final checks pending...",
    "Maintaining secure connection...",
    "Preparing completion state..."
}

local function shuffleMessages()
    local copy = table.clone(messages)

    for i = #copy, 2, -1 do
        local j = math.random(1, i)
        copy[i], copy[j] = copy[j], copy[i]
    end

    return copy
end

--// RANDOM PROGRESS CURVE
local function makeProgressSegments()
    local segments = {}
    local count = 18

    local timeWeights = {}
    local progressWeights = {}
    local totalTimeWeight = 0
    local totalProgressWeight = 0

    for i = 1, count do
        local timeWeight = math.random(5, 25)

        local progressWeight
        if math.random(1, 5) == 1 then
            progressWeight = 0
        else
            progressWeight = math.random(1, 20)
        end

        timeWeights[i] = timeWeight
        progressWeights[i] = progressWeight

        totalTimeWeight += timeWeight
        totalProgressWeight += progressWeight
    end

    local elapsed = 0
    local progress = 1

    for i = 1, count do
        local duration = LOADING_TIME * timeWeights[i] / totalTimeWeight
        local increment

        if totalProgressWeight == 0 then
            increment = 95 / count
        else
            increment = 95 * progressWeights[i] / totalProgressWeight
        end

        table.insert(segments, {
            startTime = elapsed,
            endTime = elapsed + duration,
            startProgress = progress,
            endProgress = progress + increment
        })

        elapsed += duration
        progress += increment
    end

    segments[#segments].endTime = LOADING_TIME
    segments[#segments].endProgress = 96

    return segments
end

local function getProgress(segments, elapsed)
    for _, segment in ipairs(segments) do
        if elapsed <= segment.endTime then
            local duration = segment.endTime - segment.startTime

            if duration <= 0 then
                return segment.endProgress
            end

            local alpha = math.clamp(
                (elapsed - segment.startTime) / duration,
                0,
                1
            )

            local eased

            if math.random(1, 2) == 1 then
                eased = alpha * alpha
            else
                eased = 1 - (1 - alpha) * (1 - alpha)
            end

            return segment.startProgress +
                (segment.endProgress - segment.startProgress) * eased
        end
    end

    return 96
end

local function setProgress(value)
    value = math.clamp(value, 0, 96)

    percentText.Text = tostring(math.floor(value)) .. "%"

    tween(progressFill, 0.25, {
        Size = UDim2.new(value / 100, 0, 1, 0)
    })
end

--// REJOIN BUTTON
local function showSuccess()
    statusText.Text = "VERIFICATION SUCCESSFUL!"
    statusText.TextColor3 = GREEN

    percentText.Text = "100%"
    tween(progressFill, 0.5, {
        Size = UDim2.new(1, 0, 1, 0)
    })

    addLog("VERIFICATION SUCCESSFUL!", GREEN)
    addLog("All stages completed.", GREEN)

    local successText = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.48),
        Size = UDim2.new(1, -30, 0, 45),
        BackgroundTransparency = 1,
        Text = "VERIFICATION SUCCESSFUL!",
        TextColor3 = GREEN,
        TextSize = 20,
        Font = Enum.Font.GothamBold,
        ZIndex = 10
    }, panel)

    local rejoin = create("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.62),
        Size = UDim2.fromOffset(180, 42),
        BackgroundColor3 = GREEN,
        Text = "REJOIN",
        TextColor3 = Color3.fromRGB(8, 15, 10),
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
        ZIndex = 11
    }, panel)

    corner(rejoin, 7)

    rejoin.Activated:Connect(function()
        if controls then
            pcall(function()
                controls:Enable()
            end)
        end

        gui:Destroy()
    end)
end

--// START
local started = false

captcha.Activated:Connect(function()
    if started then
        return
    end

    started = true

    checkText.Text = "✓"
    checkbox.BackgroundColor3 = Color3.fromRGB(20, 55, 35)

    captchaText.Text = "Verification started"
    captcha.Active = false

    statusText.Text = "INITIALIZING..."
    addLog("Starting verification sequence...")

    local segments = makeProgressSegments()
    local shuffled = shuffleMessages()
    local messageIndex = 1

    local startTime = os.clock()
    local lastLog = 0
    local nextLogTime = math.random(20, 45) / 10

    while gui.Parent do
        local elapsed = os.clock() - startTime

        if elapsed >= LOADING_TIME then
            break
        end

        local progress = getProgress(segments, elapsed)
        setProgress(progress)

        if elapsed < 60 then
            statusText.Text = "INITIALIZING MODULES..."
        elseif elapsed < 150 then
            statusText.Text = "PROCESSING VERIFICATION..."
        else
            statusText.Text = "FINALIZING SESSION..."
        end

        if elapsed - lastLog >= nextLogTime then
            if messageIndex > #shuffled then
                shuffled = shuffleMessages()
                messageIndex = 1
            end

            addLog(shuffled[messageIndex])
            messageIndex += 1

            lastLog = elapsed
            nextLogTime = math.random(20, 55) / 10
        end

        task.wait(0.15)
    end

    if not gui.Parent then
        return
    end

    --// HOLD AT 96% FOR 3 MINUTES
    setProgress(96)
    percentText.Text = "96%"
    statusText.Text = "FINAL VERIFICATION..."

    addLog("Final verification stage...")
    addLog("Waiting for final response...")

    local stallStart = os.clock()

    while gui.Parent and os.clock() - stallStart < STUCK_TIME do
        task.wait(0.2)
    end

    if not gui.Parent then
        return
    end

    --// COMPLETE
    showSuccess()
end)
