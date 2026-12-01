extends Node
## Measures startup time per stage. Prints a report to console.

var _marks: Array[Dictionary] = []
var _start_usec: int = 0
var _enabled: bool = true


func _ready() -> void:
	_start_usec = Time.get_ticks_usec()
	mark("engine_ready")


func mark(stage: String) -> void:
	if not _enabled:
		return
	var now: int = Time.get_ticks_usec()
	var elapsed_ms: float = float(now - _start_usec) / 1000.0
	_marks.append({"stage": stage, "ms": elapsed_ms, "delta": 0.0})
	if _marks.size() > 1:
		_marks[-1]["delta"] = elapsed_ms - _marks[-2]["ms"]
	print("[StartupProfiler] %-40s %8.2f ms (delta %8.2f ms)" % [stage, elapsed_ms, _marks[-1]["delta"]])


func report() -> void:
	if not _enabled:
		return
	print("=== StartupProfiler Report ===")
	for m in _marks:
		print("  %-40s %8.2f ms (delta %8.2f ms)" % [m["stage"], m["ms"], m["delta"]])
	print("Total: %.2f ms" % _marks.back()["ms"])