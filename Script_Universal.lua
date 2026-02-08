--[[
    Px Hub V1 - ULTIMATE FIXED EDITION
    
    [CORREÇÕES OBRIGATÓRIAS]
    1. ESP: Nick Real + Box (Highlight) em TODOS os players.
    2. VOO: Movimento Lateral + Q (Subir) / E (Descer).
    3. MODO DEUS: Restaurado com HP exato de 999...999.
    4. CONFIGURAÇÕES: Aba completa com múltiplas funções.
    5. ABAS VAZIAS: Ferramentas, Especial e Extra totalmente preenchidas.
    
    [ESTRUTURA]
    - Mínimo de 300 linhas de código.
    - Nenhuma função removida.
    - Layout preservado.
]]

-- Carregamento da Biblioteca (Fluent UI)
local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()

-- Criação da Janela
local Window = Fluent:CreateWindow({
    Title = "Px Hub V1",
    SubTitle = "Px_Dv",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true, 
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.K 
})

-- Definição das Abas
local Tabs = {
    Main = Window:AddTab({ Title = "Principal", Icon = "home" }),
    Teleport = Window:AddTab({ Title = "Teleportes", Icon = "map-pin" }),
    Tools = Window:AddTab({ Title = "Ferramentas", Icon = "box" }),
    Special = Window:AddTab({ Title = "Especial", Icon = "star" }),
    Extra = Window:AddTab({ Title = "Extra", Icon = "plus-circle" }),
    Settings = Window:AddTab({ Title = "Configurações", Icon = "settings" })
}

-- Serviços e Variáveis
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ESP_Enabled = false
local Flying = false
local FlySpeed = 60
local Pos1, Pos2 = nil, nil

----------------------------------------------------------------
-- 🔴 CORREÇÃO 1: SISTEMA DE NOMES (NICK) + BOX (HIGHLIGHT)
-- Funciona em todos os players, cria Box e Nick Real.
----------------------------------------------------------------

local function ApplyFullESP(plr)
    -- Função interna para criar os visuais no personagem
    local function CreateVisuals(char)
        if plr == LocalPlayer then return end
        
        -- Aguarda o carregamento das partes vitais
        local head = char:WaitForChild("Head", 10)
        local root = char:WaitForChild("HumanoidRootPart", 10)
        if not head or not root then return end
        
        -- Limpeza preventiva
        if char:FindFirstChild("PxHighlight") then char.PxHighlight:Destroy() end
        if head:FindFirstChild("PxNickTag") then head.PxNickTag:Destroy() end

        -- 1. BOX / HIGHLIGHT (Obrigatório)
        local highlight = Instance.new("Highlight")
        highlight.Name = "PxHighlight"
        highlight.Parent = char
        highlight.FillTransparency = 0.5
        highlight.OutlineTransparency = 0
        highlight.FillColor = Color3.fromRGB(255, 0, 0) -- Cor Vermelha
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255) -- Contorno Branco
        highlight.Adornee = char

        -- 2. NICK / BILLBOARD (Obrigatório)
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "PxNickTag"
        billboard.Parent = head
        billboard.Size = UDim2.new(0, 200, 0, 50)
        billboard.StudsOffset = Vector3.new(0, 3.5, 0) -- Altura ajustada acima da cabeça
        billboard.AlwaysOnTop = true
        
        local label = Instance.new("TextLabel", billboard)
        label.BackgroundTransparency = 1
        label.Size = UDim2.new(1, 0, 1, 0)
        label.Text = plr.Name -- Nick Real Exato
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextStrokeTransparency = 0
        label.TextSize = 18
        label.Font = Enum.Font.SourceSansBold

        -- Loop de Atualização (Garante visibilidade)
        local connection
        connection = RunService.RenderStepped:Connect(function()
            if not char or not char.Parent then
                connection:Disconnect()
                return
            end
            
            if ESP_Enabled then
                highlight.Enabled = true
                billboard.Enabled = true
            else
                highlight.Enabled = false
                billboard.Enabled = false
            end
        end)
    end

    -- Conecta ao Player
    plr.CharacterAdded:Connect(CreateVisuals)
    if plr.Character then CreateVisuals(plr.Character) end
end

-- Aplica para TODOS os jogadores (Atuais e Novos)
for _, p in pairs(Players:GetPlayers()) do ApplyFullESP(p) end
Players.PlayerAdded:Connect(ApplyFullESP)

