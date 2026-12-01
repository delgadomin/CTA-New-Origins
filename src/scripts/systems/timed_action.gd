class_name TimedAction
extends RefCounted
## Helper for timed actions with cancellation and progress callback.

var duration: float = 1.0
var progress: float = 0.0
var active: bool = false
var cancelled: bool = false

var _on_complete: Callable = Callable()
var _on_cancel: Callable = Callable()
var _on_progress: Callable = Callable()


func start(dur: float, on_complete: Callable, on_cancel: Callable = Callable(), on_progress: Callable = Callable()) -> void:
	duration = maxf(0.01, dur)
	progress = 0.0
	active = true
	cancelled = false
	_on_complete = on_complete
	_on_cancel = on_cancel
	_on_progress = on_progress


func tick(delta: float) -> bool:
	if not active:
		return false
	progress += delta
	if _on_progress.is_valid():
		_on_progress.call(clampf(progress / duration, 0.0, 1.0))
	if progress >= duration:
		active = false
		if _on_complete.is_valid():
			_on_complete.call()
		return true
	return false


func cancel() -> void:
	if not active:
		return
	active = false
	cancelled = true
	if _on_cancel.is_valid():
		_on_cancel.call()


func get_progress() -> float:
	return clampf(progress / duration, 0.0, 1.0) if duration > 0.0 else 0.0