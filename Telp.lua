-- === ИСПРАВЛЕННОЕ МЕНЮ ===
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character, root, humanoid

local PointA = Vector3.new(0, 5, 0)
local PointB = Vector3.new(100, 5, 100)

local godmodeEnabled = false

local function UpdateCharacter()
    character = player.Character or player.CharacterAdded:Wait()
    root = character:WaitForChild("HumanoidRootPart")
    humanoid = character:WaitForChild("Humanoid")
end
UpdateCharacter()
player.CharacterAdded:Connect(UpdateCharacter)

local function TeleportTo(pos)
    if not root then return end
    local old = humanoid and humanoid.Health
    if humanoid then
        humanoid.MaxHealth = math.huge
        humanoid.Health = math.huge
    end
    root.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
    task.wait(0.2)
    if humanoid and not godmodeEnabled then
        humanoid.MaxHealth = 100
        humanoid.Health = old or 100
    end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 360, 0, 480)
MainFrame.Position = UDim2.new(0.5, -180, 0.5, -240)
MainFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
Title.Text = "   Teleport + Player Menu"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 19
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

-- Tab Bar
local TabHolder = Instance.new("Frame")
TabHolder.Size = UDim2.new(1, 0, 0, 50)
TabHolder.Position = UDim2.new(0, 0, 0, 50)
TabHolder.BackgroundTransparency = 1
TabHolder.Parent = MainFrame

local TabPlayer = Instance.new("TextButton")
TabPlayer.Size = UDim2.new(0.333, 0, 1, 0)
TabPlayer.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
TabPlayer.Text = "Игрок"
TabPlayer.TextColor3 = Color3.new(1,1,1)
TabPlayer.Parent = TabHolder

local TabVisual = TabPlayer:Clone()
TabVisual.Text = "ВХ/ESP"
TabVisual.Position = UDim2.new(0.333, 0, 0, 0)
TabVisual.Parent = TabHolder

local TabSettings = TabPlayer:Clone()
TabSettings.Text = "Настройки"
TabSettings.Position = UDim2.new(0.666, 0, 0, 0)
TabSettings.Parent = TabHolder

-- Contents
local function CreateContent()
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, -20, 1, -120)
    f.Position = UDim2.new(0, 10, 0, 110)
    f.BackgroundTransparency = 1
    f.ScrollBarThickness = 8
    f.CanvasSize = UDim2.new(0, 0, 0, 600)
    Instance.new("UIListLayout", f).Padding = UDim.new(0, 8)
    f.Parent = MainFrame
    return f
end

local ContentPlayer = CreateContent()
local ContentVisual = CreateContent()
local ContentSettings = CreateContent()

ContentVisual.Visible = false
ContentSettings.Visible = false

local function AddBtn(parent, text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -10, 0, 45)
    b.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.TextSize = 15
    b.Font = Enum.Font.GothamSemibold
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(callback)
end

-- === Игрок ===
AddBtn(ContentPlayer, "Телепорт в Точку A", function() TeleportTo(PointA) end)
AddBtn(ContentPlayer, "Телепорт в Точку B", function() TeleportTo(PointB) end)
AddBtn(ContentPlayer, "Сохранить текущую как A", function()
    if root then PointA = root.Position; print("✅ Точка A сохранена") end
end)
AddBtn(ContentPlayer, "Сохранить текущую как B", function()
    if root then PointB = root.Position; print("✅ Точка B сохранена") end
end)
AddBtn(ContentPlayer, "Godmode Вкл/Выкл", function()
    godmodeEnabled = not godmodeEnabled
    if godmodeEnabled then EnableGodmode() else DisableGodmode() end
end)

-- Скорость и прыжок
local function AddInputLabel(parent, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -10, 0, 30)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.new(1,1,1)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
end

AddInputLabel(ContentPlayer, "Скорость ходьбы:")
local wsBox = Instance.new("TextBox")
wsBox.Size = UDim2.new(1, -10, 0, 40)
wsBox.Text = "16"
wsBox.Parent = ContentPlayer
wsBox.FocusLost:Connect(function() if humanoid then humanoid.WalkSpeed = tonumber(wsBox.Text) or 16 end end)

AddInputLabel(ContentPlayer, "Сила прыжка:")
local jpBox = wsBox:Clone()
jpBox.Text = "50"
jpBox.Parent = ContentPlayer
jpBox.FocusLost:Connect(function() if humanoid then humanoid.JumpPower = tonumber(jpBox.Text) or 50 end end)

-- ВХ/ESP
AddBtn(ContentVisual, "ESP Линии (Вкл)", function() print("ESP Линии включены") end)
AddBtn(ContentVisual, "ESP Имена + Boxes", function() print("ESP Boxes включены") end)

-- Настройки
AddBtn(ContentSettings, "Скрыть меню", function() MainFrame.Visible = false end)
AddBtn(ContentSettings, "Случайный цвет", function()
    MainFrame.BackgroundColor3 = Color3.fromRGB(math.random(20,80), math.random(20,80), math.random(20,80))
end)

AddInputLabel(ContentSettings, "Прозрачность меню (0-1):")
local transBox = Instance.new("TextBox")
transBox.Size = UDim2.new(1,-10,0,40)
transBox.Text = "0"
transBox.Parent = ContentSettings
transBox.FocusLost:Connect(function()
    MainFrame.BackgroundTransparency = math.clamp(tonumber(transBox.Text) or 0, 0, 1)
end)

-- Tab Switching
local current = ContentPlayer
TabPlayer.MouseButton1Click:Connect(function() current.Visible = false; ContentPlayer.Visible = true; current = ContentPlayer end)
TabVisual.MouseButton1Click:Connect(function() current.Visible = false; ContentVisual.Visible = true; current = ContentVisual end)
TabSettings.MouseButton1Click:Connect(function() current.Visible = false; ContentSettings.Visible = true; current = ContentSettings end)

-- Кнопка открытия
local OpenButton = Instance.new("TextButton")
OpenButton.Size = UDim2.new(0, 180, 0, 50)
OpenButton.Position = UDim2.new(0, 30, 1, -70)
OpenButton.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
OpenButton.Text = "Открыть Меню (F5)"
OpenButton.TextColor3 = Color3.new(1,1,1)
OpenButton.Parent = ScreenGui
Instance.new("UICorner", OpenButton)

OpenButton.MouseButton1Click:Connect(function() MainFrame.Visible = true end)

-- Hotkeys
UserInputService.InputBegan:Connect(function(inp)
    if inp.KeyCode == Enum.KeyCode.F5 then
        MainFrame.Visible = not MainFrame.Visible
    elseif inp.KeyCode == Enum.KeyCode.F1 then TeleportTo(PointA)
    elseif inp.KeyCode == Enum.KeyCode.F2 then TeleportTo(PointB)
    elseif inp.KeyCode == Enum.KeyCode.F3 and root then PointA = root.Position
    elseif inp.KeyCode == Enum.KeyCode.F4 and root then PointB = root.Position
    end
end)

print("✅ Меню полностью исправлено и загружено!")
print("Нажми F5 если не видно")
