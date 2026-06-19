local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Key Database (Add your generated keys here)
local AcceptedKeys = {
    -- Weekly Keys
    "BHoipaf091niugDUY3",
    "Xk92LzPq71mNvbWq4K",
    "JpR5tW8mQ0vB1zXy9L",
    
    -- Monthly Keys
    "M7zPq91kLwbN2xTuV5",
    "KjH8gF3dS2aQ1wErTy",
    "ZxCvB65nM43lLkJiHg",
    
    -- Lifetime Keys
    "LIFETIME_aN89uIop12mKxB",
    "LIFETIME_qWerty7890uiOp",
    "LIFETIME_zXyWvUtSrQpOnM"
}

local Window = Rayfield:CreateWindow({
   Name = "Dorna SVM2",
   LoadingTitle = "Dorna Hub",
   LoadingSubtitle = "By xyaz & AI",
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "StreetVoltMiami",
      FileName = "WheelieConfig"
   },
   Discord = {
      Enabled = false,
      Invite = "",
      RememberJoins = true
   },
   -- Key System Integration
   KeySystem = true,
   KeySettings = {
      Title = "Dorna Hub | Verification",
      Subtitle = "Key System",
      Note = "Enter your weekly, monthly, or lifetime authorization key.",
      FileName = "DornaHubKeyConfig", 
      SaveKey = true, 
      GrabKeyFromUrl = false, 
      Key = AcceptedKeys
   }
})

-- Services
local VirtualInputManager = game:GetService("VirtualInputManager")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local localPlayer = Players.LocalPlayer

-- Global Configuration
local Config = {
    Enabled = false,
    AFKRouteEnabled = false,
    Webhook = "Discord-Webhook-Here",
    StatName = "Cash",
    HoldDuration = 0.06,
    IntervalDuration = 0.05,
    CurrentWaypointIndex = 1
}

-- Real Track Waypoints
local StraightawayWaypoints = {}
local lastMoneyValue = 0
local activeVisualLines = {}

-- Safe function to pull core currency numbers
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

-- Helper function to simulate a single Ctrl key press cleanly
local function tapControlKey()
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.LeftControl, false, game)
    task.wait(0.05)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftControl, false, game)
end

-- Render Path Lines (3D Visualizer)
local function clearVisualLines()
    for _, line in ipairs(activeVisualLines) do
        if line then pcall(function() line:Destroy() end) end
    end
    table.clear(activeVisualLines)
end

local function drawPathLines()
    clearVisualLines()
    if not Config.AFKRouteEnabled or #StraightawayWaypoints < 2 then return end
    
    for i = 1, #StraightawayWaypoints - 1 do
        local pA = StraightawayWaypoints[i]
        local pB = StraightawayWaypoints[i+1]
        
        local part = Instance.new("Part")
        part.Name = "RouteVisualLine"
        part.Anchored = true
        part.CanCollide = false
        part.Color = Color3.fromRGB(0, 255, 120)
        part.Material = Enum.Material.Neon
        part.Transparency = 0.4
        
        local dist = (pA - pB).Magnitude
        part.Size = Vector3.new(0.5, 0.5, dist)
        part.CFrame = CFrame.new(pA:Lerp(pB, 0.5), pB)
        part.Parent = workspace
        
        table.insert(activeVisualLines, part)
    end
end

-- Dedicated Low-Stance Macro Thread
task.spawn(function()
    local wasEnabled = false
    
    while true do
        task.wait(0.01)
        if Config.Enabled or Config.AFKRouteEnabled then
            if not wasEnabled then
                tapControlKey()
                task.wait(0.1) 
                wasEnabled = true
            end
            
            lastMoneyValue = getMoneyBalance()
            
            -- Active acceleration push
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.W, false, game)
            task.wait(Config.HoldDuration) 
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.W, false, game)
            
            task.wait(Config.IntervalDuration) 
            
            local currentMoney = getMoneyBalance()
            if currentMoney > lastMoneyValue then
                local profit = currentMoney - lastMoneyValue
                sendDiscordNotification(profit)
            end
        else
            if wasEnabled then
                tapControlKey()
                wasEnabled = false
            end
        end
    end
end)

-- Safe Dynamic Navigation Loop Thread
task.spawn(function()
    while true do
        task.wait(0.02)
        if Config.AFKRouteEnabled and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local root = localPlayer.Character.HumanoidRootPart
            local targetPos = StraightawayWaypoints[Config.CurrentWaypointIndex]
            
            if targetPos then
                local currentPosFlat = Vector3.new(root.Position.X, 0, root.Position.Z)
                local targetPosFlat = Vector3.new(targetPos.X, 0, targetPos.Z)
                local distance = (currentPosFlat - targetPosFlat).Magnitude
                
                if distance > 8 then
                    local targetCFrame = CFrame.new(root.Position, Vector3.new(targetPos.X, root.Position.Y, targetPos.Z))
                    root.CFrame = root.CFrame:Lerp(targetCFrame, 0.25)
                    
                    local currentVel = root.AssemblyLinearVelocity
                    root.AssemblyLinearVelocity = Vector3.new(root.CFrame.LookVector.X * 65, currentVel.Y, root.CFrame.LookVector.Z * 65)
                else
                    if Config.CurrentWaypointIndex < #StraightawayWaypoints then
                        Config.CurrentWaypointIndex = Config.CurrentWaypointIndex + 1
                    else
                        Config.CurrentWaypointIndex = 1 
                    end
                end
            end
        end
    end
end)

--- UI Tab Setup ---
local MainTab = Window:CreateTab("Main Framework", 0)

MainTab:CreateSection("Automation Matrix")

MainTab:CreateToggle({
   Name = "Auto-Wheelie",
   CurrentValue = false,
   Flag = "WheelieToggle",
   Callback = function(Value)
       Config.Enabled = Value
   end,
})

MainTab:CreateToggle({
    Name = "Auto AFK Route",
    CurrentValue = false,
    Flag = "AFKRouteToggle",
    Callback = function(Value)
        if Value and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local root = localPlayer.Character.HumanoidRootPart
            local startPos = root.Position
            local forwardDirection = root.CFrame.LookVector
            
            StraightawayWaypoints = {
                startPos,
                startPos + (forwardDirection * 400),
                startPos + (forwardDirection * 800),
                startPos + (forwardDirection * 1200)
            }
            Config.CurrentWaypointIndex = 1
            Config.AFKRouteEnabled = true
            drawPathLines()
        else
            Config.AFKRouteEnabled = false
            clearVisualLines()
        end
    end,
})

MainTab:CreateSection("Precision Physics Tuning")

MainTab:CreateSlider({
   Name = "W Key Pulse Length (Sec)",
   Min = 0.01,
   Max = 1.0,
   CurrentValue = 0.06,
   Increment = 0.01,
   ValueName = "Seconds",
   Callback = function(Value)
       Config.HoldDuration = Value
   end,
})
