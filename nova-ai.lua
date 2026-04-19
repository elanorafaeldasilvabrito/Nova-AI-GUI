--// ═══════════════════════════════════════════════════════════════════
--// 🤖 NOVA AI - ChatBot Profissional v2.0
--// Motor: Groq API (LLaMA)
--// ═══════════════════════════════════════════════════════════════════

--// Serviços
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()

--// Configuração da API
local API_CONFIG = {
    Key = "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",
    URL = "https://api.groq.com/openai/v1/chat/completions",
    Model = "llama-3.1-8b-instant",
    SystemPrompt = "Você é a NOVA AI, uma assistente virtual inteligente, amigável e profissional. Responda sempre em português brasileiro de forma clara e útil. Seja concisa mas completa. Use emojis ocasionalmente para tornar a conversa agradável."
}

--// Histórico de conversa
local ConversationHistory = {
    {role = "system", content = API_CONFIG.SystemPrompt}
}

--// Paleta de Cores Profissional
local Colors = {
    Background = Color3.fromRGB(13, 13, 18),
    Surface = Color3.fromRGB(20, 20, 28),
    SurfaceLight = Color3.fromRGB(28, 28, 38),
    SurfaceHover = Color3.fromRGB(35, 35, 48),
    Primary = Color3.fromRGB(99, 102, 241),
    PrimaryLight = Color3.fromRGB(129, 132, 255),
    PrimaryDark = Color3.fromRGB(67, 56, 202),
    Accent = Color3.fromRGB(34, 211, 238),
    AccentGlow = Color3.fromRGB(34, 211, 238),
    Success = Color3.fromRGB(52, 211, 153),
    Error = Color3.fromRGB(248, 113, 113),
    Warning = Color3.fromRGB(251, 191, 36),
    TextPrimary = Color3.fromRGB(240, 240, 255),
    TextSecondary = Color3.fromRGB(160, 160, 190),
    TextMuted = Color3.fromRGB(100, 100, 130),
    UserBubble = Color3.fromRGB(99, 102, 241),
    BotBubble = Color3.fromRGB(28, 28, 42),
    Border = Color3.fromRGB(45, 45, 65),
    InputBg = Color3.fromRGB(18, 18, 25),
    Shadow = Color3.fromRGB(0, 0, 0),
}

--// Utilidades de Tween
local function Tween(obj, duration, props, style, direction)
    local tween = TweenService:Create(obj, TweenInfo.new(
        duration,
        style or Enum.EasingStyle.Quint,
        direction or Enum.EasingDirection.Out
    ), props)
    tween:Play()
    return tween
end

local function RippleEffect(button)
    local ripple = Instance.new("Frame")
    ripple.Name = "Ripple"
    ripple.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ripple.BackgroundTransparency = 0.7
    ripple.BorderSizePixel = 0
    ripple.AnchorPoint = Vector2.new(0.5, 0.5)
    ripple.Size = UDim2.new(0, 0, 0, 0)

    local mousePos = UserInputService:GetMouseLocation()
    local relativePos = Vector2.new(
        mousePos.X - button.AbsolutePosition.X,
        mousePos.Y - button.AbsolutePosition.Y
    )
    ripple.Position = UDim2.new(0, relativePos.X, 0, relativePos.Y)

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = ripple

    ripple.Parent = button

    local maxSize = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * 2.5
    Tween(ripple, 0.6, {Size = UDim2.new(0, maxSize, 0, maxSize), BackgroundTransparency = 1})

    task.delay(0.6, function()
        ripple:Destroy()
    end)
end

--// ═══════════════════════════════════════════════════════════════════
--// CONSTRUÇÃO DA UI
--// ═══════════════════════════════════════════════════════════════════

--// Limpar UI anterior
if game.CoreGui:FindFirstChild("NovaAI_ChatBot") then
    game.CoreGui:FindFirstChild("NovaAI_ChatBot"):Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NovaAI_ChatBot"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999

pcall(function()
    ScreenGui.Parent = game.CoreGui
end)
if not ScreenGui.Parent then
    ScreenGui.Parent = Player:WaitForChild("PlayerGui")
end

--// ═══════════════════════════════════════════════════════════════════
--// BOTÃO FLUTUANTE (Toggle)
--// ═══════════════════════════════════════════════════════════════════

local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleButton"
ToggleButton.Size = UDim2.new(0, 56, 0, 56)
ToggleButton.Position = UDim2.new(1, -76, 1, -76)
ToggleButton.BackgroundColor3 = Colors.Primary
ToggleButton.Text = ""
ToggleButton.AutoButtonColor = false
ToggleButton.BorderSizePixel = 0
ToggleButton.ZIndex = 100
ToggleButton.Parent = ScreenGui

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(1, 0)
ToggleCorner.Parent = ToggleButton

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Colors.PrimaryLight
ToggleStroke.Thickness = 2
ToggleStroke.Transparency = 0.5
ToggleStroke.Parent = ToggleButton

local ToggleIcon = Instance.new("TextLabel")
ToggleIcon.Name = "Icon"
ToggleIcon.Size = UDim2.new(1, 0, 1, 0)
ToggleIcon.BackgroundTransparency = 1
ToggleIcon.Text = "🤖"
ToggleIcon.TextSize = 26
ToggleIcon.Font = Enum.Font.GothamBold
ToggleIcon.TextColor3 = Colors.TextPrimary
ToggleIcon.ZIndex = 101
ToggleIcon.Parent = ToggleButton

-- Glow do botão toggle
local ToggleGlow = Instance.new("ImageLabel")
ToggleGlow.Name = "Glow"
ToggleGlow.Size = UDim2.new(1, 40, 1, 40)
ToggleGlow.Position = UDim2.new(0.5, 0, 0.5, 0)
ToggleGlow.AnchorPoint = Vector2.new(0.5, 0.5)
ToggleGlow.BackgroundTransparency = 1
ToggleGlow.Image = "rbxassetid://5028857084"
ToggleGlow.ImageColor3 = Colors.Primary
ToggleGlow.ImageTransparency = 0.6
ToggleGlow.ZIndex = 99
ToggleGlow.Parent = ToggleButton

