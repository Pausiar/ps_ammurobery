Config = {}

-- Configuración General
Config.MinPolice = 1 -- Mínimo de policías en servicio para iniciar el robo
Config.PoliceJob = 'police' -- Nombre del job de policía
Config.RobberyRadius = 25.0 -- Radio en metros para participar en el robo
Config.PoliceCanRob = true -- Si la policía puede robar (útil para testear)

-- Sistema de Barra de Progreso
-- Opciones: 'ox_lib', 'esx_progressbar', 'custom'
Config.ProgressSystem = 'ox_lib'

-- Sistema de Inventario
-- Opciones: 'ox_inventory', 'esx'
Config.Inventory = 'ox_inventory'

-- Debug Mode (poner false en producción)
Config.Debug = false -- Muestra las zonas de ox_target visualmente

-- Configuración del Blip
Config.EnableBlip = true -- Activar/desactivar el blip en el mapa
Config.BlipSprite = 110 -- Sprite del blip (110 = arma)
Config.BlipColor = 1 -- Color del blip (1 = rojo)
Config.BlipScale = 0.8 -- Tamaño del blip

-- Coordenadas del NPC de inicio
Config.NPCStart = {
    coords = vector4(990.8074, -1660.4884, 29.4649, 68.9274),
    model = 'g_m_m_chigoon_01', -- Modelo del NPC
    blipName = 'Información sobre Ammunation'
}

-- Coordenadas del Ammunation a robar
Config.AmmunationLocation = vector4(812.5809, -2154.2451, 29.6190, 187.1265)

-- Área del Ammunation (para detectar jugadores dentro)
Config.AmmunationArea = {
    vector3(808.3899, -2148.6375, 30.8589),
    vector3(828.8174, -2148.9060, 31.2024),
    vector3(827.9964, -2194.1675, 31.3644),
    vector3(806.4368, -2195.3560, 31.7661)
}

-- Coordenadas de las Vitrinas
Config.Showcases = {
    {
        coords = vector4(812.4117, -2158.3787, 30.5505, 74.4634), -- Posición de la vitrina
        animPos = vector4(812.3798, -2157.4373, 29.6190, 184.4733), -- Posición para la animación
        broken = false,
        rewards = {
            {item = 'weapon_knife', amount = 3},
            {item = 'weapon_nightstick', amount = 3}
        }
    },
    {
        coords = vector4(810.4072, -2158.3801, 30.4749, 90.0540), -- Posición de la vitrina
        animPos = vector4(810.3822, -2157.4470, 29.6190, 181.6135), -- Posición para la animación
        broken = false,
        rewards = {
            {item = 'weapon_appistol', amount = 1},
            {item = 'weapon_pistol', amount = 1},
            {item = 'weapon_combatpistol', amount = 1},
            {item = 'weapon_stungun', amount = 1}
        }
    }
}

-- Coordenadas de las Estanterías de Munición
Config.Shelves = {
    {
        coords = vector4(812.2402, -2160.1841, 30.2977, 357.3769),
        animPos = vector4(812.4575, -2159.4573, 29.6190, 179.8150),
        robbed = false,
        rewards = {
            small = {
                {item = 'ammo-rifle', amount = 200, boxes = 4, prop = 'prop_ld_ammo_pack_02'}, -- 4 rojas x50
                {item = 'ammo-rifle', amount = 350, boxes = 7, prop = 'prop_ld_ammo_pack_01'}  -- 7 azules x50
            },
            large = {
                {item = 'ammo-45', amount = 100, boxes = 2, prop = 'prop_box_ammo03a'},
                {item = 'ammo-50', amount = 100, boxes = 2, prop = 'prop_box_ammo03a'},
                {item = 'ammo-rifle2', amount = 100, boxes = 2, prop = 'prop_box_ammo03a'}
            }
        }
    },
    {
        coords = vector4(810.7447, -2160.0200, 30.3868, 6.3928),
        animPos = vector4(810.5783, -2159.4297, 29.6190, 175.5493),
        robbed = false,
        rewards = {
            small = {
                {item = 'ammo-shotgun', amount = 150, boxes = 3, prop = 'prop_ld_ammo_pack_02'}, -- 3 rojas x50
                {item = 'ammo-rifle', amount = 100, boxes = 2, prop = 'prop_ld_ammo_pack_01'},  -- 2 azules x50
                {item = 'ammo-9', amount = 250, boxes = 5, prop = 'prop_ld_ammo_pack_03'}       -- 5 verdes x50
            },
            large = {
                {item = 'ammo-45', amount = 50, boxes = 1, prop = 'prop_box_ammo03a'},
                {item = 'ammo-50', amount = 50, boxes = 1, prop = 'prop_box_ammo03a'},
                {item = 'ammo-rifle2', amount = 50, boxes = 1, prop = 'prop_box_ammo03a'}
            }
        }
    },
    {
        coords = vector4(807.8196, -2160.2207, 30.2338, 349.7785),
        animPos = vector4(808.5533, -2159.4248, 29.6190, 183.0626),
        robbed = false,
        rewards = {
            small = {
                {item = 'ammo-shotgun', amount = 200, boxes = 4, prop = 'prop_ld_ammo_pack_02'}, -- 4 rojas x50
                {item = 'ammo-rifle', amount = 150, boxes = 3, prop = 'prop_ld_ammo_pack_01'},  -- 3 azules x50
                {item = 'ammo-9', amount = 250, boxes = 5, prop = 'prop_ld_ammo_pack_03'}       -- 5 verdes x50
            },
            large = {} -- Sin cajas grandes
        }
    }
}

