UndefineClass('JAZZ_AMMO_127x55_STs130')
DefineClass.JAZZ_AMMO_127x55_STs130 = {
	__parents = { "Ammo" },
	__generated_by_class = "ModItemInventoryItemCompositeDef",


	MaxStacks = 30,
	object_class = "Ammo",
	Icon = "UI/Icons/Items/50bmg_basic",
	DisplayName = T(890000000043106,"12,7×55 мм, СЦ-130"),
	DisplayNamePlural = T(890000000043106,"12,7×55 мм, СЦ-130"),
	colorStyle = "AmmoBasicColor",
	Description = T(890000000043107,"Дозвуковой патрон для винтовки ВКС «Выхлоп». Несовместим с оружием под .50 BMG."),
	Cost = 3000,
	CanAppearInShop = false,
	Tier = 5,
	MaxStock = 2,
	RestockWeight = 0,
	CategoryPair = "50BMG",
	ShopStackSize = 5,
	Caliber = "JAZZ_Caliber_127x55",
	Modifications = {
		PlaceObj('CaliberModification', {
			mod_mul = 2000,
			target_prop = "PenetrationClass",
		}),
		PlaceObj('CaliberModification', {
			mod_add = 0,
			target_prop = "PenetrationBonus",
		}),
	},
}
