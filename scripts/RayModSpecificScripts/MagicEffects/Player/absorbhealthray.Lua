
local async = require('openmw.async')
local storage = require('openmw.storage')
local GeneralMagicEffectsFunctions = require('scripts.TaoinsScriptingResources.Require.GeneralMagicEffectsFunctions')




local MOD_ID = "Ray"
local settingsKey = "SettingsPlayer" .. MOD_ID
local settings = storage.playerSection(settingsKey)

local SCALE_FACTOR = settings:get("DamageScaleMultiplierForRays")
local function updateSCALE_FACTOR(_, key)
    if key == "DamageScaleMultiplierForRays" then
        SCALE_FACTOR = settings:get("DamageScaleMultiplierForRays")
    end
end
settings:subscribe(async:callback(updateSCALE_FACTOR))


local function ApplyAbsorbHealthray(CurrentSpellEffect,SpellPacket)
				SpellPacket.DamageThisFrame = CurrentSpellEffect.magnitudeThisFrame*SCALE_FACTOR
				SpellPacket = GeneralMagicEffectsFunctions.GenMagicDamageAdjust(SpellPacket)
				GeneralMagicEffectsFunctions.ApplyDamage(SpellPacket)
				GeneralMagicEffectsFunctions.ApplyHealingForAbsorbHealth(SpellPacket)
end

GeneralMagicEffectsFunctions.InitializeMagicEffectsHandler('absorbhealthray',ApplyAbsorbHealthray)



