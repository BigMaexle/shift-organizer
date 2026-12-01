extends Node

## Central balance values. Adjust these to tune the game's difficulty.
const BASE_SICK_CHANCE: float = 0.1
const BASE_DEMAND_BLOCK_REVENUE: int = 25
const BASE_DAILY_STAFF_SALARY: int = 25
const BASE_HOURLY_WAGE: int = 10
const RENT_COST: Array[int] = [100,150,200,250,400,500,600]
const STAFF_HIRING_COSTS: Array[int] = [20, 30, 50, 100, 120,150,180,200]
const STAFF_FIRING_MORALE_PENALTY: int = 20
const OFF_REQUEST_DENIAL_MORALE_PENALTY: int = 20
const OFF_REQUEST_APPROVE_MORALE_BONUS: int = 5
const PAY_INCREASE_REQUEST_CHANCE: float = 0.05
const PAY_INCREASE_REQUEST_MIN_DAYS: int = 6
const PAY_INCREASE_REQUEST_COOLDOWN_DAYS: int = 5
const PAY_INCREASE_HOURLY_WAGE: int = 2
const PAY_INCREASE_BASE_SALARY: int = 5
const PAY_INCREASE_APPROVAL_MORALE: int = 10
const PAY_INCREASE_DENIAL_MORALE: int = 30
const HOUR_SPEED: float = 0.25
