-- ui/components.lua
-- Responsabilidade: componentes de UI (Label, TextBox, Button, Toggle, Status, TextArea, CodeEditor)
-- Depende de: ToolsTheme, ToolsHelpers

local UserInputService = game:GetService("UserInputService")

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

-- ============================================================
--  TextArea: preview + botao "Editar" separado.
--  Clicar no preview NAO abre o editor; so o botao "Editar".
-- ============================================================
function _G.ToolsComponents.TextArea(parent, placeholder, order, height, onEdit)
    height = height or 120

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, height)
    container.BackgroundColor3 = Theme.Surface
    container.BorderSizePixel = 0
    container.LayoutOrder = order
    container.Parent = parent
    Corner(container, 6)
    Stroke(container, Theme.Stroke, 1)

    local preview = Instance.new("TextLabel")
    preview.Size = UDim2.new(1, -16, 1, -28)
    preview.Position = UDim2.new(0, 8, 0, 6)
    preview.BackgroundTransparency = 1
    preview.Text = placeholder
    preview.Font = Theme.Font
    preview.TextSize = 11
    preview.TextColor3 = Theme.SubText
    preview.TextXAlignment = Enum.TextXAlignment.Left
    preview.TextYAlignment = Enum.TextYAlignment.Top
    preview.TextWrapped = true
    preview.TextTruncate = Enum.TextTruncate.AtEnd
    preview.Parent = container

    local editBtn = Instance.new("TextButton")
    editBtn.Size = UDim2.new(0, 80, 0, 22)
    editBtn.Position = UDim2.new(1, -86, 1, -28)
    editBtn.BackgroundColor3 = Theme.Accent
    editBtn.Text = "Editar"
    editBtn.Font = Theme.FontBold
    editBtn.TextSize = 10
    editBtn.TextColor3 = Theme.Text
    editBtn.BorderSizePixel = 0
    editBtn.AutoButtonColor = false
    editBtn.Parent = container
    Corner(editBtn, 4)
    Stroke(editBtn, Theme.Stroke, 1)

    editBtn.MouseButton1Click:Connect(function()
        if onEdit then onEdit() end
    end)

    local proxy = {}
    setmetatable(proxy, {
        __index = function(_, k)
            if k == "Text" then
                return container:GetAttribute("Content") or ""
            end
            return container[k]
        end,
        __newindex = function(_, k, v)
            if k == "Text" then
                container:SetAttribute("Content", v)
                if v and v ~= "" then
                    preview.Text = v
                    preview.TextColor3 = Theme.Text
                else
                    preview.Text = placeholder
                    preview.TextColor3 = Theme.SubText
                end
            else
                container[k] = v
            end
        end,
    })

    return proxy, container, editBtn
end

