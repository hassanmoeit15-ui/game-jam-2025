extends Node2D

var flash_layer: CanvasLayer
var flash_rect: ColorRect
var zoom_target: Node2D

var _orig_rot: float

func _ready() -> void:
	# نخلي zoom_target هو نفس النود ده لو مش متحدد
	if not zoom_target:
		zoom_target = self
	
	_orig_rot = rotation_degrees
	
	# CanvasLayer + ColorRect للفلاش
	flash_layer = CanvasLayer.new()
	add_child(flash_layer)
	
	flash_rect = ColorRect.new()
	flash_layer.add_child(flash_rect)
	
	flash_rect.anchor_left = 0.0
	flash_rect.anchor_top = 0.0
	flash_rect.anchor_right = 1.0
	flash_rect.anchor_bottom = 1.0
	flash_rect.visible = false
	flash_rect.color = Color.WHITE

# ===== زوم يقرب وبعدين يرجع =====
func zoom_effect(scale_amount: float = 1.5, duration: float = 0.6) -> void:
	var t = create_tween()
	t.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(zoom_target, "scale", Vector2(scale_amount, scale_amount), duration * 0.5).from(Vector2.ONE)
	t.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(zoom_target, "scale", Vector2.ONE, duration * 0.5)

# ===== دوران 360 =====
func spin(speed: float = 1.0) -> void:
	var tween = create_tween()
	tween.tween_property(self, "rotation_degrees", rotation_degrees + 360.0, speed)
	tween.finished.connect(func(): rotation_degrees = _orig_rot)

# ===== فلاش الشاشة =====
func flash(color: Color = Color.WHITE, duration: float = 0.5) -> void:
	flash_rect.color = Color(color.r, color.g, color.b, 1.0)
	flash_rect.visible = true
	
	var tween = create_tween()
	tween.tween_property(flash_rect, "color", Color(color.r, color.g, color.b, 0.0), duration)
	tween.finished.connect(func(): flash_rect.visible = false)

# ===== التأثير الكامل بالترتيب =====
func quake_effect():
	zoom_effect(1.5, 0.8)   # 1. الزوم
	spin(1.0)               # 2. الدوران
	flash(Color.WHITE, 0.5)   # 3. الفلاش
