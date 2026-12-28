class_name KormosGuardYeni
extends KormosGuard
## Yeni baltalının savunması (DENEME): KormosGuard'ın kuralı; tek farkı, aynı anda en çok bir baltalı savunur.


func _wants_stance() -> bool:
	return not _other_defends() and super()


func braces(hit: HitData, free: bool) -> bool:
	return not _other_defends() and super(hit, free)


## Duruşta ya da sekmenin karşılık baltasını indiriyor
func defends() -> bool:
	return in_stance() or is_countering and _kormos.state >= Kormos.State.RAISE and _kormos.state <= Kormos.State.STRIKE


func _other_defends() -> bool:
	for other: Kormos in _kormos.get_tree().get_nodes_in_group(Kormos.GROUP):
		var theirs := other.guard as KormosGuardYeni
		if other != _kormos and not other.dead and theirs and theirs.defends():
			return true
	return false
