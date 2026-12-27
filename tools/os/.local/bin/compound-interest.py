#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.14"
# dependencies = [
#   "click>=8.5.1",
#   "tabulate>=0.10.0",
# ]
# ///

"""复利计算.

Usage: compound-interest.py -p 1000000 -i 5 -c 12 -n 30
"""

import click
from tabulate import tabulate

headers = ["年数", "现值", "年利率", "计息期数", "终值", "收益", "总收益", "总收益比"]


def percent(value: float, fmt: str = ".2f") -> str:
    """Format a percentage value with a trailing percent sign."""
    return f"{float(value):{fmt}}%"


def calc_compound_interest(present: float, interest: float, periods: int = 1, n: int = 1) -> str:
    """Compute a year-by-year compound interest schedule as a formatted table."""
    if present <= 0:
        raise click.BadParameter("present must be greater than 0.")
    if periods < 1:
        raise click.BadParameter("periods must be at least 1.")
    if n < 1:
        raise click.BadParameter("n must be at least 1.")

    tables: list[list[int | float | str]] = []
    principal = present
    for j in range(1, n + 1):
        future = present * pow(1 + interest / 100.0 / periods, periods)
        earnings = future - present
        total_earnings = future - principal
        total_earnings_rate = round((total_earnings / principal) * 100, 2)
        row: list[int | float | str] = [
            j,
            present,
            percent(interest),
            periods,
            future,
            earnings,
            total_earnings,
            percent(total_earnings_rate),
        ]
        tables.append(row)
        present = future
    return tabulate(tables, headers=headers, floatfmt=".2f", tablefmt="grid")


@click.command(help="复利计算")
@click.option("-p", "--present", type=float, required=True, help="现值")
@click.option("-i", "--interest", type=float, required=True, help="年利率(百分比)")
@click.option("-c", "--periods", type=int, default=1, help="计息期数")
@click.option("-n", type=int, default=1, help="年数")
def main(present: float, interest: float, periods: int, n: int) -> None:
    """Print the compound interest schedule."""
    output = calc_compound_interest(present, interest, periods, n)
    print(output)


if __name__ == "__main__":
    main()
