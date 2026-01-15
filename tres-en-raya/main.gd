extends Node

@export var circulo_scene: PackedScene
@export var cruz_scene: PackedScene

var player : int 
var movimientos : int
var ganador : int
var temp_marcador
var player_panel_pos : Vector2i
var datos_cuadricula: Array
var posicion_cuadricula : Vector2i
var tamaño_tablero: int
var tamaño_celda: int
var fila_sum : int
var column_sum : int
var diagonal1_sum : int
var diagonal2_sum : int


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tamaño_tablero = $Tablero.texture.get_width()
	#Dividimos el tablero entre 3 para obtener el tamaño de cada celda
	tamaño_celda = tamaño_tablero / 3
	#obtener coordenadas panel lateral siguiente jugador:
	player_panel_pos = $PlayerPanel.get_position()
	nueva_partida()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			#Comprobacion si el raton esta sobre el tablero
			if event.position.x < tamaño_tablero:
				#Conversion posicion del raton en localizacion cuadricula
				posicion_cuadricula = Vector2i(event.position / tamaño_celda)
				if datos_cuadricula[posicion_cuadricula.y][posicion_cuadricula.x] == 0:
					movimientos += 1
					datos_cuadricula[posicion_cuadricula.y][posicion_cuadricula.x] = player
					#posicion marcada por el jugador
					crear_marcador(player,posicion_cuadricula * tamaño_celda + Vector2i(tamaño_celda/2 , tamaño_celda/2))
					if comprobar_ganador() != 0 :
						get_tree().paused = true
						$MenuJuegoTerminado.show()
						if ganador == 1:
							$MenuJuegoTerminado.get_node("ResultadoLabel").text = "Jugador 1 Gana!"
						elif ganador == -1:
							$MenuJuegoTerminado.get_node("ResultadoLabel").text = "Jugador 2 Gana!"
					#Comprobacion de partida terminada en empate:
					elif movimientos == 9:
						get_tree().paused = true
						$MenuJuegoTerminado.show()
						$MenuJuegoTerminado.get_node("ResultadoLabel").text = "Empate!"
					player *= -1
					#Actualizar panel de jugador
					temp_marcador.queue_free()
					crear_marcador(player,player_panel_pos + Vector2i(tamaño_celda/2 , tamaño_celda/2), true)
					print(datos_cuadricula)

func nueva_partida():
	player = 1
	movimientos = 0
	ganador = 0
	datos_cuadricula = [
		[0, 0, 0],
		[0, 0, 0],
		[0, 0, 0]
		]
	fila_sum = 0
	column_sum = 0
	diagonal1_sum = 0
	diagonal2_sum = 0
	#Limpiamos marcadores existentes:
	get_tree().call_group("cruces","queue_free")
	get_tree().call_group("circulos","queue_free")
	#Crear marcador para mostrar turno de primer jugador:
	crear_marcador(player, player_panel_pos + Vector2i(tamaño_celda/2, tamaño_celda/2), true)
	$MenuJuegoTerminado.hide()
	get_tree().paused = false

func crear_marcador(player, position, temp=false):
	#Crear nodo marcador y añadir como nodo hijo
	if player == 1:
		var circulo = circulo_scene.instantiate()
		circulo.position = position
		add_child(circulo)
		if temp: temp_marcador = circulo
	else:
		var cruz = cruz_scene.instantiate()
		cruz.position = position
		add_child(cruz)
		if temp: temp_marcador = cruz

func comprobar_ganador():
	#Suma los marcadores en cada fila, columna y diagonal
	for i in len(datos_cuadricula):
		fila_sum = datos_cuadricula[i][0] + datos_cuadricula[i][1] + datos_cuadricula[i][2]
		column_sum = datos_cuadricula[0][i] + datos_cuadricula[1][i] + datos_cuadricula[2][i]
		diagonal1_sum = datos_cuadricula[0][0] + datos_cuadricula[1][1] + datos_cuadricula[2][2]
		diagonal2_sum = datos_cuadricula[0][2] + datos_cuadricula[1][1] + datos_cuadricula[2][0]
	
		#Verifica si alguno de los jugadores tiene todas las fichas en una línea
		if fila_sum == 3 or column_sum == 3 or diagonal1_sum == 3 or diagonal2_sum ==3:
			ganador = 1
		elif fila_sum == -3 or column_sum == -3 or diagonal1_sum == -3 or diagonal2_sum == -3:
			ganador = -1
	return ganador


func _on_menu_juego_terminado_restart() -> void:
	nueva_partida()
