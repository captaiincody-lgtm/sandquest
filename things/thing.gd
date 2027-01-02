class_name Thing extends Node3D
## Anything you can walk up to and press F on.
var reach := 2.3
var ready_to_use := true
var key := ""             ## what the party calls it, for things you gather. Empty for the rest
var rich := false         ## the Superior kind, worth several ordinary ones
var back_at := 0.0        ## Game.time when it will be there again
var dot := Color.WHITE     ## minimap color
var dot_size := 1
var dot_range := 999.0     ## only shown on the minimap when this close
func label() -> String: return "Use"
func interact() -> void: pass
func nudge() -> void: pass   ## called on each strike of a tool
func finish() -> void: pass  ## called when gathering completes
func reward() -> void: pass  ## your share of what was there
func use_up(_sec: float, _from: Vector3, _better := false) -> void: pass ## it's gone for this long. `from` is where whoever took it stood
func label_height() -> float: return 2.6
