ESX = exports['es_extended']:getSharedObject()

local robberyActive = false
local playersInRobbery = {}
local npcPed = nil
local blip = nil
local showcaseStates = {}
local shelfStates = {}
local registerState = false

-- Inicializar estados
Citizen.CreateThread(function()
    for i = 1, #Config.Showcases do
        showcaseStates[i] = false
    end
    for i = 1, #Config.Shelves do
        shelfStates[i] = false
    end
end)

-- Función universal de barra de progreso
function ShowProgressBar(label, duration, disableControls, callback)
    if Config.ProgressSystem == 'ox_lib' then
        -- ox_lib Progress Bar
        local success = exports['ox_lib']:progressBar({
            duration = duration,
            label = label,
            useWhileDead = false,
            canCancel = true,
            disable = {
                move = disableControls.disableMovement or false,
                car = disableControls.disableCarMovement or false,
                combat = disableControls.disableCombat or false,
                mouse = disableControls.disableMouse or false,
            },
        })
        
        if success then
            callback(false) -- No cancelado
        else
            callback(true) -- Cancelado
        end
        
    elseif Config.ProgressSystem == 'esx_progressbar' then
        -- ESX ProgressBar
        ESX.Progressbar(label, duration, {
            FreezePlayer = disableControls.disableMovement or false,
            animation = {},
            onFinish = function()
                callback(false) -- Completado
            end,
            onCancel = function()
                callback(true) -- Cancelado
            end
        })
        
    elseif Config.ProgressSystem == 'custom' then
        -- Custom ProgressBar (exports['progressbar'])
        exports['progressbar']:Progress({
            name = label:lower():gsub(" ", "_"),
            duration = duration,
            label = label,
            useWhileDead = false,
            canCancel = false,
            controlDisables = disableControls
        }, function(cancelled)
            callback(cancelled)
        end)
    end
end

-- Crear Blip si está habilitado
Citizen.CreateThread(function()
    if Config.EnableBlip then
        blip = AddBlipForCoord(Config.NPCStart.coords.x, Config.NPCStart.coords.y, Config.NPCStart.coords.z)
        SetBlipSprite(blip, Config.BlipSprite)
        SetBlipColour(blip, Config.BlipColor)
        SetBlipScale(blip, Config.BlipScale)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Config.NPCStart.blipName)
        EndTextCommandSetBlipName(blip)
    end
end)

-- Crear NPC de inicio
Citizen.CreateThread(function()
    RequestModel(GetHashKey(Config.NPCStart.model))
    while not HasModelLoaded(GetHashKey(Config.NPCStart.model)) do
        Wait(1)
    end

    npcPed = CreatePed(4, GetHashKey(Config.NPCStart.model), Config.NPCStart.coords.x, Config.NPCStart.coords.y, Config.NPCStart.coords.z - 1.0, Config.NPCStart.coords.w, false, true)
    SetEntityHeading(npcPed, Config.NPCStart.coords.w)
    FreezeEntityPosition(npcPed, true)
    SetEntityInvincible(npcPed, true)
    SetBlockingOfNonTemporaryEvents(npcPed, true)
    
    -- Interacción con el NPC
    exports.ox_target:addLocalEntity(npcPed, {
        {
            name = 'start_ammunation_robbery',
            label = 'Hablar con el informante',
            icon = 'fas fa-comments',
            onSelect = function()
                StartRobberyDialog()
            end
        }
    })
end)

-- Diálogo para iniciar el robo
function StartRobberyDialog()
    ESX.ShowNotification(Config.Texts.npcDialogue)
    
    -- Esperar un poco antes de verificar
    Wait(500)
    
    ESX.TriggerServerCallback('ps_ammurobery:canStartRobbery', function(canStart, reason)
        if canStart then
            TriggerServerEvent('ps_ammurobery:startRobbery')
        else
            ESX.ShowNotification(reason)
        end
    end)
end

-- Evento para iniciar el robo
local alertSent = false
local robberyBlip = nil

