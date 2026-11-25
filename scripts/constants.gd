extends Node

## Central balance values. Adjust these to tune the game's difficulty.
const BASE_SICK_CHANCE: float = 0.1
const BASE_DEMAND_BLOCK_REVENUE: int = 20
const BASE_DAILY_STAFF_SALARY: int = 20
const BASE_HOURLY_WAGE: int = 5
const RENT_COST: int = 100
const STAFF_HIRING_COSTS: Array[int] = [20, 30, 50, 100, 120]
const STAFF_FIRING_MORALE_PENALTY: int = 90
const OFF_REQUEST_DENIAL_MORALE_PENALTY: int = 20
const HOUR_SPEED: float = 0.08
