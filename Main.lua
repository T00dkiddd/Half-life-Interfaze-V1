-- HUD estilo Half-Life 1 completo con FOV, vida, sonidos, botón de explosión
-- Nueva visualización de vida: círculo naranja pixelado + porcentaje al lado
-- Auto-ejecución de scripts y mensaje animado de autor

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

-- Sonidos
local footstepSoundId = "rbxassetid://379482039"
local lowHealthSoundId = "rbxassetid://140300854440347"
local deathSoundId = "rbxassetid://126405386779918"
local damageSoundId = "rbxassetid://136131881017190"
local friendReqSoundId = "rbxassetid://127186419415298"

-- Crear GUI
local ScreenGui = player:WaitForChild("PlayerGui"):FindFirstChild("HLHud")
if not ScreenGui then
    ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "HLHud"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = player:WaitForChild("PlayerGui")
end

-- Indicador de vida circular
local LifeCircle = ScreenGui:FindFirstChild("LifeCircle") or Instance.new("ImageLabel")
LifeCircle.Name = "LifeCircle"
LifeCircle.Size = UDim2.new(0,40,0,40)
LifeCircle.Position = UDim2.new(0,20,1,-60)
LifeCircle.BackgroundTransparency = 1
LifeCircle.Image = "rbxassetid://4891113811"
LifeCircle.Parent = ScreenGui

local LifeText = ScreenGui:FindFirstChild("LifeText") or Instance.new("TextLabel")
LifeText.Name = "LifeText"
LifeText.Size = UDim2.new(0,60,0,40)
LifeText.Position = UDim2.new(0,70,1,-60)
LifeText.BackgroundTransparency = 1
LifeText.TextColor3 = Color3.fromRGB(255,165,0)
LifeText.Font = Enum.Font.GothamBold
LifeText.TextScaled = true
LifeText.Text = "100%"
LifeText.Parent = ScreenGui

-- Flash rojo
local RedFlash = ScreenGui:FindFirstChild("RedFlash") or Instance.new("Frame")
RedFlash.Name = "RedFlash"
RedFlash.Size = UDim2.new(1,0,1,0)
RedFlash.Position = UDim2.new(0,0,0,0)
RedFlash.BackgroundColor3 = Color3.fromRGB(255,0,0)
RedFlash.BackgroundTransparency = 1
RedFlash.ZIndex = 10
RedFlash.Parent = ScreenGui

-- Sonidos
local lowHealthSound = Instance.new("Sound", ScreenGui)
lowHealthSound.SoundId = lowHealthSoundId
lowHealthSound.Volume = 1
lowHealthSound.Name = "LowHealthSound"

local deathSound = Instance.new("Sound", ScreenGui)
deathSound.SoundId = deathSoundId
deathSound.Volume = 1
deathSound.Name = "DeathSound"

local footstepSound = Instance.new("Sound", ScreenGui)
footstepSound.SoundId = footstepSoundId
footstepSound.Volume = 0.6
footstepSound.Looped = true
footstepSound.Name = "FootstepSound"

local damageSound = Instance.new("Sound", ScreenGui)
damageSound.SoundId = damageSoundId
damageSound.Volume = 1
damageSound.Name = "DamageSound"

local friendReqSound = Instance.new("Sound", ScreenGui)
friendReqSound.SoundId = friendReqSoundId
friendReqSound.Volume = 1
friendReqSound.Name = "FriendReqSound"

-- Botón de explosión
local ExplodeButton = ScreenGui:FindFirstChild("ExplodeButton") or Instance.new("TextButton")
ExplodeButton.Name = "ExplodeButton"
ExplodeButton.Size = UDim2.new(0,40,0,40)
ExplodeButton.Position = UDim2.new(0,20,1,-120)
ExplodeButton.BackgroundColor3 = Color3.fromRGB(255,0,0)
ExplodeButton.BorderSizePixel = 0
ExplodeButton.Text = ""
ExplodeButton.AutoButtonColor = true
ExplodeButton.Parent = ScreenGui

-- Flash rojo
local function flashRed()
    RedFlash.BackgroundTransparency = 0.6
    TweenService:Create(RedFlash,TweenInfo.new(1.5,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1}):Play()
