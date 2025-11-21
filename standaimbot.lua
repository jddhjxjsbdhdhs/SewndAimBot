if not _G.DeltaStandAimBot then
    _G.DeltaStandAimBot = {}
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

local config = {
    Enabled = false,
    MaxDistance = 100,
    AimKey = Enum.KeyCode.F,
    TargetKey = Enum.KeyCode.G,
    SmoothAim = true,
    AimPart = "HumanoidRootPart"
}

local function findStand()
    for _, obj in pairs(workspace:GetChildren()) do
        if obj:FindFirstChild("Humanoid") and obj:FindFirstChild("HumanoidRootPart") then
            if string.lower(obj.Name):find("stand") or obj:GetAttribute("IsStand") then
                return obj
            end
        end
    end
    return nil
end

local function findNearestEnemy(maxDistance)
    local nearestEnemy = nil
    local nearestDistance = maxDistance or config.MaxDistance
    
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player and otherPlayer.Character then
            local enemyChar = otherPlayer.Character
            local enemyRoot = enemyChar:FindFirstChild("HumanoidRootPart")
            local enemyHumanoid = enemyChar:FindFirstChild("Humanoid")
            
            if enemyRoot and enemyHumanoid and enemyHumanoid.Health > 0 then
                local distance = (humanoidRootPart.Position - enemyRoot.Position).Magnitude
                if distance < nearestDistance then
                    nearestDistance = distance
                    nearestEnemy = enemyChar
                end
            end
        end
    end
    
    for _, obj in pairs(workspace:GetChildren()) do
        if obj:FindFirstChild("Humanoid") and obj:FindFirstChild("HumanoidRootPart") then
            local humanoid = obj.Humanoid
            if humanoid.Health > 0 then
                if not string.lower(obj.Name):find("stand") and obj ~= character then
                    local distance = (humanoidRootPart.Position - obj.HumanoidRootPart.Position).Magnitude
                    if distance < nearestDistance then
                        nearestDistance = distance
                        nearestEnemy = obj
                    end
                end
            end
        end
    end
    
    return nearestEnemy, nearestDistance
end

local function smoothAim(standRoot, targetPosition)
    local currentCFrame = standRoot.CFrame
    local targetCFrame = CFrame.lookAt(standRoot.Position, 
        Vector3.new(targetPosition.X, standRoot.Position.Y, targetPosition.Z))
    
    if config.SmoothAim then
        local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local tween = TweenService:Create(standRoot, tweenInfo, {CFrame = targetCFrame})
        tween:Play()
    else
        standRoot.CFrame = targetCFrame
    end
end

local connection
local function startAutoAim()
    if connection then 
        connection:Disconnect() 
        connection = nil
    end
    
    connection = RunService.Heartbeat:Connect(function()
        if not config.Enabled then return end
        
        local stand = findStand()
        if not stand then return end
        
        local enemy, distance = findNearestEnemy(config.MaxDistance)
        if enemy and enemy:FindFirstChild(config.AimPart) then
            local enemyRoot = enemy[config.AimPart]
            
            if stand:FindFirstChild("HumanoidRootPart") then
                local standRoot = stand.HumanoidRootPart
                smoothAim(standRoot, enemyRoot.Position)
                
                if _G.DeltaStandAimBot.Debug then
                    print("Цель: " .. enemy.Name .. " | Дистанция: " .. math.floor(distance))
                end
            end
        end
    end)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == config.AimKey then
        config.Enabled = not config.Enabled
        if config.Enabled then
            print("Авто-наведение ВКЛЮЧЕНО")
            startAutoAim()
        else
            print("Авто-наведение ВЫКЛЮЧЕНО")
            if connection then
                connection:Disconnect()
                connection = nil
            end
        end
    elseif input.KeyCode == config.TargetKey then
        local enemy, distance = findNearestEnemy(150)
        if enemy then
            print("Принудительная цель: " .. enemy.Name .. " | Дистанция: " .. math.floor(distance))
        else
            print("Цели не найдены в радиусе 150 studs")
        end
    end
end)

player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoidRootPart = character:WaitForChild("HumanoidRootPart")
    
    if config.Enabled then
        wait(3)
        startAutoAim()
    end
end)

_G.DeltaStandAimBot.Toggle = function()
    config.Enabled = not config.Enabled
    if config.Enabled then
        print("Авто-наведение ВКЛЮЧЕНО")
        startAutoAim()
    else
        print("Авто-наведение ВЫКЛЮЧЕНО")
        if connection then
            connection:Disconnect()
            connection = nil
        end
    end
end

_G.DeltaStandAimBot.SetDistance = function(distance)
    if type(distance) == "number" and distance > 0 then
        config.MaxDistance = distance
        print("Дистанция изменена на: " .. distance .. " studs")
    else
        print("Неверная дистанция!")
    end
end

_G.DeltaStandAimBot.GetConfig = function()
    return config
end

if _G.DeltaStandAimBot.Connection then
    _G.DeltaStandAimBot.Connection:Disconnect()
end
_G.DeltaStandAimBot.Connection = connection

return _G.DeltaStandAimBot
