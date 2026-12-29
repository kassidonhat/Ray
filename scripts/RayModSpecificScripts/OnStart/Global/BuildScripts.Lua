local storage = require('openmw.storage')


local MOD_ID = "Ray"
local BuildScriptsKey = "BuildScripts" .. MOD_ID
local BuildScripts = storage.globalSection(BuildScriptsKey)



BuildScripts:set("RayPlayerLogic",
            "#IndexPosition:1#ScriptType:PlayerLogicScript#ScriptPath:scripts.RayModSpecificScripts.Require.RaySpecificFunctions#FunctionName:RayAnimationCheck#Node:Node#".."\n"..
            "#IndexPosition:1#ScriptType:PlayerLogicScript#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicSpellFunctions#FunctionName:checkMagickaFunc#Node:Node#Nest:RayAnimationCheckNode#".."\n"..
            "#IndexPosition:1#ScriptType:PlayerLogicScript#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicSpellFunctions#FunctionName:TakeMagickaFromPlayerLocal#Nest:checkMagickaFuncNode#".."\n"..
            "#IndexPosition:2#ScriptType:PlayerLogicScript#ScriptPath:scripts.TaoinsScriptingResources.Require.CustomEffectFunctions#FunctionName:GetCustomEffectSchoolInSpell#Nest:checkMagickaFuncNode#".."\n"..
            "#IndexPosition:3#ScriptType:PlayerLogicScript#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicSpellFunctions#FunctionName:SpellCastSkillGain#Nest:checkMagickaFuncNode#".."\n"..
            "#IndexPosition:4#ScriptType:PlayerLogicScript#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicSpellFunctions#FunctionName:playParticleAnimation#Nest:checkMagickaFuncNode#".."\n"..
            "#IndexPosition:5#ScriptType:PlayerLogicScript#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicSpellFunctions#FunctionName:playSpellSound#Nest:checkMagickaFuncNode#".."\n"..
            "#IndexPosition:6#ScriptType:PlayerLogicScript#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicSpellFunctions#FunctionName:getPlayerDirection#Nest:checkMagickaFuncNode#".."\n"..
            "#IndexPosition:7#ScriptType:PlayerLogicScript#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicSpellFunctions#FunctionName:SendGlobalEventToSpawnProjectile#Nest:checkMagickaFuncNode#".."\n"..
            "#IndexPosition:2#ScriptType:PlayerLogicScript#ScriptPath:scripts.RayModSpecificScripts.Require.RaySpecificFunctions#FunctionName:RayFireTheEventBasedOnFireRate#"
)



BuildScripts:set("GlobalMoveProjectile",
            "#IndexPosition:1#ScriptType:GlobalMoveProjectile#ScriptPath:scripts.TaoinsScriptingResources.Require.GlobalProjectileFunctions#FunctionName:MoveProjectile#"
)




BuildScripts:set("GlobalRemoveProjectile",
            "#IndexPosition:1#ScriptType:GlobalRemoveProjectile#ScriptPath:scripts.TaoinsScriptingResources.Require.GlobalProjectileFunctions#FunctionName:RemoveProjectile#"
)




BuildScripts:set("GlobalSpawnProjectile",
            "#IndexPosition:1#ScriptType:GlobalSpawnProjectile#ScriptPath:scripts.TaoinsScriptingResources.Require.GlobalProjectileFunctions#FunctionName:SpawnProjectile#".."\n"..
            "#IndexPosition:2#ScriptType:GlobalSpawnProjectile#ScriptPath:scripts.TaoinsScriptingResources.Require.GlobalProjectileFunctions#FunctionName:GlobalProjectileEventFire#"
)



BuildScripts:set("ProjectileObject",
            "#IndexPosition:1#ScriptType:ProjectileObject#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicProjectileFunctions#FunctionName:ProjectileLifeTimeHandler#Node:Node#".."\n"..
            "#IndexPosition:2#ScriptType:ProjectileObject#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicProjectileFunctions#FunctionName:MoveProjectileForwardFunction#".."\n"..
            "#IndexPosition:3#ScriptType:ProjectileObject#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicProjectileFunctions#FunctionName:hitDetectFunction#Node:Node#".."\n"..
            "#IndexPosition:4#ScriptType:ProjectileObject#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicProjectileFunctions#FunctionName:ProjectileLoopingFunc#".."\n"..
            "#IndexPosition:1#ScriptType:ProjectileObject#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicProjectileFunctions#FunctionName:AreaHitDetectFunction#Node:Node#Nest:hitDetectFunctionNode#".."\n"..
            "#IndexPosition:1#ScriptType:ProjectileObject#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicProjectileFunctions#FunctionName:RemovalFunction#Nest:AreaHitDetectFunctionNode#".."\n"..
            "#IndexPosition:1#ScriptType:ProjectileObject#ScriptPath:scripts.TaoinsScriptingResources.Require.BasicProjectileFunctions#FunctionName:RemovalFunction#Nest:ProjectileLifeTimeHandlerNode#"
)




BuildScripts:set("GlobalImpactVFXScript",
            "#IndexPosition:1#ScriptType:GlobalImpactVFXScript#ScriptPath:scripts.TaoinsScriptingResources.Require.GlobalProjectileFunctions#FunctionName:SpawnSpellArea#"
-- .."\n"..
)



