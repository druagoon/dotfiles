#!/usr/bin/env python3

"""Convert Class Name to Pascal"""

import re

import click
import pyperclip


def to_pascal_case(name: str) -> str:
    parts = [part for part in re.split(r"[^A-Za-z0-9]+", name) if part]
    normalized = [part.capitalize() if part.isupper() else part[0].upper() + part[1:] for part in parts]
    return "".join(normalized)


@click.command(help="Convert Class Name to Pascal")
@click.option("-n", "--name", required=True, help="source name")
def main(name: str) -> None:
    rv = to_pascal_case(name)
    print(f"{name} -> {rv}")
    try:
        pyperclip.copy(rv)
    except pyperclip.PyperclipException as err:
        click.echo(f"Warning: failed to copy to clipboard: {err}", err=True)


if __name__ == "__main__":
    main()
