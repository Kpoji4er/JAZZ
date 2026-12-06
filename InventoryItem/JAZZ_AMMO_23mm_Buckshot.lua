UndefineClass('JAZZ_AMMO_23mm_Buckshot')
DefineClass.JAZZ_AMMO_23mm_Buckshot = {
	__parents = { "Ammo" },
	__generated_by_class = "ModItemInventoryItemCompositeDef",


	comment = "Картечь - 9 частиц",
	object_class = "Ammo",
	Icon = "Mod/e6L4ECj/Ammopics/12gBUCKSHOT.png",
	DisplayName = T(890000000047115,"23 мм, картечь"),
	DisplayNamePlural = T(890000000047115,"23 мм, картечь"),
	colorStyle = "AmmoArmyColor",
	Description = T(890000000047116,"Боеприпас КС-23. Несовместим с 12-м калибром."),
	AdditionalHint = "",
	Cost = 900,
	CanAppearInShop = true,
	Tier = 3,
	MaxStock = 8,
	RestockWeight = 35,
	ShopStackSize = 25,
	MaxStacks = 20,
	Caliber = "JAZZ_Caliber_23mm",
	Modifications = {
		PlaceObj('CaliberModification', {
			mod_mul = 9000,
			target_prop = "BuckshotProjectiles",
		}),
		PlaceObj('CaliberModification', {
			mod_mul = 4000,
			target_prop = "Damage",
		}),
		PlaceObj('CaliberModification', {
			target_prop = "PenetrationClass",
		}),
		PlaceObj('CaliberModification', {
			mod_add = 2,
			target_prop = "PenetrationBonus",
		}),
		PlaceObj('CaliberModification', {
			mod_mul = 1120,
			target_prop = "Grouping",
		}),
		PlaceObj('CaliberModification', {
			mod_add = 6,
			target_prop = "CritChance",
		}),
	},
}
