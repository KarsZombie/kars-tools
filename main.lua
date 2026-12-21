-- main.lua
-- Responsabilidade: monta as abas Token e Gists, liga tudo
-- Depende de: todos os módulos acima

local Theme = _G.ToolsTheme
local C = _G.ToolsComponents
local Tabs = _G.ToolsTabs
local Window = _G.ToolsWindow
local Gist = _G.GistAPI
local Config = _G.ToolsConfig

local Sidebar = Window.Sidebar
local Content = Window.Content

local gistsTab = nil

local function buildGistsTab()
    if gistsTab then return end
    local page, tab = Tabs.Create(Sidebar, Content, "Gists")
    gistsTab = tab

    local oG = 0
    local function nG() oG = oG + 1; return oG end

    C.Label(page, "Nome do arquivo", nG())
    local nameBox = C.TextBox(page, "script.lua", nG(), 30)

    C.Label(page, "Descrição", nG())
    local descBox = C.TextBox(page, "opcional", nG(), 30)

    C.Label(page, "Conteúdo", nG())

    -- Fonte da verdade: contentText (sincronizado com TextArea e CodeEditor)
    local contentText = ""

    -- TextArea: TextBox pasteavel + botao Editar
    local contentBox, contentContainer, editBtn
    contentBox, contentContainer, editBtn = C.TextArea(page, "cole o conteudo aqui ou clique em Editar...", nG(), 120, function()
        -- Abre o editor: esconde o TextArea pra nao parecer "dois textboxes"
        contentContainer.Visible = false
        editBtn.Visible = false

        C.CodeEditor(page, contentText, function(newText)
            contentText = newText or ""
            contentBox.Text = contentText
            contentContainer.Visible = true
            editBtn.Visible = true
        end, function()
            -- Cancelar: restaura visibilidade sem mudar o texto
            contentContainer.Visible = true
            editBtn.Visible = true
        end)
    end)

    -- Sincroniza contentText quando o usuario digita/cola direto no TextArea
    contentContainer:GetAttributeChangedSignal("Content"):Connect(function()
        contentText = contentBox.Text
    end)

    local toggleBox, getSecreto
    toggleBox, getSecreto = C.Toggle(page, "Secreto", nG(), true, function(state)
        local lbl = toggleBox:FindFirstChildWhichIsA("TextLabel")
        if lbl then lbl.Text = state and "Secreto" or "Público" end
    end)

    local gistStatus = C.Status(page, nG())

    C.Button(page, "Criar Gist", nG(), function()
        local tk = Config.Load().token
        if not tk then gistStatus("Token não configurado.", true); return end
        if not nameBox.Text or nameBox.Text == "" then gistStatus("Nome vazio.", true); return end
        -- Le do contentText (sincronizado); se vazio, tenta do contentBox direto
        local finalContent = contentText
        if (not finalContent or finalContent == "") and contentBox and contentBox.Text then
            finalContent = contentBox.Text
        end
        if not finalContent or finalContent == "" then gistStatus("Conteúdo vazio.", true); return end
        gistStatus("Criando...", false)
        task.spawn(function()
            local isPublic = not getSecreto()
            local data, err = Gist.Create(tk, nameBox.Text, finalContent, descBox.Text, isPublic)
            if data and data.html_url then
                gistStatus("Criado: " .. tostring(data.html_url), false)
            else
                gistStatus("Erro: " .. tostring(err), true)
            end
        end)
    end)
end

local function removeGistsTab()
    if gistsTab then
        Tabs.Remove(gistsTab)
        gistsTab = nil
    end
end

local TabToken = Tabs.Create(Sidebar, Content, "Token")
local oT = 0
local function nT() oT = oT + 1; return oT end

C.Label(TabToken, "Token do GitHub (escopo gist)", nT())

local tokenField = Instance.new("Frame")
tokenField.Size = UDim2.new(1, 0, 0, 32)
tokenField.BackgroundTransparency = 1
tokenField.LayoutOrder = nT()
tokenField.Parent = TabToken

local tokenBox = C.TextBox(tokenField, "ghp_...", 0, 32)
tokenBox.Size = UDim2.new(1, -168, 0, 32)

local tokenSaved = Instance.new("Frame")
tokenSaved.Size = UDim2.new(1, 0, 0, 32)
tokenSaved.BackgroundTransparency = 1
tokenSaved.LayoutOrder = nT()
tokenSaved.Visible = false
tokenSaved.Parent = TabToken

local savedLabel = C.Label(tokenSaved, "Token salvo ✓", 0)
savedLabel.Size = UDim2.new(1, -110, 0, 32)
savedLabel.Position = UDim2.new(0, 0, 0, 0)

local tokenStatus = C.Status(TabToken, nT())

local function showTokenField()
    tokenField.Visible = true
    tokenSaved.Visible = false
end
local function hideTokenField()
    tokenField.Visible = false
    tokenSaved.Visible = true
end

local changeBtn = C.Button(tokenSaved, "Trocar token", 1, function()
    Config.Save({})
    removeGistsTab()
    tokenStatus("Token removido. Digite o novo token.", false)
    showTokenField()
    tokenBox.Text = ""
    tokenBox:CaptureFocus()
end)
changeBtn.Size = UDim2.new(0, 100, 0, 32)
changeBtn.Position = UDim2.new(1, -100, 0, 0)

local function saveTokenFlow()
    local tk = tokenBox.Text
    if not tk or #tk < 10 then
        tokenStatus("Token curto. Precisa começar com ghp_ e ter ~40 caracteres.", true)
        tokenBox.Text = ""
        showTokenField()
        return
    end
    tokenStatus("Verificando...", false)
    task.spawn(function()
        local ok, info = Gist.CheckToken(tk)
        if ok then
            local cur = Config.Load()
            cur.token = tk
            Config.Save(cur)
            tokenStatus("Token válido: " .. tostring(info), false)
            hideTokenField()
            buildGistsTab()
        else
            tokenStatus("Inválido: " .. tostring(info), true)
            tokenBox.Text = ""
            showTokenField()
            removeGistsTab()
        end
    end)
end

local verBtn = C.Button(tokenField, "Verificar", 2, saveTokenFlow)
verBtn.Size = UDim2.new(0, 76, 0, 32)
verBtn.Position = UDim2.new(1, -160, 0, 0)

tokenBox.FocusLost:Connect(function()
    saveTokenFlow()
end)

local cur = Config.Load()
if cur.token then
    hideTokenField()
    buildGistsTab()
    tokenStatus("Verificando token salvo...", false)
    task.spawn(function()
        local ok, info = Gist.CheckToken(cur.token)
        if ok then
            tokenStatus("Token válido: " .. tostring(info), false)
        else
            tokenStatus("Token salvo inválido: " .. tostring(info), true)
            showTokenField()
            removeGistsTab()
        end
    end)
end

print("[KarsTools] GUI carregada. Token salvo:", cur.token and "sim" or "não")
