local plr = game.Players.LocalPlayer
local cam = workspace.CurrentCamera
local uis = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local fov = 90
local part = "HumanoidRootPart"
local teamcheck = true
local fovCircle = Drawing.new("Circle")
fovCircle.Visible = true
fovCircle.Radius = fov
fovCircle.Position = Vector2.new(0,0)
fovCircle.Color = Color3.new(1,0,0)
fovCircle.Thickness = 2
fovCircle.Filled = false
fovCircle.Transparency = 0.5

local aimConnection
aimConnection = rs.RenderStepped:Connect(function()
    local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
    fovCircle.Position = center

    if not uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then 
        fovCircle.Color = Color3.new(1,0,0)
        return 
    end
    local closest, dist = nil, fov
    for _, p in game.Players:GetPlayers() do
        if p == plr or not p.Character or not p.Character:FindFirstChild(part) then continue end
        if teamcheck and p.Team == plr.Team then continue end

        local pos, onscreen = cam:WorldToViewportPoint(p.Character[part].Position)
        if not onscreen then continue end

        local mag = (Vector2.new(pos.X, pos.Y) - center).Magnitude
        if mag < dist then
            dist = mag
            closest = p.Character[part]
        end
    end
    if closest then
        fovCircle.Color = Color3.new(0,1,0)     -- зелёный при цели
        cam.CFrame = CFrame.new(cam.CFrame.Position, closest.Position)
    else
        fovCircle.Color = Color3.new(1,0.5,0)   -- оранжевый без цели
    end
end)
-- кнопка самоуничтожения (Insert)
uis.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        fovCircle:Remove()
        if aimConnection then
            aimConnection:Disconnect()
            aimConnection = nil
        end
        print("Скрипт выключен (Insert)")
    end
end)
