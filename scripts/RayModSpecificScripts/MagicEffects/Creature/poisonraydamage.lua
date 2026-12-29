
local async = require('openmw.async')
local storage = require('openmw.storage')
local GeneralMagicEffectsFunctions = require('scripts.TaoinsScriptingResources.Require.GeneralMagicEffectsFunctions')




local MOD_ID = "RayGlobal"
local settingsKey = "Settings" .. MOD_ID
local settings = storage.globalSection(settingsKey)

local SCALE_FACTOR = settings:get("DamageScaleMultiplierForRays")
local function updateSCALE_FACTOR(_, key)
    if key == "DamageScaleMultiplierForRays" then
        SCALE_FACTOR = settings:get("DamageScaleMultiplierForRays")
    end
end
settings:subscribe(async:callback(updateSCALE_FACTOR))


local function ApplyPoisonRayDamage(CurrentSpellEffect,SpellPacket)
				SpellPacket.DamageThisFrame = CurrentSpellEffect.magnitudeThisFrame*SCALE_FACTOR
				SpellPacket = GeneralMagicEffectsFunctions.PoisonMagicDamageAdjust(SpellPacket)
				GeneralMagicEffectsFunctions.ApplyDamage(SpellPacket)
			
end

GeneralMagicEffectsFunctions.InitializeMagicEffectsHandler('poisonraydamage',ApplyPoisonRayDamage)


