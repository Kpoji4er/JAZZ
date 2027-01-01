-- JAZZ-ATTACH-001: MagazineSizeSet via ModificationType = "Set"
-- Vanilla FirearmBase:SetWeaponComponent only handles Add/Multiply/Subtract.
-- Engine formula: MulDivRound(base + mod_add, mod_mul, 1000).
-- Set must NOT use mul=0 (that always yields 0 → UI MagSize 1). Use mul=1000, add=N-base.

-- Approved model QA: these parts no longer have interchangeable geometry.
local JazzModelFixedComponents = {
	M14SAW = { Barrel = "JAZZ_BarrelNormal" },
	M21 = { Barrel = "JAZZ_BarrelNormal" },
	MK14EBR = { Barrel = "JAZZ_BarrelNormal" },
	JAZZ_M14_MkIII = { Barrel = "JAZZ_BarrelNormal" },
	M16A4 = { Handgrip = "JAZZ_Handgrip_Default", Stock = "JAZZ_StockNormal" },
	M4A1 = { Handgrip = "JAZZ_Handgrip_Default" },
}

-- JAZZ-WEAPON-RAIL-001: paid dovetail / rail / conversion gates.
-- One FirearmBase:SetWeaponComponent. Callers in the modify dialog use JAZZ_RailReject.

local JAZZ_EASTERN_OPTIC = {
	JAZZ_Scope_PSO = true,
	JAZZ_Reflex_Cobra = true,
	JAZZ_Reflex_PKAS = true,
	JAZZ_CombatScope_1P29 = true,
	JAZZ_NightScope_NSPU = true,
}

local JAZZ_IRON_OPTIC = {
	JAZZ_CarryHandle_AR15 = true,
	JAZZ_G36Sight = true,
	JAZZ_AUGScope_Default = true,
	JAZZ_DefaultIronsight_AR15 = true,
	JAZZ_BaseIronsight_Anaconda = true,
}

local JAZZ_FAL_TAC = "JAZZ_FNFAL_TacHandguard"
local JAZZ_FAL_LONG = { JAZZ_BarrelLong = true, JAZZ_BarrelLongImproved = true }
local JAZZ_FAL_FOLD = { JAZZ_StockLightUnFolded = true, JAZZ_StockLightFolded = true }

local function jazz_is_iron(id)
	if not id or id == "" then
		return true
	end
	if JAZZ_IRON_OPTIC[id] then
		return true
	end
	return string.find(id, "IronSight", 1, true) or string.find(id, "Ironsight", 1, true)
end

local function jazz_is_grip(id)
	if not id or id == "" then
		return false
	end
	return string.find(id, "VerticalGrip", 1, true) or string.find(id, "TacGrip", 1, true)
end

local function jazz_part(id)
	if not id or id == "" then
		return ""
	end
	return id
end

JAZZ_RailRules = {
	AKM = { dove = "JAZZ_Dovetail_AK", nato = "JAZZ_Rail_NATO_AK", scope = "split" },
	AK74 = { dove = "JAZZ_Dovetail_AK", scope = "east" },
	AK74M = { nato = "JAZZ_Rail_NATO_AK", factory = true, scope = "split" },
	AK103 = { nato = "JAZZ_Rail_NATO_AK", factory = true, scope = "split" },
	AK105 = { nato = "JAZZ_Rail_NATO_AK", factory = true, scope = "split" },
	AEK971 = { dove = "JAZZ_Dovetail_AK", nato = "JAZZ_Rail_NATO_AK", scope = "west" },
	AKSU = { dove = "JAZZ_Dovetail_AKSU", side = "dove" },
	DragunovSVD = { nato = "JAZZ_Rail_NATO_SVD", factory = true, scope = "split" },
	-- Owner 2026-10-10: the shoe is not a paid part. Eastern optics sit immediately.
	-- Western optics and the AS Val side device still need the NATO adapter.
	AS_Val = { nato = "JAZZ_Rail_NATO_Val", factory = true, scope = "split", side = "nato" },
	VSS = { nato = "JAZZ_Rail_NATO_Val", factory = true, scope = "split" },
	PP19Bizon = { dove = "JAZZ_Dovetail_AK", scope = "east" },
	AR10 = { rail = "JAZZ_Rail_AR", scope = "rail" },
	CAR15 = { rail = "JAZZ_Rail_AR", scope = "rail" },
	M16A1 = { rail = "JAZZ_Rail_AR", scope = "rail" },
	M16A2 = { rail = "JAZZ_Rail_M16A2", rail2 = "JAZZ_Rail_M16A2_Side", scope = "rail", side = "rail2" },
	AUG = { rail = "JAZZ_Rail_AUG", rail2 = "JAZZ_Rail_AUG_Side", scope = "rail", side = "rail2" },
	FAMAS = { rail = "JAZZ_Rail_FAMAS", side = "rail" },
	FNFAL = { rail = "JAZZ_Rail_FAL", scope = "rail", side = "rail", grips = "rail", handguard_satisfies = JAZZ_FAL_TAC },
	G3A3 = { rail = "JAZZ_Rail_G3", scope = "rail" },
	G3A4 = { rail = "JAZZ_Rail_G3", scope = "rail" },
	G3SniperV1 = { rail = "JAZZ_Rail_G3", scope = "rail" },
	G36 = { rail = "JAZZ_Rail_G36", scope = "rail", side = "rail", grips = "rail" },
	HK21 = { rail = "JAZZ_Rail_HK21", scope = "rail", side = "rail", grips = "rail" },
	HK33 = { rail = "JAZZ_Rail_HK33", scope = "rail" },
	Galil = { rail = "JAZZ_Rail_Galil", scope = "rail", side = "rail" },
	M24Sniper = { rail = "JAZZ_Rail_M24", scope = "rail", side = "rail" },
	Winchester1894 = { rail = "JAZZ_Rail_Winchester", scope = "rail" },
	AA12 = { rail = "JAZZ_Rail_AA12", scope = "rail", side = "rail" },
	Ithaca = { rail = "JAZZ_Rail_Ithaca", scope = "rail" },
	R870 = { conv = "JAZZ_R870_TacticalKit", conv_any = true },
	UMP45 = { rail = "JAZZ_Rail_UMP", scope = "rail" },
	MP5 = { rail = "JAZZ_Rail_MP5K", scope = "rail", handguard = "JAZZ_MP5_HandguardRIS", side = "handguard", grips = "handguard" },
	MP5A2 = { rail = "JAZZ_Rail_MP5K", scope = "rail", handguard = "JAZZ_MP5_HandguardRIS", side = "handguard", grips = "handguard" },
	MP5A4 = { rail = "JAZZ_Rail_MP5K", scope = "rail", handguard = "JAZZ_MP5_HandguardRIS", side = "handguard", grips = "handguard" },
	MP5K = { rail = "JAZZ_Rail_MP5K", scope = "rail", handguard = "JAZZ_MP5_HandguardRIS", side = "handguard", grips = "handguard" },
	MP5SD = { rail = "JAZZ_Rail_MP5K", scope = "rail", handguard = "JAZZ_MP5_HandguardRIS", side = "handguard", grips = "handguard" },
	UZI = { rail = "JAZZ_Rail_UZI", scope = "rail" },
	MicroUZI = { rail = "JAZZ_Rail_MicroUZI", scope = "rail", side = "rail" },
	M14SAW = { conv = "JAZZ_M14_SniperKit", rail = "JAZZ_Rail_M14", conv_any = true },
	M21 = { rail = "JAZZ_Rail_M21", scope = "rail", side = "rail", grips = "rail" },
	JAZZ_M14_MkIII = { rail = "JAZZ_Rail_MkIII", scope = "rail", side = "rail", grips = "rail" },
	M1A = { rail = "JAZZ_Rail_M1A", handguard = "JAZZ_HandguardM1ARail", scope = "rail", side = "handguard", grips = "handguard" },
	M4Commando = { rail = "JAZZ_Rail_Commando", side = "rail", grips = "rail" },
	PSG1 = { rail = "JAZZ_Rail_PSG", side = "rail" },
	Bereta92 = { rail = "JAZZ_Rail_Beretta", side = "rail" },
	CZ52 = { rail = "JAZZ_Rail_PistolUnder", side = "rail" },
	MAC1950 = { rail = "JAZZ_Rail_PistolUnder", side = "rail" },
	P220 = { rail = "JAZZ_Rail_P220", scope = "rail", side = "rail" },
	ColtAnaconda = { rail = "JAZZ_Rail_Anaconda", scope = "rail" },
	VZ58 = { handguard = "JAZZ_Handguard_RIS", scope = "handguard", grips = "handguard" },
	Mosin = { conv = "JAZZ_Conversion_Mosin", conv_scopes = { JAZZ_Scope_PU = true } },
	SVT40 = { conv = "JAZZ_Conversion_SVT", conv_scopes = { JAZZ_Scope_PU = true } },
	G43 = { conv = "JAZZ_Conversion_G43", conv_scopes = { JAZZ_Scope_ZF4 = true } },
	Springfield = { conv = "JAZZ_Conversion_Springfield", conv_scopes = { JAZZ_Scope_Springfield = true } },
	Gewehr98 = { historic = "JAZZ_Conversion_Gewehr", modern = "JAZZ_K98_ModernKit" },
	STG44 = { conv = "JAZZ_Conversion_STG", conv_scopes = { JAZZ_Scope_ZF4 = true } },
	M1Garand = { conv = "JAZZ_Conversion_Garand", conv_scopes = { JAZZ_Reflex_Garand = true, JAZZ_Scope_Garand = true } },
}

