extends Control

func showPanel():
	get_tree().paused = true
	var pos2 = (size - $Panel.size) / 2.0

	var tween = create_tween()
	tween.tween_property($Panel, "position", pos2, 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_OUT)
	tween.tween_property($ColorRect, "color:a", 0.5, 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_OUT)

func hidePanel():
	var pos2 = Vector2(488, -496)

	var tween = create_tween()
	tween.tween_property($Panel, "position", pos2, 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_OUT)
	tween.tween_property($ColorRect, "color:a", 0.0, 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_OUT)

	tween.finished.connect(func(): get_tree().paused = false)

func _input(event):
	if Input.is_action_just_pressed("ui_cancel"):
		if get_tree().paused:
			hidePanel()
		else:
			showPanel()
