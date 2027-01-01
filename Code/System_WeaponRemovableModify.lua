-- JAZZ-WEAPONS-002: removable attachments via ModifyWeaponDlg + inventory DnD.
-- Removable slots consume/return JAZZ_RemovableAttachment InventoryItems (no Parts craft).

if FirstLoad then
	JazzIsRemovableInstallTarget = false
	JazzIsRemovableRemoveTarget = false
	JazzMoveItem_BeforeRemovable = false
	JazzCanDropAt_Vanilla = false
	JazzEquipIsDropTarget_Vanilla = false
	JAZZ_IsHiddenModifyWeaponCraftOption = false
	JAZZ_FilterModifyWeaponCraftOptions = false
	JazzGetOwnerUnit = false
end

function JazzIsRemovableInstallTarget(attachment, weapon)
	if not IsKindOf(attachment, "JAZZ_RemovableAttachment") or not IsKindOf(weapon, "FirearmBase") then
		return false
	end
	local component_id = attachment.RemovableComponentId
	if type(component_id) ~= "string" or component_id == "" then
		return false
	end
	return not not JAZZ_FindSlotForRemovableComponent(weapon, component_id)
end

local function JazzRemovableComponentIdsMatch(a, b)
	if not a or not b then
		return false
	end
	if a == b then
		return true
	end
	return a == "JAZZ_" .. b or b == "JAZZ_" .. a
end

function JazzIsRemovableRemoveTarget(weapon, attachment)
	if not IsKindOf(weapon, "FirearmBase") or not IsKindOf(attachment, "JAZZ_RemovableAttachment") then
		return false
	end
	local want = attachment.RemovableComponentId
	if type(want) ~= "string" or want == "" then
		return false
	end
	for s, cid in sorted_pairs(weapon.components or empty_table) do
		if JazzRemovableComponentIdsMatch(cid, want) and JAZZ_IsRemovableWeaponComponent(cid, s) then
			return true
		end
	end
	return false
end

local function JazzResolveMoveItemAtDest(args)
	if type(args) ~= "table" or not args.dest_container or type(args.dest_container) ~= "table" then
		return
	end
	local dest = args.dest_container
	local dest_slot = args.dest_container_slot_name or args.dest_slot
	local dx, dy = args.dest_x or args.x, args.dest_y or args.y
	if not dest_slot or not dx or not dest.GetItemInSlot then
		return
	end
	local item = dest:GetItemInSlot(dest_slot, nil, dx, dy)
	-- Large firearms: cursor on the second tile still resolves the weapon.
	if not item and dy then
		item = dest:GetItemInSlot(dest_slot, nil, dx - 1, dy)
	end
	return item
end

local function JazzTryDnDInstallRemovable(args)
	local attachment = args.item
	if not IsKindOf(attachment, "JAZZ_RemovableAttachment") then
		return
	end
	local weapon = JazzResolveMoveItemAtDest(args)
	if not JazzIsRemovableInstallTarget(attachment, weapon) then
		return
	end
	local component_id = attachment.RemovableComponentId
	local slot = JAZZ_FindSlotForRemovableComponent(weapon, component_id)
	if not slot then
		return "incompatible"
	end
	if args.check_only then
		return true
	end
	local unit = IsKindOfClasses(args.dest_container, "Unit", "UnitData") and args.dest_container
		or IsKindOfClasses(args.src_container, "Unit", "UnitData") and args.src_container
	local src = args.src_container
	local ok, result = JAZZ_InstallRemovableAttachment(weapon, unit, slot, attachment, src)
	if not ok then
		return result or "failed"
	end
	ObjModified(weapon)
	ObjModified(unit)
	ObjModified("inventory tabs")
	return true
end

-- DnD remove: drop firearm onto a JAZZ_RemovableAttachment whose RemovableComponentId
-- matches an installed removable → uninstall that slot into the squad bag.
local function JazzTryDnDRemoveRemovable(args)
	local weapon = args.item
	local dest_item = JazzResolveMoveItemAtDest(args)
	if not JazzIsRemovableRemoveTarget(weapon, dest_item) then
		return
	end
	local want = dest_item.RemovableComponentId
	local slot
	for s, cid in sorted_pairs(weapon.components or empty_table) do
		if JazzRemovableComponentIdsMatch(cid, want) and JAZZ_IsRemovableWeaponComponent(cid, s) then
			slot = s
			break
		end
	end
	if not slot then
		return "not-installed"
	end
	if args.check_only then
		return true
	end
	local unit = IsKindOfClasses(args.src_container, "Unit", "UnitData") and args.src_container
		or IsKindOfClasses(args.dest_container, "Unit", "UnitData") and args.dest_container
	local bag = (unit and unit.Squad and GetSquadBagInventory(unit.Squad)) or args.dest_container
	local ok, result = JAZZ_RemoveRemovableAttachment(weapon, unit, slot, bag)
	if not ok then
		return result or "failed"
	end
	ObjModified(weapon)
	ObjModified(unit)
	ObjModified("inventory tabs")
	-- Keep dest marker item (it identified which module to strip); uninstall already spawned a copy.
	return true
end

-- Keep originals across Lua reload (local capture would wrap our own wrappers).
if not JazzMoveItem_BeforeRemovable then
	rawset(_G, "JazzMoveItem_BeforeRemovable", MoveItem)
end
function MoveItem(args)
	if type(args) == "table" and args.item then
		local install = JazzTryDnDInstallRemovable(args)
		if install == true then
			return false
		elseif install then
			return install
		end
		local remove = JazzTryDnDRemoveRemovable(args)
		if remove == true then
			return false
		elseif remove then
			return remove
		end
	end
	return JazzMoveItem_BeforeRemovable(args)
end

-- Resolve firearm under cursor: item window first, then tile (incl. 2nd cell of large guns).
local function JazzResolveItemUnderPt(slot_ctrl, pt)
	if not slot_ctrl or not pt then
		return
	end
	local _, item = slot_ctrl:FindItemWnd(pt)
	if item then
		return item
	end
	local unit = slot_ctrl:GetContext()
	local _, dx, dy = slot_ctrl:FindTile(pt)
	if not unit or not dx then
		return
	end
	item = unit:GetItemInSlot(slot_ctrl.slot_name, nil, dx, dy)
	if not item and dy then
		item = unit:GetItemInSlot(slot_ctrl.slot_name, nil, dx - 1, dy)
	end
	return item
end

-- Vanilla CanDropAt rejects small MiscItem on large Firearm ("cannot swap") and Removable
-- on Handheld equip slots ("different class"). Mirror ammo reload exception.
if not JazzCanDropAt_Vanilla then
	rawset(_G, "JazzCanDropAt_Vanilla", XInventorySlot.CanDropAt)
end
function XInventorySlot:CanDropAt(pt)
	if pt and InventoryDragItem then
		local item_at_dest = JazzResolveItemUnderPt(self, pt)
		if JazzIsRemovableInstallTarget(InventoryDragItem, item_at_dest)
			or JazzIsRemovableRemoveTarget(InventoryDragItem, item_at_dest) then
			return true
		end
	end
	return JazzCanDropAt_Vanilla(self, pt)
end

if not JazzEquipIsDropTarget_Vanilla then
	rawset(_G, "JazzEquipIsDropTarget_Vanilla", EquipInventorySlot._IsDropTarget)
