ESX = exports['es_extended']:getSharedObject()

local robberyActive = false
local lastRobberyTime = 0
local showcaseStates = {}
local shelfStates = {}
local registerState = false
local playersInRobbery = {}

-- Función auxiliar para verificar si una tabla contiene un valor
function table.contains(table, element)
    for _, value in pairs(table) do
        if value == element then
            return true
        end
    end
    return false
end

-- Inicializar estados
for i = 1, #Config.Showcases do
    showcaseStates[i] = false
end
for i = 1, #Config.Shelves do
    shelfStates[i] = false
end

-- Callback para verificar si se puede iniciar el robo
ESX.RegisterServerCallback('ps_ammurobery:canStartRobbery', function(source, cb)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    -- Verificar si hay un robo activo
    if robberyActive then
        cb(false, Config.Texts.robberyInProgress)
        return
    end
    
    -- Verificar cooldown
    local currentTime = os.time()
    local timeSinceLastRobbery = (currentTime - lastRobberyTime) / 60 -- Convertir a minutos
    
    if timeSinceLastRobbery < Config.RobberyCooldown then
        cb(false, Config.Texts.robberyCooldown)
        return
    end
    
    -- Verificar número de policías (bypass para policías si está habilitado)
    local isPolice = xPlayer and xPlayer.job.name == Config.PoliceJob
    if not (Config.PoliceCanRob and isPolice) then
        local policeCount = exports['origen_police']:GetPlayersInDuty(Config.PoliceJob)
        
        if #policeCount < Config.MinPolice then
            local message = string.format(Config.Texts.notEnoughPolice, #policeCount, Config.MinPolice)
            cb(false, message)
            return
        end
    end
    
    cb(true)
end)

-- Iniciar el robo
RegisterNetEvent('ps_ammurobery:startRobbery')
AddEventHandler('ps_ammurobery:startRobbery', function()
    local src = source
    
    if robberyActive then
        return
    end
    
    robberyActive = true
    lastRobberyTime = os.time()
    
    -- Reiniciar estados
    for i = 1, #Config.Showcases do
        showcaseStates[i] = false
    end
    for i = 1, #Config.Shelves do
        shelfStates[i] = false
    end
    registerState = false
    playersInRobbery = {}
    
    print('[PS Ammurobery] Robo iniciado por jugador ' .. src)
    
    -- Notificar a TODOS los jugadores que el robo está activo
    TriggerClientEvent('ps_ammurobery:robberyStarted', -1)
end)

-- Enviar alerta a la policía (llamado desde el cliente cuando entra al área)
RegisterNetEvent('ps_ammurobery:sendPoliceAlert')
AddEventHandler('ps_ammurobery:sendPoliceAlert', function()
    if not robberyActive then
        return
    end
    
    print('[PS Ammurobery] Enviando alerta a la policía')
    exports['origen_police']:SendAlert({
        coords = vector3(Config.AmmunationLocation.x, Config.AmmunationLocation.y, Config.AmmunationLocation.z),
        title = Config.Texts.policeAlertTitle,
        type = 'FORCE',
        message = Config.Texts.policeAlertMessage,
        job = Config.PoliceJob,
    })
end)

-- Vitrina rota
RegisterNetEvent('ps_ammurobery:showcaseBroken')
AddEventHandler('ps_ammurobery:showcaseBroken', function(index)
    local src = source
    
    if not robberyActive then
        print('[PS Ammurobery] Intento de robar vitrina sin robo activo - Jugador: ' .. src)
        return
    end
    
    if showcaseStates[index] then
        print('[PS Ammurobery] Vitrina ' .. index .. ' ya robada')
        return
    end
    
    showcaseStates[index] = true
    
    -- Añadir jugador a la lista si no está
    if not table.contains(playersInRobbery, src) then
        table.insert(playersInRobbery, src)
        print('[PS Ammurobery] Jugador ' .. src .. ' añadido a la lista de participantes')
    end
    
    -- Dar recompensas
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        local showcase = Config.Showcases[index]
        for _, reward in ipairs(showcase.rewards) do
            if Config.Inventory == 'ox_inventory' then
                exports.ox_inventory:AddItem(src, reward.item, reward.amount)
            else
                xPlayer.addWeapon(reward.item, reward.amount)
            end
            print('[PS Ammurobery] Dando ' .. reward.item .. ' x' .. reward.amount .. ' a jugador ' .. src)
        end
    end
    
    -- Sincronizar con todos los jugadores online
    TriggerClientEvent('ps_ammurobery:updateShowcaseState', -1, index, true)
end)

-- Estantería robada
RegisterNetEvent('ps_ammurobery:shelfRobbed')
AddEventHandler('ps_ammurobery:shelfRobbed', function(index)
    local src = source
    
    if not robberyActive then
        print('[PS Ammurobery] Intento de robar estantería sin robo activo - Jugador: ' .. src)
        return
    end
    
    if shelfStates[index] then
        print('[PS Ammurobery] Estantería ' .. index .. ' ya robada')
        return
    end
    
    shelfStates[index] = true
    
    -- Añadir jugador a la lista si no está
    if not table.contains(playersInRobbery, src) then
        table.insert(playersInRobbery, src)
        print('[PS Ammurobery] Jugador ' .. src .. ' añadido a la lista de participantes')
    end
    
    -- Dar recompensas
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        local shelf = Config.Shelves[index]
        
        -- Recompensas de cajas pequeñas
        for _, reward in ipairs(shelf.rewards.small) do
            if Config.Inventory == 'ox_inventory' then
                exports.ox_inventory:AddItem(src, reward.item, reward.amount)
            else
                xPlayer.addInventoryItem(reward.item, reward.amount)
            end
            print('[PS Ammurobery] Dando ' .. reward.item .. ' x' .. reward.amount .. ' a jugador ' .. src)
        end
        
        -- Recompensas de cajas grandes
        for _, reward in ipairs(shelf.rewards.large) do
            if Config.Inventory == 'ox_inventory' then
                exports.ox_inventory:AddItem(src, reward.item, reward.amount)
            else
                xPlayer.addInventoryItem(reward.item, reward.amount)
            end
            print('[PS Ammurobery] Dando ' .. reward.item .. ' x' .. reward.amount .. ' a jugador ' .. src)
        end
    end
    
    -- Sincronizar con todos los jugadores online
    TriggerClientEvent('ps_ammurobery:updateShelfState', -1, index, true)
end)

-- Caja registradora robada
RegisterNetEvent('ps_ammurobery:registerRobbed')
AddEventHandler('ps_ammurobery:registerRobbed', function()
    local src = source
    
    if not robberyActive then
        print('[PS Ammurobery] Intento de robar caja sin robo activo - Jugador: ' .. src)
        return
    end
    
    if registerState then
        print('[PS Ammurobery] Caja registradora ya robada')
        return
    end
    
    registerState = true
    
    -- Añadir jugador a la lista si no está
    if not table.contains(playersInRobbery, src) then
        table.insert(playersInRobbery, src)
        print('[PS Ammurobery] Jugador ' .. src .. ' añadido a la lista de participantes')
    end
    
    -- Dar dinero negro
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        local amount = math.random(Config.CashRegister.minReward, Config.CashRegister.maxReward)
        
        if Config.Inventory == 'ox_inventory' then
            exports.ox_inventory:AddItem(src, 'black_money', amount)
        else
            xPlayer.addAccountMoney('black_money', amount)
        end
        
        local message = string.format(Config.Texts.registerRobbed, amount)
        TriggerClientEvent('esx:showNotification', src, message)
        print('[PS Ammurobery] Dando $' .. amount .. ' dinero negro a jugador ' .. src)
    end
    
    -- Sincronizar con todos los jugadores online
    TriggerClientEvent('ps_ammurobery:updateRegisterState', -1, true)
    
    -- Verificar si el robo está completo
    CheckRobberyComplete()
end)

-- Verificar si el robo está completo
function CheckRobberyComplete()
    local allShowcasesBroken = true
    for i = 1, #Config.Showcases do
        if not showcaseStates[i] then
            allShowcasesBroken = false
            break
        end
    end
    
    local allShelvesRobbed = true
    for i = 1, #Config.Shelves do
        if not shelfStates[i] then
            allShelvesRobbed = false
            break
        end
    end
    
    if allShowcasesBroken and allShelvesRobbed and registerState then
        EndRobbery()
    end
end

-- Finalizar el robo
function EndRobbery()
    robberyActive = false
    
    -- Notificar a todos los jugadores
    for _, playerId in ipairs(playersInRobbery) do
        TriggerClientEvent('ps_ammurobery:robberyEnded', playerId)
    end
    
    playersInRobbery = {}
end

-- Comando para resetear el robo (solo para administradores)
RegisterCommand('resetammurobery', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, 'No tienes permisos para usar este comando')
        return
    end
    
    robberyActive = false
    lastRobberyTime = 0
    
    for i = 1, #Config.Showcases do
        showcaseStates[i] = false
    end
    for i = 1, #Config.Shelves do
        shelfStates[i] = false
    end
    registerState = false
    
    -- Notificar a todos que el robo terminó
    TriggerClientEvent('ps_ammurobery:robberyEnded', -1)
    
    TriggerClientEvent('esx:showNotification', source, 'El robo del Ammunation ha sido reseteado')
    print('[PS Ammurobery] Robo reseteado por ' .. xPlayer.getName())
end, false)

-- Limpiar jugadores desconectados
AddEventHandler('playerDropped', function()
    local src = source
    
    for i, playerId in ipairs(playersInRobbery) do
        if playerId == src then
            table.remove(playersInRobbery, i)
            break
        end
    end
end)
