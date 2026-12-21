const.AIAvoidFireWeigth = -2000
const.AIAvoidGasWeigth = -2000

const.AIFriendlyFire_MaxRange = 50 * const.SlabSizeX	-- max range to ally for it to be considered in danger
const.AIFriendlyFire_LOFWidth = 100*guic 					-- max distance from an ally to the line between position and target considered in danger
const.AIFriendlyFire_LOFConeNear = 100*guic 				-- same as above for cone attacks (near side of the cone, positioned at attacker)
const.AIFriendlyFire_LOFConeFar = 300*guic 				-- same as above for cone attacks (far side of the cone, positioned at AIFriendlyFire_MaxRange)
const.AIFriendlyFire_ScoreMod = 0							-- % of damage score evaluation remanining when an ally is in danger
const.AIShootAboveCTH = 0

const.AIDecisionThreshold = 80 -- targets/locations up to this percent of max scored target/location can be selected
const.AIPointBlankTargetMod = 50 -- targets in point-blank range get +50% score

-- jazz-units JazzAI_* live in Mods.Dv3mFVN.env (and maybe GetRawG). A bare
-- read in jazz env asserts "undefined global" even when units is loaded.
JazzAI_UnitsExportNames = {
	"JazzAI_FactionArchetypePrefix",
	"JazzAI_InferRoleFamily",
	"JazzAI_InferPanicTier",
	"JazzAI_HasKeyword",
	"JazzAI_GetActiveFirearm",
	"JazzAI_UnitOpticMagnification",
	"JazzAI_UnitIsDedicatedSniper",
	"JazzAI_UnitIsDedicatedMG",
	"JazzAI_UnitSemiSniperScore",
	"JazzAI_UnitPseudoMGScore",
	"JazzAI_TeamHasDedicatedSniper",
	"JazzAI_TeamHasDedicatedMG",
	"JazzAI_AuraRoleCandidates",
	"JazzAI_PickTeamSemiSniper",
	"JazzAI_PickTeamPseudoMG",
	"JazzAI_UnitPusherScore",
	"JazzAI_PickTeamPusher",
	"JazzAI_GetTeamAuraRoleEntry",
	"JazzAI_UnitIsDynamicSemiSniper",
	"JazzAI_UnitIsDynamicPseudoMG",
	"JazzAI_UnitIsDynamicPusher",
	"JazzAI_NeverMelee",
	"JazzAI_GetAltSlot",
	"JazzAI_GetAltWeapons",
	"JazzAI_FindAltMeleeWeapon",
	"JazzAI_FindAltCQBFirearm",
	"JazzAI_UnitIsFlankingSniper",
	"JazzAI_EnsureWeaponClass",
	"JazzAI_MeleeAttackAPCost",
	"JazzAI_CanReachMeleeAndAttackOnce",
	"JazzAI_NeedPush",
	"JazzAI_NeedFlank",
	"JazzAI_CalcPanicChance",
	"JazzAI_RollPanicDeserter",
	"JazzAI_TryMedicSwitch",
	"JazzAI_IsDedicatedMedicUnit",
	"JazzAI_TeamHasLivingDedicatedMedic",
	"JazzAI_ShouldBecomeMedic",
	"JazzAI_MedicHealBehaviorScore",
	"JazzAI_MedicCombatBehaviorScore",
	"JazzAI_NeedsRegroup",
	"JazzAI_ArchetypeExists",
	"JazzAI_ResolveKnownArchetype",
	"JazzAI_PickCombatStance",
	"JazzAI_ApplyMedicOptLocCap",
}

-- Mod Code _ENV is isolated. Never bare-read GetRawG — that name is not in
-- the jazz env and asserts even inside pcall.
g_JAZZ_AIScoreGlobalsStubbed = rawget(_G, "g_JAZZ_AIScoreGlobalsStubbed") or false

function JazzAI_EngineGlobalTable()
	local mt = getmetatable(_G)
	if type(mt) == "table" then
		local idx = rawget(mt, "__index")
		if type(idx) == "table" then
			return idx
		end
	end
	return false
end

-- items.lua Score / PickCustom run in the units/engine chunk env, not jazz _ENV.
-- Editor snippets sometimes bare-read `prev` / `enemy` → debug assert.
function JazzAI_FuncEnv(fn)
	if type(fn) ~= "function" then
		return false
	end
	local dbg = rawget(_G, "debug")
	if type(dbg) ~= "table" or type(dbg.getupvalue) ~= "function" then
		return false
	end
	local i = 1
	while true do
		local name, val = dbg.getupvalue(fn, i)
		if not name then
			break
		end
		if name == "_ENV" and type(val) == "table" then
			return val
		end
		i = i + 1
	end
	return false
end

function JazzAI_StubBareAIGlobalsInEnv(env)
	if type(env) ~= "table" then
		return false
	end
	if rawget(env, "prev") == nil then
		rawset(env, "prev", false)
	end
	if rawget(env, "enemy") == nil then
		rawset(env, "enemy", false)
	end
	return true
end

function JazzAI_StubBareAIGlobalsInFunc(fn)
	return JazzAI_StubBareAIGlobalsInEnv(JazzAI_FuncEnv(fn))
end

function JazzAI_StubAIScoreGlobals()
	JazzAI_StubBareAIGlobalsInEnv(_G)
	JazzAI_StubBareAIGlobalsInEnv(JazzAI_EngineGlobalTable())
	local mods = rawget(_G, "Mods")
	local rawg = JazzAI_EngineGlobalTable()
	if type(mods) ~= "table" and rawg then
		mods = rawget(rawg, "Mods")
	end
	if type(mods) == "table" then
		local units = rawget(mods, "Dv3mFVN") or mods.Dv3mFVN
		if type(units) == "table" then
			JazzAI_StubBareAIGlobalsInEnv(rawget(units, "env"))
		end
	end
end

function JazzAI_StubLoadedAIChunkGlobals()
	JazzAI_StubAIScoreGlobals()
	if rawget(_G, "g_JAZZ_AIScoreGlobalsStubbed") then
		return
	end
	local function stub_beh(behavior)
		if type(behavior) == "table" then
			JazzAI_StubBareAIGlobalsInFunc(behavior.Score)
		end
	end
	local function stub_arch(arch)
		if type(arch) ~= "table" then
			return
		end
		for _, behavior in ipairs(arch.Behaviors or empty_table) do
			stub_beh(behavior)
		end
	end
	local flats = rawget(_G, "AIArchetypes")
	if type(flats) == "table" then
		for _, arch in pairs(flats) do
			stub_arch(arch)
		end
	end
	local presets = rawget(_G, "Presets")
	local root = type(presets) == "table" and presets.AIArchetype
	if type(root) == "table" then
		for _, group in pairs(root) do
			if type(group) == "table" then
				for _, arch in pairs(group) do
					stub_arch(arch)
				end
			end
		end
	end
	local defs = rawget(_G, "UnitDataDefs")
	if type(defs) == "table" then
		for _, def in pairs(defs) do
			if type(def) == "table" then
				JazzAI_StubBareAIGlobalsInFunc(def.PickCustomArchetype)
			end
		end
	end
	rawset(_G, "g_JAZZ_AIScoreGlobalsStubbed", true)
end

function JazzAI_FindUnitsExport(name)
	if type(name) ~= "string" or name == "" then
		return false
	end
	local rawg = JazzAI_EngineGlobalTable()
	local mods = rawget(_G, "Mods")
	if type(mods) ~= "table" and rawg then
		mods = rawget(rawg, "Mods")
	end
	local function from_env(env)
		if type(env) ~= "table" then
			return false
		end
		local fn = rawget(env, name)
		return type(fn) == "function" and fn or false
	end
	if type(mods) == "table" then
		local preferred = mods.Dv3mFVN or rawget(mods, "Dv3mFVN")
		local got = preferred and from_env(rawget(preferred, "env"))
		if got then
			return got
		end
		for _, mod in pairs(mods) do
			if type(mod) == "table" then
				got = from_env(rawget(mod, "env"))
				if got then
					return got
				end
			end
		end
	end
	if rawg then
		local got = from_env(rawg)
		if got then
			return got
		end
	end
	return false
end

function JazzAI_BindUnitsExport(name)
	if type(name) ~= "string" or name == "" then
		return false
	end
	local fn = JazzAI_FindUnitsExport(name)
	if type(fn) ~= "function" then
		local existing = rawget(_G, name)
		if type(existing) == "function" then
			fn = existing
		end
	end
	if type(fn) ~= "function" then
		if rawget(_G, name) == nil then
			rawset(_G, name, false)
		end
		return false
	end
	rawset(_G, name, fn)
	-- items.lua PickCustom evals against GetRawG, not jazz-units Code env.
	local rawg = JazzAI_EngineGlobalTable()
	if rawg then
		rawset(rawg, name, fn)
	end
	return fn
end

function JazzAI_BindAllUnitsExports()
	for _, name in ipairs(JazzAI_UnitsExportNames) do
		JazzAI_BindUnitsExport(name)
	end
end

JazzAI_BindAllUnitsExports()

local function JAZZ_AIIsCombatFirearm(item)
	return IsKindOf(item, "Firearm")
		and not IsKindOfClasses(item, "HeavyWeapon", "FlareGun")
end

-- The back/leg holster is only a visual attachment: an AI firearm is equipped
-- when it lives in Handheld A or B and that slot is the current_weapon.  Recover
-- from an empty active slot before AI context/Dump asks for its attack actions.
-- Heavy weapons intentionally stay excluded; an RPG on the back must not become
-- the default firearm attack.
function JAZZ_AIEnsureActiveFirearm(unit)
	if type(JazzAI_UsesJazzCombatAI) == "function" and not JazzAI_UsesJazzCombatAI(unit) then
		return unit:GetActiveWeapons("Firearm")
	end
	local firearm = unit:GetActiveWeapons("Firearm")
	if firearm then
		return firearm
	end

	local active_slot = unit.current_weapon == "Handheld B" and "Handheld B" or "Handheld A"
	local alternate_slot = active_slot == "Handheld A" and "Handheld B" or "Handheld A"
	local alternate = unit:GetEquippedWeapons(alternate_slot, "Firearm")[1]
	if JAZZ_AIIsCombatFirearm(alternate) then
		unit:SwapActiveWeapon("AIEquipWeapon", 0)
		return unit:GetActiveWeapons("Firearm")
	end

	-- A spawned unit may have received its firearm in Inventory after its two
	-- weapon slots were filled/cleared. Move it only into a genuinely empty hand,
	-- preserving grenades, melee weapons, and intentional launcher loadouts.
	local equip_slot
	for _, slot in ipairs({active_slot, alternate_slot}) do
		if #unit:GetItemsInWeaponSlot(slot) == 0 then
			equip_slot = slot
			break
		end
	end
	if equip_slot then
		local candidate
		unit:ForEachItemInSlot("Inventory", function(item)
			if not candidate and JAZZ_AIIsCombatFirearm(item) and (item.Condition or 0) > 0 then
				candidate = item
			end
		end)
		if candidate then
			local item = unit:RemoveItem("Inventory", candidate)
			if item then
				local pos = unit:AddItem(equip_slot, item, 1, 1)
				if pos then
					unit.current_weapon = equip_slot
					unit:FlushCombatCache()
					unit:OnSetActiveWeapon("AIEquipWeapon", 0)
					AIReloadWeapons(unit)
					return unit:GetActiveWeapons("Firearm")
				end
				unit:AddItem("Inventory", item)
			end
		end
	end

	-- JA3 represents bare hands as the unit-local reference to g_UnarmedWeapon,
	-- not as an inventory item. Never insert that shared fallback object into a
	-- Handheld slot: it would create a droppable/shared pseudo-item. Callers use
	-- this virtual weapon to keep the empty-hands path non-nil, then skip Dump.
	return false, unit:GetActiveWeapons("UnarmedWeapon")
end

-- Animals keep CrocodileJaws / HyenaJaws in Handheld, not a Firearm.
-- Fallback UnarmedWeapon is only for empty-handed humans.
function JAZZ_AIResolveContextWeapon(unit)
	local firearm, unarmed_weapon = JAZZ_AIEnsureActiveFirearm(unit)
	if firearm then
		return firearm, false
	end
	local equipped = unit:GetActiveWeapons()
	if equipped then
		return equipped, true
	end
	for _, slot in ipairs({"Handheld A", "Handheld B"}) do
		local items = unit.GetEquippedWeapons and unit:GetEquippedWeapons(slot) or empty_table
		for _, item in ipairs(items) do
			if IsKindOfClasses(item, "CrocodileWeapon", "HyenaWeapon", "MeleeWeapon") then
				return item, true
			end
		end
	end
	if type(unit.ForEachItem) == "function" then
		local found
		unit:ForEachItem(function(item)
			if not found and IsKindOfClasses(item, "CrocodileWeapon", "HyenaWeapon") then
				found = item
			end
		end)
		if found then
			return found, true
		end
	end
	return unarmed_weapon, true
end

function JAZZ_AIDefaultAttackForWeapon(unit, weapon)
	if unit and unit.species == "Crocodile" and CombatActions.CrocodileBite then
		return CombatActions.CrocodileBite
	end
	if unit and unit.species == "Hyena" and CombatActions.HyenaBite then
		return CombatActions.HyenaBite
	end
	return unit:GetDefaultAttackAction(nil, "ungrouped", weapon, "sync")
end


local function lClearPredictedExplosions(list)
	for i, m in ipairs(list) do
		DoneObject(m)
	end
end

local function lClearPredictedAOE(list)
	for _, obj in ipairs(list) do
		if IsValid(obj) then
			if IsKindOf(obj, "Unit") then
				obj:SetHighlightReason("area target", false)
			elseif not IsKindOf(obj, "DamagePredictable") then
				SetInteractionHighlightRecursive(obj, false, true)
			else
				obj:SetObjectMarking(-1)
			end
		end
	end
end

function PredictCTH(base_cth, recoil, shots, weapon, unit, stance, action)
	if shots <= 1 then
		return base_cth
	end

	local recoil_profile
	if weapon and unit then
		recoil_profile = JAZZ_CTHGetRecoilProfile(weapon, unit, stance or unit.stance, action)
	else
		recoil_profile = {
			retention = math.floor(Clamp(1 - (recoil or 0) * 1.0 / 100, 0.15, 1) * JAZZ_CTH_FACTOR_SCALE + 0.5),
			shots_before_recoil = 0,
		}
	end

	local sum = 0
	for i = 1, shots do
		sum = sum + JAZZ_CTHGetBulletChance(base_cth, i, recoil_profile, base_cth > 0)
	end
	return sum / shots
end
function GetCTHByAimLevels(unit, enemy, action, max_aim)
	if not unit or not enemy or not action then return end
	max_aim = max_aim or 0

	-- Reuse CTH grids within one AI think: PickBestAttack / Dump / dest score
	-- call this for the same (enemy, action) many times with identical results.
	local context = unit.ai_context
	local cache = context and context.cth_by_aim_cache
	local cache_key
	if cache then
		cache_key = xxhash(enemy.handle, action.id, max_aim)
		local cached = cache[cache_key]
		if cached then
			return cached
		end
	end

	local weapon1 = unit:GetActiveWeapons()
	if not weapon1 then return end

	local cth_by_aim = {}
	local args = { target_spot_group = false, aim = 0 }
	for aim = 0, max_aim do
		args.aim = aim
		cth_by_aim[aim] = unit:CalcChanceToHit(enemy, action, args)
	end
	if cache then
		cache[cache_key] = cth_by_aim
	end
	return cth_by_aim
end


