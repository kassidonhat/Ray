
--====================================================================================================================================================================================================
--  This Script Handles the hit detection for the projectile
--====================================================================================================================================================================================================
local self = require('openmw.self')
local core = require('openmw.core')
local nearby = require('openmw.nearby')
local async = require('openmw.async')
local util = require('openmw.util')
local RequireBuilder = require('scripts.TaoinsScriptingResources.Require.RequireBuilder')


--=============================================================================================================================================
-- Variables
--=============================================================================================================================================





local function PlayerEventBulider(passedTable)
    local FuncTable = RequireBuilder.RequireBuilder(passedTable.EventScript,passedTable)
    passedTable["EventScript"] = nil

    
    RequireBuilder.CallOrParse(FuncTable,passedTable,FuncTable)
	


end








--=============================================================================================================================================
-- Engine Handlers
--=============================================================================================================================================
return{
	
    eventHandlers = {
		PlayerEventBulider = PlayerEventBulider
    }
	
}
