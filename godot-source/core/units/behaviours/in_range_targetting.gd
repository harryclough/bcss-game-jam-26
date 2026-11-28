class_name InRangeTargeting extends TargetingBehaviour

func should_retarget() -> bool:
	return unit.target == null or not unit.can_reach(unit.target)

func is_candidate(t: Targetable) -> bool:
	return super(t) and unit.can_reach(t)
