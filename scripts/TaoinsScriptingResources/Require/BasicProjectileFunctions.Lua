

--====================================================================================================================================================================================================
-- imports
--====================================================================================================================================================================================================
local self = require('openmw.self')
local core = require('openmw.core')
local nearby = require('openmw.nearby')
local async = require('openmw.async')
local util = require('openmw.util')
local RequireBuilder = require('scripts.TaoinsScriptingResources.Require.RequireBuilder')





--=============================================================================================================================================
-- Adds a timer to the projectile
--=============================================================================================================================================

local function ProjectileTimer(PassedTable,funcTablePassed)

    -- this is for safety
    if self:isValid() == false then return {} end
    
    -- adds the start time on the first run
	if PassedTable['StartTime'] == nil then PassedTable['StartTime'] = core.getSimulationTime() end
    
    -- get the difference between the start time and the current time 
    -- to see how long the projectile has existed
    PassedTable['ProjectileTimer'] = core.getSimulationTime()-PassedTable['StartTime']
    
    return PassedTable
end





--=============================================================================================================================================
-- Fires the event to remove the projectile and script attached to the projectile
--=============================================================================================================================================

local function RemovalFunction(PassedTable,funcTablePassed)

    --Sends the event to remove the object
    PassedTable["EventScript"] ='GlobalRemoveProjectile'
    core.sendGlobalEvent('GlobalEventBulider',PassedTable)
    
    -- this is for safety
    if self:isValid() == false then return {} end

    return PassedTable
end







--=============================================================================================================================================
-- Sets delete the projectile when it's been around long enough
--=============================================================================================================================================
local function ProjectileLifeTimeHandler(PassedTable,funcTablePassed)

    if PassedTable == "Node" then return "ProjectileLifeTimeHandlerNode" end

    ProjectileTimer(PassedTable,funcTablePassed)

    if PassedTable['ProjectileTimer'] > PassedTable["maxTime"] then

        RequireBuilder.CallOrParse(funcTablePassed["ProjectileLifeTimeHandlerNode"],PassedTable,funcTablePassed)
    
    end

    return PassedTable
end







--=============================================================================================================================================
-- Moves the projectile position forward
--=============================================================================================================================================

