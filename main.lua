local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Global Configuration State (Maintained with working defaults)
local Config = {
    Enabled = false,
    Webhook = "YOUR_WEBHOOK_URL_HERE",
    StatName = "Cash",
    HoldDuration = 0.06,       -- Default set lower to prevent high-tilt wobble
    IntervalDuration = 0.05,   -- Fast recovery timing gap
    TargetDistance = 750,      -- Distance target in meters
    StatTimeframe = 10,        -- Minutes for tracking statistics
    ESPEnabled = false
}

-- Copy of defaults for the reset feature
local Defaults = {
    HoldDuration = 0.06,
    IntervalDuration = 0.05,
    TargetDistance = 750
}

-- Services
local VirtualInputManager = game:GetService("VirtualInputManager")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local localPlayer = Players.LocalPlayer

local lastMoneyValue = 0

-- Safe function to pull core currency numbers from leaderstats
local function getMoneyBalance()
    local leaderstats = localPlayer:FindFirstChild("leaderstats")
    if leaderstats then
        local moneyObj = leaderstats:FindFirstChild(Config.StatName)
        if moneyObj and (moneyObj:IsA("ValueBase") or moneyObj:IsA("IntValue") or moneyObj:IsA("NumberValue")) then
            return moneyObj.Value
        end
    end
    return 0
end

-- Discord Notification Delivery Pipeline
local function sendDiscordNotification(amountMade)
    if Config.Webhook == "YOUR_WEBHOOK_URL_HERE" or Config.Webhook == "" then return end
    
    local data = {
        ["embeds"] = {{
            ["title"] = "🚴 Auto-Wheelie Earnings Update",
            ["description"] = string.format("**Player:** %s\n**Made Per Wheelie:** $%s\n**Total Current Cash:** $%s", localPlayer.Name, tostring(amountMade), tostring(getMoneyBalance())),
            ["color"] = 5763719,
            ["footer"] = {
                ["text"] = "Street Volt Miami 2 Automation"
            },
            ["timestamp"] = DateTime.now():ToIsoDate()
        }}
    }
    
    local finalJson = HttpService:JSONEncode(data)
    local requestFunc = syn and syn.request or request or http_request
    
    if requestFunc then
        task.spawn(function()
            requestFunc({Url = Config.Webhook, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = finalJson})
        end)
    end
end

-- Advanced Client-Side Validation Function
local function ValidateKeyFormat(inputKey)
    if not inputKey then return false end
    -- Enforces your strict format: "SVM
