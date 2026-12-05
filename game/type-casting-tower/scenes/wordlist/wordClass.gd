extends Node

const STARTING_MAX_LENGTH := 4
const MAX_WORD_LENGTH := 12

var _words: Array[String] = []
var _word_counts_by_max_length: Array[int] = [0]

func _ready() -> void:
	var file = FileAccess.open("res://scenes/wordlist/words_alpha.txt", FileAccess.READ)
	if file == null:
		push_error("Failed to open word file: %s" % FileAccess.get_open_error())
		return

	var words_by_length: Array[Array] = []
	for length in range(MAX_WORD_LENGTH + 1):
		words_by_length.append([])

	while not file.eof_reached():
		var word = file.get_line().strip_edges()
		var length := word.length()
		if length > 0 and length <= MAX_WORD_LENGTH:
			words_by_length[length].append(word)

	# Group shorter words first so each cap can sample from a single prefix.
	for length in range(1, MAX_WORD_LENGTH + 1):
		_words.append_array(words_by_length[length])
		_word_counts_by_max_length.append(_words.size())

func pick_word(max_length: int) -> String:
	var capped_length := clampi(max_length, 1, MAX_WORD_LENGTH)
	var eligible_count := _word_counts_by_max_length[capped_length] if not _words.is_empty() else 0
	if eligible_count == 0:
		return "a"
	return _words[randi_range(0, eligible_count - 1)]
