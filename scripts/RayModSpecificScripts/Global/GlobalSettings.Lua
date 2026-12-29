
local storage = require('openmw.storage')

local MOD_ID = "RayGlobal"
local settingsKey = "Settings" .. MOD_ID
local settings = storage.globalSection(settingsKey)
local async = require('openmw.async')

local function RayGlobalSettings(SettingsPacket)
    
    settings:set('FireRateForRays' , SettingsPacket.FIRE_RATE)
    settings:set('DamageScaleMultiplierForRays' , SettingsPacket.SCALE_FACTOR)
    settings:set('CostScaleMultiplierForRays' , SettingsPacket.Cost_SCALE)
    
end





--=============================================================================================================================================
-- Engine Handlers
--=============================================================================================================================================
return{
	
    eventHandlers = {
        RayGlobalSettings = RayGlobalSettings

    }
	
}