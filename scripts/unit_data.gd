class_name UnitData
extends Resource
## Static definition of a unit type. Add a new unit by creating a new .tres
## in res://data/units/ and adding it to GameState.UNIT_PATHS.

@export var id: StringName
@export var display_name: String
@export var letter: String = "?"
@export var color: Color = Color.WHITE
@export var max_hp: int = 100
@export var attack: int = 10
## Attack range in arena tiles (1 = melee).
@export var attack_range: int = 1
## Relative odds of this unit appearing on a reel cell.
@export var weight: float = 1.0
