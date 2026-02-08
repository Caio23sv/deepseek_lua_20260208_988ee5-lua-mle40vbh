local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Caio23sv/Fc/refs/heads/main/F"))()
local Janela = Library:CreateWindow("Cai Hub V2 | Quantum Edition")

-- --- SERVIÇOS DO ROBLOX ---
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- --- VARIÁVEIS DE ESTADO ---
local velocidadeAtivo, noclipAtivo = false, false
local flyState, espAtivo, espVidaAtivo = false, false, false
local flingAtivo, antiFlingAtivo = false, false
local xrayAtivo = false
local velocidadeGlobal = 16
local autoInteragirAtivo = false
local flyCarAtivo = false

-- Variáveis do Infinite Jump Avançado
local infiniteJumpEnabled = false
local jumpPowerValue = 50
local jumpHeightValue = 7.2

-- Variáveis do Invisível AOL
local invisivelAOLAtivo = false
local invisivelModule = nil

-- Variáveis do Fly
local FlyTrack, FlyLV, FlyAV, FlyAtt
local flyConnections = {}

-- Constantes para limites do pulo
local MAX_JUMP_POWER = 150

-- Tabelas de Suporte
local originalTransparencies = {}
local conexaoXrayDescendant
local conexaoFling, conexaoAntiFling
local conexaoAutoInteragir
local jumpConnection

-- VARIÁVEIS AUTO INTERAGIR
local promptsInteragidos = {}
local COOLDOWN_INTERACAO = 0.3
local DISTANCIA_MAXIMA = 100
local FORCAR_DISTANCIA = true

-- --- SISTEMA DE INVISIBILIDADE AOL ---
local function InitializeInvisibility()
    print("[CAI INVIS] 🔄 Iniciando Invisibility V5.2...")
    
    local player = LocalPlayer
    local char = player.Character or player.CharacterAdded:Wait()
    local invisOn = false
    local charAddedConnection
    local currentSeat = nil
    local invis_transparency = 0.75
    local voidLevelYThreshold = -50
    
    local function setCharacterTransparency(transparency)
        pcall(function()
            local character = player.Character
            if character then
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                        part.Transparency = transparency
                    end
                end
            end
        end)
    end
    
    local function ForceCleanup()
        pcall(function()
            if currentSeat and currentSeat.Parent then
                currentSeat:Destroy()
            end
            currentSeat = nil
            
            for _, obj in pairs(workspace:GetChildren()) do
                if obj.Name == "CAI_InvisChair" then
                    obj:Destroy()
                end
            end
            
            setCharacterTransparency(0)
            
            local character = player.Character
            if character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    humanoid.Sit = false
                    humanoid:ChangeState(Enum.HumanoidStateType.Running)
                end
            end
        end)
    end
    
    local function EnableInvis()
        if invisOn then return end
        invisOn = true
        
        ForceCleanup()
        
        local character = player.Character
        if not character then return end
        
        local hrp = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not hrp or not humanoid then return end
        
        local savedPos = hrp.CFrame
        setCharacterTransparency(invis_transparency)
        task.wait(0.05)
        
        local camera = workspace.CurrentCamera
        local oldCameraType = camera.CameraType
        local oldCameraCFrame = camera.CFrame
        
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = oldCameraCFrame
        
        local underMapPos = Vector3.new(hrp.Position.X, -30, hrp.Position.Z)
        character:MoveTo(underMapPos)
        task.wait(0.12)
        
        if hrp.Position.Y < voidLevelYThreshold then
            hrp.CFrame = savedPos
            invisOn = false
            setCharacterTransparency(0)
            camera.CameraType = oldCameraType
            return
        end
        
        local Seat = Instance.new("Seat")
        Seat.Name = "CAI_InvisChair"
        Seat.Size = Vector3.new(2, 0.2, 2)
        Seat.Transparency = 1
        Seat.CanCollide = false
        Seat.Anchored = false
        Seat.Parent = workspace
        Seat.CFrame = hrp.CFrame
        currentSeat = Seat
        
        local torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
        if not torso then
            ForceCleanup()
            invisOn = false
            camera.CameraType = oldCameraType
            return
        end
        
        local Weld = Instance.new("Weld")
        Weld.Part0 = Seat
        Weld.Part1 = torso
        Weld.Parent = Seat
        
        task.wait(0.05)
        Seat.CFrame = savedPos
        task.wait(0.03)
        
        humanoid:ChangeState(Enum.HumanoidStateType.Seated)
        camera.CameraType = oldCameraType
        
        print("[CAI INVIS] ✓ Phase Shift ATIVO")
    end
    
    local function DisableInvis()
        if not invisOn then return end
        invisOn = false
        ForceCleanup()
        print("[CAI INVIS] ✓ Phase Shift DESATIVADO")
    end
    
    charAddedConnection = player.CharacterAdded:Connect(function(newChar)
        char = newChar
        invisOn = false
        ForceCleanup()
    end)
    
    local function FullDisable()
        print("[CAI INVIS] 🗑️ Desfragmentando sistema...")
        
        if charAddedConnection then
            charAddedConnection:Disconnect()
            charAddedConnection = nil
        end
        
        ForceCleanup()
        
        invisOn = false
        print("[CAI INVIS] ✅ Sistema de fase completamente desmontado!")
    end
    
    print("[CAI INVIS] ✅ Módulo de Quantum Phase carregado")
    
    return {
        Enable = EnableInvis,
        Disable = DisableInvis,
        FullDisable = FullDisable,
        IsActive = function() return invisOn end
    }
