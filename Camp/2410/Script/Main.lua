-- CAMP - 2410 Script (Fast Load + Instant Character Reset in ⚙️ Menu)
-- Theme: Blue / Black / White

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
if PlayerGui:FindFirstChild("CAMP_2410_UI") then
    PlayerGui.CAMP_2410_UI:Destroy()
end

local States = {
    ESP_NameGlowDist = false,
    ESP_Tracer = false,
    ESP_Box = false,
    SpeedBoost = false,
    JumpBoost = false,
    InfJump = false
}

local Colors = {
    Black = Color3.fromRGB(15, 18, 24),
    DarkBlue = Color3.fromRGB(22, 38, 70),
    Blue = Color3.fromRGB(35, 110, 220),
    White = Color3.fromRGB(255, 255, 255)
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CAMP_2410_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

-- ปุ่ม "2410!" (ล็อกตำแหน่งไว้ ขยับไม่ได้)
local TogglePos = UDim2.new(0.05, 0, 0.14, 0)
local ToggleSize = UDim2.new(0, 96, 0, 40)

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "Toggle2410"
ToggleBtn.Size = ToggleSize
ToggleBtn.Position = TogglePos
ToggleBtn.BackgroundColor3 = Colors.Black
ToggleBtn.Text = "2410!"
ToggleBtn.TextColor3 = Colors.White
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 18
ToggleBtn.Active = true
ToggleBtn.Draggable = false
ToggleBtn.Parent = ScreenGui

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 10)
ToggleCorner.Parent = ToggleBtn

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Colors.Blue
ToggleStroke.Thickness = 2
ToggleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
ToggleStroke.Parent = ToggleBtn

-- หน้าต่างหลัก (ขยับได้ตลอด แต่พอกดเปิดใหม่จะกลับมาอยู่ใต้ปุ่ม 2410!)
local MainSize = UDim2.new(0, 280, 0, 300)
local function GetDefaultMainPos()
    return UDim2.new(
        TogglePos.X.Scale, TogglePos.X.Offset,
        TogglePos.Y.Scale, TogglePos.Y.Offset + ToggleSize.Y.Offset + 8
    )
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = MainSize
MainFrame.Position = GetDefaultMainPos()
MainFrame.BackgroundColor3 = Colors.Black
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Colors.Blue
MainStroke.Thickness = 2
MainStroke.Parent = MainFrame

-- ระบบลากขยับหน้าต่างสคริปต์ (รองรับทัชสกรีนและเมาส์)
do
    local dragging = false
    local dragStart = Vector2.zero
    local startPos = MainFrame.Position

    MainFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = Vector2.new(input.Position.X, input.Position.Y)
            startPos = MainFrame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
            MainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- หัวข้อด้านบน
local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, 0, 0, 36)
Header.BackgroundColor3 = Colors.DarkBlue
Header.Text = "CAMP - 2410"
Header.TextColor3 = Colors.White
Header.Font = Enum.Font.GothamBold
Header.TextSize = 16
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

-- หน้า 1: ESP
local Page1 = Instance.new("Frame")
Page1.Size = UDim2.new(1, -20, 0, 185)
Page1.Position = UDim2.new(0, 10, 0, 44)
Page1.BackgroundTransparency = 1
Page1.Parent = MainFrame

-- หน้า 2: Movement & Reset (⚙️)
local Page2 = Instance.new("Frame")
Page2.Size = UDim2.new(1, -20, 0, 185)
Page2.Position = UDim2.new(0, 10, 0, 44)
Page2.BackgroundTransparency = 1
Page2.Visible = false
Page2.Parent = MainFrame

local function CreateToggleOption(parent, text, posY, stateKey)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 38)
    Btn.Position = UDim2.new(0, 0, 0, posY)
    Btn.BackgroundColor3 = Colors.DarkBlue
    Btn.Text = "  " .. text
    Btn.TextColor3 = Colors.White
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 13
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.Parent = parent

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Btn

    local Box = Instance.new("Frame")
    Box.Size = UDim2.new(0, 16, 0, 16)
    Box.Position = UDim2.new(1, -26, 0.5, -8)
    Box.BackgroundColor3 = Colors.Black
    Box.Parent = Btn

    local BoxCorner = Instance.new("UICorner")
    BoxCorner.CornerRadius = UDim.new(0, 4)
    BoxCorner.Parent = Box

    local BoxStroke = Instance.new("UIStroke")
    BoxStroke.Color = Colors.White
    BoxStroke.Thickness = 1.5
    BoxStroke.Parent = Box

    Btn.MouseButton1Click:Connect(function()
        States[stateKey] = not States[stateKey]
        if States[stateKey] then
            Box.BackgroundColor3 = Colors.Blue
            Btn.BackgroundColor3 = Color3.fromRGB(28, 55, 105)
        else
            Box.BackgroundColor3 = Colors.Black
            Btn.BackgroundColor3 = Colors.DarkBlue
        end
    end)
end

