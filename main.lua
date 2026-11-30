-- infinty hub - game
-- game link
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local LoadStart = tick()

if shared.InfinityHubLoaded then
    return
end
shared.InfinityHubLoaded = true

getgenv().LiquidGlassSkipIntro = true

local LiquidGlass = loadstring(game:HttpGet("https://raw.githubusercontent.com/WithKevinDev/InfinityUI/main/dist/LiquidGlass.lua"))()
LiquidGlass:SetConfigFolder("InfinityHub_Game")

local Window = LiquidGlass:CreateWindow({
    Title = "Infinity Hub",
    Subtitle = "dsc.gg/infinityhubb",
    Icon = "infinity",
    Accent = Color3.fromRGB(0, 255, 200),
    ToggleKey = Enum.KeyCode.RightControl
})

local Connections = {}
local CharacterHumanoid
local OriginalWalkSpeed = 16
local SessionSeconds = 0
local CurrentFPS = 0
local FrameCount = 0
local LastFpsUpdate = tick()
local Unloaded = false

local function Notify(title, body, duration)
    LiquidGlass:Notify({
        Title = title,
        Content = body,
        Type = "Info",
        Duration = duration or 3
    })
end

local function copyText(value)
    local textValue = tostring(value or "")
    if setclipboard then
        setclipboard(textValue)
        Notify("Copied", "Copied to clipboard.")
        return true
    end
    Notify("Clipboard unavailable", textValue, 5)
    return false
end

local function executorInfo()
    local name = "Unknown"
    local version = "Unavailable"
    if type(identifyexecutor) == "function" then
        local ok, result, resultVersion = pcall(identifyexecutor)
        if ok then
            name = tostring(result or name)
            version = tostring(resultVersion or version)
        end
    elseif type(getexecutorname) == "function" then
        local ok, result = pcall(getexecutorname)
        if ok then
            name = tostring(result or name)
        end
    end
    return name .. " | " .. version
end

local function hardwareId()
    return "Unavailable"
end

local function shorten(value, limit)
    local textValue = tostring(value or "")
    local maxLength = tonumber(limit) or 24
    if #textValue <= maxLength then
        return textValue
    end
    return string.sub(textValue, 1, math.max(1, maxLength - 3)) .. "..."
end

local function accountAgeText(days)
    local age = math.max(0, tonumber(days) or 0)
    local years = math.floor(age / 365)
    local months = math.floor((age % 365) / 30)
    local remainingDays = age % 30
    local parts = {}
    if years > 0 then table.insert(parts, years .. "y") end
    if months > 0 then table.insert(parts, months .. "mo") end
    if remainingDays > 0 or #parts == 0 then table.insert(parts, remainingDays .. "d") end
    return table.concat(parts, " ")
end

local function updateCharacter()
    local character = LocalPlayer.Character
    CharacterHumanoid = character and character:FindFirstChildOfClass("Humanoid") or nil
    if CharacterHumanoid then
        OriginalWalkSpeed = CharacterHumanoid.WalkSpeed
    end
end

updateCharacter()
table.insert(Connections, LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.2)
    updateCharacter()
end))

table.insert(Connections, LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
end))

local AboutTab = Window:AddTab({Title = "About", Icon = "info"})
local DashboardTab = Window:AddTab({Title = "Dashboard", Icon = "layout-dashboard"})
local GeneralTab = Window:AddTab({Title = "General", Icon = "user"})
local SettingsTab = Window:AddTab({Title = "Settings", Icon = "settings"})

local LINKS = {
    {Name = "Discord", URL = "https://dsc.gg/infinityhubb", Color = Color3.fromRGB(88, 101, 242)},
    {Name = "TikTok", URL = "https://www.tiktok.com/@infinityhubofficial", Color = Color3.fromRGB(255, 45, 85)},
    {Name = "ScriptBlox", URL = "https://scriptblox.com/u/Infinityhubofficial", Color = Color3.fromRGB(0, 200, 120)},
    {Name = "RScripts", URL = "https://rscripts.net/@InfinityHubb", Color = Color3.fromRGB(255, 140, 0)}
}

local AboutSection = AboutTab:AddSection("Infinity Hub")
AboutSection:AddParagraph({
    Title = "About Infinity Hub",
    Content = "Infinity Hub is a community project focused on a clean interface, useful session information, and tools for experiences you own or are authorized to develop."
})