RegisterNetEvent('ps_ammurobery:robberyStarted')
AddEventHandler('ps_ammurobery:robberyStarted', function()
    robberyActive = true
    alertSent = false -- Resetear el estado de la alerta
    ESX.ShowNotification(Config.Texts.robberyStarted)
    
    print('[PS Ammurobery] Robo iniciado - Configurando zonas...')
    
    -- Crear blip del robo
    robberyBlip = AddBlipForCoord(Config.AmmunationLocation.x, Config.AmmunationLocation.y, Config.AmmunationLocation.z)
    SetBlipSprite(robberyBlip, 161) -- Icono de robo
    SetBlipDisplay(robberyBlip, 4)
    SetBlipScale(robberyBlip, 1.0)
    SetBlipColour(robberyBlip, 1) -- Rojo
    SetBlipAsShortRange(robberyBlip, false)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Robo Ammunation")
    EndTextCommandSetBlipName(robberyBlip)
    
    -- Configurar interacciones del robo
    SetupRobberyInteractions()
    
    -- Iniciar el thread para detectar entrada al área
    StartAreaDetection()
end)

-- Detectar cuando el jugador entra al área del ammunation
function StartAreaDetection()
    Citizen.CreateThread(function()
        print('[PS Ammurobery] Detector de área iniciado')
        while robberyActive do
            Wait(1000)
            
            if IsPlayerInRobberyArea() and not alertSent then
                print('[PS Ammurobery] Jugador entró al área - Enviando alerta')
                -- Enviar alerta a la policía cuando entre al área (solo desde el cliente, no duplicar)
                TriggerServerEvent('ps_ammurobery:sendPoliceAlert')
                alertSent = true
            end
        end
        
        print('[PS Ammurobery] Detector de área detenido')
    end)
end

-- Lista de zonas creadas para poder eliminarlas después
local createdZones = {}

