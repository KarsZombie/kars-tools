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

local gistsTab = nil  -- referência da aba Gists (criada só depois do token válido)

-- ============================================================
--  ABA GISTS (criada sob demanda)
-- ============================================================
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
    local contentBox = C.TextBox(page, "cole aqui...", nG(), 120)
    contentBox.TextWrapped = true
    contentBox.TextYAlignment = Enum.TextYAlignment.Top

    local _, getPublic = C.Toggle(page, "Público", nG(), false)

    local gistStatus = C.Status(page, nG())

    C.Button(page, "Criar Gist", nG(), function()
        local tk = Config.Load().token
        if not tk then gistStatus("Token não configurado.", true); return end
        if not nameBox.Text or nameBox.Text == "" then gistStatus("Nome vazio.", true); return end
        if not contentBox.Text or contentBox.Text == "" then gistStatus("Conteúdo vazio.", true); return end
        gistStatus("Criando...", false)
        local data, err = Gist.Create(tk, nameBox.Text, contentBox.Text, descBox.Text, getPublic())
        if data and data.html_url then
            gistStatus("Criado: " .. tostring(data.html_url), false)
        else
            gistStatus("Erro: " .. tostring(err), true)
        end
    end)

    C.Label(page, "ID do gist", nG())
    local idBox = C.TextBox(page, "cole o ID", nG(), 30)

    C.Button(page, "Editar (ID + nome + conteúdo)", nG(), function()
        local tk = Config.Load().token
        if not tk then gistStatus("Token não configurado.", true); return end
        if not idBox.Text or idBox.Text == "" then gistStatus("ID vazio.", true); return end
        if not nameBox.Text or nameBox.Text == "" then gistStatus("Nome vazio.", true); return end
        if not contentBox.Text or contentBox.Text == "" then gistStatus("Conteúdo vazio.", true); return end
        gistStatus("Editando...", false)
        local data, err = Gist.Edit(tk, idBox.Text, nameBox.Text, contentBox.Text, descBox.Text)
        if data and data.html_url then
            gistStatus("Editado: " .. tostring(data.html_url), false)
        else
            gistStatus("Erro: " .. tostring(err), true)
        end
    end)

    C.Button(page, "Listar (últimos 20)", nG(), function()
        local tk = Config.Load().token
        if not tk then gistStatus("Token não configurado.", true); return end
        gistStatus("Listando...", false)
        local data, err = Gist.List(tk)
        if type(data) == "table" then
            local lines = {}
            for i, g in ipairs(data) do
                lines[#lines + 1] = string.format("%d) %s | %s", i, tostring(g.id), tostring(g.description or "-"))
                if i >= 8 then break end
            end
            gistStatus(#lines > 0 and table.concat(lines, "  //  ") or "Nenhum gist.", false)
        else
            gistStatus("Erro: " .. tostring(err), true)
        end
    end)

    C.Button(page, "Deletar (ID)", nG(), function()
        local tk = Config.Load().token
        if not tk then gistStatus("Token não configurado.", true); return end
        if not idBox.Text or idBox.Text == "" then gistStatus("ID vazio.", true); return end
        gistStatus("Deletando...", false)
        local data, err, code = Gist.Delete(tk, idBox.Text)
        if code == 204 then
            gistStatus("Deletado.", false)
        else
            gistStatus("Erro: " .. tostring(err or ("HTTP " .. tostring(code))), true)
        end
    end)
end

-- ============================================================
--  ABA TOKEN
-- ============================================================
local TabToken = Tabs.Create(Sidebar, Content, "Token")
local oT = 0
local function nT() oT = oT + 1; return oT end

C.Label(TabToken, "Token do GitHub (escopo gist)", nT())

-- Container do campo (some quando token válido)
local tokenField = Instance.new("Frame")
tokenField.Size = UDim2.new(1, 0, 0, 32)
tokenField.BackgroundTransparency = 1
tokenField.LayoutOrder = nT()
tokenField.Parent = TabToken

local tokenBox = C.TextBox(tokenField, "ghp_...", 0, 32)
tokenBox.Size = UDim2.new(1, -168, 0, 32)

-- Container do estado "token salvo" (aparece quando o campo está escondido)
local tokenSaved = Instance.new("Frame")
tokenSaved.Size = UDim2.new(1, 0, 0, 32)
tokenSaved.BackgroundTransparency = 1
tokenSaved.LayoutOrder = nT()
tokenSaved.Visible = false
tokenSaved.Parent = TabToken

local savedLabel = C.Label(tokenSaved, "Token salvo ✓", 0)
savedLabel.Size = UDim2.new(1, -190, 0, 32)
savedLabel.Position = UDim2.new(0, 0, 0, 0)

local changeBtn = C.Button(tokenSaved, "Trocar token", 1, function()
    tokenSaved.Visible = false
    tokenField.Visible = true
    tokenBox.Text = ""
    tokenBox:CaptureFocus()
end)
changeBtn.Size = UDim2.new(0, 100, 0, 32)
changeBtn.Position = UDim2.new(1, -100, 0, 0)

local clearBtn = C.Button(tokenSaved, "Apagar", 2, function()
    Config.Save({})
    tokenBox.Text = ""
    tokenStatus("Token removido.", false)
    tokenSaved.Visible = false
    tokenField.Visible = true
    if gistsTab then
        Tabs.Remove(gistsTab)
        gistsTab = nil
    end
end)
clearBtn.Size = UDim2.new(0, 76, 0, 32)
clearBtn.Position = UDim2.new(1, -184, 0, 0)

local tokenStatus = C.Status(TabToken, nT())

local function showTokenField()
    tokenField.Visible = true
    tokenSaved.Visible = false
end
local function hideTokenField()
    tokenField.Visible = false
    tokenSaved.Visible = true
end

local function saveTokenFlow()
    local tk = tokenBox.Text
    if not tk or #tk < 10 then
        tokenStatus("Token curto. Precisa começar com ghp_ e ter ~40 caracteres.", true)
        tokenBox.Text = ""
        return
    end
    tokenStatus("Verificando...", false)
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
    end
end

local delBtn = C.Button(tokenField, "Apagar", 1, function()
    Config.Save({})
    tokenBox.Text = ""
    tokenStatus("Token removido.", false)
    showTokenField()
    if gistsTab then
        Tabs.Remove(gistsTab)
        gistsTab = nil
    end
end)
delBtn.Size = UDim2.new(0, 76, 0, 32)
delBtn.Position = UDim2.new(1, -76, 0, 0)

local verBtn = C.Button(tokenField, "Verificar", 2, saveTokenFlow)
verBtn.Size = UDim2.new(0, 76, 0, 32)
verBtn.Position = UDim2.new(1, -160, 0, 0)

tokenBox.FocusLost:Connect(function()
    saveTokenFlow()
end)

-- Estado inicial: se já tem token salvo, valida de novo (rápido) e mostra/esconde
local cur = Config.Load()
if cur.token then
    tokenBox.Text = cur.token
    task.spawn(function()
        local ok, info = Gist.CheckToken(cur.token)
        if ok then
            tokenStatus("Token válido: " .. tostring(info), false)
            hideTokenField()
            buildGistsTab()
        else
            tokenStatus("Token salvo inválido: " .. tostring(info), true)
            tokenBox.Text = ""
            showTokenField()
        end
    end)
end

print("[KarsTools] GUI carregada. Token salvo:", cur.token and "sim" or "não")
