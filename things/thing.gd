class_name Thing extends Node3D
## Anything you can walk up to and press F on.
var reach := 2.3
var ready_to_use := true
var dot := Color.WHITE     ## minimap color
var dot_size := 1
var dot_range := 999.0     ## only shown on the minimap when this close
func label() -> String: return "Use"
func interact() -> void: pass
func nudge() -> void: pass   ## called on each strike of a tool
func finish() -> void: pass  ## called when gathering completes
func label_height() -> float: return 2.6
