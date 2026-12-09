extends Node

signal achievement_unlocked(achievement_id: String)

const ACHIEVEMENTS_PATH := "res://data/achievements/achievements.json"
const TOAST_SCENE := preload("res://scenes/ui/achievements/achievement_toast.tscn")
const TITLE_MAX_LENGTH := 32
const DESCRIPTION_MAX_LENGTH := 52
# Durante os testes, cada nova execução pode desbloquear as conquistas novamente.
# Mude para false quando o progresso precisar persistir entre execuções do jogo.
const RESET_ACHIEVEMENTS_ON_START := true

var definitions: Dictionary = {}
var unlocked: Array[String] = []
var pending: Array[String] = []
var showing := false
var toast


func _ready() -> void:
	_load_definitions()
	if RESET_ACHIEVEMENTS_ON_START:
		SaveManager.clear_achievements()
	unlocked.assign(SaveManager.load_achievements())

	toast = TOAST_SCENE.instantiate()
	add_child(toast)
	toast.notification_finished.connect(_on_notification_finished)


func unlock(achievement_id: String) -> void:
	if achievement_id == "" or achievement_id in unlocked:
		return

	if not definitions.has(achievement_id):
		push_warning("Conquista não cadastrada: %s" % achievement_id)
		return

	unlocked.append(achievement_id)
	pending.append(achievement_id)
	SaveManager.save_achievements(unlocked)
	achievement_unlocked.emit(achievement_id)
	_show_next()


func is_unlocked(achievement_id: String) -> bool:
	return achievement_id in unlocked


func _show_next() -> void:
	if showing or pending.is_empty() or toast == null:
		return

	showing = true
	var achievement_id: String = str(pending.pop_front())
	toast.show_achievement(definitions[achievement_id])


func _on_notification_finished() -> void:
	showing = false
	_show_next()


func _load_definitions() -> void:
	var file := FileAccess.open(ACHIEVEMENTS_PATH, FileAccess.READ)
	if file == null:
		push_error("Não foi possível abrir o cadastro de conquistas.")
		return

	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("JSON de conquistas inválido.")
		return

	definitions = parsed.get("achievements", {})
	for achievement_id in definitions:
		_validate_definition(str(achievement_id), definitions[achievement_id])


func _validate_definition(achievement_id: String, definition: Dictionary) -> void:
	for key in ["title", "title_en", "title_es"]:
		if str(definition.get(key, "")).length() > TITLE_MAX_LENGTH:
			push_warning("Título longo demais em %s (%s). Limite: %d." % [achievement_id, key, TITLE_MAX_LENGTH])

	for key in ["description", "description_en", "description_es"]:
		if str(definition.get(key, "")).length() > DESCRIPTION_MAX_LENGTH:
			push_warning("Descrição longa demais em %s (%s). Limite: %d." % [achievement_id, key, DESCRIPTION_MAX_LENGTH])

	var accent_color := str(definition.get("accent_color", "#53BBD8"))
	if not Color.html_is_valid(accent_color):
		push_warning("Cor lateral inválida em %s: %s" % [achievement_id, accent_color])