-- Configurar todas las interacciones del robo
function SetupRobberyInteractions()
    print('[PS Ammurobery] Configurando interacciones del robo...')
    
    -- Vitrinas
    for i, showcase in ipairs(Config.Showcases) do
        local zoneName = 'ammu_showcase_' .. i
        exports.ox_target:addSphereZone({
            coords = vector3(showcase.coords.x, showcase.coords.y, showcase.coords.z - 1.0), -- Bajado 1.0 metros
            radius = 0.5, -- Reducido de 1.0 a 0.5
            debug = Config.Debug,
            options = {
                {
                    name = 'break_showcase_' .. i,
                    label = 'Romper vitrina',
                    icon = 'fas fa-hammer',
                    distance = 1.5, -- Reducido de 2.0 a 1.5
                    onSelect = function()
                        print('[PS Ammurobery] Intentando romper vitrina ' .. i)
                        BreakShowcase(i)
                    end,
                    canInteract = function()
                        local canDo = robberyActive and not showcaseStates[i] and IsPlayerInRobberyArea()
                        return canDo
                    end
                }
            }
        })
        table.insert(createdZones, zoneName)
        print('[PS Ammurobery] Vitrina ' .. i .. ' configurada en ' .. showcase.coords.x .. ', ' .. showcase.coords.y .. ', ' .. (showcase.coords.z - 1.0))
    end
    
    -- Estanterías de munición
    for i, shelf in ipairs(Config.Shelves) do
        local zoneName = 'ammu_shelf_' .. i
        exports.ox_target:addSphereZone({
            coords = vector3(shelf.coords.x, shelf.coords.y, shelf.coords.z - 1.0), -- Bajado 1.0 metros
            radius = 0.6, -- Reducido de 1.5 a 0.6
            debug = Config.Debug,
            options = {
                {
                    name = 'rob_shelf_' .. i,
                    label = 'Robar munición',
                    icon = 'fas fa-box',
                    distance = 1.5, -- Reducido de 2.0 a 1.5
                    onSelect = function()
                        print('[PS Ammurobery] Intentando robar estantería ' .. i)
                        RobShelf(i)
                    end,
                    canInteract = function()
                        local canDo = robberyActive and not shelfStates[i] and IsPlayerInRobberyArea()
                        return canDo
                    end
                }
            }
        })
        table.insert(createdZones, zoneName)
        print('[PS Ammurobery] Estantería ' .. i .. ' configurada en ' .. shelf.coords.x .. ', ' .. shelf.coords.y .. ', ' .. (shelf.coords.z - 1.0))
    end
    
    -- Caja registradora
    local zoneName = 'ammu_register'
    exports.ox_target:addSphereZone({
        coords = vector3(Config.CashRegister.coords.x, Config.CashRegister.coords.y, Config.CashRegister.coords.z - 0.8), -- Bajado 0.8 metros
        radius = 0.4, -- Reducido de 1.0 a 0.4
        debug = Config.Debug,
        options = {
            {
                name = 'rob_register',
                label = 'Robar caja registradora',
                icon = 'fas fa-cash-register',
                distance = 1.5, -- Reducido de 2.0 a 1.5
                onSelect = function()
                    print('[PS Ammurobery] Intentando robar caja registradora')
                    RobRegister()
                end,
                canInteract = function()
                    local canDo = robberyActive and not registerState and IsPlayerInRobberyArea()
                    return canDo
                end
            }
        }
    })
    table.insert(createdZones, zoneName)
    print('[PS Ammurobery] Caja registradora configurada en ' .. Config.CashRegister.coords.x .. ', ' .. Config.CashRegister.coords.y .. ', ' .. (Config.CashRegister.coords.z - 0.8))
    print('[PS Ammurobery] Total de zonas creadas: ' .. #createdZones)
end

-- Limpiar las zonas del robo
function CleanupRobberyInteractions()
    print('[PS Ammurobery] Limpiando ' .. #createdZones .. ' zonas')
    for _, zoneName in ipairs(createdZones) do
        exports.ox_target:removeZone(zoneName)
    end
    createdZones = {}
    print('[PS Ammurobery] Zonas de interacción limpiadas')
end

-- Verificar si el jugador está en el área del robo
function IsPlayerInRobberyArea()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local robberyCoords = vector3(Config.AmmunationLocation.x, Config.AmmunationLocation.y, Config.AmmunationLocation.z)
    local distance = #(playerCoords - robberyCoords)
    
    return distance <= Config.RobberyRadius
end

-- Romper vitrina
function BreakShowcase(index)
    if not IsPlayerInRobberyArea() then
        ESX.ShowNotification(Config.Texts.tooFarFromRobbery)
        return
    end
    
    if showcaseStates[index] then
        ESX.ShowNotification(Config.Texts.alreadyRobbed)
        return
    end
    
    -- Marcar como en proceso para evitar que otros jugadores lo roben al mismo tiempo
    showcaseStates[index] = true
    
    local playerPed = PlayerPedId()
    local showcase = Config.Showcases[index]
    local animPos = showcase.animPos or showcase.coords
    
    print('[PS Ammurobery] Rompiendo vitrina ' .. index)
    
    -- Cargar animación
    RequestAnimDict(Config.Animations.breaking.dict)
    while not HasAnimDictLoaded(Config.Animations.breaking.dict) do
        Wait(1)
    end
    
    -- Ir a la posición de animación
    TaskGoStraightToCoord(playerPed, animPos.x, animPos.y, animPos.z, 1.0, 5000, animPos.w, 0.5)
    
    -- Esperar a llegar
    local arrived = false
    local timeout = 0
    while not arrived and timeout < 100 do
        local playerCoords = GetEntityCoords(playerPed)
        local distance = #(playerCoords - vector3(animPos.x, animPos.y, animPos.z))
        if distance < 1.0 then
            arrived = true
        end
        timeout = timeout + 1
        Wait(50)
    end
    
    -- Establecer heading correcto
    SetEntityHeading(playerPed, animPos.w)
    Wait(500)
    
    -- Hacer animación de romper (sin loop)
    TaskPlayAnim(playerPed, Config.Animations.breaking.dict, Config.Animations.breaking.anim, 8.0, -8.0, Config.Animations.breaking.duration, 0, 0, false, false, false)
    
    ESX.ShowNotification(Config.Texts.breakingShowcase)
    
    -- Barra de progreso
    ShowProgressBar(Config.Texts.breakingShowcase, Config.Animations.breaking.duration, {
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true,
    }, function(cancelled)
        ClearPedTasksImmediately(playerPed)
        
        if not cancelled then
            -- Enviar al servidor para dar recompensas
            TriggerServerEvent('ps_ammurobery:showcaseBroken', index)
            ESX.ShowNotification(Config.Texts.showcaseBroken)
        else
            -- Si se canceló, desmarcar para permitir otro intento
            showcaseStates[index] = false
        end
    end)
end

-- Robar estantería
function RobShelf(index)
    if not IsPlayerInRobberyArea() then
        ESX.ShowNotification(Config.Texts.tooFarFromRobbery)
        return
    end
    
    if shelfStates[index] then
        ESX.ShowNotification(Config.Texts.alreadyRobbed)
        return
    end
    
    -- Marcar como en proceso para evitar que otros jugadores lo roben al mismo tiempo
    shelfStates[index] = true
    
    local playerPed = PlayerPedId()
    local shelf = Config.Shelves[index]
    
    print('[PS Ammurobery] Robando estantería ' .. index)
    
    -- Cargar animación
    RequestAnimDict(Config.Animations.robbing.dict)
    while not HasAnimDictLoaded(Config.Animations.robbing.dict) do
        Wait(1)
    end
    
    -- Usar animPos si existe, sino usar coords
    local targetPos = shelf.animPos or shelf.coords
    
    -- Ir a la posición de animación
    TaskGoStraightToCoord(playerPed, targetPos.x, targetPos.y, targetPos.z, 1.0, 5000, targetPos.w, 0.5)
    
    -- Esperar a llegar
    local arrived = false
    local timeout = 0
    while not arrived and timeout < 100 do
        local playerCoords = GetEntityCoords(playerPed)
        local distance = #(playerCoords - vector3(targetPos.x, targetPos.y, targetPos.z))
        if distance < 1.5 then
            arrived = true
        end
        timeout = timeout + 1
        Wait(50)
    end
    
    SetEntityHeading(playerPed, targetPos.w)
    Wait(500)
    
    ESX.ShowNotification(Config.Texts.robbingShelf)
    
    -- Robar cajas pequeñas
    for _, reward in ipairs(shelf.rewards.small) do
        for i = 1, reward.boxes do
            -- Crear prop de la caja
            local prop = CreateProp(reward.prop, playerPed)
            
            -- Animación de robar (sin loop, duración limitada)
            TaskPlayAnim(playerPed, Config.Animations.robbing.dict, Config.Animations.robbing.anim, 8.0, -8.0, Config.Animations.robbing.duration, 0, 0, false, false, false)
            
            Wait(Config.Animations.robbing.duration)
            
            -- Eliminar prop
            if DoesEntityExist(prop) then
                DeleteObject(prop)
            end
            
            -- Pequeña pausa entre cajas
            ClearPedTasksImmediately(playerPed)
            Wait(200)
        end
    end
    
    -- Robar cajas grandes
    for _, reward in ipairs(shelf.rewards.large) do
        for i = 1, reward.boxes do
            -- Crear prop de la caja
            local prop = CreateProp(reward.prop, playerPed)
            
            -- Animación de robar (sin loop, duración limitada)
            TaskPlayAnim(playerPed, Config.Animations.robbing.dict, Config.Animations.robbing.anim, 8.0, -8.0, Config.Animations.robbing.duration, 0, 0, false, false, false)
            
            Wait(Config.Animations.robbing.duration)
            
            -- Eliminar prop
            if DoesEntityExist(prop) then
                DeleteObject(prop)
            end
            
            -- Pequeña pausa entre cajas
            ClearPedTasksImmediately(playerPed)
            Wait(200)
        end
    end
    
    ClearPedTasksImmediately(playerPed)
    
    -- Enviar al servidor para dar recompensas
    TriggerServerEvent('ps_ammurobery:shelfRobbed', index)
    
    ESX.ShowNotification(Config.Texts.shelfRobbed)
end

-- Robar caja registradora
function RobRegister()
    if not IsPlayerInRobberyArea() then
        ESX.ShowNotification(Config.Texts.tooFarFromRobbery)
        return
    end
    
    if registerState then
        ESX.ShowNotification(Config.Texts.alreadyRobbed)
        return
    end
    
    -- Marcar como en proceso para evitar que otros jugadores lo roben al mismo tiempo
    registerState = true
    
    local playerPed = PlayerPedId()
    
    print('[PS Ammurobery] Robando caja registradora')
    
    -- Cargar animación
    RequestAnimDict(Config.Animations.register.dict)
    while not HasAnimDictLoaded(Config.Animations.register.dict) do
        Wait(1)
    end
    
    -- Usar animPos si existe, sino usar coords
    local targetPos = Config.CashRegister.animPos or Config.CashRegister.coords
    
    -- Ir a la posición de animación
    TaskGoStraightToCoord(playerPed, targetPos.x, targetPos.y, targetPos.z, 1.0, 5000, targetPos.w, 0.5)
    
    -- Esperar a llegar
    local arrived = false
    local timeout = 0
    while not arrived and timeout < 100 do
        local playerCoords = GetEntityCoords(playerPed)
        local distance = #(playerCoords - vector3(targetPos.x, targetPos.y, targetPos.z))
        if distance < 1.0 then
            arrived = true
        end
        timeout = timeout + 1
        Wait(50)
    end
    
    SetEntityHeading(playerPed, targetPos.w)
    Wait(500)
    
    -- Hacer animación (sin loop, duración limitada)
    TaskPlayAnim(playerPed, Config.Animations.register.dict, Config.Animations.register.anim, 8.0, -8.0, Config.Animations.register.duration, 0, 0, false, false, false)
    
    ESX.ShowNotification(Config.Texts.robbingRegister)
    
    -- Barra de progreso
    ShowProgressBar(Config.Texts.robbingRegister, Config.Animations.register.duration, {
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true,
    }, function(cancelled)
        ClearPedTasksImmediately(playerPed)
        
        if not cancelled then
            -- Enviar al servidor para dar recompensas
            TriggerServerEvent('ps_ammurobery:registerRobbed')
        else
            -- Si se canceló, desmarcar para permitir otro intento
            registerState = false
        end
    end)
end

-- Crear prop en la mano del jugador
function CreateProp(propName, ped)
    local prop = CreateObject(GetHashKey(propName), 0.0, 0.0, 0.0, true, true, true)
    AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, 60309), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
    return prop
end

-- Actualizar estados desde el servidor
RegisterNetEvent('ps_ammurobery:updateShowcaseState')
AddEventHandler('ps_ammurobery:updateShowcaseState', function(index, state)
    showcaseStates[index] = state
end)

RegisterNetEvent('ps_ammurobery:updateShelfState')
AddEventHandler('ps_ammurobery:updateShelfState', function(index, state)
    shelfStates[index] = state
end)

RegisterNetEvent('ps_ammurobery:updateRegisterState')
AddEventHandler('ps_ammurobery:updateRegisterState', function(state)
    registerState = state
end)

RegisterNetEvent('ps_ammurobery:robberyEnded')
AddEventHandler('ps_ammurobery:robberyEnded', function()
    robberyActive = false
    playersInRobbery = {}
    
    -- Eliminar blip del robo
    if DoesBlipExist(robberyBlip) then
        RemoveBlip(robberyBlip)
        robberyBlip = nil
    end
    
    -- Limpiar zonas de interacción
    CleanupRobberyInteractions()
    
    -- Reiniciar estados
    for i = 1, #Config.Showcases do
        showcaseStates[i] = false
    end
    for i = 1, #Config.Shelves do
        shelfStates[i] = false
    end
    registerState = false
    
    ESX.ShowNotification(Config.Texts.robberyCompleted)
end)

-- Limpiar al descargar el script
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if DoesEntityExist(npcPed) then
            DeleteEntity(npcPed)
        end
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
        if DoesBlipExist(robberyBlip) then
            RemoveBlip(robberyBlip)
        end
    end
end)
