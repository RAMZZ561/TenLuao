--[[
    TEN WEAK // DUAL-CORE HUB v1.0
    Target: EVADE & FLICK
    Architecture: Custom Left-Aligned UI, Drawing API, Native Hooks
    Operator: VORD
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- // STATE & CONFIGURATION //
local State = {
    Evade = {
        InfHealth = false,
        AutoRun = false,
        Noclip = false,
        Speed = 16,
        Jump = 50,
        TPHeight = 500
    },
    Flick = {
        ESP = false,
        ESPBox = true,
        ESPTracer = true,
        ESPName = true,
        ESPHealth = true,
        Aimbot = false,
        AimPart = "Head",
        FOV = 150,
        Smooth = 20 -- Percentage 1-100
    }
}

-- // CUSTOM UI ENGINE //
local CoreGui = game:GetService("CoreGui")
if CoreGui:FindFirstChild("TEN_WEAK_DUAL") then CoreGui.TEN_WEAK_DUAL:Destroy() end

local Gui = Instance.new("ScreenGui")
Gui.Name = "TEN_WEAK_DUAL"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = CoreGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 340, 0.7, 0)
Main.Position = UDim2.new(0, 20, 0.5, 0)
Main.AnchorPoint = Vector2.new(0, 0.5)
Main.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 6)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(0, 255, 204)
Stroke.Thickness = 1
Stroke.Transparency = 0.5
Stroke.Parent = Main

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Header.BorderSizePixel = 0
Header.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "TEN WEAK // DUAL CORE [VORD]"
Title.TextColor3 = Color3.fromRGB(220, 220, 220)
Title.Font = Enum.Font.Code
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Drag Logic
local Dragging, DragInput, DragStart, StartPos
Header.InputBegan:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
        Dragging = true
        DragStart = Input.Position
        StartPos = Main.Position
        Input.Changed:Connect(function() if Input.UserInputState == Enum.UserInputState.End then Dragging = false end end)
    end
end)
Header.InputChanged:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then DragInput = Input end
end)
UserInputService.InputChanged:Connect(function(Input)
    if Input == DragInput and Dragging then
        local Delta = Input.Position - DragStart
        Main.Position = UDim2.new(StartPos.X.Scale, StartPos.X.Offset + Delta.X, StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y)
    end
end)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -10, 1, -50)
Scroll.Position = UDim2.new(0, 5, 0, 45)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 2
Scroll.ScrollBarImageColor3 = Color3.fromRGB(0, 255, 204)
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 8)
Layout.Parent = Scroll

-- UI Builders
local function CreateSection(Name)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -10, 0, 30)
    Frame.BackgroundColor3 = Color3.fromRGB(0, 255, 204)
    Frame.BackgroundTransparency = 0.9
    Frame.Parent = Scroll
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 4)
    
    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, -10, 1, 0)
    Lbl.Position = UDim2.new(0, 5, 0, 0)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = Name
    Lbl.TextColor3 = Color3.fromRGB(0, 255, 204)
    Lbl.Font = Enum.Font.GothamBold
    Lbl.TextSize = 12
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.Parent = Frame
end

local function CreateToggle(Name, StateRef, Key)
    local Holder = Instance.new("Frame")
    Holder.Size = UDim2.new(1, -10, 0, 32)
    Holder.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
    Holder.Parent = Scroll
    Instance.new("UICorner", Holder).CornerRadius = UDim.new(0, 4)

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, -60, 1, 0)
    Lbl.Position = UDim2.new(0, 10, 0, 0)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = Name
    Lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
    Lbl.Font = Enum.Font.Gotham
    Lbl.TextSize = 13
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.Parent = Holder

    local Bg = Instance.new("Frame")
    Bg.Size = UDim2.new(0, 36, 0, 18)
    Bg.Position = UDim2.new(1, -46, 0.5, -9)
    Bg.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    Bg.Parent = Holder
    Instance.new("UICorner", Bg).CornerRadius = UDim.new(1, 0)

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 14, 0, 14)
    Circle.Position = UDim2.new(0, 2, 0.5, -7)
    Circle.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
    Circle.Parent = Bg
    Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

    local function Update()
        if StateRef[Key] then
            TweenService:Create(Bg, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(0, 255, 204)}):Play()
            TweenService:Create(Circle, TweenInfo.new(0.2), {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        else
            TweenService:Create(Bg, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(40, 40, 45)}):Play()
            TweenService:Create(Circle, TweenInfo.new(0.2), {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(150, 150, 150)}):Play()
        end
    end

    Holder.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            StateRef[Key] = not StateRef[Key]
            Update()
        end
    end)
    Update()