end

-- --- FUNÇÃO FLY CAR ---
local function GetVehicle()
    local char = LocalPlayer.Character
    if not char then return nil end
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return nil end
    
    local seat = hum.SeatPart
    if seat and seat:IsA("VehicleSeat") then
        return seat.Parent
    end
    
    return nil
end

-- --- FUNÇÕES AUXILIARES ---
local function LimparTudo()
    for _, p in pairs(Players:GetPlayers()) do
        if p.Character then
            local h = p.Character:FindFirstChild("ESPHighlight")
            if h then h:Destroy() end
            if p.Character:FindFirstChild("Head") and p.Character.Head:FindFirstChild("VidaBBG") then
                p.Character.Head.VidaBBG:Destroy()
            end
        end
    end
end

local function applyXRay(part)
    if not part:IsA("BasePart") or part:IsA("Terrain") then return end
    if part.Name == "Baseplate" or part.Name == "Base" then return end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character and part:IsDescendantOf(player.Character) then return end
    end

    if not originalTransparencies[part] then
        originalTransparencies[part] = part.Transparency
    end
    part.Transparency = 0.7
end

-- --- FUNÇÕES DO PULO INFINITO ---
local function UpdateJumpPower()
    local calculatedPower = 50
    
    if velocidadeGlobal > 16 and velocidadeGlobal <= 100 then
        local progresso = (velocidadeGlobal - 16) / (100 - 16)
        calculatedPower = 50 + (progresso * 50)
    elseif velocidadeGlobal > 100 then
        local extra = (velocidadeGlobal - 100) * 0.1
        calculatedPower = 100 + extra
        if calculatedPower > MAX_JUMP_POWER then
            calculatedPower = MAX_JUMP_POWER
        end
    end
    
    jumpPowerValue = calculatedPower
    jumpHeightValue = calculatedPower / 7.142857
    
    if infiniteJumpEnabled and LocalPlayer.Character then
        local char = LocalPlayer.Character
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if hum:FindFirstChild("JumpPower") then
                hum.JumpPower = jumpPowerValue
            elseif hum:FindFirstChild("JumpHeight") then
                hum.JumpHeight = jumpHeightValue
            end
        end
    end
    
    return jumpPowerValue
end

