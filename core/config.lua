-- core/config.lua
-- Responsabilidade: persistência de config em JSON local
-- Depende de: HttpService, writefile/isfile

local HttpService = game:GetService("HttpService")
local CONFIG_FILE = "kars-tools-config.json"

_G.ToolsConfig = {}

function _G.ToolsConfig.Load()
    if not isfile or not isfile(CONFIG_FILE) then return {} end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(CONFIG_FILE))
    end)
    if ok and type(data) == "table" then return data end
    return {}
end

function _G.ToolsConfig.Save(data)
    if not writefile then return false end
    local ok = pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(data))
    end)
    return ok
end