function PickBestAttack(unit, enemy, basic_attacks, dest_ap, preferred_mode)
	JAZZ_AIPerfLog("PickBest start unit=%s enemy=%s",
		unit and unit.unitdatadef_id or "?",
		IsKindOf(enemy, "Unit") and (enemy.unitdatadef_id or enemy.class) or tostring(enemy))
	local AP = unit.ActionPoints
	if dest_ap then AP = dest_ap end
	basic_attacks = basic_attacks or empty_table

	local weapon = unit:GetActiveWeapons()
	if not weapon then
		return
	end

	if not IsKindOf(weapon, "Firearm") then return false end

	-- CalcChanceToHit below does not apply NoLineOfFire (stuck). Reject when every
	-- body part is obstructed so Dump never locks onto a wall-only shot.
	if IsKindOf(enemy, "Unit") then
		local ctx = unit.ai_context or empty_table
		local probe = (basic_attacks.single and basic_attacks.single.action)
			or (basic_attacks.all and basic_attacks.all[1] and basic_attacks.all[1].action)
			or CombatActions.SingleShot
		local parts = AIGetAttackTargetingOptions(unit, ctx, enemy, probe)
		if not parts or #parts == 0 then
			return
		end
	end

	local recoil = weapon.Recoil or 0
	local burst = weapon.BurstShots or 3
	local auto = weapon.AutoShots or 5
	local base_damage = unit:GetBaseDamage(weapon) or 20

	local candidates = {}
	local ammo = weapon.ammo and weapon.ammo.Amount or 0
	local mag = weapon.MagazineSize or 30
	local ammo_ratio = Clamp(ammo / mag, 0, 1)
	local ammo_weight = Lerp(1.5, 0.5, ammo_ratio, 1)
	local max_range = Max(1, DivRound(unit:GetSightRadius(enemy), const.SlabSizeX))
	local dist = DivRound(unit:GetDist(enemy), const.SlabSizeX)
	local dist_ratio = Clamp(dist / max_range, 0, 1)

	for _, attack in ipairs(basic_attacks.all or empty_table) do
		local action = attack.action
		if not action or attack.id == "Melee Attack" or attack.id == "MeleeAttack" then goto continue end
		-- ACT-005: mobile signatures own these; Dump must not PickBest them.
		if JazzAI_IsMobileAttackId and JazzAI_IsMobileAttackId(action.id) then
			goto continue
		end

		local ap_cost = action:GetAPCost(unit)
		if not ap_cost or ap_cost <= 0 or ap_cost > AP then goto continue end
		local aim_levels = GetCTHByAimLevels(unit, enemy, action, weapon.MaxAimActions or 3)
		if not aim_levels then goto continue end

		local max_aim = weapon.MaxAimActions or 3
		for aim = 0, max_aim do
			local cth = aim_levels[aim]
			if not cth then goto next_aim end
			local total_cost = ap_cost + aim * const.Scale.AP
			if total_cost > AP then goto next_aim end

			local shots = 1
			local predicted = cth
			local mode_type = action.id
			local dist_penalty = dist_ratio * 0.5

			if JazzAI_EstimateAttackShots then
				shots = JazzAI_EstimateAttackShots(weapon, action) or 1
			end

			if mode_type == "BurstFire" then
				shots = burst
				predicted = PredictCTH(cth, recoil, shots, weapon, unit, unit.stance, action)
				dist_penalty = dist_ratio * 1.0
			elseif mode_type == "MGBurstFire" then
				shots = weapon:GetAutofireShots(action)
				predicted = PredictCTH(cth, recoil, shots, weapon, unit, unit.stance, action)
				dist_penalty = dist_ratio * 1.0
			elseif mode_type == "AutoFire" then
				shots = auto
				predicted = PredictCTH(cth, recoil, shots, weapon, unit, unit.stance, action)
				dist_penalty = dist_ratio * 1.2
			elseif mode_type == "DoubleBarrel" then
				shots = 2
				dist_penalty = dist_ratio * 1.25
			elseif mode_type == "DualShot" or mode_type == "Dualshot" then
				shots = 2
			elseif shots > 1 then
				-- Class techniques (Zipper, ControllableBurst, LargeAutoFire, …)
				predicted = PredictCTH(cth, recoil, shots, weapon, unit, unit.stance, action)
				dist_penalty = dist_ratio * (shots >= 5 and 1.2 or 1.0)
			end

			predicted = Max(0, predicted)

			local expected_damage = base_damage * shots * predicted * 0.01

			local score = (expected_damage - ammo_weight * shots - dist_penalty) * 1000 / total_cost

			predicted = Clamp(predicted, 0, 100)
			if predicted <= 0 then goto next_aim end

			candidates[#candidates + 1] = {
				mode = mode_type,
				aim = aim,
				ap = total_cost,
				score = score,
				action = action,
				cth = predicted,
				shots = shots,
				target = enemy
			}

			::next_aim::
		end

		::continue::
	end

	if #candidates == 0 then return false end
	table.sort(candidates, function(a, b) return a.score > b.score end)

	-- Dump sticky: keep prior mode on same target when still competitive
	if preferred_mode then
		local best_score = candidates[1].score
		local thr = MulDivRound(Max(0, floatfloor(best_score)), const.AIDecisionThreshold, 100)
		local sticky
		for _, c in ipairs(candidates) do
			if c.mode == preferred_mode and c.score >= thr then
				if not sticky or c.score > sticky.score
					or (c.score == sticky.score and (c.aim or 0) > (sticky.aim or 0)) then
					sticky = c
				end
			end
		end
		if sticky then
			return sticky
		end
	end

	local K = Min(3, #candidates)
	local sum = 0
	for i = 1, K do
		candidates[i].w = Max(1, floatfloor(Max(0.0001, candidates[i].score)))
		sum = sum + candidates[i].w
	end
	local r = InteractionRand(sum, "AIDecision", unit)
	for i = 1, K do
		if r <= candidates[i].w then
			return candidates[i]
		end
		r = r - candidates[i].w
	end

	return candidates[1]
end

function AICalcAttacksAndAimSmart(context, ap, target)
    local unit = context.unit
    local best_attack = PickBestAttack(unit, target, context.basic_attacks, ap)

    if not best_attack or type(best_attack.ap) ~= "number" then
        return AICalcAttacksAndAim(context, ap, target)
    end

    local cost = best_attack.ap
    if cost <= 0 then
        return AICalcAttacksAndAim(context, ap, target)
    end

    local max_attacks = context.max_attacks or 1
    local n_attacks = math.floor(ap / cost)
    n_attacks = Min(n_attacks, max_attacks)

    if n_attacks <= 0 then
        return 0, {}
    end

    local aims = {}
    for i = 1, n_attacks do
        aims[i] = best_attack.aim or 0
    end

    return n_attacks, aims
end

function AICreateContext(unit, context)
	if type(JazzAI_UsesJazzCombatAI) == "function" and not JazzAI_UsesJazzCombatAI(unit) then
		return JazzAI_VanillaCreateContext(unit, context)
	end
    PauseInfiniteLoopDetection("AiCalc")
	local gx, gy, gz = unit:GetGridCoords()

	local weapon, no_firearm = JAZZ_AIResolveContextWeapon(unit)
	local firearm = not no_firearm and weapon
	-- Animals and empty-handed humans have no Firearm. Keep the full context
	-- (vanilla uses GetActiveWeapons() — CrocodileJaws / HyenaJaws — and
	-- EffectiveRange = 1 for melee). Dump skips firearms; bite is CrocodileBite.
	local default_attack = JAZZ_AIDefaultAttackForWeapon(unit, weapon)
	local enemies = table.icopy(GetEnemies(unit))
	
	for _, groupname in ipairs(unit.Groups) do
		local group_modifiers = gv_AITargetModifiers[groupname]
		for target_group, mod in sorted_pairs(group_modifiers or empty_table) do
			for _, obj in ipairs(Groups[target_group]) do
				if IsKindOf(obj, "Unit") then
					table.insert_unique(enemies, obj)
				end
			end
		end
	end
	
	if not g_BiasMarkers then
		InitAIBiasMarkers()
	end
	
	if #(enemies or empty_table) == 0 then
        ResumeInfiniteLoopDetection("AiCalc")
		enemies = table.ifilter(GetAllEnemyUnits(unit), function(idx, enemy) return not enemy:HasStatusEffect("Hidden") end)
	end
	
	if unit:HasStatusEffect("ManningEmplacement") then
        ResumeInfiniteLoopDetection("AiCalc")
		enemies = table.ifilter(enemies, function(idx, enemy) return enemy:IsThreatened({unit}) end)
	end
	
	table.sortby_field(enemies, "handle")
	
	local pos = GetPassSlab(unit)
	if not pos then
		local x, y, z = unit:GetPosXYZ()
		local gx, gy, gz = WorldToVoxel(x, y, z)
		if not z then gz = nil end
		pos = point(VoxelToWorld(gx, gy, (gz)))
	end
	local wx, wy, wz = pos:xyz()
	
	context = context or {}
	
	context.unit = unit
	context.unit_pos = pos
	context.start_ap = unit.ActionPoints
	context.archetype = unit:GetArchetype()
	context.unit_grid_voxel = point_pack(gx, gy, gz)
	context.unit_world_voxel = point_pack(pos)
	context.unit_stance_pos = stance_pos_pack(wx, wy, wz, StancesList[unit.stance])
	context.max_attacks = unit.MaxAttacks
	context.dest_target = {}
	context.dest_target_score = {}
    context.currentpos_target_cover_score = {}
  	context.min_aim_actions = 0
	context.restarts = 0
	context.flank_threat_cache = {}
	context.surrounded_cache = {}
	--context.stancechanged = context.stancechanged or false

	context.weapon = weapon
	context.no_active_firearm = no_firearm and true or false
	context.default_attack = default_attack
	context.default_attack_cost = default_attack and default_attack:GetAPCost(unit) or 0

	context.default_attack_old = default_attack
	context.default_attack_old_cost = context.default_attack_cost

	context.EffectiveRange = IsKindOf(weapon, "Firearm") and weapon.BulletDropRange and MulDivRound(weapon.BulletDropRange+weapon.WeaponRange, 50, 100) or IsKindOf(weapon, "Firearm") and MulDivRound(weapon.WeaponRange, 50, 100) or 1 
	if  IsKindOf(weapon, "Firearm") and (GameState.DustStorm or GameState.FireStorm or GameState.Underground or GameState.Night or GameState.Fog) then 
		context.EffectiveRange = Min(DivRound(context.unit:GetSightRadius(),const.SlabSizeX),context.EffectiveRange) 
	end

	-- JAZZ-AI-SNIPER-001: ExtremeRange = full WeaponRange (Effective stays half / sight-clamped).
	-- Collapsing Extreme==Effective pulled WeaponRange OptLoc/EndTurn into mid-close and
	-- made snipers abandon long high-ground shots they can still take.
	context.ExtremeRange = IsKindOf(weapon, "Firearm") and (weapon.WeaponRange or 1) or context.EffectiveRange

	-- Sniper/Marksman: stretch preferred band by optics (OpticReach / min_range / mag).
	JazzAI_ApplySniperOpticRangeToContext(context, weapon)
	context.enemies = enemies
	context.attack_target = false
	context.enemy_visible = {}
	context.enemy_visible_by_team = {}
	context.enemy_pos = {}
	context.enemy_grid_voxel = {}
	context.enemy_pack_pos_stance = {}
	context.enemy_dir = {}
	context.stance_pos_to_vis_enemies = {}
	context.allies = unit.team.units
	context.ally_grid_voxel = {}
	context.ally_pack_pos_stance = {}
	context.ally_pos = {}
	context.voxel_heal_target = {}
	context.voxel_heal_score = {}
	context.forced_signature_action = false
	context.apply_bias = true
	context.disable_actions = {}
	context.cth_by_aim_cache = {}
	-- Publish early so GetCTHByAimLevels/PickBestAttack can reuse the cache while
	-- this CreateContext still enumerates enemies (final assign stays at the end).
	unit.ai_context = context

	NetUpdateHash("AICreateContext", unit, pos, unit.stance, context.start_ap, context.archetype.id, context.max_attacks, weapon and weapon.class, weapon and weapon.id, default_attack and default_attack.id)
	
	if unit:HasStatusEffect("Stimmed") then
		context.max_attacks = context.max_attacks + 1
	end
	
	for _, action in ipairs(context.archetype.SignatureActions) do
		context.can_heal = context.can_heal or IsKindOf(action, "AIActionBandage")
	end
	if not context.can_heal then
		for _, behavior in ipairs(context.archetype.Behaviors) do
			for _, action in ipairs(behavior.SignatureActions) do
				context.can_heal = context.can_heal or IsKindOf(action, "AIActionBandage")
			end
		end
	end

	local avg_dist = 0
	local aim_sample_cth_sum = 0
	local aim_sample_cth_count = 0
	local best_cth = 0
	local worst_cth = 100
	local bullet_range = weapon and weapon.BulletDropRange or 0
	local weapon_range = weapon and weapon.WeaponRange or 0
	local basic_attacks = unit:GetBasicAttackModes()

    local best_overall_attack
    local best_overall_score = 0

	for i, enemy in ipairs(enemies) do

		local dist = unit:GetDist(enemy)
		avg_dist = avg_dist + dist

		local x, y, z = enemy:GetGridCoords()
		context.enemy_grid_voxel[enemy] = point_pack(x, y, z)
		context.enemy_pack_pos_stance[enemy] = GetPackedPosAndStance(enemy)
		local enemy_pos = GetPassSlab(enemy) or SnapToVoxel(enemy:GetPos())
		context.enemy_pos[enemy] = enemy_pos
		if not pos:Equal2D(enemy_pos) then
			local dir = enemy_pos - pos
			dir = dir:SetInvalidZ()
			context.enemy_dir[enemy] = SetLen(dir, guim)
		else
			context.enemy_dir[enemy] = point(0, 0, guim)
		end
		context.enemy_visible[enemy] = HasVisibilityTo(unit, enemy)
		context.enemy_visible_by_team[enemy] = HasVisibilityTo(unit.team, enemy)

		local best_attack

		if context.enemy_visible_by_team[enemy] then


			--print('basic_attacks')
			--for _, mode in ipairs(basic_attacks.all) do
				--print(_)
				--print(mode)
				--local action = mode.action
				--print('GetCTHByAimLevels Validation')
				--print(not not unit)
				--print(not not enemy)
				--print(not not action)
				--print(not not weapon.MaxAimActions)
				--local aim_levels = GetCTHByAimLevels(unit, enemy, action, weapon.MaxAimActions or 3)
				--print(not not aim_levels)
				--print(aim_levels)
				--mode.cth_by_aim = mode.cth_by_aim or {}
				--mode.cth_by_aim[enemy] = aim_levels
				--context.cth_by_aim_map[enemy] = mode.cth_by_aim[enemy]
				

		    	--print('PickBestAttack Validation')
				--print(not not unit)
				--print(not not enemy)
				--print(not not basic_attacks)
				--print(not not mode.cth_by_aim[enemy])
				local dest = context.ai_destination or
                 GetPackedPosAndStance(unit)

        		-- recalc target to make sure we're firing at a valid target, but prefer the already picked target if there's one
        		-- table.insert(g_AIDamageScoreLog, string.format("[%s] AIPlayAttacks (%s)", _InternalTranslate(unit.Name or ""), context.archetype.id))
        		local destap = 	unit.ActionPoints

				best_attack = PickBestAttack(unit, enemy, basic_attacks, destap)
				if context.enemy_visible[enemy] and best_attack then
					best_attack.score = best_attack.score * 1.2
				end
				-- CMD-001 FocusFire: bias aura allies onto the officer's finish target (×2).
				if best_attack and JazzAI_ScaleFocusFireTargetScore then
					best_attack.score = JazzAI_ScaleFocusFireTargetScore(unit, enemy, best_attack.score)
				end
				--local best_attack = PickBestAttack(unit, enemy, basic_attacks, mode.cth_by_aim[enemy])
          	   if best_attack and best_attack.score >= best_overall_score then
					--print(best_attack.score)
      	        	best_overall_score = best_attack.score
  		            best_overall_attack = best_attack
            		context.attack_target = enemy
            		context.attack_AP_reserved = best_attack.ap
					--context.default_attack_cost = best_attack.ap
					--context.cth_by_aim_map[enemy] = mode.cth_by_aim[enemy]
          	end
		--end

			--test_context = context

			local use_cover, cover_value, _, _, type_cover =
				Presets["ChanceToHitModifier"]["Default"].RangeAttackTargetStanceCover:CalcValue(
					unit, enemy, nil, default_attack, weapon, nil, nil, nil, nil, unit:GetPos())
			if use_cover and type_cover == "Cover" then
				context.currentpos_target_cover_score[enemy] = cover_value
			else
				context.currentpos_target_cover_score[enemy] = 0
			end
		end
	end

    context.best_attack = best_overall_attack
	context.basic_attacks = basic_attacks or unit:GetBasicAttackModes()
	--print("context_basic_attacks ")
	--print(context.basic_attacks)
	--print(best_overall_attack and 'best attack found' or "not found")

	if best_overall_attack then
		context.override_attack_cost = best_overall_attack.ap
	--context.default_attack = best_overall_attack
	--context.default_attack_cost = best_overall_attack.ap
	end

	if context.behavior then
		context.behavior:EnumDestinations(unit, context)
	else
		AIFindDestinations(unit, context)
	end
	AIUpdateDestLosCache(unit, context)
	
	for i, ally in ipairs(context.allies) do
		local x, y, z = ally:GetGridCoords()
		context.ally_grid_voxel[ally] = point_pack(x, y, z)
		context.ally_pack_pos_stance[ally] = GetPackedPosAndStance(ally)
		context.ally_pos[ally] = ally:GetPos()
	end

    ResumeInfiniteLoopDetection("AiCalc")
	if JazzAI_ApplyProfileToContext then
		JazzAI_ApplyProfileToContext(context)
	end
	-- ACT-001: one-turn Push bias after flare
	if JazzAI_FlarePushUntil and g_Combat and (g_Combat.current_turn or 0) <= JazzAI_FlarePushUntil then
		if context.jazz_directive ~= "FallBack" then
			context.jazz_flare_push = true
		end
	end
	unit.ai_context = context
	return context
end


function AISelectAction(context, actions, base_weight)
	local AIGetBias = AIGetBias
	local MulDivRound = MulDivRound

	local available
	local weight = base_weight or 0
	
	local action_states = context.action_states or {}
	context.action_states = action_states

	for _, action in ipairs(actions) do
		local action_state = {}
		action_states[action] = action_state	
		local weight_mod, disable, priority = AIGetBias(action.BiasId, context.unit)
		disable = disable or context.disable_actions[action.BiasId or false]
		if not disable then
			local act_name = tostring(action.class or action.BiasId or action)
			JAZZ_AIPerfLog("SigPrecalcStart unit=%s action=%s",
				context.unit and context.unit.unitdatadef_id or "?", act_name)
			local t0 = config.JAZZ_AIPerfLog and GetPreciseTicks() or nil
			action:PrecalcAction(context, action_state)
			if t0 then
				JAZZ_AIPerfLog("SigPrecalc unit=%s action=%s ms=%d",
					context.unit and context.unit.unitdatadef_id or "?",
					act_name, GetPreciseTicks() - t0)
			end
			if action:IsAvailable(context, action_state) then
				priority = priority or action.Priority
				if priority then
					return action
				end
				local action_weight = MulDivRound(action.Weight, weight_mod, 100)
				if action_state.jazz_weight_scale then
					action_weight = MulDivRound(action_weight, action_state.jazz_weight_scale, 100)
				end
				available = available or {}
				available[#available + 1] = action
				available[action] = action_weight
				weight = weight + action_weight
			end
		end
	end
	if not available then
		return
	end
	if weight > 0 then
		local roll = InteractionRand(weight, "AISignatureAction", context.unit)
		for _, action in ipairs(available) do
			local w = available[action]
			if roll <= w then
				return action
			end
			roll = roll - w
		end
		if (base_weight or 0) > 0 then
			return nil
		end
	end
	return available[#available]
end


function AIChooseSignatureAction(context)
	local weight = context.archetype.BaseAttackWeight
	context.choose_actions = {
		{ action = false, weight = weight, priority = false },
	}
	AIUpdateBiases()
	local sig_actions = AIGetSignatureActions(context)
	local chosen = AISelectAction(context, sig_actions, weight, context.choose_actions)
	JAZZ_AIPerfLog("SigChosen unit=%s action=%s",
		context.unit and context.unit.unitdatadef_id or "?",
		chosen and tostring(chosen.class or chosen.BiasId or chosen) or "none")
	return chosen
end

function AIChooseMovementAction(context)
    PauseInfiniteLoopDetection("AiCalc")
	local actions = AIGetSignatureActions(context, true)
	AIUpdateBiases()
    ResumeInfiniteLoopDetection("AiCalc")
	return AISelectAction(context, actions, context.archetype.BaseMovementWeight)
end



function __AIFindDestinations(unit, context)
    PauseInfiniteLoopDetection("AiCalc")
	local pos = GetPassSlab(unit) or unit:GetPos()
	
	local reserved_AP = 0 



		local tbl = context.enemies or empty_table
-- if context.best_attack and context.attack_AP_reserved and context.attack_target then
--   reserved_AP = context.attack_AP_reserved
-- end
--	local visible = false
--	for _, enemy in ipairs(tbl) do
--		if context.enemy_visible_by_team[enemy] then
--			visible = true
--			break
--		end
		
--	end

	 local attack_cost = context.attack_AP_reserved
                   or context.default_attack_cost
                   or MulDivRound(unit.ActionPoints,50,100)

--	reserved_AP = visible and 0 or (MulDivRound(unit.ActionPoints,50,100) > attack_cost and MulDivRound(unit.ActionPoints,50,100) or attack_cost) 
	reserved_AP =  0
	local original_AP = unit.ActionPoints
--	if reserved_AP > 0 then
		reserved_AP = reserved_AP +  GetStanceToStanceAP("Standing", "Crouch")
		unit.ActionPoints = Max(0, original_AP - reserved_AP)
--	end

	local destinations, paths, dest_ap, dest_path, voxel_to_dest, closest_free_pos = AIBuildArchetypePaths(unit, pos, context)	

	unit.ActionPoints = original_AP

	if not closest_free_pos then
		if unit.ActionPoints == 0 then
			assert(not "AI try to act with 0 action points!!!")
		else
			-- fallback: просто стоим на месте
			local dest = GetPackedPosAndStance(unit)
			local x, y, z = stance_pos_unpack(dest)
			local voxel = point_pack(x, y, z)
	
			destinations = { dest }
			dest_ap = { [dest] = unit.ActionPoints }
			dest_path = { [dest] = StancesList[unit.stance] }
			voxel_to_dest = { [voxel] = dest }
			closest_free_pos = voxel
	
			print("AI can't find unit free destination, fallback to current position:")
			printf("      AP = %d", unit.ActionPoints)
			printf("      Command = %s", unit.command)
			printf("      Status effects: %s", table.concat(table.keys(unit.StatusEffects), ", "))
			printf("      Pos: %s", tostring(unit:GetPos()))
			printf("      Pass slab pos: %s", tostring(GetPassSlab(unit) or ""))
			printf("      Target dummy pos %s", unit.target_dummy and tostring(unit.target_dummy:GetPos()) or "")
			
			local o = GetOccupiedBy(unit:GetPos(), unit)
			if o then
				printf("Other pos %s", tostring(o:GetPos()))
				printf("Other target dummy pos %s", o.target_dummy and tostring(o.target_dummy:GetPos()) or "")
				printf("Other efResting=%d", o:GetEnumFlags(const.efResting))
				if o.reposition_dest then
					printf("Other reposition dest=%s", tostring(point(stance_pos_unpack(o.reposition_dest))))
				end
			end
	
			-- don't assert here — fallback is valid
		end
	end

	local important_dests = context.important_dests or {}
	context.important_dests = important_dests
			local crouch_idx = StancesList.Crouch
		local change_stance_costs = {}
	for stance_idx in ipairs(StancesList) do
		change_stance_costs[stance_idx] = GetStanceToStanceAP(StancesList[stance_idx], "Crouch")
	end




	-- preprocess destinations to find those where we need to change stance at the dest to take cover
	local low = const.CoverLow
	--local high = const.CoverHigh
	for i, dest in ipairs(destinations) do
		local x, y, z, stance_idx = stance_pos_unpack(dest)
		if stance_idx ~= crouch_idx then
			local cost = change_stance_costs[stance_idx]
			local ap = dest_ap[dest]
			if cost and ap and ap >= cost then
				local up, right, down, left = GetCover(x, y, z)
				if up then
					local cover_low = up == low or right == low or down == low or left == low
					--local cover_high = up == high or right == high or down == high or left == high
					if cover_low then --and not cover_high then
						table.remove_value(important_dests, dest)
						local new_dest = stance_pos_pack(x, y, z, crouch_idx)
						destinations[i] = new_dest
						voxel_to_dest[point_pack(x, y, z)]	= new_dest
						dest_ap[new_dest] = ap - cost
						dest_path[new_dest] = dest_path[dest]
						table.insert_unique(important_dests, new_dest)
					end
				end
			end
		end
	end

	context.destinations = destinations		-- available destinations
	context.dest_ap = dest_ap						-- dest -> available ap
	context.combat_paths = paths
	context.dest_combat_path = dest_path		-- dest -> index in context.combat_paths (to reach this dest)
	context.voxel_to_dest = voxel_to_dest	
	context.closest_free_pos = closest_free_pos

	local cur_radius = context.archetype and context.archetype.OptLocSearchRadius
	if context.all_destinations
		and context.jazz_enum_dests_pos == context.unit_stance_pos
		and context.jazz_enum_dests_radius == cur_radius
	then
		-- Reuse cached OptLoc slab pool when unit hasn't moved (e.g. restart / re-think)
	else
		context.all_destinations = AIEnumValidDests(context)
		context.jazz_enum_dests_pos = context.unit_stance_pos
		context.jazz_enum_dests_radius = cur_radius
	end
    ResumeInfiniteLoopDetection("AiCalc")
end

function AIFindDestinations(unit, context)
  if type(JazzAI_UsesJazzCombatAI) == "function" and not JazzAI_UsesJazzCombatAI(unit) then
    return JazzAI_VanillaFindDestinations(unit, context)
  end
  PauseInfiniteLoopDetection("AiCalc")
  context.damage_score_precalced = nil
  if context.dest_target_score then table.clear(context.dest_target_score) end
  if context.dest_target then table.clear(context.dest_target) end
  local pos = GetPassSlab(unit) or unit:GetPos()

  -- 0) безопасная видимость
  local vis_tbl = context.enemy_visible_by_team or empty_table
  local visible = false
  for _, enemy in ipairs(context.enemies or empty_table) do
    if vis_tbl[enemy] then visible = true; break end
  end

  -- 1) JAZZ-AI-010: reserve a shot when the team already sees someone.
  local ap = unit.ActionPoints
  local half = MulDivRound(ap, 50, 100)
  local attack_cost = context.attack_AP_reserved or context.default_attack_cost or half
  local min_move_ap = context.min_move_ap or (not visible and (4 * const.Scale.AP) or 0)
  local safe_stride  = context.safe_stride_ap or 8 * const.Scale.AP
  local disengage_reserve = 2 * const.Scale.AP -- SoftDisengageTiles = 2
  context.visible = visible

  local reserved_AP
  if visible then
    reserved_AP = attack_cost + disengage_reserve
  else
    reserved_AP = Max(safe_stride, attack_cost) + disengage_reserve
  end
  reserved_AP = Min(reserved_AP, Max(0, ap - min_move_ap))
  reserved_AP = Max(0, reserved_AP)

  -- 2) временно урежем AP для построения путей, потом ВСЕГДА вернём
  local original_AP = ap
  if reserved_AP > 0 then
    unit.ActionPoints = Max(0, original_AP - reserved_AP)
  end
  local ap_delta = original_AP - unit.ActionPoints

  local destinations, paths, dest_ap, dest_path, voxel_to_dest, closest_free_pos =
    AIBuildArchetypePaths(unit, pos, context)

  unit.ActionPoints = original_AP -- ОБЯЗАТЕЛЬНО восстановить
  if ap_delta > 0 and dest_ap then
    for d, rem in pairs(dest_ap) do
      dest_ap[d] = rem + ap_delta
    end
  end

  -- 3) cover-only фильтр при разведке + автоприсед/прон
  if not visible and destinations and #destinations > 0 then
    local filtered = {}
    local crouch_idx = StancesList.Crouch
    local prone_idx  = StancesList.Prone
    for i, dest in ipairs(destinations) do
      local x, y, z, stance_idx = stance_pos_unpack(dest)
      local apd = dest_ap[dest] or 0
      local up, right, down, left = GetCover(x, y, z)
      local has_cover = (up or right or down or left)

      if has_cover then
        table.insert(filtered, dest)
      else
        local crouch_cost = GetStanceToStanceAP(StancesList[stance_idx], "Crouch") or 0
        local prone_cost  = GetStanceToStanceAP(StancesList[stance_idx], "Prone")  or 0

        if crouch_cost > 0 and apd >= crouch_cost then
          local nd = stance_pos_pack(x, y, z, crouch_idx)
          dest_ap[nd]   = apd - crouch_cost
          dest_path[nd] = dest_path[dest]
          voxel_to_dest[point_pack(x, y, z)] = nd
          table.insert(filtered, nd)
        elseif prone_cost > 0 and apd >= prone_cost then
          local nd = stance_pos_pack(x, y, z, prone_idx)
          dest_ap[nd]   = apd - prone_cost
          dest_path[nd] = dest_path[dest]
          voxel_to_dest[point_pack(x, y, z)] = nd
          table.insert(filtered, nd)
        end
      end
    end

    -- если всё выкинулось, откатимся к исходному списку (чтобы не повиснуть)
    if #filtered > 0 then destinations = filtered end
  end

  -- 4) fallback, если совсем негде стоять
  if not closest_free_pos or not destinations or #destinations == 0 then
    if original_AP == 0 then
      assert(not "AI try to act with 0 action points!!!")
    else
      local dest = GetPackedPosAndStance(unit)
      local x, y, z = stance_pos_unpack(dest)
      local voxel = point_pack(x, y, z)
      destinations = { dest }
      dest_ap      = { [dest] = original_AP }
      dest_path    = { [dest] = StancesList[unit.stance] }
      voxel_to_dest = { [voxel] = dest }
      closest_free_pos = voxel
    end
  end

  -- 5) (опционально) автоприсед за НИЗКИМ укрытием, если ещё стоим не в crouch
  local crouch_idx = StancesList.Crouch
  local change_stance_costs = {}
  for stance_idx in ipairs(StancesList) do
    change_stance_costs[stance_idx] = GetStanceToStanceAP(StancesList[stance_idx], "Crouch")
  end
  local low = const.CoverLow
  for i, dest in ipairs(destinations) do
    local x, y, z, stance_idx = stance_pos_unpack(dest)
    if stance_idx ~= crouch_idx then
      local cost = change_stance_costs[stance_idx]
      local apd  = dest_ap[dest]
      if cost and apd and apd >= cost then
        local up, right, down, left = GetCover(x, y, z)
        if up then
          local cover_low = (up == low) or (right == low) or (down == low) or (left == low)
          if cover_low then
            local nd = stance_pos_pack(x, y, z, crouch_idx)
            destinations[i] = nd
            voxel_to_dest[point_pack(x, y, z)] = nd
            dest_ap[nd]   = apd - cost
            dest_path[nd] = dest_path[dest]
          end
        end
      end
    end
  end

  -- 6) записываем в контекст
  context.destinations       = destinations
  context.dest_ap            = dest_ap
  context.combat_paths       = paths
  context.dest_combat_path   = dest_path
  context.voxel_to_dest      = voxel_to_dest
  context.closest_free_pos   = closest_free_pos
  local cur_radius = context.archetype and context.archetype.OptLocSearchRadius
  if context.all_destinations
    and context.jazz_enum_dests_pos == context.unit_stance_pos
    and context.jazz_enum_dests_radius == cur_radius
  then
    -- Reuse cached OptLoc slab pool when unit hasn't moved (e.g. restart / re-think)
  else
    context.all_destinations   = AIEnumValidDests(context)
    context.jazz_enum_dests_pos = context.unit_stance_pos
    context.jazz_enum_dests_radius = cur_radius
  end

  ResumeInfiniteLoopDetection("AiCalc")
