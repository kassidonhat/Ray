
--====================================================================================================================================================================================================
--  Imports
--====================================================================================================================================================================================================
local world = require('openmw.world')
local core = require('openmw.core')
local types = require('openmw.types')
local util = require('openmw.util')
local SpellCasting = require('openmw.interfaces').SpellCasting




--========================================
-- this function that fires the event to the program again
-- it had to be restated so that it could be accessed here 
-- (the other place it was made had non-global modules)
--========================================
local function GlobalProjectileEventFire(passedTable,funcTablePassed)
	
	-- set the event script that will be running inside the projectile object script
    passedTable["EventScript"] = 'ProjectileObject'

	-- send the event to the projectile object script with the table
	-- to start running the projectile logic
    passedTable["ProjectileObject"]:sendEvent('ObjectEventBuilder', passedTable)
end



--====================================================================================================================================
-- Spawn Projectile Logic
--====================================================================================================================================

local function SpawnProjectile(passedTable,funcTablePassed)
	--Here we make the projectile, add the script to it, and teleport it in front of the player
	

	-- create the projectile object
	local projectileObjectMade = world.createObject(passedTable.ProjectileObjectID)

	-- add the script that governs its behavior
	-- and pass it the table that has the information it needs
	projectileObjectMade:addScript(passedTable.ScriptAddedToProjectile, passedTable)

	-- actually place the projectile object in the world at a given position
	-- apparently, world.createObject does not do this
	projectileObjectMade:teleport(passedTable.CurrentplayerCell, passedTable.ProjectilePostion)
	
	-- add the projectile object to the table
	passedTable["ProjectileObject"] = projectileObjectMade

	-- return table
	return passedTable
end







--===============================================================================================================================================================================================================================================================================================================================================================
-- Remove Projectile Logic
--===============================================================================================================================================================================================================================================================================================================================================================

local function RemoveProjectile(passedTable,funcTablePassed)

	--protection, sometimes the hit detection script sends this event twice
	if not passedTable.ProjectileObject then
		print("Projectile not found")
		return
	end
	
	local function CanWeRemoveTheProjectile(proj)
		proj:remove()
	end
	--deletes the object and script, if it exists
	pcall(CanWeRemoveTheProjectile,passedTable.ProjectileObject)


	local function CanWeRemoveTheScript(passedTableTest)
		
		passedTableTest.ProjectileObject:removeScript(passedTableTest.ScriptAddedToProjectile)

	end

	pcall(CanWeRemoveTheScript,passedTable)


end






--====================================
-- Move Projectile Logic
--====================================
local function MoveProjectile(passedTable,funcTablePassed)

	--This string is how the game recoginizes what to delete with the vfx.remove function
	local SpellRemover = passedTable.ProjectileObject.id..'SpellRemover'	

	--this moves the projectile forward, and teleports it to the new position, this is done in a pcall because if the projectile is removed before this function is called, it will error out and break the script
	local function testTeleport(PassedDatap) PassedDatap.ProjectileObject:teleport(PassedDatap.ProjectileObject.cell,PassedDatap.ProjectilePostion) end
	local protectHolder = pcall(testTeleport,passedTable)
    

	--this all handles the removal of the last vfx position and the addition of the new vfx position
	local function removeTheVFX(vfxId) world.vfx.remove(vfxId) end
	if pcall(removeTheVFX,SpellRemover) then removeTheVFX(SpellRemover) end


	local vfxPosit = passedTable.ProjectilePostion-util.vector3(0,0,100)
	world.vfx.spawn(passedTable.projectileModel,vfxPosit,{ useAmbientLight = true, vfxId = SpellRemover})
end






--====================================
-- Spawns The Spell Area Vfx
--====================================
local function SpawnSpellArea(passedTable,funcTablePassed)


	--This spawns the area effect, an explosion in the case of the fire ray spell

	local localSpellInfo = {
		caster = passedTable['CasterObject'],
		id =passedTable["SpellID"]
	}
	local SpellOptions = {position =passedTable.ImpactVFXPostion}
	SpellCasting.explodeSpell(localSpellInfo, SpellOptions)


end










return{
        MoveProjectile=MoveProjectile,
        SpawnProjectile=SpawnProjectile,
        RemoveProjectile=RemoveProjectile,
		GlobalProjectileEventFire=GlobalProjectileEventFire,
		SpawnSpellArea=SpawnSpellArea
}