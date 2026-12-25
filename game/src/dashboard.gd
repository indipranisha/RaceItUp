extends Control
var view = 0
var driver = ""
var repair=0
var return_arrow=false
var shield = 0
var boosting = false
func _draw():
	if return_arrow and not repair:
		draw_string(preload("res://assets/nunito.ttf"),Vector2(552,270),"←",0,160,84,Color.GOLD)
	if repair>120:
		var p=Vector2(640,485)
		draw_arc(p,40,0,TAU,72,Color("#112747"),12,true)
		draw_arc(p,40,-PI/2,-PI/2+TAU*(240-repair)/120.0,72,Color("#50f2c6"),8,true)
	if view==1 and driver:
		draw_string(preload("res://assets/russo.ttf"),Vector2(125,23),driver,0,302,22,Color.WHITE)
	if shield>0: draw_rect(Rect2(3,3,1274,714),Color(0.18,0.99,1.0,minf(shield/60.0,0.9)),false,9)
	if boosting: draw_rect(Rect2(1,1,1278,718),Color("#ffdb51"),false,4)