-- Coordenadas de la Caja Registradora
Config.CashRegister = {
    coords = vector4(808.9313, -2158.3918, 30.7590, 287.7308),
    animPos = vector4(808.8548, -2159.2068, 29.6190, 6.8015),
    robbed = false,
    minReward = 5000,
    maxReward = 15000
}

-- Tiempos de Cooldown (en minutos)
Config.RobberyCooldown = 60 -- Tiempo antes de poder robar de nuevo el ammunation

-- Textos Configurables
Config.Texts = {
    -- NPC de inicio
    npcInteract = 'Presiona ~INPUT_CONTEXT~ para hablar con el informante',
    npcDialogue = '¿Quieres información sobre el Ammunation? Te costará iniciar el trabajo...',
    
    -- Errores
    notEnoughPolice = 'No hay suficientes policías en servicio (%s/%s)',
    robberyInProgress = 'Ya hay un robo en progreso en este Ammunation',
    robberyCooldown = 'Este Ammunation fue robado recientemente, espera un poco',
    tooFarFromRobbery = 'Estás demasiado lejos del robo activo',
    alreadyRobbed = 'Esto ya ha sido robado',
    
    -- Vitrinas
    showcaseInteract = 'Presiona ~INPUT_CONTEXT~ para romper la vitrina',
    breakingShowcase = 'Rompiendo vitrina...',
    showcaseBroken = 'Has roto la vitrina y obtenido los objetos',
    
    -- Estanterías
    shelfInteract = 'Presiona ~INPUT_CONTEXT~ para robar la munición',
    robbingShelf = 'Robando munición...',
    shelfRobbed = 'Has robado toda la munición de esta estantería',
    
    -- Caja registradora
    registerInteract = 'Presiona ~INPUT_CONTEXT~ para robar la caja registradora',
    robbingRegister = 'Robando caja registradora...',
    registerRobbed = 'Has robado $%s de dinero negro',
    
    -- Inicio del robo
    robberyStarted = 'El robo al Ammunation ha comenzado',
    
    -- Alerta policial
    policeAlertTitle = 'Robo en Ammunation',
    policeAlertMessage = 'Se está produciendo un robo en el Ammunation de Cypress Flats',
    
    -- Finalización
    robberyCompleted = 'El robo ha sido completado',
}

-- Configuración de Animaciones
Config.Animations = {
    breaking = { -- Para romper vitrinas
        dict = 'missheist_jewel',
        anim = 'smash_case',
        duration = 2000 -- 2 segundo
    },
    robbing = { -- Para robar estanterías y cajas
        dict = 'anim@heists@ornate_bank@grab_cash_heels',
        anim = 'grab',
        duration = 1500 -- 1.5 segundo por caja
    },
    register = { -- Para robar caja registradora
        dict = 'oddjobs@shop_robbery@rob_till',
        anim = 'loop',
        duration = 5000 -- 5 segundos
    }
}
