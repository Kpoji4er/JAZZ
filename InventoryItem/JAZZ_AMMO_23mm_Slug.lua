UndefineClass('JAZZ_AMMO_23mm_Slug')
DefineClass.JAZZ_AMMO_23mm_Slug = {
	__parents = { "Ammo" },
	__generated_by_class = "ModItemInventoryItemCompositeDef",


	comment = "Пуля - 1 шт",
	object_class = "Ammo",
	Icon = "Mod/e6L4ECj/Ammopics/12gSLUG.png",
	DisplayName = T(890000000047117,"23 мм, пуля"),
	DisplayNamePlural = T(890000000047117,"23 мм, пуля"),
	colorStyle = "AmmoMatchColor",
	Description = T(890000000047118,"Боеприпас КС-23. Несовместим с 12-м калибром."),
	AdditionalHint = "",
	Cost = 900,
	CanAppearInShop = true,
	Tier = 3,
	MaxStock = 5,
	RestockWeight = 35,
	ShopStackSize = 25,
	MaxStacks = 20,
	Caliber = "JAZZ_Caliber_23mm",
	Modifications = {
		PlaceObj('CaliberModification', {
			mod_mul = 500,
			target_prop = "OverwatchAngle",
		}),
		PlaceObj('CaliberModification', {
			mod_add = 15,
			target_prop = "WeaponRange",
		}),
		PlaceObj('CaliberModification', {
			mod_add = 40,
			target_prop = "Damage",
		}),
		PlaceObj('CaliberModification', {
			mod_mul = 500,
			target_prop = "ObjDamageMod",
		}),
		PlaceObj('CaliberModification', {
			mod_mul = 2000,
			target_prop = "Grouping",
		}),
		PlaceObj('CaliberModification', {
			mod_add = 8,
			target_prop = "BulletDropRange",
		}),
		PlaceObj('CaliberModification', {
			target_prop = "PenetrationClass",
		}),
		PlaceObj('CaliberModification', {
			mod_add = 5,
			target_prop = "PenetrationBonus",
		}),
		PlaceObj('CaliberModification', {
			mod_mul = 950,
			target_prop = "Grouping",
		}),
		PlaceObj('CaliberModification', {
			mod_add = 25,
			target_prop = "CritChance",
		}),
		PlaceObj('CaliberModification', {
			mod_add = 120,
			target_prop = "BaseJamChance",
		}),
	},
	ammo_type_icon = "UI/Icons/Items/ta_match.png",
}
