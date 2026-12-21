-- JAZZ-INV-UX: Wide Tactical hybrid inventory helpers
-- Provides:
--   1. "+ БК" (JazzInventoryAutoRefillAmmo) & "В сумку" (JazzInventoryDumpBackpackToBag)
--   2. Safe visual category filter (priority sort + dim non-matching, zero grid-coord corruption)
--   3. Right-panel tab switcher (Bag / Squad Backpacks in ammo mode; Split Loot + Bag in loot mode) + drop-on-tab
--   4. Compatible weapon highlighting when dragging JAZZ_RemovableAttachment
--   5. Compact locked 0-capacity loadout slot summary

if FirstLoad then
	g_JazzInventoryFilter = "all"
	g_JazzInventoryRightTab = "bag"
	JazzHighlightWeaponsForAmmo_Orig = false
end

function JazzInventoryItemMatchesFilter(item, filter)
	filter = filter or g_JazzInventoryFilter or "all"
	if filter == "all" or not item then
		return true
	end
	if filter == "ammo" then
		return IsKindOfClasses(item, "Ammo", "Ordnance", "Grenade", "Flare")
	elseif filter == "med" then
		return IsKindOf(item, "Medicine") or item.class == "Meds" or item.class == "JAZZ_Bandage"
	elseif filter == "attach" then
		return IsKindOf(item, "JAZZ_RemovableAttachment")
	elseif filter == "parts" then
		if IsKindOf(item, "JAZZ_RemovableAttachment") or IsKindOf(item, "Medicine") or item.class == "Meds" then
			return false
		end
		return item.class == "Parts"
			or item.class == "JAZZ_BarrelParts"
			or item.class == "JAZZ_ScopeParts"
			or IsKindOfClasses(item, "ToolItem", "ConditionAndRepair", "Valuables", "MiscItem", "ExplosiveSubstance")
	end
	return true
end

function JazzInventoryApplyFilterVisuals(dlg)
	dlg = dlg or GetMercInventoryDlg()
	if not dlg or dlg.window_state == "destroying" then
		return
	end
	local filter = g_JazzInventoryFilter or "all"
	for slot_ctrl in pairs(dlg.slots or empty_table) do
		if slot_ctrl and slot_ctrl.window_state ~= "destroying" and slot_ctrl.item_windows then
			local ctx = slot_ctrl:GetContext()
			local is_storage = ctx and JazzIsStorageInventory and JazzIsStorageInventory(ctx)
			if is_storage then
				for item_wnd, item in pairs(slot_ctrl.item_windows) do
					if item_wnd and item_wnd.window_state ~= "destroying" then
						local match = JazzInventoryItemMatchesFilter(item, filter)
						item_wnd:SetTransparency(match and 0 or 175)
					end
				end
			end
		end
	end
end

function JazzInventorySetFilter(dlg, filter)
	g_JazzInventoryFilter = filter or "all"
	dlg = dlg or GetMercInventoryDlg()
	if not dlg then
		return
	end
	-- Visually update filter buttons if present
	local bar = dlg:ResolveId("idJazzFilterBar")
	if bar then
		for _, btn in ipairs(bar) do
			if btn.jazz_filter_id then
				local active = btn.jazz_filter_id == g_JazzInventoryFilter
				btn:SetToggled(active)
			end
		end
	end
	-- Float matching category to the top of SquadBag
	local unit = dlg.selected_unit
	if unit and unit.Squad and (SortItemsInBagNow or SortItemsInBag) then
		(SortItemsInBagNow or SortItemsInBag)(unit.Squad)
		if InventoryUIResetSquadBag then
			InventoryUIResetSquadBag()
		end
		InventoryUIRespawn()
	else
		JazzInventoryApplyFilterVisuals(dlg)
	end
end

function JazzInventoryGetVirtualWidth(dlg)
	local sz = UIL and UIL.GetScreenSize and UIL.GetScreenSize()
	local sw = sz and sz:x() or 1920
	local sx = dlg and dlg.scale and dlg.scale:x() or 1000
	if sx <= 0 then
		sx = 1000
	end
	return MulDivRound(sw, 1000, sx)
