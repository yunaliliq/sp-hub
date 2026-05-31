-- DOORS 多功能脚本 (Luau)
-- 使用前请注入到 Roblox 客户端

local ScreenGui = Instance.new("ScreenGui")
local Frame = Instance.new("Frame")
local UICorner = Instance.new("UICorner")
local Title = Instance.new("TextLabel")

-- 创建 GUI
ScreenGui.Name = "DoorsHub"
ScreenGui.Parent = game.CoreGui

Frame.Name = "MainFrame"
Frame.Parent = ScreenGui
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.BorderSizePixel = 0
Frame.Position = UDim2.new(0.05, 0, 0.3, 0)
Frame.Size = UDim2.new(0, 200, 0, 300)
Frame.Active = true
Frame.Draggable = true

UICorner.Parent = Frame
UICorner.CornerRadius = UDim.new(0, 8)

Title.Name = "Title"
Title.Parent = Frame
Title.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
Title.BorderSizePixel = 0
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Text = "DOORS HUB"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 18
Title.Font = Enum.Font.SourceSansBold

local UICornerTitle = Instance.new("UICorner")
UICornerTitle.Parent = Title
UICornerTitle.CornerRadius = UDim.new(0, 8)

-- 按钮创建函数
local function CreateButton(name, yPos, callback)
    local Button = Instance.new("TextButton")
    Button.Parent = Frame
    Button.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    Button.BorderSizePixel = 0
    Button.Position = UDim2.new(0.05, 0, 0, yPos)
    Button.Size = UDim2.new(0.9, 0, 0, 35)
    Button.Text = name
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.TextSize = 14
    Button.Font = Enum.Font.SourceSansBold
    
    local Corner = Instance.new("UICorner")
    Corner.Parent = Button
    Corner.CornerRadius = UDim.new(0, 6)
    
    Button.MouseButton1Click:Connect(callback)
    return Button
end

-- 获取玩家角色
local function getChar()
    return game.Players.LocalPlayer.Character or game.Players.LocalPlayer.CharacterAdded:Wait()
end

local function getHRP()
    local char = getChar()
    return char:FindFirstChild("HumanoidRootPart")
end

-- ========== 功能按钮 ==========

-- 1. Noclip 穿墙
local noclip = false
CreateButton("Noclip 穿墙", 40, function()
    noclip = not noclip
    local char = getChar()
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide ~= nil then
            part.CanCollide = not noclip
        end
    end
    game:GetService("RunService").Stepped:Connect(function()
        if noclip then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide ~= nil then
                    part.CanCollide = false
                end
            end
        end
    end)
end)

-- 2. 加速
local speedOn = false
CreateButton("加速移动", 85, function()
    speedOn = not speedOn
    local hum = getChar():FindFirstChild("Humanoid")
    if hum then
        hum.WalkSpeed = speedOn and 24 or 16
    end
end)

-- 3. ESP (高亮怪物和钥匙)
local espActive = false
CreateButton("ESP 高亮", 130, function()
    espActive = not espActive
    local highlight = function(obj, color)
        local h = Instance.new("Highlight")
        h.FillColor = color
        h.OutlineColor = Color3.new(1, 1, 1)
        h.FillTransparency = 0.5
        h.Parent = obj
    end
    
    if espActive then
        game.Workspace:GetDescendants()
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") then
                if obj.Name:find("Rush") or obj.Name:find("Ambush") or obj.Name:find("Screech") or obj.Name:find("Figure") or obj.Name:find("Seek") or obj.Name:find("Halt") or obj.Name:find("Eyes") then
                    highlight(obj, Color3.fromRGB(255, 0, 0))
                end
                if obj.Name:find("Key") then
                    highlight(obj, Color3.fromRGB(0, 255, 255))
                end
                if obj.Name:find("Book") then
                    highlight(obj, Color3.fromRGB(255, 255, 0))
                end
            end
        end
        workspace.DescendantAdded:Connect(function(obj)
            if espActive and obj:IsA("Model") then
                if obj.Name:find("Rush") or obj.Name:find("Ambush") or obj.Name:find("Screech") then
                    highlight(obj, Color3.fromRGB(255, 0, 0))
                end
            end
        end)
    end
end)

-- 4. 全亮/夜视
local fullbright = false
CreateButton("全图变亮", 175, function()
    fullbright = not fullbright
    local lighting = game:GetService("Lighting")
    lighting.Brightness = fullbright and 3 or 2
    lighting.ClockTime = 14
    lighting.FogEnd = fullbright and 10000 or 1000
    lighting.GlobalShadows = not fullbright
end)

-- 5. 自动躲柜子
local autoHide = false
CreateButton("自动躲柜子", 220, function()
    autoHide = not autoHide
    local char = getChar()
    local hrp = getHRP()
    
    while autoHide do
        wait(0.1)
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj.Name:find("Rush") or obj.Name:find("Ambush") then
                if obj:IsA("Model") and obj.PrimaryPart then
                    local dist = (hrp.Position - obj.PrimaryPart.Position).Magnitude
                    if dist < 50 then
                        -- 找最近的柜子
                        for _, closet in ipairs(workspace:GetDescendants()) do
                            if closet.Name:find("Wardrobe") or closet.Name:find("Closet") then
                                if closet:IsA("Model") and closet.PrimaryPart then
                                    local closetDist = (hrp.Position - closet.PrimaryPart.Position).Magnitude
                                    if closetDist < 20 then
                                        char:MoveTo(closet.PrimaryPart.Position)
                                        wait(0.5)
                                        -- 触发隐藏
                                        fireproximityprompt(closet)
                                        break
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end)

print("DOORS Hub 已加载！")