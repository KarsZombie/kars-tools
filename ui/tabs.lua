-- ui/tabs.lua
-- Responsabilidade: criar abas e alternar entre elas
-- Depende de: ToolsTheme, ToolsHelpers, ScreenGui

local Theme = _G.ToolsTheme
local Tween = _G.ToolsTween
local Corner = _G.ToolsCorner

_G.ToolsTabs = { list = {} }

function _G.ToolsTabs.Create(sidebar, content, name)
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -16, 1, -16)
    page.Position = UDim2.new(0, 8, 0, 8)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Theme.Accent
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.Parent = content

    local pl = Instance.new("UIListLayout")
    pl.Padding = UDim.new(0, 8)
    pl.SortOrder = Enum.SortOrder.LayoutOrder
    pl.Parent = page

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Theme.Sidebar
    btn.Text = name
    btn.Font = Theme.Font
    btn.TextSize = 11
    btn.TextColor3 = Theme.SubText
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.LayoutOrder = #_G.ToolsTabs.list + 1
    btn.Parent = sidebar
    Corner(btn, 6)

    local ind = Instance.new("Frame")
    ind.Size = UDim2.new(0, 3, 0, 16)
    ind.Position = UDim2.new(0, 0, 0.5, -8)
    ind.BackgroundColor3 = Theme.Accent
    ind.BorderSizePixel = 0
    ind.Visible = false
    ind.Parent = btn
    Corner(ind, 2)

    local tab = { button = btn, page = page, indicator = ind, name = name }
    _G.ToolsTabs.list[#_G.ToolsTabs.list + 1] = tab

    btn.MouseButton1Click:Connect(function()
        for _, t in ipairs(_G.ToolsTabs.list) do
            if t.page then
                t.page.Visible = false
                t.indicator.Visible = false
                Tween(t.button, 0.14, { BackgroundColor3 = Theme.Sidebar, TextColor3 = Theme.SubText })
            end
        end
        page.Visible = true
        ind.Visible = true
        Tween(btn, 0.14, { BackgroundColor3 = Theme.Surface, TextColor3 = Theme.Text })
    end)

    if #_G.ToolsTabs.list == 1 then
        page.Visible = true
        ind.Visible = true
        btn.BackgroundColor3 = Theme.Surface
        btn.TextColor3 = Theme.Text
    end

    return page, tab
end

function _G.ToolsTabs.Remove(tab)
    if not tab then return end
    for i, t in ipairs(_G.ToolsTabs.list) do
        if t == tab then
            if t.button then t.button:Destroy() end
            if t.page then t.page:Destroy() end
            table.remove(_G.ToolsTabs.list, i)
            break
        end
    end
end
