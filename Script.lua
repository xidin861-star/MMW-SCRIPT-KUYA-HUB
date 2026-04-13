-- [[ MM2 KUYA HUB V1 - STEALTH & KILL ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer
local char = lp.Character or lp.CharacterAdded:Wait()
local mouse = lp:GetMouse()

-- ### 1. UI Setup (เรียบๆ ลากได้ พับได้) ###
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MM2_KUYA_V1"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = lp:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 180, 0, 300) -- กระดาษยาวขึ้นตามสั่ง
Main.Position = UDim2.new(0.1, 0, 0.4, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -30, 0, 30)
Title.Text = " MM2 KUYA V1"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 30, 0, 30)
MinimizeBtn.Position = UDim2.new(1, -30, 0, 0)
MinimizeBtn.Text = "-"
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
MinimizeBtn.TextColor3 = Color3.new(1, 1, 1)
MinimizeBtn.Parent = Main

local ScrollingFrame = Instance.new("ScrollingFrame")
ScrollingFrame.Size = UDim2.new(1, 0, 1, -30)
ScrollingFrame.Position = UDim2.new(0, 0, 0, 30)
ScrollingFrame.BackgroundTransparency = 1
ScrollingFrame.CanvasSize = UDim2.new(0, 0, 1.5, 0) -- ยาวขึ้นรองรับปุ่มใหม่
ScrollingFrame.ScrollBarThickness = 2
ScrollingFrame.Parent = Main

local UIList = Instance.new("UIListLayout")
UIList.Parent = ScrollingFrame
UIList.Padding = UDim unit.new(0, 5)

-- ฟังก์ชันสร้างปุ่มแบบล็อคได้
local function CreateLockButton(name, parent)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.95, 0, 0, 35)
    btn.Text = name
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.TextColor3 = Color3.new(1, 1, 1)
    
    local locked = false
    btn.MouseButton1Click:Connect(function()
        print(name .. " Clicked")
    end)
    
    -- กดค้างเพื่อล็อค (แม่กุญแจ)
    btn.MouseButton1Down:Connect(function()
        local startTime = tick()
        local connection
        connection = RunService.Heartbeat:Connect(function()
            if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                connection:Disconnect()
            elseif tick() - startTime > 1 then -- กดค้าง 1 วินาที
                locked = not locked
                btn.Text = locked and "🔒 " .. name or name
                Main.Draggable = not locked -- ล็อคทั้ง UI หรือจะแยกปุ่มก็ได้
                connection:Disconnect()
            end
        end)
    end)
    btn.Parent = parent
    return btn
end

-- ### 2. สร้างปุ่มตามสั่ง ###
local ESPBtn = CreateLockButton("มองทะลุ (ESP)", ScrollingFrame)
local LockMurBtn = CreateLockButton("ล็อกฆาตกร", ScrollingFrame)
local LockSherBtn = CreateLockButton("ล็อกนายอำเภอ", ScrollingFrame)
local GetGunBtn = CreateLockButton("เก็บปืน", ScrollingFrame)
local ShootMurBtn = CreateLockButton("ยิงฆาตกร (Silent)", ScrollingFrame)
local SpeedBtn = CreateLockButton("ชนเพื่อวิ่งเร็ว: ปิด", ScrollingFrame)

-- ### 3. ระบบ ESP (แยกสี & ปืนตก) ###
RunService.RenderStepped:Connect(function()
    for _, p in pairs(Players:GetPlayers()) do
        if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local highlight = p.Character:FindFirstChild("Highlight") or Instance.new("Highlight", p.Character)
            highlight.FillTransparency = 0.5
            
            -- เช็คบทบาท (ต้องใช้การเช็ค BackPack หรือสถานะใน MM2)
            if p == lp then
                highlight.OutlineColor = Color3.fromRGB(0, 255, 0) -- เราสีเขียว
            elseif p.Backpack:FindFirstChild("Knife") or p.Character:FindFirstChild("Knife") then
                highlight.OutlineColor = Color3.fromRGB(255, 0, 0) -- ฆาตกรสีแดง
            elseif p.Backpack:FindFirstChild("Gun") or p.Character:FindFirstChild("Gun") then
                highlight.OutlineColor = Color3.fromRGB(0, 0, 255) -- นายอำเภอสีน้ำเงิน
            else
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255) -- คนดีสีขาว
            end
        end
    end
    
    -- ตรวจสอบปืนตก
    local gunDrop = workspace:FindFirstChild("GunDrop")
    if gunDrop then
        if not gunDrop:FindFirstChild("BillboardGui") then
            local bbg = Instance.new("BillboardGui", gunDrop)
            bbg.Size = UDim2.new(0, 100, 0, 50)
            bbg.AlwaysOnTop = true
            local tl = Instance.new("TextLabel", bbg)
            tl.Size = UDim2.new(1, 0, 1, 0)
            tl.Text = "ปืนตก!!!"
            tl.TextColor3 = Color3.fromRGB(255, 255, 0) -- สีเหลือง
            tl.BackgroundTransparency = 1
        end
    end
end)

-- ### 4. ระบบชนสิ่งของแล้ววิ่งเร็ว ###
local speedEnabled = false
SpeedBtn.MouseButton1Click:Connect(function()
    speedEnabled = not speedEnabled
    SpeedBtn.Text = speedEnabled and "ชนเพื่อวิ่งเร็ว: เปิด" or "ชนเพื่อวิ่งเร็ว: ปิด"
end)

char.HumanoidRootPart.Touched:Connect(function(hit)
    if speedEnabled and hit.CanCollide then
        char.Humanoid.WalkSpeed = 50 -- วิ่งเร็ว
        task.wait(1.5) -- วิ่ง 1.5 วินาที
        char.Humanoid.WalkSpeed = 16
    end
end)

-- ### 5. ระบบพับ UI ###
local isMinimized = false
MinimizeBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    ScrollingFrame.Visible = not isMinimized
    Main.Size = isMinimized and UDim2.new(0, 180, 0, 30) or UDim2.new(0, 180, 0, 300)
end)
