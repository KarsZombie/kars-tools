-- core/gist.lua
-- Responsabilidade: API do GitHub (Create, Edit, List, Delete, CheckToken)
-- Depende de: HttpService

local HttpService = game:GetService("HttpService")
local GH_BASE = "https://api.github.com"

local REQUEST_TIMEOUT = 5 -- segundos; se a request travar, falha em 5s

-- Usa `request` (global do executor) se existir, senao cai no RequestAsync
local function doRequest(opts)
    if typeof(request) == "function" then
        opts.Timeout = REQUEST_TIMEOUT
        local ok, res = pcall(request, opts)
        if not ok then return nil, "request falhou (timeout/erro)" end
        if not res then return nil, "request sem resposta" end
        return {
            Success = res.Success,
            StatusCode = res.StatusCode,
            Body = res.Body,
        }
    end
    -- fallback: RequestAsync (sem timeout customizavel)
    local ok, res = pcall(function() return HttpService:RequestAsync(opts) end)
    if not ok then return nil, "RequestAsync falhou" end
    return res
end

local function ghRequest(method, path, body, token)
    local headers = {
        ["Authorization"] = "Bearer " .. token,
        ["Accept"] = "application/vnd.github+json",
        ["X-GitHub-Api-Version"] = "2022-11-28",
    }
    local opts = { Url = GH_BASE .. path, Method = method, Headers = headers }
    if body then
        opts.Headers["Content-Type"] = "application/json"
        opts.Body = HttpService:JSONEncode(body)
    end

    local res, reqErr = doRequest(opts)
    if not res then return nil, reqErr or "request falhou", 0 end

    local data = nil
    pcall(function() data = HttpService:JSONDecode(res.Body) end)

    if not res.Success then
        return nil, (data and data.message) or ("HTTP " .. tostring(res.StatusCode)), res.StatusCode
    end
    return data, nil, res.StatusCode
end

_G.GistAPI = {}

function _G.GistAPI.CheckToken(token)
    if not token or #token < 10 then return false, "token vazio" end
    local data, err, code = ghRequest("GET", "/user", nil, token)
    if code == 200 then return true, data.login end
    if code == 401 then return false, "token inválido" end
    if code == 403 then return false, "token sem permissão" end
    if code == 0 then return false, "sem resposta (timeout/rede)" end
    return false, err or "erro desconhecido"
end

function _G.GistAPI.Create(token, filename, content, desc, isPublic)
    return ghRequest("POST", "/gists", {
        description = desc or "",
        public = isPublic == true,
        files = { [filename] = { content = content } },
    }, token)
end

function _G.GistAPI.Edit(token, gistId, filename, content, desc)
    local body = {}
    if desc ~= nil then body.description = desc end
    if filename and content then
        body.files = { [filename] = { content = content } }
    end
    return ghRequest("PATCH", "/gists/" .. gistId, body, token)
end

function _G.GistAPI.List(token)
    return ghRequest("GET", "/gists?per_page=20", nil, token)
end

function _G.GistAPI.Delete(token, gistId)
    return ghRequest("DELETE", "/gists/" .. gistId, nil, token)
end