-- Animação de pulso no botão toggle
task.spawn(function()
    while ToggleButton and ToggleButton.Parent do
        Tween(ToggleGlow, 1.5, {ImageTransparency = 0.3, Size = UDim2.new(1, 50, 1, 50)})
        task.wait(1.5)
        Tween(ToggleGlow, 1.5, {ImageTransparency = 0.7, Size = UDim2.new(1, 30, 1, 30)})
        task.wait(1.5)
    end
end)

--// ═══════════════════════════════════════════════════════════════════
--// JANELA PRINCIPAL
--// ═══════════════════════════════════════════════════════════════════

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 420, 0, 580)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = Colors.Background
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Visible = false
MainFrame.BackgroundTransparency = 1
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Colors.Border
MainStroke.Thickness = 1.5
MainStroke.Transparency = 0.3
MainStroke.Parent = MainFrame

--// Shadow (sombra atrás da janela)
local ShadowFrame = Instance.new("ImageLabel")
ShadowFrame.Name = "Shadow"
ShadowFrame.Size = UDim2.new(1, 60, 1, 60)
ShadowFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
ShadowFrame.AnchorPoint = Vector2.new(0.5, 0.5)
ShadowFrame.BackgroundTransparency = 1
ShadowFrame.Image = "rbxassetid://5028857084"
ShadowFrame.ImageColor3 = Color3.fromRGB(0, 0, 0)
ShadowFrame.ImageTransparency = 0.4
ShadowFrame.ZIndex = -1
ShadowFrame.Parent = MainFrame

--// ═══════════════════════════════════════════════════════════════════
--// HEADER (Cabeçalho)
--// ═══════════════════════════════════════════════════════════════════

local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 65)
Header.Position = UDim2.new(0, 0, 0, 0)
Header.BackgroundColor3 = Colors.Surface
Header.BorderSizePixel = 0
Header.ZIndex = 10
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 16)
HeaderCorner.Parent = Header

-- Fix: cobrir os cantos inferiores arredondados do header
local HeaderFix = Instance.new("Frame")
HeaderFix.Name = "CornerFix"
HeaderFix.Size = UDim2.new(1, 0, 0, 20)
HeaderFix.Position = UDim2.new(0, 0, 1, -20)
HeaderFix.BackgroundColor3 = Colors.Surface
HeaderFix.BorderSizePixel = 0
HeaderFix.ZIndex = 10
HeaderFix.Parent = Header

-- Linha gradiente abaixo do header
local HeaderLine = Instance.new("Frame")
HeaderLine.Name = "GradientLine"
HeaderLine.Size = UDim2.new(1, 0, 0, 2)
HeaderLine.Position = UDim2.new(0, 0, 1, 0)
HeaderLine.BackgroundColor3 = Colors.Primary
HeaderLine.BorderSizePixel = 0
HeaderLine.ZIndex = 11
HeaderLine.Parent = Header

local HeaderLineGradient = Instance.new("UIGradient")
HeaderLineGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Colors.Primary),
    ColorSequenceKeypoint.new(0.5, Colors.Accent),
    ColorSequenceKeypoint.new(1, Colors.Primary)
})
HeaderLineGradient.Parent = HeaderLine

-- Animação do gradiente
task.spawn(function()
    local offset = 0
    while HeaderLineGradient and HeaderLineGradient.Parent do
        offset = (offset + 0.005) % 1
        HeaderLineGradient.Offset = Vector2.new(offset, 0)
        RunService.Heartbeat:Wait()
    end
end)

-- Avatar do Bot no Header
local BotAvatarFrame = Instance.new("Frame")
BotAvatarFrame.Name = "BotAvatar"
BotAvatarFrame.Size = UDim2.new(0, 42, 0, 42)
BotAvatarFrame.Position = UDim2.new(0, 16, 0.5, 0)
BotAvatarFrame.AnchorPoint = Vector2.new(0, 0.5)
BotAvatarFrame.BackgroundColor3 = Colors.Primary
BotAvatarFrame.BorderSizePixel = 0
BotAvatarFrame.ZIndex = 12
BotAvatarFrame.Parent = Header

local BotAvatarCorner = Instance.new("UICorner")
BotAvatarCorner.CornerRadius = UDim.new(1, 0)
BotAvatarCorner.Parent = BotAvatarFrame

local BotAvatarStroke = Instance.new("UIStroke")
BotAvatarStroke.Color = Colors.PrimaryLight
BotAvatarStroke.Thickness = 2
BotAvatarStroke.Transparency = 0.4
BotAvatarStroke.Parent = BotAvatarFrame

local BotAvatarText = Instance.new("TextLabel")
BotAvatarText.Size = UDim2.new(1, 0, 1, 0)
BotAvatarText.BackgroundTransparency = 1
BotAvatarText.Text = "✦"
BotAvatarText.TextSize = 20
BotAvatarText.Font = Enum.Font.GothamBold
BotAvatarText.TextColor3 = Colors.TextPrimary
BotAvatarText.ZIndex = 13
BotAvatarText.Parent = BotAvatarFrame

-- Título e Status
local TitleContainer = Instance.new("Frame")
TitleContainer.Name = "TitleContainer"
TitleContainer.Size = UDim2.new(1, -140, 1, 0)
TitleContainer.Position = UDim2.new(0, 68, 0, 0)
TitleContainer.BackgroundTransparency = 1
TitleContainer.ZIndex = 12
TitleContainer.Parent = Header

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.Size = UDim2.new(1, 0, 0, 22)
TitleLabel.Position = UDim2.new(0, 0, 0, 12)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "NOVA AI"
TitleLabel.TextSize = 17
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextColor3 = Colors.TextPrimary
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 12
TitleLabel.Parent = TitleContainer

local StatusContainer = Instance.new("Frame")
StatusContainer.Name = "StatusContainer"
StatusContainer.Size = UDim2.new(1, 0, 0, 16)
StatusContainer.Position = UDim2.new(0, 0, 0, 35)
StatusContainer.BackgroundTransparency = 1
StatusContainer.ZIndex = 12
StatusContainer.Parent = TitleContainer

local StatusDot = Instance.new("Frame")
StatusDot.Name = "Dot"
StatusDot.Size = UDim2.new(0, 8, 0, 8)
StatusDot.Position = UDim2.new(0, 0, 0.5, 0)
StatusDot.AnchorPoint = Vector2.new(0, 0.5)
StatusDot.BackgroundColor3 = Colors.Success
StatusDot.BorderSizePixel = 0
StatusDot.ZIndex = 13
StatusDot.Parent = StatusContainer

