-- LocalScript (put in StarterPlayerScripts)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- ======== Highlight Function ========
local function createHighlight(character)
    if not character then return end
    if character:FindFirstChild("Highlight") then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "Highlight"
    highlight.Adornee = character
    highlight.Parent = character

    highlight.FillColor = Color3.fromRGB(135, 206, 250) -- bright light blue
    highlight.FillTransparency = 0.2
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255) -- white
    highlight.OutlineTransparency = 0
end

-- ======== Player Handling ========
local function onPlayerAdded(player)
    player.CharacterAdded:Connect(function(character)
        createHighlight(character)
    end)
    if player.Character then
        createHighlight(player.Character)
    end
end

for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        onPlayerAdded(player)
    end
end

Players.PlayerAdded:Connect(function(player)
    if player ~= LocalPlayer then
        onPlayerAdded(player)
    end
end)

-- ======== Line to Nearest Player ========
local function getNearestPlayer()
    local closestDistance = math.huge
    local nearest = nil

    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return nil end
    local myPos = LocalPlayer.Character.HumanoidRootPart.Position

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local dist = (player.Character.HumanoidRootPart.Position - myPos).Magnitude
            if dist < closestDistance then
                closestDistance = dist
                nearest = player
            end
        end
    end

    return nearest
end

-- Create attachments and beam
local function createBeam()
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end

    local torso = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if torso:FindFirstChild("LineAttachment") then return end

    local attachment0 = Instance.new("Attachment")
    attachment0.Name = "LineAttachment"
    attachment0.Parent = torso

    local attachment1 = Instance.new("Attachment")
    attachment1.Name = "TargetAttachment"
    attachment1.Parent = torso -- temp, will move to nearest player

    local beam = Instance.new("Beam")
    beam.Name = "TargetBeam"
    beam.Attachment0 = attachment0
    beam.Attachment1 = attachment1
    beam.FaceCamera = true
    beam.Color = ColorSequence.new(Color3.fromRGB(135, 206, 250))
    beam.Width0 = 0.2
    beam.Width1 = 0.2
    beam.LightEmission = 1
    beam.Parent = torso

    return attachment1
end

local targetAttachment = createBeam()

-- Update the beam each frame to point to nearest player
RunService.RenderStepped:Connect(function()
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    if not targetAttachment then targetAttachment = createBeam() end

    local nearest = getNearestPlayer()
    if nearest and nearest.Character and nearest.Character:FindFirstChild("HumanoidRootPart") then
        targetAttachment.Parent = nearest.Character.HumanoidRootPart
        targetAttachment.Position = Vector3.new(0, 0, 0)
    end
end)