local function CreateActionOption(parent, text, posY, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 38)
    Btn.Position = UDim2.new(0, 0, 0, posY)
    Btn.BackgroundColor3 = Colors.DarkBlue
    Btn.Text = "  " .. text
    Btn.TextColor3 = Colors.White
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 13
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.Parent = parent

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Btn

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Colors.Blue
    Stroke.Thickness = 1
    Stroke.Parent = Btn

    Btn.MouseButton1Click:Connect(callback)
end

CreateToggleOption(Page1, "มองทะลุเป็น ชื่อ + แสง + ระยะ", 0, "ESP_NameGlowDist")
CreateToggleOption(Page1, "มองทะลุเป็นเส้น", 46, "ESP_Tracer")
CreateToggleOption(Page1, "มองทะลุเป็นบล็อค", 92, "ESP_Box")

CreateToggleOption(Page2, "วิ่งเร็วขึ้น 75%", 0, "SpeedBoost")
CreateToggleOption(Page2, "โดดสูงขึ้น 75%", 46, "JumpBoost")
CreateToggleOption(Page2, "โดดไม่จำกัด", 92, "InfJump")

CreateActionOption(Page2, "รีเซ็ตตัวละคร", 138, function()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.Health = 0
        else
            char:BreakJoints()
        end
    end
end)

-- แถบล่าง: ซ้ายเป็นโปรไฟล์บัญชี / ขวาเป็นปุ่มเล็กมุมโค้ง ⚙️ <-> -
local Footer = Instance.new("Frame")
Footer.Size = UDim2.new(1, -20, 0, 46)
Footer.Position = UDim2.new(0, 10, 1, -54)
Footer.BackgroundTransparency = 1
Footer.Parent = MainFrame

local Avatar = Instance.new("ImageLabel")
Avatar.Size = UDim2.new(0, 42, 0, 42)
Avatar.Position = UDim2.new(0, 0, 0, 2)
Avatar.BackgroundColor3 = Colors.DarkBlue
Avatar.Parent = Footer

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(0, 8)
AvatarCorner.Parent = Avatar

local AvatarStroke = Instance.new("UIStroke")
AvatarStroke.Color = Colors.Blue
AvatarStroke.Thickness = 1.5
AvatarStroke.Parent = Avatar

-- โหลดรูปโปรไฟล์แยก Thread ไม่ให้ UI ค้าง
task.spawn(function()
    local ok, thumb = pcall(function()
        return Players:GetUserThumbnailAsync(
            LocalPlayer.UserId,
            Enum.ThumbnailType.HeadShot,
            Enum.ThumbnailSize.Size100x100
        )
    end)
    if ok and thumb and Avatar then
        Avatar.Image = thumb
    end
end)

local DisplayNameLbl = Instance.new("TextLabel")
DisplayNameLbl.Size = UDim2.new(1, -92, 0, 20)
DisplayNameLbl.Position = UDim2.new(0, 48, 0, 2)
DisplayNameLbl.BackgroundTransparency = 1
DisplayNameLbl.Text = LocalPlayer.DisplayName
DisplayNameLbl.TextColor3 = Colors.White
DisplayNameLbl.Font = Enum.Font.GothamBold
DisplayNameLbl.TextSize = 13
DisplayNameLbl.TextXAlignment = Enum.TextXAlignment.Left
DisplayNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
DisplayNameLbl.Parent = Footer

local RealNameLbl = Instance.new("TextLabel")
RealNameLbl.Size = UDim2.new(1, -92, 0, 18)
RealNameLbl.Position = UDim2.new(0, 48, 0, 22)
RealNameLbl.BackgroundTransparency = 1
RealNameLbl.Text = "@" .. LocalPlayer.Name
RealNameLbl.TextColor3 = Color3.fromRGB(175, 195, 225)
RealNameLbl.Font = Enum.Font.Gotham
RealNameLbl.TextSize = 11
RealNameLbl.TextXAlignment = Enum.TextXAlignment.Left
RealNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
RealNameLbl.Parent = Footer

local GearBtn = Instance.new("TextButton")
GearBtn.Size = UDim2.new(0, 36, 0, 36)
GearBtn.Position = UDim2.new(1, -36, 0.5, -18)
GearBtn.BackgroundColor3 = Colors.Blue
GearBtn.Text = "⚙️"
GearBtn.TextColor3 = Colors.White
GearBtn.Font = Enum.Font.GothamBold
GearBtn.TextSize = 16
GearBtn.Parent = Footer

local GearCorner = Instance.new("UICorner")
GearCorner.CornerRadius = UDim.new(0, 8)
GearCorner.Parent = GearBtn

-- กดปุ่ม "2410!" เพื่อปิด/เปิด และจัดหน้าต่างกลับมาอยู่ใต้ปุ่มอัตโนมัติตอนเปิดใหม่
ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
    if MainFrame.Visible then
        MainFrame.Position = GetDefaultMainPos()
    end
end)