local StatusDotCorner = Instance.new("UICorner")
StatusDotCorner.CornerRadius = UDim.new(1, 0)
StatusDotCorner.Parent = StatusDot

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Name = "StatusText"
StatusLabel.Size = UDim2.new(1, -14, 1, 0)
StatusLabel.Position = UDim2.new(0, 14, 0, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Online • Pronta para ajudar"
StatusLabel.TextSize = 11
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextColor3 = Colors.Success
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.ZIndex = 12
StatusLabel.Parent = StatusContainer

-- Botões do Header (Limpar + Fechar)
local ClearButton = Instance.new("TextButton")
ClearButton.Name = "ClearBtn"
ClearButton.Size = UDim2.new(0, 36, 0, 36)
ClearButton.Position = UDim2.new(1, -96, 0.5, 0)
ClearButton.AnchorPoint = Vector2.new(0, 0.5)
ClearButton.BackgroundColor3 = Colors.SurfaceLight
ClearButton.Text = ""
ClearButton.AutoButtonColor = false
ClearButton.BorderSizePixel = 0
ClearButton.ZIndex = 12
ClearButton.Parent = Header

local ClearCorner = Instance.new("UICorner")
ClearCorner.CornerRadius = UDim.new(0, 10)
ClearCorner.Parent = ClearButton

local ClearIcon = Instance.new("TextLabel")
ClearIcon.Size = UDim2.new(1, 0, 1, 0)
ClearIcon.BackgroundTransparency = 1
ClearIcon.Text = "🗑"
ClearIcon.TextSize = 16
ClearIcon.Font = Enum.Font.GothamBold
ClearIcon.TextColor3 = Colors.TextSecondary
ClearIcon.ZIndex = 13
ClearIcon.Parent = ClearButton

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "MinimizeBtn"
MinimizeButton.Size = UDim2.new(0, 36, 0, 36)
MinimizeButton.Position = UDim2.new(1, -54, 0.5, 0)
MinimizeButton.AnchorPoint = Vector2.new(0, 0.5)
MinimizeButton.BackgroundColor3 = Colors.SurfaceLight
MinimizeButton.Text = ""
MinimizeButton.AutoButtonColor = false
MinimizeButton.BorderSizePixel = 0
MinimizeButton.ZIndex = 12
MinimizeButton.Parent = Header

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 10)
MinCorner.Parent = MinimizeButton

local MinIcon = Instance.new("TextLabel")
MinIcon.Size = UDim2.new(1, 0, 1, 0)
MinIcon.BackgroundTransparency = 1
MinIcon.Text = "✕"
MinIcon.TextSize = 16
MinIcon.Font = Enum.Font.GothamBold
MinIcon.TextColor3 = Colors.TextSecondary
MinIcon.ZIndex = 13
MinIcon.Parent = MinimizeButton

--// ═══════════════════════════════════════════════════════════════════
--// ÁREA DE MENSAGENS
--// ═══════════════════════════════════════════════════════════════════

local ChatArea = Instance.new("ScrollingFrame")
ChatArea.Name = "ChatArea"
ChatArea.Size = UDim2.new(1, 0, 1, -130)
ChatArea.Position = UDim2.new(0, 0, 0, 67)
ChatArea.BackgroundTransparency = 1
ChatArea.BorderSizePixel = 0
ChatArea.ScrollBarThickness = 3
ChatArea.ScrollBarImageColor3 = Colors.Primary
ChatArea.ScrollBarImageTransparency = 0.5
ChatArea.CanvasSize = UDim2.new(0, 0, 0, 0)
ChatArea.AutomaticCanvasSize = Enum.AutomaticSize.Y
ChatArea.ZIndex = 5
ChatArea.Parent = MainFrame

local ChatLayout = Instance.new("UIListLayout")
ChatLayout.Padding = UDim.new(0, 8)
ChatLayout.SortOrder = Enum.SortOrder.LayoutOrder
ChatLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
ChatLayout.Parent = ChatArea

local ChatPadding = Instance.new("UIPadding")
ChatPadding.PaddingTop = UDim.new(0, 12)
ChatPadding.PaddingBottom = UDim.new(0, 12)
ChatPadding.PaddingLeft = UDim.new(0, 12)
ChatPadding.PaddingRight = UDim.new(0, 12)
ChatPadding.Parent = ChatArea

--// ═══════════════════════════════════════════════════════════════════
--// BARRA DE INPUT
--// ═══════════════════════════════════════════════════════════════════

local InputArea = Instance.new("Frame")
InputArea.Name = "InputArea"
InputArea.Size = UDim2.new(1, 0, 0, 63)
InputArea.Position = UDim2.new(0, 0, 1, -63)
InputArea.BackgroundColor3 = Colors.Surface
InputArea.BorderSizePixel = 0
InputArea.ZIndex = 10
InputArea.Parent = MainFrame

local InputAreaCorner = Instance.new("UICorner")
InputAreaCorner.CornerRadius = UDim.new(0, 16)
InputAreaCorner.Parent = InputArea

local InputAreaFix = Instance.new("Frame")
InputAreaFix.Size = UDim2.new(1, 0, 0, 20)
InputAreaFix.Position = UDim2.new(0, 0, 0, 0)
InputAreaFix.BackgroundColor3 = Colors.Surface
InputAreaFix.BorderSizePixel = 0
InputAreaFix.ZIndex = 10
InputAreaFix.Parent = InputArea

-- Linha no topo do input
local InputTopLine = Instance.new("Frame")
InputTopLine.Size = UDim2.new(1, -24, 0, 1)
InputTopLine.Position = UDim2.new(0, 12, 0, 0)
InputTopLine.BackgroundColor3 = Colors.Border
InputTopLine.BackgroundTransparency = 0.5
InputTopLine.BorderSizePixel = 0
InputTopLine.ZIndex = 11
InputTopLine.Parent = InputArea

-- Container do input
local InputContainer = Instance.new("Frame")
InputContainer.Name = "InputContainer"
InputContainer.Size = UDim2.new(1, -24, 0, 42)
InputContainer.Position = UDim2.new(0, 12, 0, 12)
InputContainer.BackgroundColor3 = Colors.InputBg
InputContainer.BorderSizePixel = 0
InputContainer.ZIndex = 11
InputContainer.ClipsDescendants = true
InputContainer.Parent = InputArea

