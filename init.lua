-- init.lua
-- Entry point do Kars Tools
-- Lista FILES na ordem de carregamento (execucao)
-- Downloads sao feitos em paralelo, execucao em ordem

local BASE = "https://raw.githubusercontent.com/KarsZombie/kars-tools/master/"
local FILES = {
    "core/theme.lua",
    "core/helpers.lua",
    "core/config.lua",
    "core/gist.lua",
    "ui/components.lua",
    "ui/tabs.lua",
    "ui/window.lua",
    "main.lua",
}

local function url(path)
    return BASE .. path .. "?t=" .. tostring(os.time())
end

print("[KarsTools] Baixando " .. #FILES .. " modulos em paralelo...")

-- 1) Baixa todos em paralelo
local sources = {}
local pending = #FILES
local failed = false

for i, path in ipairs(FILES) do
    task.spawn(function()
        local ok, src = pcall(game.HttpGet, game, url(path))
        if ok and src and #src >= 10 then
            sources[i] = src
        else
            warn("[KarsTools] Falha ao baixar " .. path .. ": " .. tostring(src))
            failed = true
        end
        pending = pending - 1
    end)
end

-- Espera todos terminarem
while pending > 0 do
    task.wait()
end

if failed then
    warn("[KarsTools] Abortando: um ou mais modulos falharam no download.")
    return
end

print("[KarsTools] Downloads OK. Executando em ordem...")

-- 2) Executa na ordem correta
for i, path in ipairs(FILES) do
    local src = sources[i]
    if not src then
        warn("[KarsTools] Fonte ausente: " .. path)
        return
    end
    local chunk, cerr = loadstring(src, path)
    if not chunk then
        warn("[KarsTools] loadstring falhou em " .. path .. ": " .. tostring(cerr))
        return
    end
    local ok, err = pcall(chunk)
    if not ok then
        warn("[KarsTools] Falha ao executar " .. path .. ": " .. tostring(err))
        return
    end
    print("[KarsTools] (" .. i .. "/" .. #FILES .. ") " .. path .. " OK")
end

print("[KarsTools] Todos os modulos carregados.")
