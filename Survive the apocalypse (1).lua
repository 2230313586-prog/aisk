local Library, SaveManager, InterfaceManager = loadstring(game:HttpGet("https://raw.gitcode.com/XiaoYunUwU/XA/raw/main/Library/Fluent.lua"))()
local ESPLibrary = loadstring(game:HttpGet("https://raw.gitcode.com/XiaoYunUwU/XA/raw/main/ESPLibrary.lua"))()
local Options = Library.Options

local Players = cloneref(game:GetService("Players"))
local Lighting = cloneref(game:GetService("Lighting"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local Workspace = cloneref(game:GetService("Workspace"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))

local LP = Players.LocalPlayer
local PlayerCharacter = nil
local PlayerHumanoid = nil
local PlayerRootPart = nil

if LP.Character then
    PlayerCharacter = LP.Character
    PlayerHumanoid = LP.Character:WaitForChild("Humanoid")
    PlayerRootPart = LP.Character:WaitForChild("HumanoidRootPart")
end

Library:GiveSignal(LP.CharacterAdded:Connect(function(newCharacter)
    PlayerCharacter = newCharacter
    PlayerHumanoid = newCharacter:WaitForChild("Humanoid")
    PlayerRootPart = newCharacter:WaitForChild("HumanoidRootPart")
end))

local Window = Library:CreateWindow({
    Title = "survive the apocalypse",
    SubTitle = "",
    TabWidth = 160,
    Size = UDim2.fromOffset(550, 400),
    Acrylic = false,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

local function GetRemote(path)
    local current = ReplicatedStorage:FindFirstChild("Remotes")
    for _, part in ipairs(path) do
        current = current:FindFirstChild(part)
    end
    return current
end

local ItemList = {
    ["all"] = {
        ["Bandage"] = "绷带",
        ["Barbed Wire"] = "铁丝网",
        ["Battery"] = "电池",
        ["Beans"] = "豆子罐头",
        ["Bloxiade"] = "布罗西亚德饮料",
        ["Bloxy Cola"] = "布罗西可乐",
        ["Compound I"] = "化合物 I",
        ["Crowbar"] = "撬棍",
        ["Dumbell"] = "哑铃",
        ["Fuel"] = "燃料",
        ["Grenade"] = "手雷",
        ["Knife"] = "小刀",
        ["Long Ammo"] = "长子弹",
        ["Medium Ammo"] = "中子弹",
        ["Pistol Ammo"] = "手枪子弹",
        ["Revolver"] = "左轮手枪",
        ["Scrap"] = "废料",
        ["Screws"] = "螺丝",
        ["Shells"] = "霰弹",
        ["Spatula"] = "刮刀",
        ["Tray"] = "托盘",
    }
}

local ItemNameToKey = {
    ["全部物品"] = "all items",
    ["绷带"] = "Bandage",
    ["铁丝网"] = "Barbed Wire",
    ["电池"] = "Battery",
    ["豆子罐头"] = "Beans",
    ["布罗西亚德饮料"] = "Bloxiade",
    ["布罗西可乐"] = "Bloxy Cola",
    ["化合物 I"] = "Compound I",
    ["撬棍"] = "Crowbar",
    ["哑铃"] = "Dumbell",
    ["燃料"] = "Fuel",
    ["手雷"] = "Grenade",
    ["小刀"] = "Knife",
    ["长子弹"] = "Long Ammo",
    ["中子弹"] = "Medium Ammo",
    ["手枪子弹"] = "Pistol Ammo",
    ["左轮手枪"] = "Revolver",
    ["废料"] = "Scrap",
    ["螺丝"] = "Screws",
    ["霰弹"] = "Shells",
    ["刮刀"] = "Spatula",
    ["托盘"] = "Tray",
}

local ItemFilterSelected = "all items"

local ItemDropdownOptions = {
    "全部物品",
    "绷带",
    "铁丝网",
    "电池",
    "豆子罐头",
    "布罗西亚德饮料",
    "布罗西可乐",
    "化合物 I",
    "撬棍",
    "哑铃",
    "燃料",
    "手雷",
    "小刀",
    "长子弹",
    "中子弹",
    "手枪子弹",
    "左轮手枪",
    "废料",
    "螺丝",
    "霰弹",
    "刮刀",
    "托盘",
}

local function ShouldShowItem(itemName)
    if ItemFilterSelected == "all items" then
        return ItemList["all"][itemName] ~= nil
    end
    return itemName == ItemFilterSelected
end

local ZombieNames = {
    ["Runner"] = true,
    ["Crawler"] = true,
    ["Riot"] = true,
    ["Zombie"] = true,
}

local function IsPlayerCharacter(model)
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character == model then
            return true
        end
    end
    return false
end

local function IsZombieDead(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then
        return true
    end
    return false
end

local function ApplyZombieHL(model)
    if model:FindFirstChild("_KanlHL") then return end
    if IsPlayerCharacter(model) then return end
    if IsZombieDead(model) then return end
    local hl = Instance.new("Highlight")
    hl.Name = "_KanlHL"
    hl.FillTransparency = 1
    hl.OutlineTransparency = 0
    hl.OutlineColor = Color3.fromRGB(255, 0, 0)
    hl.FillColor = Color3.fromRGB(255, 0, 0)
    hl.Adornee = model
    hl.Parent = model
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.Died:Connect(function()
            local existing = model:FindFirstChild("_KanlHL")
            if existing then
                existing:Destroy()
            end
        end)
    end
end

local function RemoveZombieHL(model)
    local hl = model:FindFirstChild("_KanlHL")
    if hl then hl:Destroy() end
end

local function ApplyPlayerHL(character)
    if character:FindFirstChild("_KanlHL") then return end
    local hl = Instance.new("Highlight")
    hl.Name = "_KanlHL"
    hl.FillTransparency = 1
    hl.OutlineTransparency = 0
    hl.OutlineColor = Color3.fromRGB(0, 255, 0)
    hl.FillColor = Color3.fromRGB(0, 255, 0)
    hl.Adornee = character
    hl.Parent = character
end

local function RemovePlayerHL(character)
    local hl = character:FindFirstChild("_KanlHL")
    if hl then hl:Destroy() end
end

local function RefreshZombieESP()
    local chars = Workspace:FindFirstChild("Characters")
    if not chars then return end
    if not Options.ZombieESP.Value then
        for _, v in ipairs(chars:GetChildren()) do
            RemoveZombieHL(v)
        end
        return
    end
    for _, v in ipairs(chars:GetChildren()) do
        if ZombieNames[v.Name] then
            ApplyZombieHL(v)
        end
    end
end

local function RefreshPlayerESP()
    if not Options.PlayerESP.Value then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                RemovePlayerHL(p.Character)
            end
        end
        return
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            ApplyPlayerHL(p.Character)
        end
    end
end

local function RefreshItemESP()
    if not Options.ItemESP.Value then
        ESPLibrary.Clear("ItemESP")
        return
    end
    local dropped = Workspace:FindFirstChild("DroppedItems")
    if not dropped then return end
    for _, v in ipairs(dropped:GetChildren()) do
        local label = ItemList["all"][v.Name]
        if label and ShouldShowItem(v.Name) then
            ESPLibrary.Add(v, label, Color3.new(1, 1, 1), 15, "ItemESP")
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function(character)
        if Options.PlayerESP.Value then
            task.wait(0.5)
            ApplyPlayerHL(character)
        end
    end)
end))

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LP then
        p.CharacterAdded:Connect(function(character)
            if Options.PlayerESP.Value then
                task.wait(0.5)
                ApplyPlayerHL(character)
            end
        end)
    end
end

local charsFolder = Workspace:FindFirstChild("Characters")
if charsFolder then
    Library:GiveSignal(charsFolder.ChildAdded:Connect(function(v)
        if Options.ZombieESP.Value and ZombieNames[v.Name] then
            task.wait(0.2)
            ApplyZombieHL(v)
        end
    end))
end

Library:GiveSignal(Workspace.ChildAdded:Connect(function(v)
    if v.Name == "Characters" then
        Library:GiveSignal(v.ChildAdded:Connect(function(zombie)
            if Options.ZombieESP.Value and ZombieNames[zombie.Name] then
                task.wait(0.2)
                ApplyZombieHL(zombie)
            end
        end))
    end
end))

Library:GiveSignal(Workspace.DescendantAdded:Connect(function(v)
    local dropped = Workspace:FindFirstChild("DroppedItems")
    if Options.ItemESP.Value and dropped and v:IsDescendantOf(dropped) then
        local label = ItemList["all"][v.Name]
        if label and ShouldShowItem(v.Name) then
            ESPLibrary.Add(v, label, Color3.new(1, 1, 1), 15, "ItemESP")
        end
    end
end))

local Active = false
local Radius = 15

local function GetItemMainPart(itemModel)
    for _, part in ipairs(itemModel:GetChildren()) do
        if part:IsA("BasePart") then
            return part
        end
    end
    return nil
end

local AdjustBackpack = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("Tools") and ReplicatedStorage.Remotes.Tools:FindFirstChild("AdjustBackpack")
local PickUpItem = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("Interaction") and ReplicatedStorage.Remotes.Interaction:FindFirstChild("PickUpItem")

local function PerformAutoPickup()
    local dropped = Workspace:FindFirstChild("DroppedItems")
    if not dropped then return end
    for _, item in ipairs(dropped:GetChildren()) do
        if not Active then break end
        if GetItemMainPart(item) and (GetItemMainPart(item).Position - PlayerRootPart.Position).Magnitude <= Radius then
            if AdjustBackpack then
                AdjustBackpack:FireServer(item)
                task.wait(0.1)
            elseif PickUpItem then
                PickUpItem:FireServer(item)
                task.wait(0.1)
            end
        end
    end
end

Library:GiveSignal(UserInputService.JumpRequest:Connect(function()
    if Options.InfJump.Value and PlayerHumanoid then
        PlayerHumanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end))

Library:GiveSignal(RunService.RenderStepped:Connect(function()
    if Options.WalkSpeed.Value ~= nil and PlayerHumanoid then
        PlayerHumanoid.WalkSpeed = Options.WalkSpeed.Value
    end
    if Options.Noclip.Value and PlayerCharacter then
        for _, part in ipairs(PlayerCharacter:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
    if Options.Fullbright.Value then
        Lighting.Ambient = Color3.new(1, 1, 1)
    else
        Lighting.Ambient = Color3.new(0, 0, 0)
    end
end))

Library:GiveSignal(RunService.Heartbeat:Connect(PerformAutoPickup))

local MainTab = Window:AddTab({
    Title = "主要",
    Icon = ""
})

MainTab:AddSection("自动拾取")
MainTab:AddSlider("PickupRadius", {
    Title = "拾取范围",
    Default = Radius,
    Min = 1,
    Max = 100,
    Rounding = 1,
    Callback = function(Value)
        Radius = tonumber(Value)
    end
})

MainTab:AddToggle("AutoPickup", {
    Title = "自动拾取",
    Default = false,
    Callback = function(Value)
        Active = Value
    end
})

MainTab:AddSection("传送")
MainTab:AddButton({
    Title = "传送到发电机",
    Callback = function()
        LP.Character:FindFirstChild("HumanoidRootPart").CFrame = CFrame.new(0.045, 6.788, -0.105)
    end
})

local ESPTab = Window:AddTab({
    Title = "透视",
    Icon = ""
})

ESPTab:AddSection("玩家透视")
ESPTab:AddToggle("PlayerESP", {
    Title = "玩家透视",
    Default = false,
    Callback = function(Value)
        RefreshPlayerESP()
    end
})

ESPTab:AddSection("僵尸透视")
ESPTab:AddToggle("ZombieESP", {
    Title = "僵尸透视",
    Default = false,
    Callback = function(Value)
        RefreshZombieESP()
    end
})

ESPTab:AddSection("物品透视")
ESPTab:AddToggle("ItemESP", {
    Title = "物品透视",
    Default = false,
    Callback = function(Value)
        if Value then
            RefreshItemESP()
        else
            ESPLibrary.Clear("ItemESP")
        end
    end
})

ESPTab:AddDropdown("ItemESPFilter", {
    Title = "透视物品筛选",
    Values = ItemDropdownOptions,
    Default = "全部物品",
    Callback = function(Value)
        local key = ItemNameToKey[Value]
        ItemFilterSelected = key or "all items"
        if Options.ItemESP.Value then
            ESPLibrary.Clear("ItemESP")
            RefreshItemESP()
        end
    end
})

local PlayerTab = Window:AddTab({
    Title = "其他",
    Icon = ""
})

PlayerTab:AddSlider("WalkSpeed", {
    Title = "速度",
    Default = 16,
    Min = 0,
    Max = 500,
    Rounding = 1,
})

PlayerTab:AddToggle("Noclip", {
    Title = "穿墙",
    Default = false
})

PlayerTab:AddButton({
    Title = "飞行",
    Callback = function()
        loadstring(game:HttpGet("https://raw.gitcode.com/XiaoYunUwU/XA/raw/main/Content/FlyGuiV3"))()
    end
})

PlayerTab:AddToggle("InfJump", {
    Title = "无限跳跃",
    Default = false
})

PlayerTab:AddToggle("Fullbright", {
    Title = "夜视",
    Default = false
})

local SettingsTab = Window:AddTab({
    Title = "设置",
    Icon = "settings"
})

InterfaceManager:SetLibrary(Library)
InterfaceManager:SetFolder("XA-Hub/Fluent")
InterfaceManager:BuildInterfaceSection(SettingsTab)
SaveManager:SetLibrary(Library)
SaveManager:SetFolder("XA-Hub/Fluent/" .. game.PlaceId)
SaveManager:IgnoreThemeSettings()
SaveManager:BuildConfigSection(SettingsTab)
SaveManager:LoadAutoloadConfig()

Window:SelectTab(1)
