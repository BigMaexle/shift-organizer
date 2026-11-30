"""Print ten procedurally generated demand days starting at a chosen day."""

import math
import random


HOUR_COUNT = 12
MAX_DEMAND = 5
CURVE_CENTER = (HOUR_COUNT - 1) / 2
CURVE_SPREAD = 3.0
DAYS_TO_SHOW = 10

HOUR_WEIGHTS = [
    math.exp(-(((hour - CURVE_CENTER) / CURVE_SPREAD) ** 2))
    for hour in range(HOUR_COUNT)
]


def pick_weighted_hour() -> int:
    """Pick one hour using the same discrete Gaussian weights as DemandService."""
    roll = random.random() * sum(HOUR_WEIGHTS)
    for hour, weight in enumerate(HOUR_WEIGHTS):
        roll -= weight
        if roll < 0:
            return hour
    return HOUR_COUNT - 1


def add_block_with_spillover(demand: list[int], start_hour: int) -> None:
    for distance in range(HOUR_COUNT):
        left_hour = start_hour - distance
        right_hour = start_hour + distance
        check_left_first = random.random() < 0.5

        for check_left in (check_left_first, not check_left_first):
            candidate_hour = left_hour if check_left else right_hour
            if 0 <= candidate_hour < HOUR_COUNT and demand[candidate_hour] < MAX_DEMAND:
                demand[candidate_hour] += 1
                return


def generate_demand(day_number: int) -> list[int]:
    demand = [0] * HOUR_COUNT
    block_count = min(max(day_number, 0), HOUR_COUNT * MAX_DEMAND)
    for _ in range(block_count):
        add_block_with_spillover(demand, pick_weighted_hour())
    return demand


def main() -> None:
    try:
        current_day = int(input("Current day: "))
    except ValueError:
        raise SystemExit("Please enter a whole number for current_day.")

    print("\nEach cell is demand for one hour (12 hourly slots, 0-5).\n")
    for day_number in range(current_day, current_day + DAYS_TO_SHOW):
        demand = generate_demand(day_number)
        cells = " ".join(f"{value:>2}" for value in demand)
        bars = "".join("█" * value if value else "·" for value in demand)
        print(f"Day {day_number:>3}: [{cells}]  total={sum(demand):>2}  {bars}")


if __name__ == "__main__":
    main()
