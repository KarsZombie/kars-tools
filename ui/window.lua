-- ui/window.lua
-- Responsabilidade: janela principal, drag, sidebar, content
-- Depende de: ToolsTheme, ToolsHelpers

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local Theme = _G.ToolsTheme
local Tween = _G.ToolsTween
local Corner = _G.ToolsCorner
local Stroke = _G.ToolsStroke

local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KarsToolsUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
local ok = pcall(function() ScreenGui.Parent = parentGui end)
if not ok then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
_G.ToolsScreenGui = ScreenGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 460, 0, 360)
Main.Position = UDim2.new(0.5, -230, 0.5, -180)
Main.BackgroundColor3 = Theme.Background
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = ScreenGui
Corner(Main, 12)
Stroke(Main, Theme.Stroke, 1)

local Grad = Instance.new("UIGradient")
Grad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 32)),
    ColorSequenceKeypoint.new(1, Theme.Background),
})
Grad.Rotation = 45
Grad.Parent = Main

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 36)
TopBar.BackgroundColor3 = Theme.Sidebar
TopBar.BorderSizePixel = 0
TopBar.Parent = Main

local TG = Instance.new("UIGradient")
TG.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(88, 74, 210)),
    ColorSequenceKeypoint.new(1, Theme.Accent),
})
TG.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -80, 1, 0)
Title.Position = UDim2.new(0, 14, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "KARS TOOLS"
Title.Font = Theme.FontBold
Title.TextSize = 13
Title.TextColor3 = Theme.Text
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -32, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.BackgroundTransparency = 0.88
CloseBtn.Text = "×"
CloseBtn.Font = Theme.FontBold
CloseBtn.TextSize = 14
CloseBtn.TextColor3 = Theme.Text
CloseBtn.BorderSizePixel = 0
CloseBtn.Parent = TopBar
Corner(CloseBtn, 6)
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 96, 1, -36)
Sidebar.Position = UDim2.new(0, 0, 0, 36)
Sidebar.BackgroundColor3 = Theme.Sidebar
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local SL = Instance.new("UIListLayout")
SL.Padding = UDim.new(0, 6)
SL.SortOrder = Enum.SortOrder.LayoutOrder
SL.Parent = Sidebar

local SP = Instance.new("UIPadding")
SP.PaddingTop = UDim.new(0, 10)
SP.PaddingLeft = UDim.new(0, 8)
SP.PaddingRight = UDim.new(0, 8)
SP.Parent = Sidebar

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -96, 1, -36)
Content.Position = UDim2.new(0, 96, 0, 36)
Content.BackgroundTransparency = 1
Content.Parent = Main

_G.ToolsWindow = {
    ScreenGui = ScreenGui,
    Main = Main,
    TopBar = TopBar,
    Sidebar = Sidebar,
    Content = Content,
}

do
    local dragging, dragInput, dragStart, startPos
    local function updateDrag(i)
        local d = i.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
    TopBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; startPos = Main.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    TopBar.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            dragInput = i
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if i == dragInput and dragging then updateDrag(i) end
    end)
end
