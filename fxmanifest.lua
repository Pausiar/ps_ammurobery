fx_version 'cerulean'
game 'gta5'

author 'PS Scripts'
description 'Ammunation Robbery System for ESX'
version '1.0.0'

shared_scripts {
    '@es_extended/imports.lua',
    'config.lua'
}

client_scripts {
    'client/*.lua'
}

server_scripts {
    'server/*.lua'
}

dependencies {
    'es_extended',
    'ox_target',
    'origen_police'
}