local function jazz_scope_req(rule, scope)
	if not rule or jazz_is_iron(scope) then
		return nil
	end
	if rule.historic then return scope == "JAZZ_K98_ZF39" and "historic" or "modern" end
	if rule.conv and rule.rail then return "rail" end
	if rule.conv then
		if rule.conv_any or (rule.conv_scopes and rule.conv_scopes[scope]) then
			return "conv"
		end
		return nil
	end
	if rule.scope == "east" then
		return JAZZ_EASTERN_OPTIC[scope] and "dove" or "blocked"
	end
	if rule.scope == "west" then
		return "nato"
	end
	if rule.scope == "split" then
		return JAZZ_EASTERN_OPTIC[scope] and "dove" or "nato"
	end
	if rule.scope == "rail" then
		return "rail"
	end
	if rule.scope == "handguard" then
		return "handguard"
	end
	return nil
end

local function jazz_req_met(weapon, rule, req)
	local components = weapon.components or empty_table
	if req == "historic" or req == "modern" then return components.Conversion == rule[req] end
	if req == "dove" then
		-- AK-74M / AK-105 / VSS / AS Val: no purchased dovetail. Eastern optics
		-- sit with no Dovetail component. factory + a real dove id still
		-- requires that component.
		if rule.factory and not rule.dove then
			return true
		end
		return rule.dove and components.Dovetail == rule.dove
	end
	if req == "nato" then
		local dove_ok = rule.factory or (rule.dove and components.Dovetail == rule.dove)
		return dove_ok and rule.nato and components.Rail == rule.nato
	end
	if req == "rail" then
		if rule.handguard_satisfies and components.Handguard == rule.handguard_satisfies then
			return true
		end
		return rule.rail and components.Rail == rule.rail
	end
	if req == "rail2" then
		return rule.rail2 and components.RailSide == rule.rail2
	end
	if req == "handguard" then
		return rule.handguard and components.Handguard == rule.handguard
	end
	if req == "conv" then
		return rule.conv and components.Conversion == rule.conv
	end
	return true
end

local function jazz_fal_reject(weapon, slot, part)
	local components = weapon.components or empty_table
	if slot == "Handguard" and part == JAZZ_FAL_TAC and JAZZ_FAL_FOLD[components.Stock or ""] then
		return true, components.Stock
	end
	if slot == "Handguard" and part ~= JAZZ_FAL_TAC and components.Handguard == JAZZ_FAL_TAC then
		if JAZZ_FAL_LONG[components.Barrel or ""] then
			return true, components.Barrel
		end
		if components.Stock == "JAZZ_StockHeavy" then
			return true, components.Stock
		end
		if (components.Scope or "") ~= "" and not jazz_is_iron(components.Scope) then
			return true, components.Scope
		end
		if (components.Side or "") ~= "" then
			return true, components.Side
		end
		if jazz_is_grip(components.Under) then
			return true, components.Under
		end
	end
	if slot == "Barrel" and JAZZ_FAL_LONG[part] and components.Handguard ~= JAZZ_FAL_TAC then
		return true, components.Handguard
	end
	if slot == "Stock" and part == "JAZZ_StockHeavy" and components.Handguard ~= JAZZ_FAL_TAC then
		return true, components.Handguard
	end
	if slot == "Stock" and JAZZ_FAL_FOLD[part] and components.Handguard == JAZZ_FAL_TAC then
		return true, components.Handguard
	end
	if slot == "Rail" and part ~= "" and components.Handguard == JAZZ_FAL_TAC then
		return true, components.Handguard
	end
	return false
end