local function StartInfiniteJump()
    if jumpConnection then
        jumpConnection:Disconnect()
    end
    
    jumpConnection = UIS.JumpRequest:Connect(function()
        if infiniteJumpEnabled and LocalPlayer.Character then
            local char = LocalPlayer.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end)
    
    UpdateJumpPower()
    
    print("[CAI HUB] ✅ Graviton Boost ATIVADO | Potência: " .. jumpPowerValue)
end

local function StopInfiniteJump()
    if jumpConnection then
        jumpConnection:Disconnect()
        jumpConnection = nil
    end
    
    if LocalPlayer.Character then
        local char = LocalPlayer.Character
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if hum:FindFirstChild("JumpPower") then
                hum.JumpPower = 50
            elseif hum:FindFirstChild("JumpHeight") then
                hum.JumpHeight = 7.2
            end
        end
    end
    
    print("[CAI HUB] ❌ Graviton Boost DESATIVADO")
end

-- --- FUNÇÕES DO FLY ---
local function StartFly()
    -- Limpa conexões anteriores
    for _, conn in pairs(flyConnections) do
        if conn then conn:Disconnect() end
    end
    flyConnections = {}
    
    -- Conecta ao loop Stepped
    flyConnections.main = RunService.Stepped:Connect(function()
        local char = LocalPlayer.Character
        if not char then return end
        
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        
        if not hrp or not hum then return end
        
        if flyState then
            -- Ativa PlatformStand para controlar movimento
            hum.PlatformStand = true
            
            -- Cria os attachments e velocidades se não existirem
            if not hrp:FindFirstChild("FlyLV") then
                FlyAtt = Instance.new("Attachment", hrp)
                FlyAtt.Name = "FlyAtt"
                
                FlyLV = Instance.new("LinearVelocity", hrp)
                FlyLV.Name = "FlyLV"
                FlyLV.Attachment0 = FlyAtt
                FlyLV.MaxForce = math.huge
                
                FlyAV = Instance.new("AngularVelocity", hrp)
                FlyAV.Name = "FlyAV"
                FlyAV.Attachment0 = FlyAtt
                FlyAV.MaxTorque = math.huge
            end
            
            -- Obtém direção do movimento
            local move = hum.MoveDirection
            local cam = workspace.CurrentCamera
            
            -- Aplica velocidade
            if move.Magnitude > 0 then
                local moveVec = move
                -- Ajusta para incluir movimento vertical
                if math.abs(cam.CFrame.LookVector.Y) > 0.1 then
                    moveVec = (move + Vector3.new(0, cam.CFrame.LookVector.Y * 1.5, 0)).Unit
                end
                FlyLV.VectorVelocity = moveVec * velocidadeGlobal
            else
                FlyLV.VectorVelocity = Vector3.zero
            end
            
            FlyAV.AngularVelocity = Vector3.zero
            
            -- Rotaciona para direção da câmera
            hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + cam.CFrame.LookVector)
        else
            -- Desativa fly
            hum.PlatformStand = false
            if hrp:FindFirstChild("FlyLV") then
                hrp.FlyLV:Destroy()
                hrp.FlyAV:Destroy()
                hrp.FlyAtt:Destroy()
                FlyLV, FlyAV, FlyAtt = nil, nil, nil
            end
        end
    end)
    
    print("[CAI HUB] ✅ Hover Matrix ONLINE")
end

local function StopFly()
    -- Desconecta conexões
    for _, conn in pairs(flyConnections) do
        if conn then conn:Disconnect() end
    end
    flyConnections = {}
    
    -- Limpa attachments
    local char = LocalPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        
        if hrp and hrp:FindFirstChild("FlyLV") then
            hrp.FlyLV:Destroy()
            hrp.FlyAV:Destroy()
            hrp.FlyAtt:Destroy()
        end
        
        if hum then
            hum.PlatformStand = false
        end
    end
    
    FlyTrack = nil
    FlyLV, FlyAV, FlyAtt = nil, nil, nil
    
    print("[CAI HUB] ❌ Hover Matrix OFFLINE")
end