local function MoveProjectileForwardFunction(PassedTable,funcTablePassed)


    -- this is for safety
    if self:isValid() == false then return {} end

    -- as much as adding this function here goes against the structure philosophy a bit,
    -- I can't imagine a scenerio where I'm adding this function without using a timer
    -- (without the timer the vfx and projectile don't match up) 
    ProjectileTimer(PassedTable,funcTablePassed)
    

    --send the event to move the projectile forward, also sends the info to spawn the vfx
    if  PassedTable['ProjectileTimer'] > 0.5 then
        PassedTable.ProjectilePostion = PassedTable.ProjectilePostion +  (PassedTable.DirectionPassed*20)
        PassedTable["EventScript"] ='GlobalMoveProjectile'
        core.sendGlobalEvent('GlobalEventBulider',PassedTable)				
            
    end

    return PassedTable
end






--=============================================================================================================================================
-- Hit detection Function, it casts a small ray and checks if anything is in the way of said ray
--=============================================================================================================================================
local function hitDetectFunction(PassedTable,funcTablePassed)

    if PassedTable == "Node" then return "hitDetectFunctionNode" end



    -- These make sure we don't try to hit detect twice and accidently double hit someone
    -- aswell as not trying to hit detect after the projectile has been deleted
    if PassedTable.HitDetectedSwitch then return PassedTable end
    if self:isValid() == false then return {} end


    -- here is the hit detection, sort of, it's a rendering ray,
    -- which means it can hit anything and give a return.
    -- we have to do this if we wan't to incorporate area
    local adjustedRayPostition = PassedTable.ProjectilePostion+ util.vector3(0, 0, -100)
    local rayC = nearby.castRay(adjustedRayPostition, 
                                adjustedRayPostition+(PassedTable.DirectionPassed*20), 
                                {
                                    ignore={self,PassedTable.CasterObject},
                                    collisionType=nearby.COLLISION_TYPE.Default
                                }
                        )

    if self:isValid() == false then return PassedTable end
    if PassedTable.HitDetectedSwitch then return PassedTable end
    if rayC.hit then
        
        PassedTable.HitDetectedSwitch = true
        RequireBuilder.CallOrParse(funcTablePassed["hitDetectFunctionNode"],PassedTable,funcTablePassed)


    end


    return PassedTable
end






--=============================================================================================================================================
-- This is the callback for hit detection, we're using this because we have to use the async version of cast rendering ray.
-- We'd have to use onFrame for normal cast rendering ray, and onFrame broke the whole script
--=============================================================================================================================================
local function AreaHitDetectFunction(PassedTable,funcTablePassed)

    -- This is so the requireBuilder can nest the functions in the right nest table
    if PassedTable == "Node" then return "AreaHitDetectFunctionNode" end

    -- this makes sure we don't fire this twice, or fire after deletion
    if self:isValid() == false then return {} end
    if PassedTable.AreaHitDetectFired then return PassedTable end
    PassedTable.AreaHitDetectFired = true

    -- this stops the projectile immediately
    -- might have to change after we switch to event based model
    PassedTable.ForceStopProjectile = true

	-- Define bounding box
	local halfOfASideOfTheBoundingBox = PassedTable.SizeOfArea*(1/3.28084)*70
	-- local ProjectileminPos = PassedTable.ProjectilePostion + util.vector3(-halfOfASideOfTheBoundingBox, -halfOfASideOfTheBoundingBox, -halfOfASideOfTheBoundingBox)
	-- local ProjectilemaxPos = PassedTable.ProjectilePostion + util.vector3(halfOfASideOfTheBoundingBox, halfOfASideOfTheBoundingBox, halfOfASideOfTheBoundingBox)


	-- VFX and SFX
	PassedTable["ImpactVFXPostion"] = PassedTable.ProjectilePostion + util.vector3(0, 0, -halfOfASideOfTheBoundingBox)
    PassedTable["EventScript"] = 'GlobalImpactVFXScript'
    core.sendGlobalEvent('GlobalEventBulider',PassedTable)

    -- core.sendGlobalEvent('SpawnSpellArea', PassedTable)

	-- if PassedTable.AreaSoundLocal == nil then
	-- 	PassedTable.AreaSoundLocal = 'destruction area'
	-- end
	-- core.sound.playSound3d(PassedTable.AreaSoundLocal, self)

--[[
	-- Get everyone in said bounding box
	local ActorsNearby = nearby.actors
	for i,k in ipairs(ActorsNearby) do
		local actorBox = k:getBoundingBox()
		local actorBoxCenter = actorBox.center
		local actorminPos = actorBoxCenter + util.vector3(-actorBox.halfSize.x, -actorBox.halfSize.y, -actorBox.halfSize.z)
		local actormaxPos = actorBoxCenter + util.vector3(actorBox.halfSize.x, actorBox.halfSize.y, actorBox.halfSize.z)


		if actormaxPos.x >= ProjectileminPos.x and actorminPos.x <= ProjectilemaxPos.x and
		   actormaxPos.y >= ProjectileminPos.y and actorminPos.y <= ProjectilemaxPos.y and
		   actormaxPos.z >= ProjectileminPos.z and actorminPos.z <= ProjectilemaxPos.z and k ~= PassedTable.CasterObject then

			--For each actor found in the area, fire the hit target event in the global script
			PassedTable["Target"] = k
			core.sendGlobalEvent('HitTargetWithSpell', PassedTable)
		end
	end
]]
	
    -- fire the node, this is where projectile removal is commonly inserted
    RequireBuilder.CallOrParse(funcTablePassed["AreaHitDetectFunctionNode"],PassedTable,funcTablePassed)

    return PassedTable

end




--====================================================================================================
-- this loops the program for the projectile
-- it'll loop until it gets stopped by time running out or hitting something
--====================================================================================================
local function ProjectileLoopingFunc(PassedTable,funcTablePassed) 

    if self:isValid() == false then return {} end

    
    PassedTable["EventScript"] = 'ProjectileObject'
    PassedTable["ProjectileObject"]:sendEvent('ObjectEventBuilder', PassedTable)

    return PassedTable
end





return {MoveProjectileForwardFunction =MoveProjectileForwardFunction,
        hitDetectFunction = hitDetectFunction,
        AreaHitDetectFunction = AreaHitDetectFunction,
        ProjectileLifeTimeHandler = ProjectileLifeTimeHandler,
        RemovalFunction = RemovalFunction,
        ProjectileLoopingFunc = ProjectileLoopingFunc,
        ProjectileTimer = ProjectileTimer
    }