local InputContCorner = Instance.new("UICorner")
InputContCorner.CornerRadius = UDim.new(0, 12)
InputContCorner.Parent = InputContainer

local InputStroke = Instance.new("UIStroke")
InputStroke.Color = Colors.Border
InputStroke.Thickness = 1.5
InputStroke.Transparency = 0.3
InputStroke.Parent = InputContainer

-- TextBox
local InputBox = Instance.new("TextBox")
InputBox.Name = "InputBox"
InputBox.Size = UDim2.new(1, -54, 1, 0)
InputBox.Position = UDim2.new(0, 14, 0, 0)
InputBox.BackgroundTransparency = 1
InputBox.Text = ""
InputBox.PlaceholderText = "Digite sua mensagem..."
InputBox.PlaceholderColor3 = Colors.TextMuted
InputBox.TextColor3 = Colors.TextPrimary
InputBox.TextSize = 14
InputBox.Font = Enum.Font.Gotham
InputBox.TextXAlignment = Enum.TextXAlignment.Left
InputBox.ClearTextOnFocus = false
InputBox.ZIndex = 12
InputBox.Parent = InputContainer

-- Botão Enviar
local SendButton = Instance.new("TextButton")
SendButton.Name = "SendBtn"
SendButton.Size = UDim2.new(0, 36, 0, 36)
SendButton.Position = UDim2.new(1, -39, 0.5, 0)
SendButton.AnchorPoint = Vector2.new(0, 0.5)
SendButton.BackgroundColor3 = Colors.Primary
SendButton.Text = ""
SendButton.AutoButtonColor = false
SendButton.BorderSizePixel = 0
SendButton.ZIndex = 12
SendButton.Parent = InputContainer

local SendCorner = Instance.new("UICorner")
SendCorner.CornerRadius = UDim.new(0, 10)
SendCorner.Parent = SendButton

local SendIcon = Instance.new("TextLabel")
SendIcon.Size = UDim2.new(1, 0, 1, 0)
SendIcon.BackgroundTransparency = 1
SendIcon.Text = "➤"
SendIcon.TextSize = 18
SendIcon.Font = Enum.Font.GothamBold
SendIcon.TextColor3 = Colors.TextPrimary
SendIcon.ZIndex = 13
SendIcon.Parent = SendButton

--// ═══════════════════════════════════════════════════════════════════
--// FUNÇÕES DE MENSAGENS
--// ═══════════════════════════════════════════════════════════════════

local messageOrder = 0

local function ScrollToBottom()
    task.wait(0.05)
    ChatArea.CanvasPosition = Vector2.new(0, math.max(0, ChatArea.AbsoluteCanvasSize.Y - ChatArea.AbsoluteSize.Y))
end

local function TypewriterEffect(label, text, speed)
    speed = speed or 0.015
    label.Text = ""
    for i = 1, #text do
        label.Text = string.sub(text, 1, i)
        ScrollToBottom()
        task.wait(speed)
    end
end

local function CreateMessageBubble(text, isUser, useTypewriter)
    messageOrder = messageOrder + 1
    local order = messageOrder

    local Container = Instance.new("Frame")
    Container.Name = isUser and "UserMsg_"..order or "BotMsg_"..order
    Container.Size = UDim2.new(1, 0, 0, 0)
    Container.AutomaticSize = Enum.AutomaticSize.Y
    Container.BackgroundTransparency = 1
    Container.LayoutOrder = order
    Container.ZIndex = 5
    Container.Parent = ChatArea

    local ContentFrame = Instance.new("Frame")
    ContentFrame.Name = "Content"
    ContentFrame.Size = UDim2.new(0, 0, 0, 0)
    ContentFrame.AutomaticSize = Enum.AutomaticSize.XY
    ContentFrame.Position = isUser and UDim2.new(1, 0, 0, 0) or UDim2.new(0, 0, 0, 0)
    ContentFrame.AnchorPoint = isUser and Vector2.new(1, 0) or Vector2.new(0, 0)
    ContentFrame.BackgroundTransparency = 1
    ContentFrame.ZIndex = 5
    ContentFrame.Parent = Container

    local ContentLayout = Instance.new("UIListLayout")
    ContentLayout.FillDirection = Enum.FillDirection.Horizontal
    ContentLayout.Padding = UDim.new(0, 8)
    ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ContentLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    ContentLayout.HorizontalAlignment = isUser and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Left
    ContentLayout.Parent = ContentFrame

    -- Avatar (só para bot)
    if not isUser then
        local AvatarFrame = Instance.new("Frame")
        AvatarFrame.Name = "Avatar"
        AvatarFrame.Size = UDim2.new(0, 30, 0, 30)
        AvatarFrame.BackgroundColor3 = Colors.Primary
        AvatarFrame.BorderSizePixel = 0
        AvatarFrame.LayoutOrder = 1
        AvatarFrame.ZIndex = 6
        AvatarFrame.Parent = ContentFrame

        local AvatarCorner = Instance.new("UICorner")
        AvatarCorner.CornerRadius = UDim.new(1, 0)
        AvatarCorner.Parent = AvatarFrame

        local AvatarIcon = Instance.new("TextLabel")
        AvatarIcon.Size = UDim2.new(1, 0, 1, 0)
        AvatarIcon.BackgroundTransparency = 1
        AvatarIcon.Text = "✦"
        AvatarIcon.TextSize = 14
        AvatarIcon.Font = Enum.Font.GothamBold
        AvatarIcon.TextColor3 = Colors.TextPrimary
        AvatarIcon.ZIndex = 7
        AvatarIcon.Parent = AvatarFrame
    end

    -- Bubble
    local Bubble = Instance.new("Frame")
    Bubble.Name = "Bubble"
    Bubble.Size = UDim2.new(0, 0, 0, 0)
    Bubble.AutomaticSize = Enum.AutomaticSize.XY
    Bubble.BackgroundColor3 = isUser and Colors.UserBubble or Colors.BotBubble
    Bubble.BorderSizePixel = 0
    Bubble.LayoutOrder = 2
    Bubble.ZIndex = 6
    Bubble.Parent = ContentFrame

    local BubbleConstraint = Instance.new("UISizeConstraint")
    BubbleConstraint.MaxSize = Vector2.new(260, math.huge)
    BubbleConstraint.Parent = Bubble

    local BubbleCorner = Instance.new("UICorner")
    BubbleCorner.CornerRadius = UDim.new(0, 14)
    BubbleCorner.Parent = Bubble

    local BubblePadding = Instance.new("UIPadding")
    BubblePadding.PaddingTop = UDim.new(0, 10)
    BubblePadding.PaddingBottom = UDim.new(0, 10)
    BubblePadding.PaddingLeft = UDim.new(0, 14)
    BubblePadding.PaddingRight = UDim.new(0, 14)
    BubblePadding.Parent = Bubble

    if not isUser then
        local BubbleStroke = Instance.new("UIStroke")
        BubbleStroke.Color = Colors.Border
        BubbleStroke.Thickness = 1
        BubbleStroke.Transparency = 0.5
        BubbleStroke.Parent = Bubble
    end

    -- Texto
    local MessageLabel = Instance.new("TextLabel")
    MessageLabel.Name = "Message"
    MessageLabel.Size = UDim2.new(0, 0, 0, 0)
    MessageLabel.AutomaticSize = Enum.AutomaticSize.XY
    MessageLabel.BackgroundTransparency = 1
    MessageLabel.Text = useTypewriter and "" or text
    MessageLabel.TextSize = 13
    MessageLabel.Font = Enum.Font.Gotham
    MessageLabel.TextColor3 = isUser and Color3.fromRGB(255, 255, 255) or Colors.TextPrimary
    MessageLabel.TextWrapped = true
    MessageLabel.TextXAlignment = Enum.TextXAlignment.Left
    MessageLabel.RichText = true
    MessageLabel.ZIndex = 7
    MessageLabel.Parent = Bubble

    -- Animação de entrada
    Bubble.BackgroundTransparency = 1
    MessageLabel.TextTransparency = 1

    task.spawn(function()
        task.wait(0.05)
        Tween(Bubble, 0.3, {BackgroundTransparency = 0})
        Tween(MessageLabel, 0.3, {TextTransparency = 0})

        if useTypewriter and not isUser then
            task.wait(0.2)
            TypewriterEffect(MessageLabel, text, 0.012)
        end

        ScrollToBottom()
    end)

    return MessageLabel, Container