end
function EquipInventorySlot:_IsDropTarget(drag_win, pt, drag_source_win)
	if InventoryDragItem and pt then
		local item_at_dest = JazzResolveItemUnderPt(self, pt)
		if JazzIsRemovableInstallTarget(InventoryDragItem, item_at_dest) then
			HighlightDropSlot(self, true, pt, drag_win)
			return true
		end
	end
	return JazzEquipIsDropTarget_Vanilla(self, drag_win, pt, drag_source_win)
end


local function JazzFindRemovableAttachmentItem(unit, component_id)
	if not unit or not component_id then
		return
	end
	local function find_in(container)
		if not container or not container.ForEachItem then
			return
		end
		local found
		container:ForEachItem("JAZZ_RemovableAttachment", function(item)
			if JazzRemovableComponentIdsMatch(item.RemovableComponentId, component_id)
				and (not IsKindOf(item, "InventoryStack") or (item.Amount or 0) > 0) then
				found = item
				return "break"
			end
		end)
		return found
	end
	local found = find_in(unit)
	if found then
		return found, unit
	end
	local squad = unit.Squad and gv_Squads[unit.Squad]
	local bag = squad and GetSquadBagInventory(squad.UniqueId or squad.squad_id or unit.Squad)
	found = find_in(bag)
	if found then
		return found, bag
	end
	-- Use the same live/data resolution as the weapon owner. Return the actual
	-- source inventory so ApplyChangesSlot consumes the teammate's item.
	for _, session_id in ipairs(squad and squad.units or empty_table) do
		local mate = JazzGetOwnerUnit(session_id)
		if mate and mate ~= unit and mate.Squad == unit.Squad then
			found = find_in(mate)
			if found then
				return found, mate
			end
		end
	end
end

function JazzGetOwnerUnit(owner_id)
	if not owner_id then
		return
	end
	local units = rawget(_G, "g_Units")
	local data = rawget(_G, "gv_UnitData")
	return (units and units[owner_id]) or (data and data[owner_id])
end

-- Folded half of a fold/unfold pair is combat-toggle only — hide from craft popup.
function JAZZ_IsHiddenModifyWeaponCraftOption(component_id)
	if type(component_id) ~= "string" or component_id == "" then
		return false
	end
	-- "Folded" but not "UnFolded" (covers StockLightFolded / StockFolded).
	if component_id:find("Folded", 1, true) and not component_id:find("UnFolded", 1, true) then
		return true
	end
	return false
end