-- --- CATEGORIA: LOCOMOTION SYSTEMS ---
Janela:CreateLabel("=== LOCOMOTION SYSTEMS ===")

-- Controle de Velocidade
Janela:CreateSlider("⚡ | Warp Drive Control", 16, 1000, 16, function(v)
    velocidadeGlobal = v
    
    if infiniteJumpEnabled then
        local newPower = UpdateJumpPower()
        print("[CAI HUB] 📊 Warp Factor: " .. v .. " | Graviton: " .. newPower)
    end
end)

-- Toggle de Velocidade
Janela:CreateToggle("🔓 | Quantum Velocity", false, function(state)
    velocidadeAtivo = state
    if state then
        print("[CAI HUB] ✅ Quantum Velocity ENGAGED: " .. velocidadeGlobal)
    else
        print("[CAI HUB] ❌ Quantum Velocity DISENGAGED")
    end
end)

-- Toggle de Pulo
Janela:CreateToggle("🔄 | Graviton Boost", false, function(state)
    infiniteJumpEnabled = state
    
    if state then
        StartInfiniteJump()
    else
        StopInfiniteJump()
    end
end)

-- Toggle de Voo (CORRIGIDO)
Janela:CreateToggle("🌀 | Hover Matrix", false, function(state)
    flyState = state
    
    if state then
        -- Para qualquer animação anterior
        if FlyTrack then 
            FlyTrack:Stop()
            FlyTrack = nil
        end
        
        -- Tenta carregar animação (opcional)
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    local anim = Instance.new("Animation")
                    anim.AnimationId = "rbxassetid://" .. (hum.RigType == Enum.HumanoidRigType.R6 and 130025294780390 or 121812367375506)
                    FlyTrack = hum:LoadAnimation(anim)
                    FlyTrack.Priority = Enum.AnimationPriority.Action4
                    FlyTrack:Play()
                end)
            end
        end
        
        StartFly()
    else
        StopFly()
    end
end)

-- Toggle de Voo com Carro
Janela:CreateToggle("🚗 | Vehicle Hover Matrix", false, function(state)
    flyCarAtivo = state
    if not state then
        local char = LocalPlayer.Character
        if char then
            local root = char:FindFirstChild("HumanoidRootPart")
            if root then
                if root:FindFirstChild("StableBV") then root.StableBV:Destroy() end
                if root:FindFirstChild("StableBG") then root.StableBG:Destroy() end
            end
            
            local vehicle = GetVehicle()
            if vehicle then
                for _, part in pairs(vehicle:GetDescendants()) do
                    if part:IsA("BasePart") then
                        if part:FindFirstChild("StableBV") then part.StableBV:Destroy() end
                        if part:FindFirstChild("StableBG") then part.StableBG:Destroy() end
                    end
                end
            end
        end
    end
end)

-- Toggle de Noclip
Janela:CreateToggle("🌌 | Phase Walk", false, function(state)
    noclipAtivo = state
    if not state and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = true end
        end
    end
end)

-- --- CATEGORIA: VISUAL SYSTEMS ---
Janela:CreateLabel("=== VISUAL SYSTEMS ===")

-- ESP de Personagens
Janela:CreateToggle("👁️ | Aura Scanner", false, function(state)
    espAtivo = state
    if not state then LimparTudo() end
end)

-- ESP de Vida
Janela:CreateToggle("❤️ | Bio-Metrics", false, function(state)
    espVidaAtivo = state
    if not state then LimparTudo() end
end)

-- Raio X
Janela:CreateToggle("🔍 | X-Ray Spectrum", false, function(state)
    xrayAtivo = state
    
    if state then
        for _, obj in pairs(Workspace:GetDescendants()) do
            applyXRay(obj)
        end
        
        conexaoXrayDescendant = Workspace.DescendantAdded:Connect(function(desc)
            task.wait(0.1)
            if xrayAtivo then applyXRay(desc) end
        end)
    else
        if conexaoXrayDescendant then conexaoXrayDescendant:Disconnect() end
        for part, originalValue in pairs(originalTransparencies) do
            pcall(function()
                if part and part.Parent then
                    part.Transparency = originalValue
                end
            end)
        end
        originalTransparencies = {}
    end
end)

