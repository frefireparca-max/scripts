repeat task.wait() until game:IsLoaded()

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local HttpService = game:GetService("HttpService")

-- Función segura para concatenar
local function safeConcat(...)
    local parts = {}
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if type(v) == "table" then
            v = "[table]"
        elseif v == nil then
            v = "nil"
        else
            v = tostring(v)
        end
        table.insert(parts, v)
    end
    return table.concat(parts)
end

-- Crear carpeta si no existe
if not isfolder("ParcaHub") then
    makefolder("ParcaHub")
end

local Window = Rayfield:CreateWindow({
    Name = "Parca Hub",
    LoadingTitle = "Cargando...",
    LoadingSubtitle = "Key System",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "ParcaHub",
        FileName = "Key"
    }
})

local Tab = Window:CreateTab("Key", 4483362458)
local InputKey = ""

task.wait(1)

-- Leer key guardada
local savedKey = ""
if isfile("ParcaHub/savedkey.txt") then
    local content = readfile("ParcaHub/savedkey.txt")
    if content and content ~= "" then
        savedKey = content
        InputKey = savedKey
    end
end

-- Función para validar y cargar script
local function validarKey(keyToValidate, silencioso)
    if keyToValidate == "" then
        if not silencioso then
            Rayfield:Notify({
                Title = "Error",
                Content = "Escribe una key",
                Duration = 5
            })
        end
        return false
    end

    local url = "https://parcakey.up.railway.app/validar/" .. keyToValidate
    local success, response = pcall(function()
        return game:HttpGet(url)
    end)

    if not success or not response then
        Rayfield:Notify({
            Title = "Error",
            Content = "No conecta al servidor",
            Duration = 5
        })
        return false
    end

    local ok, data = pcall(function()
        return HttpService:JSONDecode(response)
    end)

    if not ok or type(data) ~= "table" then
        Rayfield:Notify({
            Title = "Error",
            Content = tostring(response),
            Duration = 5
        })
        return false
    end

    if data.valid then
        local tiempoSeg = 0
        if data.tiempo then
            tiempoSeg = math.floor(tonumber(data.tiempo) / 1000)
        end

        local horas = math.floor(tiempoSeg / 3600)
        local min = math.floor((tiempoSeg % 3600) / 60)
        local seg = tiempoSeg % 60

        -- Guardar key
        writefile("ParcaHub/savedkey.txt", keyToValidate)

        Rayfield:Notify({
            Title = silencioso and "Key Guardada ✅" or "Correcto",
            Content = safeConcat("Key válida ✅\nTiempo restante: ", horas, "h ", min, "m ", seg, "s"),
            Duration = 7
        })

        -- Cargar script según PlaceId
        local placeId = tostring(game.PlaceId)
        local scriptUrl = "https://parcakey.up.railway.app/script?key=" .. keyToValidate .. "&game=" .. placeId

        local ok2, scriptData = pcall(function()
            return game:HttpGet(scriptUrl)
        end)

        if ok2 and type(scriptData) == "string" and scriptData ~= "" then
            local loadOk, result = pcall(function()
                return loadstring(scriptData)()
            end)
            if not loadOk then
                Rayfield:Notify({
                    Title = "Error",
                    Content = safeConcat("Error ejecutando el script: ", result),
                    Duration = 5
                })
            end
        else
            Rayfield:Notify({
                Title = "Error",
                Content = "No se pudo cargar el script",
                Duration = 5
            })
        end

        return true
    else
        -- Key inválida o expirada, limpiar archivo
        writefile("ParcaHub/savedkey.txt", "")
        Rayfield:Notify({
            Title = "Error",
            Content = silencioso and "Tu key guardada expiró ❌" or "Key inválida ❌",
            Duration = 5
        })
        return false
    end
end

-- Auto-validar key guardada al iniciar
if savedKey ~= "" then
    task.spawn(function()
        validarKey(savedKey, true)
    end)
end

-- Input para la key
Tab:CreateInput({
    Name = "Ingresa tu Key",
    PlaceholderText = savedKey ~= "" and ("Key guardada: " .. savedKey) or "PARCA-HUB-XXXX",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        InputKey = tostring(Text or "")
    end,
})

task.wait(0.2)

-- Botón Validar
Tab:CreateButton({
    Name = "Validar",
    Callback = function()
        local keyToValidate = tostring(InputKey or "")

        -- Si no escribió nada, intentar con la guardada
        if keyToValidate == "" and savedKey ~= "" then
            keyToValidate = savedKey
        end

        validarKey(keyToValidate, false)
    end,
})
