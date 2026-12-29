local types = require('openmw.types')
local self = require('openmw.self')
local SpellCasting = require('openmw.interfaces').SpellCasting
local async = require('openmw.async')
local core = require('openmw.core')





local function InitializeMagicEffectsHandler(MagicEffectID,MagicEffectFunction)





StoredActiveSpellIDs = {}

-- this handles the actual effect logic
function FindAppliedEffectFunc(SpellPacket)


	if types.Actor.activeSpells(self):getByActiveSpellId(SpellPacket.activeSpellId) then
		local spellVar = types.Actor.activeSpells(self):getByActiveSpellId(SpellPacket.activeSpellId)
		for key2, CurrentSpellEffect in pairs(spellVar.effects) do
			if CurrentSpellEffect.id == MagicEffectID then
				MagicEffectFunction(CurrentSpellEffect,SpellPacket)
			end
		end	
	end

	if not types.Actor.activeSpells(self):getByActiveSpellId(SpellPacket.activeSpellId) then return end

	-- if the spell is still active, wait a second and run the logic again
	local FindAppliedEffectFuncAsync = async:registerTimerCallback('FindAppliedEffectFunc'..SpellPacket.activeSpellId,FindAppliedEffectFunc)
	async:newSimulationTimer(1, FindAppliedEffectFuncAsync,SpellPacket )
end



-- this function grabs the active spellID for this effect application.
-- we need to do this in a separate function
-- to make sure the next function only looks at one specific application of the spell at a time.
-- it seems to reset the timer every time the spell gets reapplied, I think this is due to the 
-- spell not being stackable, not sure
function GetActiveSpellIdFunc(AppliedSpellInfo)

	--  go through the actor activeSpells
	for key, value in pairs(types.Actor.activeSpells(self)) do

		-- find one that matches the applied spells ID
		-- and isn't currently in StoredActiveSpellIDs
		if key == AppliedSpellInfo.id and not StoredActiveSpellIDs[value.activeSpellId] then

			-- if it gets here, store it in StoredActiveSpellIDs so it doesn't get applied twice
			StoredActiveSpellIDs[value.activeSpellId] = StoredActiveSpellIDs[value.activeSpellId]
			-- then send it to the next function
			FindAppliedEffectFunc({recordSpellId = AppliedSpellInfo.id, 
								activeSpellId = value.activeSpellId,
								caster = AppliedSpellInfo.caster
							})
		end 
	end
	
end


-- listener for magic effects being applied to an actor
SpellCasting.addApplyMagicEffectsHandler(function(AppliedSpellInfo)


	-- go through the effects in the argument passed by the listener
	for key, value in pairs(AppliedSpellInfo.effects) do

		-- check to see if one of the effects is the correct effect
		-- we're going to make a script for each custom effect
		if core.magic.spells.records[AppliedSpellInfo.id].effects[key].id == MagicEffectID then



			-- set a small timer to fire the next function
			-- the delay is needed so the engine can recognize the spell being applied as active
			-- without the delay, the spell doesn't show up in types.Actor.activeSpells
			local GetActiveSpellIdFuncAsync = async:registerTimerCallback('GetActiveSpellIdFunc',GetActiveSpellIdFunc)
			async:newSimulationTimer(0.01, GetActiveSpellIdFuncAsync,AppliedSpellInfo)
		end
	end



end)






end






local function GenMagicDamageAdjust(SpellPacket)

	-- Handle the resistances and weaknesses
	local MagickaResistOnTarget = types.Actor.activeEffects(self):getEffect('resistmagicka').magnitude
	local MagickaWeakOnTarget = types.Actor.activeEffects(self):getEffect('weaknesstomagicka').magnitude
	local MagickaMultiplier = (MagickaResistOnTarget-MagickaWeakOnTarget)/100
	SpellPacket.DamageAdjusted = math.max(0 , SpellPacket.DamageThisFrame-(SpellPacket.DamageThisFrame*MagickaMultiplier))

	return SpellPacket

