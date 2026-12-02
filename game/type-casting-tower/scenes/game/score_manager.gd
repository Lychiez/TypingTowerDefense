extends Node

const SCORE_FILE := "user://scores.cfg"


func saveScore(best_score: int) -> Error:
	var config := ConfigFile.new()
	var error := config.load(SCORE_FILE)

	if error != OK and error != ERR_FILE_NOT_FOUND:
		return error

	var scores: Array = config.get_value("highscores", "top_scores", [])

	scores.append(best_score)
	scores.sort()
	scores.reverse()

	if scores.size() > 10:
		scores.resize(10)

	config.set_value("highscores", "top_scores", scores)
	return config.save(SCORE_FILE)


func loadScores() -> Array:
	var config := ConfigFile.new()
	if config.load(SCORE_FILE) != OK:
		return []
	return config.get_value("highscores", "top_scores", [])