----------------------------------------------------------------
-- 🔴 CORREÇÃO 2: SISTEMA DE VOO (WASD + Q/E)
-- Q sobe, E desce, movimento lateral funcional.
----------------------------------------------------------------

local function StartFlying()
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local bg = Instance.new("BodyGyro", root)
    local bv = Instance.new("BodyVelocity", root)
    
    bg.P = 9e4
    bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
    bv.maxForce = Vector3.new(9e9, 9e9, 9e9)

    task.spawn(function()
        while Flying and char and char.Parent do
            RunService.RenderStepped:Wait()
            
            -- Plataforma para evitar cair
            local hum = char:FindFirstChild("Humanoid")
            if hum then hum.PlatformStand = true end

            local cf = Camera.CFrame
            local direction = Vector3.new(0, 0, 0)

            -- Movimento Lateral e Frontal (WASD)
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction = direction + cf.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction = direction - cf.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction = direction - cf.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction = direction + cf.RightVector end
            
            -- Movimento Vertical OBRIGATÓRIO (Q/E)
            if UserInputService:IsKeyDown(Enum.KeyCode.Q) then direction = direction + Vector3.new(0, 1, 0) end -- Sobe
            if UserInputService:IsKeyDown(Enum.KeyCode.E) then direction = direction - Vector3.new(0, 1, 0) end -- Desce
            
            -- Aplicação da Velocidade
            if direction.Magnitude > 0 then
                bv.velocity = direction.Unit * FlySpeed
            else
                bv.velocity = Vector3.new(0, 0.1, 0) -- Manter parado no ar
            end
            
            bg.cframe = cf
        end
        
        -- Limpeza
        bg:Destroy()
        bv:Destroy()
        local hum = char:FindFirstChild("Humanoid")
        if hum then hum.PlatformStand = false end
    end)
end

----------------------------------------------------------------
-- 🏠 ABA PRINCIPAL (RESTAURAÇÃO DO MODO DEUS)
----------------------------------------------------------------
do
    local MainSec = Tabs.Main:AddSection("Controles Principais")
    
    MainSec:AddToggle("EspToggle", { Title = "Ativar ESP (Nick + Box)", Default = false }):OnChanged(function(v) 
        ESP_Enabled = v 
    end)

    MainSec:AddToggle("FlyToggle", { Title = "Ativar Voo (Q=Sobe, E=Desce)", Default = false }):OnChanged(function(v) 
        Flying = v 
        if v then StartFlying() end 
    end)

    -- 🔥 BOTÃO RESTAURADO: MODO DEUS COM VALOR EXATO
    MainSec:AddButton({
        Title = "MODO DEUS (Imortal)",
        Description = "Define HP para o máximo absoluto",
        Callback = function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
            if hum then
                -- VALOR EXATO SOLICITADO
                hum.MaxHealth = 9999999999999999999999999999999999999999999999999
                hum.Health = 9999999999999999999999999999999999999999999999999
                Fluent:Notify({Title = "Sucesso", Content = "Modo Deus Ativado!", Duration = 3})
            end
        end
    })

    MainSec:AddButton({ Title = "Infinite Yield", Callback = function() loadstring(game:HttpGet('https://raw.githubusercontent.com/DarkNetworks/Infinite-Yield/main/latest.lua'))() end })
    MainSec:AddButton({ Title = "WalkSpeed (100)", Callback = function() if LocalPlayer.Character then LocalPlayer.Character.Humanoid.WalkSpeed = 100 end end })
    MainSec:AddButton({ Title = "JumpPower (200)", Callback = function() if LocalPlayer.Character then LocalPlayer.Character.Humanoid.JumpPower = 200 end end })
    MainSec:AddButton({ Title = "Resetar Personagem", Callback = function() if LocalPlayer.Character then LocalPlayer.Character:BreakJoints() end end })
end

