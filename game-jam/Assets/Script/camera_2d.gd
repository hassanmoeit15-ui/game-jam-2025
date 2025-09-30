extends Camera2D

@onready var flash_rect: ColorRect = $CanvasLayer/ColorRect

# ============================
# 1) دوران 360 درجة
func spin(speed: float = 0.5):
	var tween = create_tween()
	tween.tween_property(self, "rotation_degrees", 360.0, speed).from(0.0)
	tween.finished.connect(func():
		rotation_degrees = 0 # يرجع للوضع الطبيعي
	)

# ============================
# 2) اهتزاز / تأرجح
func shake(amount: float = 10.0, time: float = 0.3):
	var tween = create_tween()
	tween.tween_property(self, "offset", Vector2(amount, 0), time/2).as_relative()
	tween.tween_property(self, "offset", Vector2(-amount, 0), time).as_relative()
	tween.tween_property(self, "offset", Vector2.ZERO, time/2).as_relative()

# ============================
# 3) فلاش مفاجئ
func flash(color: Color = Color.WHITE, duration: float = 0.2):
	flash_rect.color = color
	flash_rect.modulate.a = 1.0
	var tween = create_tween()
	tween.tween_property(flash_rect, "modulate:a", 0.0, duration)
