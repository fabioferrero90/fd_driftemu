local QBCore = exports['qb-core']:GetCoreObject()
Config = {}

-- GENERAL CONFIG
Config.chipItem = "emulatore"
Config.chipInstallTime = 5000
Config.changeDriftMode = 131 --LSHIFT - X ON PAD
Config.vehicleClassWhitelist = {0, 1, 2, 3, 4, 5, 6, 7, 9, 12}
Config.alerttype = 'qb'

-- NOTIFICATION SYSTEM
function driftalerts(text, notiftype)
    if Config.alerttype == 'qb' then
        TriggerEvent("QBCore:Notify", text, notiftype)
    else 
        lib.notify({
            title = "Emulatore Drift",
            description = text,
            type = notiftype
        })
	end
end