function JAZZ_FilterModifyWeaponCraftOptions(components)
	local out = {}
	for _, id in ipairs(components or empty_table) do
		if not JAZZ_IsHiddenModifyWeaponCraftOption(id) then
			out[#out + 1] = id
		end
	end
	return out
end

local function JazzFoldingPairIdsMatch(a, b)
	if not a or not b or a == "" or b == "" then
		return false
	end
	if a == b then
		return true
	end
	local function listed(comp, other)
		local pair = comp and comp.zzFoldingPair
		if not pair then
			return false
		end
		if table.find(pair, other) then
			return true
		end
		if other:starts_with("JAZZ_") and table.find(pair, string.sub(other, 6)) then
			return true
		end
		if not other:starts_with("JAZZ_") and table.find(pair, "JAZZ_" .. other) then
			return true
		end
		return false
	end
	local ca, cb = WeaponComponents[a], WeaponComponents[b]
	return listed(ca, b) or listed(cb, a)
end

-- Full replace of GetChangesCost: nil-safe SectorOperationResouces lookup (JAZZ_BarrelParts race)
-- plus removable-attachment install costing InventoryItem instead of Parts.
function ModifyWeaponDlg:GetChangesCost(slotFilter, placedComponentOverride)
	if JazzEnsureBarrelPartsResource then
		JazzEnsureBarrelPartsResource()
	end
	if not self.context or not self.context.weapon then
		return {}, false, true, {}
	end

	local actualWeapon = self.context.weapon
	local weapon = self.weaponClone
	local owner = JazzGetOwnerUnit(self.context.owner)
	local components = weapon.components
	local costs = {}
	local anyChanged = false
	-- Never put non-SectorOperationResouces keys into `costs` — WeaponModChoicePopup
	-- indexes SectorOperationResouces[costName] for special-cost icons.
	local missing_removable = false

	local function consider_slot(slot, itemId)
		local placedComponent = placedComponentOverride or (components and components[slot]) or ""
		if placedComponent == itemId or (slotFilter and slot ~= slotFilter) then
			return
		end
		-- Fold↔Unfold of the same pair is a toggle, not a paid craft.
		if JazzFoldingPairIdsMatch(itemId, placedComponent) then
			anyChanged = true
			return
		end
		local item
		if slot == "Color" then
			item = Presets.WeaponColor.Default[placedComponent]
		else
			item = WeaponComponents[placedComponent]
		end

		local removable = placedComponent ~= "" and JAZZ_IsRemovableWeaponComponent(placedComponent, slot)
		if removable then
			if not CheatEnabled("FreeParts") and not JazzFindRemovableAttachmentItem(owner, placedComponent) then
				missing_removable = true
			end
		else
			local partCost = item and item.Cost or 0
			if partCost ~= 0 then
				costs.Parts = (costs.Parts or 0) + partCost
			end
			for _, cost in ipairs(item and item.AdditionalCosts or empty_table) do
				local typ = cost.Type
				if typ and typ ~= "" and SectorOperationResouces and SectorOperationResouces[typ] then
					costs[typ] = (costs[typ] or 0) + (cost.Amount or 0)
				elseif typ and typ ~= "" then
					-- Unknown resource: keep unaffordable without crashing the popup icon path.
					missing_removable = true
				end
			end
		end
		anyChanged = true
	end

	for slot, itemId in pairs(actualWeapon.components) do
		consider_slot(slot, itemId)
	end
	-- Clone may hold Dovetail/Rail before a pre-rail save has that key.
	for slot in pairs(components or empty_table) do
		if actualWeapon.components[slot] == nil then
			consider_slot(slot, "")
		end
	end

	if CheatEnabled("FreeParts") then
		return costs, anyChanged, true, {}
	end

	local canAfford = not missing_removable
	local canAffordPerCost = {}
	if missing_removable then
		canAffordPerCost.JAZZ_RemovableAttachment = false
	end
	for typ, cost in pairs(costs) do
		local costPreset = SectorOperationResouces and SectorOperationResouces[typ]
		if not costPreset or not costPreset.current then
			canAfford = false
			canAffordPerCost[typ] = false
		else
			local has = costPreset.current(self.sector)
			if (has or 0) < cost then
				canAfford = false
				canAffordPerCost[typ] = false
			else
				canAffordPerCost[typ] = true
			end
		end
	end

	return costs, anyChanged, canAfford, canAffordPerCost
end

local VanillaPayCosts = ModifyWeaponDlg.PayCosts
function ModifyWeaponDlg:PayCosts(costs)
	if JazzEnsureBarrelPartsResource then
		JazzEnsureBarrelPartsResource()
	end
	local filtered = {}
	for typ, cost in pairs(costs or empty_table) do
		if SectorOperationResouces and SectorOperationResouces[typ] then
			filtered[typ] = cost
		end
	end
	return VanillaPayCosts(self, filtered)
end

-- Weapon art is selected per host. The generic inventory component icon is
-- still the fallback for unknown combinations and for other mods.
local kitArt = {
    JAZZ_SIG_BarrelStandard="SIG_Standard_Standard_Plain_Standard",
    JAZZ_SIG_BarrelShort="SIG_Short_Standard_Plain_Standard",
    JAZZ_SIG_BarrelCarbine="SIG_Carbine_Standard_Plain_Standard",
    JAZZ_SIG_BarrelSniper="SIG_Sniper_Standard_Plain_Standard",
    JAZZ_AEK_762="AEK973S", JAZZ_AEK_545="AEK971",
    JAZZ_MP5_BarrelShort="MP5_Short_Cap_30", JAZZ_MP5_BarrelNormal="MP5_Standard_Fixed_30",
    JAZZ_MP5_BarrelSD="MP5_SD_Fixed_30", JAZZ_MP5_HandguardRIS="MP5_RIS_Fixed_30",
    JAZZ_MP5_HandguardStandard="MP5_Standard_Fixed_30", JAZZ_MP5_StockCap="MP5_Standard_Cap_30",
    JAZZ_MP5_StockFixed="MP5_Standard_Fixed_30", JAZZ_MP5_StockRetracted="MP5_Standard_Retracted_30",
    JAZZ_MP5_StockSliding="MP5_Standard_Sliding_30", JAZZ_MP5_Muzzle="MP5_Standard_Fixed_30",
    JAZZ_MP5_TriggerA2="MP5_Standard_Fixed_30", JAZZ_MP5_TriggerA4="MP5_Standard_Sliding_30",
    JAZZ_G36_BarrelNormal="G36_Standard", JAZZ_G36_BarrelShort="G36_Short",
    JAZZ_G36_BarrelMG="G36_MG", JAZZ_G36Scope="G36_Standard", JAZZ_G36_Ironsight="G36_Short",
    JAZZ_G3_BarrelShort="G3_Short_Retracted", JAZZ_G3_BarrelSniper="G3_Sniper_Fixed",
    JAZZ_G3_BarrelNormal="G3_Standard_Fixed", JAZZ_G3_StockRetracted="G3_Standard_Retracted",
    JAZZ_G3_StockTelescopic="G3_Standard_Telescopic", JAZZ_G3_StockFixed="G3_Standard_Fixed",
    JAZZ_Beryl_BarrelMini="Beryl_Mini_Frame_Plain_Standard",
    JAZZ_Beryl_UnderGL="Beryl_Standard_Frame_GL_Standard",
    JAZZ_SCAR_H="SCAR_H_Standard", JAZZ_SCAR_L="SCAR_L_Standard", JAZZ_SCAR_SSR="SCAR_SSR",
    JAZZ_SCAR_BarrelShort="SCAR_L_Short", JAZZ_SCAR_BarrelLong="SCAR_L_Long",
    JAZZ_SCAR_BarrelNormal="SCAR_L_Standard", JAZZ_R870_TacticalKit="R870Tactical",
    JAZZ_R870_BarrelShort="R870_Short_Stock", JAZZ_R870_Barrel="R870_Normal_Stock",
    JAZZ_R870_Stock="R870_Normal_Stock", JAZZ_R870_PistolStock="R870_Normal_Pistol",
    JAZZ_K98_ModernKit="K98_Modern",
    JAZZ_Mosin1891="MOSIN_1891", JAZZ_MosinM38="MOSIN_M38", JAZZ_MosinObrez="MOSIN_Obrez",
}
-- A full kit thumbnail must keep the neighbouring options of this item.
-- Read the presentation image only. No inventory objects are changed here.
local function kitPicture(item, weapon)
    local id, slot = item.id, item.Slot
    local base = kitArt[id]
    local path = weapon and weapon.Icon
    if not base or type(path) ~= "string" then return base end
    local series, kind, stock, suffix = path:match("/WeaponIcons/(%w+)_(%w+)_(%w+)([_%w]*)%.png$")
    if (series ~= "G3" and series ~= "MP5" and series ~= "R870") or base:sub(1, #series + 1) ~= series .. "_" then return base end
    if slot == "Barrel" then
        kind = base:match("^%w+_(%w+)_")
        if series == "G3" then
            if kind == "Sniper" then stock = "Fixed"
            elseif kind == "Short" and stock == "Fixed" then stock = "Telescopic" end
        elseif series == "MP5" and kind == "Standard" and weapon.components and weapon.components.Handguard == "JAZZ_MP5_HandguardRIS" then
            kind = "RIS"
        end
    elseif slot == "Stock" then
        local choice = base:match("^%w+_%w+_(%w+)")
        if series == "G3" and ((kind == "Sniper" and choice ~= "Fixed") or (kind == "Short" and choice == "Fixed")) then return base end
        stock = choice
    elseif slot == "Handguard" and (kind == "Standard" or kind == "RIS") then
        kind = id == "JAZZ_MP5_HandguardRIS" and "RIS" or "Standard"
    end
    return series .. "_" .. kind .. "_" .. stock .. suffix
end

local partArt = {
    JAZZ_SIG_Rail="Rails/WeaponAttA_MountUzi_01",
    JAZZ_Beryl_Rail="Rails/AKSeriaMount", JAZZ_Dovetail_AK="Rails/WeaponAttA_MountAK47",
    JAZZ_Handguard_RIS="Handguard/JAZZ_HK33HandguardMod",
    JAZZ_FNFAL_TacHandguard="Handguard/JAZZ_HK33HandguardMod",
    JAZZ_MagDrum_30_50="Magazine/HK33_MagDrum", JAZZ_MagDrum_30_100_HK33="Magazine/HK33_MagDrum",
    JAZZ_MagDrum_30_100_cumbersome="Magazine/HK33_MagDrum", JAZZ_MagLarge_25_USAS="Magazine/Thompson_MagDrum",
    JAZZ_MagQuick_G36="Magazine/G36_Mag30", JAZZ_MagSmall20_10_G3="Magazine/VSS_Mag10",
    JAZZ_MagSmall30_20="Magazine/Mini14_Mag20", JAZZ_MagNormalFine_PISTOL_9="Magazine/P226_Mag15",
    JAZZ_Handgrip_Ergo="Handgrip/P226_Handgrip_Ergo_v2",
    JAZZ_Handgrip_Default="Handgrip/P226_Handgrip_Default",
    JAZZ_Conversion_Garand="Rails/G3Mount", JAZZ_Conversion_Gewehr="Rails/ValVSSMount",
    JAZZ_Conversion_Springfield="Rails/ValVSSMount",
    JAZZ_Conversion_STG="Rails/G3Mount", JAZZ_Conversion_G43="Rails/G3Mount",
    JAZZ_Conversion_SVT="Rails/ValVSSMount", JAZZ_Conversion_Mosin="Rails/ValVSSMount",
}
local chipArt = {
    JAZZ_FlashlightOff="FlashlightOff", JAZZ_Flashlight="JAZZ_Flashlight",
    JAZZ_StockNo="JAZZ_StockNo", JAZZ_AKSU_VerticalGrip="JAZZ_AKSU_VerticalGrip",
}
-- Use the existing side photograph when the common preset shows a different
-- silhouette. Rectangles are source pixels and affect only this popup.
local details = {
    VZ58={
        JAZZ_StockHeavy={0,29,91,117}, JAZZ_Handguard_RIS={174,12,252,93},
        JAZZ_VerticalGrip={195,58,226,94}, JAZZ_MagQuick={131,60,211,145},
        JAZZ_Handgrip_Ergo={90,58,125,102},
    },
    M2Carbine={JAZZ_StockLightUnFolded={0,26,123,148}, JAZZ_StockNo={0,33,96,136}},
    Ithaca={JAZZ_StockNo={0,27,97,133}},
    UZI={JAZZ_StockNormal={0,7,146,150}},
    M1A={JAZZ_HandguardM1ARail={134,20,243,125}},
    Galil={Galil_Handguard_Default={145,23,231,110}},
    AKSU={JAZZ_AKSU_VerticalGrip={224,39,274,108}},
    FNFAL={JAZZ_SuppressorImproved={259,48,324,113}},
    FiveSeven={JAZZ_PistolSuppressor={86,5,162,80}},
    USP45={JAZZ_PistolSuppressor={87,6,162,81}},
    MP7={JAZZ_PistolSuppressor={231,14,324,110}},
    Korth={JAZZ_Handgrip_Ergo={0,26,63,108}},
    MR73={JAZZ_Handgrip_Ergo={0,28,65,108}},
    G36={JAZZ_G36Scope={100,0,174,65},JAZZ_MagQuick_G36={144,68,218,151}},
    M4A1={JAZZ_Handguard_RIS={159,8,252,100}},
    M16A4={JAZZ_Handguard_RIS={151,7,247,101}},
}
local function hostPicture(host,id)
    if host=="G36c" and id=="JAZZ_G36Scope" then host="G36" end
    local rect=details[host] and details[host][id]
    if rect then return host.."__"..WeaponComponents[id].Slot.."-"..id,rect end
end
local defaultArt = GetWeaponComponentIcon
function GetWeaponComponentIcon(item, weapon)
    local id, host = item.id, weapon and weapon.class
    local live = hostPicture(host,id)
    if live then return "Mod/e6L4ECj/WeaponIcons/Live/"..live..".png" end
    if kitArt[id] then return "Mod/e6L4ECj/WeaponIcons/"..kitPicture(item, weapon)..".png" end
    local pic = partArt[id]
    if id=="JAZZ_StockNormal" and host=="UZI" then pic="Stock/UZI_Stock" end
    if id=="JAZZ_MagDrum_30_100_G3" then pic="Magazine/HK33_MagDrum" end
    if id=="JAZZ_MG5_Scope" then pic="Optics/2x" end
    if id=="JAZZ_StockHeavy" and (host=="G36" or host=="G36c") then pic="Stock/G36_Stock_Normal" end
    if id=="JAZZ_MagDrum_30_50" and host=="UZI" then pic="Magazine/UZI_MagDrum" end
    if id=="JAZZ_Handgrip_Ergo" and (host=="P210" or host=="P226") then pic=nil end
    if pic then return "Mod/e6L4ECj/WeaponComponents/"..pic..".png" end
    if chipArt[id] then return "Mod/e6L4ECj/Icons/Upgrades/Chips/"..chipArt[id]..".png" end
    local path = defaultArt(item,weapon)
    if (not path or path=="") and item.Slot=="Handguard" then
        return "Mod/e6L4ECj/WeaponComponents/Handguard/JAZZ_HK33Handguard.png"
    end
    return path
end

-- Only the captions in the popup are qualified. The stored presets keep
-- their original translation IDs and the actor stays in its selected state.
local mountLabels = {
    JAZZ_Conversion_STG="ZF4", JAZZ_Conversion_G43="ZF4",
    JAZZ_Conversion_SVT="PU", JAZZ_Conversion_Mosin="PU",
    JAZZ_Conversion_Gewehr="ZF", JAZZ_Conversion_Springfield="Springfield",
    JAZZ_Conversion_Garand="Garand",
}
local function previewCaption(menu)
    local state = menu.previewState or empty_table
    local item = state.rollover or state.selected
    if type(item)~="table" then return end
    local label
    if item.id=="JAZZ_FlashlightOff" or item.id=="JAZZ_Flashlight" then
        label = T{986684088828, "<desc> (<flags>)", desc=item.DisplayName,
            flags=item.id=="JAZZ_FlashlightOff" and T(549548241533,"Off") or T(336462699824,"On")}
    elseif item.id=="JAZZ_FNFAL_TacHandguard" and WeaponComponents.JAZZ_Handguard_RIS then
        label = WeaponComponents.JAZZ_Handguard_RIS.DisplayName
    elseif mountLabels[item.id] then
        label = T{986684088828, "<desc> (<flags>)", desc=T(267247026099,"Mount"),
            flags=Untranslated(mountLabels[item.id])}
    end
    if label and menu.idPreview then
        local title = menu.idPreview:ResolveId("idTitle")
        if title then title:SetText(label) end
    end
end

-- Fit the initial preview in the area clear of the property column and slot
-- strip. Use projected bounds, including attachments. Leave user zoom alone.
local function fitPreview(dlg,model)
    if not IsValid(model) or model~=dlg.weaponModel or model:GetParent()~=g_Cabinet or
        dlg.currentZoom~=dlg.minZoom or not IsValid(g_Cabinet) then return end
    local screen=UIL.GetScreenSize()
    local w,h=screen:x(),screen:y()
    local original=model.jazzPreviewOrigin
    if not original then
        original={scale=model:GetScale(),offset=model:GetAttachOffset()}
        model.jazzPreviewOrigin=original
    end
    -- Both a long and a short variant start from the same unmodified scale.
    model:SetScale(original.scale)
    model:SetAttachOffset(original.offset)
    local points={}
    local left,right
    local function include(object)
        if not IsValid(object) or not object:GetVisible() or object:GetEntity()=="" then return end
        local bounds=object:GetEntityBBox()
        if not bounds then return end
        for _,x in ipairs({bounds:minx(),bounds:maxx()}) do
            for _,y in ipairs({bounds:miny(),bounds:maxy()}) do
                for _,z in ipairs({bounds:minz(),bounds:maxz()}) do
                    local p=object:GetRelativePoint(x,y,z)
                    local u=g_Cabinet:GetLocalPoint(p):x()
                    left=Min(left or u,u)
                    right=Max(right or u,u)
                    points[#points+1]=p
                end
            end
        end
    end
    include(model)
    for _,part in pairs(model.parts or empty_table) do include(part) end
    include(model.jazzPreviewRound)
    if not left then return end
    -- Some entities have no Center marker. Use the midpoint of the whole
    -- silhouette as the cabinet pivot, including its visible attachments.
    local shift=point((left+right)/2,0,0)
    local delta=g_Cabinet:GetRelativePoint(shift)-g_Cabinet:GetPos()
    local offset=original.offset-shift
    local factor=1000
    local lower = dlg.idChoicePopup and 175 or 243
    for _,p in ipairs(points) do
        local _,pt=GameToScreen(p-delta)
        if pt then
            local dx,dy=abs(pt:x()-w/2),pt:y()-h/2
            if dx>0 then factor=Min(factor,MulDivRound(w,235,dx)) end
            if dy>0 then factor=Min(factor,MulDivRound(h,lower,dy)) end
        end
    end
    local scale=Max(35,MulDivRound(original.scale,factor,1000))
    model:SetAttachOffset(MulDivRound(offset,scale,original.scale))
    model:SetScale(scale)
    -- The slot pointer is drawn in the dialog background. Moving a 3D
    -- object alone leaves its old screen position in the cached UI.
    dlg:Invalidate()
end
-- Use the actual translated XText height. In a long list the native
-- property panel can end below the bottom edge of the screen.
local function fitEffectText(dlg)
    local props = dlg.idWeaponProps
    local list = props and props[1]
    local note = list and list[#list]
    if not note or note.TextStyle ~= "WeaponModExtraModifications" then return end
    local screen = UIL.GetScreenSize()
    local bottom = MulDivRound(screen:y(), 915, 1000)
    local base = note.parent.scale:x()
    local room = Min(470, MulDivRound(screen:x(), 188, base))
    local function resize(width, ratio)
        local logical = MulDivRound(width, 1000, ratio)
        note:SetMaxWidth(logical)
        note:SetMinWidth(logical)
        note:SetScaleModifier(point(ratio, ratio))
    end
    -- Restore the original type size on a shorter hover. Keep the right
    -- edge fixed when making more space for wrapped lines.
    if note.ScaleModifier:x() ~= 1000 or note.MaxWidth ~= 400 then
        resize(400, 1000)
        WaitNextFrame(1)
    end
    for ratio = 1000, 750, -50 do
        if props[1] ~= list or list[#list] ~= note then return end
        if note.box:miny() > 0 and note.box:miny() + note.text_height <= bottom then return end
        resize(room, ratio)
        WaitNextFrame(1)
    end
end

local updateProps = ModifyWeaponDlg.UpdateWeaponProps
function ModifyWeaponDlg:UpdateWeaponProps(...)
    updateProps(self,...)
    local model=self.weaponModel
    if not IsValid(model) then return end
    if self:GetThread("jazz_fit_preview") then self:DeleteThread("jazz_fit_preview") end
    self:CreateThread("jazz_fit_preview",function()
        -- Fit a changed preview on its first rendered frame. Only the
        -- initial view needs a second pass once the camera has settled.
        local opening=not model.jazzPreviewOrigin
        WaitNextFrame(1)
        fitPreview(self,model)
        fitEffectText(self)
        if opening then
            Sleep(240)
            fitPreview(self,model)
        end
    end)
end

-- The stock popup centres its description on the hovered button, often
-- covering that very part. Reserve the left column for the description.
-- The row stays above the selected slot, with the right column unobscured.
local function placeChoicePopup(menu, dlg)
    local card, row = menu.idPreview, menu.idList
    if not card or not row or card.parent ~= row.parent then return end
    local area = menu.GetSafeAreaBox
    local left, _, right = area(menu)
    local screen = UIL.GetScreenSize()
    local gap = ScaleXY(menu.scale, 10, 0)
    local props = dlg.idWeaponProps
    if not props or props.box:minx() <= left then return end
    left = Max(left, MulDivRound(screen:x(), 38, 1000))
    right = Min(right, props.box:minx() - gap)
    if right - left < ScaleXY(card.scale, card.MaxWidth, 0) then return end
    local width = MulDivRound(right - left, 1000, card.parent.scale:x())
    card.parent:SetMinWidth(width)
    menu.GetSafeAreaBox = function(popup)
        local x, y, x2, y2 = area(popup)
        local x1 = Min(left, Max(x, x2 - popup.measure_width))
        return x1, y, Min(x2, Max(right, x1 + popup.measure_width)), y2
    end
    local layout = menu.OnLayoutComplete
    menu.OnLayoutComplete = function(popup)
        layout(popup)
        local anchor, b = popup:GetAnchor(), row.box
        local start = popup.box:minx()
        local x = anchor:minx() + (anchor:sizex() - b:sizex()) / 2
        x = Max(start, Min(x, popup.box:maxx() - b:sizex()))
        row:SetBox(x, b:miny(), b:sizex(), b:sizey(), true)
    end
    -- Clicking through the empty space still closes the menu and the
    -- model remains draggable. Preserve normal button and gamepad focus.
    menu.PointInWindow = function(_, pt)
        return row:MouseInWindow(pt) or card:MouseInWindow(pt)
    end
    return true
end

-- Compare the two laid-out panels, including the translated description
-- and owner label. Long kits can fill the space left by a short tooltip.
local function fitChoiceCard(menu, dlg)
    local card = menu.idPreview
    card:SetMargins(box(0, 0, 0, 0))
    if menu:GetThread("jazz_card_fit") then menu:DeleteThread("jazz_card_fit") end
    local original = card.jazzOriginalWidth or card.MaxWidth
    card.jazzOriginalWidth = original
    local function resize(ratio)
        local width = MulDivRound(original, 1000, ratio)
        card:SetMaxWidth(width)
        card:SetMinWidth(width)
        card:SetScaleModifier(point(ratio, ratio))
    end
    if card.ScaleModifier:x() ~= 1000 then resize(1000) end
    if not card:GetVisible() then return end
    menu:CreateThread("jazz_card_fit", function()
        for ratio = 950, 750, -50 do
            WaitNextFrame(1)
            local props = dlg.idWeaponProps
            local info = props and props.parent and props.parent[1]
            if not info or info == props or menu.idPreview ~= card or not card:GetVisible() then return end
            if card.box:miny() >= info.box:maxy() + 8 then return end
            resize(ratio)
        end
        -- At minimum text scale some kits still overlap the owner line.
        -- Use the empty space next to the buttons after layout settles.
        WaitNextFrame(1)
        local props = dlg.idWeaponProps
        local info = props and props.parent and props.parent[1]
        local row = menu.idList
        if not row or not info or info == props or menu.idPreview ~= card or not card:GetVisible() then return end
        local b, choices = card.box, row.box
        local shift = info.box:maxy() + 10 - b:miny()
        if shift > 0 and b:maxx() + 8 <= choices:minx() and b:maxy() + shift <= choices:maxy() then
            local margin = MulDivRound(shift, 1000, card.scale:y())
            card:SetMargins(box(0, margin, 0, -margin))
        end
    end)
end

-- Hide folded craft options in the modify popup (fold/unfold stays a combat toggle).
function WeaponComponentWindowClass:ToggleOptions()
	local modifyWeaponDlg = self:ResolveId("node")
	modifyWeaponDlg:CloseContextMenu()

	local parentList = self.parent
	local myIdx = parentList and table.find(parentList, self)
	if myIdx and GetUIStyleGamepad() then
		parentList:SetSelection(myIdx)
	else
		parentList:SetSelection(false)
	end

	local slotType = self.context.slot.SlotType
	local slot = self.context.slot
	local popup_ctx = self.context
	if slot and slot.AvailableComponents then
		local filtered = JAZZ_FilterModifyWeaponCraftOptions(slot.AvailableComponents)
		local slot_view = setmetatable({ AvailableComponents = filtered }, { __index = slot })
		popup_ctx = SubContext(self.context, { slot = slot_view })
	end
	local ctxMenu = XTemplateSpawn("WeaponModChoicePopup", modifyWeaponDlg, popup_ctx)
    local leftCard = placeChoicePopup(ctxMenu, modifyWeaponDlg)
	ctxMenu:SetZOrder(999)
	ctxMenu:SetAnchor(self.box)
	ctxMenu:Open()
    local show = ctxMenu.ModifyPartPreview
    ctxMenu.ModifyPartPreview = function(popup, ...)
        show(popup, ...)
        if leftCard then fitChoiceCard(popup, modifyWeaponDlg) end
        previewCaption(popup)
    end
    for _, button in ipairs(ctxMenu.idList or empty_table) do
        local _,rect=hostPicture(modifyWeaponDlg.weaponClone and modifyWeaponDlg.weaponClone.class,button.itemId)
        if button.itemId=="JAZZ_G36_Ironsight" then rect={120,22,257,61} end
        if rect and button.idIcon then
            button.idIcon:SetImageRect(box(rect[1],rect[2],rect[3],rect[4]))
            button.idIcon:SetImageFit("smallest")
            button.idIcon:SetPadding(box(4,3,4,17))
        elseif kitArt[button.itemId] and button.idIcon then
            button.idIcon:SetImageFit("width")
        end
        -- A resource icon inherits its inventory size (108 x 110) unless
        -- bounded here. Keep its original affordability tint, clear of the art.
        local cost = button.idSpecialPartCost
        if cost and cost:GetVisible() then
            local pic = cost:GetImage()
            if pic == "Mod/e6L4ECj/Icons/Items/JAZZ_BarrelParts.png" or pic == "Mod/e6L4ECj/Icons/Items/JAZZ_ScopeParts.png" then
                cost:SetHAlign("right")
                cost:SetMargins(box(0, 1, 1, 0))
                cost:SetMaxWidth(26)
                cost:SetMaxHeight(26)
                cost:SetImageFit("smallest")
            end
        end
        if button.itemId == "JAZZ_MP5_TriggerA2" or button.itemId == "JAZZ_MP5_TriggerA4" then
            -- The two presets share a silhouette. Display their existing
            -- localized names in the free corner above the thumbnail.
            local badge = XText:new({
                HAlign = "left", VAlign = "top", Margins = box(5, 1, 0, 0),
                TextStyle = "PDARolloverTextBold", Translate = true,
                HandleMouse = false, ChildrenHandleMouse = false,
            }, button)
            badge:SetText(WeaponComponents[button.itemId].DisplayName)
            badge:Open()
        end
    end
	ctxMenu.OnDelete = function()
		if not modifyWeaponDlg.context then
			return
		end
		modifyWeaponDlg:SetActiveSpot(false, "selected")
		RestoreCloneWeaponComponents(modifyWeaponDlg.weaponClone, modifyWeaponDlg.context.weapon)
		modifyWeaponDlg.idTextAboveButtons:SetVisible(true)
	end
	modifyWeaponDlg:SetActiveSpot(slotType, "selected")
	ctxMenu:SetFocus()
	modifyWeaponDlg.idTextAboveButtons:SetVisible(false)
	modifyWeaponDlg.idChoicePopup = ctxMenu
	XDestroyRolloverWindow()
end

-- Missing slots are empty: Side2 must not block short-barrel previews on AR15s.
function GetComponentBlocksAnyOfAttachedSlots(weapon, partDef)
	for _, slot in ipairs(partDef and partDef.BlockSlots or empty_table) do
		local attached = weapon.components[slot] or ""
		local slotDef = table.find_value(weapon.ComponentSlots, "SlotType", slot)
		local default = slotDef and slotDef.DefaultComponent or ""
		if attached ~= "" and attached ~= default then
			return true, attached
		end
	end
end

-- Dovetail/Rail/RailSide/Conversion are upgrade slots, not entity spots.
-- GetWeaponSpotPosForModifyUI feeds the slot id to GetSpotBeginIndex, which asserts "Invalid spot".
local JAZZ_RailUiSpots = {
	Dovetail = { "Scope", "Mount", "Side", "Center" },
	Rail = { "Scope", "Mount", "Side", "Center" },
	RailSide = { "Side", "Side1", "Mountside", "Center" },
	Conversion = { "Center", "Scope", "Barrel" },
}

local function JAZZ_ModifyUiSpotPos(obj, names)
	if not IsValid(obj) or not obj.GetSpotBeginIndex then
		return
	end
	for _, name in ipairs(names) do
		local idx = obj:GetSpotBeginIndex(name)
		if idx and idx ~= -1 then
			return obj:GetSpotPos(idx)
		end
	end
end

-- Several kits share a model origin across meshes. Other previews move
-- the selected part relative to its socket. Draw the line to the visible
-- detail in the cabinet, leaving world models and their sockets alone.
local kitPointerSlots = {
    Stock=true, Magazine=true, Muzzle=true, Bipod=true, Rail=true,
}
local function previewPointer(model, slot)
    if not IsValid(g_Cabinet) or not IsValid(model) or model:GetParent() ~= g_Cabinet then return end
    local entity = model:GetEntity()
    if slot == "Conversion" and entity:match("^MOSIN_") then
        -- The PU option has no separate mesh until an optic is selected.
        local spot = JAZZ_ModifyUiSpotPos(model, {"Scope"})
        local body = model:GetEntityBBox()
        if spot and body then
            local p = model:GetLocalPoint(spot)
            return model:GetRelativePoint(p:x(), p:y(), body:minz() + MulDivRound(body:sizez(), 4, 5))
        end
    end
    local kit = entity:match("^JAZZ_(%w+)")
    if slot == "Barrel" and (kit == "G36" or entity == "JAZZ_AEK973S") then
        -- This kit replaces the whole silhouette. Point inside the body,
        -- clear of the adjacent side option and the edge of the image.
        local grip = JAZZ_ModifyUiSpotPos(model, {"Hand_l_grip"})
        local body = model:GetEntityBBox()
        if grip and body then
            local p = model:GetLocalPoint(grip)
            return model:GetRelativePoint(MulDivRound(p:x(), 3, 4), p:y(),
                p:z() + MulDivRound(body:maxz() - p:z(), 1, 4))
        end
    end
    if kit == "MP5" then
        if slot == "Handguard" then return JAZZ_ModifyUiSpotPos(model, {"Hand_l_grip"}) end
        if slot == "Conversion" then return JAZZ_ModifyUiSpotPos(model, {"Trigger"}) end
    end
    local parts = model.parts or empty_table
    local part = parts[slot]
    local components = model.weapon and model.weapon.components
    if entity == "USAS12" and slot == "Scope" and not IsValid(part) then
        -- The empty choice has no socket. Point at the top of the handle.
        return model:GetRelativePoint(89, 1, 162)
    end
    local bipod = slot == "Under" and components and components.Under == "JAZZ_Bipod_Under"
    if bipod and IsValid(parts.Bipod) then part = parts.Bipod end
    local shared = kit == "G3" or kit == "G36" or kit == "MP5" or kit == "SIG"
    local onKit = shared and (kitPointerSlots[slot] or (kit == "G36" and slot == "Scope"))
    if (entity == "JAZZ_R870_Body" and (slot == "Barrel" or slot == "Stock")) or
        (entity == "M2Carbine" and slot == "Muzzle") or
        (entity == "Weapon_RPK74" and slot == "Barrel") or
        (entity == "M92" and slot == "Magazine") then onKit = true end
    if not IsValid(part) or not part:GetVisible() or part:GetEntity() == "" then
        if onKit and slot == "Muzzle" then return JAZZ_ModifyUiSpotPos(model, {"Muzzletip","Muzzle"}) end
        return
    end
    local mesh = part:GetEntity()
    if mesh == "JAZZ_VZ58_StockModern" or mesh == "JAZZ_VZ58_MagQuick" or mesh == "UziWoodenStock" then
        onKit = true
    end
    if not onKit and not bipod then
        if not (model.jazzPreviewParts and model.jazzPreviewParts[slot]) and
            kit ~= "M14" and not (model.weapon and model.weapon.class == "Kimber") then return end
        local off = part:GetAttachOffset()
        if off:x() == 0 and off:y() == 0 and off:z() == 0 then return end
    end
    local bounds = part:GetEntityBBox()
    if not bounds then return end
    -- Stay on the solid edges of open frames instead of their empty centre.
    local x, z = 50, 50
    if bipod or mesh == "JAZZ_SIG_Sniper_Bipod" then z = 93
    elseif entity == "Weapon_RPK74" and slot == "Barrel" then x, z = 67, 29
    elseif entity == "M92" and slot == "Magazine" then z = 65
    elseif mesh == "JAZZ_VZ58_MagQuick" then x, z = 36, 50
    elseif mesh == "JAZZ_VZ58_StockModern" then x, z = 5, 50
    elseif mesh == "UziWoodenStock" then x, z = 27, 52
    elseif entity == "JAZZ_R870_Body" and slot == "Barrel" then x, z = 78, 70
    elseif mesh == "JAZZ_R870_PistolStock" then x, z = 26, 44
    elseif mesh == "JAZZ_R870_Stock" then x, z = 17, 46
    elseif slot == "Stock" then x, z = 5, 62
    elseif slot == "Scope" then
        if mesh == "JAZZ_G36_Rail" then z = 43
        elseif mesh == "JAZZ_G36_Optic" then x, z = 16, 64 end
    end
    return part:GetRelativePoint(bounds:minx() + MulDivRound(bounds:sizex(), x, 100),
        (bounds:miny() + bounds:maxy()) / 2, bounds:minz() + MulDivRound(bounds:sizez(), z, 100))
end

local JAZZ_GetWeaponSpotPosForModifyUI = GetWeaponSpotPosForModifyUI
function GetWeaponSpotPosForModifyUI(weaponModel, drawToSpot)
	local target = previewPointer(weaponModel, drawToSpot)
	if target then return target end
	local names = JAZZ_RailUiSpots[drawToSpot]
	if names then
		local pos = JAZZ_ModifyUiSpotPos(weaponModel, names)
		if pos then
			return pos
		end
		local parts = weaponModel and weaponModel.parts
		if parts then
			for _, part in pairs(parts) do
				pos = JAZZ_ModifyUiSpotPos(part, names)
				if pos then
					return pos
				end
			end
		end
		if IsValid(weaponModel) and weaponModel.GetPos then
			return weaponModel:GetPos()
		end
	end
	return JAZZ_GetWeaponSpotPosForModifyUI(weaponModel, drawToSpot)
end

local VanillaCanModifySlot = ModifyWeaponDlg.CanModifySlot
function ModifyWeaponDlg:CanModifySlot(slot, partId)
	if partId and JAZZ_IsHiddenModifyWeaponCraftOption(partId) then
		return false, "blocked", partId
	end
	if not slot then
		return VanillaCanModifySlot(self, slot, partId)
	end
	local weapon = self.context and self.context.weapon
	if weapon and slot then
		local rejected, blocker = JAZZ_RailReject(weapon, slot.SlotType, partId)
		if rejected then
			if not blocker or blocker == "" then
				blocker = partId
			end
			return false, "blocked", blocker
		end
	end
	if weapon and (weapon.class == "M4A1" or weapon.class == "M16A4") then
		local components = weapon.components or empty_table
		if (slot.SlotType == "Side" or slot.SlotType == "Under")
			and components.Handguard ~= "JAZZ_Handguard_RIS"
			and partId ~= "" then
			return false, "blocked", components.Handguard or "JAZZ_Handguard"
		end
		if slot.SlotType == "Handguard" and partId and partId ~= "JAZZ_Handguard_RIS" then
			local attached = (components.Under or "") ~= "" and components.Under or components.Side
			if attached and attached ~= "" then
				return false, "blocked", attached
			end
		end
	end
	local filtered = JAZZ_FilterModifyWeaponCraftOptions(slot.AvailableComponents)
	local slot_view = setmetatable({ AvailableComponents = filtered }, { __index = slot })
	return VanillaCanModifySlot(self, slot_view, partId)
end

-- CloseRange* is shared by Barrel/Scope/Side — never show slot prefix "Ствол"/"Barrel".
local function JazzSanitizeCloseRangeEffectText(effectName, text)
	if type(text) ~= "string" or text == "" then
		return text
	end
	if effectName ~= "CloseRangeIncrease" and effectName ~= "CloseRangeDecrease"
		and effectName ~= "CloseRangeFactorIncrease" and effectName ~= "CloseRangeFactorDecrease" then
		return text
	end
	text = text:gsub("^Ствол:%s*", "Ближняя зона: ")
	text = text:gsub("^Barrel:%s*", "Close range: ")
	return text
end

-- Harden description data: never Untranslated() a pure lookup-tag string.
function GetWeaponComponentDescriptionData(componentPreset)
	local data = {}
	for _, effectName in ipairs(componentPreset.ModificationEffects or empty_table) do
		local effect = WeaponComponentEffects[effectName]
		if effect and effect.Description then
			local text = _InternalTranslate(effect.Description, componentPreset)
			if type(text) == "string" and text ~= "" and not IsLookupTag(text) then
				text = _InternalTranslate(Untranslated(text), effect)
			end
			text = JazzSanitizeCloseRangeEffectText(effectName, text)
			-- Use %S (any non-space): Lua %w is ASCII-only and drops pure-Cyrillic
			-- descriptions (IncreaseReloadAP / ReduceReliability) that have no digits.
			if type(text) == "string" and text:find("%S") and not IsLookupTag(text) then
				data[effectName] = { display = Untranslated(text) }
			elseif type(text) == "string" and text:find("%S") then
				data[effectName] = { display = TLookupTag(text) }
			end
		end
	end
	return data
end

-- Avoid Untranslated("<bullet_point> ") assert when effect description resolves empty
-- (IsLookupTag treats "<bullet_point> " as a pure lookup-tag string).
local JazzExtraStatExceptions = { "Damage", "WeaponRange", "AimAccuracy", "CritChance", "BaseAP", "ShootAP" }

function ModifyWeaponDlg:GetWeaponComponentsCombinedEffects(components)
	local collectedData = {}
	components = components or (self.weaponClone and self.weaponClone.components)
	for slot, comp in pairs(components or empty_table) do
		if #(comp or "") == 0 or not WeaponComponents[comp] then
			goto continue
		end
		local data = GetWeaponComponentDescriptionData(WeaponComponents[comp])
		for key, mod in pairs(data) do
			if not table.find(JazzExtraStatExceptions, key) then
				local value = mod.value
				if collectedData[key] and value then
					collectedData[key].value = collectedData[key].value + value
				else
					collectedData[key] = mod
				end
			end
		end
		::continue::
	end

	local lines = {}
	for _, mod in sorted_pairs(collectedData) do
		local body = _InternalTranslate(mod.display, mod)
		if type(body) == "string" and body:find("%S") then
			lines[#lines + 1] = T{990002014, "<bullet_point> <text>", text = Untranslated(body)}
		end
	end
	return table.concat(lines, "\n"), collectedData
end

local VanillaGetWeaponComponentDescription = GetWeaponComponentDescription
function GetWeaponComponentDescription(componentPreset)
	local data = GetWeaponComponentDescriptionData(componentPreset)
	local lead = {}
	local effect_lines = {}
	local indices = {}
	-- The choice popup and the attachment rollover already title the card with DisplayName.
	-- Repeating it here painted the name twice: header, then the first body line.
	if componentPreset and componentPreset.Description then
		lead[#lead + 1] = T{componentPreset.Description, componentPreset}
	end
	for modName, mod in sorted_pairs(data) do
		local body = _InternalTranslate(mod.display, mod)
		if type(body) == "string" and body:find("%S") then
			local text = T{990002014, "<bullet_point> <text>", text = Untranslated(body)}
			effect_lines[#effect_lines + 1] = text
			local effect = WeaponComponentEffects[modName]
			if effect then
				indices[text] = effect.SortKey
			end
		end
	end
	table.sort(effect_lines, function(a, b)
		return (indices[a] or 0) < (indices[b] or 0)
	end)
	-- Baseline / visual-only options: name + short note instead of opaque "No changes".
	if #effect_lines == 0 and not (componentPreset and componentPreset.Description) then
		lead[#lead + 1] = T(990002451, --[[GetWeaponComponentDescription baseline]] "Базовый вариант. Не меняет характеристики оружия.")
	end
	local lines = lead
	for _, line in ipairs(effect_lines) do
		lines[#lines + 1] = line
	end
	if #lines == 0 then
		return VanillaGetWeaponComponentDescription(componentPreset)
	end
	return table.concat(lines, "\n"), data
end

local VanillaApplyChangesSlot = ModifyWeaponDlg.ApplyChangesSlot
local jazz_applying_mounts = false
local jazz_mounts_already_applied = {}
local JAZZ_MOUNT_BEFORE_OPTIC = { "Dovetail", "Rail", "RailSide", "Conversion" }

-- One confirm can dirty the shoe and the sight together. pairs() order would
-- try the sight first and the gate would refuse it. Slots applied here are
-- skipped when the vanilla loop reaches them, so Parts are not charged twice.
local function JazzApplyMountsBeforeOptics(dlg, modSlot)
	if jazz_applying_mounts then
		return
	end
	if modSlot ~= "Scope" and modSlot ~= "Side" and modSlot ~= "Under" then
		return
	end
	local actual = dlg.context and dlg.context.weapon
	local clone = dlg.weaponClone
	if not actual or not clone or not clone.components then
		return
	end
	actual.components = actual.components or {}
	jazz_applying_mounts = true
	local ok, err = pcall(function()
		for _, slot in ipairs(JAZZ_MOUNT_BEFORE_OPTIC) do
			local newId = clone.components[slot]
			if newId ~= nil then
				local oldId = actual.components[slot]
				if oldId == nil or newId ~= oldId then
					dlg:ApplyChangesSlot(slot)
					if (actual.components[slot] or "") == (newId or "") then
						jazz_mounts_already_applied[slot] = true
					end
				end
			end
		end
	end)
	jazz_applying_mounts = false
	if not ok then
		error(err)
	end
end

function ModifyWeaponDlg:ApplyChangesSlot(modSlot, skipChance)
	assert(modSlot)
	if jazz_mounts_already_applied[modSlot] then
		jazz_mounts_already_applied[modSlot] = nil
		local clone = self.weaponClone
		local actual = self.context and self.context.weapon
		local pending = clone and clone.components and clone.components[modSlot] or ""
		local current = actual and actual.components and actual.components[modSlot] or ""
		-- Same confirm looping back onto a mount we just seated. A later edit
		-- has a different pending id and must still run.
		if pending == current then
			return
		end
	end
	if not modSlot or not self.canEdit then
		return
	end
	JazzApplyMountsBeforeOptics(self, modSlot)
	local actualWeapon = self.context.weapon
	local owner_id = self.context.owner
	local owner = JazzGetOwnerUnit(owner_id)
	local newId = self.weaponClone.components[modSlot] or ""
	local oldId = actualWeapon.components[modSlot] or ""
	if newId == oldId then
		return VanillaApplyChangesSlot(self, modSlot, skipChance)
	end

	local bag = owner and owner.Squad and GetSquadBagInventory(owner.Squad)

	-- Removing a removable module → return InventoryItem (Mech check inside API).
	if (newId == "" or newId == false) and JAZZ_IsRemovableWeaponComponent(oldId, modSlot) then
		CreateMapRealTimeThread(function()
			local ok, result = JAZZ_RemoveRemovableAttachment(actualWeapon, owner, modSlot, bag)
			if not ok then
				PlayFX("WeaponModificationFail", "start")
				if result == "broken" then
					CombatLog("important", T(990002503, "Removal failed. Attachment broken."))
					self.weaponClone:SetWeaponComponent(modSlot, false)
					ObjModified(actualWeapon)
					ObjModified(self)
				elseif result == "failed" then
					CombatLog("important", T(990002010, "Removal failed. Weapon resource max reduced."))
				else
					CombatLog("important", T(238606985729, "Modification failed."))
				end
				return
			end
			PlayFX("WeaponModificationSuccess", "start")
			CombatLog("important", T{753849538837, "Modification of <weapon> successful", weapon = actualWeapon.DisplayName})
			self.weaponClone:SetWeaponComponent(modSlot, false)
			ObjModified(actualWeapon)
			ObjModified(self)
		end)
		return
	end

	-- Installing a removable module → consume matching InventoryItem
	-- (FreeParts cheat: spawn a temp item so cabinet install works without inventory stock).
	if newId ~= "" and JAZZ_IsRemovableWeaponComponent(newId, modSlot) then
		CreateMapRealTimeThread(function()
			local item, inv = JazzFindRemovableAttachmentItem(owner, newId)
			if not item and CheatEnabled("FreeParts") then
				item = JAZZ_CreateRemovableAttachment(newId)
				inv = nil
			end
			if not item then
				PlayFX("WeaponModificationFail", "start")
				CombatLog("important", T(990002011, "No removable attachment item in inventory."))
				return
			end
			-- Swap installs eject the previous module inside Install (no second Mech roll).
			local ok, result = JAZZ_InstallRemovableAttachment(actualWeapon, owner, modSlot, item, inv)
			if not ok then
				PlayFX("WeaponModificationFail", "start")
				if result == "failed" then
					CombatLog("important", T(990002012, "Install failed. Weapon resource max reduced."))
				else
					CombatLog("important", T(238606985729, "Modification failed."))
				end
				-- FreeParts temp item was never in inventory — don't leak it on fail.
				if not inv and IsKindOf(item, "InventoryItem") then
					DoneObject(item)
				end
				return
			end
			PlayFX("WeaponModificationSuccess", "start")
			CombatLog("important", T{753849538837, "Modification of <weapon> successful", weapon = actualWeapon.DisplayName})
			self.weaponClone:SetWeaponComponent(modSlot, newId)
			ObjModified(actualWeapon)
			ObjModified(self)
		end)
		return
	end

	-- Replacing a removable module with a non-removable default (e.g. JAZZ_MagNormal / IronSight):
	-- return the removed attachment to the squad bag before VanillaApplyChangesSlot seats newId.
	if newId ~= "" and not JAZZ_IsRemovableWeaponComponent(newId, modSlot)
		and JAZZ_IsRemovableWeaponComponent(oldId, modSlot) then
		local ok, result = JAZZ_RemoveRemovableAttachment(actualWeapon, owner, modSlot, bag)
		if not ok then
			PlayFX("WeaponModificationFail", "start")
			if result == "broken" then
				CombatLog("important", T(990002503, "Removal failed. Attachment broken."))
				self.weaponClone:SetWeaponComponent(modSlot, false)
				ObjModified(actualWeapon)
				ObjModified(self)
			elseif result == "failed" then
				CombatLog("important", T(990002010, "Removal failed. Weapon resource max reduced."))
			else
				CombatLog("important", T(238606985729, "Modification failed."))
			end
			return
		end
		ObjModified(actualWeapon)
	end

	return VanillaApplyChangesSlot(self, modSlot, skipChance)
end
