-- init.lua
-- Entry point do Kars Tools
-- Lista FILES na ordem de carregamento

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

local function fetch(path)
    local url = BASE .. path .. "?t=" .. tostring(os.time())
    local src = game:HttpGet(url)
    if not src or #src < 10 then error("Arquivo vazio: " .. path) end
    local chunk = loadstring(src, path)
    if not chunk then error("loadstring falhou: " .. path) end
    return chunk()
end

print("[KarsTools] Iniciando carregamento...")
for i, path in ipairs(FILES) do
    local ok, err = pcall(fetch, path)
    if not ok then
        warn("[KarsTools] Falha em " .. path .. ": " .. tostring(err))
        return
    end
    print("[KarsTools] (" .. i .. "/" .. #FILES .. ") " .. path .. " OK")
end
print("[KarsTools] Todos os módulos carregados.")
