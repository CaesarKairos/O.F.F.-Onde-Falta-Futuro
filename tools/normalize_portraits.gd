extends SceneTree

const CANVAS_SIZE := Vector2i(1024, 1024)
const CONTENT_BASELINE := 820
const PORTRAIT_DIRECTORIES := [
	"res://assets/art/characters/portraits/bruno",
	"res://assets/art/characters/portraits/cecilia",
	"res://assets/art/characters/portraits/lyanna",
	"res://assets/art/characters/portraits/unknown",
]


func _init() -> void:
	for directory_path in PORTRAIT_DIRECTORIES:
		_normalize_directory(directory_path)
	quit()


func _normalize_directory(directory_path: String) -> void:
	var directory := DirAccess.open(directory_path)
	if directory == null:
		push_error("Diretório de retratos não encontrado: %s" % directory_path)
		return

	for filename in directory.get_files():
		if filename.get_extension().to_lower() != "png":
			continue
		var path := directory_path.path_join(filename)
		var source := Image.load_from_file(path)
		var content_rect := source.get_used_rect()
		if content_rect.size.x > CANVAS_SIZE.x or content_rect.size.y > CANVAS_SIZE.y:
			push_error("Retrato maior que a tela padrão: %s" % path)
			continue

		var destination := Image.create_empty(
			CANVAS_SIZE.x,
			CANVAS_SIZE.y,
			false,
			Image.FORMAT_RGBA8
		)
		destination.fill(Color.TRANSPARENT)
		var content_position := Vector2i(
			(CANVAS_SIZE.x - content_rect.size.x) / 2,
			CONTENT_BASELINE - content_rect.size.y
		)
		destination.blit_rect(source, content_rect, content_position)
		var error := destination.save_png(path)
		if error != OK:
			push_error("Falha ao salvar retrato normalizado: %s" % path)
		else:
			print("Normalizado: %s -> conteúdo em %s" % [path, Rect2i(content_position, content_rect.size)])
