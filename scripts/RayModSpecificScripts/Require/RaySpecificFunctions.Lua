local anim = require('openmw.animation')
local core = require('openmw.core')
local RayEffects = require('scripts.RayModSpecificScripts.enums.RayEffectsList')
local types = require('openmw.types')
local self = require('openmw.self')
local storage = require('openmw.storage')
local async = require('openmw.async')
local RequireBuilder = require('scripts.TaoinsScriptingResources.Require.RequireBuilder')
local BasicSpellFuncs = require('scripts.TaoinsScriptingResources.Require.BasicSpellFunctions')



--========================================================================================================================================================================================================
-- 
-- settings 
-- 
--========================================================================================================================================================================================================
local MOD_ID = "Ray"
local settingsKey = "SettingsPlayer" .. MOD_ID
local settings = storage.playerSection(settingsKey)
local BuildScriptsKey = "BuildScripts" .. MOD_ID
local BuildScripts = storage.globalSection(BuildScriptsKey)

local Cost_SCALE = settings:get("CostScaleMultiplierForRays")
local function updateSCALE_FACTOR(_, key)
    if key == "CostScaleMultiplierForRays" then
        Cost_SCALE = settings:get("CostScaleMultiplierForRays")
		print(Cost_SCALE)
    end
end
settings:subscribe(async:callback(updateSCALE_FACTOR))



local FIRE_RATE = settings:get("FireRateForRays")
local function updateFIRE_RATE(_, key)
    if key == "FireRateForRays" then
        FIRE_RATE = settings:get("FireRateForRays")
		print(FIRE_RATE)
    end
end
settings:subscribe(async:callback(updateFIRE_RATE))


local AnimationReleaseT = settings:get("AnimationReleaseTiming")
local function updateAnimationReleaseTiming(_, key)
    if key == "AnimationReleaseTiming" then
        AnimationReleaseT = settings:get("AnimationReleaseTiming")
		print(AnimationReleaseT)
    end
end
settings:subscribe(async:callback(updateAnimationReleaseTiming))


local SCALE_FACTOR = settings:get("DamageScaleMultiplierForRays")
local function updateSCALE_FACTOR(_, key)
    if key == "DamageScaleMultiplierForRays" then
        SCALE_FACTOR = settings:get("DamageScaleMultiplierForRays")
    end
end
settings:subscribe(async:callback(updateSCALE_FACTOR))





--========================================================================================================================================================================================================
-- 
-- Build script functions
-- 
--========================================================================================================================================================================================================


--====================================================================================================
-- this checks if the spell start firing
--====================================================================================================
local function RayAnimationCheck(passedTable,funcTablePassed)
    

    -- This is so the requireBuilder can nest the functions in the right nest table
    if passedTable == "Node" then return "RayAnimationCheckNode" end
        

    -- We check if the animation is playing
    local castState = anim.getCompletion(self, 'raycast')
    if castState == nil then
        castState = 0
    end


    -- then we check if the animation is far enough along to let the rest of the spell logic run
    if castState ~= 0 or anim.isPlaying(self, 'raycastloop') then
        if castState > passedTable.AnimationReleaseT or anim.isPlaying(self, 'raycastloop') then    
            
            --here's were we access that nest table we sent the nodeID out for earlier
            RequireBuilder.CallOrParse(funcTablePassed["RayAnimationCheckNode"],passedTable,funcTablePassed)

        end
    end

    return passedTable
end


--====================================================================================================
-- this is the event that loops the player logic
-- we register it as an async so we can run it with a timer
--====================================================================================================
local function RayEventFire(passedTable)
    

    passedTable["EventScript"] = 'PlayerLogic'
    self:sendEvent('PlayerEventBulider', passedTable)
end
local RayEventFireAsync = async:registerTimerCallback('RayEventFire', RayEventFire)


--====================================================================================================
-- this checks if the spell firing event needs to be sent again
--====================================================================================================
local function RayFireTheEventBasedOnFireRate(passedTable,funcTablePassed) 
    
    -- make sure the player is still casting the spell
    if anim.isPlaying(self, 'raycastloop') or anim.isPlaying(self, 'raycast') then

        -- start the timer to loop the logic again
        async:newSimulationTimer(passedTable.FIRE_RATE, RayEventFireAsync, passedTable)
    end

    return passedTable
end







--====================================================================================================
-- this handles the spell Parsing
--====================================================================================================

-- introduce the information specific to the ray spell
local RaySpellInfoTable ={}

-- add the projectile lifetime and projectile script
RaySpellInfoTable["maxTime"] = 4
RaySpellInfoTable["ScriptAddedToProjectile"] = "scripts/TaoinsScriptingResources/EventBuilders/ObjectEventBuilder.Lua"


-- add the mod settings
RaySpellInfoTable.AnimationReleaseT = AnimationReleaseT
RaySpellInfoTable.Cost_SCALE = Cost_SCALE
RaySpellInfoTable.FIRE_RATE = FIRE_RATE

-- Build Scripts  
RaySpellInfoTable["#PlayerLogic#"]=BuildScripts:get("RayPlayerLogic")
RaySpellInfoTable["#ProjectileObject#"]=BuildScripts:get("ProjectileObject")
RaySpellInfoTable["#GlobalSpawnProjectile#"]=BuildScripts:get("GlobalSpawnProjectile")
RaySpellInfoTable["#GlobalMoveProjectile#"]=BuildScripts:get("GlobalMoveProjectile")
RaySpellInfoTable["#GlobalRemoveProjectile#"]=BuildScripts:get("GlobalRemoveProjectile")
RaySpellInfoTable["#GlobalImpactVFXScript#"]=BuildScripts:get("GlobalImpactVFXScript")


-- send the additional info into the spell parse init to create the spell parse function for ray spells
local RaySpellParse = BasicSpellFuncs.SpellParseInit(RayEffects,RaySpellInfoTable)



return {RaySpellParse = RaySpellParse,
        RayAnimationCheck = RayAnimationCheck,
        RayFireTheEventBasedOnFireRate = RayFireTheEventBasedOnFireRate
    }