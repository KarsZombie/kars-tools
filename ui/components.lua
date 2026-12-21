-- ui/components.lua
-- Responsabilidade: componentes de UI (Label, TextBox, Button, Toggle, Status, TextArea)
-- Depende de: ToolsTheme, ToolsHelpers

local Theme = _G.ToolsTheme
local Tween = _G.ToolsTween
local Corner = _G.ToolsCorner
local Stroke = _G.ToolsStroke

_G.ToolsComponents = {}

function _G.ToolsComponents.Label(parent, text, order)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 16)
    l.BackgroundTransparency = 1
    l.Text = text
    l.Font = Theme.Font
    l.TextSize = 10
    l.TextColor3 = Theme.SubText
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.LayoutOrder = order
    l.Parent = parent
    return l
end

function _G.ToolsComponents.TextBox(parent, placeholder, order, height)
    local b = Instance.new("TextBox")
    b.Size = UDim2.new(1, 0, 0, height or 30)
    b.BackgroundColor3 = Theme.Surface
    b.BorderSizePixel = 0
    b.Text = ""
    b.PlaceholderText = placeholder
    b.PlaceholderColor3 = Theme.SubText
    b.Font = Theme.Font
    b.TextSize = 11
    b.TextColor3 = Theme.Text
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.ClearTextOnFocus = false
    b.LayoutOrder = order
    b.Parent = parent
    Corner(b, 6)
    Stroke(b, Theme.Stroke, 1)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = b

    b.Focused:Connect(function()
        Tween(b, 0.14, { BackgroundColor3 = Theme.SurfaceHover })
    end)
    b.FocusLost:Connect(function()
        Tween(b, 0.14, { BackgroundColor3 = Theme.Surface })
    end)

    return b
end

function _G.ToolsComponents.Button(parent, text, order, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 32)
    b.BackgroundColor3 = Theme.Surface
    b.Text = text
    b.Font = Theme.FontBold
    b.TextSize = 11
    b.TextColor3 = Theme.Text
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.LayoutOrder = order
    b.Parent = parent
    Corner(b, 6)
    Stroke(b, Theme.Stroke, 1)

    b.MouseEnter:Connect(function() Tween(b, 0.14, { BackgroundColor3 = Theme.SurfaceHover }) end)
    b.MouseLeave:Connect(function() Tween(b, 0.14, { BackgroundColor3 = Theme.Surface }) end)
    b.MouseButton1Down:Connect(function() Tween(b, 0.07, { BackgroundColor3 = Theme.AccentDark }) end)
    b.MouseButton1Up:Connect(function() Tween(b, 0.1, { BackgroundColor3 = Theme.SurfaceHover }) end)
    b.MouseButton1Click:Connect(function()
        local ok, err = pcall(callback)
        if not ok then print("[KarsTools] erro:", err) end
    end)
    return b
end

function _G.ToolsComponents.Toggle(parent, text, order, initial, callback)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(1, 0, 0, 32)
    c.BackgroundColor3 = Theme.Surface
    c.BorderSizePixel = 0
    c.LayoutOrder = order
    c.Parent = parent
    Corner(c, 6)
    Stroke(c, Theme.Stroke, 1)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -70, 1, 0)
    l.Position = UDim2.new(0, 12, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.Font = Theme.Font
    l.TextSize = 11
    l.TextColor3 = Theme.Text
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = c

    local tr = Instance.new("Frame")
    tr.Size = UDim2.new(0, 36, 0, 18)
    tr.Position = UDim2.new(1, -46, 0.5, -9)
    tr.BackgroundColor3 = Color3.fromRGB(40, 60, 70)
    tr.BorderSizePixel = 0
    tr.Parent = c
    Corner(tr, 9)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 14, 0, 14)
    dot.Position = UDim2.new(0, 2, 0.5, -7)
    dot.BackgroundColor3 = Color3.fromRGB(180, 200, 210)
    dot.BorderSizePixel = 0
    dot.Parent = tr
    Corner(dot, 7)

    local state = initial == true

    local function render()
        Tween(tr, 0.18, { BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(40, 60, 70) })
        Tween(dot, 0.18, {
            Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
            BackgroundColor3 = state and Color3.new(1, 1, 1) or Color3.fromRGB(180, 200, 210),
        })
    end
    render()

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 1, 0)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.ZIndex = 10
    hit.Parent = c
    hit.MouseButton1Click:Connect(function()
        state = not state
        render()
        if callback then pcall(callback, state) end
    end)

    return c, function() return state end
end

function _G.ToolsComponents.Status(parent, order)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 20)
    l.BackgroundTransparency = 1
    l.Text = "Pronto."
    l.Font = Theme.Font
    l.TextSize = 10
    l.TextColor3 = Theme.SubText
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.LayoutOrder = order
    l.Parent = parent
    return function(text, isError)
        l.Text = text
        l.TextColor3 = isError and Theme.Danger or Theme.SubText
    end
end

-- TextArea: ScrollingFrame com TextBox multi-line dentro.
-- O scroll interno funciona por prioridade natural de input (o SF interno
-- esta por cima do SF da pagina, entao captura o arrasto primeiro).
-- Nao usa blockParentScroll / MouseEnter (nao funcionam em touch e causavam freeze).
function _G.ToolsComponents.TextArea(parent, placeholder, order, height)
    height = height or 120

    -- ScrollingFrame externo (scroll interno proprio)
    local sf = Instance.new("ScrollingFrame")
    sf.Size = UDim2.new(1, 0, 0, height)
    sf.BackgroundColor3 = Theme.Surface
    sf.BorderSizePixel = 0
    sf.LayoutOrder = order
    sf.Parent = parent
    sf.ScrollBarThickness = 4
    sf.ScrollBarImageColor3 = Theme.Accent
    sf.ScrollingDirection = Enum.ScrollingDirection.Y
    sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.ElasticBehavior = Enum.ElasticBehavior.Never
    sf.Active = true
    Corner(sf, 6)
    Stroke(sf, Theme.Stroke, 1)

    -- TextBox interno (multi-line, cresce com o texto)
    local tb = Instance.new("TextBox")
    tb.Size = UDim2.new(1, 0, 0, 0)
    tb.Position = UDim2.new(0, 0, 0, 0)
    tb.BackgroundTransparency = 1
    tb.BorderSizePixel = 0
    tb.Text = ""
    tb.PlaceholderText = placeholder
    tb.PlaceholderColor3 = Theme.SubText
    tb.Font = Theme.Font
    tb.TextSize = 11
    tb.TextColor3 = Theme.Text
    tb.TextXAlignment = Enum.TextXAlignment.Left
    tb.TextYAlignment = Enum.TextYAlignment.Top
    tb.ClearTextOnFocus = false
    tb.MultiLine = true
    tb.TextWrapped = true
    tb.AutomaticSize = Enum.AutomaticSize.Y
    tb.Parent = sf

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 6)
    pad.Parent = tb

    tb.Focused:Connect(function()
        Tween(sf, 0.14, { BackgroundColor3 = Theme.SurfaceHover })
    end)
    tb.FocusLost:Connect(function()
        Tween(sf, 0.14, { BackgroundColor3 = Theme.Surface })
    end)

    return tb
end
