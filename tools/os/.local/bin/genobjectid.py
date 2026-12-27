#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.14"
# dependencies = [
#   "click>=8.5.1",
# ]
# ///

"""Generate a MongoDB ObjectId from a date, datetime, or timestamp."""

import datetime
import time

import click

FORMATS = ["%Y-%m-%d %H:%M:%S", "%Y-%m-%d"]
OBJECT_ID_LEN = 24
MAX_OBJECT_ID_TS = 0xFFFFFFFF


def str2time(date_string: str) -> int:
    """Convert a supported date string or numeric timestamp into Unix seconds."""
    for fmt in FORMATS:
        try:
            dt = datetime.datetime.strptime(date_string, fmt)
            return int(dt.timestamp())
        except ValueError:
            continue
    try:
        return int(float(date_string))
    except ValueError as err:
        raise ValueError(f"Unsupported date/timestamp format: '{date_string}'") from err


def gen_object_id(text: str) -> str:
    """Build a zero-padded MongoDB ObjectId literal for the given time string."""
    try:
        ts = str2time(text)
    except ValueError as err:
        raise click.BadParameter(str(err)) from err

    if not (0 <= ts <= MAX_OBJECT_ID_TS):
        raise click.BadParameter(f"Timestamp out of 32-bit unsigned range (0..{MAX_OBJECT_ID_TS}): {ts}")

    ts_hex = f"{ts:08x}"
    padding = "0" * (OBJECT_ID_LEN - len(ts_hex))
    return f'ObjectId("{ts_hex}{padding}")'


@click.command(help="Generate mongodb object id by date/datetime/timestamp")
@click.option("-t", "--text", default=None, help="datetime or timestamp string")
def main(text: str | None) -> None:
    """Print the generated MongoDB ObjectId."""
    if text is None or text == "":
        text = str(int(time.time()))
    print(gen_object_id(text))


if __name__ == "__main__":
    main()
