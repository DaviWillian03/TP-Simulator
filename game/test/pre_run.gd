extends GutHookScript
## Antes do primeiro teste, compila todos os scripts do jogo (src/).
##
## Por quê: com `-d` o Godot avisa coisas como "variável sombreia um nome da classe base" ao compilar um script, e o GUT
## conta esses avisos como erro inesperado do teste que estiver rodando naquela hora. Então um teste falhava ou passava
## dependendo de qual teste carregou o script primeiro. Compilando tudo aqui, os avisos aparecem no log antes dos testes.
## Isso não esconde erro real: push_error e asserções continuam reprovando.


func run() -> void:
	_load_dir("res://src")


func _load_dir(path: String) -> void:
	var d := DirAccess.open(path)
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".gd"):
			load(path + "/" + f)
	for sub in d.get_directories():
		_load_dir(path + "/" + sub)