end

local function CreateTypingIndicator()
    messageOrder = messageOrder + 1
    local order = messageOrder

    local Container = Instance.new("Frame")
    Container.Name = "TypingIndicator"
    Container.Size = UDim2.new(1, 0, 0, 0)
    Container.AutomaticSize = Enum.AutomaticSize.Y
    Container.BackgroundTransparency = 1
    Container.LayoutOrder = order
    Container.ZIndex = 5
    Container.Parent = ChatArea

    local ContentFrame = Instance.new("Frame")
    ContentFrame.Size = UDim2.new(0, 0, 0, 0)
    ContentFrame.AutomaticSize = Enum.AutomaticSize.XY
    ContentFrame.BackgroundTransparency = 1
    ContentFrame.ZIndex = 5
    ContentFrame.Parent = Container

    local ContentLayout = Instance.new("UIListLayout")
    ContentLayout.FillDirection = Enum.FillDirection.Horizontal
    ContentLayout.Padding = UDim.new(0, 8)
    ContentLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    ContentLayout.Parent = ContentFrame

    -- Avatar
    local AvatarFrame = Instance.new("Frame")
    AvatarFrame.Size = UDim2.new(0, 30, 0, 30)
    AvatarFrame.BackgroundColor3 = Colors.Primary
    AvatarFrame.BorderSizePixel = 0
    AvatarFrame.LayoutOrder = 1
    AvatarFrame.ZIndex = 6
    AvatarFrame.Parent = ContentFrame

    local AvatarCorner = Instance.new("UICorner")
    AvatarCorner.CornerRadius = UDim.new(1, 0)
    AvatarCorner.Parent = AvatarFrame

    local AvatarIcon = Instance.new("TextLabel")
    AvatarIcon.Size = UDim2.new(1, 0, 1, 0)
    AvatarIcon.BackgroundTransparency = 1
    AvatarIcon.Text = "✦"
    AvatarIcon.TextSize = 14
    AvatarIcon.Font = Enum.Font.GothamBold
    AvatarIcon.TextColor3 = Colors.TextPrimary
    AvatarIcon.ZIndex = 7
    AvatarIcon.Parent = AvatarFrame

    -- Bubble com dots
    local Bubble = Instance.new("Frame")
    Bubble.Size = UDim2.new(0, 70, 0, 38)
    Bubble.BackgroundColor3 = Colors.BotBubble
    Bubble.BorderSizePixel = 0
    Bubble.LayoutOrder = 2
    Bubble.ZIndex = 6
    Bubble.Parent = ContentFrame

    local BubbleCorner = Instance.new("UICorner")
    BubbleCorner.CornerRadius = UDim.new(0, 14)
    BubbleCorner.Parent = Bubble

    local BubbleStroke = Instance.new("UIStroke")
    BubbleStroke.Color = Colors.Border
    BubbleStroke.Thickness = 1
    BubbleStroke.Transparency = 0.5
    BubbleStroke.Parent = Bubble

    -- Dots animados
    local DotsContainer = Instance.new("Frame")
    DotsContainer.Size = UDim2.new(0, 40, 0, 10)
    DotsContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
    DotsContainer.AnchorPoint = Vector2.new(0.5, 0.5)
    DotsContainer.BackgroundTransparency = 1
    DotsContainer.ZIndex = 7
    DotsContainer.Parent = Bubble

    local dots = {}
    for i = 1, 3 do
        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, 8, 0, 8)
        dot.Position = UDim2.new(0, (i - 1) * 14, 0.5, 0)
        dot.AnchorPoint = Vector2.new(0, 0.5)
        dot.BackgroundColor3 = Colors.TextMuted
        dot.BorderSizePixel = 0
        dot.ZIndex = 8
        dot.Parent = DotsContainer

        local dotCorner = Instance.new("UICorner")
        dotCorner.CornerRadius = UDim.new(1, 0)
        dotCorner.Parent = dot

        dots[i] = dot
    end

    -- Animação dos dots
    task.spawn(function()
        while Container and Container.Parent do
            for i, dot in ipairs(dots) do
                Tween(dot, 0.3, {BackgroundColor3 = Colors.Primary, Size = UDim2.new(0, 8, 0, 10), Position = UDim2.new(0, (i-1)*14, 0.5, -2)})
                task.wait(0.15)
                Tween(dot, 0.3, {BackgroundColor3 = Colors.TextMuted, Size = UDim2.new(0, 8, 0, 8), Position = UDim2.new(0, (i-1)*14, 0.5, 0)})
            end
            task.wait(0.3)
        end
    end)

    ScrollToBottom()
    return Container
