extends Node3D

@onready var portal := $portal
@onready var shark := $blockbench_export
@onready var anim := $blockbench_export/AnimationPlayer
@onready var pink := $CanvasLayer/ColorRect
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	portal.hide()
	shark.hide()
	q()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func q():
	var portalmat: Material = portal.get_active_material(0)
	await get_tree().create_timer(1).timeout
	pink.modulate.a = 0
	await get_tree().create_timer(2).timeout
	portal.show()
	var tw := create_tween()
	tw.tween_property(portalmat, "shader_parameter/buka", 1, 1)
	await 	get_tree().create_timer(1).timeout
	var p := create_tween()
	shark.show()
	anim.play("swim ")
	p.tween_property(shark, "position:z", -20, 5)
	await p.finished
	var tp := create_tween()
	tp.tween_property(portalmat, "shader_parameter/buka", 0, 0.5)
	await tp.finished
	portal.hide()
	await get_tree().create_timer(2).timeout
	pink.modulate.a = 255
