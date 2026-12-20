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

    -- Minimal progress bar at bottom-center
    local BarBg = Instance.new("Frame")
    BarBg.Name = "TNSProgressBar"
    BarBg.AnchorPoint = Vector2.new(0.5, 1)
    BarBg.Position = UDim2.new(0.5, 0, 1, -24)
    BarBg.Size = UDim2.new(0, 320, 0, 20)
    BarBg.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
    BarBg.BackgroundTransparency = 0.2
    BarBg.BorderSizePixel = 0
    BarBg.ClipsDescendants = true
    BarBg.Visible = false
    BarBg.Parent = StatusGui

    local BarBgCorner = Instance.new("UICorner")
    BarBgCorner.CornerRadius = UDim.new(1, 0)
    BarBgCorner.Parent = BarBg

    local BarStroke = Instance.new("UIStroke")
    BarStroke.Color = Color3.fromRGB(255, 255, 255)
    BarStroke.Thickness = 1
    BarStroke.Transparency = 0.85
    BarStroke.Parent = BarBg

    local BarFill = Instance.new("Frame")
    BarFill.Position = UDim2.new(0, 0, 0, 0)
    BarFill.Size = UDim2.new(0.32, 0, 1, 0)
    BarFill.BackgroundColor3 = Color3.fromRGB(0, 185, 255)
    BarFill.BackgroundTransparency = 0.25
    BarFill.BorderSizePixel = 0
    BarFill.Parent = BarBg

    local BarFillCorner = Instance.new("UICorner")
    BarFillCorner.CornerRadius = UDim.new(1, 0)
    BarFillCorner.Parent = BarFill

    local Label = Instance.new("TextLabel")
    Label.BackgroundTransparency = 1
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.Size = UDim2.new(1, -20, 1, 0)
    Label.ZIndex = 2
    Label.Font = Enum.Font.Code
    Label.Text = "Starting..."
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 11
    Label.TextStrokeTransparency = 0.65
    Label.TextTruncate = Enum.TextTruncate.AtEnd
    Label.TextXAlignment = Enum.TextXAlignment.Center
    Label.Parent = BarBg

    local state = "running"
    local activeClones = 0
    local animTime = 0
    RunService.Heartbeat:Connect(function(dt)
        if not BarBg.Visible or state ~= "running" then
            return
        end
        animTime = animTime + dt
        local t = (math.sin(animTime * 3.0) + 1) * 0.5
        BarFill.Size = UDim2.new(0.32, 0, 1, 0)
        BarFill.Position = UDim2.new(t * 0.68, 0, 0, 0)
    end)

    local function updateUI(text)
        text = tostring(text or "")
        Label.Text = text
        local lower = string.lower(text)
        if string.sub(lower, 1, 5) == "saved" then
            state = "done"
            BarFill.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
            BarFill.Position = UDim2.new(0, 0, 0, 0)
            BarFill.Size = UDim2.new(1, 0, 1, 0)
        elseif string.sub(lower, 1, 6) == "failed" then
            state = "failed"
            BarFill.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
            BarFill.Position = UDim2.new(0, 0, 0, 0)
            BarFill.Size = UDim2.new(1, 0, 1, 0)
        else
            state = "running"
            BarFill.BackgroundColor3 = Color3.fromRGB(0, 185, 255)
        end
    end

    StatusGui.ChildAdded:Connect(function(child)
        if child:IsA("TextLabel") and child.Name == "TNSStatusTemplate" then
            child.Visible = false
            activeClones = activeClones + 1
            BarBg.Visible = true
            updateUI(child.Text)

            local conn = child:GetPropertyChangedSignal("Text"):Connect(function()
                updateUI(child.Text)
            end)
            child.AncestryChanged:Connect(function(_, parent)
                if not parent then
                    conn:Disconnect()
                    activeClones = math.max(0, activeClones - 1)
                    if activeClones == 0 then
                        BarBg.Visible = false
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
local function patchSrc(src)
    if not src then
        return src
    end
    -- Redirect upstream cache folder from ussi_cache/ to TNS_cache/
    src = string.gsub(src, "ussi_cache/", Params.TNS_FOLDER)
    return src
end
local function fetch(url)
    local ok, src = pcall(game.HttpGet, game, url .. Params.TNS .. Params.Extension, true)
    if ok and src and src ~= "" then
        src = patchSrc(src)
        return loadstring(src, Params.TNS), src
    end
    return nil, src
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
    if ok and cached and cached ~= "" then
        cached = patchSrc(cached)
        fn = loadstring(cached, Params.TNS)
    end
end
return assert(fn, "Failed to load " .. Params.TNS)()
