extends CanvasLayer

signal notification_finished

const TITLE_MAX_LENGTH := 32
const DESCRIPTION_MAX_LENGTH := 52
const DISPLAY_SECONDS := 4.0
const SLIDE_SECONDS := 0.35

@onready var card: PanelContainer = $Notification
@onready var icon: TextureRect = $Notification/Content/Icon
@onready var unlocked_label: Label = $Notification/Content/Text/Unlocked
@onready var title_label: Label = $Notification/Content/Text/Title
@onready var description_label: Label = $Notification/Content/Text/Description

var base_position := Vector2.ZERO
var animation_generation := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	base_position = card.position
	card.visible = false


func show_achievement(data: Dictionary) -> void:
	animation_generation += 1
	var generation := animation_generation

	title_label.text = _truncate(_localized(data, "title"), TITLE_MAX_LENGTH)
	description_label.text = _truncate(_localized(data, "description"), DESCRIPTION_MAX_LENGTH)
	unlocked_label.text = _unlocked_text()
	icon.texture = load(str(data.get("icon", "")))
	_apply_accent_color(str(data.get("accent_color", "#53BBD8")))

	card.visible = true
	card.modulate.a = 1.0
	card.position = base_position + Vector2(card.size.x + 32.0, 0.0)

	var enter_tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	enter_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	enter_tween.tween_property(card, "position", base_position, SLIDE_SECONDS)
	await enter_tween.finished

	await get_tree().create_timer(DISPLAY_SECONDS, true, false, true).timeout
	if generation != animation_generation:
		return

	var exit_tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	exit_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	exit_tween.tween_property(card, "position", base_position + Vector2(card.size.x + 32.0, 0.0), SLIDE_SECONDS)
	await exit_tween.finished

	if generation == animation_generation:
		card.visible = false
		notification_finished.emit()


func _localized(data: Dictionary, key: String) -> String:
	var language := LocalizationManager.get_language()
	if language == LocalizationManager.LANGUAGE_EN:
		return str(data.get(key + "_en", data.get(key, "")))
	if language == LocalizationManager.LANGUAGE_ES:
		return str(data.get(key + "_es", data.get(key, "")))
	return str(data.get(key, ""))


func _truncate(text: String, maximum: int) -> String:
	if text.length() <= maximum:
		return text
	return text.left(maximum - 1).strip_edges() + "…"


func _unlocked_text() -> String:
	var language := LocalizationManager.get_language()
	if language == LocalizationManager.LANGUAGE_EN:
		return "ACHIEVEMENT UNLOCKED"
	if language == LocalizationManager.LANGUAGE_ES:
		return "LOGRO DESBLOQUEADO"
	return "CONQUISTA DESBLOQUEADA"


func _apply_accent_color(color_code: String) -> void:
	var fallback := Color("#53BBD8")
	var accent := Color.from_string(color_code, fallback)
	var panel_style := card.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	panel_style.border_color = accent
	card.add_theme_stylebox_override("panel", panel_style)
	unlocked_label.add_theme_color_override("font_color", accent)