function JAZZ_RailReject(weapon, slot, id)
	if type(id) ~= "string" or not weapon or not slot or not IsKindOf(weapon, "FirearmBase") then
		return false
	end
	if rawget(weapon, "_jazz_fal_replacing_rail") and slot == "Rail" and jazz_part(id) == "" then
		return false
	end
	local part = jazz_part(id)
	local rule = JAZZ_RailRules[weapon.class]
	if weapon.class == "FNFAL" then
		local rejected, blocker = jazz_fal_reject(weapon, slot, part)
		if rejected then
			return true, blocker
		end
	end
	if not rule then
		return false
	end
	local components = weapon.components or empty_table
	-- REVIEW-008: the kit enables a separate rail; neither grants an optic.
	if weapon.class == "M14SAW" then
		if slot == "Rail" and part ~= "" and components.Conversion ~= rule.conv then return true, rule.conv end
		if slot == "Conversion" and part ~= rule.conv and (components.Rail or "") ~= "" then return true, components.Rail end
	end
	if part ~= "" then
		local req
		if slot == "Scope" then
			req = jazz_scope_req(rule, part)
			if req == "blocked" then
				return true
			end
			if req == "dove" and rule.nato and components.Rail == rule.nato then
				return true, components.Rail
			end
		elseif slot == "Side" and part ~= "JAZZ_HandlingWrap" and rule.side then
			req = rule.side
		elseif slot == "Under" and jazz_is_grip(part) and rule.grips then
			req = rule.grips
		end
		if req and not jazz_req_met(weapon, rule, req) then
			local missing = rule[req]
			if type(missing) == "string" then
				return true, missing
			end
			return true
		end
		if slot == "Rail" and rule.nato and part == rule.nato then
			if not rule.factory and rule.dove and components.Dovetail ~= rule.dove then
				return true, rule.dove
			end
			if JAZZ_EASTERN_OPTIC[components.Scope or ""] then
				return true, components.Scope
			end
		end
		if slot == "Handguard" and rule.handguard and part ~= rule.handguard then
			if rule.side == "handguard" and (components.Side or "") ~= "" then
				return true, components.Side
			end
			if rule.grips == "handguard" and jazz_is_grip(components.Under) then
				return true, components.Under
			end
			if jazz_scope_req(rule, components.Scope) == "handguard" then
				return true, components.Scope
			end
		end
		return false
	end
	if slot == "Dovetail" then
		if rule.nato and components.Rail == rule.nato then
			return true, components.Rail
		end
		if jazz_scope_req(rule, components.Scope) == "dove" then
			return true, components.Scope
		end
		if rule.side == "dove" and (components.Side or "") ~= "" then
			return true, components.Side
		end
	elseif slot == "Rail" then
		local scope_req = jazz_scope_req(rule, components.Scope)
		if scope_req == "nato" or scope_req == "rail" then
			if not (rule.handguard_satisfies and components.Handguard == rule.handguard_satisfies) then
				return true, components.Scope
			end
		end
		if (rule.side == "rail" or rule.side == "nato") and (components.Side or "") ~= ""
			and components.Side ~= "JAZZ_HandlingWrap" then
			return true, components.Side
		end
		if rule.grips == "rail" and jazz_is_grip(components.Under) then
			return true, components.Under
		end
	elseif slot == "RailSide" then
		if rule.side == "rail2" and (components.Side or "") ~= "" then
			return true, components.Side
		end
	elseif slot == "Conversion" then
		if jazz_scope_req(rule, components.Scope) == "conv" then
			return true, components.Scope
		end
	elseif slot == "Handguard" and part == "" then
		if rule.side == "handguard" and (components.Side or "") ~= "" then
			return true, components.Side
		end
		if rule.grips == "handguard" and jazz_is_grip(components.Under) then
			return true, components.Under
		end
		if jazz_scope_req(rule, components.Scope) == "handguard" then
			return true, components.Scope
		end
	end
	return false
end

function JAZZ_RailApplyConversionName(weapon)
	local rule = JAZZ_RailRules[weapon.class]
	if not rule or not rule.conv or weapon.class == "Mosin" or weapon.class == "M14SAW" then
		return
	end
	local installed = weapon.components and weapon.components.Conversion
	local preset = (g_Classes and g_Classes[weapon.class]) or _G[weapon.class]
	if installed == rule.conv then
		local component = WeaponComponents and WeaponComponents[installed]
		if component then
			weapon.DisplayName = component.DisplayName
			weapon.DisplayNamePlural = component.DisplayNamePlural or component.DisplayName
		end
	elseif preset then
		weapon.DisplayName = preset.DisplayName
		weapon.DisplayNamePlural = preset.DisplayNamePlural
	end
end

local JAZZ_AKM_FOLD = {
	JAZZ_StockLightUnFolded = true,
	JAZZ_StockLightFolded = true,
}

function JAZZ_AKMApplyName(weapon)
	if not weapon or weapon.class ~= "AKM" then
		return
	end
	local components = weapon.components
	local folded = components and JAZZ_AKM_FOLD[components.Stock]
	local dovetail = components and (components.Dovetail or "") ~= ""
	local preset = (g_Classes and g_Classes.AKM) or AKM
	local name
	if folded and dovetail then
		name = T(990003123, "AKMSN")
	elseif folded then
		name = T(990003121, "AKMS")
	elseif dovetail then
		name = T(990003122, "AKMN")
	end
	if name then
		weapon.DisplayName = name
		weapon.DisplayNamePlural = name
	elseif preset then
		weapon.DisplayName = preset.DisplayName
		weapon.DisplayNamePlural = preset.DisplayNamePlural
	end
end

local function jazz_ensure_component(weapon, slot_name, component_id)
	if not component_id or component_id == "" then
		return
	end
	local components = weapon.components
	if not components or components[slot_name] == component_id or (components[slot_name] or "") ~= "" then
		return
	end
	weapon:SetWeaponComponent(slot_name, component_id, "init")
end

local function jazz_ensure_req(weapon, rule, req)
	if not req or req == "blocked" or jazz_req_met(weapon, rule, req) then
		return
	end
	if (req == "dove" or req == "nato") and rule.dove and not rule.factory then
		jazz_ensure_component(weapon, "Dovetail", rule.dove)
	end
	if req == "nato" then
		jazz_ensure_component(weapon, "Rail", rule.nato)
	elseif req == "rail" then
		jazz_ensure_component(weapon, "Rail", rule.rail)
	elseif req == "rail2" then
		jazz_ensure_component(weapon, "RailSide", rule.rail2)
	elseif req == "handguard" then
		jazz_ensure_component(weapon, "Handguard", rule.handguard)
	elseif req == "conv" then
		jazz_ensure_component(weapon, "Conversion", rule.conv)
	end
end

function JAZZ_RailMigrateTacticalFAL(weapon)
	if not weapon or weapon.class ~= "JAZZ_FNFAL_Tactical" then
		return
	end
	weapon.components = weapon.components or {}
	weapon.components.Handguard = JAZZ_FAL_TAC
	weapon.class = "FNFAL"
	if g_Classes and g_Classes.FNFAL then
		setmetatable(weapon, g_Classes.FNFAL)
	end
	if JAZZ_FALApplyPresentation then
		JAZZ_FALApplyPresentation(weapon)
	end
end

local JAZZ_MOUNT_SLOT_NAMES = { "Dovetail", "Rail", "RailSide", "Conversion" }
local JAZZ_INIT_MOUNT_ORDER = { "Handguard", "Conversion", "Dovetail", "Rail", "RailSide" }

-- Saves from before these slots have no key at all. The modify dialog only
-- diffs keys that already exist, so a preview mesh never became a paid part.
-- An empty key is not a component and costs nothing. A preset default is seated
-- with is_init, same as the free factory mount. Retired mount slots (e.g. SVD /
-- VSS / AS Val Dovetail) are cleared so ModifyWeaponDlg sees no phantom diff.
local function jazz_backfill_mount_keys(weapon)
	if not weapon.ComponentSlots then
		return
	end
	local components = weapon.components
	local removed_retired = false
	for _, slot_name in ipairs(JAZZ_MOUNT_SLOT_NAMES) do
		local slot_def = table.find_value(weapon.ComponentSlots, "SlotType", slot_name)
		if not slot_def then
			if components and components[slot_name] ~= nil then
				components[slot_name] = nil
				removed_retired = true
			end
		elseif not components or components[slot_name] == nil then
			if not components then
				weapon.components = {}
				components = weapon.components
			end
			local id = slot_def.DefaultComponent or ""
			if id ~= "" then
				weapon:SetWeaponComponent(slot_name, id, "init")
				if components[slot_name] == nil then
					components[slot_name] = id
				end
			else
				components[slot_name] = ""
			end
		end
	end
	if removed_retired then
		weapon.visual_obj_dirty = true
		weapon:UpdateVisualObj()
	end
