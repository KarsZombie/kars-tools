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

-- ============================================================
--  ABA TOKEN
-- ============================================================
local TabToken = Tabs.Create(Sidebar, Content, "Token")
local oT = 0
local function nT() oT = oT + 1; return oT end

C.Label(TabToken, "Token do GitHub (escopo gist)", nT())

local tokenRow = Instance.new("Frame")
tokenRow.Size = UDim2.new(1, 0, 0, 32)
tokenRow.BackgroundTransparency = 1
tokenRow.LayoutOrder = nT()
tokenRow.Parent = TabToken

local tokenBox = C.TextBox(tokenRow, "ghp_...", 0, 32)
tokenBox.Size = UDim2.new(1, -84, 0, 32)

local tokenStatus = C.Status(TabToken, nT())

local delBtn = C.Button(tokenRow, "Apagar", 1, function()
    Config.Save({})
    tokenBox.Text = ""
    tokenStatus("Token removido.", false)
    print("[KarsTools] token removido")
end)
delBtn.Size = UDim2.new(0, 76, 0, 32)
delBtn.Position = UDim2.new(1, -76, 0, 0)

local current = Config.Load()
if current.token then tokenBox.Text = current.token end

local function saveTokenFlow()
    local tk = tokenBox.Text
    print("[KarsTools] saveTokenFlow chamado, token len =", tk and #tk or 0)
    if not tk or #tk < 10 then
        tokenStatus("Token vazio ou curto.", true)
        print("[KarsTools] token curto, abortando")
        return
    end
    tokenStatus("Verificando... (GET /user)", false)
    print("[KarsTools] verificando token...")
    local ok, info = Gist.CheckToken(tk)
    print("[KarsTools] resultado:", ok, info)
    if ok then
        current.token = tk
        Config.Save(current)
        tokenStatus("Válido (" .. tostring(info) .. ") e salvo.", false)
    else
        tokenStatus("Inválido: " .. tostring(info), true)
    end
end

tokenBox.FocusLost:Connect(function(enterPressed)
    print("[KarsTools] FocusLost disparou, enterPressed =", enterPressed)
    saveTokenFlow()
end)

-- Botão "Verificar" ao lado do Apagar (opcional, mas garante no mobile)
local verBtn = C.Button(tokenRow, "Verificar", 2, saveTokenFlow)
verBtn.Size = UDim2.new(0, 76, 0, 32)
verBtn.Position = UDim2.new(1, -160, 0, 0)

-- Ajusta o TextBox pra caber os dois botões
tokenBox.Size = UDim2.new(1, -168, 0, 32)

-- ============================================================
--  ABA GISTS
-- ============================================================
local TabGists = Tabs.Create(Sidebar, Content, "Gists")
local oG = 0
local function nG() oG = oG + 1; return oG end

C.Label(TabGists, "Nome do arquivo", nG())
local nameBox = C.TextBox(TabGists, "script.lua", nG(), 30)

C.Label(TabGists, "Descrição", nG())
local descBox = C.TextBox(TabGists, "opcional", nG(), 30)

C.Label(TabGists, "Conteúdo", nG())
local contentBox = C.TextBox(TabGists, "cole aqui...", nG(), 120)
contentBox.TextWrapped = true
contentBox.TextYAlignment = Enum.TextYAlignment.Top

local _, getPublic = C.Toggle(TabGists, "Público", nG(), false)

local gistStatus = C.Status(TabGists, nG())

C.Button(TabGists, "Criar Gist", nG(), function()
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

C.Label(TabGists, "ID do gist", nG())
local idBox = C.TextBox(TabGists, "cole o ID", nG(), 30)

C.Button(TabGists, "Editar (ID + nome + conteúdo)", nG(), function()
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

C.Button(TabGists, "Listar (últimos 20)", nG(), function()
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

C.Button(TabGists, "Deletar (ID)", nG(), function()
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

print("[KarsTools] GUI carregada. Token salvo:", Config.Load().token and "sim" or "não")
