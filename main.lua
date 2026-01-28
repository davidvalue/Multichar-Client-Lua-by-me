ESX = exports["es_extended"]:getSharedObject()

cam = nil
charPed = nil
opened = false


Citizen.CreateThread(function()
    TriggerServerEvent("ak4y-multicharacter:server:PlayerJoined")
end)

Citizen.CreateThread(function()
    while ESX == nil do 
        Citizen.Wait(100)
    end

    while true do
		Wait(1)
		if NetworkIsSessionStarted() then
            exports.spawnmanager:setAutoSpawn(false)
			TriggerEvent('ak4y-multicharacter:client:chooseCharX')
			return
		end
	end
end)

-- Functions

function skyCam(bool)
    if bool then
        SetTimecycleModifier('default')
        DoScreenFadeIn(1000)
        FreezeEntityPosition(PlayerPedId(), false)
        cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", AK4Y.CamCoords.x, AK4Y.CamCoords.y, AK4Y.CamCoords.z, 0.0 ,0.0, AK4Y.CamCoords.w, 60.00, false, 0)
        SetCamActive(cam, true)
        RenderScriptCams(true, false, 1, true, true)
    else
        SetTimecycleModifier('default')
        SetCamActive(cam, false)
        DestroyCam(cam, true)
        RenderScriptCams(false, false, 1, true, true)
        FreezeEntityPosition(PlayerPedId(), false)
    end
end

function openCharMenu(bool)
    ESX.TriggerServerCallback("ak4y-multicharacter:server:GetNumberOfCharacters", function(result)
        local defaultOpenCharSlot = AK4Y.DefaultOpenCharSlot + result.addedCount
        if bool then 
            while not opened do 
                SetNuiFocus(bool, bool)
                SendNUIMessage({
                    action = "ui",
                    toggle = bool,
                    nChar = result.numOfChars,
                    enableDeleteButton = AK4Y.EnableDeleteButton,
                    defaultCharCount = AK4Y.MaxCharSlot,
                    mySlotCount = defaultOpenCharSlot,
                    translate = AK4Y.Translate,
                    tebexLink = AK4Y.TebexLink,
                })
                Wait(1000)
            end
        else
            SetNuiFocus(bool, bool)
        SendNUIMessage({
            action = "ui",
            toggle = bool,
            nChar = result.numOfChars,
            enableDeleteButton = AK4Y.EnableDeleteButton,
            defaultCharCount = AK4Y.MaxCharSlot,
            mySlotCount = defaultOpenCharSlot,
            translate = AK4Y.Translate,
            tebexLink = AK4Y.TebexLink,
        })
        end
        skyCam(bool)
    end)
end

RegisterNetEvent('ak4y-multicharacter:client:closeNUI', function()
    DeleteEntity(charPed)
    SetNuiFocus(false, false)
end)

RegisterNetEvent('ak4y-multicharacter:client:chooseCharX', function()
    ESX.PlayerLoaded = false
    ESX.PlayerData = {}
    SetNuiFocus(false, false)
	TriggerEvent('esx:loadingScreenOff')
    Wait(1000)
    local interior = GetInteriorAtCoords(AK4Y.Interior.x, AK4Y.Interior.y, AK4Y.Interior.z - 18.9)
    LoadInterior(interior)
    FreezeEntityPosition(PlayerPedId(), true)
    SetEntityCoords(PlayerPedId(), AK4Y.HiddenCoords.x, AK4Y.HiddenCoords.y, AK4Y.HiddenCoords.z)
    Wait(1500)
    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()
    openCharMenu(true)
end)

-- NUI Callbacks

RegisterNUICallback('closeUI', function(_, cb)
    openCharMenu(false)
    cb("ok")
end)

RegisterNUICallback('disconnectButton', function(_, cb)
    SetEntityAsMissionEntity(charPed, true, true)
    DeleteEntity(charPed)
    TriggerServerEvent('ak4y-multicharacter:server:disconnect')
    cb("ok")
end)

RegisterNUICallback('selectCharacter', function(data, cb)
    TriggerServerEvent('ak4y-multicharacter:server:loadUserData', data.cData, false)
    openCharMenu(false)
    DoScreenFadeOut(10)
    cb("ok")
end)

RegisterNUICallback('setupCharacters', function(_, cb)
    ESX.TriggerServerCallback("ak4y-multicharacter:server:setupCharacters", function(result)
        SendNUIMessage({
            action = "setupCharacters",
            characters = result
        })
        cb("ok")
    end)
end)

RegisterNUICallback('refreshCharacters', function(_, cb)
    ESX.TriggerServerCallback("ak4y-multicharacter:server:setupCharacters", function(result)
        SendNUIMessage({
            action = "refreshCharacters",
            characters = result
        })
        cb("ok")
    end)
end)

RegisterNUICallback('removeBlur', function(_, cb)
    SetTimecycleModifier('default')
    cb("ok")
end)


RegisterNUICallback('removeCharacter', function(data, cb)
    TriggerServerEvent('ak4y-multicharacter:server:deleteCharacter', data.license)
    DeletePed(charPed)
    opened = false
    TriggerEvent('ak4y-multicharacter:client:chooseCharX')
    cb("ok")
end)

local sendInputProtect = 0
RegisterNUICallback('sendInput', function(data, cb)
    if sendInputProtect < GetGameTimer() then 
        sendInputProtect = GetGameTimer() + 1500
        ESX.TriggerServerCallback("ak4y-multicharacter:sendInput", function(result)
            if result then 
                DeletePed(charPed)
                opened = false
                TriggerEvent('ak4y-multicharacter:client:chooseCharX')
            end
            cb(result)
        end, data)
    end
end)

RegisterNUICallback('started', function(_, cb)
    opened = true
end)