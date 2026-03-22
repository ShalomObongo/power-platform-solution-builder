#!/usr/bin/env python3
from __future__ import annotations

import argparse
from pathlib import Path
from xml.etree import ElementTree as ET


def bump_version(version: str, part: str) -> str:
    items = [int(piece) for piece in version.split(".")]
    while len(items) < 4:
        items.append(0)
    index_map = {"major": 0, "minor": 1, "build": 2, "revision": 3}
    index = index_map[part]
    items[index] += 1
    for next_index in range(index + 1, 4):
        items[next_index] = 0
    return ".".join(str(piece) for piece in items[:4])


def main() -> int:
    parser = argparse.ArgumentParser(description="Bump solution version in solution_src/src/Other/Solution.xml")
    parser.add_argument("--file", default="solution_src/src/Other/Solution.xml")
    parser.add_argument("--part", choices=["major", "minor", "build", "revision"], default="revision")
    args = parser.parse_args()

    path = Path(args.file)
    tree = ET.parse(path)
    root = tree.getroot()
    version_node = root.find(".//Version")
    if version_node is None or not version_node.text:
        raise SystemExit("Version node not found")

    old_version = version_node.text.strip()
    new_version = bump_version(old_version, args.part)
    version_node.text = new_version
    tree.write(path, encoding="utf-8", xml_declaration=True)
    print(f"{old_version} -> {new_version}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