end

function JazzInventorySyncRightPanels(dlg)
	dlg = dlg or GetMercInventoryDlg()
	if not dlg or dlg.window_state == "destroying" then
		return
	end
	local avail_w = JazzInventoryGetVirtualWidth(dlg)
	local is_ultrawide_dual = avail_w >= 2480
	local is_wide = avail_w >= 2240
	local is_compact = avail_w < 1840 -- 16:10 (1728px) or 16:9 with elevated UI scale

	local squads = dlg:ResolveId("idPartyContainer")
	local unit_info = dlg:ResolveId("idUnitInfo")
	local bar = dlg:ResolveId("idJazzStorageBar")
	local panels = dlg:ResolveId("idJazzStoragePanels")
	local right_wrap = dlg:ResolveId("idJazzRightWrap")
	local center_wrap = dlg:ResolveId("idJazzCenterWrap")
	local center_ctrl = dlg:ResolveId("idCenter")
	local right_ctrl = dlg:ResolveId("idRight")

	-- Responsive scaling for 16:10 / 16:9 / 21:9+
	-- With 4x2 AmmoInventory, idUnitInfo is ~80px narrower, so the right storage column gets more room!
	if is_ultrawide_dual then
		-- 21:9 / 32:9: Bag/Loot and Squad Backpacks side-by-side
		local sc_unit = avail_w >= 2900 and 980 or 900
		local sc_center = avail_w >= 2900 and 900 or 800
		local sc_right = avail_w >= 2900 and 1000 or 900
		if squads then
			squads:SetScaleModifier(point(960, 960))
			squads:SetMinWidth(175)
			squads:SetMaxWidth(200)
		end
		if unit_info then unit_info:SetScaleModifier(point(sc_unit, sc_unit)) end
		if bar then bar:SetScaleModifier(point(880, 880)) end
		if center_ctrl then center_ctrl:SetScaleModifier(point(sc_center, sc_center)) end
		if right_ctrl then right_ctrl:SetScaleModifier(point(sc_right, sc_right)) end
		if panels then panels:SetLayoutMethod("HList") end
	elseif is_wide then
		-- Narrow ultrawide (2240..2479): 3-column centered with comfortable scale
		if squads then
			squads:SetScaleModifier(point(960, 960))
			squads:SetMinWidth(180)
			squads:SetMaxWidth(205)
		end
		if unit_info then unit_info:SetScaleModifier(point(940, 940)) end
		if bar then bar:SetScaleModifier(point(880, 880)) end
		if center_ctrl then center_ctrl:SetScaleModifier(point(920, 920)) end
		if right_ctrl then right_ctrl:SetScaleModifier(point(1000, 1000)) end
		if panels then panels:SetLayoutMethod("VList") end
	elseif is_compact then
		-- 16:10 (1620px usable inner frame) or 16:9 with >100% UI scale
		if squads then
			squads:SetScaleModifier(point(820, 820))
			squads:SetMinWidth(145)
			squads:SetMaxWidth(165)
		end
		if unit_info then unit_info:SetScaleModifier(point(780, 780)) end
		if bar then bar:SetScaleModifier(point(780, 780)) end
		if center_ctrl then center_ctrl:SetScaleModifier(point(750, 750)) end
		if right_ctrl then right_ctrl:SetScaleModifier(point(850, 850)) end
		if panels then panels:SetLayoutMethod("VList") end
	else
		-- Standard 16:9 (1800px usable inner frame) — wider right storage panel thanks to 4x2 AmmoInventory
		if squads then
			squads:SetScaleModifier(point(900, 900))
			squads:SetMinWidth(160)
			squads:SetMaxWidth(185)
		end
		if unit_info then unit_info:SetScaleModifier(point(860, 860)) end
		if bar then bar:SetScaleModifier(point(850, 850)) end
		if center_ctrl then center_ctrl:SetScaleModifier(point(840, 840)) end
		if right_ctrl then right_ctrl:SetScaleModifier(point(940, 940)) end
		if panels then panels:SetLayoutMethod("VList") end
	end

	local is_loot = dlg.Mode == "loot"
	local tab = g_JazzInventoryRightTab or "bag"
	if is_ultrawide_dual then
		-- On 21:9+ both panels fit side-by-side at full height in BOTH normal and loot modes
		if center_wrap then
			center_wrap:SetVisible(true)
			center_wrap:SetMaxHeight(960)
		end
		if center_ctrl then
			center_ctrl:SetMaxHeight(942)
		end
		if right_wrap then
			right_wrap:SetVisible(true)
			right_wrap:SetMaxHeight(860)
		end
		if right_ctrl then
			right_ctrl:SetMaxHeight(752)
		end
	elseif is_loot then
		-- Hybrid Split View: Loot/Stash on top, Squad Supplies/Backpacks on bottom
		if center_wrap then
			center_wrap:SetVisible(true)
			center_wrap:SetMaxHeight(480)
		end
		if center_ctrl then
			center_ctrl:SetMaxHeight(440)
		end
		if right_wrap then
			right_wrap:SetVisible(true)
			right_wrap:SetMaxHeight(360)
		end
		if right_ctrl then
			right_ctrl:SetMaxHeight(350)
		end
	else
		-- Full-height tabbed view: Squad Bag OR Squad Backpacks
		if center_wrap then
			center_wrap:SetVisible(tab == "bag")
			center_wrap:SetMaxHeight(960)
		end
		if center_ctrl then
			center_ctrl:SetMaxHeight(942)
		end
		if right_wrap then
			right_wrap:SetVisible(tab == "squad")
			right_wrap:SetMaxHeight(860)
		end
		if right_ctrl then
			right_ctrl:SetMaxHeight(752)
		end
	end
	local content = dlg:ResolveId("idDlgContent")
	if content then
		content:InvalidateMeasure(true)
	end
	local show_tabs = (not is_loot) and (not is_ultrawide_dual)
	local tabs_row = dlg:ResolveId("idJazzTabsRow")
	if tabs_row then
		tabs_row:SetVisible(show_tabs)
	end
	local btn_bag = dlg:ResolveId("idJazzTabBag")
	local btn_squad = dlg:ResolveId("idJazzTabSquad")
	if btn_bag then
		btn_bag:SetVisible(show_tabs)
		btn_bag:SetToggled(tab == "bag")
	end
	if btn_squad then
		btn_squad:SetVisible(show_tabs)
		btn_squad:SetToggled(tab == "squad")
	end
