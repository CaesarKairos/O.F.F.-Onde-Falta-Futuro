extends Area2D

@onready var icon = $InteractionIcon
@onready var animated_sprite = get_node_or_null("AnimatedSprite2D")

var player_near = false

@export var message := "Não posso sair sem ela; é como se fosse o meu [slow]terceiro olho.[/slow] Mas...[pause=400] onde está o *cartão de memória*?"
@export var message_en := "I can't leave without it; it's like my [slow]third eye.[/slow] But...[pause=400] where's the *memory card*?"
@export var message_es := "No puedo salir sin ella; es como si fuera mi [slow]tercer ojo.[/slow] Pero...[pause=400] ¿dónde está la *tarjeta de memoria*?"

# Trava opcional: se preenchida, o item só pode ser interagido quando essa
# flag estiver setada no GameState. Vazio = comportamento original (sempre ativo).
@export var required_flag := ""

func _ready():

	# Se a câmera já foi coletada, ela não deve aparecer novamente.
	if GameState.has_item("camera"):
		queue_free()
		return

	icon.visible = false
	var parent = icon.get_parent()
	var parent_scale = Vector2.ONE
	if parent:
		parent_scale = parent.global_scale
	if parent_scale == Vector2.ZERO:
		parent_scale = Vector2.ONE
	icon.scale = Vector2.ONE * GameConstants.INTERACTION_ICON_SCALE / parent_scale

	if animated_sprite:
		animated_sprite.play()


func _process(_delta):

	# Se uma flag é exigida e ainda não foi setada, o item fica travado:
	# não interage e o ícone permanece escondido.
	if required_flag != "" and not GameState.has_flag(required_flag):
		icon.visible = false
		return

	if player_near and Input.is_action_just_pressed("interact"):
		GameState.add_item("camera")

		var ui = get_tree().get_first_node_in_group("message_ui")

		if ui:
			if not GameState.has_flag("received_paulo_call"):
				ui.show_message(
					"Minha *câmera*. Melhor levar comigo; nunca sei quando pode aparecer uma boa história.",
					"My *camera*. Better take it with me; I never know when a good story might come up.",
					"Mi *cámara*. Mejor llevarla conmigo; nunca sé cuándo puede aparecer una buena historia."
				)
			elif GameState.has_item("cartao_memoria"):
				if GameState.has_flag("talked_to_cecilia_kitchen"):
					ui.show_message(
						"A *câmera* e o *cartão de memória* estão comigo. [pop]Agora sim[/pop] posso sair.",
						"I have the *camera* and the *memory card*. [pop]Now[/pop] I can leave.",
						"Tengo la *cámara* y la *tarjeta de memoria*. [pop]Ahora sí[/pop] puedo salir."
					)
				else:
					ui.show_message(
						"Já estou com a *câmera* e o *cartão*. Só preciso terminar de falar com a *Cecília*.",
						"I have the *camera* and the *card*. I just need to finish talking to *Cecilia*.",
						"Ya tengo la *cámara* y la *tarjeta*. Solo necesito terminar de hablar con *Cecilia*."
					)
			else:
				ui.show_message(message, message_en, message_es)

		queue_free()


func _on_body_entered(body):

	if body.name == "Player":

		player_near = true

		# Só mostra o ícone se não houver trava de flag pendente.
		if required_flag == "" or GameState.has_flag(required_flag):
			icon.visible = true


func _on_body_exited(body):

	if body.name == "Player":

		player_near = false
		icon.visible = false
