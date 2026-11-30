"""Prototype: smooth, varied rush-hour demand while preserving the daily total."""

import math
import random


HOUR_COUNT = 12
MAX_DEMAND = 5
DAYS_TO_SHOW = 10


def gaussian(hour: int, center: float, spread: float) -> float:
    x = (hour - center) / spread
    return math.exp(-(x * x) / 2)


def make_daily_weights() -> list[float]:
    # The rush hours drift a little each day, and their relative strength varies.
    morning_center = random.uniform(3.0, 4.2)
    evening_center = random.uniform(7.3, 8.8)
    morning_spread = random.uniform(1.5, 2.2)
    evening_spread = random.uniform(1.6, 2.4)
    evening_strength = random.uniform(0.75, 1.25)

    # A small all-day baseline avoids making off-peak hours exactly zero by design.
    weights = [
        0.12
        + gaussian(hour, morning_center, morning_spread)
        + evening_strength * gaussian(hour, evening_center, evening_spread)
        for hour in range(HOUR_COUNT)
    ]

    # Add subtle smooth variation: neighboring hours move together, avoiding jagged noise.
    noise = [random.uniform(0.88, 1.12) for _ in range(HOUR_COUNT)]
    smooth_noise = [
        sum(noise[max(0, hour - 1) : min(HOUR_COUNT, hour + 2)])
        / len(noise[max(0, hour - 1) : min(HOUR_COUNT, hour + 2)])
        for hour in range(HOUR_COUNT)
    ]
    return [weight * variation for weight, variation in zip(weights, smooth_noise)]


def allocate_exactly(total: int, weights: list[float]) -> list[int]:
    """Proportionally allocate an integer total, respecting the per-hour cap."""
    total = min(max(total, 0), HOUR_COUNT * MAX_DEMAND)
    allocation = [0] * HOUR_COUNT
    active = set(range(HOUR_COUNT))
    remaining = total

    # Water-fill the curve: if a peak reaches its cap, redistribute its excess.
    while remaining > 0 and active:
        weight_sum = sum(weights[hour] for hour in active)
        capped = [
            hour
            for hour in active
            if remaining * weights[hour] / weight_sum >= MAX_DEMAND
        ]
        if not capped:
            quotas = {
                hour: remaining * weights[hour] / weight_sum
                for hour in active
            }
            break
        for hour in capped:
            allocation[hour] = MAX_DEMAND
            remaining -= MAX_DEMAND
            active.remove(hour)

    if remaining <= 0:
        return allocation

    for hour, quota in quotas.items():
        allocation[hour] = math.floor(quota)

    unassigned = total - sum(allocation)
    # Largest fractional remainders preserve the total; random tie-breaking adds variety.
    order = sorted(
        quotas,
        key=lambda hour: (quotas[hour] - math.floor(quotas[hour]), random.random()),
        reverse=True,
    )
    for hour in order:
        if unassigned == 0:
            break
        if allocation[hour] < MAX_DEMAND:
            allocation[hour] += 1
            unassigned -= 1

    return allocation


def generate_demand(day_number: int) -> list[int]:
    return allocate_exactly(day_number, make_daily_weights())


def main() -> None:
    try:
        current_day = int(input("Current day: "))
    except ValueError:
        raise SystemExit("Please enter a whole number for current_day.")

    print("\nTwo broad rush-hour waves; each row sums to its day budget.\n")
    for day_number in range(current_day, current_day + DAYS_TO_SHOW):
        demand = generate_demand(day_number)
        cells = " ".join(f"{value:>2}" for value in demand)
        bars = "".join("#" * value if value else "." for value in demand)
        print(f"Day {day_number:>3}: [{cells}]  total={sum(demand):>2}  {bars}")


if __name__ == "__main__":
    main()