end

--// ═══════════════════════════════════════════════════════════════════
--// MENSAGEM DE BOAS-VINDAS
--// ═══════════════════════════════════════════════════════════════════

local function ShowWelcomeMessage()
    task.wait(0.3)

    local WelcomeContainer = Instance.new("Frame")
    WelcomeContainer.Name = "Welcome"
    WelcomeContainer.Size = UDim2.new(1, 0, 0, 0)
    WelcomeContainer.AutomaticSize = Enum.AutomaticSize.Y
    WelcomeContainer.BackgroundTransparency = 1
    WelcomeContainer.LayoutOrder = 0
    WelcomeContainer.ZIndex = 5
    WelcomeContainer.Parent = ChatArea

    local WelcomeCard = Instance.new("Frame")
    WelcomeCard.Name = "Card"
    WelcomeCard.Size = UDim2.new(1, 0, 0, 0)
    WelcomeCard.AutomaticSize = Enum.AutomaticSize.Y
    WelcomeCard.BackgroundColor3 = Colors.SurfaceLight
    WelcomeCard.BorderSizePixel = 0
    WelcomeCard.ZIndex = 6
    WelcomeCard.BackgroundTransparency = 1
    WelcomeCard.Parent = WelcomeContainer

    local WCardCorner = Instance.new("UICorner")
    WCardCorner.CornerRadius = UDim.new(0, 14)
    WCardCorner.Parent = WelcomeCard

    local WCardStroke = Instance.new("UIStroke")
    WCardStroke.Color = Colors.Border
    WCardStroke.Thickness = 1
    WCardStroke.Transparency = 0.5
    WCardStroke.Parent = WelcomeCard

    local WCardPadding = Instance.new("UIPadding")
    WCardPadding.PaddingTop = UDim.new(0, 20)
    WCardPadding.PaddingBottom = UDim.new(0, 20)
    WCardPadding.PaddingLeft = UDim.new(0, 20)
    WCardPadding.PaddingRight = UDim.new(0, 20)
    WCardPadding.Parent = WelcomeCard

    local WCardLayout = Instance.new("UIListLayout")
    WCardLayout.Padding = UDim.new(0, 10)
    WCardLayout.SortOrder = Enum.SortOrder.LayoutOrder
    WCardLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    WCardLayout.Parent = WelcomeCard

    -- Emoji grande
    local BigEmoji = Instance.new("TextLabel")
    BigEmoji.Size = UDim2.new(1, 0, 0, 40)
    BigEmoji.BackgroundTransparency = 1
    BigEmoji.Text = "🤖"
    BigEmoji.TextSize = 36
    BigEmoji.Font = Enum.Font.GothamBold
    BigEmoji.LayoutOrder = 1
    BigEmoji.ZIndex = 7
    BigEmoji.Parent = WelcomeCard

    -- Título
    local WTitle = Instance.new("TextLabel")
    WTitle.Size = UDim2.new(1, 0, 0, 24)
    WTitle.BackgroundTransparency = 1
    WTitle.Text = "Bem-vindo à NOVA AI!"
    WTitle.TextSize = 18
    WTitle.Font = Enum.Font.GothamBold
    WTitle.TextColor3 = Colors.TextPrimary
    WTitle.LayoutOrder = 2
    WTitle.ZIndex = 7
    WTitle.Parent = WelcomeCard

    -- Descrição
    local WDesc = Instance.new("TextLabel")
    WDesc.Size = UDim2.new(1, 0, 0, 0)
    WDesc.AutomaticSize = Enum.AutomaticSize.Y
    WDesc.BackgroundTransparency = 1
    WDesc.Text = "Sou sua assistente virtual inteligente.\nPosso te ajudar com qualquer pergunta!\nDigite algo abaixo para começar. ✨"
    WDesc.TextSize = 12
    WDesc.Font = Enum.Font.Gotham
    WDesc.TextColor3 = Colors.TextSecondary
    WDesc.TextWrapped = true
    WDesc.LayoutOrder = 3
    WDesc.ZIndex = 7
    WDesc.Parent = WelcomeCard

    -- Sugestões rápidas
    local SuggestionsLabel = Instance.new("TextLabel")
    SuggestionsLabel.Size = UDim2.new(1, 0, 0, 16)
    SuggestionsLabel.BackgroundTransparency = 1
    SuggestionsLabel.Text = "💡 Sugestões:"
    SuggestionsLabel.TextSize = 11
    SuggestionsLabel.Font = Enum.Font.GothamBold
    SuggestionsLabel.TextColor3 = Colors.TextMuted
    SuggestionsLabel.TextXAlignment = Enum.TextXAlignment.Left
    SuggestionsLabel.LayoutOrder = 4
    SuggestionsLabel.ZIndex = 7
    SuggestionsLabel.Parent = WelcomeCard

    local suggestions = {
        "💬 Me conte uma curiosidade",
        "📝 Me ajude a programar",
        "🎮 Dicas sobre Roblox",
    }

    for idx, suggestion in ipairs(suggestions) do
        local SugBtn = Instance.new("TextButton")
        SugBtn.Size = UDim2.new(1, 0, 0, 32)
        SugBtn.BackgroundColor3 = Colors.Surface
        SugBtn.Text = ""
        SugBtn.AutoButtonColor = false
        SugBtn.BorderSizePixel = 0
        SugBtn.LayoutOrder = 4 + idx
        SugBtn.ZIndex = 7
        SugBtn.Parent = WelcomeCard

        local SBCorner = Instance.new("UICorner")
        SBCorner.CornerRadius = UDim.new(0, 8)
        SBCorner.Parent = SugBtn

        local SBStroke = Instance.new("UIStroke")
        SBStroke.Color = Colors.Border
        SBStroke.Thickness = 1
        SBStroke.Transparency = 0.5
        SBStroke.Parent = SugBtn

        local SBLabel = Instance.new("TextLabel")
        SBLabel.Size = UDim2.new(1, -16, 1, 0)
        SBLabel.Position = UDim2.new(0, 8, 0, 0)
        SBLabel.BackgroundTransparency = 1
        SBLabel.Text = suggestion
        SBLabel.TextSize = 12
        SBLabel.Font = Enum.Font.Gotham
        SBLabel.TextColor3 = Colors.TextSecondary
        SBLabel.TextXAlignment = Enum.TextXAlignment.Left
        SBLabel.ZIndex = 8
        SBLabel.Parent = SugBtn

        -- Hover
        SugBtn.MouseEnter:Connect(function()
            Tween(SugBtn, 0.2, {BackgroundColor3 = Colors.SurfaceHover})
            Tween(SBStroke, 0.2, {Color = Colors.Primary, Transparency = 0.3})
            Tween(SBLabel, 0.2, {TextColor3 = Colors.PrimaryLight})
        end)

        SugBtn.MouseLeave:Connect(function()
            Tween(SugBtn, 0.2, {BackgroundColor3 = Colors.Surface})
            Tween(SBStroke, 0.2, {Color = Colors.Border, Transparency = 0.5})
            Tween(SBLabel, 0.2, {TextColor3 = Colors.TextSecondary})
        end)

        SugBtn.MouseButton1Click:Connect(function()
            RippleEffect(SugBtn)
            -- Remove emoji do início para usar como input
            local cleanText = suggestion:gsub("^.-%s", "", 1)
            InputBox.Text = cleanText
            InputBox:CaptureFocus()
        end)
    end

    -- Animação de entrada do card
    task.spawn(function()
        task.wait(0.1)
        Tween(WelcomeCard, 0.5, {BackgroundTransparency = 0})
    end)