end

function JAZZ_RailHealWeapon(weapon)
	if not weapon or not IsKindOf(weapon, "FirearmBase") then
		return
	end
	-- Class setters (MP5/G3/G36) call this at the end of SetWeaponComponent.
	-- Backfill of a default mount must not re-enter.
	if rawget(weapon, "_jazz_rail_heal") then
		return
	end
	rawset(weapon, "_jazz_rail_heal", true)
	JAZZ_RailMigrateTacticalFAL(weapon)
	if JAZZ_M14MigrateM21 then
		JAZZ_M14MigrateM21(weapon)
	end
	jazz_backfill_mount_keys(weapon)
	local rule = JAZZ_RailRules[weapon.class]
	if rule and weapon.components then
		local components = weapon.components
		jazz_ensure_req(weapon, rule, jazz_scope_req(rule, components.Scope))
		if rule.side and (components.Side or "") ~= "" and components.Side ~= "JAZZ_HandlingWrap" then
			jazz_ensure_req(weapon, rule, rule.side)
		end
		if rule.grips and jazz_is_grip(components.Under) then
			jazz_ensure_req(weapon, rule, rule.grips)
		end
		if weapon.class ~= "Mosin" then
			JAZZ_RailApplyConversionName(weapon)
		end
		JAZZ_AKMApplyName(weapon)
		if weapon.class == "FNFAL" and JAZZ_FALApplyPresentation then
			JAZZ_FALApplyPresentation(weapon)
		end
		if weapon.class == "M14SAW" and JAZZ_M14ApplyPresentation then
			JAZZ_M14ApplyPresentation(weapon)
		end
	end
	rawset(weapon, "_jazz_rail_heal", nil)
end


function FirearmBase:SetWeaponComponent(slot, id, is_init)
	local def = WeaponComponents[id]
	slot = slot or (def and def.Slot)
	local fixed = JazzModelFixedComponents[self.class]
	if fixed and fixed[slot] then
		id = fixed[slot]
		def = WeaponComponents[id]
	end
	
	-- M14 wood stock: Under accepts only a bipod or no component.
	if self.class == "M14SAW" and slot == "Under" and id ~= "JAZZ_Bipod_Under" then
		id = ""
		def = nil
	end

	if self.class == "MK14EBR" and slot == "Under" and id == "JAZZ_GrenadeLauncher_M14" then
		id = ""
		def = nil
	end

	if not slot then
		return
	end
	-- Seat factory default mounts before dependent default optics/devices during Firearm:Init,
	-- regardless of ComponentSlots ordering in preset data.
	if is_init == true and self.ComponentSlots and self.components and not rawget(self, "_jazz_init_mounts_seated") then
		rawset(self, "_jazz_init_mounts_seated", true)
		for _, mslot in ipairs(JAZZ_INIT_MOUNT_ORDER) do
			if self.components[mslot] == nil then
				local sdef = table.find_value(self.ComponentSlots, "SlotType", mslot)
				local def_id = sdef and sdef.DefaultComponent or ""
				if def_id ~= "" then
					self:SetWeaponComponent(mslot, def_id, true)
				end
			end
		end
		rawset(self, "_jazz_init_mounts_seated", nil)
	end
	-- Unowned loot/preset assembly (LootEntryUpgradedWeapon): clear a factory default Eastern
	-- optic before seating the NATO adapter so upgraded SVD/eastern builds don't self-block.
	if not is_init and not rawget(self, "is_clone") and not self.owner and slot == "Rail" and id and id ~= "" then
		local rule = JAZZ_RailRules[self.class]
		local cur_scope = self.components and self.components.Scope or ""
		if rule and rule.nato == id and JAZZ_EASTERN_OPTIC[cur_scope] then
			local scope_slot = self.ComponentSlots and table.find_value(self.ComponentSlots, "SlotType", "Scope")
			if scope_slot and scope_slot.DefaultComponent == cur_scope then
				self:SetWeaponComponent("Scope", "", "init")
			end
		end
	end
	-- AR15 receiver optics use their own rail; only fore-end attachments need RIS.
	if self.class == "M4A1" or self.class == "M16A4" then
		local components = self.components or empty_table
		if (slot == "Side" or slot == "Under") and id and id ~= ""
			and components.Handguard ~= "JAZZ_Handguard_RIS" then
			return false
		end
		if slot == "Handguard" and id ~= "JAZZ_Handguard_RIS"
			and ((components.Side or "") ~= "" or (components.Under or "") ~= "") then
			return false
		end
	end
	
	if self.class == "FNFAL" and slot == "Handguard" and id == "JAZZ_FNFAL_TacHandguard" then
		local rail_now = (self.components and self.components.Rail) or ""
		if rail_now ~= "" then
			self._jazz_fal_replacing_rail = true
			self:SetWeaponComponent("Rail", "", is_init)
			self._jazz_fal_replacing_rail = nil
		end
	end
	if JAZZ_RailReject(self, slot, id) then
		return false
	end

	local function unload_weapon(weapon)
		local squadBag = gv_SquadBag
		if not squadBag or not squadBag.squad_id then
			local ud = gv_UnitData[self.owner]
			if not ud then return end
			squadBag = GetSquadBagInventory(ud.Squad)
			assert(squadBag)
			if not squadBag then return end
		end
		UnloadWeapon(weapon, squadBag)
		InventoryUIResetSquadBag()
	end
	
	local reload_ammo_type
	if not rawget(self, "is_clone") and self.ammo and not is_init then
		if slot == "Magazine" or (self.ammo and self.ammo.Amount > self.MagazineSize) then
			reload_ammo_type = self.ammo.class
			unload_weapon(self)
		end
	end

	-- unregister all reactions, change components, register reactions back
	self:UnregisterReactions()

	-- Remove old component
	if (self.components[slot] or "") ~= "" then
		local component = self.components[slot]
		self:RemoveModifiers(component)
		
		local componentPreset = WeaponComponents[component]
		for _, modId in ipairs(componentPreset and componentPreset.ModificationEffects) do
			local mod = WeaponComponentEffects[modId]
			
			if mod.CaliberChange then
				self:ChangeCaliber(self["base_Caliber"])
			end
		end

		if self.subweapons[slot] then
			local subWep = self.subweapons[slot]
			if not rawget(self, "is_clone") then
				unload_weapon(subWep)
			end

			-- Subweapons refer to the weapon object as their visual obj
			-- in order for FX to play from it. We need to strip this property
			-- before calling delete as it will destroy the whole weapon.
			if self.visual_obj == subWep.visual_obj then
				subWep.visual_obj = false
			end
			subWep:delete()
			self.subweapons[slot] = nil
		end
		
		if componentPreset then
			for i, v in ipairs(componentPreset.Visuals) do
				if v:Match(self.class) then
					local slotId = v.Slot
					local componentSlot = table.find_value(self.ComponentSlots, "SlotType", slotId)
					self.components[slotId] = componentSlot and componentSlot.DefaultComponent or ""
				end
			end
		end
	end

	self.components[slot] = id or ""
	self:RegisterReactions()
	self.visual_obj_dirty = true
	
	-- Attach new component if any
	if def then
		for _, modId in ipairs(def.ModificationEffects) do
			local mod = WeaponComponentEffects[modId]
			if mod.StatToModify then
				local firstParam = mod.Parameters
				firstParam = firstParam and firstParam[1]
				firstParam = firstParam and firstParam.Name
				if firstParam then
					local value = def:ResolveValue(firstParam) or mod:ResolveValue(firstParam)
					assert(value) -- Weapon modification needs a value.
					value = value or 0
					
					-- Scale the value if needed
					local scale = mod.Scale
					scale = scale and const.Scale[scale]
					if scale then value = value * scale end
	
					local add = 0
					local mul = 1000
					if mod.ModificationType == "Add" then
						add = value
					elseif mod.ModificationType == "Multiply" then
						mul = value * 10
					elseif mod.ModificationType == "Subtract" then
						add = -value
					elseif mod.ModificationType == "Set" then
						-- Absolute overwrite: (base + (N - base)) * 1000/1000 = N.
						mul = 1000
						local base = self["base_" .. mod.StatToModify] or 0
						add = value - base
					end
					
					self:AddModifier(id, mod.StatToModify, mul, add)
				end
			end
			
			if mod.CaliberChange then
				self:ChangeCaliber(mod.CaliberChange)
			end
		end
		
		assert(not def.EnableWeapon or not is_init) -- Default component shouldnt have a subweapon
		if def.EnableWeapon and not is_init then
			local is_async = rawget(self, "is_clone") or not self.id
			if is_async then
				InventoryItem.DetachIdInitialization("SetWeaponComponent")
			end
			local item = PlaceInventoryItem(def.EnableWeapon)
			if is_async then
				InventoryItem.AttachIdInitialization("SetWeaponComponent")
			end
			item.parent_weapon = self
			self.subweapons[slot] = item
			item.visual_obj = self:GetVisualObj()
		end
		
		if def.BlockSlots then
			for i, s in ipairs(def.BlockSlots) do
				self:SetWeaponComponent(s, false)
			end
		end
	end
		
	self:UpdateVisualObj()
	
	if reload_ammo_type then
		local ud = self.owner and gv_UnitData and gv_UnitData[self.owner]
		if ud then
			ud:ReloadWeapon(self, reload_ammo_type)
		end
	end
	
	if self.class ~= "Mosin" then
		JAZZ_RailApplyConversionName(self)
	end
	JAZZ_AKMApplyName(self)
	ObjModified(self)
	-- Fold/UnFoldStock returns before CombatActionEnd; refresh existing windows.
	if slot == "Stock" and not is_init and not rawget(self, "is_clone")
		and JazzWeaponIcon_ScheduleWeaponDisplayRefresh then
		JazzWeaponIcon_ScheduleWeaponDisplayRefresh()
	end
