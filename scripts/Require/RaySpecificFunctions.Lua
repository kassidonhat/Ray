local anim = require('openmw.animation')
local core = require('openmw.core')
local RayEffects = require('scripts.enums.RayEffectsList')
local types = require('openmw.types')
local self = require('openmw.self')
local storage = require('openmw.storage')
local async = require('openmw.async')
local RequireBuilder = require('scripts.Require.RequireBuilder')




--========================================================================================================================================================================================================
--settings 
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






--====================================================================================================
--this checks if the spell start firing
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
--this checks if the spell firing event needs to be sent again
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
--this handles the spell Parsing
--====================================================================================================
local function RaySpellParse(passedTable,funcTablePassed)

    

	
	
	-- Find the Spell
	local SpellID = passedTable.SelectedSpellID
	local SpellVar = core.magic.spells.records[SpellID]
	local FirstPassCheck = 0

	-- go through the effects and get all of the info and data we're going to use
	for key, effect in ipairs(SpellVar.effects) do

        -- for the first ray spell we find, we grab all the important stuff
		if RayEffects[SpellVar.effects[key].id] and FirstPassCheck == 0 then
			
			-- these varibles are just nice for read-ability
			local effectsID = SpellVar.effects[key].id
			local effectHere = core.magic.effects.records[effectsID]
			
			-- spell assets
			passedTable["SizeOfArea"] = SpellVar.effects[key].area
			passedTable["AreaSoundLocal"] = core.magic.effects.records[effectsID].areaSound
			passedTable["projectileModel"] = types.Weapon.records[effectHere.bolt].model 
			passedTable["AreaModel"] = types.Static.records[effectHere.areaStatic].model
			passedTable["ParticleForVFX"] = core.magic.effects.records[effectsID].particle
            passedTable["ProjectileObjectID"] = 'emptymodelprojectile'
            passedTable["DamageObjectID"] = 'emptymodelprojectile'

            -- spell info 
            passedTable["CasterObject"] = self
            passedTable["maxTime"] = 4
            passedTable["SpellID"] = SpellID
            passedTable["SpellCost"] = SpellVar.cost
            passedTable["ScriptAddedToProjectile"] = "scripts/EventBuilders/ObjectEventBuilder.Lua"

            -- add the mod settings
            passedTable.AnimationReleaseT = AnimationReleaseT
            passedTable.Cost_SCALE = Cost_SCALE
            passedTable.FIRE_RATE = FIRE_RATE

            -- Build Scripts  
            passedTable["#PlayerLogic#"]=BuildScripts:get("RayPlayerLogic")
            passedTable["#ProjectileObject#"]=BuildScripts:get("ProjectileObject")
            passedTable["#GlobalSpawnProjectile#"]=BuildScripts:get("GlobalSpawnProjectile")
            passedTable["#GlobalMoveProjectile#"]=BuildScripts:get("GlobalMoveProjectile")
            passedTable["#GlobalRemoveProjectile#"]=BuildScripts:get("GlobalRemoveProjectile")
            passedTable["#GlobalImpactVFXScript#"]=BuildScripts:get("GlobalImpactVFXScript")


			-- We only grab the first one even though technically you could have two different ray effects.
			FirstPassCheck = 1

		end
		
        -- Get any additional ray spell effects on the spell
        -- essentially let's the player apply different ray damge types on one spell
		if RayEffects[SpellVar.effects[key].id] then
			passedTable['CustomEffect'..SpellVar.effects[key].id] = SpellVar.effects[key].id
		end
		
	end

	return passedTable
end




return {RaySpellParse = RaySpellParse,
        RayAnimationCheck = RayAnimationCheck,
        RayFireTheEventBasedOnFireRate = RayFireTheEventBasedOnFireRate
    }