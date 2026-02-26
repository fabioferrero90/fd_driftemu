local QBCore = exports['qb-core']:GetCoreObject()
local isChiped = {}
local removeItem = function(PlayerPed, item, amount)
    return PlayerPed.Functions.RemoveItem(item, amount)
end

-- THREAD FOR CHECKING IF VEHICLE IS CHIPPED
CreateThread(function()
    Wait(1000)
    MySQL.query('SELECT plate FROM emulatoredrift', { }, function(result)
            if #result > 0 then
            for i=1, #result do
                isChiped[result[i].plate] = true
            end
        end
    end)
end)

-- CREATE CALLBACK FOR CHECKING IF VEHICLE IS CHIPPED
QBCore.Functions.CreateCallback('emulatoredrift:isChiped', function(source, cb, plate)
    cb(isChiped[plate])
end)

-- CREATE USEABLE ITEM FOR ADDING DRIFT EMULATOR CHIP
QBCore.Functions.CreateUseableItem(Config.chipItem, function(source, item)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player.PlayerData.job.type ~= "mech" then TriggerClientEvent("QBCore:Notify", source, "Non hai le competenze per usare questa roba!") return end
    TriggerClientEvent('emulatoredrift:chipAddClient', source)
end)

-- ADD DRIFT EMULATOR CHIP TO VEHICLE
RegisterNetEvent('emulatoredrift:chipAdd', function(plate)
    local src = source
    local PlayerPed = QBCore.Functions.GetPlayer(src)
    if PlayerPed then
        removeItem(PlayerPed, Config.chipItem, 1)
        isChiped[plate] = true
        MySQL.insert('INSERT INTO emulatoredrift (plate) VALUES (@plate)',{
            ['plate'] = plate
        })
    end
end)

-- REMOVE DRIFT EMULATOR CHIP FROM VEHICLE
RegisterNetEvent('emulatoredrift:chipRemove', function(plate)
    isChiped[plate] = nil
    MySQL.query("DELETE FROM emulatoredrift WHERE plate=@plate", {
        ['@plate'] = plate,
    })
end)