end

-- MP40 is MagNormal-only (32). Legacy MagLarge_50_MP40 from GenW loot / old saves → reseat.
local JazzObsoleteMagazineReseat = {
	JAZZ_MagLarge_50_MP40 = "JAZZ_MagNormal",
}

local function JazzReseatObsoleteMagazineOnFirearm(weapon)
	if not IsKindOf(weapon, "FirearmBase") then
		return
	end
	local mag_id = weapon.components and weapon.components.Magazine
	local replacement = mag_id and JazzObsoleteMagazineReseat[mag_id]
	if not replacement then
		return
	end
	local had_broken_one = weapon.ammo and (weapon.ammo.Amount or 0) <= 1
	weapon:SetWeaponComponent("Magazine", replacement, "init")
	if had_broken_one and weapon.ammo and (weapon.MagazineSize or 0) > 1 then
		weapon.ammo.Amount = weapon.MagazineSize
	elseif weapon.ammo and (weapon.ammo.Amount or 0) > (weapon.MagazineSize or 0) then
		weapon.ammo.Amount = weapon.MagazineSize
	end
end

-- Old MagSizeSet used mul=0 → MagSize 0/1. Re-seat magazine comps so saves get N.
local function JazzFirearmHasBrokenMagSizeSet(weapon)
	for _, data in ipairs(weapon.applied_modifiers or empty_table) do
		if data.prop == "MagazineSize" and data.params and data.params[1] == 0 then
			return true
		end
	end
	return false
end

local function JazzFirearmUsesMagazineSizeSet(weapon)
	local mag_id = weapon.components and weapon.components.Magazine
	if not mag_id or mag_id == "" then
		return false
	end
	local def = WeaponComponents and WeaponComponents[mag_id]
	for _, modId in ipairs(def and def.ModificationEffects or empty_table) do
		local mod = WeaponComponentEffects and WeaponComponentEffects[modId]
		if mod and mod.ModificationType == "Set" and mod.StatToModify == "MagazineSize" then
			return true
		end
	end
	return false
end

local function JazzHealMagazineSizeSetOnFirearm(weapon)
	if not IsKindOf(weapon, "FirearmBase") then
		return
	end
	if not JazzFirearmUsesMagazineSizeSet(weapon) then
		return
	end
	local broken = JazzFirearmHasBrokenMagSizeSet(weapon)
	if not broken and (weapon.MagazineSize or 0) > 1 then
		return
	end
	local mag_id = weapon.components.Magazine
	weapon:SetWeaponComponent("Magazine", mag_id, "init")
	if broken and weapon.ammo and (weapon.ammo.Amount or 0) <= 1 and (weapon.MagazineSize or 0) > 1 then
		weapon.ammo.Amount = weapon.MagazineSize
	end
end

-- Historical Firearm:Init slot-order bug dropped DefaultComponent scopes on these rifles.
-- Restore missing factory scopes only on non-player containers (enemies, militia, NPCs, unhired mercs).
local JazzFactoryScopeHealClasses = {
	DragunovSVD = true,
	M24Sniper = true,
	JAZZ_M14_MkIII = true,
	M21 = true,
}

local function JazzHealMissingFactoryScopeOnNpcFirearm(weapon)
	if not weapon or not JazzFactoryScopeHealClasses[weapon.class] then
		return
	end
	if not weapon.components or (weapon.components.Scope or "") ~= "" then
		return
	end
	local scope_slot = weapon.ComponentSlots and table.find_value(weapon.ComponentSlots, "SlotType", "Scope")
	local def_scope = scope_slot and scope_slot.DefaultComponent or ""
	if def_scope ~= "" and not JAZZ_RailReject(weapon, "Scope", def_scope) then
		weapon:SetWeaponComponent("Scope", def_scope, "init")
	end
end