end

local function FireMagicDamageAdjust(SpellPacket)

	-- Handle the resistances and weaknesses
	local FireResistOnTarget = types.Actor.activeEffects(self):getEffect('resistfire').magnitude
	local FireShieldOnTarget = types.Actor.activeEffects(self):getEffect('fireshield').magnitude
	local FireWeakOnTarget = types.Actor.activeEffects(self):getEffect('weaknesstofire').magnitude
	local FireMultiplier = (FireResistOnTarget+FireShieldOnTarget-FireWeakOnTarget)/100
	SpellPacket.DamageAdjusted = math.max(0 , SpellPacket.DamageThisFrame-(SpellPacket.DamageThisFrame*FireMultiplier))

	return SpellPacket

end




local function FrostMagicDamageAdjust(SpellPacket)

	-- Handle the resistances and weaknesses
	local FrostResistOnTarget = types.Actor.activeEffects(self):getEffect('resistfrost').magnitude
	local FrostShieldOnTarget = types.Actor.activeEffects(self):getEffect('frostshield').magnitude
	local FrostWeakOnTarget = types.Actor.activeEffects(self):getEffect('weaknesstofrost').magnitude
	local FrostMultiplier = (FrostResistOnTarget+FrostShieldOnTarget-FrostWeakOnTarget)/100
	SpellPacket.DamageAdjusted = math.max(0 , SpellPacket.DamageThisFrame-(SpellPacket.DamageThisFrame*FrostMultiplier))

	return SpellPacket

end

local function PoisonMagicDamageAdjust(SpellPacket)

	-- Handle the resistances and weaknesses
	local PoisonResistOnTarget = types.Actor.activeEffects(self):getEffect('resistpoison').magnitude
	local PoisonWeakOnTarget = types.Actor.activeEffects(self):getEffect('weaknesstopoison').magnitude
	local PoisonMultiplier = (PoisonResistOnTarget-PoisonWeakOnTarget)/100
	SpellPacket.DamageAdjusted = math.max(0 , SpellPacket.DamageThisFrame-(SpellPacket.DamageThisFrame*PoisonMultiplier))

	return SpellPacket

end

local function ShockMagicDamageAdjust(SpellPacket)

	-- Handle the resistances and weaknesses
	local ShockResistOnTarget = types.Actor.activeEffects(self):getEffect('resistshock').magnitude
	local ShockShieldOnTarget = types.Actor.activeEffects(self):getEffect('lightningshield').magnitude
	local ShockWeakOnTarget = types.Actor.activeEffects(self):getEffect('weaknesstoshock').magnitude
	local ShockMultiplier = (ShockResistOnTarget+ShockShieldOnTarget-ShockWeakOnTarget)/100
	SpellPacket.DamageAdjusted = math.max(0 , SpellPacket.DamageThisFrame-(SpellPacket.DamageThisFrame*ShockMultiplier))

	return SpellPacket

end



local function ApplyDamage(SpellPacket)

		--apply the damage
		self:sendEvent('ApplyDamageToTargetActor', {Damage = SpellPacket.DamageAdjusted})

end

local function ApplyHealingForAbsorbHealth(SpellPacket)

		
		local Healing = SpellPacket.DamageAdjusted

		--apply the Healing
		SpellPacket.caster:sendEvent('ApplyHealingToTargetActor', {Healing = Healing})

end





return {
	InitializeMagicEffectsHandler=InitializeMagicEffectsHandler,
	GenMagicDamageAdjust=GenMagicDamageAdjust,
	FireMagicDamageAdjust=FireMagicDamageAdjust,
	FrostMagicDamageAdjust=FrostMagicDamageAdjust,
	PoisonMagicDamageAdjust=PoisonMagicDamageAdjust,
	ShockMagicDamageAdjust=ShockMagicDamageAdjust,
	ApplyDamage=ApplyDamage,
	ApplyHealingForAbsorbHealth=ApplyHealingForAbsorbHealth,

}