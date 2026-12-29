class_name ToKnowRouteLayout
extends RefCounted

const BAY_WIDTH: float = 900.0
const LOWER_Y: float = 520.0
const MIDDLE_Y: float = 180.0
const UPPER_Y: float = -160.0

static func tier_anchor_x(tier: int, pattern: int) -> float:
	var lower_positions: Array[float] = [0.0, 300.0, 80.0, 520.0, 160.0, 430.0]
	var middle_positions: Array[float] = [340.0, 40.0, 410.0, 200.0, 570.0, 260.0]
	var upper_positions: Array[float] = [630.0, 610.0, 100.0, 680.0, 360.0, 30.0]
	match tier:
		0:
			return lower_positions[pattern % 6]
		1:
			return middle_positions[pattern % 6]
		_:
			return upper_positions[pattern % 6]

static func tier_surface_y(tier: int, pattern: int) -> float:
	var lower_offsets: Array[float] = [0.0, 80.0, 0.0, 120.0, 55.0, 0.0]
	var middle_offsets: Array[float] = [0.0, 55.0, 120.0, 0.0, 95.0, 35.0]
	var upper_offsets: Array[float] = [0.0, 55.0, 0.0, 75.0, 30.0, 100.0]
	match tier:
		0:
			return LOWER_Y - lower_offsets[pattern % 6]
		1:
			return MIDDLE_Y - middle_offsets[pattern % 6]
		_:
			return UPPER_Y + upper_offsets[pattern % 6]