local function JazzIsPlayerControlledUnitOrData(obj)
	if not obj then
		return false
	end
	if obj.HireStatus == "Hired" then
		return true
	end
	local team = rawget(obj, "team")
	if team and (team.side == "player1" or team.side == "player2") then
		return true
	end
	local squad_id = rawget(obj, "Squad")
	local squad = squad_id and type(gv_Squads) == "table" and gv_Squads[squad_id]
	if squad and (squad.Side == "player1" or squad.Side == "player2") then
		return true
	end
	local sid = rawget(obj, "session_id")
	local ud = sid and type(gv_UnitData) == "table" and gv_UnitData[sid]
	if ud and ud ~= obj then
		if ud.HireStatus == "Hired" then
			return true
		end
		local usq = ud.Squad and type(gv_Squads) == "table" and gv_Squads[ud.Squad]
		if usq and (usq.Side == "player1" or usq.Side == "player2") then
			return true
		end
	end
	return false
end

local function JazzHealMagazineSizeSetEverywhere()
	local function heal_container(container, is_player)
		if not container or not container.ForEachItem then
			return
		end
		container:ForEachItem("FirearmBase", function(item)
			local fixed = JazzModelFixedComponents[item.class]
			for slot, id in sorted_pairs(fixed or empty_table) do
				if item.components and item.components[slot] ~= id then
					item:SetWeaponComponent(slot, id, "init")
				end
			end
			if item.class == "M14SAW" and item.components and (item.components.Muzzle or "") ~= "" then
				item:SetWeaponComponent("Muzzle", "", "init")
			end
			if item.class == "M14SAW" and item.components
				and (item.components.Under or "") ~= ""
				and item.components.Under ~= "JAZZ_Bipod_Under" then
				item:SetWeaponComponent("Under", "", "init")
			end
			if item.class == "MK14EBR" and item.components and item.components.Under == "JAZZ_GrenadeLauncher_M14" then
				item:SetWeaponComponent("Under", "", "init")
			end
			JazzReseatObsoleteMagazineOnFirearm(item)
			JazzHealMagazineSizeSetOnFirearm(item)
			JAZZ_RailHealWeapon(item)
			if not is_player then
				JazzHealMissingFactoryScopeOnNpcFirearm(item)
			end
		end)
	end
	if type(gv_UnitData) == "table" then
		for _, ud in sorted_pairs(gv_UnitData) do
			heal_container(ud, JazzIsPlayerControlledUnitOrData(ud))
		end
	end
	if type(gv_Squads) == "table" then
		for _, squad in sorted_pairs(gv_Squads) do
			local squad_id = squad and (squad.UniqueId or squad.squad_id)
			local bag = squad_id and GetSquadBagInventory and GetSquadBagInventory(squad_id)
			heal_container(bag, true)
		end
	end
	if type(g_Units) == "table" then
		for _, unit in sorted_pairs(g_Units) do
			heal_container(unit, JazzIsPlayerControlledUnitOrData(unit))
		end
	end
end

function OnMsg.LoadGame()
	JazzHealMagazineSizeSetEverywhere()
end

function OnMsg.NewGame()
	JazzHealMagazineSizeSetEverywhere()
end


-- JAZZ-WEAPON-PRESENTATION-001 / AC-033. The stock modeller removes an old
-- descriptor even when a different slot still needs the same visual. Reconcile
-- only affected models, from the final selection, after its dependency pass.
-- No changes to the selected components, class definitions or saved instances.
local visualHosts = {
    USAS12=true, GoldenGun=true, AA12=true, AK103=true, Galil_FlagHill=true,
    HK33=true, HK21=true, M1A=true, M21=true, M14SAW=true, JAZZ_M14_MkIII=true,
    M60E4=true, M16A2=true, PSG1=true, UZI=true, Bereta92=true, Kimber=true,
    SWModel10=true, SWModel19=true, SWModel29=true, FG42=true, MP5=true,
    MP5A2=true, MP5A4=true, MP5K=true, MP5SD=true, AK105=true, HK23e=true,
}
-- Preview layout for the large cylindrical art. In these views the free
-- space below the body is shorter than the default side accessory. Store
-- the offset and scale in model space, including models with nested parts.
local compactHosts = {
    FiveSeven={-21,55}, Glock17={-27,53}, Glock18={-26,52},
    MP446VIKING={-20,49}, P210={-26,55}, P220={-26,54},
    P226={-12,76}, USP45={-27,54}, AKSU={-48,100},
}
local lowerArt = {
    JAZZ_TacGrip_M14="WeaponAttA_VerticalGripGlock18",
    JAZZ_VerticalGrip_M14="WeaponAttA_VerticalGripM14",
    JAZZ_GrenadeLauncher_M14="WeaponAttA_GrenadeLauncherM14",
    JAZZ_Bipod_Under="WeaponAttA_BipodM24",
}
local opticFoot = {
    Aimpoint5000=6, PKM_Scope=3, WeaponAttA_ScopeReflex=2, Ithaca_AimPoint=2,
    WeaponAttA_ScopeCOG=5, ACOGV2=5, WeaponAttA_ScopeThermal=6,
    WeaponAttA_ScopeLongRange=2, WeaponAttA_ScopeSniperX10=5, SteyrS_Scope=2,
    M16ScopeX3=29,
}

local function componentArt(id, slot, class)
    local descriptor = WeaponComponents[id]
    local fallback
    for _, v in ipairs(descriptor and descriptor.Visuals or empty_table) do
        if v.Slot == slot and v:Match(class) and (v.Entity or "") ~= "" then
            if not v:IsGeneric() then return v.Entity end
            fallback = fallback or v.Entity
        end
    end
    return fallback
end