end


-- JAZZ-AI-PERF-001: DestLos dest-cap + far-skip; soft Precalc target prune.
-- Enemy shortlist rolled back: use full enemies (smarter LOS). Cap CheckLOS dests.
-- 2026-08-05: tightened for M1 Rebel/ally AITurn (owner: ход повстанцев всё ещё долгий).
JAZZ_AI_PERF_RANGE_MARGIN = 2 * const.SlabSizeX
JAZZ_AI_PERF_DESTLOS_CAP = 200
-- OptLoc/all_destinations scoring cap (TakeCover×enemies over open M1 slabs).
-- PERF-001: stay / important / behavior, then nearest threat (DestLos/Precalc).
-- PERF-002: OptLoc uses JAZZ_AICapOptLocCandidates (Strategy reserve before threat).
JAZZ_AI_PERF_OPTLOC_DEST_CAP = 200
JAZZ_AI_PERF_OPTLOC_STRATEGY_RESERVE = 48
JAZZ_AI_PERF_OPTLOC_HIGHGROUND_MAX = 16
JAZZ_AI_PERF_OPTLOC_ANCHOR_MAX = 16
JAZZ_AI_PERF_PRECALC_TARGET_SOFT = 12 -- only range-prune when more targets than this
JAZZ_AI_PERF_PRECALC_MARGIN_MULT = 4 -- soft: margin * this (8 slabs default)
-- AIPrecalcDamageScore: GetLoFData per dest; cap scored dests (stay/important first).
JAZZ_AI_PERF_PRECALC_DEST_CAP = 48
-- TakeCover: score at most N nearest visible threats per dest (not all Legion on M1).
JAZZ_AI_PERF_TAKECOVER_ENEMY_CAP = 8
-- PERF-003: AI CombatPath bbox (AP reach + margin), not the whole 513 map.
JAZZ_AI_PERF_PATH_RESTRICT_MARGIN_TILES = 8
JAZZ_AI_PERF_PATH_RESTRICT_MAX_TILES = 64

function JAZZ_AIPerfLog(fmt, ...)
	if config.JAZZ_AIPerfLog then
		printf("[JAZZ-AI-PERF] " .. fmt, ...)
	end
end

local function JazzAI_PerfYield()
	-- Sleep is illegal from Msg/procall (LoadGame RecalcUIActions). CurrentThread()
	-- can be truthy there; only game-time AI think may yield.
	if not IsGameTimeThread() then
		return
	end
	if GetInGameInterfaceMode() == "IModeAIDebug" then
		return
	end
	Sleep(1)
end

function JAZZ_AIMakeCombatPathRestrictBox(unit, pos, ap, stance)
	if not pos or not pos:IsValid() then
		return false
	end
	ap = ap or 0
	if ap < 0 then
		ap = 0
	end
	local walk = 1000
	local consts = Presets.ConstDef and Presets.ConstDef["Action Point Costs"]
	local walk_def = consts and consts.Walk
	if walk_def and walk_def.value then
		walk = walk_def.value
	end
	local move_modifier = 0
	if unit and unit.GetMoveModifier then
		move_modifier = unit:GetMoveModifier(stance or unit.stance) or 0
	end
	move_modifier = Max(-100, move_modifier)
	local walk_cost = walk * (100 + move_modifier) / 100
	walk_cost = Max(walk_cost, DivRound(walk, 4))
	local margin = JAZZ_AI_PERF_PATH_RESTRICT_MARGIN_TILES or 8
	if unit and (unit.current_archetype == "Scout_LastLocation"
		or (JazzAI_ShouldRecontactScout and JazzAI_ShouldRecontactScout(unit, unit.current_archetype))) then
		margin = Max(margin, JazzAI_RecontactPathMargin or 24)
	end
	local max_tiles = JAZZ_AI_PERF_PATH_RESTRICT_MAX_TILES or 64
	local tiles = DivRound(ap, walk_cost) + margin
	tiles = Max(tiles, margin)
	tiles = Min(tiles, max_tiles)
	local r = tiles * const.SlabSizeX
	local x, y = pos:xy()
	return box(x - r, y - r, x + r + 1, y + r + 1)
end

local function JAZZ_AIStancePosDist2DSqr(a, b)
	local ax, ay = stance_pos_unpack(a)
	local bx, by = stance_pos_unpack(b)
	local dx, dy = ax - bx, ay - by
	return dx * dx + dy * dy
end

function JAZZ_AISortUnitsByHandle(units)
	table.sort(units, function(u1, u2)
		return (u1.handle or 0) < (u2.handle or 0)
	end)
	return units
end

