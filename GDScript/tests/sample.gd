## A demo GDScript file showcasing what the highlighter recognises.
## Open this after installing the package to see the colours in action.

@tool
@icon("res://icons/Player.svg")
class_name Player
extends CharacterBody2D

# ---- Signals -------------------------------------------------------------
signal health_changed(new_health: int)
signal died

# ---- Enums & constants ---------------------------------------------------
enum State { IDLE, RUN, JUMP, FALL }

const MAX_HEALTH := 100
const SPEED: float = 250.0
const JUMP_VELOCITY := -400.0

# ---- Exported properties (annotations) -----------------------------------
@export var display_name: String = "Hero"
@export_range(1, 10) var lives: int = 3
@export_color_no_alpha var tint: Color = Color.WHITE
@export_node_path("Sprite2D") var sprite_path: NodePath

# ---- Onready / node references -------------------------------------------
@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: AnimationPlayer = %AnimationPlayer
@onready var camera: Camera2D = $"Camera Rig/Main Camera"

# ---- Plain state ---------------------------------------------------------
var state: State = State.IDLE
var health: int = MAX_HEALTH
var _velocity := Vector2.ZERO

# ---- Inner class ---------------------------------------------------------
class Inventory:
	var items: Array[String] = []

	func add(item: String) -> void:
		items.append(item)

	func has(item: StringName) -> bool:
		return item in items

# ---- Methods -------------------------------------------------------------
func _ready() -> void:
	health_changed.connect(_on_health_changed)
	print("Hello, %s! Lives = %d" % [display_name, lives])

func _physics_process(delta: float) -> void:
	var dir := Input.get_axis(&"move_left", &"move_right")
	_velocity.x = dir * SPEED

	if not is_on_floor():
		_velocity.y += get_gravity().y * delta
	elif Input.is_action_just_pressed("jump"):
		_velocity.y = JUMP_VELOCITY

	velocity = _velocity
	move_and_slide()

func take_damage(amount: int) -> void:
	health = clamp(health - amount, 0, MAX_HEALTH)
	health_changed.emit(health)
	if health == 0:
		died.emit()

# Lambdas, match statements, hex / binary numbers
func _on_health_changed(new_health: int) -> void:
	var status := func(h):
		match h:
			0:               return "dead"
			1, 2, 3:         return "critical"
			_ when h < 50:   return "wounded"
			_:               return "ok"
	var flags := 0xFF & 0b1010_1010
	var pi_ish := 3.141_592e0
	prints("status:", status.call(new_health), "flags:", flags, "pi:", pi_ish)
