local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local startFaceTargetEvent = ReplicatedStorage.RemoteEvents:WaitForChild("StartFaceTargetEvent")
local stopFaceTargetEvent = ReplicatedStorage.RemoteEvents:WaitForChild("StopFaceTargetEvent")

local targetPosition
local connection

local idleAnimationTrack
local equipAnimationTrack
local unequipAnimationTrack

local startFaceTargetConnection
local stopFaceTargetConnection

local SNIPER_IDLE_ANIMATION_ID = "rbxassetid://97974255705071"
local SNIPER_EQUIP_ANIMATION_ID = "rbxassetid://137236537240866"
local SNIPER_UNEQUIP_ANIMATION_ID = "rbxassetid://95718113462447"

-- Fungsi untuk memuat animasi
local function playSniperAnimation(character)
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return nil end

    -- Hentikan animasi lama jika ada
    if equipAnimationTrack and equipAnimationTrack.IsPlaying then
        equipAnimationTrack:Stop()
    end
    if idleAnimationTrack and idleAnimationTrack.IsPlaying then
        idleAnimationTrack:Stop()
    end

    -- Buat animasi equip jika belum ada
    local equipAnimation = character:FindFirstChild("SniperEquipAnimation")
    if equipAnimation == nil then
        equipAnimation = Instance.new("Animation")
        equipAnimation.Name = "SniperEquipAnimation"
        equipAnimation.AnimationId = SNIPER_EQUIP_ANIMATION_ID
        equipAnimation.Parent = character
    end

    equipAnimationTrack = humanoid:LoadAnimation(equipAnimation)
    equipAnimationTrack:Play()
    
    task.wait(0.3)

    -- Buat animasi idle jika belum ada
    local idleAnimation = character:FindFirstChild("SniperIdleAnimation")
    if idleAnimation == nil then
        idleAnimation = Instance.new("Animation")
        idleAnimation.Name = "SniperIdleAnimation"
        idleAnimation.AnimationId = SNIPER_IDLE_ANIMATION_ID
        idleAnimation.Parent = character
    end

    idleAnimationTrack = humanoid:LoadAnimation(idleAnimation)
    idleAnimationTrack.Looped = true
    idleAnimationTrack:Play()
end

local function stopSniperAnimation(character)
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return nil end

    -- Hentikan animasi lama jika ada
    if unequipAnimationTrack and unequipAnimationTrack.IsPlaying then
        unequipAnimationTrack:Stop()
    end

    -- Buat animasi equip jika belum ada
    local unequipAnimation = character:FindFirstChild("SniperUnequipAnimation")
    if unequipAnimation == nil then
        unequipAnimation = Instance.new("Animation")
        unequipAnimation.Name = "SniperUnequipAnimation"
        unequipAnimation.AnimationId = SNIPER_UNEQUIP_ANIMATION_ID
        unequipAnimation.Parent = character
    end

    unequipAnimationTrack = humanoid:LoadAnimation(unequipAnimation)
    unequipAnimationTrack:Play()

    -- Tunggu untul tidak tabrakan dengan playSniperAnimation
    task.wait(0.3)

    -- Pastikan animasi sniper idle berhenti sepenuhnya
    if idleAnimationTrack and idleAnimationTrack.IsPlaying then
        idleAnimationTrack:Stop()
        idleAnimationTrack = nil
    end
end

-- Fungsi untuk memulai rotasi karakter menghadap target
local function startFaceTarget(target)
    if not target or not target:IsA("BasePart") then return end
    targetPosition = target.Position

    local character = player.Character
    if not character then return end

    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end

    if not connection then
        connection = RunService.Heartbeat:Connect(function()
            local rootPart = character:FindFirstChild("HumanoidRootPart")
            if not rootPart then return end

            -- Paksa AutoRotate tetap mati
            humanoid.AutoRotate = false  

            -- Hitung rotasi ke arah target menggunakan CFrame
            local currentPosition = rootPart.Position
            local targetCFrame = CFrame.lookAt(currentPosition, targetPosition)

            -- Ambil rotasi saat ini dan target rotasi dalam sumbu Y
            local _, currentY, _ = rootPart.CFrame:ToEulerAnglesYXZ()
            local _, targetY, _ = targetCFrame:ToEulerAnglesYXZ()

            -- Lerp rotasi Y agar lebih halus
            local smoothedY = currentY + (targetY - currentY) * 0.1

            -- Terapkan rotasi hanya pada sumbu Y
            rootPart.CFrame = CFrame.new(currentPosition) * CFrame.Angles(0, smoothedY, 0)
        end)
    end

    playSniperAnimation(character)
end

-- Fungsi untuk menghentikan rotasi dan animasi
local function stopFaceTarget()
    if connection then
        connection:Disconnect()
        connection = nil
    end

    -- Pastikan AutoRotate diaktifkan kembali saat berhenti menghadap target
    local character = player.Character

    if character and character:FindFirstChild("Humanoid") then
        character.Humanoid.AutoRotate = true
    end

    stopSniperAnimation(character)
end

-- Fungsi saat karakter mati
local function onCharacterDied()
    stopFaceTarget()

    if startFaceTargetConnection and typeof(startFaceTargetConnection) == "RBXScriptConnection" then
        startFaceTargetConnection:Disconnect()
        startFaceTargetConnection = nil
    end

    if stopFaceTargetEvent and typeof(stopFaceTargetEvent) == "RBXScriptConnection" then
        stopFaceTargetEvent:Disconnect()
        stopFaceTargetEvent = nil
    end
end

-- Fungsi saat karakter ditambahkan
local function onCharacterAdded(character)
    -- **Hapus koneksi lama untuk mencegah event ganda**
    if startFaceTargetConnection then
        startFaceTargetConnection:Disconnect()
    end
    if stopFaceTargetConnection then
        stopFaceTargetConnection:Disconnect()
    end

    -- **Simpan koneksi baru**
    startFaceTargetConnection = startFaceTargetEvent.OnClientEvent:Connect(startFaceTarget)
    stopFaceTargetConnection = stopFaceTargetEvent.OnClientEvent:Connect(stopFaceTarget)

    -- Sambungkan fungsi saat karakter mati
    local humanoid = character:WaitForChild("Humanoid", 5)
    if humanoid then
        humanoid.Died:Connect(onCharacterDied)
    end
end

-- Sambungkan event ketika karakter ditambahkan
player.CharacterAdded:Connect(onCharacterAdded)

-- Sambungkan karakter awal saat player pertama kali join
if player.Character then
    onCharacterAdded(player.Character)
end