end

--// ═══════════════════════════════════════════════════════════════════
--// COMUNICAÇÃO COM API
--// ═══════════════════════════════════════════════════════════════════

local isProcessing = false

local function SendToAPI(userMessage)
    table.insert(ConversationHistory, {role = "user", content = userMessage})

    local payload = HttpService:JSONEncode({
        model = API_CONFIG.Model,
        messages = ConversationHistory,
        temperature = 0.7,
        max_tokens = 1024,
        top_p = 0.9
    })

    local success, response = pcall(function()
        return request({
            Url = API_CONFIG.URL,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json",
                ["Authorization"] = "Bearer " .. API_CONFIG.Key
            },
            Body = payload
        })
    end)

    -- Fallback para syn.request / http.request
    if not success then
        local reqFunc = syn and syn.request or http and http.request or http_request or request
        if reqFunc then
            success, response = pcall(function()
                return reqFunc({
                    Url = API_CONFIG.URL,
                    Method = "POST",
                    Headers = {
                        ["Content-Type"] = "application/json",
                        ["Authorization"] = "Bearer " .. API_CONFIG.Key
                    },
                    Body = payload
                })
            end)
        end
    end

    if success and response and response.StatusCode == 200 then
        local data = HttpService:JSONDecode(response.Body)
        local aiMessage = data.choices[1].message.content
        table.insert(ConversationHistory, {role = "assistant", content = aiMessage})
        return true, aiMessage
    else
        local errorMsg = "Erro na conexão"
        if response and response.Body then
            pcall(function()
                local errData = HttpService:JSONDecode(response.Body)
                if errData.error and errData.error.message then
                    errorMsg = errData.error.message
                end
            end)
        end
        return false, "❌ " .. errorMsg
    end
end

--// ═══════════════════════════════════════════════════════════════════
--// LÓGICA DE ENVIO
--// ═══════════════════════════════════════════════════════════════════

local function ProcessMessage()
    if isProcessing then return end

    local text = InputBox.Text:match("^%s*(.-)%s*$") -- trim
    if text == "" then return end

    isProcessing = true
    InputBox.Text = ""

    -- Atualizar status
    StatusLabel.Text = "Pensando..."
    StatusLabel.TextColor3 = Colors.Warning
    StatusDot.BackgroundColor3 = Colors.Warning

    -- Animação do botão enviar
    Tween(SendButton, 0.2, {BackgroundColor3 = Colors.PrimaryDark})

    -- Mostrar mensagem do usuário
    CreateMessageBubble(text, true, false)

    -- Indicador de digitação
    local typingIndicator = CreateTypingIndicator()

    -- Enviar para API em thread separada
    task.spawn(function()
        local success, response = SendToAPI(text)

        -- Remover indicador
        if typingIndicator and typingIndicator.Parent then
            typingIndicator:Destroy()
            messageOrder = messageOrder - 1
        end

        -- Mostrar resposta
        if success then
            CreateMessageBubble(response, false, true)
            StatusLabel.Text = "Online • Pronta para ajudar"
            StatusLabel.TextColor3 = Colors.Success
            StatusDot.BackgroundColor3 = Colors.Success
        else
            CreateMessageBubble(response, false, false)
            StatusLabel.Text = "Erro • Tente novamente"
            StatusLabel.TextColor3 = Colors.Error
            StatusDot.BackgroundColor3 = Colors.Error

            task.delay(3, function()
                StatusLabel.Text = "Online • Pronta para ajudar"
                StatusLabel.TextColor3 = Colors.Success
                StatusDot.BackgroundColor3 = Colors.Success
            end)
        end

        Tween(SendButton, 0.2, {BackgroundColor3 = Colors.Primary})
        isProcessing = false
    end)
end

--// ═══════════════════════════════════════════════════════════════════
--// TOGGLE / ANIMAÇÕES DA JANELA
--// ═══════════════════════════════════════════════════════════════════

local isOpen = false

local function OpenChat()
    isOpen = true
    MainFrame.Visible = true
    MainFrame.Size = UDim2.new(0, 420, 0, 20)
    MainFrame.BackgroundTransparency = 1

    Tween(MainFrame, 0.5, {
        Size = UDim2.new(0, 420, 0, 580),
        BackgroundTransparency = 0
    }, Enum.EasingStyle.Back)

    Tween(ToggleButton, 0.3, {
        BackgroundColor3 = Colors.Error,
        Rotation = 180
    })

    ToggleIcon.Text = "✕"