local LinksSection = AboutTab:AddSection("Links")
for _, link in ipairs(LINKS) do
    LinksSection:AddButton({
        Title = "Copy " .. link.Name .. " Link",
        Callback = function()
            copyText(link.URL)
        end
    })
end

local WelcomeSection = DashboardTab:AddSection("Welcome")
WelcomeSection:AddParagraph({
    Title = "Welcome, " .. LocalPlayer.DisplayName,
    Content = "Thanks for using Infinity Hub. Your session information updates automatically while the window is running."
})

local SessionSection = DashboardTab:AddSection("Session")
local PlayersParagraph = SessionSection:AddParagraph({
    Title = "Players",
    Content = tostring(#Players:GetPlayers()) .. " players in server"
})
local TimeParagraph = SessionSection:AddParagraph({
    Title = "Time in server",
    Content = "0m 0s"
})
local FPSParagraph = SessionSection:AddParagraph({
    Title = "FPS",
    Content = "Calculating..."
})

local DeviceSection = DashboardTab:AddSection("This device")
local ExecutorValue = executorInfo()
DeviceSection:AddButton({
    Title = "Executor: " .. shorten(ExecutorValue, 32) .. " (Copy)",
    Callback = function()
        copyText(ExecutorValue)
    end
})
DeviceSection:AddParagraph({
    Title = "Account age",
    Content = accountAgeText(LocalPlayer.AccountAge) .. " (" .. tostring(LocalPlayer.AccountAge) .. " days)"
})
local HardwareValue = hardwareId()
DeviceSection:AddButton({
    Title = "HWID: " .. HardwareValue .. " (Copy)",
    Callback = function()
        copyText(HardwareValue)
    end
})
DeviceSection:AddParagraph({
    Title = "HWID source",
    Content = "Not collected. This build does not read or store a device identifier."
})

local CharacterSection = GeneralTab:AddSection("Character")
CharacterSection:AddButton({
    Title = "Reset Character",
    Callback = function()
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Health = 0
            Notify("Character", "Character reset requested.")
        else
            Notify("Character", "Character is not currently available.")
        end
    end
})

local SettingsSection = SettingsTab:AddSection("Hub")
SettingsSection:AddButton({
    Title = "Copy Discord Invite",
    Callback = function()
        copyText("https://dsc.gg/infinityhubb")
    end
})
SettingsSection:AddButton({
    Title = "Unload Infinity Hub",
    Callback = function()
        if Unloaded then return end
        Unloaded = true
        for _, connection in ipairs(Connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        if CharacterHumanoid and CharacterHumanoid.Parent then
            CharacterHumanoid.WalkSpeed = OriginalWalkSpeed
        end
        if LiquidGlass and type(LiquidGlass.Unload) == "function" then
            LiquidGlass:Unload()
        end
        shared.InfinityHubLoaded = false
    end
})

table.insert(Connections, Players.PlayerRemoving:Connect(function()
    task.defer(function()
        if PlayersParagraph.SetDesc then
            PlayersParagraph:SetDesc(tostring(#Players:GetPlayers()) .. " players in server")
        end
    end)
end))

table.insert(Connections, RunService.RenderStepped:Connect(function()
    if Unloaded then return end
    FrameCount += 1
    local now = tick()
    if now - LastFpsUpdate >= 1 then
        CurrentFPS = FrameCount
        FrameCount = 0
        LastFpsUpdate = now
    end
end))

task.spawn(function()
    while not Unloaded do
        task.wait(1)
        SessionSeconds += 1
        local minutes = math.floor(SessionSeconds / 60)
        local seconds = SessionSeconds % 60
        if TimeParagraph.SetDesc then
            TimeParagraph:SetDesc(string.format("%dm %ds", minutes, seconds))
        end
        if FPSParagraph.SetDesc then
            FPSParagraph:SetDesc(tostring(CurrentFPS) .. " FPS")
        end
        if PlayersParagraph.SetDesc then
            PlayersParagraph:SetDesc(tostring(#Players:GetPlayers()) .. " players in server")
        end
    end
end)

Notify("Infinity Hub", "Loaded in " .. string.format("%.2f", tick() - LoadStart) .. "s", 5)