-- Invisibilidade
Janela:CreateToggle("⚗️ | Quantum Phase", false, function(state)
    invisivelAOLAtivo = state
    
    if state then
        if invisivelModule then
            invisivelModule.Disable()
        end
        invisivelModule = InitializeInvisibility()
        invisivelModule.Enable()
        print("[CAI HUB] ✅ Quantum Phase ENGAGED")
    else
        if invisivelModule then
            invisivelModule.Disable()
            print("[CAI HUB] ❌ Quantum Phase DISENGAGED")
        end
    end
end)

-- --- CATEGORIA: COMBAT SYSTEMS ---
Janela:CreateLabel("=== COMBAT SYSTEMS ===")

-- Fling
Janela:CreateToggle("💥 | Kinetic Disruptor", false, function(state)
    flingAtivo = state
    local movel = 0.1
    if state then
        conexaoFling = RunService.Heartbeat:Connect(function()
            if not flingAtivo then return end
            pcall(function()
                local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                local near = false
                for _, p in pairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        if (hrp.Position - p.Character.HumanoidRootPart.Position).Magnitude <= 10 then
                            near = true; break
                        end
                    end
                end
                if near then
                    local v = hrp.Velocity
                    hrp.Velocity = Vector3.new(v.X * 20000, 5, v.Z * 20000)
                    RunService.RenderStepped:Wait()
                    hrp.Velocity = v
                    RunService.Stepped:Wait()
                    hrp.Velocity = v + Vector3.new(0, movel, 0)
                    movel = -movel
                end
            end)
        end)
    elseif conexaoFling then
        conexaoFling:Disconnect()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.Velocity = Vector3.zero
        end
    end
end)

-- Anti Fling
Janela:CreateToggle("🛡️ | Inertia Dampener", false, function(state)
    antiFlingAtivo = state
    if state then
        conexaoAntiFling = RunService.Stepped:Connect(function()
            if not antiFlingAtivo or not LocalPlayer.Character then return end
            for _, p in pairs(LocalPlayer.Character:GetChildren()) do
                if p:IsA("BasePart") and (p.Velocity.Magnitude > 70 or p.RotVelocity.Magnitude > 70) then
                    p.Velocity, p.RotVelocity = Vector3.zero, Vector3.zero
                end
            end
        end)
    elseif conexaoAntiFling then conexaoAntiFling:Disconnect() end
end)

-- --- CATEGORIA: UTILITY SYSTEMS ---
Janela:CreateLabel("=== UTILITY SYSTEMS ===")

