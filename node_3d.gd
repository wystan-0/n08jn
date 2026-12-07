extends Node3D

@onready var shark := $blockbench_export
@onready var nark := $CanvasLayer/ColorRect

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$blockbench_export/AnimationPlayer.play("swim ")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _physics_process(delta: float) -> void:
	await get_tree().create_timer(3).timeout
	nark.modulate.a = 0
	var tw := create_tween()
	tw.tween_property(shark, "position:z", -15, 10)
	await tw.finished
	nark.modulate.a = 255
	return
