local SkillProgression = require('openmw.interfaces').SkillProgression
local types = require('openmw.types')
local core = require('openmw.core')
local self = require('openmw.self')
local util = require('openmw.util')
local camera = require('openmw.camera')
local RequireBuilder = require('scripts.TaoinsScriptingResources.Require.RequireBuilder')







--====================================================================================================
-- this handles the spell Parsing
--====================================================================================================

local function SpellParseInit(CustomEffectsTablePassed,AdditionalSpellInfoPassed)
    CustomEffectsTable = CustomEffectsTablePassed
    AdditionalSpellInfo = {}
    for key, value in pairs(AdditionalSpellInfoPassed) do
        AdditionalSpellInfo[key] = value
    end
    



    local function SpellParse(passedTable,funcTablePassed)


        
        
        -- Find the Spell
        local SpellID = passedTable.SelectedSpellID
        local SpellVar = core.magic.spells.records[SpellID]
        local FirstPassCheck = 0

        -- go through the effects and get all of the info and data we're going to use
        for key, effect in ipairs(SpellVar.effects) do

            -- for the first ray spell we find, we grab all the important stuff
            if CustomEffectsTable[SpellVar.effects[key].id] and FirstPassCheck == 0 then
                
                -- these varibles are just nice for read-ability
                local effectsID = SpellVar.effects[key].id
                local effectHere = core.magic.effects.records[effectsID]
                
                -- spell assets
                passedTable["SizeOfArea"] = SpellVar.effects[key].area
                passedTable["projectileModel"] = types.Weapon.records[effectHere.bolt].model 
                passedTable["ProjectileObjectID"] = 'emptymodelprojectile'
                passedTable["DamageObjectID"] = 'emptymodelprojectile'

                -- spell info 
                passedTable["CasterObject"] = self
                passedTable["SpellID"] = SpellID
                passedTable["cost"] = SpellVar.cost


                for key, value in pairs(AdditionalSpellInfo) do
                    passedTable[key] = value
                end

                -- passedTable["maxTime"] = 4
                -- passedTable["ScriptAddedToProjectile"] = "scripts/TaoinsScriptingResources/EventBuilders/ObjectEventBuilder.Lua"

                -- add the mod settings
                -- passedTable.AnimationReleaseT = AnimationReleaseT
                -- passedTable.Cost_SCALE = Cost_SCALE
                -- passedTable.FIRE_RATE = FIRE_RATE

                -- Build Scripts  
                -- passedTable["#PlayerLogic#"]=BuildScripts:get("RayPlayerLogic")
                -- passedTable["#ProjectileObject#"]=BuildScripts:get("ProjectileObject")
                -- passedTable["#GlobalSpawnProjectile#"]=BuildScripts:get("GlobalSpawnProjectile")
                -- passedTable["#GlobalMoveProjectile#"]=BuildScripts:get("GlobalMoveProjectile")
                -- passedTable["#GlobalRemoveProjectile#"]=BuildScripts:get("GlobalRemoveProjectile")
                -- passedTable["#GlobalImpactVFXScript#"]=BuildScripts:get("GlobalImpactVFXScript")


                -- We only grab the first one even though technically you could have two different ray effects.
                FirstPassCheck = 1

            end
            
        
            
        end

        return passedTable
    end


    return SpellParse
end




--========================================================================================================================================================================================================
--this handles the skill gain for custom spells
--========================================================================================================================================================================================================
local function SpellCastSkillGain(passedTable,funcTablePassed)
    -- check if we have a cost scale
    if(passedTable.Cost_SCALE == nil) then passedTable.Cost_SCALE = 1 end

    -- add skill points, adjusted with cost scale of course
	SkillProgression.skillUsed(passedTable.CustomEffectSchool, {useType = SkillProgression.SKILL_USE_TYPES.Spellcast_Success,scale=passedTable.Cost_SCALE })
    return passedTable
end



--========================================================================================================================================================================================================
--this sends a global event to spawn the projectile
--========================================================================================================================================================================================================
local function SendGlobalEventToSpawnProjectile(passedTable,funcTablePassed)

    passedTable["EventScript"] ='GlobalSpawnProjectile'
    core.sendGlobalEvent('GlobalEventBulider',passedTable)

    return passedTable
end





--========================================================================================================================================================================================================
--this handles the spell particles around the player for cutom spells
--========================================================================================================================================================================================================
local function playParticleAnimation(passedTable,funcTablePassed)

    -- get spell effect
	local SpellEffectForAnimation =  types.Actor.getSelectedSpell(self).effects[1]
	local mgef = core.magic.effects.records[SpellEffectForAnimation.id]

    -- Add vfx to actor
	self:sendEvent('AddVfx', {
	  model = types.Static.record(mgef.castStatic).model,
	  options = {
		vfxId = mgef.id,
		particleTextureOverride = mgef.particle,
		loop = false
	  }
	})


    return passedTable
end