-- Soft Precalc: targets within range of any dest/stay. Stable by handle.
function JAZZ_AIShortlistTargetsByRange(targets, destinations, stay, range)
	local shortlist = {}
	if not targets or #targets == 0 then
		return shortlist
	end
	if not range then
		for i = 1, #targets do
			shortlist[i] = targets[i]
		end
		return JAZZ_AISortUnitsByHandle(shortlist)
	end
	local dests = destinations
	if not dests or #dests == 0 then
		dests = stay and {stay} or empty_table
	end
	local range_sqr = range * range
	for i = 1, #targets do
		local target = targets[i]
		local tpos = GetPackedPosAndStance(target)
		if tpos then
			for j = 1, #dests do
				if JAZZ_AIStancePosDist2DSqr(dests[j], tpos) <= range_sqr then
					shortlist[#shortlist + 1] = target
					break
				end
			end
		end
	end
	return JAZZ_AISortUnitsByHandle(shortlist)
end

-- Prefer stay / important / behavior dests, then nearest to threats (else to stay); stable by packed dest.
-- Used by DestLos CheckLOS cap and OptLoc all_destinations cap.
-- Sorting rest toward enemies keeps threat-facing cover in the capped set (not only self-adjacent walls).
function JAZZ_AICapDestLosCandidates(unit, context, dests, cap)
	if not dests or #dests <= cap then
		return dests, 0
	end
	local stay = context.unit_stance_pos or GetPackedPosAndStance(unit)
	local priority = {}
	local function mark(d)
		if d then
			priority[d] = true
		end
	end
	mark(stay)
	for _, d in ipairs(context.important_dests or empty_table) do
		mark(d)
	end
	for _, d in ipairs(context.destinations or empty_table) do
		mark(d)
	end

	local enemy_pos = {}
	for _, e in ipairs(context.enemies or empty_table) do
		local p = context.enemy_pack_pos_stance and context.enemy_pack_pos_stance[e]
		if p then
			enemy_pos[#enemy_pos + 1] = p
		end
	end

	local pri, rest = {}, {}
	for i = 1, #dests do
		local d = dests[i]
		if priority[d] then
			pri[#pri + 1] = d
		else
			rest[#rest + 1] = d
		end
	end
	table.sort(pri, function(a, b)
		return a < b
	end)

	local dist_cache = {}
	local function nearest_threat_dist_sqr(d)
		local cached = dist_cache[d]
		if cached then
			return cached
		end
		local best
		if #enemy_pos == 0 then
			best = stay and JAZZ_AIStancePosDist2DSqr(stay, d) or 0
		else
			best = JAZZ_AIStancePosDist2DSqr(d, enemy_pos[1])
			for i = 2, #enemy_pos do
				local dist = JAZZ_AIStancePosDist2DSqr(d, enemy_pos[i])
				if dist < best then
					best = dist
				end
			end
		end
		dist_cache[d] = best
		return best
	end

	table.sort(rest, function(a, b)
		local da = nearest_threat_dist_sqr(a)
		local db = nearest_threat_dist_sqr(b)
		if da ~= db then
			return da < db
		end
		return a < b
	end)

	local out = {}
	for i = 1, #pri do
		if #out >= cap then
			break
		end
		out[#out + 1] = pri[i]
	end
	for i = 1, #rest do
		if #out >= cap then
			break
		end
		out[#out + 1] = rest[i]
	end
	return out, #dests - #out
end

-- JAZZ-AI-PERF-002: OptLoc shortlist keeps Strategy candidates (height / anchors / ring)
-- before nearest-threat fill. DestLos/Precalc keep JAZZ_AICapDestLosCandidates.
function JAZZ_AICapOptLocCandidates(unit, context, dests, cap)
	if not dests or #dests <= cap then
		return dests, 0, 0
	end
	local stay = context.unit_stance_pos or GetPackedPosAndStance(unit)
	local priority = {}
	local function mark(d)
		if d then
			priority[d] = true
		end
	end
	mark(stay)
	for _, d in ipairs(context.important_dests or empty_table) do
		mark(d)
	end
	for _, d in ipairs(context.destinations or empty_table) do
		mark(d)
	end

	local enemy_pos = {}
	for _, e in ipairs(context.enemies or empty_table) do
		local p = context.enemy_pack_pos_stance and context.enemy_pack_pos_stance[e]
		if p then
			enemy_pos[#enemy_pos + 1] = p
		end
	end

	local pri, rest = {}, {}
	for i = 1, #dests do
		local d = dests[i]
		if priority[d] then
			pri[#pri + 1] = d
		else
			rest[#rest + 1] = d
		end
	end
	table.sort(pri, function(a, b)
		return a < b
	end)

	local dist_cache = {}
	local function nearest_threat_dist_sqr(d)
		local cached = dist_cache[d]
		if cached then
			return cached
		end
		local best
		if #enemy_pos == 0 then
			best = stay and JAZZ_AIStancePosDist2DSqr(stay, d) or 0
		else
			best = JAZZ_AIStancePosDist2DSqr(d, enemy_pos[1])
			for i = 2, #enemy_pos do
				local dist = JAZZ_AIStancePosDist2DSqr(d, enemy_pos[i])
				if dist < best then
					best = dist
				end
			end
		end
		dist_cache[d] = best
		return best
	end

	local ux, uy, uz = stance_pos_unpack(stay or dests[1])
	local highground_max = JAZZ_AI_PERF_OPTLOC_HIGHGROUND_MAX or 16
	local anchor_max = JAZZ_AI_PERF_OPTLOC_ANCHOR_MAX or 16
	local reserve_max = JAZZ_AI_PERF_OPTLOC_STRATEGY_RESERVE or 48

	local high = {}
	for i = 1, #rest do
		local d = rest[i]
		local _, _, z = stance_pos_unpack(d)
		if (z or 0) > (uz or 0) then
			high[#high + 1] = d
		end
	end
	table.sort(high, function(a, b)
		local _, _, za = stance_pos_unpack(a)
		local _, _, zb = stance_pos_unpack(b)
		if za ~= zb then
			return za > zb
		end
		return a < b
	end)

	local function unit_has_kw(u, kw)
		return u and table.find(u.AIKeywords or empty_table, kw)
	end

	local anchors = {}
	local team = unit and unit.team
	local seen_anchor = {}
	local function add_anchor(u)
		if not IsValid(u) or u:IsDead() or seen_anchor[u] then
			return
		end
		seen_anchor[u] = true
		anchors[#anchors + 1] = u
	end
	if team then
		for _, ally in ipairs(team.units or empty_table) do
			if ally ~= unit and (unit_has_kw(ally, "Sniper") or unit_has_kw(ally, "Marksman") or unit_has_kw(ally, "Leader")) then
				add_anchor(ally)
			end
		end
		local dirs = rawget(_G, "JazzAI_TeamDirectives") or empty_table
		local entry = dirs[team.side or team.handle or tostring(team)]
		if entry then
			add_anchor(entry.semi_sniper)
			add_anchor(entry.source)
		end
	end
	table.sort(anchors, function(a, b)
		return (a.handle or 0) < (b.handle or 0)
	end)

	local threat_xy
	if #enemy_pos > 0 then
		local best_e, best_d
		for i = 1, #enemy_pos do
			local d = JAZZ_AIStancePosDist2DSqr(stay, enemy_pos[i])
			if not best_d or d < best_d or (d == best_d and enemy_pos[i] < best_e) then
				best_d = d
				best_e = enemy_pos[i]
			end
		end
		local tx, ty = stance_pos_unpack(best_e)
		threat_xy = { tx, ty }
	end

	local function dist2_to_seg(px, py, ax, ay, bx, by)
		local abx, aby = bx - ax, by - ay
		local apx, apy = px - ax, py - ay
		local ab2 = abx * abx + aby * aby
		if ab2 <= 0 then
			return apx * apx + apy * apy
		end
		local t = apx * abx + apy * aby
		if t <= 0 then
			return apx * apx + apy * apy
		end
		if t >= ab2 then
			local dx, dy = px - bx, py - by
			return dx * dx + dy * dy
		end
		local qx = ax + MulDivRound(abx, t, ab2)
		local qy = ay + MulDivRound(aby, t, ab2)
		local dx, dy = px - qx, py - qy
		return dx * dx + dy * dy
	end

	local near_seg = {}
	if threat_xy and #anchors > 0 then
		local anchor_xy = {}
		for _, a in ipairs(anchors) do
			local apos = GetPackedPosAndStance(a)
			if apos then
				local ax, ay = stance_pos_unpack(apos)
				anchor_xy[#anchor_xy + 1] = ax
				anchor_xy[#anchor_xy + 1] = ay
			end
		end
		local n_anch = #anchor_xy
		if n_anch > 0 then
			local tx, ty = threat_xy[1], threat_xy[2]
			for i = 1, #rest do
				local d = rest[i]
				local px, py = stance_pos_unpack(d)
				local best
				for j = 1, n_anch, 2 do
					local dist = dist2_to_seg(px, py, anchor_xy[j], anchor_xy[j + 1], tx, ty)
					if not best or dist < best then
						best = dist
					end
				end
				if best then
					near_seg[#near_seg + 1] = { d = d, dist = best }
				end
			end
			table.sort(near_seg, function(a, b)
				if a.dist ~= b.dist then
					return a.dist < b.dist
				end
				return a.d < b.d
			end)
		end
	end

	local function compass8(dx, dy)
		if dx == 0 and dy == 0 then
			return 1
		end
		local ax, ay = abs(dx), abs(dy)
		if ay * 2 >= ax * 5 then
			return dy >= 0 and 1 or 5
		end
		if ax * 2 >= ay * 5 then
			return dx >= 0 and 3 or 7
		end
		if dx >= 0 and dy >= 0 then
			return 2
		end
		if dx < 0 and dy >= 0 then
			return 8
		end
		if dx < 0 and dy < 0 then
			return 6
		end
		return 4
	end

	local ring_best = {}
	for i = 1, #rest do
		local d = rest[i]
		local px, py = stance_pos_unpack(d)
		local oct = compass8(px - ux, py - uy)
		local dist = JAZZ_AIStancePosDist2DSqr(stay, d)
		local cur = ring_best[oct]
		if not cur or dist > cur.dist or (dist == cur.dist and d < cur.d) then
			ring_best[oct] = { d = d, dist = dist }
		end
	end
	local ring = {}
	for oct = 1, 8 do
		if ring_best[oct] then
			ring[#ring + 1] = ring_best[oct].d
		end
	end
	table.sort(ring, function(a, b)
		return a < b
	end)

	table.sort(rest, function(a, b)
		local da = nearest_threat_dist_sqr(a)
		local db = nearest_threat_dist_sqr(b)
		if da ~= db then
			return da < db
		end
		return a < b
	end)

	local out, used = {}, {}
	local function take(d)
		if not d or used[d] or #out >= cap then
			return false
		end
		used[d] = true
		out[#out + 1] = d
		return true
	end

	for i = 1, #pri do
		take(pri[i])
	end

	local strategy_kept = 0
	local function take_strategy(d)
		if strategy_kept >= reserve_max or #out >= cap then
			return
		end
		if take(d) then
			strategy_kept = strategy_kept + 1
		end
	end

	for i = 1, Min(#high, highground_max) do
		take_strategy(high[i])
	end
	for i = 1, Min(#near_seg, anchor_max) do
		take_strategy(near_seg[i].d)
	end
	for i = 1, #ring do
		take_strategy(ring[i])
	end

	for i = 1, #rest do
		if #out >= cap then
			break
		end
		take(rest[i])
	end
	return out, #dests - #out, strategy_kept
end

function AIUpdateDestLosCache(unit, context)
    if type(JazzAI_UsesJazzCombatAI) == "function" and not JazzAI_UsesJazzCombatAI(unit) then
        return JazzAI_VanillaUpdateDestLosCache(unit, context)
    end
    PauseInfiniteLoopDetection("AiCalc")
	assert(CurrentThread()) -- the function will sleep internally due to the amount of calculations performed
	local tStart = config.JAZZ_AIPerfLog and GetPreciseTicks() or nil
	local sight = unit:GetSightRadius()
	local all_destinations = context.all_destinations
	local enemies = context.enemies
	if #enemies == 0 then 
        ResumeInfiniteLoopDetection("AiCalc")
        return end

	-- Full enemy set (sorted) — smarter than range shortlist; CheckLOS still sight-capped.
	local enemies_for_los = {}
	for i = 1, #enemies do
		enemies_for_los[i] = enemies[i]
	end
	JAZZ_AISortUnitsByHandle(enemies_for_los)

	local sight_sqr = sight * sight
	local dests
	local los_cache = g_AIDestEnemyLOSCache
	local skipped_far = 0
	for _, dest in ipairs(all_destinations) do
		if los_cache[dest] == nil then
			local near_enemy = false
			for i = 1, #enemies_for_los do
				local ppos = context.enemy_pack_pos_stance[enemies_for_los[i]]
				if ppos and JAZZ_AIStancePosDist2DSqr(dest, ppos) <= sight_sqr then
					near_enemy = true
					break
				end
			end
			if near_enemy then
				if not dests then dests = {} end
				dests[#dests + 1] = dest
			else
				-- Farther than this unit's sight: leave nil so better-sighted allies / team-spotted shots are not poisoned.
				skipped_far = skipped_far + 1
			end
		end
	end

	local capped_out = 0
	if dests then
		local cap = JAZZ_AI_PERF_DESTLOS_CAP or 200
		dests, capped_out = JAZZ_AICapDestLosCandidates(unit, context, dests, cap)
		for i = 1, #dests do
			los_cache[dests[i]] = false
		end
	end

	local check_dest_count = dests and #dests or 0
	NetUpdateHash("AIUpdateDestLosCache_Start", GameTime(), sight, #all_destinations, hashParamTable(all_destinations),
		#enemies_for_los, hashParamTable(enemies_for_los), check_dest_count, capped_out, JAZZ_AI_PERF_DESTLOS_CAP or 200)

	if dests and #dests > 0 then
		local max_los_checks = 100
		local targets = {}
		local srcs = {}
		local enemies_count = #enemies_for_los
		local next_dest_idx = 1
		local start_dest_idx = 1
		local cur_enemy = 1
		while true do
			local ppos = context.enemy_pack_pos_stance[enemies_for_los[cur_enemy]]
			local count = #targets
			local last_dest_idx = Min(#dests, next_dest_idx + max_los_checks - count - 1)
			for i = next_dest_idx, last_dest_idx do
				count = count + 1
				targets[count] = ppos
				srcs[count] = dests[i]
			end
			next_dest_idx = last_dest_idx + 1
			if next_dest_idx > #dests then
				next_dest_idx = 1
				cur_enemy = cur_enemy + 1
			end
			if count >= max_los_checks or cur_enemy > enemies_count then
				local los_any, los_data = CheckLOS(targets, srcs, sight)
				if los_any then
					local visible_dests = 0
					for i, value in ipairs(los_data) do
						if value then
							local dest = srcs[i]
							if not los_cache[dest] then
								los_cache[dest] = true
								visible_dests = visible_dests + 1
							end
						end
					end
					if visible_dests >= #dests then
						break
					end
					if cur_enemy < enemies_count or cur_enemy == enemies_count and next_dest_idx == 1 then
						-- Compact visible dests in one pass (avoid O(n²) table.remove).
						local compact, n, removed_before_next = {}, 0, 0
						for i = 1, #dests do
							if los_cache[dests[i]] then
								if i < next_dest_idx then
									removed_before_next = removed_before_next + 1
								end
							else
								n = n + 1
								compact[n] = dests[i]
							end
						end
						next_dest_idx = next_dest_idx - removed_before_next
						dests = compact
						if #dests == 0 then
							assert(#dests > 0)
							break
						end
					end
				end
				if cur_enemy > enemies_count then
					break
				end
				start_dest_idx = next_dest_idx
				table.iclear(targets)
				table.iclear(srcs)
				if GetInGameInterfaceMode() ~= "IModeAIDebug" then
					Sleep(10) --yield
				end
			end
		end
	end

	NetUpdateHash("AIUpdateDestLosCache_End", GameTime())
    ResumeInfiniteLoopDetection("AiCalc")
	if tStart then
		JAZZ_AIPerfLog("DestLos unit=%s ms=%d dests=%d enemies=%d check_dests=%d skipped_far=%d capped=%d",
			tostring(unit.unitdatadef_id or unit.class), GetPreciseTicks() - tStart,
			#all_destinations, #enemies, check_dest_count, skipped_far, capped_out)
	end
end

function AIBuildArchetypePaths(unit, pos, context)
	if type(JazzAI_UsesJazzCombatAI) == "function" and not JazzAI_UsesJazzCombatAI(unit) then
		return JazzAI_VanillaBuildArchetypePaths(unit, pos, context)
	end
    PauseInfiniteLoopDetection("AiCalc")
	local stationary = context.stationary
	local paths = {}
	local destinations, dest_path, dest_ap, voxel_to_dest = {}, {}, {}, {}
	if stationary or CombatActions.Move:GetUIState{unit} ~= "enabled" then
		local dest = GetPackedPosAndStance(unit)
		local x, y, z = stance_pos_unpack(dest)
		local voxel = point_pack(x, y, z)
		destinations[1] = dest
		dest_ap[dest] = unit.ActionPoints
		voxel_to_dest[voxel] = dest
        ResumeInfiniteLoopDetection("AiCalc")
		return destinations, paths, dest_ap, dest_path, voxel_to_dest, voxel
	end

	local archetype = unit:GetArchetype()
	local goto_stance = archetype.MoveStance
	local pref_stance = archetype.PrefStance

--	if context.restarts and context.restarts > 0 then
--		goto_stance = unit.stance
--		pref_stance = unit.stance
--	end

	--[[local current_stance = unit.stance or pref_stance

	local cover_high, cover_low= GetCover(unit)
	local in_cover = cover_high or cover_low or false

		if CombatActions.Attack:GetUIState{unit} == "enabled" then
			goto_stance = unit.stance or archetype.PrefStance
		else
		-- 10% шанс оставить текущую стойку
		if InteractionRand(100, "KeepCurrentStance") < 3 then
    	goto_stance = current_stance

		else
   	 	-- ЕСЛИ БОТ НАЧИНАЕТ НЕ В УКРЫТИИ
   		 if not in_cover then
        -- 30% шанс ползти (прон)
			if InteractionRand(100, "StartNotInCover") < 10 then
       	     goto_stance = "Prone"
			elseif InteractionRand(100, "StartNotInCover") < 10 then
				pref_stance  = "Prone"
      	  else
     	       goto_stance = pref_stance
    	    end

   		 -- ЕСЛИ БОТ НАЧИНАЕТ В УКРЫТИИ
   		 else
				-- 30% шанс красться (сидя)
				if InteractionRand(100, "StartInCover") < 5 then
    		        goto_stance = "Crouch"
   	  	   else
   	  	       goto_stance = "Standing" -- или PrefStance
   	 	    end
 		   end
		end
	end
]]--


	local move_stance_idx = StancesList[goto_stance] or 0
	local pref_stance_idx = StancesList[pref_stance] or 0

	local ps_ap = (unit.species == "Human") and (unit.ActionPoints - GetStanceToStanceAP(unit.stance, pref_stance)) or unit.ActionPoints
	local ms_ap = (unit.species == "Human") and (unit.ActionPoints - GetStanceToStanceAP(unit.stance, goto_stance)) or unit.ActionPoints


	if ms_ap < 0 and ps_ap < 0 then
		local dest = GetPackedPosAndStance(unit)
		local x, y, z = stance_pos_unpack(dest)
		local voxel = point_pack(x, y, z)
	
		destinations[1] = dest
		dest_ap[dest] = unit.ActionPoints
		voxel_to_dest[voxel] = dest
	
		ResumeInfiniteLoopDetection("AiCalc")
		return destinations, paths, dest_ap, dest_path, voxel_to_dest, voxel
	end

	local move_path = CombatPath:new()
	move_path:RebuildPaths(unit, ms_ap, pos, goto_stance)

	local dest_voxels = table.keys(move_path.destinations, true)

	local pref_path
	if goto_stance == pref_stance then
		pref_path = move_path
	else
		local visited = move_path.destinations
		pref_path = CombatPath:new()
		pref_path:RebuildPaths(unit, ps_ap, pos, pref_stance)
		for voxel in sorted_pairs(pref_path.destinations) do
			if not visited[voxel] then
				dest_voxels[#dest_voxels+1] = voxel
			end
		end
	end

	local important_dests = context.important_dests or {}
	local min_melee_dist = 2 * const.SlabSizeX
	local move_paths_ap = move_path.paths_ap
	local pref_paths_ap = pref_path.paths_ap

	for _, voxel in ipairs(dest_voxels) do
		local x, y, z = point_unpack(voxel)
		local move_ap = move_paths_ap[voxel]
		local pref_ap = pref_paths_ap[voxel]
		local mn_ap = move_ap and (ms_ap - move_ap) or -1
		local pn_ap = pref_ap and (ps_ap - pref_ap) or -1

		local dest
		if pn_ap > mn_ap then
			assert(pref_ap)

			dest = stance_pos_pack(x, y, z, pref_stance_idx)
			destinations[#destinations+1] = dest
			dest_path[dest] = pref_stance_idx
			dest_ap[dest] = pn_ap
		elseif move_ap then
			dest = stance_pos_pack(x, y, z, move_stance_idx)
			destinations[#destinations+1] = dest
			dest_path[dest] = move_stance_idx
			dest_ap[dest] = mn_ap
		else
			dest = stance_pos_pack(x, y, z, StancesList[unit.stance])
			assert(dest == context.unit_stance_pos)
			destinations[#destinations+1] = dest
			dest_path[dest] = move_stance_idx
			dest_ap[dest] = unit.ActionPoints
		end
		voxel_to_dest[voxel] = dest
		if not table.find(important_dests, dest) then
			if (context.EffectiveRange or 1) <= 1 then
				-- make sure all potential melee positions are included in the end and not cut off by CollapsePoints
				for enemy, enemy_ppos in pairs(context.enemy_pack_pos_stance or empty_table) do
					if stance_pos_dist(enemy_ppos, dest) < min_melee_dist then
						table.insert_unique(important_dests, dest)
						break
					end
				end
			end
			-- also do the same for allies, since we might wanna heal them
			if context.can_heal then
				for _, ally in ipairs(context.allies) do
					local ppos = GetPackedPosAndStance(ally)
					if stance_pos_dist(ppos, dest) < min_melee_dist then
						table.insert_unique(important_dests, dest)
						break
					end
				end
			end
		end
	end

	destinations = CollapsePoints(destinations, 1)
	context.important_dests = important_dests
	for _, dest in ipairs(important_dests) do
		if dest_ap[dest] and CanOccupy(unit, stance_pos_unpack(dest)) then
			table.insert_unique(destinations, dest)
		end
	end

	-- filter out destinations someone already called dibs for
	-- JAZZ-AI-POL-003: same XYZ voxel (stance-agnostic), not only exact packed dest
	for _, u in ipairs(context.allies) do
		if u ~= unit and u.ai_context and u.ai_context.ai_destination then
			local claimed = u.ai_context.ai_destination
			local cx, cy, cz = stance_pos_unpack(claimed)
			local i = 1
			while i <= #destinations do
				local dest = destinations[i]
				local remove = dest == claimed
				if not remove then
					local dx, dy, dz = stance_pos_unpack(dest)
					remove = dx == cx and dy == cy and dz == cz
				end
				if remove then
					destinations[i] = destinations[#destinations]
					destinations[#destinations] = nil
				else
					i = i + 1
				end
			end
		end
	end

	paths[goto_stance] = move_path
	paths[move_stance_idx] = move_path
	paths[pref_stance] = pref_path
	paths[pref_stance_idx] = pref_path
    ResumeInfiniteLoopDetection("AiCalc")
	return destinations, paths, dest_ap, dest_path, voxel_to_dest, move_path.closest_free_pos
end

--- JAZZ-AI-POL-003 soft spacing: penalize standing shoulder-to-shoulder with allies.
function JazzAI_AllySpacingScore(context, dest, min_dist, penalty_per)
	min_dist = min_dist or 2
	penalty_per = penalty_per or 50
	local unit = context and context.unit
	if not unit or not dest then
		return 0
	end
	local penalty = 0
	local scale = const.SlabSizeX
	for _, ally in ipairs(context.allies or empty_table) do
		if ally ~= unit and not ally:IsDead() then
			local upos = context.ally_pack_pos_stance and context.ally_pack_pos_stance[ally]
			if ally.ai_context and ally.ai_context.ai_destination then
				upos = ally.ai_context.ai_destination
			end
			if upos then
				local dist = stance_pos_dist(dest, upos) / scale
				if dist < min_dist then
					penalty = penalty + penalty_per * (min_dist - dist)
				end
			end
		end
	end
	return -penalty
end

local function JazzAI_CrowdDistancePenalty(dist, same_tile, adjacent, outer)
	if dist < 1 then
		return same_tile
	elseif dist < 2 then
		return adjacent
	elseif dist < 3 then
		return outer
	end
	return 0
end

--- JAZZ-AI-MED-002: medics walk onto the patient; crowd must not push them off.
local function JazzAI_IsMedicCrowdExempt(context)
	if not context then
		return false
	end
	if context.can_heal then
		return true
	end
	local unit = context.unit
	local arch = unit and (unit.current_archetype or unit.archetype)
	return arch == "Medic" or arch == "Medic_Low"
end

local function JazzAI_PackedHasCover(packed)
	if not packed or type(GetCover) ~= "function" then
		return false
	end
	local x, y, z = stance_pos_unpack(packed)
	local up, right, down, left = GetCover(x, y, z)
	return not not (up or right or down or left)
end

--- JAZZ-AI-MED-002: non-medics prefer a free cover tile over sharing a bush.
local function JazzAI_CoverSpacingModifier(context, dest)
	if not context or not dest or JazzAI_IsMedicCrowdExempt(context) then
		return 100
	end
	if not JazzAI_PackedHasCover(dest) then
		return 100
	end
	local unit = context.unit
	local scale = const.SlabSizeX
	local near = 0
	for _, ally in ipairs(context.allies or empty_table) do
		if ally ~= unit and IsValid(ally) and not ally:IsDead() then
			local upos = context.ally_pack_pos_stance and context.ally_pack_pos_stance[ally]
			if ally.ai_context and ally.ai_context.ai_destination then
				upos = ally.ai_context.ai_destination
			end
			if upos then
				local dist = stance_pos_dist(dest, upos) / scale
				if dist < 2 and JazzAI_PackedHasCover(upos) then
					near = near + 1
				end
			end
		end
	end
	if near <= 0 then
		return 100
	end
	if near == 1 then
		return 55
	end
	return 30
end

--- JAZZ-AI-POL-004: normalize local crowd/casualty danger against final dest score.
--- Casualty tiles remain soft choices so a one-tile passage can never be sealed by corpses.
local function JazzAI_CrowdDangerModifier(context, dest)
	local unit = context and context.unit
	if not unit or not dest then
		return 100
	end
	if JazzAI_IsMedicCrowdExempt(context) then
		return 100
	end

	local danger = 0
	local casualties = 0
	local scale = const.SlabSizeX
	for _, ally in ipairs(context.allies or empty_table) do
		if ally ~= unit and IsValid(ally) then
			local casualty = ally:IsDead() or ally:IsDowned() or ally:IsIncapacitated()
			local upos = context.ally_pack_pos_stance and context.ally_pack_pos_stance[ally]
			if not casualty and ally.ai_context and ally.ai_context.ai_destination then
				upos = ally.ai_context.ai_destination
			end
			if upos then
				local dist = stance_pos_dist(dest, upos) / scale
				if casualty then
					local penalty = JazzAI_CrowdDistancePenalty(dist, 45, 30, 15)
					if penalty > 0 then
						casualties = casualties + 1
						danger = danger + penalty
					end
				else
					danger = danger + JazzAI_CrowdDistancePenalty(dist, 60, 25, 10)
				end
			end
		end
	end

	if casualties > 1 then
		danger = danger + 10 * (casualties - 1)
	end

	-- JAZZ-AI-ROLE-004: bare high dest + ally on same Z within 2 tiles.
	local stay = context.unit_stance_pos
	if stay then
		local sx, sy, sz = stance_pos_unpack(stay)
		local dx, dy, dz = stance_pos_unpack(dest)
		if dz and sz and dz > sz and not JazzAI_PackedHasCover(dest) then
			for _, ally in ipairs(context.allies or empty_table) do
				if ally ~= unit and IsValid(ally) and not ally:IsDead() then
					local upos = context.ally_pack_pos_stance and context.ally_pack_pos_stance[ally]
					if ally.ai_context and ally.ai_context.ai_destination then
						upos = ally.ai_context.ai_destination
					end
					if upos then
						local ax, ay, az = stance_pos_unpack(upos)
						local adist = stance_pos_dist(dest, upos) / scale
						if az == dz and adist < 2 then
							danger = danger + 50
							break
						end
					end
				end
			end
		end
	end

	local min_mod = 25
	local keywords = unit.AIKeywords or empty_table
	if (context.EffectiveRange or 0) <= 1 or table.find(keywords, "Melee") then
		min_mod = 55
	end
	return Clamp(100 - danger, min_mod, 100)
end

function AIScoreDest(context, policies, dest, grid_voxel, base_score, visual_voxels, score_details)
	if type(JazzAI_ContextUsesJazzCombatAI) == "function" and not JazzAI_ContextUsesJazzCombatAI(context) then
		return JazzAI_VanillaScoreDest(context, policies, dest, grid_voxel, base_score, visual_voxels, score_details)
	end
    PauseInfiniteLoopDetection("AiCalc")
	local score = 0
	local x, y, z, stance_idx = stance_pos_unpack(dest)
	if not grid_voxel then
		local vx, vy, vz = WorldToVoxel(x, y, z)
		grid_voxel = point_pack(vx, vy, vz)
	end

	local voxels, head = context.unit:GetVisualVoxels(point_pack(x, y, z), StancesList[stance_idx], visual_voxels)
	if AreVoxelsInFireRange(voxels) then
		score = const.AIAvoidFireWeigth
		if score_details then
			score_details[#score_details + 1] = "ADJACENT FIRE"
			score_details[#score_details + 1] = const.AIAvoidFireWeigth
		end
	elseif g_SmokeObjs[head] then
		score = const.AIAvoidFireWeigth
		if score_details then
			score_details[#score_details + 1] = "GASSED AREA"
			score_details[#score_details + 1] = const.AIAvoidGasWeigth
		end
	end

	-- ACT-003: prefer usable half cover for MG setup (does not block open prone lane)
	local mg_half = JazzAI_MGHalfCoverDestBonus and JazzAI_MGHalfCoverDestBonus(context, dest) or 0
	if mg_half ~= 0 then
		score = score + mg_half
		if score_details then
			score_details[#score_details + 1] = "MG HALF COVER"
			score_details[#score_details + 1] = mg_half
		end
	end

	for _, policy in ipairs(policies) do
		local peval = policy:EvalDest(context, dest, grid_voxel)
		local pscore = MulDivRound(peval or 0, policy.Weight, 100)
		-- JAZZ-AI-SNIPER-001: useless perch → shrink HighGround weight (stay bias / descent penalty).
		local hg_pct = context.jazz_sniper_highground_pct
		if hg_pct and hg_pct ~= 100 and IsKindOf(policy, "AIPolicyHighGround") then
			pscore = MulDivRound(pscore, hg_pct, 100)
		end
		-- CMD-003: HighGround ×175% only for perch / Push spotter (not whole aura).
		if context.jazz_occupy_heights and IsKindOf(policy, "AIPolicyHighGround") then
			pscore = MulDivRound(pscore, 175, 100)
		end
		-- JAZZ-AI-ROLE-004: bare climb with no shot scores no HighGround plus.
		if IsKindOf(policy, "AIPolicyHighGround") and pscore > 0 then
			local ux, uy, uz = point_unpack(context.unit_grid_voxel)
			local gx, gy, gz = point_unpack(grid_voxel)
			if gz > uz then
				local dts = (context.dest_target_score or empty_table)[dest] or 0
				local covered = JazzAI_PackedHasCover(dest)
				if dts <= 0 and not covered then
					pscore = 0
				elseif JazzAI_HeightClimbBlocked(context, dest) and not (covered and dts > 0) then
					pscore = 0
				end
			end
		end
		local failed = policy.Required and pscore <= 0
		score = score + pscore
		if score_details then
			score_details[#score_details + 1] = (failed and "[FAILED] " or "") .. policy:GetEditorView()
			score_details[#score_details + 1] = pscore
		end
		if failed then
            ResumeInfiniteLoopDetection("AiCalc")
			return 0
		end
	end
	
	score = (base_score or 0) + score

	-- Soft stay penalty grows with consecutive useless turns (not a hard teleport).
	local stay_pen = context.jazz_sniper_stay_penalty or 0
	if stay_pen > 0 then
		local stay = context.unit_stance_pos
		if stay and stance_pos_dist(dest, stay) == 0 then
			score = score - stay_pen
			if score_details then
				score_details[#score_details + 1] = "SNIPER USELESS STAY"
				score_details[#score_details + 1] = -stay_pen
			end
		end
	end

	-- JAZZ-AI-007 / 008: recontact standoff / farm relocate / egress perch stay.
	if JazzAI_ScoreRecontactDest then
		local rec = JazzAI_ScoreRecontactDest(context, dest)
		if rec ~= 0 then
			score = score + rec
			if score_details then
				local stay = context.unit_stance_pos
				local perch = stay and stance_pos_dist(dest, stay) == 0
					and JazzAI_ContextStayIsEgressPerch and JazzAI_ContextStayIsEgressPerch(context)
				score_details[#score_details + 1] = perch and "EGRESS PERCH" or "RECONTACT"
				score_details[#score_details + 1] = rec
			end
		end
	end

	-- CMD-001 FallBack: prefer dest farther from nearest enemy + cover already via TakeCoverMul.
	if context.jazz_fallback and context.unit then
		local enemy = GetNearestEnemy and GetNearestEnemy(context.unit)
		if enemy then
			local stay = context.unit_stance_pos
			local cur_dist = stay and stance_pos_dist(stay, GetPackedPosAndStance(enemy)) or 0
			local dest_dist = stance_pos_dist(dest, GetPackedPosAndStance(enemy))
			if dest_dist < cur_dist then
				local close_pen = MulDivRound(cur_dist - dest_dist, 40, const.SlabSizeX)
				score = score - close_pen
				if score_details then
					score_details[#score_details + 1] = "FALLBACK CLOSE"
					score_details[#score_details + 1] = -close_pen
				end
			end
		end
	end

	-- JAZZ-AI-009: FallBack peel dest that breaks LoS and can OW the vacated tile.
	if JazzAI_DestIsBreakLosOverwatch and JazzAI_DestIsBreakLosOverwatch(context, dest) then
		local peel = JazzAI_BreakLosOwDestBonus or 220
		score = score + peel
		if score_details then
			score_details[#score_details + 1] = "BREAK LOS OW"
			score_details[#score_details + 1] = peel
		end
	end

	-- Rocketeer / Heavy / Ordnance: stay behind the nearest ally front.
	-- Mortars still want rear, but never indoors (Bombard breaks if AICheckIndoors).
	if context.jazz_rear_guard and context.unit then
		local enemy = GetNearestEnemy and GetNearestEnemy(context.unit)
		if enemy then
			local epos = GetPackedPosAndStance(enemy)
			local my_dist = stance_pos_dist(dest, epos) / const.SlabSizeX
			local front = my_dist
			for _, ally in ipairs(context.allies or empty_table) do
				if ally ~= context.unit and IsValid(ally) and not ally:IsDead() then
					local apos = (ally.ai_context and ally.ai_context.ai_destination)
						or (context.ally_pack_pos_stance and context.ally_pack_pos_stance[ally])
						or GetPackedPosAndStance(ally)
					if apos then
						-- Prefer outdoor rear for mortar: ignore indoor ally "front" when scoring.
						if context.jazz_need_outdoors and AICheckIndoors and AICheckIndoors(apos) then
							-- skip indoor allies as front reference
						else
							local ad = stance_pos_dist(apos, epos) / const.SlabSizeX
							if ad < front then
								front = ad
							end
						end
					end
				end
			end
			-- Penalize being as close or closer than the front line (want ≥2 tiles behind).
			if my_dist < front + 2 then
				local rear_pen = (front + 2 - my_dist) * 35
				score = score - rear_pen
				if score_details then
					score_details[#score_details + 1] = "REAR GUARD"
					score_details[#score_details + 1] = -rear_pen
				end
			end
		end
	end

	-- Mortar / Bombard: hard prefer outdoors (cannot Bombard from indoors).
	if context.jazz_need_outdoors and dest then
		local indoors = AICheckIndoors and AICheckIndoors(dest)
		if indoors then
			score = score - 400
			if score_details then
				score_details[#score_details + 1] = "MORTAR INDOORS"
				score_details[#score_details + 1] = -400
			end
		else
			score = score + 120
			if score_details then
				score_details[#score_details + 1] = "MORTAR OUTDOORS"
				score_details[#score_details + 1] = 120
			end
		end
	end

	-- CMD-003: non-perch OccupyHeights cling 2–10 to perch/officer/patient; no climb above anchor.
	if context.jazz_heights_cling then
		local cling = JazzAI_ScoreHeightsClingDest(context, dest)
		if cling ~= 0 then
			score = score + cling
			if score_details then
				score_details[#score_details + 1] = "HEIGHTS CLING"
				score_details[#score_details + 1] = cling
			end
		end
	end

	-- Machinegunner / pseudo-MG: soft tether to nearest live ally (POL-001 / MGSetup chase).
	if context.jazz_mg_tether and context.unit and dest then
		local nearest
		for _, ally in ipairs(context.allies or empty_table) do
			if ally ~= context.unit and IsValid(ally) and not ally:IsDead() then
				local apos = (ally.ai_context and ally.ai_context.ai_destination)
					or (context.ally_pack_pos_stance and context.ally_pack_pos_stance[ally])
					or GetPackedPosAndStance(ally)
				if apos then
					local ad = stance_pos_dist(dest, apos) / const.SlabSizeX
					if not nearest or ad < nearest then
						nearest = ad
					end
				end
			end
		end
		local tether = 12
		if nearest and nearest > tether then
			local pen = (nearest - tether) * 30
			score = score - pen
			if score_details then
				score_details[#score_details + 1] = "MG SQUAD TETHER"
				score_details[#score_details + 1] = -pen
			end
		end
	end

	-- Sniper optics: avoid CQB below OpticMinRange; prefer ideal (BDR + OpticReach) band.
	local optic_min = context.jazz_optic_min_range or 0
	local optic_ideal = context.jazz_optic_ideal_range or 0
	if (optic_min > 0 or optic_ideal > 0) and JazzAI_UnitHasSniperHoldKeyword and JazzAI_UnitHasSniperHoldKeyword(context.unit) then
		local best_enemy_dist
		for _, enemy in ipairs(context.enemies or empty_table) do
			if context.enemy_visible and context.enemy_visible[enemy] then
				local epos = context.enemy_pack_pos_stance and context.enemy_pack_pos_stance[enemy]
				if epos then
					local d = stance_pos_dist(dest, epos) / const.SlabSizeX
					if not best_enemy_dist or d < best_enemy_dist then
						best_enemy_dist = d
					end
				end
			end
		end
		if best_enemy_dist then
			if optic_min > 0 and best_enemy_dist < optic_min then
				local near_pen = (optic_min - best_enemy_dist) * 45
				score = score - near_pen
				if score_details then
					score_details[#score_details + 1] = "OPTIC TOO CLOSE"
					score_details[#score_details + 1] = -near_pen
				end
			elseif optic_ideal > 0 then
				local delta = abs(best_enemy_dist - optic_ideal)
				local band = Max(3, DivRound(optic_ideal, 4))
				if delta <= band then
					local bonus = MulDivRound(band - delta, 25, band)
					score = score + bonus
					if score_details then
						score_details[#score_details + 1] = "OPTIC SWEET SPOT"
						score_details[#score_details + 1] = bonus
					end
				elseif best_enemy_dist < optic_ideal - band then
					local close_pen = (optic_ideal - band - best_enemy_dist) * 20
					score = score - close_pen
					if score_details then
						score_details[#score_details + 1] = "OPTIC SHORT"
						score_details[#score_details + 1] = -close_pen
					end
				end
			end
		end
	end
	
	-- bombard zone modifier
	for _, zone in ipairs(g_Bombard) do
		local dist = zone:GetDist(x, y, z)
		local radius = zone.radius * const.SlabSizeX
		if dist <= radius then
			local mod = MulDivRound(dist, const.AIAvoidBombardEdge, radius) + MulDivRound(radius - dist, const.AIAvoidBombardCenter, radius)
			local loss = MulDivRound(score, 100 - mod, 100)
			if score_details and loss > 0 then
				score_details[#score_details + 1] = "BOMBARD ZONE"
				score_details[#score_details + 1] = -loss
			end
			score = Max(0, score - loss)
		end
	end
	
	-- apply modifiers from bias markers at the end
	if context.apply_bias then
		local unit = context.unit
		for _, marker in ipairs(g_BiasMarkers) do
			local bias = marker:GetAIBias(unit, dest)
			if bias ~= 100 then
				score = MulDivRound(score, bias, 100)
				if score_details then
					score_details[#score_details + 1] = string.format("Bias Marker %s (%%): ", marker.ID)
					score_details[#score_details + 1] = bias
				end
			end
		end
	end

	local crowd_mod = JazzAI_CrowdDangerModifier(context, dest)
	if score > 0 and crowd_mod ~= 100 then
		score = Max(0, MulDivRound(score, crowd_mod, 100))
		if score_details then
			score_details[#score_details + 1] = "CROWD/DANGER MOD (%)"
			score_details[#score_details + 1] = crowd_mod
		end
	end
	local cover_mod = JazzAI_CoverSpacingModifier(context, dest)
	if score > 0 and cover_mod ~= 100 then
		score = Max(0, MulDivRound(score, cover_mod, 100))
		if score_details then
			score_details[#score_details + 1] = "COVER SPACING MOD (%)"
			score_details[#score_details + 1] = cover_mod
		end
	end
	ResumeInfiniteLoopDetection("AiCalc")
	return score
end


function AIEnumValidDests(context)
	if type(JazzAI_ContextUsesJazzCombatAI) == "function" and not JazzAI_ContextUsesJazzCombatAI(context) then
		return JazzAI_VanillaEnumValidDests(context)
	end
    PauseInfiniteLoopDetection("AiCalc")
	local tStart = config.JAZZ_AIPerfLog and GetPreciseTicks() or nil
	local unit = context.unit
	local r = context.archetype.OptLocSearchRadius * const.SlabSizeX
	local ux, uy, uz = point_unpack(context.unit_grid_voxel)
	local px, py, pz = VoxelToWorld(ux, uy, uz)
	local bbox = box(px - r, py - r, 0, px + r + 1, py + r + 1, MapSlabsBBox_MaxZ)
	
	local dests, dest_added = {}, {}
	local function push_dest(x, y, z, context, dests, dest_added, ux, uy, uz)
		local gx, gy, gz = WorldToVoxel(x, y, z)
		
		if not IsCloser(gx, gy, gz, ux, uy, uz, context.archetype.OptLocSearchRadius) then
			return
		end
		if not CanOccupy(unit, x, y, z) then
			return
		end

		local world_voxel = point_pack(x, y, z)
		local dest = context.voxel_to_dest[world_voxel]
		if not dest then
			dest = stance_pos_pack(x, y, z, StancesList[context.archetype.PrefStance])
		end
		if not dest_added[dest] then
			dests[#dests + 1] = dest
			dest_added[dest] = true
		end
	end

	ForEachPassSlab(bbox, push_dest, context, dests, dest_added, ux, uy, uz)

	-- add current pos
	if not dest_added[context.unit_stance_pos] then
		local x, y, z = stance_pos_unpack(context.unit_stance_pos)
		if CanOccupy(unit, x, y, z) then
			dests[#dests + 1] = context.unit_stance_pos
			dest_added[context.unit_stance_pos] = true
		end
	end

	-- add from context.destinations
	for _, dest in ipairs(context.destinations) do
		if not dest_added[dest] then
			dests[#dests + 1] = dest
		end
	end

	dests = CollapsePoints(dests, 1)
	for _, dest in ipairs(context.important_dests) do
		table.insert_unique(dests, dest)
	end

	-- M1 open slabs: OptLoc radius 55–100 can yield 2k–3k dests; TakeCover scores each × enemies.
	local uncapped = #dests
	local capped_out = 0
	local cap = JAZZ_AI_PERF_OPTLOC_DEST_CAP or 200
	local cap_fn = rawget(_G, "JAZZ_AICapOptLocCandidates") or JAZZ_AICapOptLocCandidates
	local strategy_kept = 0
	if uncapped > cap and type(cap_fn) == "function" then
		dests, capped_out, strategy_kept = cap_fn(unit, context, dests, cap)
		strategy_kept = strategy_kept or 0
	end
	NetUpdateHash("AIEnumValidDests_Cap", GameTime(), uncapped, #dests, capped_out, cap, strategy_kept)

    ResumeInfiniteLoopDetection("AiCalc")
	if tStart then
		JAZZ_AIPerfLog("EnumDests unit=%s ms=%d dests=%d uncapped=%d capped=%d strategy=%d radius=%s",
			tostring(unit.unitdatadef_id or unit.class), GetPreciseTicks() - tStart,
			#dests, uncapped, capped_out, strategy_kept, tostring(context.archetype.OptLocSearchRadius))
	end
	return dests
end

function AIFindOptimalLocation(context, dest_score_details)
	if type(JazzAI_ContextUsesJazzCombatAI) == "function" and not JazzAI_ContextUsesJazzCombatAI(context) then
		return JazzAI_BeastFindOptimalLocation(context)
	end
    PauseInfiniteLoopDetection("AiCalc")
	local tStart = config.JAZZ_AIPerfLog and GetPreciseTicks() or nil
	if context.best_dest then
		-- optimal location doesn't change across behaviors, no need to recalc it
        ResumeInfiniteLoopDetection("AiCalc")
		return context.best_dest
	end

	local unit = context.unit
	-- JAZZ-AI-SNIPER-001: prior useless turns → soft-downweight current high ground / stay.
	JazzAI_ApplySniperUselessBiasToContext(context)
	context.best_dests = {}

	local r = context.archetype.OptLocSearchRadius * const.SlabSizeX
	local ux, uy, uz = point_unpack(context.unit_grid_voxel)
	local px, py, pz = VoxelToWorld(ux, uy, uz)
	local bbox = box(px - r, py - r, 0, px + r + 1, py + r + 1, MapSlabsBBox_MaxZ)
	context.best_score = 0
	local unit_voxels = {}
	local dest_scores = {}
	
	local policies = table.ifilter(context.archetype.OptLocPolicies, function(idx, policy) return policy:MatchUnit(unit) end)
	local scored = 0
	
	for _, dest in ipairs(context.all_destinations) do
		scored = scored + 1
		local x, y, z = stance_pos_unpack(dest)
		local gx, gy, gz = WorldToVoxel(x, y, z)
		local world_voxel = point_pack(x, y, z)
		local grid_voxel = point_pack(gx, gy, gz)
		--eval_voxel(x, y, z, context, ux, uy, uz)
		
		if not context.voxel_to_dest[world_voxel] then
			context.voxel_to_dest[world_voxel] = dest
		end
		local scores
		if dest_score_details then
			scores = {}
			dest_score_details[dest] = scores
		end
		table.iclear(unit_voxels)
		local score = AIScoreDest(context, policies, dest, grid_voxel, 0, unit_voxels, scores)
		if score > 0 then
			context.best_score = Max(context.best_score, score)
			local threshold = MulDivRound(context.best_score, const.AIDecisionThreshold, 100)
			if score >= threshold then
				dest_scores[dest] = score
				context.best_dests[#context.best_dests + 1] = dest
				for i = #context.best_dests, 1, -1 do		
					local dest = context.best_dests[i]
					if dest_scores[dest] < threshold then
						table.remove(context.best_dests, i)
					end
				end
			end
		end
		if scores then
			scores.final_score = score
		end
	end

	
	
	-- check if a best dest candidate is on our starting voxel, default to it
	for _, dest in ipairs(context.best_dests) do
		if stance_pos_dist(context.unit_stance_pos, dest) == 0 then
			context.best_dest = dest
		end
	end
	
	if not context.best_dest and #(context.best_dests or empty_table) > 0 then
		if #(context.best_dests or empty_table) > 15 then
			context.collapsed = CollapsePoints(context.best_dests, 1)
		else
			context.collapsed = context.best_dests
		end
		local pf_dests = {}
		for i, dest in ipairs(context.collapsed) do
			local x, y, z = stance_pos_unpack(dest)
			pf_dests[i] = point(x, y, z)
		end
		
		context.best_dest_path = pf.GetPosPath(unit, pf_dests)
		if #(context.best_dest_path or empty_table) > 0 then
			local voxel = point_pack(SnapToPassSlabXYZ(context.best_dest_path[1]))
			local dest = context.voxel_to_dest[voxel]
			if not dest then
				-- try non-snapped
				voxel = point_pack(context.best_dest_path[1])
				dest = context.voxel_to_dest[voxel]
			end
			--assert(dest and (not dest_score_details or dest_score_details[dest]))
			context.best_dest = dest 
		end
	end
	
	context.dest_scores = dest_scores
	context.best_dest = context.best_dest or context.voxel_to_dest[context.unit_world_voxel] or context.unit_stance_pos
	if context.dest_combat_path[context.best_dest] then
		table.insert_unique(context.important_dests, context.best_dest)
		table.insert_unique(context.destinations, context.best_dest)
	end
    ResumeInfiniteLoopDetection("AiCalc")
	if tStart then
		JAZZ_AIPerfLog("OptLoc unit=%s ms=%d scored=%d best_score=%s policies=%d",
			tostring(unit.unitdatadef_id or unit.class), GetPreciseTicks() - tStart,
			scored, tostring(context.best_score or 0), #(policies or empty_table))
	end
	return context.best_dest
end

function AICalcPathDistances(context)
    PauseInfiniteLoopDetection("AiCalc")
	local unit = context.unit
	local path_voxels, voxel_dist, total_dist
	if context.best_dest_path then 
		path_voxels, voxel_dist, total_dist = CalcPathVoxels(context.best_dest_path)
	end
	context.path_voxels = path_voxels
	context.path_to_target = table.copy(path_voxels or empty_table)
	context.voxel_dist = voxel_dist
	context.total_dist = total_dist
		
	-- calc distance to optimal location from each dest
	if path_voxels and voxel_dist then
		AICalcDistancesFromReachableLocations(context) -- will add path nodes to path_voxels and voxel_dist
	else
		-- no path to target, use default distances on all reachable voxels
		context.dest_dist = {}
	end
    ResumeInfiniteLoopDetection("AiCalc")
end




function ApplyDamagePrediction(attacker, action, args, actionResult)
    PauseInfiniteLoopDetection("AiCalc")
	local target = args and args.target
	local target_spot_group = args and args.target_spot_group
	local targetIsUnit = IsKindOf(target, "Unit")
	local targetIsTrap = IsKindOf(target, "Trap")
	local targetIsPoint = IsPoint(target)
	
	if not target or (not targetIsUnit and not targetIsPoint and not targetIsTrap) then 
        ResumeInfiniteLoopDetection("AiCalc") 
        return end

	-- Save trap explosion meshes from clear to prevent flicker.
	local trapExplosions = s_PredictedTrapExplosions
	s_PredictedTrapExplosions = false
	
	-- Save aoe explosions from clear to prevent flicker.
	local aoeObjs = s_PredictedAOEObjs
	s_PredictedAOEObjs = false
	
	-- Clear old prediction
	ClearDamagePrediction()
	s_PredictedHighlightedObjs = s_PredictedHighlightedObjs or {}
	s_PredictedTrapExplosions = s_PredictedTrapExplosions or {}
	s_PredictedAOEObjs = s_PredictedAOEObjs or {}
	if not targetIsPoint and target:IsDead() then
		lClearPredictedExplosions(trapExplosions)
        ResumeInfiniteLoopDetection("AiCalc")
		return
	end

	-- Additional info needed for prediction icon
	local weapon1, weapon2 = attacker and action:GetAttackWeapons(attacker)
	local ignore_cover = IsKindOf(weapon1, "Firearm") and weapon1.IgnoreCoverReduction > 0 or IsKindOf(weapon2, "Firearm") and weapon2.IgnoreCoverReduction > 0
	local aimType = action.AimType
	local attackerPosition
	if IsPoint(target) and aimType ~= "cone" then
		attackerPosition = target
	elseif args and args.step_pos then
		attackerPosition = args.step_pos
	else
		attackerPosition = attacker:GetPos()
	end
	if not ignore_cover and targetIsUnit then
		ignore_cover = not target:IsAware()
	end
	
	actionResult = actionResult or action:GetActionResults(attacker, args) or empty_table
	local attackResultHits = table.icopy(actionResult)
	table.iappend(attackResultHits, actionResult.area_hits)
	table.iappend(s_PredictionNoLofTargets, actionResult.no_lof_targets or empty_table)
	for _, obj in ipairs(s_PredictionNoLofTargets) do
		if IsKindOf(obj, "Unit") then
			ObjModified(obj)
			if obj.ui_badge and not obj:IsDead() then
				obj.ui_badge:SetActive(true, "dmg")
			end
		end
	end
		
	if #attackResultHits == 0 then
		lClearPredictedAOE(aoeObjs)
		lClearPredictedExplosions(trapExplosions)
        ResumeInfiniteLoopDetection("AiCalc")
		return
	end

	local stealthKill = (actionResult.stealth_kill_chance or 0) > 0 and actionResult.stealth_kill_chance
	local hideConditional = false
	if actionResult and actionResult.chance_to_hit then
		hideConditional = CthVisible() and actionResult.chance_to_hit == 0
	end
	
	local results = {}
	if not targetIsPoint then
		results[target] = { total_damage = 0, direct_hit_damage = 0, stray_hit_damage = 0, obstructed = false, death = false }
	end
	local function lApplyResultsToPrediction(hits, action)
		for i, hit in ipairs(hits) do
			local obj = hit.obj
			if IsKindOf(obj, "CombatObject") and obj:IsDead() then goto continue end
			if not IsKindOfClasses(obj, "CombatObject", "Destroyable") then goto continue end
			
			if not IsKindOf(obj, "DamagePredictable") and false then -- Disabled in 184705
				-- highlight only
				if ShouldDestroyObject(obj) then
					SetInteractionHighlightRecursive(obj, true, true)
					s_PredictedHighlightedObjs[#s_PredictedHighlightedObjs + 1] = obj
				end
				goto continue
			end

			-- Special highlight for those hit by aoe
			if hit.aoe or IsOverwatchAction(action.id) then
				if not table.find(aoeObjs, obj) then
					if IsKindOf(obj, "Unit") then
						if (hit.aoe_type or "none") == "none" then
							obj:SetHighlightReason("area target", true)
						end
					elseif not IsKindOf(obj, "DamagePredictable") then
						if ShouldDestroyObject(obj) then
							SetInteractionHighlightRecursive(obj, true, true)
						end
					else
						obj:SetObjectMarking(3)
					end
				end
				
				s_PredictedAOEObjs[#s_PredictedAOEObjs + 1] = obj
			end
			
			if not IsKindOf(obj, "DamagePredictable") then
				goto continue
			end
			
			if IsKindOf(obj, "Trap") then
				if not obj:HitWillDamage(hit) then goto continue end
				SetInteractionHighlightRecursive(obj, true, true)
				s_PredictedHighlightedObjs[#s_PredictedHighlightedObjs + 1] = obj
			end

			local unit_dmg = results[obj] or { total_damage = 0, direct_hit_damage = 0, stray_hit_damage = 0, obstructed = false, death = false }
			results[obj] = unit_dmg
			unit_dmg.total_damage = unit_dmg.total_damage + hit.damage
			if hit.stray then
				unit_dmg.stray_hit_damage = unit_dmg.stray_hit_damage + hit.damage
			elseif not hit.aoe then
				unit_dmg.direct_hit_damage = unit_dmg.direct_hit_damage + hit.damage		
			end
			if hit.stuck then unit_dmg.obstructed = true end
			
			if IsKindOf(obj, "Unit") then
				if not obj:HasStatusEffect("Exposed") and hit.effects.Exposed and not s_PredictedExposedUnits[obj] then
					s_PredictedExposedUnits[obj] = true
					s_PredictedExposedUnits[#s_PredictedExposedUnits + 1] = obj
				end
				
				if not ignore_cover then
					local cover, any, coverage = obj:GetCoverPercentage(attackerPosition)
					if cover then
						-- Mock numbers for testing whether the cover counts as exposed.
						local value = 50
						local exposedValue = 100
						local coverEffectResult = InterpolateCoverEffect(coverage, value, exposedValue)
						-- Place the icon only if not considered exposed.
						if coverEffectResult ~= exposedValue then
							results[obj].cover = true
						end
					end
				end
				
				if not hit.ignore_armor and hit.armor then
					local armor, armorIcon, iconPath = obj:IsArmored(target_spot_group)
					-- It's possible for an aimed aoe shot to hit the armor of another body part.
					-- We don't show the armor icon in this case.
					if armor and armorIcon then
						results[obj].armor = iconPath .. (hit.armor_pen and hit.armor_pen[armor] and "ignored_" or "") .. armorIcon
					end
				end
			end
			
			::continue::
		end
		
		for obj, data in pairs(results) do
			local predictionIcon = false
			if data.obstructed then
				predictionIcon = "ObstructedIcon"
			elseif data.cover then
				predictionIcon = (s_PredictedExposedUnits[obj] or obj:HasStatusEffect("Exposed")) and "CoverExposeIcon" or "CoverIcon"
			elseif data.armor then
				predictionIcon = data.armor
			else
				-- Set a fake icon so the badge can at least activate and show
				-- that the unit is in range of the attack.
				predictionIcon = "InRange"
			end
			obj.SmallPotentialDamageIcon = predictionIcon
			
			local death = false
			obj.PotentialDamage = data.total_damage - data.direct_hit_damage - data.stray_hit_damage		
			if not hideConditional or obj ~= target then
				if args.multishot then
					local shot_damage = data.direct_hit_damage / Max(1, args.num_shots or 1)
					obj.PotentialDamageConditional = shot_damage
					obj.PotentialSecondaryConditional = data.direct_hit_damage - shot_damage
					if targetIsTrap and obj == target then
						death = data.total_damage >= obj:GetTotalHitPoints()
					else
						death = data.total_damage - obj.PotentialSecondaryConditional >= obj:GetTotalHitPoints()
					end
				else
					obj.PotentialDamageConditional = data.direct_hit_damage
					obj.PotentialSecondaryConditional = data.stray_hit_damage
					death = data.total_damage - data.stray_hit_damage >= obj:GetTotalHitPoints()
				end
			end
			data.death = death

			obj.StealthKillChance = stealthKill or -1
			obj.LargePotentialDamageIcon = stealthKill and "PotentialDeathIcon"
			
			table.insert_unique(PredictedDamageUnits, obj)
			ObjModified(obj)
			if obj.ui_badge and not obj:IsDead() then
				obj.ui_badge:SetActive(true, "dmg")
			end
		end
	end
	
	lApplyResultsToPrediction(attackResultHits, action)
	
	-- Create trap explosion predictions for traps that will explode due to the attack.
	local traps = {}
	for target, data in pairs(results) do
		if data.death and IsKindOf(target, "Trap") and target.discovered_trap and target.visible and (not IsKindOf(target, "BoobyTrappable") or target.boobyTrapType == const.BoobyTrapExplosive) then
			traps[#traps + 1] = target
		end
	end
	
	local newExplosionMeshes = traps and {}
	for i, t in ipairs(traps) do
		local aoeParams = t:GetAreaAttackParams(nil, attacker)
		local explosion_pos = t:GetPos()
		if not explosion_pos:IsValidZ() then explosion_pos = explosion_pos:SetTerrainZ() end
		
		local range = aoeParams.max_range * const.SlabSizeX
		local step_positions, step_objs, los_values = GetAOETiles(explosion_pos, aoeParams.stance, range)
		local existingMeshIdx = table.find(trapExplosions, "source", t)
		local explosionMesh = CreateAOETilesCircle(step_positions, step_objs, existingMeshIdx and trapExplosions[existingMeshIdx], explosion_pos, range, los_values, "ExplodingBarrelRange_Tiles")
		explosionMesh:SetColorFromTextStyle("GrenadeRange")
		explosionMesh.source = t
		
		newExplosionMeshes[#newExplosionMeshes + 1] = explosionMesh
		if existingMeshIdx then table.remove(trapExplosions, existingMeshIdx) end
	end
	
	local aoeObjectsLeftover = table.subtraction(aoeObjs or empty_table, s_PredictedAOEObjs)
	lClearPredictedAOE(aoeObjectsLeftover)
	
	s_PredictedTrapExplosions = newExplosionMeshes
	lClearPredictedExplosions(trapExplosions)
	ResumeInfiniteLoopDetection("AiCalc")
end



function ApproachInteractableAI:Think(unit, debug_data)
    PauseInfiniteLoopDetection("AiCalc")
	local interactable = unit.ai_context and unit.ai_context.target_interactable
	if not interactable then
		assert(false, "ApproachInteractableAI doesn't have a target_interactable set")
		ResumeInfiniteLoopDetection("AiCalc")
		return
	end
	
	self:BeginStep("think", debug_data)
		local context = unit.ai_context
	
		self:BeginStep("destinations", debug_data)
			AIFindDestinations(unit, context)
		self:EndStep("destinations", debug_data)
	
		-- skip evaluation of optimal locations, use the interactable position
		local interaction_pos = unit:GetInteractionPosWith(interactable) or interactable:GetPos()
		context.best_dest = stance_pos_pack(interaction_pos, unit.stance)
	
		self:BeginStep("end of turn location", debug_data)
			AICalcPathDistances(context)
			AIPrecalcDamageScore(context)
			unit.ai_context.ai_destination = AIScoreReachableVoxels(context, self.EndTurnPolicies, self.OptLocWeight, debug_data and debug_data.reachable_scores)
		self:EndStep("end of turn location", debug_data)
		self:BeginStep("movement action", debug_data)
			context.movement_action = AIChooseMovementAction(context)
		self:EndStep("movement action", debug_data)
	self:EndStep("think", debug_data)
    ResumeInfiniteLoopDetection("AiCalc")
end

function CustomAI:Think(unit, debug_data)
    PauseInfiniteLoopDetection("AiCalc")
	self:BeginStep("think", debug_data)
		local context = unit.ai_context
	
		self:BeginStep("enum dests", debug_data)
			self:EnumDestinations(unit, context)
		self:EndStep("enum dests", debug_data)
		
		self:BeginStep("optimal location", debug_data)
			if not self:PickOptimalLoc(unit, context, debug_data) then
				AIFindOptimalLocation(context, debug_data and debug_data.optimal_scores)
			end
		self:EndStep("optimal location", debug_data)
	
		self:BeginStep("end of turn location", debug_data)
			if self.override_attack_id ~= "" then
				context.override_attack_id = self.override_attack_id
			end
			if self.override_cost_id and CombatActions[self.override_cost_id] then
				context.override_attack_cost = CombatActions[self.override_cost_id]:GetAPCost(unit)
			end
			if not self:EvalDamageScore(unit, context) then
				AIPrecalcDamageScore(context)
			end
			context.override_attack_id = nil
			context.override_attack_cost = nil
			if not self:PickEndTurnLoc(unit, context, debug_data) then
				local policies = self:PickEndTurnPolicies(unit, context) or self.EndTurnPolicies
				unit.ai_context.ai_destination = AIScoreReachableVoxels(context, policies, self.OptLocWeight, debug_data and debug_data.reachable_scores)
			end
		self:EndStep("end of turn location", debug_data)
		self:BeginStep("movement action", debug_data)
			context.movement_action = AIChooseMovementAction(context)
		self:EndStep("movement action", debug_data)
	self:EndStep("think", debug_data)
    ResumeInfiniteLoopDetection("AiCalc")
end


function AIGetWeaponCheckRange(unit, weapon, action)
	if type(JazzAI_UsesJazzCombatAI) == "function" and not JazzAI_UsesJazzCombatAI(unit) then
		return JazzAI_VanillaGetWeaponCheckRange(unit, weapon, action)
	end
	if IsKindOf(weapon, "MeleeWeapon") then
		local tiles = unit.body_type == "Large animal" and 2 or 1
		local range = (2 * tiles + 1) * const.SlabSizeX / 2
		return range, true
	elseif IsKindOf(weapon, "Firearm") then
		local max_range = (weapon.WeaponRange - 1) * const.SlabSizeX
		--if action.AimType ~= "cone" then
		--	max_range = 15 * max_range / 10
		--end
		return max_range
	end
end




function AICalcAOETargetPoints(context, min_range, max_range, max_radius)
	local target_pts = {}
	local unit = context.unit
	local enemies = context.enemies
	
	
	-- add enemy positions
	for i, enemy in ipairs(enemies) do
		if VisibilityCheckAll(unit, enemy, nil, const.uvVisible) then
			target_pts[#target_pts + 1] = context.enemy_pos[enemy]
		end

		if enemy.last_attack_pos and VisibilityCheckAll(unit, enemy.last_attack_pos, nil, const.uvVisible) then
			target_pts[#target_pts + 1] = enemy.last_attack_pos
		end
	end
	
	-- Blind grenade/cone fallback: last-known pos only. Do not ForEachPassSlab-scout
	-- when visible enemies already filled target_pts — JAZZ used to call
	-- AIPickScoutLocation on every signature Precalc (Dump hang on 513 maps).
	local lastknownpos = context.unit.last_known_enemy_pos
	if not lastknownpos and #target_pts == 0 then
		lastknownpos = AIPickScoutLocation(unit)
	end
	if lastknownpos and VisibilityCheckAll(unit, lastknownpos, nil, const.uvVisible) then
		target_pts[#target_pts + 1] = lastknownpos
	end

	local num_targets = #target_pts
	-- add midpoints of enemy pairs
	for i = 1, num_targets - 1 do
		for j = i + 1, num_targets do
			local pt = (target_pts[i] + target_pts[j]) / 2
			if not max_radius or pt:Dist(target_pts[i]) <= max_radius then
				target_pts[#target_pts + 1] = pt
			end
		end
	end
	
	-- add midpoints of enemy triples
	for i = 1, num_targets - 2 do
		for j = i + 1, num_targets - 1 do
			for k = j + 1, num_targets do
				local pt = (target_pts[i] + target_pts[j] + target_pts[k]) / 3
				if not max_radius or pt:Dist(target_pts[i]) <= max_radius then
					target_pts[#target_pts + 1] = pt
				end
			end
		end
	end
	--print(target_pts)
	-- filter out target points not in range
	AIFilterTargetPoints(unit, target_pts, min_range, max_range)
	--print(target_pts)
	--print(min_range/ const.SlabSizeX)
	--print(max_range/ const.SlabSizeX)
	
	return target_pts
end


function AIPrecalcConeTargetZones(context, action_id, additional_target_pt, stance)
	if context.target_locked then return {} end
	
	local unit = context.unit
	local weapon = context.weapon
	local params = weapon:GetAreaAttackParams(action_id, unit)

	local min_range = (params.min_range or 2) * const.SlabSizeX
	local max_range = (params.max_range or 10) * const.SlabSizeX

	local target_pts = AICalcAOETargetPoints(context, min_range, max_range)
	if additional_target_pt then
		target_pts[#target_pts + 1] = additional_target_pt
	end

	-- calc cone areas for each remaining target point
	local zones = {}
	local cone_angle = params.cone_angle
	local scale_ow = (action_id == "Overwatch" or action_id == "MGSetup" or action_id == "MGRotate")
		and weapon and weapon.GetOverwatchConeAngle
	local targets = {}
	local attack_pos = unit:GetPos() -- make sure we're using the current position in case the unit has moved
	local units = table.copy(context.enemies)
	table.iappend(units, GetAllAlliedUnits(unit))
	local unit_sight = unit:GetSightRadius()
	
	for zi, pt in ipairs(target_pts) do
		local dir = pt - attack_pos
		if dir:Len() > 0 then
			local target_pos = (attack_pos + SetLen(dir, max_range)):SetTerrainZ()
			local zone = {
				target_pos = target_pos,
				units = {},
			}
			zones[#zones + 1] = zone
		
			local angle = CalcOrientation(attack_pos, pt)
			local zone_cone = cone_angle
			if scale_ow and not weapon.emplacement_weapon then
				zone_cone = weapon:GetOverwatchConeAngle(weapon:GetOverwatchConeDistTiles(attack_pos, pt))
			end
			local los_any, los_targets = CheckLOS(units, unit, unit:GetDist(target_pos), nil, zone_cone, angle)
			if los_any then
				for i, target_unit in ipairs(units) do
					if los_targets[i] and IsValidTarget(target_unit) then
						zone.units[#zone.units + 1] = target_unit
						table.insert_unique(targets, target_unit)
					end
				end
			end
		end
	end
	
	local check_ally
	if action_id == "Overwatch" then
		local atk_action = context.default_attack
		local aim_type = atk_action.AimType
		local is_aoe = aim_type == "cone" or aim_type == "aoe" or aim_type == "parabola aoe" or aim_type == "line aoe"
		check_ally = not is_aoe
	end
	
	-- filter LOS targets
	--local max_distance = Min(unit_sight, weapon:GetMaxRange())
	local max_distance =  weapon:GetMaxRange()
	local los_any, los_targets = CheckLOS(targets, unit, max_distance)
	if not los_any then
		for _, zone in ipairs(zones) do
			table.iclear(zone.units)
		end
		return zones
	end
	for i = #targets, 1, -1 do
		if not los_any or not los_targets[i] then
			for _, zone in ipairs(zones) do
				table.remove_value(zone.units, targets[i])
			end
			table.remove(targets, i)
		end
	end
	-- check chance to hit
	local targets_attack_data = GetLoFData(unit, targets, {
		obj = unit,
		action_id = context.default_attack.id,
		weapon = weapon,
		stance = unit.stance,
		range = max_distance,
		target_spot_group = "Torso",
		prediction = true,
	})
	local action = CombatActions[action_id]
	local args = { target_spot_group = false, aim = 4 }
	if action.id == "MGSetup" then
		return zones
	end
	for i, attack_data in ipairs(targets_attack_data) do
		local target = targets[i]
		local chance_to_hit = 0
		if attack_data and not attack_data.stuck then
			for j, hit_info in ipairs(attack_data.lof) do
				if not check_ally or hit_info.ally_hits_count == 0 then
					args.target_spot_group = hit_info.target_spot_group
					chance_to_hit = unit:CalcChanceToHit(target, action, args, "chance_only")
					if chance_to_hit > 0 then
						break
					end
				end
			end
		end
		if chance_to_hit == 0 then
			for _, zone in ipairs(zones) do
				table.remove_value(zone.units, target)
			end
		end
	end
	return zones
end



function AIPickScoutLocation(unit)
	-- Vanilla is 5*guim. JAZZ had 80*guim (~67 tiles) + ForEachPassSlab through
	-- MapSlabsBBox_MaxZ — that hangs Dump signature Precalc on 513 maps (M3).
	local AIScoutLocationSearchRadius = 5 * guim

	-- pick a new position around alive enemy randomly, prefer non-hidden enemies
	local enemies = GetAllEnemyUnits(unit)
	
	if #enemies == 0 then
		return
	end

	local targets
	local nearest, nearby = {}, {}
	for _, enemy in ipairs(enemies) do
		local dist = unit:GetDist(enemy)
		if dist <= AIScoutLocationSearchRadius then
			nearest[#nearest + 1] = enemy
			targets = nearest
		elseif dist <= 2*AIScoutLocationSearchRadius then
			nearby[#nearby + 1] = enemy
			targets = targets or nearby
		end
	end
	targets = targets or enemies
	local enemy = table.interaction_rand(enemies, "Combat")
	
	local ux, uy, uz = enemy:GetGridCoords()
	local px, py, pz = VoxelToWorld(ux, uy, uz)
	local r = AIScoutLocationSearchRadius
	local bbox = box(px - r, py - r, 0, px + r + 1, py + r + 1, MapSlabsBBox_MaxZ)
	
	local dests, dest_added = {}, {}
	local function push_dest(x, y, z, dests, dest_added, ux, uy, uz)
		if #dests >= 64 then
			return
		end
		local gx, gy, gz = WorldToVoxel(x, y, z)
		
		if not IsCloser(gx, gy, gz, ux, uy, uz, AIScoutLocationSearchRadius) then
			return
		end
				
		local world_voxel = point_pack(x, y, z)
		if not dest_added[world_voxel] then
			dests[#dests + 1] = world_voxel
			dest_added[world_voxel] = true
		end		
	end
	
	local t0 = config.JAZZ_AIPerfLog and GetPreciseTicks() or nil
	ForEachPassSlab(bbox, push_dest, dests, dest_added, ux, uy, uz)
	if t0 then
		JAZZ_AIPerfLog("ScoutLoc unit=%s dests=%d ms=%d",
			unit.unitdatadef_id or "?", #dests, GetPreciseTicks() - t0)
	end
	
	if #dests > 0 then
		local voxel = table.interaction_rand(dests, "Combat")
		local x, y, z = point_unpack(voxel)
		return point(x, y, z)
	end	
end

-- JAZZ-AI-PERF-001 / CMD-002: wrap AITurn (assign act slots, then gated timing).
g_JAZZ_CombatAITurnBase = rawget(_G, "g_JAZZ_CombatAITurnBase") or false
g_JAZZ_CombatAITurnFn = rawget(_G, "g_JAZZ_CombatAITurnFn") or false

local function JazzAI_InstallCombatAITurnWrap()
	if type(Combat) ~= "table" then
		return false
	end
	local current = Combat.AITurn
	local ourFn = rawget(_G, "g_JAZZ_CombatAITurnFn")
	if type(current) ~= "function" then
		return false
	end
	if ourFn and current == ourFn then
		return true
	end
	if current ~= ourFn then
		rawset(_G, "g_JAZZ_CombatAITurnBase", current)
	elseif not rawget(_G, "g_JAZZ_CombatAITurnBase") then
		return false
	end
	local function wrap(self, team)
		if type(rawget(_G, "JazzAI_AssignTeamActSlots")) == "function" then
			JazzAI_AssignTeamActSlots(team)
		end
		local t0 = config.JAZZ_AIPerfLog and GetPreciseTicks() or nil
		local base_fn = rawget(_G, "g_JAZZ_CombatAITurnBase")
		base_fn(self, team)
		if t0 then
			JAZZ_AIPerfLog("AITurn side=%s ms=%d units=%d",
				tostring(team and team.side), GetPreciseTicks() - t0,
				team and team.units and #team.units or 0)
		end
	end
	rawset(_G, "g_JAZZ_CombatAITurnFn", wrap)
	Combat.AITurn = wrap
	return true
end

JazzAI_InstallCombatAITurnWrap()

-- JAZZ-AI-MED-001 / MED-001: vanilla AISelectHealTarget gated on MaxHp (default 70%)
-- and only counted status id "Bleeding", so light bleed above the HP gate and all
-- BleedingMedium/Heavy stacks never scored → AIActionBandage never treated them.
local function JazzAI_AllyHasBleed(ally)
	if not ally then
		return false
	end
	if type(rawget(_G, "JazzHasAnyBleed")) == "function" then
		return JazzHasAnyBleed(ally)
	end
	return ally:HasStatusEffect("Bleeding")
		or ally:HasStatusEffect("BleedingMedium")
		or ally:HasStatusEffect("BleedingHeavy")
end

local function JazzAI_BleedScoreBonus(ally, bleed_weight)
	if not JazzAI_AllyHasBleed(ally) then
		return 0
	end
	local w = bleed_weight or 30
	if ally:HasStatusEffect("BleedingHeavy") then
		return w + w
	end
	if ally:HasStatusEffect("BleedingMedium") then
		return w + DivRound(w, 2)
	end
	return w
end

function AISelectHealTarget(context, dest, grid_voxel, heal_policy)
	if context.voxel_heal_score[grid_voxel] then
		return context.voxel_heal_target[grid_voxel], context.voxel_heal_score[grid_voxel]
	end

	local best_target, best_score = false, 0
	local dx, dy, dz = stance_pos_unpack(dest)
	local ppos = point_pack(dx, dy, dz)
	local max_hp = heal_policy.MaxHp or 70
	local bleed_w = heal_policy.BleedingWeight or 30
	local hp_w = heal_policy.HpWeight or 100
	local self_mod = heal_policy.SelfHealMod or 50
	local can_use_mod = heal_policy.CanUseMod or 100

	for _, ally in ipairs(context.allies) do
		if not ally:IsDead() then
			local hpp = MulDivRound(ally.HitPoints, 100, Max(1, ally.MaxHitPoints))
			local bleeding = JazzAI_AllyHasBleed(ally)
			-- Bleed bypasses the MaxHp gate so fresh / high-HP bleeds still get treated.
			if bleeding or hpp <= max_hp then
				local score = 0
				if ally == context.unit or IsMeleeRangeTarget(context.unit, ppos, nil, ally) then
					score = MulDivRound(100 - hpp, hp_w, 100) + JazzAI_BleedScoreBonus(ally, bleed_w)
					-- Self-bleed stays urgent: do not apply SelfHealMod penalty while bleeding.
					if ally == context.unit and not bleeding then
						score = MulDivRound(score, self_mod, 100)
					end
				end
				if score > best_score then
					best_target, best_score = ally, score
				end
			end
		end
	end

	if best_score <= 0 then
		best_target, best_score = false, 0
	else
		local ap_at_dest = context.dest_ap[dest] or 0
		local kit_ap = (CombatActions.Bandage and CombatActions.Bandage.ActionPoints) or (2 * const.Scale.AP)
		local field_ap = const.Scale.AP
		local field_action = CombatActions.JazzBandage
		if field_action and field_action.GetAPCost then
			local cost = field_action:GetAPCost(context.unit)
			if type(cost) == "number" and cost > 0 then
				field_ap = cost
			end
		end
		if ap_at_dest >= kit_ap or ap_at_dest >= field_ap then
			best_score = MulDivRound(best_score, can_use_mod, 100)
		end
	end

	context.voxel_heal_target[grid_voxel] = best_target
	context.voxel_heal_score[grid_voxel] = best_score
	return best_target, best_score
end

-- JAZZ-AI-ROLE-004: after a descent, do not reclimb a bare roof for 2 turns.
MapVar("JazzAI_HeightHysteresis", {})

function JazzAI_DestVoxelZ(dest)
	if not dest then
		return false
	end
	local x, y, z = stance_pos_unpack(dest)
	local vx, vy, vz = WorldToVoxel(x, y, z)
	return vz
end

function JazzAI_HeightClimbBlocked(context, dest)
	local unit = context and context.unit
	if not unit or not dest then
		return false
	end
	local rec = JazzAI_HeightHysteresis and JazzAI_HeightHysteresis[unit.handle]
	if not rec or not rec.descended_turn then
		return false
	end
	local turn = g_Combat and g_Combat.current_turn or 0
	return turn < rec.descended_turn + 2
end

function JazzAI_NoteHeightHysteresis(context, dest)
	local unit = context and context.unit
	if not unit or not dest then
		return
	end
	JazzAI_HeightHysteresis = JazzAI_HeightHysteresis or {}
	local vz = JazzAI_DestVoxelZ(dest)
	if not vz then
		return
	end
	local rec = JazzAI_HeightHysteresis[unit.handle] or {}
	local last_z = rec.last_z
	local turn = g_Combat and g_Combat.current_turn or 0
	if last_z and vz <= last_z - 1 then
		rec.descended_turn = turn
	end
	rec.last_z = vz
	JazzAI_HeightHysteresis[unit.handle] = rec
end

-- JAZZ-AI-SNIPER-001: hold when a usable shot exists; useless streak soft-downweights HighGround/stay.
g_JAZZ_AIScoreReachableVoxelsBase = rawget(_G, "g_JAZZ_AIScoreReachableVoxelsBase") or false
g_JAZZ_AIScoreReachableVoxelsFn = rawget(_G, "g_JAZZ_AIScoreReachableVoxelsFn") or false

-- Consecutive AI turns with no usable stay shot. Soft weight decay, not hard teleport.
-- Decay starts after the 2nd useless turn (shifted +1 from first playtest).
JazzAI_SniperUselessTurns = 3

--- Stretch EffectiveRange / preferred band from mounted optics (ScopeMagnification / OpticMinRange).
function JazzAI_ApplySniperOpticRangeToContext(context, weapon)
	if not context or not IsKindOf(weapon, "Firearm") then
		return
	end
	local unit = context.unit
	if not JazzAI_UnitHasSniperHoldKeyword(unit) then
		context.jazz_optic_min_range = 0
		context.jazz_optic_ideal_range = context.EffectiveRange or 1
		return
	end
	-- Assume sniper will meet ScopeAimLevel for reach unlock.
	local aim = 3
	if type(JAZZ_CTHGetOpticProfile) == "function" then
		local probe = JAZZ_CTHGetOpticProfile(weapon, 0)
		if probe and (probe.aim_level or 0) > 0 then
			aim = probe.aim_level
		end
	end
	local optic = type(JAZZ_CTHGetOpticProfile) == "function" and JAZZ_CTHGetOpticProfile(weapon, aim) or false
	local min_range = 0
	local reach = 0
	local mag = 1
	if optic then
		min_range = optic.min_range or 0
		reach = optic.reach or 0
		mag = optic.magnification or 1
	end
	local wr = weapon.WeaponRange or context.ExtremeRange or 1
	local bdr = weapon.BulletDropRange or MulDivRound(wr, 50, 100)
	-- Preferred engagement: past optic near-penalty, inside BDR+reach (capped by WeaponRange).
	local ideal = Min(wr - 1, bdr + reach)
	if ideal < min_range + 2 then
		ideal = Min(wr - 1, min_range + Max(4, DivRound(wr, 4)))
	end
	context.jazz_optic_min_range = min_range
	context.jazz_optic_ideal_range = Max(1, ideal)
	context.jazz_optic_mag = mag
	-- Pull WeaponRange OptLoc toward the optic sweet spot (not iron-sight mid-close).
	if ideal > (context.EffectiveRange or 0) then
		context.EffectiveRange = ideal
	end
	if min_range > 0 and (context.EffectiveRange or 0) < min_range then
		context.EffectiveRange = Min(wr - 1, min_range + 2)
	end
end

--- HighGround policy Weight multiplier (%). streak0–1=100, streak2=40, streak3+=0.
function JazzAI_SniperHighGroundWeightPct(streak)
	streak = streak or 0
	if streak <= 1 then
		return 100
	end
	if streak == 2 then
		return 40
	end
	return 0
end

--- Soft stay score penalty. Grows with useless streak; does not force a dest.
function JazzAI_SniperStayUselessPenalty(streak)
	streak = streak or 0
	if streak <= 1 then
		return 0
	end
	if streak == 2 then
		return 300
	end
	return 600 + (streak - 3) * 200
end

function JazzAI_ApplySniperUselessBiasToContext(context)
	if not context then
		return
	end
	local unit = context.unit
	if not JazzAI_UnitHasSniperHoldKeyword(unit) then
		context.jazz_sniper_useless_streak = 0
		context.jazz_sniper_highground_pct = 100
		context.jazz_sniper_stay_penalty = 0
		return
	end
	local streak = JazzAI_GetSniperUselessStreak(unit)
	context.jazz_sniper_useless_streak = streak
	context.jazz_sniper_highground_pct = JazzAI_SniperHighGroundWeightPct(streak)
	context.jazz_sniper_stay_penalty = JazzAI_SniperStayUselessPenalty(streak)
end

function JazzAI_UnitHasSniperHoldKeyword(unit)
	local keys = unit and unit.AIKeywords
	if keys then
		for _, k in ipairs(keys) do
			if k == "Sniper" or k == "Marksman" then
				return true
			end
		end
	end
	-- Dynamic fill-in: best optic/bolt when the team has no dedicated sniper.
	local semi = JazzAI_BindUnitsExport("JazzAI_UnitIsDynamicSemiSniper")
	if type(semi) == "function" and semi(unit) then
		return true
	end
	return false
end

local function JazzAI_UnitArchetypeId(unit, context)
	context = context or (unit and unit.ai_context)
	local arch = context and context.archetype
	if type(arch) == "table" and arch.id then
		return arch.id
	end
	if type(arch) == "string" and arch ~= "" then
		return arch
	end
	return (unit and (unit.current_archetype or unit.archetype)) or ""
end

local function JazzAI_PackedDestZ(dest)
	if not dest then
		return 0
	end
	local x, y, z = stance_pos_unpack(dest)
	if z and z ~= const.InvalidZ then
		return z
	end
	if terrain and terrain.GetHeight then
		return terrain.GetHeight(point(x, y))
	end
	return 0
end

local function JazzAI_PosVoxelZ(pos)
	if not pos then
		return 0
	end
	local z = pos:z()
	if z and z ~= const.InvalidZ then
		return z
	end
	if terrain and terrain.GetHeight then
		return terrain.GetHeight(pos)
	end
	return 0
end

function JazzAI_ScoreHeightsClingDest(context, dest)
	if not context or not dest then
		return 0
	end
	local anchor = context.jazz_cling_anchor
	if not IsValid(anchor) or anchor:IsDead() then
		return 0
	end
	local apos = (anchor.ai_context and anchor.ai_context.ai_destination)
		or (context.ally_pack_pos_stance and context.ally_pack_pos_stance[anchor])
		or GetPackedPosAndStance(anchor)
	if not apos then
		return 0
	end
	local dist = stance_pos_dist(dest, apos) / const.SlabSizeX
	local min_t = JazzAI_HeightsClingMin or 2
	local max_t = JazzAI_HeightsClingMax or 10
	local score = 0
	if dist < min_t then
		score = score - (min_t - dist) * 40
	elseif dist > max_t then
		score = score - (dist - max_t) * 35
	else
		score = score + 70
	end
	local dest_z = JazzAI_PackedDestZ(dest)
	local anchor_z = JazzAI_PackedDestZ(apos)
	local step = const.SlabSizeZ or 700
	if dest_z > anchor_z and step > 0 then
		local slabs = DivRound(dest_z - anchor_z, step)
		if slabs > 0 then
			score = score - slabs * 90
		end
	end
	return score
end

-- CMD-003: family / UnitData / keywords — not current_archetype, not aura OccupyHeights.
function JazzAI_UnitDataClassName(unit)
	if not unit then
		return ""
	end
	local def = unit.unitdatadef_id
	if type(def) == "string" and def ~= "" then
		return def
	end
	local name = unit.className
	if type(name) == "string" and name ~= "" and name ~= "Unit" then
		return name
	end
	local cls = unit.class
	if type(cls) == "string" and cls ~= "" and cls ~= "Unit" then
		return cls
	end
	return def or name or cls or ""
end

function JazzAI_UnitRoleFamily(unit)
	local infer = rawget(_G, "JazzAI_InferRoleFamily")
	if type(infer) == "function" then
		return infer(unit)
	end
	local class = JazzAI_UnitDataClassName(unit)
	if class:find("Flanker", 1, true) or class == "RebelFlanker" then
		return "Scout"
	end
	-- Gunner before Assault: AssaultGunner is MG, not Pusher (JAZZ-AI-ROLE-004).
	if class:find("Gunner", 1, true) or class:find("Machinegun", 1, true) then
		return "MG"
	end
	if class:find("Assault", 1, true) then
		return "Pusher"
	end
	if class:find("Heavy", 1, true) or class:find("Mortar", 1, true) or class:find("Rocketeer", 1, true) then
		return "Heavy"
	end
	if class:find("Leader", 1, true) or class:find("Sergeant", 1, true)
		or class:find("Lieutenant", 1, true) or class:find("Captain", 1, true) then
		return "Leader"
	end
	if class:find("Bonemaker", 1, true) or class:find("Medic", 1, true) then
		return "Medic"
	end
	if class:find("Recruit", 1, true) then
		return "Recruit"
	end
	if class:find("Front", 1, true) or class:find("Sniper", 1, true)
		or class:find("Marksman", 1, true) or class:find("Rifleman", 1, true)
		or class:find("Soldier", 1, true) then
		return "Line"
	end
	return "Line"
end

function JazzAI_UnitIsHeightsSpotter(unit)
	if not IsValid(unit) or unit:IsDead() then
		return false
	end
	local dedicated = rawget(_G, "JazzAI_UnitIsDedicatedSniper")
	if type(dedicated) == "function" and dedicated(unit) then
		return true
	end
	local keys = unit.AIKeywords or empty_table
	if table.find(keys, "Sniper") or table.find(keys, "Marksman") then
		return true
	end
	local class = JazzAI_UnitDataClassName(unit)
	if class:find("Sniper", 1, true) or class:find("Marksman", 1, true) then
		return true
	end
	local semi = rawget(_G, "JazzAI_UnitIsDynamicSemiSniper")
	return type(semi) == "function" and semi(unit)
end

-- JAZZ-AI-008 / CMD-003: Line / MG / Leader+optics. Not Scout/Pusher/Medic/Heavy/Recruit,
-- not stance Frontliner, not aura OccupyHeights, not pusher/melee.
function JazzAI_UnitIsLinePerchHolder(unit, context)
	if not IsValid(unit) or unit:IsDead() then
		return false
	end
	local pusher = rawget(_G, "JazzAI_UnitIsDynamicPusher")
	if type(pusher) == "function" and pusher(unit) then
		return false
	end
	local keys = unit.AIKeywords or empty_table
	if table.find(keys, "Melee") then
		return false
	end
	local family = JazzAI_UnitRoleFamily(unit)
	if family == "Scout" or family == "Pusher" or family == "Medic"
		or family == "Heavy" or family == "Recruit" then
		return false
	end
	if JazzAI_UnitIsHeightsSpotter(unit) then
		return true
	end
	if family == "Line" or family == "MG" then
		return true
	end
	if family == "Leader" then
		return table.find(keys, "Sniper") or table.find(keys, "Marksman")
	end
	return false
end

--- Stay/dest is high ground that sees the player egress cell (potential LoF).
function JazzAI_DestIsEgressPerch(context, dest)
	if not context or not dest then
		return false
	end
	local unit = context.unit
	if not JazzAI_UnitIsLinePerchHolder(unit, context) then
		return false
	end
	if context.reposition or (unit and unit:HasStatusEffect("Burning")) then
		return false
	end
	local vis = unit.GetVisibleEnemies and unit:GetVisibleEnemies()
	if vis and #vis > 0 then
		return false
	end
	local known = unit.last_known_enemy_pos
	if not known then
		return false
	end
	if JazzAI_UnitIsFarmTarget and JazzAI_UnitIsFarmTarget(unit) then
		return false
	end
	local dest_z = JazzAI_PackedDestZ(dest)
	local known_z = JazzAI_PosVoxelZ(GetPassSlab(known) or known)
	local step = const.SlabSizeZ or const.SlabSizeX
	if dest_z < known_z + step then
		return false
	end
	local egress = JazzAI_FallbackOverwatchTargetPos and JazzAI_FallbackOverwatchTargetPos(unit, context)
	if not egress and JazzAI_PeekExitAimPos then
		egress = JazzAI_PeekExitAimPos(unit, GetPassSlab(known) or known)
	end
	if not egress then
		return false
	end
	local wr_tiles = context.ExtremeRange or (context.weapon and context.weapon.WeaponRange) or 0
	if wr_tiles < 1 then
		wr_tiles = 1
	end
	local wr = wr_tiles * const.SlabSizeX
	local x, y, z = stance_pos_unpack(dest)
	local dest_pos = z and point(x, y, z) or point(x, y)
	if dest_pos:Dist(egress) > wr then
		return false
	end
	if JazzAI_DestSeesPos then
		return JazzAI_DestSeesPos(dest, egress, wr)
	end
	return not not CheckLOS(egress, dest_pos, wr)
end

function JazzAI_ContextStayIsEgressPerch(context)
	if not context then
		return false
	end
	if context.jazz_stay_egress_perch ~= nil then
		return context.jazz_stay_egress_perch
	end
	local stay = context.unit_stance_pos
		or (context.unit and GetPackedPosAndStance(context.unit))
	local ok = stay and JazzAI_DestIsEgressPerch(context, stay) or false
	context.jazz_stay_egress_perch = ok
	return ok
end

function JazzAI_SniperUselessKey(unit)
	if not unit then
		return false
	end
	return unit.handle or unit.session_id or tostring(unit)
end

function JazzAI_GetSniperUselessStreak(unit)
	local key = JazzAI_SniperUselessKey(unit)
	if not key then
		return 0
	end
	JazzAI_SniperUselessStreak = JazzAI_SniperUselessStreak or {}
	local streak = JazzAI_SniperUselessStreak[key]
	if type(streak) == "table" then
		return streak.count or 0
	end
	return streak or 0
end

--- One increment per combat turn while stay has no shot; reset when a shot exists.
function JazzAI_NoteSniperUselessTurn(unit, useless)
	if not JazzAI_UnitHasSniperHoldKeyword(unit) then
		return 0
	end
	local key = JazzAI_SniperUselessKey(unit)
	if not key then
		return 0
	end
	JazzAI_SniperUselessStreak = JazzAI_SniperUselessStreak or {}
	local turn = g_Combat and g_Combat.current_turn or 0
	local streak = JazzAI_SniperUselessStreak[key]
	if type(streak) ~= "table" then
		streak = { count = 0, turn = -1 }
	end
	if useless then
		if streak.turn ~= turn then
			streak.count = (streak.count or 0) + 1
			streak.turn = turn
		end
	else
		streak.count = 0
		streak.turn = turn
	end
	JazzAI_SniperUselessStreak[key] = streak
	return streak.count or 0
end

--- Hold stay when a shot exists, or when stay is an egress perch (JAZZ-AI-008).
--- Track useless streak for soft HighGround/stay weights (skip increment on perch).
--- No hard escape dest — OptLoc/EndTurn leave via reduced high-ground weight.
function JazzAI_ApplySniperHoldDestination(context, dest)
	if not context or not dest then
		return dest
	end
	local unit = context.unit
	if context.reposition or (unit and unit:HasStatusEffect("Burning")) then
		return dest
	end
	local stay = context.unit_stance_pos or (unit and GetPackedPosAndStance(unit))
	if not stay then
		return dest
	end
	local stay_score = (context.dest_target_score or empty_table)[stay] or 0
	local perch = JazzAI_ContextStayIsEgressPerch and JazzAI_ContextStayIsEgressPerch(context)
	if JazzAI_UnitHasSniperHoldKeyword(unit) then
		-- Shot now, or potential LoF on egress, is a useful perch — do not decay HighGround.
		JazzAI_NoteSniperUselessTurn(unit, stay_score <= 0 and not perch)
		JazzAI_ApplySniperUselessBiasToContext(context)
		if stay_score > 0 or perch then
			return stay
		end
		return dest
	end
	-- Frontliner / MG / OccupyHeights without sniper keyword: perch hold only.
	if perch then
		return stay
	end
	return dest
end

local function JazzAI_PackedDestPoint(dest)
	if not dest then
		return false
	end
	local x, y, z = stance_pos_unpack(dest)
	return z and point(x, y, z) or point(x, y)
end

function JazzAI_CollectBreakLosSpotters(unit)
	local spotters = {}
	if not IsValid(unit) then
		return spotters
	end
	for _, team in ipairs(g_Teams or empty_table) do
		if team.player_team then
			for _, p in ipairs(team.units or empty_table) do
				if IsValid(p) and not p:IsDead() and HasVisibilityTo(p, unit) then
					spotters[#spotters + 1] = p
				end
			end
		end
	end
	return spotters
end

function JazzAI_BreakLosOwMaxTiles(context)
	local wep = context and context.weapon
	if IsKindOf(wep, "Firearm") and wep.GetOverwatchConeParam then
		local r = wep:GetOverwatchConeParam("MaxRange")
		if type(r) == "number" and r > 0 then
			if r > 80 then
				return Max(1, DivRound(r, const.SlabSizeX))
			end
			return r
		end
	end
	return (context and context.ExtremeRange) or (wep and wep.WeaponRange) or 12
end

function JazzAI_BreakLosOwApCost(unit)
	local action = CombatActions and CombatActions.Overwatch
	if not action or not action.GetAPCost then
		return false
	end
	local cost = action:GetAPCost(unit)
	if not cost or cost < 0 then
		return false
	end
	return cost
end

function JazzAI_UnitCanBreakLosOverwatch(unit, context)
	context = context or (unit and unit.ai_context)
	if not context or not context.jazz_fallback then
		return false
	end
	if not IsValid(unit) or unit:IsDead() or unit.species ~= "Human" then
		return false
	end
	if context.reposition or unit:HasStatusEffect("Burning") then
		return false
	end
	if unit:HasStatusEffect("StationedMachineGun")
		or unit:HasStatusEffect("ManningEmplacement") then
		return false
	end
	local wep = context.weapon or (unit.GetActiveWeapons and unit:GetActiveWeapons("Firearm"))
	if not IsKindOf(wep, "Firearm") then
		return false
	end
	local pat = wep.PreparedAttackType
	if pat ~= "Overwatch" and pat ~= "Both" then
		return false
	end
	if not JazzAI_BreakLosOwApCost(unit) then
		return false
	end
	local arch_id = JazzAI_UnitArchetypeId(unit, context)
	if type(arch_id) ~= "string" then
		arch_id = tostring(arch_id or "")
	end
	if arch_id:find("Medic", 1, true) or arch_id:find("Deserter", 1, true)
		or arch_id:find("Melee", 1, true) or arch_id:find("Regroup", 1, true) then
		return false
	end
	if table.find(unit.AIKeywords or empty_table, "Melee") then
		return false
	end
	if JazzAI_ContextStayIsEgressPerch and JazzAI_ContextStayIsEgressPerch(context) then
		return false
	end
	if context.jazz_break_los_spotters == nil then
		context.jazz_break_los_spotters = JazzAI_CollectBreakLosSpotters(unit)
	end
	return #(context.jazz_break_los_spotters or empty_table) > 0
end

local function JazzAI_DestBreaksSpotterLos(context, dest_pos)
	local spotters = context.jazz_break_los_spotters or empty_table
	local sight = const.Combat.AwareSightRange * const.SlabSizeX
	for _, p in ipairs(spotters) do
		if IsValid(p) and not p:IsDead() then
			local sr = (p.GetSightRadius and p:GetSightRadius()) or sight
			if CheckLOS(dest_pos, p, sr) then
				return false
			end
		end
	end
	return true
end

--- Core peel dest (no preferred-band filter).
function JazzAI_DestIsBreakLosOverwatch(context, dest)
	if not context or not dest then
		return false
	end
	if not JazzAI_UnitCanBreakLosOverwatch(context.unit, context) then
		return false
	end
	context.jazz_break_los_ok = context.jazz_break_los_ok or {}
	local cached = context.jazz_break_los_ok[dest]
	if cached ~= nil then
		return cached
	end
	local stay = context.unit_stance_pos
	if not stay or stance_pos_dist(dest, stay) == 0 then
		context.jazz_break_los_ok[dest] = false
		return false
	end
	local ap_left = context.dest_ap and context.dest_ap[dest]
	local ow_cost = JazzAI_BreakLosOwApCost(context.unit)
	if not ap_left or not ow_cost or ap_left < ow_cost then
		context.jazz_break_los_ok[dest] = false
		return false
	end
	local enemy = GetNearestEnemy and GetNearestEnemy(context.unit)
	if enemy then
		local epos = GetPackedPosAndStance(enemy)
		if stance_pos_dist(dest, epos) <= stance_pos_dist(stay, epos) then
			context.jazz_break_los_ok[dest] = false
			return false
		end
	end
	local ow_tiles = JazzAI_BreakLosOwMaxTiles(context)
	local old_pos = JazzAI_PackedDestPoint(stay)
	local dest_pos = JazzAI_PackedDestPoint(dest)
	local dist_tiles = DivRound(dest_pos:Dist(old_pos), const.SlabSizeX)
	if dist_tiles < 4 or dist_tiles > ow_tiles then
		context.jazz_break_los_ok[dest] = false
		return false
	end
	local wr = ow_tiles * const.SlabSizeX
	local sees_old = JazzAI_DestSeesPos and JazzAI_DestSeesPos(dest, old_pos, wr)
		or not not CheckLOS(old_pos, dest_pos, wr)
	if not sees_old then
		context.jazz_break_los_ok[dest] = false
		return false
	end
	local broken = JazzAI_DestBreaksSpotterLos(context, dest_pos)
	context.jazz_break_los_ok[dest] = broken
	return broken
end

function JazzAI_PickBestBreakLosOverwatchDest(context)
	if not JazzAI_UnitCanBreakLosOverwatch(context and context.unit, context) then
		return false
	end
	local stay = context.unit_stance_pos
	if not stay then
		return false
	end
	local ow_tiles = JazzAI_BreakLosOwMaxTiles(context)
	local band_min = Max(4, ow_tiles - 4)
	local old_pos = JazzAI_PackedDestPoint(stay)
	local dests = context.destinations or empty_table
	local band, far = {}, {}
	local max_reach = 0
	for _, dest in ipairs(dests) do
		if JazzAI_DestIsBreakLosOverwatch(context, dest) then
			local dest_pos = JazzAI_PackedDestPoint(dest)
			local d = DivRound(dest_pos:Dist(old_pos), const.SlabSizeX)
			if d > max_reach then
				max_reach = d
			end
			far[#far + 1] = dest
			if d >= band_min then
				band[#band + 1] = dest
			end
		end
	end
	local pool = (#band > 0) and band or far
	if #pool == 0 then
		return false
	end
	local ideal = Min(ow_tiles, max_reach)
	local best, best_err, best_key
	for _, dest in ipairs(pool) do
		local dest_pos = JazzAI_PackedDestPoint(dest)
		local d = DivRound(dest_pos:Dist(old_pos), const.SlabSizeX)
		local err = abs(d - ideal)
		if not best or err < best_err or (err == best_err and dest < best_key) then
			best, best_err, best_key = dest, err, dest
		end
	end
	return best or false
end

function JazzAI_ApplyBreakLosOverwatchDestination(context, dest)
	if not context or not dest then
		return dest
	end
	if not JazzAI_UnitCanBreakLosOverwatch(context.unit, context) then
		return dest
	end
	local best = JazzAI_PickBestBreakLosOverwatchDest(context)
	if not best then
		return dest
	end
	context.jazz_break_los_ow_anchor = JazzAI_PackedDestPoint(context.unit_stance_pos)
	return best
end

function JazzAI_DestAllowsShot(context, dest)
	if not dest then
		return false
	end
	return ((context.dest_target_score or empty_table)[dest] or 0) > 0
end

--- JAZZ-AI-010: if stay already has a shot, do not walk to a no-shot / no-AP dest.
function JazzAI_ApplyStayIfShotDestination(context, dest)
	if not context or not dest then
		return dest
	end
	if context.jazz_break_los_ow_anchor then
		return dest
	end
	local unit = context.unit
	if context.reposition or (unit and unit:HasStatusEffect("Burning")) then
		return dest
	end
	if context.can_heal then
		return dest
	end
	if JazzAI_UnitIsRecontactCreeper and JazzAI_UnitIsRecontactCreeper(unit) then
		return dest
	end
	if JazzAI_UnitNeedsMGSetup and JazzAI_UnitNeedsMGSetup(unit) then
		return dest
	end
	local stay = context.unit_stance_pos or (unit and GetPackedPosAndStance(unit))
	if not stay or not JazzAI_DestAllowsShot(context, stay) then
		return dest
	end
	local dest_score = (context.dest_target_score or empty_table)[dest] or 0
	local dest_ap = context.dest_ap and context.dest_ap[dest] or 0
	local attack_cost = context.attack_AP_reserved or context.default_attack_cost or 0
	if dest_score > 0 and dest_ap >= attack_cost then
		return dest
	end
	context.dest_action = false
	context.jazz_stay_shot = true
	return stay
end

local function JazzAI_InstallAIScoreReachableVoxelsWrap()
	local ourFn = rawget(_G, "g_JAZZ_AIScoreReachableVoxelsFn")
	local current = rawget(_G, "AIScoreReachableVoxels")
	if type(current) ~= "function" then
		return false
	end
	if ourFn and current == ourFn then
		return true
	end
	if current ~= ourFn then
		rawset(_G, "g_JAZZ_AIScoreReachableVoxelsBase", current)
	elseif not rawget(_G, "g_JAZZ_AIScoreReachableVoxelsBase") then
		return false
	end
	local function wrap(context, policies, opt_loc_weight, score_details, ...)
		local base_fn = rawget(_G, "g_JAZZ_AIScoreReachableVoxelsBase")
		if type(JazzAI_ContextUsesJazzCombatAI) == "function" and not JazzAI_ContextUsesJazzCombatAI(context) then
			return JazzAI_BeastScoreNearestEnemyDest(context)
		end
		-- Ensure dest_target_score is populated for PositioningAI (:Score and :Think)
		-- and custom StandardAI:Score before evaluating AIPolicyDealDamage / SniperHold / StayIfShot.
		if context and not context.damage_score_precalced
			and context.destinations and #context.destinations > 0
			and type(AIPrecalcDamageScore) == "function"
		then
			AIPrecalcDamageScore(context)
		end
		-- Bias from prior turns before scoring (EndTurn policies include HighGround).
		JazzAI_ApplySniperUselessBiasToContext(context)
		local tScore = config.JAZZ_AIPerfLog and GetPreciseTicks() or nil
		local dest, score = base_fn(context, policies, opt_loc_weight, score_details, ...)
		if tScore then
			JAZZ_AIPerfLog("ScoreReachable unit=%s ms=%d dests=%d policies=%d",
				tostring(context and context.unit and (context.unit.unitdatadef_id or context.unit.class)),
				GetPreciseTicks() - tScore,
				context and context.destinations and #context.destinations or 0,
				policies and #policies or 0)
		end
		dest = JazzAI_ApplySniperHoldDestination(context, dest)
		dest = JazzAI_ApplyBreakLosOverwatchDestination(context, dest)
		dest = JazzAI_ApplyStayIfShotDestination(context, dest)
		JazzAI_NoteHeightHysteresis(context, dest)
		return dest, score
	end
	rawset(_G, "g_JAZZ_AIScoreReachableVoxelsFn", wrap)
	rawset(_G, "AIScoreReachableVoxels", wrap)
	return true
end

-- JAZZ-AI-PERF-003: AI CombatPath bbox + StartAI yield (M3 513 map C-stall).
g_JAZZ_CombatPathRebuildBase = rawget(_G, "g_JAZZ_CombatPathRebuildBase") or false
g_JAZZ_CombatPathRebuildFn = rawget(_G, "g_JAZZ_CombatPathRebuildFn") or false
g_JAZZ_UnitStartAIBase = rawget(_G, "g_JAZZ_UnitStartAIBase") or false
g_JAZZ_UnitStartAIFn = rawget(_G, "g_JAZZ_UnitStartAIFn") or false
g_JAZZ_SelectArchetypeBase = rawget(_G, "g_JAZZ_SelectArchetypeBase") or false
g_JAZZ_SelectArchetypeFn = rawget(_G, "g_JAZZ_SelectArchetypeFn") or false

function JazzAI_GetClass(name)
	local classes = rawget(_G, "g_Classes")
	if type(classes) ~= "table" then
		local rawg = JazzAI_EngineGlobalTable()
		classes = rawg and rawget(rawg, "g_Classes")
	end
	local cls = classes and classes[name]
	if type(cls) == "table" then
		return cls
	end
	return nil
end

function JazzAI_InstallCombatPathRestrictWrap()
	local cls = JazzAI_GetClass("CombatPath")
	if type(cls) ~= "table" then
		return false
	end
	local current = cls.RebuildPaths
	local ourFn = rawget(_G, "g_JAZZ_CombatPathRebuildFn")
	if type(current) ~= "function" then
		return false
	end
	if ourFn and current == ourFn then
		return true
	end
	if current ~= ourFn then
		rawset(_G, "g_JAZZ_CombatPathRebuildBase", current)
	elseif not rawget(_G, "g_JAZZ_CombatPathRebuildBase") then
		return false
	end
	local function wrap(self, unit, ap, pos, stance, ignore_occupied, move_through_occupied, action_id)
		local is_ai = unit and unit.team and unit.team.control == "AI"
		local restricted = false
		if type(JazzAI_UsesJazzCombatAI) == "function" and not JazzAI_UsesJazzCombatAI(unit) then
			local base_fn = rawget(_G, "g_JAZZ_CombatPathRebuildBase")
			return base_fn(self, unit, ap, pos, stance, ignore_occupied, move_through_occupied, action_id)
		end
		if is_ai and not self.restrict_area then
			local start_pos = pos or (unit.GetPos and unit:GetPos())
			local box_area = JAZZ_AIMakeCombatPathRestrictBox(unit, start_pos, ap or unit.ActionPoints or 0, stance or unit.stance)
			if box_area then
				self.restrict_area = box_area
				restricted = true
			end
		end
		local t0 = is_ai and config.JAZZ_AIPerfLog and GetPreciseTicks() or nil
		local base_fn = rawget(_G, "g_JAZZ_CombatPathRebuildBase")
		base_fn(self, unit, ap, pos, stance, ignore_occupied, move_through_occupied, action_id)
		if t0 then
			local n = 0
			for _ in pairs(self.destinations or empty_table) do
				n = n + 1
			end
			JAZZ_AIPerfLog("RebuildPaths unit=%s ms=%d ap=%s stance=%s dests=%d restricted=%s",
				tostring(unit.unitdatadef_id or unit.class),
				GetPreciseTicks() - t0,
				tostring(ap or unit.ActionPoints or 0),
				tostring(stance or unit.stance or ""),
				n,
				restricted and 1 or 0)
		end
	end
	rawset(_G, "g_JAZZ_CombatPathRebuildFn", wrap)
	cls.RebuildPaths = wrap
	return true
end

function JazzAI_SelectArchetype(self, proto_context)
	if type(JazzAI_UsesJazzCombatAI) == "function" and not JazzAI_UsesJazzCombatAI(self) then
		local base = rawget(_G, "g_JAZZ_SelectArchetypeBase")
		if type(base) == "function" then
			return base(self, proto_context)
		end
	end
	local archetype
	if IsKindOf(self, "Unit") then
		local combat = rawget(_G, "g_Combat")
		local emplacement = combat and combat.GetEmplacementAssignment and combat:GetEmplacementAssignment(self)
		if self.retreating then
			archetype = "Deserter"
		elseif self:HasStatusEffect("Panicked") then
			archetype = "Panicked"
		elseif self:HasStatusEffect("Berserk") then
			archetype = "Berserk"
		elseif emplacement then
			archetype = "EmplacementGunner"
			if proto_context then
				proto_context.target_interactable = emplacement
			end
		elseif self.command == "Reposition" and self.RepositionArchetype then
			archetype = self.RepositionArchetype
		end
		if not archetype then
			local pindown = rawget(_G, "g_Pindown") or empty_table
			for _, descr in pairs(pindown) do
				if descr.target == self then
					if self:Random(100) < (self.PinnedDownChance or 0) then
						archetype = "PinnedDown"
					end
					break
				end
			end
		end
		if not archetype then
			JazzAI_BindAllUnitsExports()
			JazzAI_StubLoadedAIChunkGlobals()
			local pick = JazzAI_BindUnitsExport("JazzAI_PickCombatStance")
			if type(pick) == "function" then
				archetype = pick(self, proto_context) or self.archetype
			else
				archetype = self.archetype
			end
			if JazzAI_ShouldRecontactScout and JazzAI_ShouldRecontactScout(self, archetype) then
				archetype = "Scout_LastLocation"
			end
		end
	end
	local prev_arch = self.current_archetype
	self.current_archetype = archetype or self.archetype or "Assault"
	if JazzAI_BarkOnArchetype and prev_arch ~= self.current_archetype then
		JazzAI_BarkOnArchetype(self, self.current_archetype)
	end
end

function JazzAI_InstallSelectArchetypeWrap()
	-- Unit.lua calls Unit:SelectArchetype (copied at class build). Wrapping
	-- UnitProperties alone leaves the live method on vanilla ClassDef-Zulu.
	local newFn = JazzAI_SelectArchetype
	local oldFn = rawget(_G, "g_JAZZ_SelectArchetypeFn")
	local installed = false
	for _, cls_name in ipairs({ "Unit", "UnitProperties" }) do
		local cls = JazzAI_GetClass(cls_name)
		if type(cls) == "table" and type(cls.SelectArchetype) == "function" then
			local current = cls.SelectArchetype
			if current ~= newFn then
				if current ~= oldFn then
					rawset(_G, "g_JAZZ_SelectArchetypeBase", current)
				end
				cls.SelectArchetype = newFn
			end
			installed = true
		end
	end
	rawset(_G, "g_JAZZ_SelectArchetypeFn", newFn)
	return installed
end

function JazzAI_InstallStartAIYieldWrap()
	local cls = JazzAI_GetClass("Unit")
	if type(cls) ~= "table" then
		return false
	end
	local current = cls.StartAI
	local ourFn = rawget(_G, "g_JAZZ_UnitStartAIFn")
	if type(current) ~= "function" then
		return false
	end
	if ourFn and current == ourFn then
		return true
	end
	if current ~= ourFn then
		rawset(_G, "g_JAZZ_UnitStartAIBase", current)
	elseif not rawget(_G, "g_JAZZ_UnitStartAIBase") then
		return false
	end
	local function wrap(self, debug_data, forced_behavior)
		JazzAI_StubLoadedAIChunkGlobals()
		local base_fn = rawget(_G, "g_JAZZ_UnitStartAIBase")
		local result = base_fn(self, debug_data, forced_behavior)
		JazzAI_PerfYield()
		return result
	end
	rawset(_G, "g_JAZZ_UnitStartAIFn", wrap)
	cls.StartAI = wrap
	return true
end

function OnMsg.CombatStart()
	JazzAI_HeightHysteresis = {}
	JazzAI_BindAllUnitsExports()
	JazzAI_StubLoadedAIChunkGlobals()
	JazzAI_InstallSelectArchetypeWrap()
end

function OnMsg.ModsReloaded()
	JazzAI_BindAllUnitsExports()
	rawset(_G, "g_JAZZ_AIScoreGlobalsStubbed", false)
	JazzAI_StubLoadedAIChunkGlobals()
	JazzAI_InstallAIScoreReachableVoxelsWrap()
	JazzAI_InstallCombatAITurnWrap()
	JazzAI_InstallCombatPathRestrictWrap()
	JazzAI_InstallStartAIYieldWrap()
	JazzAI_InstallSelectArchetypeWrap()
end

function OnMsg.DataLoaded()
	JazzAI_BindAllUnitsExports()
	JazzAI_StubLoadedAIChunkGlobals()
	JazzAI_InstallAIScoreReachableVoxelsWrap()
	JazzAI_InstallCombatAITurnWrap()
	JazzAI_InstallCombatPathRestrictWrap()
	JazzAI_InstallStartAIYieldWrap()
	JazzAI_InstallSelectArchetypeWrap()
end

function OnMsg.ClassesBuilt()
	JazzAI_InstallCombatPathRestrictWrap()
	JazzAI_InstallStartAIYieldWrap()
	JazzAI_InstallSelectArchetypeWrap()
end

function OnMsg.Autorun()
	JazzAI_InstallCombatPathRestrictWrap()
	JazzAI_InstallStartAIYieldWrap()
	JazzAI_InstallSelectArchetypeWrap()
end

JazzAI_InstallAIScoreReachableVoxelsWrap()
JazzAI_InstallCombatAITurnWrap()
JazzAI_InstallCombatPathRestrictWrap()
JazzAI_InstallStartAIYieldWrap()
JazzAI_InstallSelectArchetypeWrap()
