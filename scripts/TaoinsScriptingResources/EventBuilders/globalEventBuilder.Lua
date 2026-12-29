
--====================================================================================================================================================================================================
--  This Script Handles the hit detection for the projectile
--====================================================================================================================================================================================================
local RequireBuilder = require('scripts.TaoinsScriptingResources.Require.RequireBuilder')


--=============================================================================================================================================
-- Variables
--=============================================================================================================================================
local FuncTable = {}





local function GlobalEventBulider(passedTable)
    if not passedTable then return end

    FuncTable = RequireBuilder.RequireBuilder(passedTable.EventScript,passedTable)
    passedTable["EventScript"] = nil

    RequireBuilder.CallOrParse(FuncTable,passedTable,FuncTable)

 
end








--=============================================================================================================================================
-- Engine Handlers
--=============================================================================================================================================
return{
	
    eventHandlers = {
		GlobalEventBulider = GlobalEventBulider
    }
	
}
