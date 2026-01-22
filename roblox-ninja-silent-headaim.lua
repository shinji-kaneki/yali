local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local mouse = localPlayer:GetMouse()
local char, root, humanoid = nil, nil, nil
local MAX_DISTANCE = 400
local LOCK_PART = "Head"

local function updateCharacter()
    char = localPlayer.Character
    if char then
        root = char:FindFirstChild("HumanoidRootPart")
        humanoid = char:FindFirstChildOfClass("Humanoid")
    end
end
localPlayer.CharacterAdded:Connect(updateCharacter)
updateCharacter()

local function getClosestHeadTarget()
    if not char or not root or not humanoid or humanoid.Health <= 0 then return nil end
    local closestHead, minDist = nil, math.huge
    local localPos = root.Position
    for _, p in pairs(Players:GetPlayers()) do
        if p == localPlayer then continue end
        local tChar = p.Character
        local tHead = tChar and tChar:FindFirstChild(LOCK_PART)
        local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
        if not tHead or not tHum or tHum.Health <= 0 then continue end
        local dist = (tHead.Position - localPos).Magnitude
        if dist < minDist and dist <= MAX_DISTANCE then
            minDist, closestHead = dist, tHead
        end
    end
    return closestHead
end

local function silentHeadAim()
    local targetHead = getClosestHeadTarget()
    if not targetHead then return end
    mouse.Hit = CFrame.new(targetHead.Position)
    mouse.Target = targetHead
    mouse.TargetFilter = char
end

-- 适配手机触屏+电脑鼠标 双开火触发
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        pcall(silentHeadAim)
    end
end)

RunService.RenderStepped:Connect(function()
    local targetHead = getClosestHeadTarget()
    if targetHead and humanoid and humanoid.Health > 0 then
        mouse.Hit = CFrame.new(targetHead.Position)
        mouse.Target = targetHead
    end
end)

print("[Roblox Ninja SilentAim] Mobile Support | Head Aim 400 Studs | No View Change")