-- กดปุ่ม ⚙️ สลับหน้า และเปลี่ยนปุ่มเป็น "-"
GearBtn.MouseButton1Click:Connect(function()
    if Page1.Visible then
        Page1.Visible = false
        Page2.Visible = true
        GearBtn.Text = "-"
    else
        Page2.Visible = false
        Page1.Visible = true
        GearBtn.Text = "⚙️"
    end
end)

----------------------------------------------------------------
-- Movement
----------------------------------------------------------------
local DefaultWalkSpeed = 16
local DefaultJumpPower = 50
local DefaultJumpHeight = 7.2

RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if States.SpeedBoost then
                hum.WalkSpeed = DefaultWalkSpeed * 1.75
            elseif hum.WalkSpeed == DefaultWalkSpeed * 1.75 then
                hum.WalkSpeed = DefaultWalkSpeed
            end

            if States.JumpBoost then
                if hum.UseJumpPower then
                    hum.JumpPower = DefaultJumpPower * 1.75
                else
                    hum.JumpHeight = DefaultJumpHeight * 1.75
                end
            else
                if hum.UseJumpPower and hum.JumpPower == DefaultJumpPower * 1.75 then
                    hum.JumpPower = DefaultJumpPower
                elseif not hum.UseJumpPower and hum.JumpHeight == DefaultJumpHeight * 1.75 then
                    hum.JumpHeight = DefaultJumpHeight
                end
            end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if States.InfJump then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end
end)

----------------------------------------------------------------
-- ESP (2D Drawing API + Highlight)
----------------------------------------------------------------
local ESP_Objects = {}

local function CreateESP(player)
    if player == LocalPlayer then return end

    local esp = {
        NameDist = Drawing.new("Text"),
        Tracer = Drawing.new("Line"),
        Box = Drawing.new("Square")
    }

    esp.NameDist.Size = 18
    esp.NameDist.Center = true
    esp.NameDist.Outline = true
    esp.NameDist.OutlineColor = Color3.fromRGB(0, 0, 0)
    esp.NameDist.Color = Colors.White
    esp.NameDist.Visible = false

    esp.Tracer.Thickness = 1.5
    esp.Tracer.Color = Colors.White
    esp.Tracer.Visible = false

    esp.Box.Thickness = 1.5
    esp.Box.Filled = false
    esp.Box.Color = Colors.White
    esp.Box.Visible = false

    ESP_Objects[player] = esp
end

local function RemoveESP(player)
    local esp = ESP_Objects[player]
    if esp then
        esp.NameDist:Remove()
        esp.Tracer:Remove()
        esp.Box:Remove()
        ESP_Objects[player] = nil
    end
    if player.Character and player.Character:FindFirstChild("CAMP_Highlight") then
        player.Character.CAMP_Highlight:Destroy()
    end
end

for _, p in ipairs(Players:GetPlayers()) do
    CreateESP(p)
end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(RemoveESP)

RunService.RenderStepped:Connect(function()
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

    for player, esp in pairs(ESP_Objects) do
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        local isValid = char and root and head and hum and hum.Health > 0

        if isValid and States.ESP_NameGlowDist then
            local hl = char:FindFirstChild("CAMP_Highlight")
            if not hl then
                hl = Instance.new("Highlight")
                hl.Name = "CAMP_Highlight"
                hl.FillColor = Colors.White
                hl.OutlineColor = Colors.White
                hl.FillTransparency = 0.5
                hl.OutlineTransparency = 0
                hl.Parent = char
            end
        else
            if char and char:FindFirstChild("CAMP_Highlight") then
                char.CAMP_Highlight:Destroy()
            end
        end

        if isValid then
            local rootPos, onScreen = Camera:WorldToViewportPoint(root.Position)

            if onScreen then
                local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0

                if States.ESP_NameGlowDist then
                    local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 1.2, 0))
                    esp.NameDist.Text = string.format("%s [%dm]", player.Name, dist)
                    esp.NameDist.Position = Vector2.new(headPos.X, headPos.Y - 18)
                    esp.NameDist.Visible = true
                else
                    esp.NameDist.Visible = false
                end

                if States.ESP_Tracer then
                    esp.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, 0)
                    esp.Tracer.To = Vector2.new(rootPos.X, rootPos.Y)
                    esp.Tracer.Visible = true
                else
                    esp.Tracer.Visible = false
                end

                if States.ESP_Box then
                    local topPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.8, 0))
                    local bottomPos = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
                    local height = math.abs(topPos.Y - bottomPos.Y)
                    local width = height * 0.6

                    esp.Box.Size = Vector2.new(width, height)
                    esp.Box.Position = Vector2.new(rootPos.X - width / 2, topPos.Y)
                    esp.Box.Visible = true
                else
                    esp.Box.Visible = false
                end
            else
                esp.NameDist.Visible = false
                esp.Tracer.Visible = false
                esp.Box.Visible = false
            end
        else
            esp.NameDist.Visible = false
            esp.Tracer.Visible = false
            esp.Box.Visible = false
        end
    end
end)