local function reconcileArt(self, vis)
    local id, c, parts = self.class, self.components, vis.parts
    local function remove(slot)
        if IsValid(parts[slot]) then DoneObject(parts[slot]) end
        parts[slot] = nil
    end
    local function attach(slot, entity, socket, offset, owner)
        local idx = vis:GetSpotBeginIndex(socket)
        if idx == -1 or not entity or entity == "" or not IsValidEntity(entity) then return end
        local obj = parts[slot]
        if not IsValid(obj) or obj:GetEntity() ~= entity then
            remove(slot)
            obj = PlaceObject("AttachmentVisual")
            obj:ChangeEntity(entity)
            parts[slot] = obj
        end
        local managed = vis.jazzPreviewParts or {}
        vis.jazzPreviewParts = managed
        managed[slot] = true
        obj.fx_actor_class = owner or obj.fx_actor_class
        vis:Attach(obj,idx)
        obj:SetAttachOffset(offset or point(0,0,0))
        return obj
    end
    local function at(slot, entity, x, y, z, owner)
        return attach(slot,entity,"Origin",point(x,y,z),owner)
    end
    local function selected(slot)
        return (c[slot] or "") ~= ""
    end
    local function optic(x,y,z)
        local art = componentArt(c.Scope,"Scope",id)
        if art then at("Scope",art,x,y,z+(opticFoot[art] or 2),c.Scope) end
    end
    -- On/off variants share the housing, not the illumination effect.
    if c.Side == "JAZZ_FlashlightOff" then
        local on = WeaponComponents.JAZZ_Flashlight
        for _, desc in ipairs(on and on.Visuals or empty_table) do
            if desc:Match(id) then
                local slot = desc.Slot
                local art = componentArt(on.id,slot,id)
                if art then attach(slot,art,slot,nil,c.Side) end
            end
        end
    end
    if id == "USAS12" then
        -- Centre the visible bases over the flat section of the handle.
        -- The lower projection of the 3x mesh extends past its base.
        local z = c.Scope=="JAZZ_CombatScope_3x" and 162 or
            c.Scope=="JAZZ_CombatScope_ACOG" and 167 or
            c.Scope=="JAZZ_Scope_12x" and 168 or 170
        optic(c.Scope=="JAZZ_Scope_12x" and 78 or 89,1,z)
    elseif id == "GoldenGun" then
        -- GoldEquip includes the scope in the mesh. Its modular counterpart
        -- has separate spots for the chosen sight and its support.
        if vis:GetEntity()=="Weapon_M14" then
            attach("Stock","WeaponAttA_StockM14_Plastic","Stock")
            attach("Magazine","WeaponAttA_MagazineM14_Standard","Magazine")
            attach("Barrel","WeaponAttA_BarrelM14_Long","Barrel")
            if selected("Scope") then
                attach("Mount","WeaponAttA_MountM14","Mount")
                optic(182,-1,125)
            end
            if selected("Muzzle") then
                at("Muzzle",componentArt(c.Muzzle,"Muzzle",id) or "WeaponAttA_MuzzleM14",759,-2,96,c.Muzzle)
            end
        end
    elseif id == "AA12" then
        if selected("Rail") or selected("Scope") then
            attach("Mount1","WeaponAttA_MountAA12_01","Mount1",point(24,0,0),c.Rail)
            local top = parts.Scope
            if IsValid(top) then
                -- Fit the long visual to this short support. The stock mesh
                -- otherwise crosses the rear upright in the side view.
                if top:GetEntity() == "WeaponAttA_ScopeSniperX10" then
                    top:SetScale(59)
                    top:SetAttachOffset(point(0,0,-1))
                else
                    top:SetAttachOffset(point(-17,0,0))
                end
            end
        else remove("Mount1") end
    elseif id == "AK103" then
        if c.Rail == "JAZZ_Rail_NATO_AK" then
            attach("Mount","WeaponAttA_MountAK47","Mount",nil,c.Rail)
            optic(54,0,101)
        end
    elseif id == "Galil_FlagHill" and selected("Scope") then
        attach("Mount","WeaponAttA_MountGalil","Mount",nil,c.Scope)
        optic(122,0,125)
    elseif id == "M1A" then
        local rail = selected("Rail") or selected("Scope")
        if rail then
            at("Mount","JAZZ_M14_OpticsMount",-70,0,-45,c.Rail)
            optic(116,0,97)
        end
        if selected("Side") then
            local side = at("Side",componentArt(c.Side,"Side",id),388,-46,58,c.Side)
            if side then side:SetAttachAxis(point(4096,0,0)); side:SetAttachAngle(5400) end
        end
        local art = lowerArt[c.Under]
        if art then
            local top = c.Under == "JAZZ_Bipod_Under" and 2 or c.Under == "JAZZ_TacGrip_M14" and 1 or 6
            at("Under",art,398,0,25-top,c.Under)
        end
    elseif id == "HK33" and selected("Under") then
        local art=componentArt(c.Under,"Under",id)
        if c.Under=="JAZZ_GrenadeLauncher" then art="WeaponAttA_GrenadeLauncherM14" end
        if art then at("Under",art,c.Under=="JAZZ_GrenadeLauncher" and 397 or 339,0,39,c.Under) end
    elseif id == "HK21" and c.Under == "JAZZ_TacGrip" then
        attach("Under","WeaponAttA_VerticalGripGlock18","Under",nil,c.Under)
    elseif id == "M21" or id == "M14SAW" then
        -- Vanilla Mountside is a double strip which floats below this custom body.
        remove("Mountside")
        if IsValid(parts.Under) then
            parts.Under:SetAttachOffset(point(-157,4,c.Under=="JAZZ_TacGrip_M14" and -4 or -8))
        end
        if IsValid(parts.Side) then parts.Side:SetAttachOffset(point(-207,-14,0)) end
    elseif id == "JAZZ_M14_MkIII" then
        if selected("Rail") then
            attach("Mountside","WeaponAttA_SideMountM14","Mountside",point(0,26,16),c.Rail)
        else remove("Mountside") end
        if IsValid(parts.Under) and c.Under=="JAZZ_TacGrip_M14" then
            parts.Under:SetAttachOffset(point(-12,0,9))
        end
    elseif id == "M60E4" then
        if IsValid(parts.Under) then parts.Under:SetAttachOffset(point(0,0,16)) end
        if selected("Scope") then optic(15,0,154) end
    elseif id == "M16A2" and selected("RailSide") then
        at("Mount3","WeaponAttA_MountFrontCAR15",529,24,73,c.RailSide)
    elseif id == "PSG1" and selected("Rail") then
        at("Mountfront","WeaponAttA_FrontMountM24",495,0,92,c.Rail)
    elseif id == "UZI" and selected("Rail") then
        attach("Mount2","WeaponAttA_MountUzi_02","Mount",nil,c.Rail)
    elseif id == "Bereta92" and c.Magazine=="JAZZ_MagLarge_18_20" then
        attach("Magazine","WeaponAttA_MagazineBeretta_02","Magazine",nil,c.Magazine)
    elseif id == "Kimber" then
        if c.Barrel=="JAZZ_BarrelNormal" and IsValid(parts.Muzzle) then
            parts.Muzzle:SetAttachOffset(point(-59,0,0))
        end
        if IsValid(parts.Side) then
            parts.Side:SetAttachAxis(point(4096,0,0))
            parts.Side:SetAttachAngle(10800)
            parts.Side:SetAttachOffset(point(-16,0,-2))
        end
    elseif id == "SWModel10" or id == "SWModel19" or id == "SWModel29" then
        if selected("Side") and c.Barrel=="JAZZ_BarrelShort_Pistol" then
            local x = id=="SWModel29" and 171 or id=="SWModel19" and 136 or 145
            local side = at("Side",componentArt(c.Side,"Side",id),x,0,id=="SWModel19" and 42 or 51,c.Side)
            if side then side:SetAttachAxis(point(4096,0,0)); side:SetAttachAngle(10800) end
        end
    elseif id == "FG42" and IsValid(parts.Scope) and parts.Scope:GetEntity()=="FG42SightsUF" then
        parts.Scope:SetAttachOffset(point(0,0,-13))
    elseif id == "AK105" and c.Magazine=="JAZZ_MagQuick_AK" and IsValid(parts.Under) then
        parts.Under:SetAttachOffset(point(29,0,0))
    elseif id == "HK23e" and selected("Scope") and IsValid(parts.Scope) then
        -- Keep the rear edges of the long silhouettes clear of the raised
        -- circular detail. Shorter variants retain their authored position.
        local x = c.Scope=="JAZZ_Scope_12x" and 58 or
            c.Scope=="JAZZ_Scope_Scout" and 56 or
            c.Scope=="JAZZ_NightScope" and 34 or
            c.Scope=="JAZZ_Scope_6x" and 40 or
            c.Scope=="JAZZ_Reflex_Aimpoint5000" and 24
        if x then parts.Scope:SetAttachOffset(point(x,0,0)) end
        if c.Scope=="JAZZ_Scope_12x" then parts.Scope:SetScale(85) end
    elseif (id=="MP5" or id=="MP5A2" or id=="MP5A4" or id=="MP5K" or id=="MP5SD")
        and c.Under=="JAZZ_VerticalGrip" then
        attach("Under","WeaponAttA_GripMP5","Under",point(0,0,-2),c.Under)
    end
    local layout=compactHosts[id]
    if layout and c.Muzzle=="JAZZ_ImprovisedSuppressor" and IsValid(parts.Side) and IsValid(parts.Muzzle) then
        local side=parts.Side
        local offset=side:GetAttachOffset()
        local short=id=="P226" and c.Barrel=="JAZZ_BarrelShort_Pistol"
        side:SetAttachOffset(point(short and -23 or layout[1],offset:y(),offset:z()))
        side:SetScale(short and 50 or layout[2])
    end