end

-- Configurar humanoide
local function setupHumanoid(humanoid)
    workspace.CurrentCamera.FieldOfView = 120
    local lowHealthPlayed = false
    local lastHealth = humanoid.Health

    -- Actualizar HUD
    local updateConn
    updateConn = RunService.RenderStepped:Connect(function()
        if humanoid and humanoid.Health then
            LifeText.Text = tostring(math.floor(humanoid.Health)).."%"
            if humanoid.Health / humanoid.MaxHealth <= 0.3 and humanoid.Health > 0 then
                if not lowHealthPlayed then
                    lowHealthSound:Play()
                    lowHealthPlayed = true
                end
            else
                lowHealthPlayed = false
            end
        end
    end)

    humanoid.HealthChanged:Connect(function(newHealth)
        if humanoid.Health < lastHealth and humanoid.Health > 0 then
            damageSound:Play()
            flashRed()
        end
        lastHealth = humanoid.Health
    end)

    humanoid.Died:Connect(function()
        deathSound:Play()
        footstepSound:Stop()
        if updateConn then updateConn:Disconnect() end
    end)

    RunService.RenderStepped:Connect(function()
        if humanoid.Health > 0 and humanoid.MoveDirection.Magnitude > 0 then
            if not footstepSound.IsPlaying then footstepSound:Play() end
        else
            if footstepSound.IsPlaying then footstepSound:Stop() end
        end
    end)

    ExplodeButton.MouseButton1Click:Connect(function()
        if humanoid.Health > 0 then
            local explosion = Instance.new("Explosion")
            explosion.Position = humanoid.RootPart.Position - Vector3.new(0,3,0)
            explosion.BlastPressure = 0
            explosion.BlastRadius = 10
            explosion.ExplosionType = Enum.ExplosionType.NoCraters
            explosion.Parent = workspace
            humanoid.Health = math.max(humanoid.Health - humanoid.MaxHealth*0.15,0)
            if humanoid.Health / humanoid.MaxHealth <= 0.15 then
                task.delay(5,function()
                    if humanoid.Health / humanoid.MaxHealth <= 0.15 and humanoid.Health > 0 then
                        lowHealthSound:Play()
                    end
                end)
            end
        end
    end)
end

-- Inicializar personaje
local function onCharacterAdded(character)
    local humanoid = character:WaitForChild("Humanoid")
    setupHumanoid(humanoid)
end

if player.Character then onCharacterAdded(player.Character) end
player.CharacterAdded:Connect(onCharacterAdded)

-- =======================
-- AUTO EJECUTAR SCRIPTS Y MENSAJE ANIMADO
-- =======================
task.spawn(function()
    -- Ejecutar los scripts automáticamente
    loadstring(game:HttpGet("https://raw.githubusercontent.com/T00dkiddd/HL1-Lua/main/Main.lua"))()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/T00dkiddd/Half-life-Movimiento-Lua/main/Main.lua"))()

    -- Crear mensaje animado
    local msgFrame = Instance.new("Frame")
    msgFrame.Size = UDim2.new(0,250,0,50)
    msgFrame.Position = UDim2.new(1,0,1,-110)
    msgFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)
    msgFrame.BorderSizePixel = 0
    msgFrame.Parent = ScreenGui

    local msgText = Instance.new("TextLabel")
    msgText.Size = UDim2.new(1,0,1,0)
    msgText.BackgroundTransparency = 1
    msgText.TextColor3 = Color3.fromRGB(255,255,255)
    msgText.TextScaled = true
    msgText.Font = Enum.Font.GothamBold
    msgText.Text = "Create By T00DKIDDD:D"
    msgText.Parent = msgFrame

    -- Animación de entrada
    TweenService:Create(msgFrame, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(1,-260,1,-110)}):Play()
    friendReqSound:Play()

    -- Animación de salida después de 5s
    task.delay(5, function()
        TweenService:Create(msgFrame, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(1,0,1,-110)}):Play()
        task.delay(0.8,function()
            msgFrame:Destroy()
        end)
    end)
end)