-- Auto Interagir
Janela:CreateToggle("🤖 | Auto-Synapse", false, function(state)
    autoInteragirAtivo = state
    
    if state then
        if conexaoAutoInteragir then conexaoAutoInteragir:Disconnect() end
        promptsInteragidos = {}
        
        local function encontrarProximityPrompts()
            local char = LocalPlayer.Character
            if not char then return {} end
            
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return {} end
            
            local promptsProximos = {}
            
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.Enabled then
                    local parent = obj.Parent
                    if parent and parent:IsA("BasePart") then
                        local distancia = (hrp.Position - parent.Position).Magnitude
                        
                        if distancia <= DISTANCIA_MAXIMA then
                            table.insert(promptsProximos, {
                                prompt = obj,
                                distancia = distancia
                            })
                        end
                    end
                end
            end
            
            table.sort(promptsProximos, function(a, b)
                return a.distancia < b.distancia
            end)
            
            return promptsProximos
        end
        
        local function limparHistorico()
            for prompt, _ in pairs(promptsInteragidos) do
                if not prompt or not prompt.Parent then
                    promptsInteragidos[prompt] = nil
                end
            end
        end
        
        conexaoAutoInteragir = RunService.Heartbeat:Connect(function()
            if not autoInteragirAtivo then return end
            
            local tempoAtual = tick()
            local promptsProximos = encontrarProximityPrompts()
            
            if math.random(1, 100) == 1 then
                limparHistorico()
            end
            
            for _, info in ipairs(promptsProximos) do
                local prompt = info.prompt
                local ultimaVez = promptsInteragidos[prompt] or 0
                
                if tempoAtual - ultimaVez >= COOLDOWN_INTERACAO then
                    pcall(function()
                        if FORCAR_DISTANCIA then
                            local distOriginal = prompt.MaxActivationDistance
                            prompt.MaxActivationDistance = DISTANCIA_MAXIMA
                            task.wait(0.01)
                            fireproximityprompt(prompt)
                            task.wait(0.01)
                            prompt.MaxActivationDistance = distOriginal
                        else
                            fireproximityprompt(prompt)
                        end
                        
                        promptsInteragidos[prompt] = tempoAtual
                        print("[AUTO-SYNAPSE] ✓", prompt.Parent.Name, "| Range:", math.floor(info.distancia))
                    end)
                    
                    task.wait(0.05)
                end
            end
        end)
        
        print("[AUTO-SYNAPSE] ✓ ONLINE (100 studs)")
    else
        if conexaoAutoInteragir then
            conexaoAutoInteragir:Disconnect()
            conexaoAutoInteragir = nil
        end
        promptsInteragidos = {}
        print("[AUTO-SYNAPSE] ✓ OFFLINE")
    end
end)

-- Limpar Lag
Janela:CreateButton("🧹 | Memory Optimizer", function()
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("BasePart") then v.Material = Enum.Material.SmoothPlastic end
        if v:IsA("Decal") then v:Destroy() end
    end
    print("[CAI HUB] ✅ Memory optimization complete")
end)

-- --- LOOPS TÉCNICOS ---

-- Loop FLY CAR
RunService.RenderStepped:Connect(function()
    if flyCarAtivo then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local vehicle = GetVehicle()

        if vehicle and hum and hum.SeatPart then
            local seat = hum.SeatPart
            local target = vehicle.PrimaryPart or seat
            
            if not target or not target:IsA("BasePart") then
                target = seat
            end
            
            local cam = workspace.CurrentCamera

            local bv = target:FindFirstChild("StableBV") or Instance.new("BodyVelocity")
            if not bv.Parent then
                bv.Name = "StableBV"
                bv.Parent = target
            end
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)

            local bg = target:FindFirstChild("StableBG") or Instance.new("BodyGyro")
            if not bg.Parent then
                bg.Name = "StableBG"
                bg.Parent = target
            end
            bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bg.P = 9e4
            bg.D = 500

            local look = cam.CFrame.LookVector
            bg.CFrame = CFrame.new(target.Position, target.Position + Vector3.new(look.X, 0, look.Z))

            if hum.MoveDirection.Magnitude > 0 then
                bv.Velocity = cam.CFrame.LookVector * velocidadeGlobal
            else
                bv.Velocity = Vector3.new(0, 0, 0)
            end

            for _, part in pairs(vehicle:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                    part.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5)
                end
            end
            
            hum.Sit = true
            
        elseif not vehicle and flyCarAtivo then
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root and hum then
                local cam = workspace.CurrentCamera
                
                local bv = root:FindFirstChild("StableBV") or Instance.new("BodyVelocity")
                if not bv.Parent then
                    bv.Name = "StableBV"
                    bv.Parent = root
                end
                bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                
                local bg = root:FindFirstChild("StableBG") or Instance.new("BodyGyro")
                if not bg.Parent then
                    bg.Name = "StableBG"
                    bg.Parent = root
                end
                bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                bg.P = 9e4
                
                local look = cam.CFrame.LookVector
                bg.CFrame = CFrame.new(root.Position, root.Position + Vector3.new(look.X, 0, look.Z))
                
                if hum.MoveDirection.Magnitude > 0 then
                    bv.Velocity = cam.CFrame.LookVector * velocidadeGlobal
                else
                    bv.Velocity = Vector3.new(0, 0, 0)
                end
                
                root.CanCollide = true
            end
        end
    end
