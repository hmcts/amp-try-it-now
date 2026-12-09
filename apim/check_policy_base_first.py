"""Fails unless <base /> is the first policy in inbound, outbound and on-error of every policy file.

The gateway-wide and product policies run where <base /> sits. First keeps them ahead of this
API's own checks, so they also apply to requests those checks reject.

Usage: python3 apim/check_policy_base_first.py [policy.xml ...]
With no arguments, checks every apim/policies/*.xml.
"""

import sys
import xml.etree.ElementTree as ET
from pathlib import Path

SECTIONS = ("inbound", "outbound", "on-error")
POLICIES_DIR = Path(__file__).resolve().parent / "policies"


def problems_in(path: Path) -> list[str]:
    root = ET.parse(path).getroot()
    found = []
    for name in SECTIONS:
        section = root.find(name)
        if section is None:
            found.append(f"{path}: no <{name}> section")
            continue
        children = list(section)
        if not children or children[0].tag != "base":
            first = children[0].tag if children else "nothing"
            found.append(f"{path}: <{name}> starts with <{first}>, not <base />")
    return found


def main(args: list[str]) -> int:
    paths = [Path(arg) for arg in args] or sorted(POLICIES_DIR.glob("*.xml"))
    if not paths:
        print(f"No policy files found in {POLICIES_DIR}")
        return 1
    problems = [problem for path in paths for problem in problems_in(path)]
    for problem in problems:
        print(problem)
    if not problems:
        print(f"<base /> is first in {', '.join(SECTIONS)} of {len(paths)} policy file(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
