-- ==============================================================================
-- Workspace Automation para Hammerspoon
-- Abre dos ventanas de navegador (pantalla dividida) y Notion (pantalla completa)
-- ==============================================================================

local function setupMyWorkspace()
    local screen = hs.screen.mainScreen()
    local max = screen:frame()

    -- Definir mitades de la pantalla
    local leftHalf = hs.geometry.rect(max.x, max.y, max.w / 2, max.h)
    local rightHalf = hs.geometry.rect(max.x + (max.w / 2), max.y, max.w / 2, max.h)

    -- 1. Abrir Notion y ponerlo en pantalla completa
    hs.application.launchOrFocus("Notion")
    
    -- Darle tiempo a Notion para que abra/se ponga en frente antes de hacer FullScreen
    hs.timer.doAfter(1.5, function()
        local notionApp = hs.application.find("Notion")
        if notionApp then
            local mainWindow = notionApp:mainWindow()
            if mainWindow then
                -- Hacer full screen. Esto enviará a Notion a un nuevo "Espacio" en macOS.
                mainWindow:setFullScreen(true)
            end
        end
    end)

    -- 2. Función auxiliar para abrir una URL en una nueva ventana y posicionarla
    -- 2. Función para crear ventana
    local function openSafariUrl(url)
        local script = string.format([[
            tell application "Safari"
                make new document with properties {URL:"%s"}
                activate
            end tell
        ]], url)
        hs.applescript(script)
    end

    -- 3. Iniciar la secuencia para el Navegador
    
    -- Paso 1: Abrimos Gemini
    hs.timer.doAfter(3.0, function()
        openSafariUrl("https://gemini.google.com/")
    end)

    -- Paso 2: Usamos accesibilidad (UI Scripting) para simular el click en "Parte izquierda" del menú nativo
    hs.timer.doAfter(4.0, function()
        hs.applescript([[
            tell application "System Events"
                tell process "Safari"
                    set frontmost to true
                    set windowMenu to menu 1 of menu bar item "Ventana" of menu bar 1
                    try
                        -- Esto simula el click en el menú nativo de Split View de macOS
                        click (first menu item of windowMenu whose name contains "izquierda")
                    end try
                end tell
            end tell
        ]])
    end)

    -- Paso 3: Abrimos KodeKloud. Como macOS estará esperando que elijas algo para el lado derecho,
    -- al crear y activar esta nueva ventana, debería acoplarse automáticamente ahí.
    hs.timer.doAfter(5.5, function()
        openSafariUrl("https://kodekloud.com/learning-path/devops-engineer/")
    end)

end

-- Asigna el atajo de teclado: Command + Option (Alt) + Control + W
hs.hotkey.bind({"cmd", "alt", "ctrl"}, "w", function()
    hs.alert.show("Iniciando mi Workspace de Trabajo...")
    setupMyWorkspace()
end)

-- Permite invocarlo desde la terminal con el esquema de URL "hammerspoon://workmode"
hs.urlevent.bind("workmode", function(eventName, params)
    hs.alert.show("Iniciando mi Workspace desde Terminal...")
    setupMyWorkspace()
end)

hs.alert.show("Workspace (Atajo / Terminal) cargado")
