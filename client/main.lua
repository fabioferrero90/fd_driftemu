local QBCore = exports['qb-core']:GetCoreObject()
local driftMode = false
local InProgress = false
local playerPed, playerCoords, inVehicle, playerVehicle, vehicleClass, driverSeat
local engines = {"engine", "engine_a", "bumper_f"}
local isChipped = false
local handleMods = {
	{"fInitialDragCoeff", 90.22},
	{"fDriveInertia", .31},
	{"fSteeringLock", 22},
	{"fTractionCurveMax", -1.1},
	{"fTractionCurveMin", -.4},
	{"fTractionCurveLateral", 2.5},
	{"fLowSpeedTractionLossMult", -.57}
}

-- MAIN THREAD
CreateThread( function()
    local sleep = 3000
	while true do
        playerPed = PlayerPedId()
        playerCoords = GetEntityCoords(playerPed)
        inVehicle = IsPedInAnyVehicle(playerPed, false)
        if inVehicle then
            sleep = 1000
            playerVehicle = GetVehiclePedIsIn(playerPed, false)
            vehiclePlate = GetVehicleNumberPlateText(playerVehicle)
            vehicleClass = GetVehicleClass(playerVehicle)
            driverSeat = GetPedInVehicleSeat(playerVehicle, -1) == playerPed
        else
            sleep = 3000
            playerVehicle, vehicleClass, driverSeat = 0, 0, 0
        end
        QBCore.Functions.TriggerCallback('emulatoredrift:isChiped', function(chiped)
            isChipped = chiped
        end, vehiclePlate)
        Wait(sleep)
    end
end)

-- THREAD FOR DRIFT MODE TOGGLE
CreateThread(function()
    sleep = 3000
	while true do
		Wait(sleep)
		if IsPedInAnyVehicle(PlayerPedId(), false) then
            sleep = 1
			if driverSeat and playerVehicle ~= 0 then
				if GetVehicleHandlingFloat(playerVehicle, "CHandlingData", "fDriveBiasFront") ~= 1 and IsVehicleOnAllWheels(playerVehicle) and IsControlJustReleased(0, Config.changeDriftMode) then
                    if isChipped then
                        if InProgress == false then
                            InProgress = true
                            ToggleDrift(playerVehicle)
                        else
                            driftalerts("Controlli disattivati!", 'error')
                        end
                    else
                        Wait(sleep)
                    end
                end
				if GetVehicleHandlingFloat(playerVehicle, "CHandlingData", "fInitialDragCoeff") < 90 then
					SetVehicleEnginePowerMultiplier(playerVehicle, 0.0)
				else
					if GetVehicleHandlingFloat(playerVehicle, "CHandlingData", "fDriveBiasFront") == 0.0 then
						SetVehicleEnginePowerMultiplier(playerVehicle, 190.0)
					else
						SetVehicleEnginePowerMultiplier(playerVehicle, 100.0)
					end
				end
            end
        else
            sleep = 3000
		end
	end
end)

--############################################################################################################################################################################