end

local function CreateSlider(Name, Min, Max, Default, StateRef, Key)
    local Holder = Instance.new("Frame")
    Holder.Size = UDim2.new(1, -10, 0, 50)
    Holder.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
    Holder.Parent = Scroll
    Instance.new("UICorner", Holder).CornerRadius = UDim.new(0, 4)

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, -20, 0, 20)
    Lbl.Position = UDim2.new(0, 10, 0, 5)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = Name .. ": " .. Default
    Lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
    Lbl.Font = Enum.Font.Gotham
    Lbl.TextSize = 12
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.Parent = Holder

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(1, -20, 0, 6)
    Bar.Position = UDim2.new(0, 10, 1, -15)
    Bar.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    Bar.Parent = Holder
    Instance.new("UICorner", Bar).CornerRadius = UDim.new(1, 0)

    local Fill = Instance.new("Frame")
    Fill.BackgroundColor3 = Color3.fromRGB(0, 255, 204)
    Fill.Parent = Bar
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)

    local Indicator = Instance.new("Frame")
    Indicator.Size = UDim2.new(0, 12, 0, 12)
    Indicator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Indicator.Parent = Bar
    Instance.new("UICorner", Indicator).CornerRadius = UDim.new(1, 0)

    StateRef[Key] = Default
    local Percent = (Default - Min) / (Max - Min)
    Fill.Size = UDim2.new(Percent, 0, 1, 0)
    Indicator.Position = UDim2.new(Percent, -6, 0.5, -6)

    local Dragging = false
    Holder.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            Dragging = true
            Input.Changed:Connect(function() if Input.UserInputState == Enum.UserInputState.End then Dragging = false end end)
        end
    end)
    
    UserInputService.InputChanged:Connect(function(Input)
        if Dragging and Input.UserInputType == Enum.UserInputType.MouseMovement then
            local AbsPos = Bar.AbsolutePosition.X
            local AbsSize = Bar.AbsoluteSize.X
            local MouseX = Input.Position.X
            local RelX = math.clamp((MouseX - AbsPos) / AbsSize, 0, 1)
            local Val = math.floor(Min + (Max - Min) * RelX)
            StateRef[Key] = Val
            Lbl.Text = Name .. ": " .. Val
            Fill.Size = UDim2.new(RelX, 0, 1, 0)
            Indicator.Position = UDim2.new(RelX, -6, 0.5, -6)
        end
    end)
end

local function CreateButton(Name, Callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -10, 0, 32)
    Btn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    Btn.Text = Name
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 13
    Btn.Parent = Scroll
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 4)
    Btn.MouseButton1Click:Connect(Callback)
end