end)

-- LOOP PARA VELOCIDADE AVANÇADA
RunService.Heartbeat:Connect(function()
    -- VELOCIDADE AVANÇADA (MÉTODO COMBINADO)
    if velocidadeAtivo and LocalPlayer.Character then
        local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        
        if hrp and hum then
            -- Método 1: Velocity (funciona na maioria)
            local moveDir = hum.MoveDirection
            if moveDir.Magnitude > 0 then
                hrp.Velocity = Vector3.new(
                    moveDir.X * velocidadeGlobal,
                    hrp.Velocity.Y,
                    moveDir.Z * velocidadeGlobal
                )
                
                -- Método 2: CFrame como backup
                hrp.CFrame = hrp.CFrame + (moveDir * (velocidadeGlobal / 100))
            end
        end
    end
end)

-- Loop de Noclip
RunService.Stepped:Connect(function()
    if noclipAtivo and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then 
                part.CanCollide = false 
            end
        end
    end
end)

-- Loop de Visuais (ESP)
RunService.Heartbeat:Connect(function()
    if espAtivo or espVidaAtivo then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                if espAtivo and not p.Character:FindFirstChild("ESPHighlight") then
                    local h = Instance.new("Highlight", p.Character)
                    h.Name = "ESPHighlight"
                    h.FillColor = Color3.fromRGB(140, 60, 255)
                end
                if espVidaAtivo and p.Character:FindFirstChild("Head") then
                    local head = p.Character.Head
                    local bbg = head:FindFirstChild("VidaBBG") or Instance.new("BillboardGui", head)
                    if bbg.Name ~= "VidaBBG" then
                        bbg.Name = "VidaBBG"
                        bbg.AlwaysOnTop = true
                        bbg.Size = UDim2.new(0, 50, 0, 20)
                        bbg.StudsOffset = Vector3.new(0, 3, 0)
                        local t = Instance.new("TextLabel", bbg)
                        t.Name = "Label"
                        t.BackgroundTransparency = 1
                        t.Size = UDim2.new(1,0,1,0)
                        t.Font = Enum.Font.GothamBold
                        t.TextSize = 10
                    end
                    local hum = p.Character:FindFirstChild("Humanoid")
                    if hum then
                        bbg.Label.Text = math.floor(hum.Health) .. "%"
                        bbg.Label.TextColor3 = hum.Health > 50 and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
                    end
                end
            end
        end
    end
end)

-- Bypass Reaplicado COMPLETO
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    
    local hum = char:WaitForChild("Humanoid")
    
    -- Reaplica pulo infinito se estiver ativo
    if infiniteJumpEnabled then
        if hum:FindFirstChild("JumpPower") then
            hum.JumpPower = jumpPowerValue
        elseif hum:FindFirstChild("JumpHeight") then
            hum.JumpHeight = jumpHeightValue
        end
    end
    
    -- Bypass para JumpPower/JumpHeight
    if infiniteJumpEnabled then
        if hum:FindFirstChild("JumpPower") then
            hum:GetPropertyChangedSignal("JumpPower"):Connect(function()
                if infiniteJumpEnabled then
                    task.wait()
                    hum.JumpPower = jumpPowerValue
                end
            end)
        end
        
        if hum:FindFirstChild("JumpHeight") then
            hum:GetPropertyChangedSignal("JumpHeight"):Connect(function()
                if infiniteJumpEnabled then
                    task.wait()
                    hum.JumpHeight = jumpHeightValue
                end
            end)
        end
    end
    
    print("[CAI HUB] ✅ Systems reinitialized - Avatars synchronized")
end)

Janela:CreateLabel("Cai Hub V2 | Quantum Edition © 2026")