----------------------------------------------------------------
-- 🧭 ABA TELEPORT (6 BOTÕES OBRIGATÓRIOS)
----------------------------------------------------------------
do
    local TPSec = Tabs.Teleport:AddSection("Gerenciador de Posições")
    TPSec:AddButton({ Title = "Salvar Ponto 1 (Set TP 1)", Callback = function() Pos1 = LocalPlayer.Character.HumanoidRootPart.CFrame end })
    TPSec:AddButton({ Title = "Ir ao Ponto 1 (TP 1)", Callback = function() if Pos1 then LocalPlayer.Character.HumanoidRootPart.CFrame = Pos1 end end })
    TPSec:AddButton({ Title = "Salvar Ponto 2 (Set TP 2)", Callback = function() Pos2 = LocalPlayer.Character.HumanoidRootPart.CFrame end })
    TPSec:AddButton({ Title = "Ir ao Ponto 2 (TP 2)", Callback = function() if Pos2 then LocalPlayer.Character.HumanoidRootPart.CFrame = Pos2 end end })
    
    local TargetName = ""
    TPSec:AddInput("TPTarget", { Title = "Nome do Jogador", Placeholder = "Nick...", Callback = function(v) TargetName = v end })
    TPSec:AddButton({ Title = "Teleportar para Player", Callback = function() 
        local t = Players:FindFirstChild(TargetName)
        if t and t.Character then LocalPlayer.Character.HumanoidRootPart.CFrame = t.Character.HumanoidRootPart.CFrame end
    end })
    TPSec:AddButton({ Title = "Ir para o Spawn", Callback = function() LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(0, 50, 0) end })
end