--========================================================================================================================================================================================================
--this handles the sound
--========================================================================================================================================================================================================
local function playSpellSound(passedTable,funcTablePassed)


	if passedTable['soundtimer'] == nil then passedTable['soundtimer'] = core.getSimulationTime() end
    local spell = types.Actor.getSelectedSpell(self)
	local SpellSoundLocal=  core.magic.effects.records[spell.effects[1].id].castSound
	if SpellSoundLocal == nil then SpellSoundLocal = 'destruction cast' end

	if core.sound.isSoundPlaying(SpellSoundLocal, self) == true then
		if passedTable['soundtimer'] - core.getSimulationTime() > 0.05 then
			core.sound.playSound3d(SpellSoundLocal, self,{timeOffset = 0.6})
			passedTable['soundtimer'] = core.getSimulationTime() + 0.04
		end
		-- if passedTable['soundtimer'] <= 0.05 then
		-- 	passedData['soundtimer'] = passedData['soundtimer'] + passedData['timeCH']
		-- end
	end

	if core.sound.isSoundPlaying(SpellSoundLocal, self) == false then
		core.sound.playSound3d(SpellSoundLocal, self)
	end

	return passedTable
end






--========================================================================================================================================================================================================
--  This Handles the magicka cost for custom spells
--========================================================================================================================================================================================================
local function TakeMagickaFromPlayerLocal(passedTable,funcTablePassed)

    -- check if there is a cost scale set, there might not always be one
    -- seeing as I am planning on reusing some of these functions in other mods.
    -- If not set, set it equal to one
	local CostScalelocal = 1
    if passedTable.Cost_SCALE ~= nil then CostScalelocal = passedTable.Cost_SCALE end

    -- add the sparemagicka bucket, if it hasn't been done yet
    if passedTable.sparemagicka == nil then passedTable.sparemagicka = 0 end

    -- scale the spell cost before applying
    local magickaCost = (passedTable.cost or 1) * CostScalelocal



    --if the cost is less then 1 put it in our spare magic bucket, we'll subtract it when we get 1 whole magicka
    if magickaCost < 1 then
        passedTable.sparemagicka = passedTable.sparemagicka + magickaCost
    end
    
    -- if the cost is more then 1, round down, apply, and take the extra we rounded off and put it in the bucket
    if magickaCost >= 1 then
        -- Round the result for subtraction 
        local magickaCostInteger =math.floor(magickaCost)
        -- Reduce caster magicka
        types.Actor.stats.dynamic.magicka(self).current = types.Actor.stats.dynamic.magicka(self).current - magickaCostInteger
        -- Grab the magicka we rounded off and put in the bucket as well
        passedTable.sparemagicka = passedTable.sparemagicka+magickaCost-magickaCostInteger
    end

    --check the bucket, if it has enough, send it
    if passedTable.sparemagicka >= 1 then
        types.Actor.stats.dynamic.magicka(self).current = types.Actor.stats.dynamic.magicka(self).current - 1
        passedTable.sparemagicka = passedTable.sparemagicka-1
    end
    
    -- add magickaCost to the pass table
    passedTable.magickaCost = magickaCost
    return passedTable
end












--========================================================================================================================================================================================================
--this handles the direction the player is facing, and returns a vector3 of that direction
--========================================================================================================================================================================================================

local function getPlayerDirection(passedTable,funcTablePassed) 

    -- grab camera direction
    local directionOfCamera = camera.viewportToWorldVector(util.vector2(0.5,0.5))

    -- get just in front of player
    local StartingPositionAdjustmet = directionOfCamera*40

    local additionVector2 = directionOfCamera

    -- adjust the position slightly
    local pos = self.position + StartingPositionAdjustmet +util.vector3(0,0,200)

    -- add this info to the table and pass it back
    passedTable['ProjectilePostion'] = pos
    passedTable['DirectionPassed'] = additionVector2
    passedTable["CurrentplayerCell"] = self.cell.name
    return passedTable
end






--========================================================================================================================================================================================================
--this checks if the player has enough magicka to cast a spell, it does not take any magicka from the player, just checks if they have enough
--========================================================================================================================================================================================================


local function checkMagickaFunc(passedTable,funcTablePassed)

    -- node logic, for the build scripts
    if passedTable == "Node" then return "checkMagickaFuncNode" end

    -- Check magicka
    local magickaCost = (passedTable.cost or 1) * passedTable.Cost_SCALE
    if types.Actor.stats.dynamic.magicka(self).current >= magickaCost then 
        -- Player has enough magicka, continue with spell casting
        RequireBuilder.CallOrParse(funcTablePassed["checkMagickaFuncNode"],passedTable,funcTablePassed)
    end

end


return {
    SpellParseInit=SpellParseInit,
    TakeMagickaFromPlayerLocal = TakeMagickaFromPlayerLocal,
    SpellCastSkillGain = SpellCastSkillGain,
    playParticleAnimation = playParticleAnimation,
    playSpellSound = playSpellSound,
    getPlayerDirection = getPlayerDirection,
    checkMagickaFunc = checkMagickaFunc,
    SendGlobalEventToSpawnProjectile = SendGlobalEventToSpawnProjectile
}