end

function JazzInventorySetRightTab(dlg, tab)
	g_JazzInventoryRightTab = (tab == "squad") and "squad" or "bag"
	JazzInventorySyncRightPanels(dlg)
	JazzInventoryApplyFilterVisuals(dlg)
end

function JazzInventoryDropOnBagTab(dlg, drag_win, pt, drag_source_win)
	local item = InventoryDragItem
	if not item or not IsKindOf(item, "SquadBagItem") then
		PlayFX("DropItemFail", "start")
		return "not valid target"
	end
	local unit = dlg and dlg.selected_unit
	local squad_id = unit and unit.Squad
	if not squad_id then
		PlayFX("DropItemFail", "start")
		return "not valid target"
	end
	local bag = GetSquadBagInventory(squad_id)
	if not bag or InventoryStartDragContext == bag then
		return "not valid target"
	end
	local args = {
		item = item,
		src_container = InventoryStartDragContext,
		src_container_slot_name = InventoryStartDragSlotName,
		dest_container = bag,
		dest_container_slot_name = "Inventory",
	}
	local res = MoveItem(args)
	if not res then
		if StartDragSource then
			StartDragSource:ClearDragState(drag_win)
		end
		PlayFX("DropItem", "start")
		InventoryUIRespawn()
		return false
	end
	PlayFX("DropItemFail", "start")
	return res
