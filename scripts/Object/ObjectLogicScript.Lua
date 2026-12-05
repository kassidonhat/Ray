

--====================================================================================================================================================================================================
--  This Script Handles the hit detection for the projectile
--====================================================================================================================================================================================================
local self = require('openmw.self')
local core = require('openmw.core')
local nearby = require('openmw.nearby')
local async = require('openmw.async')
local util = require('openmw.util')
local RequireBuilder = require('scripts.Require.RequireBuilder')


--=============================================================================================================================================
-- Variables
--=============================================================================================================================================
local timer = 0
local FuncTable = {}
local passedTable = {}





--=============================================================================================================================================
-- Engine Handlers
--=============================================================================================================================================
return{
	

    engineHandlers = {
		
		--====================================
		-- Initial Data passed to the script on attachment to the projectile
		--====================================

		onInit = function(data)
			passedTable = data
			passedTable["ProjectileObject"] = self

			FuncTable = RequireBuilder.RequireBuilder("ProjectileObject",passedTable)

		end,
			
			
		--====================================
		-- ProjectileObject's brain essentially, it keeps track of how long it's been alive, when it needs to move,
		-- and if it hits someone. Sends global events accordingly.
		--====================================

		onUpdate = function(dt)
			if not passedTable then return end
			
			--ticks the timer forward
			timer=timer+dt
			passedTable["timer"] = timer

			RequireBuilder.CallOrParse(FuncTable,passedTable,FuncTable)

            -- for k, v in pairs(FuncTable) do
            --     projectileDataTable=v(projectileDataTable)
			-- end
	
		end
	}
}