-- ============================================================
--  CodeEditor: overlay com gutter + scroll XY + Enter pula linha
-- ============================================================
function _G.ToolsComponents.CodeEditor(parent, initialText, onConfirm, onCancel)
    local overlay = Instance.new("Frame")
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.Position = UDim2.new(0, 0, 0, 0)
    overlay.BackgroundColor3 = Theme.Background
    overlay.BorderSizePixel = 0
    overlay.ZIndex = 50
    overlay.Parent = parent
    Corner(overlay, 8)
    Stroke(overlay, Theme.Stroke, 1)

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 34)
    header.BackgroundColor3 = Theme.Sidebar
    header.BorderSizePixel = 0
    header.ZIndex = 51
    header.Parent = overlay

    local hgrad = Instance.new("UIGradient")
    hgrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(88, 74, 210)),
        ColorSequenceKeypoint.new(1, Theme.Accent),
    })
    hgrad.Parent = header

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -50, 1, 0)
    title.Position = UDim2.new(0, 12, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "EDITOR"
    title.Font = Theme.FontBold
    title.TextSize = 11
    title.TextColor3 = Theme.Text
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 52
    title.Parent = header

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 24, 0, 24)
    closeBtn.Position = UDim2.new(1, -30, 0, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.BackgroundTransparency = 0.88
    closeBtn.Text = "×"
    closeBtn.Font = Theme.FontBold
    closeBtn.TextSize = 14
    closeBtn.TextColor3 = Theme.Text
    closeBtn.BorderSizePixel = 0
    closeBtn.ZIndex = 52
    closeBtn.Parent = header
    Corner(closeBtn, 6)

    local editorArea = Instance.new("Frame")
    editorArea.Size = UDim2.new(1, -16, 1, -80)
    editorArea.Position = UDim2.new(0, 8, 0, 42)
    editorArea.BackgroundColor3 = Theme.Surface
    editorArea.BorderSizePixel = 0
    editorArea.ZIndex = 51
    editorArea.Parent = overlay
    Corner(editorArea, 6)
    Stroke(editorArea, Theme.Stroke, 1)

    local gutter = Instance.new("Frame")
    gutter.Size = UDim2.new(0, 36, 1, 0)
    gutter.Position = UDim2.new(0, 0, 0, 0)
    gutter.BackgroundColor3 = Theme.Sidebar
    gutter.BorderSizePixel = 0
    gutter.ZIndex = 52
    gutter.Parent = editorArea
    Corner(gutter, 6)

    local gutterClip = Instance.new("Frame")
    gutterClip.Size = UDim2.new(1, 0, 1, 0)
    gutterClip.BackgroundTransparency = 1
    gutterClip.ClipsDescendants = true
    gutterClip.ZIndex = 53
    gutterClip.Parent = gutter

    local lineNumbers = Instance.new("TextLabel")
    lineNumbers.Size = UDim2.new(1, 0, 0, 0)
    lineNumbers.Position = UDim2.new(0, 0, 0, 0)
    lineNumbers.BackgroundTransparency = 1
    lineNumbers.Text = "1"
    lineNumbers.Font = Theme.Font
    lineNumbers.TextSize = 11
    lineNumbers.TextColor3 = Theme.SubText
    lineNumbers.TextXAlignment = Enum.TextXAlignment.Right
    lineNumbers.TextYAlignment = Enum.TextYAlignment.Top
    lineNumbers.AutomaticSize = Enum.AutomaticSize.Y
    lineNumbers.ZIndex = 54
    lineNumbers.Parent = gutterClip

    local gutterPad = Instance.new("UIPadding")
    gutterPad.PaddingRight = UDim.new(0, 8)
    gutterPad.PaddingTop = UDim.new(0, 6)
    gutterPad.Parent = lineNumbers

    local sf = Instance.new("ScrollingFrame")
    sf.Size = UDim2.new(1, -36, 1, 0)
    sf.Position = UDim2.new(0, 36, 0, 0)
    sf.BackgroundTransparency = 1
    sf.BorderSizePixel = 0
    sf.ScrollingDirection = Enum.ScrollingDirection.XY
    sf.AutomaticCanvasSize = Enum.AutomaticSize.XY
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.ScrollBarThickness = 4
    sf.ScrollBarImageColor3 = Theme.Accent
    sf.ElasticBehavior = Enum.ElasticBehavior.Never
    sf.Active = false
    sf.ClipsDescendants = true
    sf.ZIndex = 51
    sf.Parent = editorArea

    local tb = Instance.new("TextBox")
    tb.Size = UDim2.new(1, -12, 0, 0)
    tb.Position = UDim2.new(0, 6, 0, 0)
    tb.BackgroundTransparency = 1
    tb.BorderSizePixel = 0
    tb.Text = initialText or ""
    tb.PlaceholderText = "-- escreva aqui --"
    tb.PlaceholderColor3 = Theme.SubText
    tb.Font = Theme.Font
    tb.TextSize = 11
    tb.TextColor3 = Theme.Text
    tb.TextXAlignment = Enum.TextXAlignment.Left
    tb.TextYAlignment = Enum.TextYAlignment.Top
    tb.ClearTextOnFocus = false
    tb.MultiLine = true
    tb.TextWrapped = false
    tb.AutomaticSize = Enum.AutomaticSize.XY
    tb.Active = true
    tb.ZIndex = 52
    tb.Parent = sf

    local tbPad = Instance.new("UIPadding")
    tbPad.PaddingLeft = UDim.new(0, 6)
    tbPad.PaddingRight = UDim.new(0, 6)
    tbPad.PaddingTop = UDim.new(0, 6)
    tbPad.PaddingBottom = UDim.new(0, 6)
    tbPad.Parent = tb

    local footer = Instance.new("Frame")
    footer.Size = UDim2.new(1, -16, 0, 30)
    footer.Position = UDim2.new(0, 8, 1, -36)
    footer.BackgroundTransparency = 1
    footer.ZIndex = 51
    footer.Parent = overlay

    local function makeBtn(text, xPos, color, cb)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 90, 1, 0)
        b.Position = UDim2.new(1, xPos, 0, 0)
        b.BackgroundColor3 = color
        b.Text = text
        b.Font = Theme.FontBold
        b.TextSize = 11
        b.TextColor3 = Theme.Text
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.ZIndex = 52
        b.Parent = footer
        Corner(b, 6)
        Stroke(b, Theme.Stroke, 1)
        b.MouseButton1Click:Connect(function()
            local ok, err = pcall(cb)
            if not ok then print("[KarsTools] erro:", err) end
        end)
        return b
    end

    local btnCancel = makeBtn("Cancelar", -196, Theme.Surface, function()
        if onCancel then onCancel() end
        overlay:Destroy()
    end)

    local btnOk = makeBtn("OK", -100, Theme.Accent, function()
        if onConfirm then onConfirm(tb.Text) end
        overlay:Destroy()
    end)

    closeBtn.MouseButton1Click:Connect(function()
        if onCancel then onCancel() end
        overlay:Destroy()
    end)

    -- Contador de linhas
    local function updateLineNumbers()
        local text = tb.Text or ""
        local count = 1
        for _ in string.gmatch(text, "\n") do count = count + 1 end
        local lines = {}
        for i = 1, count do lines[i] = tostring(i) end
        lineNumbers.Text = table.concat(lines, "\n")
    end
    updateLineNumbers()
    tb:GetPropertyChangedSignal("Text"):Connect(updateLineNumbers)

    -- Sincroniza gutter com scroll vertical
    sf:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
        local cy = sf.CanvasPosition.Y
        lineNumbers.Position = UDim2.new(0, 0, 0, -cy)
    end)

    -- FIX ENTER: em mobile o Enter fecha o foco em vez de inserir \n.
    -- FocusLost(enterPressed) -> se enterPressed, re-foca e insere \n no fim.
    local handlingEnter = false
    tb.FocusLost:Connect(function(enterPressed)
        if enterPressed and not handlingEnter then
            handlingEnter = true
            tb.Text = (tb.Text or "") .. "\n"
            task.defer(function()
                if overlay.Parent then
                    tb:CaptureFocus()
                end
                handlingEnter = false
            end)
        end
    end)

    -- Bloqueia scroll do ScrollingFrame da pagina enquanto dedo esta dentro
    local pageSF = nil
    do
        local p = parent
        while p do
            if p:IsA("ScrollingFrame") then
                pageSF = p
                break
            end
            p = p.Parent
        end
    end

    local function inputInsideEditor(input)
        if not input or not input.Position then return false end
        local absPos = overlay.AbsolutePosition
        local absSize = overlay.AbsoluteSize
        local p = input.Position
        return p.X >= absPos.X and p.X <= absPos.X + absSize.X
           and p.Y >= absPos.Y and p.Y <= absPos.Y + absSize.Y
    end

    local connBegin = UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.UserInputType ~= Enum.UserInputType.Touch
           and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        if inputInsideEditor(input) and pageSF then
            pageSF.ScrollingEnabled = false
        end
    end)

    local connEnd = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch
           and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        if pageSF and pageSF.ScrollingEnabled == false then
            pageSF.ScrollingEnabled = true
        end
    end)

    overlay.Destroying:Connect(function()
        if connBegin then connBegin:Disconnect() end
        if connEnd then connEnd:Disconnect() end
        if pageSF then pageSF.ScrollingEnabled = true end
    end)

    return overlay, tb
end
