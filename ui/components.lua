-- ui/components.lua
-- Responsabilidade: componentes de UI (Label, TextBox, Button, Toggle, Status, TextArea, CodeEditor)
-- Depende de: ToolsTheme, ToolsHelpers

local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")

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

-- Normaliza \r\n e \r para \n (evita "single line" quando mobile cola com \r)
local function normalizeEOL(t)
    if not t then return "" end
    if t:find("\r", 1, true) then
        return (t:gsub("\r\n", "\n"):gsub("\r", "\n"))
    end
    return t
end

-- ============================================================
--  TextArea: TextBox pasteavel pra entrada rapida.
--  "Editar" abre o CodeEditor completo (contador, scroll, etc).
--  Nao conta linhas nem tem scroll proprio — o page SF rola.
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

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -16, 1, -32)
    input.Position = UDim2.new(0, 8, 0, 4)
    input.BackgroundTransparency = 1
    input.BorderSizePixel = 0
    input.Text = ""
    input.PlaceholderText = placeholder
    input.PlaceholderColor3 = Theme.SubText
    input.Font = Theme.Font
    input.TextSize = 11
    input.TextColor3 = Theme.Text
    input.TextXAlignment = Enum.TextXAlignment.Left
    input.TextYAlignment = Enum.TextYAlignment.Top
    input.TextWrapped = true
    input.ClearTextOnFocus = false
    input.MultiLine = true
    input.Parent = container

    local normalizing = false
    input:GetPropertyChangedSignal("Text"):Connect(function()
        if normalizing then return end
        local t = input.Text or ""
        if not t:find("\r", 1, true) then
            container:SetAttribute("Content", t)
            return
        end
        normalizing = true
        local n = normalizeEOL(t)
        input.Text = n
        container:SetAttribute("Content", n)
        normalizing = false
    end)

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
                local n = normalizeEOL(v)
                input.Text = n
                container:SetAttribute("Content", n)
            else
                container[k] = v
            end
        end,
    })

    return proxy, container, editBtn
end

-- ============================================================
--  CodeEditor: overlay com gutter + scroll XY + Enter pula linha
--  Fix: normaliza \r -> \n e usa TextService:GetTextSize (deterministico)
-- ============================================================
function _G.ToolsComponents.CodeEditor(parent, initialText, onConfirm, onCancel)
    local overlay = Instance.new("Frame")
    overlay.Size = UDim2.new(1, 0, 1, 0)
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
    sf.AutomaticCanvasSize = Enum.AutomaticSize.None
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.ScrollBarThickness = 4
    sf.ScrollBarImageColor3 = Theme.Accent
    sf.ElasticBehavior = Enum.ElasticBehavior.Never
    sf.Active = true
    sf.ClipsDescendants = true
    sf.ZIndex = 51
    sf.Parent = editorArea

    local tb = Instance.new("TextBox")
    tb.Size = UDim2.new(0, 0, 0, 0)
    tb.Position = UDim2.new(0, 6, 0, 6)
    tb.BackgroundTransparency = 1
    tb.BorderSizePixel = 0
    tb.Text = normalizeEOL(initialText or "")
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
    tb.AutomaticSize = Enum.AutomaticSize.None
    tb.Active = true
    tb.ZIndex = 52
    tb.Parent = sf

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

    makeBtn("Cancelar", -196, Theme.Surface, function()
        if onCancel then onCancel() end
        overlay:Destroy()
    end)

    makeBtn("OK", -100, Theme.Accent, function()
        if onConfirm then onConfirm(tb.Text) end
        overlay:Destroy()
    end)

    closeBtn.MouseButton1Click:Connect(function()
        if onCancel then onCancel() end
        overlay:Destroy()
    end)

    -- FIX single-line: normaliza \r\n e \r -> \n
    local normalizing = false
    tb:GetPropertyChangedSignal("Text"):Connect(function()
        if normalizing then return end
        local t = tb.Text or ""
        if not t:find("\r", 1, true) then return end
        normalizing = true
        tb.Text = normalizeEOL(t)
        normalizing = false
    end)

    -- FIX sizing: usa TextService:GetTextSize (deterministico)
    local function updateSize()
        local text = tb.Text or ""
        local size = TextService:GetTextSize(text, tb.TextSize, tb.Font, Vector2.new(100000, 100000))
        local h = math.max(size.Y + 16, 20)
        local w = math.max(size.X + 24, sf.AbsoluteSize.X - 12)
        tb.Size = UDim2.new(0, w, 0, h)
        sf.CanvasSize = UDim2.new(0, w, 0, h)
    end

    local function scheduleSize()
        task.defer(updateSize)
    end

    updateSize()
    tb:GetPropertyChangedSignal("Text"):Connect(scheduleSize)
    sf:GetPropertyChangedSignal("AbsoluteSize"):Connect(scheduleSize)

    -- Counter (com normalizacao)
    local function updateLineNumbers()
        local text = normalizeEOL(tb.Text or "")
        local count = 1
        for _ in string.gmatch(text, "\n") do count = count + 1 end
        local lines = {}
        for i = 1, count do lines[i] = tostring(i) end
        lineNumbers.Text = table.concat(lines, "\n")
    end
    updateLineNumbers()
    tb:GetPropertyChangedSignal("Text"):Connect(function()
        task.defer(updateLineNumbers)
    end)

    -- Gutter sync
    sf:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
        lineNumbers.Position = UDim2.new(0, 0, 0, -sf.CanvasPosition.Y)
    end)

    -- Acha ScrollingFrame pai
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

    local function inputInBox(input, box)
        if not input or not input.Position then return false end
        local ap = box.AbsolutePosition
        local as = box.AbsoluteSize
        local p = input.Position
        return p.X >= ap.X and p.X <= ap.X + as.X
           and p.Y >= ap.Y and p.Y <= ap.Y + as.Y
    end

    local connBegin = UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.UserInputType ~= Enum.UserInputType.Touch
           and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        if inputInBox(input, overlay) and pageSF then
            pageSF.ScrollingEnabled = false
        end
        if inputInBox(input, tb) then
            task.defer(function()
                if overlay.Parent then tb:CaptureFocus() end
            end)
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

    -- Fallback Enter (mobile fecha foco com Enter em vez de inserir \n)
    local handlingEnter = false
    tb.FocusLost:Connect(function(enterPressed)
        if enterPressed and not handlingEnter then
            handlingEnter = true
            tb.Text = (tb.Text or "") .. "\n"
            task.defer(function()
                if overlay.Parent then tb:CaptureFocus() end
                handlingEnter = false
            end)
        end
    end)

    return overlay, tb
end