-- Add drift emulator chip
RegisterNetEvent("emulatoredrift:chipAddClient", function()
	if inVehicle then
        driftalerts("Non puoi farlo su questo veicolo!", 'error')
		return
    end

    local vehicle = GetClosestVehicle(playerCoords.x, playerCoords.y, playerCoords.z, 5.0, 0, 71)	
    if IsVehicleClassWhitelisted(GetVehicleClass(vehicle)) then
        local engine = nil
        for i=1, #engines do
            local getEngineIndex = GetEntityBoneIndexByName(vehicle, engines[i])
            if getEngineIndex ~= -1 then
                engine = getEngineIndex
                break
            end
        end
        if #(playerCoords - GetWorldPositionOfEntityBone(vehicle, engine)) <= 2.3 then
            if DoesEntityExist(vehicle) then
                TriggerServerEvent("emulatoredrift:chipAdd", GetVehicleNumberPlateText(vehicle))
                SetVehicleDoorOpen(vehicle, 4, 0, 0)
                TaskStartScenarioInPlace(playerPed, "PROP_HUMAN_BUM_BIN", 0, true)
                QBCore.Functions.Progressbar("drifttuner", "Installando...", Config.chipInstallTime, false, true, {
                    disableMovement = true,
                    disableCarMovement = true,
                    disableMouse = false,
                    disableCombat = true,
                }, {}, {}, {}, function() -- Done
                    Wait(2000)
                    driftalerts("Emulatore controlli installato", 'success')
                    ClearPedTasksImmediately(playerPed)
                    SetVehicleDoorShut(vehicle, 4, 0)
                end, function() -- Cancelled
                    exports["rpemotes"]:EmoteCommandStart("c", 0)
                end, "drifttuner")
            end
        else
            driftalerts("Sei troppo lontano dal motore!", 'error')
        end
    else
        driftalerts("Non puoi disattivare i controlli a questo veicolo!", 'error')
    end
end)

-- Toggle drift mode
function ToggleDrift(vehicle)
    local modifier = 1
    if GetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDragCoeff") > 90 then
        driftMode = true
        dtoggle = 'Riattivando'
        modifier = -1
    else 
        driftMode = false
        dtoggle = 'Disattivando'
    end  
    QBCore.Functions.Progressbar("driftmode", dtoggle.." i controlli ...", 2000, false, true, {
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true,
    }, {}, {}, {}, function() -- Done    
        for index, value in ipairs(handleMods) do
            SetVehicleHandlingFloat(vehicle, "CHandlingData", value[1], GetVehicleHandlingFloat(vehicle, "CHandlingData", value[1]) + value[2] * modifier)
            InProgress = false
        end   
        if driftMode then       
            -- PrintDebugInfo("stock")
            driftalerts("TCS, ABS, ESP sono ora attivi!  Drift Mode DISATTIVATA", 'success')
        else        
            -- PrintDebugInfo("drift")
            driftalerts("TCS, ABS, ESP sono disattivati! Drift Mode ATTIVA", 'success')
        end
    end, function()
        InProgress = false
        driftalerts("Procedura annullata.", 'error')
    end, "fa-solid fa-gear" )
end

-- DEBUG INFO
function PrintDebugInfo(mode)
	playerPed = PlayerPedId()
	local vehicle = GetVehiclePedIsIn(playerPed, false)
	print(mode)
	for index, value in ipairs(handleMods) do
		print(GetVehicleHandlingFloat(vehicle, "CHandlingData", value[1]))
	end
end

-- Check if vehicle class is whitelisted
function IsVehicleClassWhitelisted(vehicleClass)
	for index, value in ipairs(Config.vehicleClassWhitelist) do
		if value == vehicleClass then
			return true
		end
	end
	return false
end

--Drift Mod vehicle check (FOR POLICE INTEGRATION)
RegisterNetEvent('emulatoredrift:TuneStatus', function()
        local ped = PlayerPedId()
        local closestVehicle = GetClosestVehicle(GetEntityCoords(ped), 5.0, 0, 70)
        local plate = QBCore.Functions.GetPlate(closestVehicle)
        local vehModel = GetEntityModel(closestVehicle)
        turbo = IsToggleModOn(closestVehicle, 18)
        if vehModel ~= 0 then
            if turbo == 1 then
                driftalerts("Modifica alle performance rilevata.", 'success')
            else
                driftalerts("Nessuna modifica alle performance.", 'error')
            end
            QBCore.Functions.TriggerCallback('emulatoredrift:isChiped', function(chiped) 
                if chiped then
                    driftalerts("Emulatore controlli installato.", 'success')
                else
                    driftalerts("Nessun Emulatore installato.", 'error')
                end
            end, plate)
        else
            driftalerts("Nessun veicolo vicino", 'error')
        end
    end)