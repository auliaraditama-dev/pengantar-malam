extends RefCounted

const WAREHOUSE_SCRIPT: Script = preload("res://scripts/systems/GreyboxWarehouseBuilder.gd")
const RATNA_SCRIPT: Script = preload("res://scripts/systems/GreyboxRatnaBuilder.gd")
const VILLAGE_SCRIPT: Script = preload("res://scripts/systems/GreyboxVillageBuilder.gd")
const OLD_HOUSE_SCRIPT: Script = preload("res://scripts/systems/GreyboxOldHouseBuilder.gd")


static func create_for_act(act_id: int) -> GreyboxLevelBuilder:
	var builder_script: Script
	match act_id:
		1:
			builder_script = WAREHOUSE_SCRIPT
		2:
			builder_script = RATNA_SCRIPT
		3:
			builder_script = VILLAGE_SCRIPT
		_:
			builder_script = OLD_HOUSE_SCRIPT
	return builder_script.new() as GreyboxLevelBuilder
