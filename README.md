# PS Ammunation Robbery

Script de robo a Ammunation para FiveM en ESX.

## Características

- Sistema de robo completo para el Ammunation de Cypress Flats
- Verificación de policías en servicio (configurable)
- Sistema de área: solo jugadores dentro del radio pueden participar
- NPC informante para iniciar el robo
- Robo de vitrinas con armas
- Robo de estanterías de munición (cajas pequeñas y grandes)
- Robo de caja registradora con dinero negro
- Alertas automáticas a la policía
- Sistema de cooldown configurable
- Todos los textos configurables desde config.lua
- Blip opcional en el mapa

## Requisitos

- ESX Legacy
- ox_target
- origen_police (para verificación de policías y alertas)
- progressbar (opcional, para barras de progreso)

## Instalación

1. Copia la carpeta `ps_ammurobery` en tu carpeta de resources
2. Añade `ensure ps_ammurobery` a tu server.cfg
3. Añade los siguientes items a tu base de datos (si no los tienes):
   - `ammo-rifle`
   - `ammo-9`
   - `ammo-shotgun`
   - `ammo-45`
   - `ammo-50`
   - `ammo-rifle2`
   - `black_money` 
   (deberían estar por defecto)

## Configuración

Todos los parámetros del script se pueden modificar en `config.lua`:

- **MinPolice**: Número mínimo de policías en servicio (por defecto: 4)
- **PoliceJob**: Nombre del job de policía (por defecto: 'police')
- **RobberyRadius**: Radio en metros para participar (por defecto: 25.0)
- **RobberyCooldown**: Tiempo de espera entre robos en minutos (por defecto: 60)
- **EnableBlip**: Activar/desactivar blip en el mapa
- **NPCStart**: Coordenadas y modelo del NPC informante
- **Texts**: Todos los textos y notificaciones del script

## Ubicaciones

### NPC Informante
- Coordenadas: 990.8074, -1660.4884, 29.4649

### Ammunation a Robar
- Coordenadas: 812.5809, -2154.2451, 29.6190

### Vitrinas (2)
1. Vitrina 1: Cuchillos y porras
2. Vitrina 2: Pistolas y taser

### Estanterías de Munición (3)
Cada estantería tiene cajas pequeñas (rojas, azules, verdes) y cajas grandes.

### Caja Registradora
Recompensa: 5,000 - 15,000 dinero negro

## Recompensas

### Vitrinas
**Vitrina 1:**
- 3x Cuchillo (weapon_knife)
- 3x Porra (weapon_nightstick)

**Vitrina 2:**
- 1x Pistola AP (weapon_appistol)
- 1x Pistola (weapon_pistol)
- 1x Pistola de combate (weapon_combatpistol)
- 1x Taser (weapon_stungun)

### Estanterías
**Por caja:**
- Azul pequeña: 50x ammo-rifle
- Verde pequeña: 50x ammo-9
- Roja pequeña: 50x ammo-shotgun
- Grande: 50x ammo-45, 50x ammo-50, 50x ammo-rifle2

## Comandos

### /resetammurobery
Reinicia el estado del robo (solo administradores).

## Mecánicas

1. **Inicio**: Habla con el NPC informante en las coordenadas especificadas
2. **Verificación**: El script verifica que haya suficientes policías
3. **Área**: Solo jugadores dentro del radio pueden interactuar
4. **Alerta**: Se envía automáticamente una alerta a la policía
5. **Robo**: Los jugadores pueden robar vitrinas, estanterías y caja registradora
6. **Cooldown**: Después de completar el robo, hay un tiempo de espera

## Soporte

Para reportar bugs o solicitar características, contacta con el desarrollador.

## Créditos

Desarrollado por PS Scripts
