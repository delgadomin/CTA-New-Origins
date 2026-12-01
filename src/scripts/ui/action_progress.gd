class_name ActionProgress
extends Control
## Shows a progress bar for timed actions with cancellation.

var _bar: ProgressBar
var _label: Label

var _timer: float = 0.0
var _duration: float = 1.0
var _active: bool = false
var _on_complete: Callable = Callable()
var _on_cancel: Callable = Callable()


func _ready() -> void:
	_bar = ProgressBar.new()
	_bar.max_value = 100.0
	_bar.custom_minimum_size = Vector2(200, 20)
	add_child(_bar)
	_label = Label.new()
	add_child(_label)
	visible = false


func start(duration: float, label_text: String, on_complete: Callable, on_cancel: Callable = Callable()) -> void:
	_duration = maxf(0.01, duration)
	_timer = 0.0
	_active = true
	visible = true
	_label.text = label_text
	_on_complete = on_complete
	_on_cancel = on_cancel
	_bar.value = 0.0


func cancel() -> void:
	if not _active:
		return
	_active = false
	visible = false
	if _on_cancel.is_valid():
		_on_cancel.call()


func _process(delta: float) -> void:
	if not _active:
		return
	_timer += delta
	var progress: float = clampf(_timer / _duration, 0.0, 1.0)
	_bar.value = progress * 100.0
	if _timer >= _duration:
		_active = false
		visible = false
		if _on_complete.is_valid():
			_on_complete.call()