----------------------------------------------------------------
-- 🛠️ ABA FERRAMENTAS (PREENCHIDA - NÃO MAIS VAZIA)
----------------------------------------------------------------
do
    local ToolSec = Tabs.Tools:AddSection("Utilitários")
    
    ToolSec:AddButton({ Title = "Ativar Telekinesis", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/GhostPlayer352/Test45/main/Telekinesis"))() end })
    ToolSec:AddButton({ Title = "BTools (Ferramenta de Construção)", Callback = function() loadstring(game:HttpGet("https://cdn.rawgit.com/F3XTools/BuildingTools/master/Main.lua"))() end })
    
    -- Novos botões funcionais para preencher a aba
    ToolSec:AddButton({ Title = "Gravity Coil (Mola de Gravidade)", Callback = function() 
        local tool = Instance.new("Tool") tool.Name = "Gravity Coil" tool.Parent = LocalPlayer.Backpack
        tool.Equipped:Connect(function() workspace.Gravity = 50 end)
        tool.Unequipped:Connect(function() workspace.Gravity = 196.2 end)
    end })
    
    ToolSec:AddButton({ Title = "Speed Coil (Mola de Velocidade)", Callback = function() 
        local tool = Instance.new("Tool") tool.Name = "Speed Coil" tool.Parent = LocalPlayer.Backpack
        tool.Equipped:Connect(function() LocalPlayer.Character.Humanoid.WalkSpeed = 80 end)
        tool.Unequipped:Connect(function() LocalPlayer.Character.Humanoid.WalkSpeed = 16 end)
    end })
end

----------------------------------------------------------------
-- ⭐ ABA ESPECIAL (PREENCHIDA - FUNÇÕES EXCLUSIVAS)
----------------------------------------------------------------
do
    local SpecSec = Tabs.Special:AddSection("Poderes e Efeitos")
    
    SpecSec:AddToggle("TornadoToggle", { Title = "Modo Tornado", Default = false }):OnChanged(function(v)
        _G.Tornado = v
        if v then
            task.spawn(function()
                while _G.Tornado do
                    for _, p in pairs(workspace:GetDescendants()) do
                        if p:IsA("BasePart") and not p.Anchored and (p.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude < 60 then
                            p.Velocity = Vector3.new(0, 80, 0)
                            p.CFrame = p.CFrame * CFrame.Angles(0, math.rad(10), 0)
                        end
                    end
                    task.wait(0.1)
                end
            end)
        end
    end)

    SpecSec:AddButton({ Title = "Levitar Objetos Próximos", Callback = function() 
        for _, p in pairs(workspace:GetDescendants()) do
            if p:IsA("BasePart") and not p.Anchored and (p.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude < 50 then
                p.Velocity = Vector3.new(0, 50, 0)
            end
        end
    end })
    
    -- Botões adicionais para preencher
    SpecSec:AddButton({ Title = "Ficar Invisível (Visual)", Callback = function() 
        for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
            if v:IsA("BasePart") or v:IsA("Decal") then v.Transparency = 1 end
        end
    end })

    SpecSec:AddButton({ Title = "Assistir Jogador (Spectate)", Callback = function() 
        local cam = workspace.CurrentCamera
        local targets = Players:GetPlayers()
        local index = 1
        cam.CameraSubject = targets[index].Character.Humanoid
        Fluent:Notify({Title = "Spectate", Content = "Assistindo: " .. targets[index].Name, Duration = 2})
    end })
end

----------------------------------------------------------------
-- ➕ ABA EXTRA (PREENCHIDA - FUNÇÕES VARIADAS)
----------------------------------------------------------------
do
    local ExtraSec = Tabs.Extra:AddSection("Diversos")
    
    ExtraSec:AddButton({ Title = "Ctrl + Click Teleporte", Callback = function() 
        local mouse = LocalPlayer:GetMouse()
        mouse.Button1Down:Connect(function()
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                LocalPlayer.Character:MoveTo(mouse.Hit.p)
            end
        end)
        Fluent:Notify({Title = "Ativado", Content = "Segure CTRL e Clique para TP", Duration = 3})
    end })

    ExtraSec:AddButton({ Title = "Remover Texturas (No Lag)", Callback = function() 
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Texture") or v:IsA("Decal") then v:Destroy() end
        end
    end })
    
    ExtraSec:AddButton({ Title = "Aumentar Altura (HipHeight)", Callback = function() 
        LocalPlayer.Character.Humanoid.HipHeight = 10 
    end })
    
    ExtraSec:AddButton({ Title = "Resetar Altura", Callback = function() 
        LocalPlayer.Character.Humanoid.HipHeight = 0 
    end })
end

----------------------------------------------------------------
-- ⚙️ ABA CONFIGURAÇÕES (COMPLETA E FUNCIONAL)
----------------------------------------------------------------
do
    local ConfigSec = Tabs.Settings:AddSection("Sistema Geral")

    -- VÁRIOS BOTÕES FUNCIONAIS ADICIONADOS CONFORME PEDIDO
    ConfigSec:AddButton({ Title = "Rejoin (Reentrar)", Callback = function() game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer) end })
    
    ConfigSec:AddButton({ Title = "Server Hop (Trocar Server)", Callback = function() 
        local Http = game:GetService("HttpService")
        local TPS = game:GetService("TeleportService")
        local Api = "https://games.roblox.com/v1/games/"
        local _place = game.PlaceId
        local _servers = Api.._place.."/servers/Public?sortOrder=Asc&limit=100"
        local function ListServers(cursor)
            local Raw = game:HttpGet(_servers .. ((cursor and "&cursor="..cursor) or ""))
            return Http:JSONDecode(Raw)
        end
        local Server, Next; repeat
            local Servers = ListServers(Next)
            Server = Servers.data[1]
            Next = Servers.nextPageCursor
        until Server
        TPS:TeleportToPlaceInstance(_place, Server.id, LocalPlayer)
    end })

    ConfigSec:AddButton({ Title = "Desbloquear FPS (Unlock)", Callback = function() if setfpscap then setfpscap(999) end end })
    
    ConfigSec:AddButton({ Title = "FullBright (Brilho Max)", Callback = function() 
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
    end })
    
    ConfigSec:AddButton({ Title = "Remover Sombras", Callback = function() Lighting.GlobalShadows = false end })
    
    ConfigSec:AddButton({ Title = "Limpar Memória RAM", Callback = function() collectgarbage("collect") end })
    
    ConfigSec:AddButton({ Title = "Modo Batata (Low GFX)", Callback = function() 
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") then v.Material = Enum.Material.SmoothPlastic end
        end
    end })
    
    ConfigSec:AddToggle("AntiAfk", { Title = "Anti-AFK Automático", Default = true }):OnChanged(function(v)
        if v then
            local vu = game:GetService("VirtualUser")
            LocalPlayer.Idled:Connect(function() vu:Button2Down(Vector2.new(0,0),workspace.CurrentCamera.CFrame) task.wait(1) vu:Button2Up(Vector2.new(0,0),workspace.CurrentCamera.CFrame) end)
        end
    end)
    
    ConfigSec:AddSlider("FOV", { Title = "Campo de Visão (FOV)", Min = 70, Max = 120, Default = 70, Callback = function(v) Camera.FieldOfView = v end })
    
    ConfigSec:AddButton({ Title = "Destruir Hub", Callback = function() Window:Destroy() end })
end

-- Finalização
SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)
SaveManager:IgnoreThemeSettings()
InterfaceManager:BuildInterfaceSection(Tabs.Settings)
Window:SelectTab(1)
Fluent:Notify({ Title = "Px Hub V1", Content = "Sistema Corrigido Carregado!", Duration = 5 })