end

local function CloseChat()
    isOpen = false

    Tween(MainFrame, 0.4, {
        Size = UDim2.new(0, 420, 0, 20),
        BackgroundTransparency = 1
    })

    Tween(ToggleButton, 0.3, {
        BackgroundColor3 = Colors.Primary,
        Rotation = 0
    })

    ToggleIcon.Text = "🤖"

    task.delay(0.4, function()
        if not isOpen then
            MainFrame.Visible = false
        end
    end)
end

local function ToggleChat()
    if isOpen then
        CloseChat()
    else
        OpenChat()
    end
end

--// ═══════════════════════════════════════════════════════════════════
--// CONEXÕES DE EVENTOS
--// ═══════════════════════════════════════════════════════════════════

-- Toggle
ToggleButton.MouseButton1Click:Connect(function()
    RippleEffect(ToggleButton)
    ToggleChat()
end)

ToggleButton.MouseEnter:Connect(function()
    Tween(ToggleButton, 0.2, {Size = UDim2.new(0, 62, 0, 62)})
end)

ToggleButton.MouseLeave:Connect(function()
    Tween(ToggleButton, 0.2, {Size = UDim2.new(0, 56, 0, 56)})
end)

-- Fechar
MinimizeButton.MouseButton1Click:Connect(function()
    RippleEffect(MinimizeButton)
    CloseChat()
end)

MinimizeButton.MouseEnter:Connect(function()
    Tween(MinimizeButton, 0.15, {BackgroundColor3 = Colors.Error})
    Tween(MinIcon, 0.15, {TextColor3 = Colors.TextPrimary})
end)

MinimizeButton.MouseLeave:Connect(function()
    Tween(MinimizeButton, 0.15, {BackgroundColor3 = Colors.SurfaceLight})
    Tween(MinIcon, 0.15, {TextColor3 = Colors.TextSecondary})
end)

-- Limpar
ClearButton.MouseButton1Click:Connect(function()
    RippleEffect(ClearButton)

    for _, child in ipairs(ChatArea:GetChildren()) do
        if child:IsA("Frame") then
            Tween(child, 0.2, {BackgroundTransparency = 1})
            task.delay(0.2, function()
                child:Destroy()
            end)
        end
    end

    messageOrder = 0
    ConversationHistory = {
        {role = "system", content = API_CONFIG.SystemPrompt}
    }

    task.delay(0.3, function()
        ShowWelcomeMessage()
    end)
end)

ClearButton.MouseEnter:Connect(function()
    Tween(ClearButton, 0.15, {BackgroundColor3 = Colors.SurfaceHover})
    Tween(ClearIcon, 0.15, {TextColor3 = Colors.Warning})
end)

ClearButton.MouseLeave:Connect(function()
    Tween(ClearButton, 0.15, {BackgroundColor3 = Colors.SurfaceLight})
    Tween(ClearIcon, 0.15, {TextColor3 = Colors.TextSecondary})
end)

-- Enviar
SendButton.MouseButton1Click:Connect(function()
    RippleEffect(SendButton)
    ProcessMessage()
end)

SendButton.MouseEnter:Connect(function()
    Tween(SendButton, 0.15, {BackgroundColor3 = Colors.PrimaryLight})
end)

SendButton.MouseLeave:Connect(function()
    Tween(SendButton, 0.15, {BackgroundColor3 = Colors.Primary})
end)

-- Enter para enviar
InputBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        ProcessMessage()
    end
    Tween(InputStroke, 0.2, {Color = Colors.Border})
end)

InputBox.Focused:Connect(function()
    Tween(InputStroke, 0.2, {Color = Colors.Primary})
end)

--// ═══════════════════════════════════════════════════════════════════
--// ARRASTAR JANELA
--// ═══════════════════════════════════════════════════════════════════

local dragging = false
local dragInput, dragStart, startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or
       input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or
       input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

--// ═══════════════════════════════════════════════════════════════════
--// ATALHO DE TECLADO
--// ═══════════════════════════════════════════════════════════════════

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightControl or input.KeyCode == Enum.KeyCode.F2 then
        ToggleChat()
    end
end)

--// ═══════════════════════════════════════════════════════════════════
--// INICIALIZAÇÃO
--// ═══════════════════════════════════════════════════════════════════

ShowWelcomeMessage()

-- Notificação de carregamento
local NotifFrame = Instance.new("Frame")
NotifFrame.Size = UDim2.new(0, 280, 0, 50)
NotifFrame.Position = UDim2.new(0.5, 0, 0, -60)
NotifFrame.AnchorPoint = Vector2.new(0.5, 0)
NotifFrame.BackgroundColor3 = Colors.Surface
NotifFrame.BorderSizePixel = 0
NotifFrame.ZIndex = 200
NotifFrame.Parent = ScreenGui

local NCorner = Instance.new("UICorner")
NCorner.CornerRadius = UDim.new(0, 12)
NCorner.Parent = NotifFrame

local NStroke = Instance.new("UIStroke")
NStroke.Color = Colors.Primary
NStroke.Thickness = 1.5
NStroke.Transparency = 0.4
NStroke.Parent = NotifFrame

local NLabel = Instance.new("TextLabel")
NLabel.Size = UDim2.new(1, -20, 1, 0)
NLabel.Position = UDim2.new(0, 10, 0, 0)
NLabel.BackgroundTransparency = 1
NLabel.Text = "🤖 NOVA AI carregada! | F2 para toggle"
NLabel.TextSize = 13
NLabel.Font = Enum.Font.GothamBold
NLabel.TextColor3 = Colors.TextPrimary
NLabel.ZIndex = 201
NLabel.Parent = NotifFrame

-- Animação da notificação
task.spawn(function()
    task.wait(0.3)
    Tween(NotifFrame, 0.5, {Position = UDim2.new(0.5, 0, 0, 15)}, Enum.EasingStyle.Back)
    task.wait(3)
    Tween(NotifFrame, 0.5, {Position = UDim2.new(0.5, 0, 0, -60)})
    task.wait(0.6)
    NotifFrame:Destroy()
end)

print("═══════════════════════════════════════")
print("  🤖 NOVA AI ChatBot v2.0 - Carregado!")
print("  📌 Clique no botão ou pressione F2")
print("═══════════════════════════════════════")