end

local function JazzInventoryAmmoFallbackRank(item)
	local cls = string.lower(tostring(item and item.class or ""))
	-- Prefer standard/basic FMJ/Buckshot over expensive special ammo (AP/APP/Match/HP/Subsonic)
	if cls:find("_fmj", 1, true) or cls:find("_basic", 1, true) or cls:find("_buckshot", 1, true) or cls:find("_ball", 1, true) then
		return 1
	end
	if cls:find("_hp", 1, true) or cls:find("_tracer", 1, true) or cls:find("_slug", 1, true) then
		return 2
	end
	if cls:find("_ap", 1, true) or cls:find("_match", 1, true) or cls:find("_sub", 1, true) then
		return 4
	end
	return 3
end

function JazzInventoryAutoRefillAmmo(unit)
	if not unit or InventoryIsCombatMode() or not unit:CanBeControlled() then
		PlayFX("IactDisabled", "start")
		return 0
	end
	local squad_id = unit.Squad
	if not squad_id then
		PlayFX("IactDisabled", "start")
		return 0
	end
	local bag = GetSquadBagInventory(squad_id)
	if not bag then
		PlayFX("IactDisabled", "start")
		return 0
	end

	-- Collect calibers & preferred ammo classes from equipped weapons (active weapon set first)
	local active_slot = unit.current_weapon == "Handheld B" and "Handheld B" or "Handheld A"
	local other_slot = active_slot == "Handheld A" and "Handheld B" or "Handheld A"
	local calibers = {}
	local preferred = {}
	for _, slot_name in ipairs({ active_slot, other_slot }) do
		unit:ForEachItemInSlot(slot_name, "Firearm", function(wep)
			if wep.Caliber and wep.Caliber ~= "" then
				calibers[wep.Caliber] = true
				if wep.ammo and wep.ammo.class then
					preferred[wep.Caliber] = preferred[wep.Caliber] or wep.ammo.class
				end
			end
		end)
	end
	if not next(calibers) then
		PlayFX("IactDisabled", "start")
		return 0
	end

	local moved_total = 0

	local function pull_from_bag_into_stack(target_stack, need)
		if need <= 0 then
			return 0
		end
		local taken = 0
		local bag_stacks = {}
		bag:ForEachItemInSlot("Inventory", "Ammo", function(bitem)
			if bitem.class == target_stack.class and (bitem.Amount or 0) > 0 then
				bag_stacks[#bag_stacks + 1] = bitem
			end
		end)
		for _, bitem in ipairs(bag_stacks) do
			if taken >= need then
				break
			end
			local take = Min(need - taken, bitem.Amount or 0)
			if take > 0 then
				target_stack.Amount = (target_stack.Amount or 0) + take
				bitem.Amount = (bitem.Amount or 0) - take
				taken = taken + take
				if (bitem.Amount or 0) <= 0 then
					bag:RemoveItem("Inventory", bitem, "no_update")
					DoneObject(bitem)
				end
			end
		end
		return taken
	end

	-- Pass 1: top up existing partial stacks in AmmoInventory for equipped calibers
	unit:ForEachItemInSlot("AmmoInventory", "Ammo", function(aitem)
		if aitem.Caliber and calibers[aitem.Caliber] then
			local cap = JazzGetPersonalMaxStacks and JazzGetPersonalMaxStacks(aitem) or aitem.MaxStacks or 30
			local need = cap - (aitem.Amount or 0)
			if need > 0 then
				moved_total = moved_total + pull_from_bag_into_stack(aitem, need)
			end
		end
	end)

	-- Pass 2: if a caliber has no stack in AmmoInventory yet and there is a free tile,
	-- pull one personal stack: loaded weapon ammo first, then smart fallback (FMJ/Basic -> cheapest common -> special)
	for cal in sorted_pairs(calibers) do
		local has_any = false
		unit:ForEachItemInSlot("AmmoInventory", "Ammo", function(aitem)
			if aitem.Caliber == cal and (aitem.Amount or 0) > 0 then
				has_any = true
				return "break"
			end
		end)
		if not has_any then
			local chosen
			local chosen_rank = 999
			local chosen_cost = 999999
			local pref_cls = preferred[cal]
			bag:ForEachItemInSlot("Inventory", "Ammo", function(bitem)
				if bitem.Caliber == cal and (bitem.Amount or 0) > 0 then
					if pref_cls and bitem.class == pref_cls then
						chosen = bitem
						chosen_rank = 0
						return "break"
					end
					local rank = JazzInventoryAmmoFallbackRank(bitem)
					local cost = bitem.Cost or 0
					if rank < chosen_rank
						or (rank == chosen_rank and cost < chosen_cost)
						or (rank == chosen_rank and cost == chosen_cost and (bitem.Amount or 0) > (chosen and chosen.Amount or 0)) then
						chosen = bitem
						chosen_rank = rank
						chosen_cost = cost
					end
				end
			end)
			if chosen then
				local cap = JazzGetPersonalMaxStacks and JazzGetPersonalMaxStacks(chosen) or 30
				local take = Min(cap, chosen.Amount or 0)
				if take > 0 then
					local clone = PlaceInventoryItem(chosen.class)
					if clone then
						clone.Amount = take
						if JazzApplyStackContext then
							JazzApplyStackContext(clone, unit)
						end
						local pos = unit:AddItem("AmmoInventory", clone)
						if pos then
							chosen.Amount = (chosen.Amount or 0) - take
							if (chosen.Amount or 0) <= 0 then
								bag:RemoveItem("Inventory", chosen, "no_update")
								DoneObject(chosen)
							end
							moved_total = moved_total + take
						else
							DoneObject(clone)
						end
					end
				end
			end
		end
	end

	if moved_total > 0 then
		(SortItemsInBagNow or SortItemsInBag)(squad_id)
		InventoryUIResetSquadBag()
		ObjModified(unit)
		InventoryUIRespawn()
		PlayFX("DropItem", "start")
		CombatLog("short", T{890000000013060, "<merc>: пополнено патронов ×<amount>", merc = unit.Nick or unit.Name, amount = moved_total})
	else
		PlayFX("IactDisabled", "start")
	end
	return moved_total
end

function JazzInventoryDumpBackpackToBag(unit)
	if not unit or InventoryIsCombatMode() or not unit:CanBeControlled() then
		PlayFX("IactDisabled", "start")
		return 0
	end
	local squad_id = unit.Squad
	if not squad_id then
		PlayFX("IactDisabled", "start")
		return 0
	end
	local bag = GetSquadBagInventory(squad_id)
	if not bag then
		PlayFX("IactDisabled", "start")
		return 0
	end

	local to_move = {}
	unit:ForEachItemInSlot("Inventory", function(item)
		if item and IsKindOf(item, "SquadBagItem") then
			to_move[#to_move + 1] = item
		end
	end)
	if #to_move == 0 then
		PlayFX("IactDisabled", "start")
		return 0
	end

	local moved = 0
	for _, item in ipairs(to_move) do
		local removed = unit:RemoveItem("Inventory", item)
		if removed then
			bag:AddAndStackItem(removed)
			moved = moved + 1
		end
	end
	if moved > 0 then
		(SortItemsInBagNow or SortItemsInBag)(squad_id)
		InventoryUIResetSquadBag()
		ObjModified(unit)
		InventoryUIRespawn()
		PlayFX("DropItem", "start")
	end
	return moved
end

function JazzInventoryGetLockedSlotsInfo(unit)
	if not unit or not unit.GetInventoryMaxSlots then
		return "", ""
	end
	local exp = unit.Explosives or 0
	local med = unit.Medical or 0
	local mech = unit.Mechanical or 0
	local lines = {}
	if (unit:GetInventoryMaxSlots("GrenadesInventory") or 0) <= 0 then
		lines[#lines + 1] = string.format("• Гранаты (макс 4) — Взрывчатка ≥ 30 (сейчас %d)", exp)
	end
	if (unit:GetInventoryMaxSlots("OrdnanceInventory") or 0) <= 0 then
		lines[#lines + 1] = string.format("• Взрывчатка / C4 (макс 3) — Взрывчатка ≥ 80 (сейчас %d)", exp)
	end
	if (unit:GetInventoryMaxSlots("MedicalInventory") or 0) <= 0 then
		lines[#lines + 1] = string.format("• Мед. подсумок (макс 4) — Медицина ≥ 40 (сейчас %d)", med)
	end
	if (unit:GetInventoryMaxSlots("PocketInventory") or 0) <= 0 then
		lines[#lines + 1] = string.format("• Инструменты (макс 3) — Механика ≥ 50 (сейчас %d)", mech)
	end
	if (unit:GetInventoryMaxSlots("KnifeInventory") or 0) <= 0 then
		lines[#lines + 1] = "• Метательные ножи (макс 2) — перк «Ночной боец», «Скрытность» или «Метание»"
	end
	if #lines == 0 then
		return "", ""
	end
	local badge = string.format("Закрыто слотов: %d [?]", #lines)
	local tip = table.concat(lines, "\n")
	return badge, tip
end

function JazzInventoryGetLockedSlotsText(unit)
	local badge = JazzInventoryGetLockedSlotsInfo(unit)
	return badge
end

-- Highlight compatible weapons when dragging a JAZZ_RemovableAttachment
if not JazzHighlightWeaponsForAmmo_Orig and rawget(_G, "HighlightWeaponsForAmmo") then
	rawset(_G, "JazzHighlightWeaponsForAmmo_Orig", HighlightWeaponsForAmmo)
end
if JazzHighlightWeaponsForAmmo_Orig then
	function HighlightWeaponsForAmmo(item, bShow)
		if item and IsKindOf(item, "JAZZ_RemovableAttachment") and JazzIsRemovableInstallTarget then
			local dlg = GetMercInventoryDlg()
			if not dlg then
				return
			end
			for slot_ctrl in pairs(dlg.slots or empty_table) do
				if slot_ctrl and slot_ctrl.window_state ~= "destroying" and slot_ctrl.item_windows then
					for item_wnd, slot_item in pairs(slot_ctrl.item_windows) do
						if item_wnd and item_wnd.window_state ~= "destroying"
							and JazzIsRemovableInstallTarget(item, slot_item) then
							if item_wnd.idRollover then
								item_wnd.idRollover:SetVisible(not not bShow)
							end
						end
					end
				end
			end
			return
		end
		return JazzHighlightWeaponsForAmmo_Orig(item, bShow)
	end
end

-- Unload weapon into owner's personal AmmoInventory (or OrdnanceInventory/Inventory for 40mm/RPG) first;
-- only overflow goes into squadBag (never loses rounds, respects personal MaxStacks).
local function JazzFindWeaponOwnerUnit(weapon)
	if not weapon then
		return false
	end
	local owner_id = rawget(weapon, "owner")
	if owner_id then
		local unit = (not gv_SatelliteView and g_Units and g_Units[owner_id])
			or (gv_UnitData and gv_UnitData[owner_id])
		if unit then
			return unit
		end
	end
	-- Underslung subweapons may not have .owner set; check selected inventory unit
	local dlg = GetMercInventoryDlg and GetMercInventoryDlg()
	local sel = dlg and dlg.selected_unit
	if sel and sel.ForEachItem then
		local owns = false
		sel:ForEachItem(function(it)
			if it == weapon then
				owns = true
				return "break"
			end
			if IsKindOf(it, "FirearmBase") and it.GetSubweapon then
				local sub = it:GetSubweapon("Firearm")
				if sub == weapon then
					owns = true
					return "break"
				end
			end
		end)
		if owns then
			return sel
		end
	end
	return false
end

function UnloadWeapon(item, squadBag)
	local ammo = item and item.ammo
	if item then
		item.ammo = false
	end
	if ammo and (ammo.Amount or 0) > 0 then
		local unit = JazzFindWeaponOwnerUnit(item)
		local placed_any = false
		if unit and unit.CheckClass then
			local slot = JazzGetAmmoLoadoutSlot and JazzGetAmmoLoadoutSlot(unit, ammo) or "AmmoInventory"
			if slot and unit:CheckClass(ammo, slot) then
				local personal = JazzGetPersonalMaxStacks and JazzGetPersonalMaxStacks(ammo) or ammo.MaxStacks or 30
				JazzApplyStackContext(ammo, unit)
				-- 1. Merge into existing partial stacks in personal slot
				local merged = MergeStackIntoContainer(unit, slot, ammo)
				if merged then
					placed_any = true
				end
				-- 2. Place remaining rounds into free tiles of personal slot (respecting personal cap)
				while (ammo.Amount or 0) > 0 do
					if ammo.Amount > personal then
						local chunk = JazzCloneStackRemainder and JazzCloneStackRemainder(ammo, personal)
						if not chunk then
							break
						end
						JazzApplyStackContext(chunk, unit)
						if unit:AddItem(slot, chunk) then
							ammo.Amount = ammo.Amount - personal
							placed_any = true
						else
							DoneObject(chunk)
							break
						end
					else
						if unit:AddItem(slot, ammo) then
							ammo = false
							placed_any = true
						end
						break
					end
				end
				if ammo and (ammo.Amount or 0) <= 0 then
					DoneObject(ammo)
					ammo = false
				end
				if placed_any then
					ObjModified(unit)
				end
			end
		end
		-- 3. Any overflow (or ownerless loot weapon) goes to squadBag
		if ammo and (ammo.Amount or 0) > 0 and squadBag and squadBag.AddAndStackItem then
			if JazzApplyStackContext then
				JazzApplyStackContext(ammo, squadBag)
			end
			squadBag:AddAndStackItem(ammo)
		end
	end
	if item and IsKindOf(item, "Firearm") then
		item:OnUnloadWeapon()
	end
	if InventoryUIRespawn then
		InventoryUIRespawn()
	end
end

-- Savegame migration: when AmmoInventory changed from 8x1 to 4x2,
-- repack any item stored at x > 4 into valid 4x2 coordinates so nothing becomes hidden.
local function JazzMigrateUnitAmmoTo4x2(unit)
	if not unit or not unit.ForEachItemInSlot then
		return
	end
	local displaced = {}
	unit:ForEachItemInSlot("AmmoInventory", function(item, slot, left, top)
		if left and left > 4 then
			displaced[#displaced + 1] = item
		end
	end)
	for _, item in ipairs(displaced) do
		unit:RemoveItem("AmmoInventory", item, "no_update")
		if not unit:AddItem("AmmoInventory", item) then
			if not unit:AddItem("Inventory", item) and JazzDepositItemToSquadBag then
				JazzDepositItemToSquadBag(unit, item)
			end
		end
	end
end

function OnMsg.LoadGame()
	for _, unit in pairs(rawget(_G, "gv_UnitData") or empty_table) do
		JazzMigrateUnitAmmoTo4x2(unit)
	end
	for _, unit in pairs(rawget(_G, "g_Units") or empty_table) do
		JazzMigrateUnitAmmoTo4x2(unit)
	end
end

function OnMsg.RespawnedInventory()
	local dlg = GetMercInventoryDlg()
	if dlg then
		JazzInventorySyncRightPanels(dlg)
		JazzInventoryApplyFilterVisuals(dlg)
	end
end

function OnMsg.SystemSize()
	local dlg = GetMercInventoryDlg()
	if dlg then
		DelayedCall(0, function()
			if dlg and dlg.window_state ~= "destroying" then
				JazzInventorySyncRightPanels(dlg)
				JazzInventoryApplyFilterVisuals(dlg)
			end
		end)
	end
end
