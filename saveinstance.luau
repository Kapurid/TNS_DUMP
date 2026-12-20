local Params = {
    RepoURL = "https://raw.githubusercontent.com/luau/UniversalSynSaveInstance/main/",
    BackupURL = "https://codeberg.org/phoriah/UniversalSynSaveInstance/raw/branch/main/",
    TNS = "saveinstance",
    Extension = ".luau",
    TNS_FOLDER = "TNS_cache/",
}

local function setupTNSStatus()
    local globalenv = (getgenv and getgenv()) or _G
    local CoreGui = game:GetService("CoreGui")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")

    if globalenv.StatusGui and typeof(globalenv.StatusGui) == "Instance" then
        pcall(function()
            globalenv.StatusGui:Destroy()
        end)
    end

    local StatusGui = Instance.new("ScreenGui")
    StatusGui.Name = "TNS_DUMP_STATUS"
    StatusGui.DisplayOrder = 2000000000
    StatusGui.IgnoreGuiInset = true
    StatusGui.OnTopOfCoreBlur = true
    StatusGui.ResetOnSpawn = false

    local parented = false
    if gethui then
        parented = pcall(function()
            StatusGui.Parent = gethui()
        end)
    end
    if not parented and protectgui then
        pcall(protectgui, StatusGui)
        parented = pcall(function()
            StatusGui.Parent = CoreGui
        end)
    end
    if not parented then
        local robloxGui = CoreGui:FindFirstChild("RobloxGui")
        StatusGui.Parent = robloxGui or CoreGui
    end

    -- Hidden template cloned by upstream UniversalSynSaveInstance
    local StatusText = Instance.new("TextLabel")
    StatusText.Name = "TNSStatusTemplate"
    StatusText.Visible = false
    StatusText.BackgroundTransparency = 1
    StatusText.Size = UDim2.new(0, 0, 0, 0)
    StatusText.Text = "Starting..."

    -- TNS_DUMP Status Card UI
    local Card = Instance.new("Frame")
    Card.Name = "TNSStatusCard"
    Card.AnchorPoint = Vector2.new(0.5, 1)
    Card.Position = UDim2.new(0.5, 0, 1, -24)
    Card.Size = UDim2.new(0, 380, 0, 74)
    Card.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
    Card.BackgroundTransparency = 0.08
    Card.BorderSizePixel = 0
    Card.Visible = false
    Card.Parent = StatusGui

    local CardCorner = Instance.new("UICorner")
    CardCorner.CornerRadius = UDim.new(0, 10)
    CardCorner.Parent = Card

    local CardStroke = Instance.new("UIStroke")
    CardStroke.Color = Color3.fromRGB(58, 70, 96)
    CardStroke.Thickness = 1
    CardStroke.Transparency = 0.25
    CardStroke.Parent = Card

    local Title = Instance.new("TextLabel")
    Title.BackgroundTransparency = 1
    Title.Position = UDim2.new(0, 14, 0, 8)
    Title.Size = UDim2.new(1, -100, 0, 18)
    Title.Font = Enum.Font.GothamBold
    Title.Text = "TNS_DUMP"
    Title.TextColor3 = Color3.fromRGB(240, 244, 255)
    Title.TextSize = 13
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = Card

    local Badge = Instance.new("TextLabel")
    Badge.AnchorPoint = Vector2.new(1, 0)
    Badge.Position = UDim2.new(1, -14, 0, 8)
    Badge.Size = UDim2.new(0, 68, 0, 18)
    Badge.BackgroundColor3 = Color3.fromRGB(0, 145, 210)
    Badge.BackgroundTransparency = 0.15
    Badge.Font = Enum.Font.GothamBold
    Badge.Text = "RUNNING"
    Badge.TextColor3 = Color3.fromRGB(255, 255, 255)
    Badge.TextSize = 10
    Badge.Parent = Card

    local BadgeCorner = Instance.new("UICorner")
    BadgeCorner.CornerRadius = UDim.new(0, 5)
    BadgeCorner.Parent = Badge

    local Message = Instance.new("TextLabel")
    Message.BackgroundTransparency = 1
    Message.Position = UDim2.new(0, 14, 0, 29)
    Message.Size = UDim2.new(1, -28, 0, 18)
    Message.Font = Enum.Font.Code
    Message.Text = "Starting..."
    Message.TextColor3 = Color3.fromRGB(195, 206, 224)
    Message.TextSize = 12
    Message.TextTruncate = Enum.TextTruncate.AtEnd
    Message.TextXAlignment = Enum.TextXAlignment.Left
    Message.Parent = Card

    local BarBg = Instance.new("Frame")
    BarBg.Position = UDim2.new(0, 14, 0, 53)
    BarBg.Size = UDim2.new(1, -28, 0, 8)
    BarBg.BackgroundColor3 = Color3.fromRGB(36, 40, 52)
    BarBg.BorderSizePixel = 0
    BarBg.ClipsDescendants = true
    BarBg.Parent = Card

    local BarBgCorner = Instance.new("UICorner")
    BarBgCorner.CornerRadius = UDim.new(1, 0)
    BarBgCorner.Parent = BarBg

    local BarFill = Instance.new("Frame")
    BarFill.Position = UDim2.new(0, 0, 0, 0)
    BarFill.Size = UDim2.new(0.32, 0, 1, 0)
    BarFill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    BarFill.BorderSizePixel = 0
    BarFill.Parent = BarBg

    local BarFillCorner = Instance.new("UICorner")
    BarFillCorner.CornerRadius = UDim.new(1, 0)
    BarFillCorner.Parent = BarFill

    -- Allow dragging the card anywhere on screen
    local dragging = false
    local dragStart, startPos
    Card.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Card.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            Card.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    -- Animate indeterminate progress bar while running
    local state = "running"
    local activeClones = 0
    local animTime = 0
    RunService.Heartbeat:Connect(function(dt)
        if not Card.Visible or state ~= "running" then
            return
        end
        animTime = animTime + dt
        local t = (math.sin(animTime * 3.0) + 1) * 0.5
        BarFill.Size = UDim2.new(0.32, 0, 1, 0)
        BarFill.Position = UDim2.new(t * 0.68, 0, 0, 0)
    end)

    local function updateUI(text)
        text = tostring(text or "")
        Message.Text = text
        local lower = string.lower(text)
        if string.sub(lower, 1, 5) == "saved" then
            state = "done"
            Badge.Text = "DONE"
            Badge.BackgroundColor3 = Color3.fromRGB(39, 174, 96)
            BarFill.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
            BarFill.Position = UDim2.new(0, 0, 0, 0)
            BarFill.Size = UDim2.new(1, 0, 1, 0)
        elseif string.sub(lower, 1, 6) == "failed" then
            state = "failed"
            Badge.Text = "ERROR"
            Badge.BackgroundColor3 = Color3.fromRGB(192, 57, 43)
            BarFill.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
            BarFill.Position = UDim2.new(0, 0, 0, 0)
            BarFill.Size = UDim2.new(1, 0, 1, 0)
        else
            state = "running"
            Badge.Text = "RUNNING"
            Badge.BackgroundColor3 = Color3.fromRGB(0, 145, 210)
            BarFill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
        end
    end

    StatusGui.ChildAdded:Connect(function(child)
        if child:IsA("TextLabel") and child.Name == "TNSStatusTemplate" then
            child.Visible = false
            activeClones = activeClones + 1
            Card.Visible = true
            updateUI(child.Text)

            local conn = child:GetPropertyChangedSignal("Text"):Connect(function()
                updateUI(child.Text)
            end)
            child.AncestryChanged:Connect(function(_, parent)
                if not parent then
                    conn:Disconnect()
                    activeClones = math.max(0, activeClones - 1)
                    if activeClones == 0 then
                        Card.Visible = false
                    end
                end
            end)
        end
    end)

    globalenv.StatusGui = StatusGui
    globalenv.StatusText = StatusText
end

pcall(setupTNSStatus)

local Cache = Params.TNS_FOLDER .. Params.TNS .. Params.Extension
local function fetch(url)
    local ok, src = pcall(game.HttpGet, game, url .. Params.TNS .. Params.Extension, true)
    return ok and src and src ~= "" and loadstring(src, Params.TNS), src
end
local fn, src = fetch(Params.RepoURL)
if not fn and Params.BackupURL then
    fn, src = fetch(Params.BackupURL)
end
if fn then
    task.spawn(function()
        pcall(makefolder, Params.TNS_FOLDER)
        pcall(writefile, Cache, src)
    end)
else
    local ok, cached = pcall(readfile, Cache)
    fn = ok and cached and cached ~= "" and loadstring(cached, Params.TNS)
end
return assert(fn, "Failed to load " .. Params.TNS)()
