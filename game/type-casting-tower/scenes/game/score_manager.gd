extends Node

const HighScoreSave = preload("res://scenes/game/high_score_save.gd")
const SCORE_FILE := "user://high_scores.tres"
const MAX_SCORES := 10


func saveScore(best_score: int) -> Error:
	var data := _load_save()
	if data == null:
		return ERR_FILE_CORRUPT

	data.last_session_id += 1
	data.top_scores.append({"session_id": data.last_session_id, "score": best_score})
	data.top_scores.sort_custom(func(a, b): return a["score"] > b["score"])
	if data.top_scores.size() > MAX_SCORES:
		data.top_scores.resize(MAX_SCORES)

	return ResourceSaver.save(data, SCORE_FILE)


func loadScores() -> Array:
	var data := _load_save()
	if data == null:
		return []
	return data.top_scores


func _load_save() -> HighScoreSave:
	if not FileAccess.file_exists(SCORE_FILE):
		return HighScoreSave.new()
	return ResourceLoader.load(SCORE_FILE, "", ResourceLoader.CACHE_MODE_IGNORE) as HighScoreSave
