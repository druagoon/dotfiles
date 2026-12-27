#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.14"
# dependencies = [
#   "click>=8.5.1",
#   "tabulate>=0.10.0",
# ]
# ///

"""Parse MongoDB ObjectId values into structured fields."""

import datetime
import re

import click
from tabulate import tabulate

FORMAT = "%Y-%m-%d %H:%M:%S"
OBJECT_ID_PATTERN = re.compile(r"^[0-9a-fA-F]{24}$")


def parse_object_id(object_id: str) -> list[str]:
    """Parse a 24-character hex ObjectId into timestamp, machine, pid, inc, and formatted time."""
    if not OBJECT_ID_PATTERN.fullmatch(object_id):
        raise click.BadParameter(f"Invalid ObjectId '{object_id}': expected 24 hex characters.")

    value: dict[str, str] = {}
    parts = [("ts", 8), ("machine", 6), ("pid", 4), ("inc", 6)]
    i = 0
    for k, v in parts:
        value[k] = object_id[i : i + v]
        i += v
    dt = datetime.datetime.fromtimestamp(int(value["ts"], 16))
    value["time_format"] = dt.strftime(FORMAT)
    return [object_id, *value.values()]


@click.command(help="Parse mongodb object id")
@click.option("-i", "--id", "object_ids", multiple=True, required=True, help="object id")
def main(object_ids: tuple[str, ...]) -> None:
    """Print parsed ObjectId fields as an ASCII table."""
    headers = ["Oid", "Timestamp", "Machine", "Pid", "Inc", "Timeformat"]
    rows = [parse_object_id(v) for v in object_ids]
    output = tabulate(rows, headers=headers, tablefmt="grid", disable_numparse=True, numalign="left", stralign="left")
    print(output)


if __name__ == "__main__":
    main()