local function CreateDropdown(Name, Options, StateRef, Key)
    local Holder = Instance.new("Frame")
    Holder.Size = UDim2.new(1, -10, 0, 32)
    Holder.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
    Holder.ClipsDescendants = true
    Holder.Parent = Scroll
    Instance.new("UICorner", Holder).CornerRadius = UDim.new(0, 4)

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 32)
    Btn.BackgroundTransparency = 1
    Btn.Text = "  " .. Name .. ": " .. Options[1]
    Btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 13
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.Parent = Holder

    local List = Instance.new("Frame")
    List.Size = UDim2.new(1, 0, 0, 0)
    List.Position = UDim2.new(0, 0, 0, 32)
    List.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
    List.BorderSizePixel = 0
    List.Parent = Holder
    Instance.new("UIListLayout", List)
    
    StateRef[Key] = Options[1]

    local Open = false
    Btn.MouseButton1Click:Connect(function()
        Open = not Open
        if Open then
            TweenService:Create(Holder, TweenInfo.new(0.2), {Size = UDim2.new(1, -10, 0, 32 + #Options * 25)}):Play()
            for i, Opt in ipairs(Options) do
                local OptBtn = Instance.new("TextButton")
                OptBtn.Size = UDim2.new(1, 0, 0, 25)
                OptBtn.BackgroundTransparency = 1
                OptBtn.Text = "    " .. Opt
                OptBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
                OptBtn.Font = Enum.Font.Gotham
                OptBtn.TextSize = 12
                OptBtn.TextXAlignment = Enum.TextXAlignment.Left
                OptBtn.Parent = List
                OptBtn.MouseButton1Click:Connect(function()
                    StateRef[Key] = Opt
                    Btn.Text = "  " .. Name .. ": " .. Opt
                    Open = false
                    TweenService:Create(Holder, TweenInfo.new(0.2), {Size = UDim2.new(1, -10, 0, 32)}):Play()
                    wait(0.2)
                    for _, c in ipairs(List:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                end)
            end
        else
            TweenService:Create(Holder, TweenInfo.new(0.2), {Size = UDim2.new(1, -10, 0, 32)}):Play()
            wait(0.2)
            for _, c in ipairs(List:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        end
    end)
end

-- // BUILD UI //
CreateSection("PROJECT: EVADE")
CreateToggle("Infinite Health", State.Evade, "InfHealth")
CreateToggle("Auto Run (Speed Override)", State.Evade, "AutoRun")
CreateToggle("Noclip (Anti-Collision)", State.Evade, "Noclip")
CreateSlider("Walk Speed", 16, 150, 30, State.Evade, "Speed")
CreateSlider("Jump Power", 50, 300, 100, State.Evade, "Jump")
CreateSlider("TP Sky Height", 100, 2000, 500, State.Evade, "TPHeight")
CreateButton("Execute TP to Sky", function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(LocalPlayer.Character.HumanoidRootPart.Position + Vector3.new(0, State.Evade.TPHeight, 0))
    end
end)

CreateSection("PROJECT: FLICK")
CreateToggle("Master ESP", State.Flick, "ESP")
CreateToggle("ESP Box", State.Flick, "ESPBox")
CreateToggle("ESP Tracers", State.Flick, "ESPTracer")
CreateToggle("ESP Names", State.Flick, "ESPName")
CreateToggle("ESP Health", State.Flick, "ESPHealth")
CreateToggle("Aimbot", State.Flick, "Aimbot")
CreateDropdown("Aim Part", {"Head", "Neck", "Torso", "HumanoidRootPart"}, State.Flick, "AimPart")
CreateSlider("Aim FOV", 10, 500, 150, State.Flick, "FOV")
CreateSlider("Smoothness %", 1, 100, 20, State.Flick, "Smooth")

-- // CORE EXECUTION LOOPS //
local ESPObjects = {}
local Drawings = {}
Drawings.FOV = Drawing.new("Circle")
Drawings.FOV.Thickness = 1.5
Drawings.FOV.Color = Color3.fromRGB(0, 255, 204)
Drawings.FOV.Filled = false
Drawings.FOV.Transparency = 0.8

RunService.RenderStepped:Connect(function()
    -- EVADE LOGIC
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") then
        local Root = LocalPlayer.Character.HumanoidRootPart
        local Hum = LocalPlayer.Character.Humanoid
        
        if State.Evade.InfHealth then Hum.Health = Hum.MaxHealth end
        if State.Evade.AutoRun then Hum.WalkSpeed = State.Evade.Speed end
        if State.Evade.Jump > 50 then
            if Hum.UseJumpPower then Hum.JumpPower = State.Evade.Jump else Hum.JumpHeight = State.Evade.Jump end
        end
        if State.Evade.Noclip then
            for _, Part in ipairs(LocalPlayer.Character:GetDescendants()) do
                if Part:IsA("BasePart") then Part.CanCollide = false end
            end
        end
    end
    
    -- FLICK LOGIC (AIMBOT & FOV)
    if State.Flick.Aimbot then
        Drawings.FOV.Visible = true
        Drawings.FOV.Radius = State.Flick.FOV
        Drawings.FOV.Position = Vector2.new(Mouse.X, Mouse.Y + 36)
        
        local Closest = nil
        local MinDist = State.Flick.FOV
        for _, Player in ipairs(Players:GetPlayers()) do
            if Player ~= LocalPlayer and Player.Character and Player.Character:FindFirstChild(State.Flick.AimPart) then
                local Pos, OnScreen = Camera:WorldToViewportPoint(Player.Character[State.Flick.AimPart].Position)
                if OnScreen then
                    local Dist = (Vector2.new(Pos.X, Pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                    if Dist < MinDist then MinDist = Dist; Closest = Player end
                end
            end
        end
        if Closest then
            local TargetPos = Closest.Character[State.Flick.AimPart].Position
            local LookAt = CFrame.new(Camera.CFrame.Position, TargetPos)
            Camera.CFrame = Camera.CFrame:Lerp(LookAt, State.Flick.Smooth / 100)
        end
    else
        Drawings.FOV.Visible = false
    end
    
    -- FLICK LOGIC (ESP)
    for _, Player in ipairs(Players:GetPlayers()) do
        if Player ~= LocalPlayer and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") and Player.Character:FindFirstChild("Humanoid") then
            local Root = Player.Character.HumanoidRootPart
            local Hum = Player.Character.Humanoid
            local Pos, OnScreen = Camera:WorldToViewportPoint(Root.Position)
            
            if not ESPObjects[Player.Name] then
                ESPObjects[Player.Name] = {
                    Box = Drawing.new("Square"),
                    Tracer = Drawing.new("Line"),
                    Name = Drawing.new("Text"),
                    Health = Drawing.new("Text")
                }
            end
            
            local objs = ESPObjects[Player.Name]
            local IsTeam = Player.Team == LocalPlayer.Team
            
            if OnScreen and Hum.Health > 0 and State.Flick.ESP then
                local Size = Root.Size.Y * Camera.ViewportSize.Y / (Pos.Z * 2)
                
                objs.Box.Visible = State.Flick.ESPBox
                objs.Box.Size = Vector2.new(Size * 0.8, Size * 1.2)
                objs.Box.Position = Vector2.new(Pos.X - objs.Box.Size.X / 2, Pos.Y - objs.Box.Size.Y / 2)
                objs.Box.Color = IsTeam and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
                objs.Box.Thickness = 1
                
                objs.Tracer.Visible = State.Flick.ESPTracer
                objs.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                objs.Tracer.To = Vector2.new(Pos.X, Pos.Y)
                objs.Tracer.Color = IsTeam and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
                objs.Tracer.Thickness = 1
                
                objs.Name.Visible = State.Flick.ESPName
                objs.Name.Text = Player.Name
                objs.Name.Center = true
                objs.Name.Outline = true
                objs.Name.Color = Color3.fromRGB(255, 255, 255)
                objs.Name.Position = Vector2.new(Pos.X, objs.Box.Position.Y - 15)
                objs.Name.Size = 14
                
                objs.Health.Visible = State.Flick.ESPHealth
                objs.Health.Text = math.floor(Hum.Health) .. " HP"
                objs.Health.Center = true
                objs.Health.Outline = true
                objs.Health.Color = Color3.fromRGB(255 - (Hum.Health / Hum.MaxHealth * 255), Hum.Health / Hum.MaxHealth * 255, 0)
                objs.Health.Position = Vector2.new(Pos.X, objs.Box.Position.Y + objs.Box.Size.Y + 2)
                objs.Health.Size = 12
            else
                objs.Box.Visible = false
                objs.Tracer.Visible = false
                objs.Name.Visible = false
                objs.Health.Visible = false
            end
        end
    end
end)

-- Cleanup on Destroy
Gui.Destroying:Connect(function()
    Drawings.FOV:Remove()
    for _, data in pairs(ESPObjects) do for _, obj in pairs(data) do if obj then obj:Remove() end end end
end)

print("TEN WEAK // DUAL-CORE HUB INITIALIZED. VORD, SYSTEMS ONLINE.")