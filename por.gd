extends Node3D

@onready var portal := $MeshInstance3D
@onready var shark := $blockbench_export2
@onready var anim := $blockbench_export/AnimationPlayer
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	anim.play("animation")
	anim.stop()
	play_anim()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func play_anim():
	var mat: Material = portal.get_active_material(0)
	var rw := create_tween()
	rw.tween_property(mat, "shader_parameter/buka", 1, 1)
	await rw.finished
	shark.show()
	anim.play("animation")