end

local updateBaseArt = FirearmBase.UpdateVisualObj
function FirearmBase:UpdateVisualObj(vis)
    vis = vis or self.visual_obj
    if not IsValid(vis) or vis.weapon ~= self then return end
    local c = self.components or empty_table
    local adjust = visualHosts[self.class] or compactHosts[self.class] or c.Side=="JAZZ_FlashlightOff"
    -- Extra art has no descriptor to remove it on the next slot preview.
    for slot in sorted_pairs(vis.jazzPreviewParts or empty_table) do
        if IsValid(vis.parts[slot]) then DoneObject(vis.parts[slot]) end
        vis.parts[slot] = nil
    end
    if vis.jazzPreviewParts then vis.jazzPreviewParts = nil end
    local state
    if self.class=="Korth" then
        local ergo=c.Handgrip=="JAZZ_Handgrip_Ergo"
        if c.Barrel=="JAZZ_BarrelNormal" then
            state=ergo and "jazz_standard_ergo" or "jazz_standard"
        else state=ergo and "jazz_ergo" or "idle" end
    elseif self.class=="MK14EBR" then
        state=c.Magazine=="JAZZ_MagSmall20_10_M14" and "jazz_shortmag" or "idle"
    elseif self.class=="GoldenGun" then
        local entity="Weapon_M14"
        if vis:GetEntity()~=entity then vis:ChangeEntity(entity) end
    end
    if state and vis:HasState(state) and vis:GetStateText()~=state then vis:SetState(state) end
    updateBaseArt(self,vis)
    if adjust then
        reconcileArt(self,vis)
        self:UpdateColorMod(vis)
        if self.class=="GoldenGun" and vis:GetEntity()=="Weapon_M14" then
            local function gold(object)
                if not IsValid(object) then return end
                object:SetColorModifier(RGB(255,184,69))
                for i=1,Min(const.MaxColorizationMaterials,object:GetMaxColorizationMaterials()) do
                    object["SetEditableColor"..i](object,RGB(255,182,56))
                    object["SetEditableMetallic"..i](object,80)
                    object["SetEditableRoughness"..i](object,-30)
                end
            end
            gold(vis)
            for _,slot in ipairs({"Barrel","Mount","Magazine","Muzzle","Scope"}) do gold(vis.parts[slot]) end
        end
    end
end


-- Only the visible child is substituted. The FX actor and its lifetime stay
-- with the stock game. Leave unknown replacements made by other mods intact.
local throwableDisplay = {
    TearGasGrenade={"Weapon_SmokeGrenade","Weapon_TearGasGrenade",RGB(177,147,193)},
    ToxicGasGrenade={"Weapon_SmokeGrenade","Weapon_ToxicGasGrenade",RGB(58,112,72)},
    ShapedCharge={"Weapon_FragGrenadeM67","MilitaryCamp_Grenade_01"},
    Molotov={"Weapon_MolotovCocktail","JAZZ_DisplayProps"},
}
function OnMsg.ClassesBuilt()
    local spawn=GrenadeVisual.GameInit
    function GrenadeVisual:GameInit(...)
        if spawn then spawn(self,...) end
        local art=throwableDisplay[self.fx_actor_class]
        if not art or not IsValidEntity(art[2]) then return end
        for _,child in ipairs(self:GetAttaches() or empty_table) do
            if child:GetEntity()==art[1] then
                child:ChangeEntity(art[2])
                if art[3] then child:SetColorModifier(art[3]) end
                if art[2]=="JAZZ_DisplayProps" then child:SetState("bottle") end
            end
        end
    end
    local function display(self,owner,state)
        if not IsValidEntity("JAZZ_DisplayProps") then
            return MeleeWeapon.CreateVisualObj(self,owner)
        end
        local obj=self:CreateVisualObjEntity(owner,"JAZZ_DisplayProps")
        if state~="idle" then obj:SetState(state) end
        return obj
    end
    local function field(self,owner) return display(self,owner,"field") end
    Bayonet.CreateVisualObj=field
    Machete.CreateVisualObj=field
    Machete_Balanced.CreateVisualObj=field
    Machete_Sharpened.CreateVisualObj=field
    function PierreMachete:CreateVisualObj(owner)
        return display(self,owner,"pierre")
    end
    function GutHookKnife:CreateVisualObj(owner)
        return display(self,owner,"idle")
    end
end

-- JAZZ-WEAPON-PRESENTATION-001: align donor feed lips with the native magazine.
-- Absolute offsets in millimetres; preserve the native feed-box centre and top.
function AK103:UpdateVisualObj(vis)
    vis = vis or self.visual_obj
    if not IsValid(vis) or vis.weapon ~= self then return end
    FirearmBase.UpdateVisualObj(self, vis)
    local part = vis.parts and vis.parts.Magazine
    if not IsValid(part) then return end
    local component = self.components and self.components.Magazine
    if component == "JAZZ_MagNormal" and part:GetEntity() == "AKMWaffleMag" then
        part:SetAttachOffset(point(6, -9, -9))
    elseif component == "JAZZ_MagQuick_AK" and part:GetEntity() == "WeaponAttA_MagazineAK47_03" then
        part:SetAttachOffset(point(3, -10, -2))
    elseif component == "JAZZ_MagLarge_30_40" and part:GetEntity() == "WeaponAttA_MagazineAK47_02" then
        part:SetAttachOffset(point(3, -10, -2))
    elseif component == "JAZZ_MagDrum_30_75" and part:GetEntity() == "WeaponAttA_MagazineRPK74_03" then
        part:SetAttachOffset(point(-9, -10, -8))
    end
end

-- Type 56's stock magazine uses a lower model origin than the AKM donor set.
function Type56:UpdateVisualObj(vis)
    vis = vis or self.visual_obj
    if not IsValid(vis) or vis.weapon ~= self then return end
    FirearmBase.UpdateVisualObj(self, vis)
    local part = vis.parts and vis.parts.Magazine
    if not IsValid(part) then return end
    local component = self.components and self.components.Magazine
    local entity = part:GetEntity()
    if (component == "JAZZ_MagQuick_AK" and entity == "WeaponAttA_MagazineAK47_03")
        or (component == "JAZZ_MagLarge_30_40" and entity == "WeaponAttA_MagazineAK47_02")
        or (component == "JAZZ_MagDrum_30_75" and entity == "WeaponAttA_MagazineRPK74_03") then
        part:SetAttachOffset(point(0, 0, 23))
    end
end
